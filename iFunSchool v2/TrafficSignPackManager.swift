import Foundation
import Combine
#if canImport(UIKit)
import UIKit
#endif

@MainActor
final class TrafficSignPackManager: ObservableObject {
    static let shared = TrafficSignPackManager()

    enum PackStatus: Equatable {
        case notDownloaded
        case downloading(Double)
        case downloaded

        var isDownloaded: Bool {
            if case .downloaded = self { return true }
            return false
        }

        var isDownloading: Bool {
            if case .downloading = self { return true }
            return false
        }
    }

    @Published private(set) var statuses: [TrafficSignRegion: PackStatus] = [:]
    @Published var selectedRegion: TrafficSignRegion {
        didSet {
            if oldValue != selectedRegion {
                TrafficSignRegion.selectedRegion = selectedRegion
            }
        }
    }
    @Published var errorMessage: String? = nil

    var supportsOnDemandDownloads: Bool {
        #if os(iOS) || os(tvOS) || os(visionOS)
        return true
        #else
        return false
        #endif
    }

    private let downloadedDefaultsKey = "downloadedTrafficSignPacks"
    private let removedDefaultsKey = "removedTrafficSignPacks"

    #if os(iOS) || os(tvOS) || os(visionOS)
    private var activeRequests: [TrafficSignRegion: NSBundleResourceRequest] = [:]
    private var inFlightRequests: [TrafficSignRegion: NSBundleResourceRequest] = [:]
    private var progressObservations: [TrafficSignRegion: NSKeyValueObservation] = [:]
    #endif

    private init() {
        self.selectedRegion = TrafficSignRegion.selectedRegion
        #if os(iOS) || os(tvOS) || os(visionOS)
        let savedDownloaded = Self.loadRegionSet(forKey: downloadedDefaultsKey)
        let savedRemoved = Self.loadRegionSet(forKey: removedDefaultsKey)
        for region in TrafficSignRegion.allCases {
            if savedDownloaded.contains(region.rawValue) && !savedRemoved.contains(region.rawValue) {
                statuses[region] = .downloaded
            } else {
                statuses[region] = .notDownloaded
            }
        }
        refreshStatuses()
        #else
        for region in TrafficSignRegion.allCases {
            statuses[region] = .downloaded
        }
        #endif
    }

    func status(for region: TrafficSignRegion) -> PackStatus {
        statuses[region] ?? (supportsOnDemandDownloads ? .notDownloaded : .downloaded)
    }

    func isAvailable(_ region: TrafficSignRegion) -> Bool {
        status(for: region).isDownloaded
    }

    func refreshStatuses() {
        #if os(iOS) || os(tvOS) || os(visionOS)
        let removed = Self.loadRegionSet(forKey: removedDefaultsKey)
        for region in TrafficSignRegion.allCases {
            if inFlightRequests[region] != nil {
                continue
            }
            if removed.contains(region.rawValue) {
                if let existing = activeRequests.removeValue(forKey: region) {
                    existing.endAccessingResources()
                }
                statuses[region] = .notDownloaded
                continue
            }
            if activeRequests[region] != nil {
                statuses[region] = .downloaded
                continue
            }

            let request = NSBundleResourceRequest(tags: [region.odrTag])
            request.conditionallyBeginAccessingResources { [weak self] available in
                Task { @MainActor [weak self] in
                    guard let self = self else { return }
                    guard self.inFlightRequests[region] == nil else { return }
                    let currentlyRemoved = Self.loadRegionSet(forKey: self.removedDefaultsKey)
                    if available && !currentlyRemoved.contains(region.rawValue) {
                        self.activeRequests[region] = request
                        self.statuses[region] = .downloaded
                        self.markDownloaded(region, true)
                    } else {
                        if available {
                            request.endAccessingResources()
                        }
                        self.activeRequests.removeValue(forKey: region)
                        self.statuses[region] = .notDownloaded
                        self.markDownloaded(region, false)
                    }
                }
            }
        }
        #else
        for region in TrafficSignRegion.allCases {
            statuses[region] = .downloaded
        }
        #endif
    }

