import SwiftUI

struct TrafficSignPickerSheet: View {
    let game: GameItem
    let onStart: (TrafficSignRegion) -> Void
    let onCancel: () -> Void

    @ObservedObject private var packManager = TrafficSignPackManager.shared
    @State private var chosenRegion: TrafficSignRegion

    init(
        game: GameItem,
        onStart: @escaping (TrafficSignRegion) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.game = game
        self.onStart = onStart
        self.onCancel = onCancel
        _chosenRegion = State(initialValue: TrafficSignPackManager.shared.selectedRegion)
    }

    private var chosenStatus: TrafficSignPackManager.PackStatus {
        packManager.status(for: chosenRegion)
    }

    var body: some View {
        VStack(spacing: 18) {
            // Header
            VStack(spacing: 6) {
                HStack {
                    Spacer()
                    Button(action: {
                        if chosenStatus.isDownloading {
                            packManager.cancelDownload(region: chosenRegion)
                        }
                        onCancel()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(LocalizedStringKey("common_cancel"))
                }

                Image(systemName: "signpost.right.fill")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundColor(.red)

                Text(LocalizedStringKey("traffic_signs_picker_title"))
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                Text(game.level.localizedName)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.secondary)
            }

            // Region Cards
            VStack(spacing: 12) {
                ForEach(TrafficSignRegion.allCases) { region in
                    regionCard(for: region)
                }
            }

            // Download error message if any
            if let errorMessage = packManager.errorMessage {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.orange.opacity(0.12))
                )
            }

            Spacer(minLength: 4)

            // Primary Action CTA
            primaryActionButton
        }
        .padding(22)
        .background(FunColors.bgColor.ignoresSafeArea())
        .onAppear {
            packManager.errorMessage = nil
            packManager.refreshStatuses()
        }
    }

    private func regionCard(for region: TrafficSignRegion) -> some View {
        let isSelected = (chosenRegion == region)
        let status = packManager.status(for: region)

        return Button(action: {
            packManager.errorMessage = nil
            withAnimation(.easeInOut(duration: 0.15)) {
                chosenRegion = region
            }
        }) {
            HStack(spacing: 14) {
                Text(region.flagEmoji)
                    .font(.system(size: 30))

                VStack(alignment: .leading, spacing: 3) {
                    Text(region.title)
                        .font(.body.weight(.semibold))
                        .foregroundColor(.primary)
                    Text(region.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 8)

                statusBadge(for: status)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(isSelected ? .accentColor : .secondary.opacity(0.5))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? Color.accentColor.opacity(0.12) : FunColors.cardBgColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.accentColor : Color.gray.opacity(0.22), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))
    }

    @ViewBuilder
    private func statusBadge(for status: TrafficSignPackManager.PackStatus) -> some View {
        switch status {
        case .downloaded:
            if packManager.supportsOnDemandDownloads {
                Label(NSLocalizedString("traffic_signs_status_ready", comment: "Ready"), systemImage: "checkmark.seal.fill")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.green)
                    .labelStyle(.titleAndIcon)
            } else {
                EmptyView()
            }
        case .downloading(let progress):
            HStack(spacing: 6) {
                ProgressView(value: progress)
                    .frame(width: 48)
                Text("\(Int(progress * 100))%")
                    .font(.caption2.monospacedDigit().weight(.semibold))
                    .foregroundColor(.secondary)
            }
        case .notDownloaded:
            Label(NSLocalizedString("traffic_signs_status_download", comment: "Download"), systemImage: "icloud.and.arrow.down")
                .font(.caption2.weight(.semibold))
                .foregroundColor(.blue)
                .labelStyle(.titleAndIcon)
        }
    }

    @ViewBuilder
    private var primaryActionButton: some View {
        switch chosenStatus {
        case .downloaded:
            Button(action: {
                packManager.selectedRegion = chosenRegion
                onStart(chosenRegion)
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "play.fill")
                    Text(LocalizedStringKey("traffic_signs_picker_play"))
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(FunColors.chalkboardGreen)
                )
            }
            .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))

        case .notDownloaded:
            Button(action: {
                Task {
                    let ok = await packManager.download(region: chosenRegion)
                    if ok {
                        packManager.selectedRegion = chosenRegion
                        onStart(chosenRegion)
                    }
                }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "icloud.and.arrow.down.fill")
                    Text(LocalizedStringKey("traffic_signs_picker_download_and_play"))
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.blue)
                )
            }
            .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))

        case .downloading(let progress):
            VStack(spacing: 10) {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                Button(action: {
                    packManager.cancelDownload(region: chosenRegion)
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "stop.fill")
                        Text(String(format: NSLocalizedString("traffic_signs_downloading_pct", comment: "Downloading"), Int(progress * 100)))
                    }
                    .font(.headline)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.gray.opacity(0.2))
                    )
                }
                .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))
            }
        }
    }
}