    @discardableResult
    func download(region: TrafficSignRegion) async -> Bool {
        #if os(iOS) || os(tvOS) || os(visionOS)
        if activeRequests[region] != nil && status(for: region).isDownloaded {
            return true
        }
        if inFlightRequests[region] != nil {
            return false
        }

        errorMessage = nil
        markRemoved(region, false)
        statuses[region] = .downloading(0.0)

        let request = NSBundleResourceRequest(tags: [region.odrTag])
        request.loadingPriority = NSBundleResourceRequestLoadingPriorityUrgent
        inFlightRequests[region] = request

        let observation = request.progress.observe(\.fractionCompleted, options: [.initial, .new]) { [weak self] progress, _ in
            let fraction = min(max(progress.fractionCompleted, 0.0), 1.0)
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                if self.inFlightRequests[region] != nil {
                    self.statuses[region] = .downloading(fraction)
                }
            }
        }
        progressObservations[region] = observation

        do {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                request.beginAccessingResources { error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: ())
                    }
                }
            }
            progressObservations[region]?.invalidate()
            progressObservations.removeValue(forKey: region)
            inFlightRequests.removeValue(forKey: region)
            activeRequests[region] = request
            Bundle.main.setPreservationPriority(1.0, forTags: [region.odrTag])
            markDownloaded(region, true)
            markRemoved(region, false)
            statuses[region] = .downloaded
            return true
        } catch {
            progressObservations[region]?.invalidate()
            progressObservations.removeValue(forKey: region)
            inFlightRequests.removeValue(forKey: region)
            statuses[region] = .notDownloaded
            let nsErr = error as NSError
            if nsErr.domain != NSCocoaErrorDomain || nsErr.code != NSUserCancelledError {
                errorMessage = String(
                    format: NSLocalizedString("traffic_signs_download_error", comment: "Download failed"),
                    region.title,
                    error.localizedDescription
                )
            }
            return false
        }
        #else
        statuses[region] = .downloaded
        return true
        #endif
    }

    func cancelDownload(region: TrafficSignRegion) {
        #if os(iOS) || os(tvOS) || os(visionOS)
        inFlightRequests[region]?.progress.cancel()
        progressObservations[region]?.invalidate()
        progressObservations.removeValue(forKey: region)
        inFlightRequests.removeValue(forKey: region)
        statuses[region] = .notDownloaded
        #endif
    }

    func remove(region: TrafficSignRegion) {
        #if os(iOS) || os(tvOS) || os(visionOS)
        cancelDownload(region: region)
        if let active = activeRequests.removeValue(forKey: region) {
            active.endAccessingResources()
        }
        Bundle.main.setPreservationPriority(0.0, forTags: [region.odrTag])
        markDownloaded(region, false)
        markRemoved(region, true)
        statuses[region] = .notDownloaded
        errorMessage = nil
        #endif
    }

    private func markDownloaded(_ region: TrafficSignRegion, _ flag: Bool) {
        var set = Self.loadRegionSet(forKey: downloadedDefaultsKey)
        if flag {
            set.insert(region.rawValue)
        } else {
            set.remove(region.rawValue)
        }
        Self.saveRegionSet(set, forKey: downloadedDefaultsKey)
    }

    private func markRemoved(_ region: TrafficSignRegion, _ flag: Bool) {
        var set = Self.loadRegionSet(forKey: removedDefaultsKey)
        if flag {
            set.insert(region.rawValue)
        } else {
            set.remove(region.rawValue)
        }
        Self.saveRegionSet(set, forKey: removedDefaultsKey)
    }

    private static func loadRegionSet(forKey key: String) -> Set<String> {
        let array = UserDefaults.standard.stringArray(forKey: key) ?? []
        return Set(array)
    }

    private static func saveRegionSet(_ set: Set<String>, forKey key: String) {
        UserDefaults.standard.set(Array(set).sorted(), forKey: key)
    }
}
