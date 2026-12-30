import SwiftUI
import GameKit

enum GameCenterSheetType: Identifiable {
    case achievements
    case leaderboards

    var id: String {
        switch self {
        case .achievements: return "achievements"
        case .leaderboards: return "leaderboards"
        }
    }

    var gcState: GKGameCenterViewControllerState {
        switch self {
        case .achievements: return .achievements
        case .leaderboards: return .leaderboards
        }
    }
}

// MARK: - Reusable Settings Card Section for macOS and tvOS
struct SettingsCardSection<Content: View>: View {
    let titleKey: String
    let iconName: String
    let iconColor: Color
    let footerKey: String?
    let content: Content

    init(titleKey: String, iconName: String, iconColor: Color, footerKey: String? = nil, @ViewBuilder content: () -> Content) {
        self.titleKey = titleKey
        self.iconName = iconName
        self.iconColor = iconColor
        self.footerKey = footerKey
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Section Header
            HStack(spacing: 8) {
                Image(systemName: iconName)
                    .font(.headline)
                    .foregroundColor(iconColor)
                Text(LocalizedStringKey(titleKey))
                    .font(.headline.bold())
                    .foregroundColor(.primary)
            }
            .padding(.leading, 6)

            // Card Container
            VStack(spacing: 0) {
                content
            }
            #if os(macOS)
            .background(Color(NSColor.controlBackgroundColor))
            #elseif os(tvOS)
            .background(Color.white.opacity(0.12))
            #else
            .background(FunColors.bgColor2)
            #endif
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.primary.opacity(0.08), lineWidth: 1)
            )

            // Section Footer
            if let footer = footerKey {
                Text(LocalizedStringKey(footer))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.leading, 6)
            }
        }
    }
}

struct SettingsQRCodeItem: Identifiable {
    var id: String { urlString }
    let titleKey: LocalizedStringKey
    let urlString: String
}

struct SettingsView: View {
    @ObservedObject private var audioService = AudioService.shared
    @ObservedObject private var gcPresenter = GameCenterPresenter.shared
    @ObservedObject private var signPackManager = TrafficSignPackManager.shared
    @AppStorage(GameMenuDisplayMode.storageKey) private var displayMode: GameMenuDisplayMode = .grid
    @Environment(\.openURL) private var openURL
    @State private var activeGameCenterSheet: GameCenterSheetType? = nil
    @State private var isShowingStore: Bool = false
    @State private var activeQRCodeItem: SettingsQRCodeItem? = nil
    @State private var pendingRemoveRegion: TrafficSignRegion? = nil

    private let appStoreReviewURL = URL(string: "https://apps.apple.com/app/id422855012?action=write-review")!
    private let websiteURL = URL(string: "https://beling.pl")!
    private let facebookURL = URL(string: "https://facebook.com/pl.beling")!

    var body: some View {
        Group {
            #if os(macOS) || os(tvOS)
            macOSTVOSBody
            #else
            iOSBody
            #endif
        }
        .alert(isPresented: $gcPresenter.showAuthenticationAlert) {
            Alert(
                title: Text(LocalizedStringKey("gamecenter_not_authenticated_title")),
                message: Text(LocalizedStringKey("gamecenter_not_authenticated_message")),
                dismissButton: .default(Text(LocalizedStringKey("dialog_ok")))
            )
        }
        .alert(
            NSLocalizedString("traffic_signs_remove_confirm_title", comment: "Remove road signs?"),
            isPresented: Binding(
                get: { pendingRemoveRegion != nil },
                set: { if !$0 { pendingRemoveRegion = nil } }
            ),
            presenting: pendingRemoveRegion
        ) { region in
            Button(NSLocalizedString("traffic_signs_remove_action", comment: "Remove"), role: .destructive) {
                signPackManager.remove(region: region)
                pendingRemoveRegion = nil
            }
            Button(NSLocalizedString("common_cancel", comment: "Cancel"), role: .cancel) {
                pendingRemoveRegion = nil
            }
        } message: { region in
            Text(String(format: NSLocalizedString("traffic_signs_remove_confirm_message", comment: "Remove pack message"), region.title))
        }
        .onAppear {
            signPackManager.refreshStatuses()
        }
    }

    #if os(macOS) || os(tvOS)
    private var macOSTVOSBody: some View {
        ZStack {
            settingsMainContent
                .disabled(activeQRCodeItem != nil)
                .accessibilityHidden(activeQRCodeItem != nil)

            if let item = activeQRCodeItem {
                QRCodeModalPopup(titleKey: item.titleKey, urlString: item.urlString) {
                    activeQRCodeItem = nil
                }
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: activeQRCodeItem != nil)
        .background(FunColors.bgColor.ignoresSafeArea())
        .sheet(isPresented: $isShowingStore) {
            StoreView()
                #if os(macOS)
                .frame(minWidth: 640, idealWidth: 700, minHeight: 700, idealHeight: 780)
                #elseif os(tvOS)
                .frame(minWidth: 1100, idealWidth: 1300, maxWidth: 1500, minHeight: 800, idealHeight: 900, maxHeight: 1000)
                #endif
        }
    }

    @ViewBuilder
    private var settingsMainContent: some View {
        ScrollView {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 24) {
                    Text(LocalizedStringKey("nav_settings"))
                        .font(.title2.bold())

                    // Section 1: Audio & Sound
                    SettingsCardSection(titleKey: "settings_header_audio", iconName: "speaker.wave.2.fill", iconColor: .blue, footerKey: "settings_footer_audio") {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(LocalizedStringKey("settings_sound_effects"))
                                    .font(.body.weight(.medium))
                                Text(LocalizedStringKey("settings_sound_subtext"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Toggle("", isOn: $audioService.isSoundEnabled)
                                .labelsHidden()
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)

                        Divider().padding(.leading, 18)

                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(LocalizedStringKey("settings_bg_music"))
                                    .font(.body.weight(.medium))
                                Text(LocalizedStringKey("settings_music_subtext"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Toggle("", isOn: $audioService.isMusicEnabled)
                                .labelsHidden()
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                    }

                    // Section 1.25: Display Mode (Grid / List)
                    SettingsCardSection(
                        titleKey: "settings_header_display",
                        iconName: "square.grid.2x2.fill",
                        iconColor: .purple,
                        footerKey: "settings_footer_display"
                    ) {
                        ForEach(Array(GameMenuDisplayMode.allCases.enumerated()), id: \.element.id) { index, mode in
                            if index > 0 {
                                Divider().padding(.leading, 50)
                            }
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    displayMode = mode
                                }
                            }) {
                                HStack {
                                    Image(systemName: mode.systemIcon)
                                        .foregroundColor(.purple)
                                        .font(.headline)
                                        .frame(width: 24)
                                    Text(mode.titleKey)
                                        .font(.body.weight(.medium))
                                        .foregroundColor(.primary)
                                    Spacer()
                                    if displayMode == mode {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.headline)
                                            .foregroundColor(.purple)
                                    }
                                }
                                .padding(.horizontal, 18)
                                .padding(.vertical, 14)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(FunActionButtonStyle(cornerRadius: 12, scaleOnFocus: false))
                            .accessibilityIdentifier("btn_display_mode_\(mode.rawValue)")
                        }
                    }

                    // Section 1.5: Road Sign Packs
                    SettingsCardSection(
                        titleKey: "settings_header_traffic_signs",
                        iconName: "signpost.right.fill",
                        iconColor: .red,
                        footerKey: signPackManager.supportsOnDemandDownloads
                            ? "settings_footer_traffic_signs_odr"
                            : "settings_footer_traffic_signs_bundled"
                    ) {
                        ForEach(Array(TrafficSignRegion.allCases.enumerated()), id: \.element.id) { index, region in
                            if index > 0 {
                                Divider().padding(.leading, 54)
                            }
                            trafficSignCardRow(for: region)
                        }
                        if let errorMessage = signPackManager.errorMessage {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.orange)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 8)
                        }
                    }

                    // Section 2: Store & Premium
                    SettingsCardSection(titleKey: "settings_header_store", iconName: "cart.fill", iconColor: FunColors.chalkboardGreen) {
                        Button(action: {
                            isShowingStore = true
                        }) {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(LocalizedStringKey("settings_unlock_premium"))
                                        .font(.body.weight(.medium))
                                        .foregroundColor(.primary)
                                    Text(LocalizedStringKey("settings_unlock_subtext"))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(FunActionButtonStyle(cornerRadius: 12, scaleOnFocus: false))
                    }

                    // Section 3: Game Center Integration
                    SettingsCardSection(titleKey: "settings_header_gamecenter", iconName: "gamecontroller.fill", iconColor: .green, footerKey: "settings_footer_gamecenter") {
                        Button(action: {
                            GameCenterPresenter.shared.show(state: .achievements)
                        }) {
                            HStack {
                                Image(systemName: "trophy.fill")
                                    .foregroundColor(.orange)
                                    .font(.headline)
                                    .frame(width: 24)
                                Text(LocalizedStringKey("settings_achievements"))
                                    .font(.body.weight(.medium))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(FunActionButtonStyle(cornerRadius: 12, scaleOnFocus: false))

                        Divider().padding(.leading, 50)

                        Button(action: {
                            GameCenterPresenter.shared.show(state: .leaderboards)
                        }) {
                            HStack {
                                Image(systemName: "list.number")
                                    .foregroundColor(.green)
                                    .font(.headline)
                                    .frame(width: 24)
                                Text(LocalizedStringKey("settings_leaderboards"))
                                    .font(.body.weight(.medium))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(FunActionButtonStyle(cornerRadius: 12, scaleOnFocus: false))
                    }

                    // Section 4: Links & Support
                    SettingsCardSection(titleKey: "settings_header_links", iconName: "link", iconColor: .blue, footerKey: "settings_footer_links") {
                        #if os(tvOS)
                        Button(action: {
                            openURL(appStoreReviewURL)
                        }) {
                            HStack {
                                Image(systemName: "star.bubble.fill")
                                    .foregroundColor(.yellow)
                                    .font(.headline)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(LocalizedStringKey("settings_rate_appstore"))
                                        .font(.body.weight(.medium))
                                        .foregroundColor(.primary)
                                    Text(LocalizedStringKey("settings_rate_subtext"))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(FunActionButtonStyle(cornerRadius: 12, scaleOnFocus: false))

                        Divider().padding(.leading, 50)

                        Button(action: {
                            activeQRCodeItem = SettingsQRCodeItem(
                                titleKey: "settings_visit_website",
                                urlString: "https://beling.pl"
                            )
                        }) {
                            HStack {
                                Image(systemName: "safari.fill")
                                    .foregroundColor(.blue)
                                    .font(.headline)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(LocalizedStringKey("settings_visit_website"))
                                        .font(.body.weight(.medium))
                                        .foregroundColor(.primary)
                                    Text("https://beling.pl")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                HStack(spacing: 8) {
                                    Text("beling.pl")
                                        .font(.callout.bold())
                                        .foregroundColor(.blue)
                                    Image(systemName: "qrcode")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(FunActionButtonStyle(cornerRadius: 12, scaleOnFocus: false))

                        Divider().padding(.leading, 50)

                        Button(action: {
                            activeQRCodeItem = SettingsQRCodeItem(
                                titleKey: "settings_facebook_page",
                                urlString: "https://facebook.com/pl.beling"
                            )
                        }) {
                            HStack {
                                Image(systemName: "hand.thumbsup.fill")
                                    .foregroundColor(.blue)
                                    .font(.headline)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(LocalizedStringKey("settings_facebook_page"))
                                        .font(.body.weight(.medium))
                                        .foregroundColor(.primary)
                                    Text("https://facebook.com/pl.beling")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                HStack(spacing: 8) {
                                    Text("facebook.com/pl.beling")
                                        .font(.callout.bold())
                                        .foregroundColor(.blue)
                                    Image(systemName: "qrcode")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(FunActionButtonStyle(cornerRadius: 12, scaleOnFocus: false))
                        #else
                        Link(destination: appStoreReviewURL) {
                            HStack {
                                Image(systemName: "star.bubble.fill")
                                    .foregroundColor(.yellow)
                                    .font(.headline)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(LocalizedStringKey("settings_rate_appstore"))
                                        .font(.body.weight(.medium))
                                        .foregroundColor(.primary)
                                    Text(LocalizedStringKey("settings_rate_subtext"))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(FunActionButtonStyle(cornerRadius: 12, scaleOnFocus: false))

                        Divider().padding(.leading, 50)

                        Link(destination: websiteURL) {
                            HStack {
                                Image(systemName: "safari.fill")
                                    .foregroundColor(.blue)
                                    .font(.headline)
                                    .frame(width: 24)
                                Text(LocalizedStringKey("settings_visit_website"))
                                    .font(.body.weight(.medium))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(FunActionButtonStyle(cornerRadius: 12, scaleOnFocus: false))

                        Divider().padding(.leading, 50)

                        Link(destination: facebookURL) {
                            HStack {
                                Image(systemName: "hand.thumbsup.fill")
                                    .foregroundColor(.blue)
                                    .font(.headline)
                                    .frame(width: 24)
                                Text(LocalizedStringKey("settings_facebook_page"))
                                    .font(.body.weight(.medium))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(FunActionButtonStyle(cornerRadius: 12, scaleOnFocus: false))
                        #endif
                    }
                }
                #if os(tvOS)
                .padding(.horizontal, 56)
                .padding(.vertical, 36)
                #else
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
                #endif
                .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    #else
    private var iOSBody: some View {
        Form {
            // Scrollable Title Header
            Section {
                Text(LocalizedStringKey("nav_settings"))
                    .font(.title2.bold())
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 0, trailing: 4))
            }

            // Section 1: Audio & Sound
                Section(header: Text(LocalizedStringKey("settings_header_audio")), footer: Text(LocalizedStringKey("settings_footer_audio"))) {
                    Toggle(isOn: $audioService.isSoundEnabled) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(LocalizedStringKey("settings_sound_effects"))
                                    .font(.body)
                                Text(LocalizedStringKey("settings_sound_subtext"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: audioService.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                                .foregroundColor(audioService.isSoundEnabled ? .blue : .gray)
                        }
                    }

                    Toggle(isOn: $audioService.isMusicEnabled) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(LocalizedStringKey("settings_bg_music"))
                                    .font(.body)
                                Text(LocalizedStringKey("settings_music_subtext"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: audioService.isMusicEnabled ? "music.note" : "music.note.list")
                                .foregroundColor(audioService.isMusicEnabled ? .purple : .gray)
                        }
                    }
                }

                // Section 1.25: Display Mode (Grid / List)
                Section(
                    header: Text(LocalizedStringKey("settings_header_display")),
                    footer: Text(LocalizedStringKey("settings_footer_display"))
                ) {
                    ForEach(GameMenuDisplayMode.allCases) { mode in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                displayMode = mode
                            }
                        }) {
                            HStack {
                                Label {
                                    Text(mode.titleKey)
                                        .foregroundColor(.primary)
                                } icon: {
                                    Image(systemName: mode.systemIcon)
                                        .foregroundColor(.purple)
                                }
                                Spacer()
                                if displayMode == mode {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.purple)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("btn_display_mode_\(mode.rawValue)")
                    }
                }

                // Section 1.5: Road Sign Packs
                Section(
                    header: Text(LocalizedStringKey("settings_header_traffic_signs")),
                    footer: Text(LocalizedStringKey(
                        signPackManager.supportsOnDemandDownloads
                            ? "settings_footer_traffic_signs_odr"
                            : "settings_footer_traffic_signs_bundled"
                    ))
                ) {
                    ForEach(TrafficSignRegion.allCases) { region in
                        trafficSignListRow(for: region)
                    }
                    if let errorMessage = signPackManager.errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }

                // Section 2: Store & Premium
                Section(header: Text(LocalizedStringKey("settings_header_store"))) {
                    Button(action: {
                        isShowingStore = true
                    }) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(LocalizedStringKey("settings_unlock_premium"))
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Text(LocalizedStringKey("settings_unlock_subtext"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: "cart.fill")
                                .foregroundColor(.purple)
                        }
                    }
                }

                // Section 3: Game Center Integration
                Section(header: Text(LocalizedStringKey("settings_header_gamecenter")), footer: Text(LocalizedStringKey("settings_footer_gamecenter"))) {
                    Button(action: {
                        if GKLocalPlayer.local.isAuthenticated {
                            activeGameCenterSheet = .achievements
                        } else {
                            gcPresenter.showAuthenticationAlert = true
                        }
                    }) {
                        Label {
                            HStack {
                                Text(LocalizedStringKey("settings_achievements"))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: "trophy.fill")
                                .foregroundColor(.orange)
                        }
                    }

                    Button(action: {
                        if GKLocalPlayer.local.isAuthenticated {
                            activeGameCenterSheet = .leaderboards
                        } else {
                            gcPresenter.showAuthenticationAlert = true
                        }
                    }) {
                        Label {
                            HStack {
                                Text(LocalizedStringKey("settings_leaderboards"))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: "list.number")
                                .foregroundColor(.green)
                        }
                    }
                }

                // Section 4: Links & Support
                Section(header: Text(LocalizedStringKey("settings_header_links")), footer: Text(LocalizedStringKey("settings_footer_links"))) {
                    Link(destination: appStoreReviewURL) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(LocalizedStringKey("settings_rate_appstore"))
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "arrow.up.right.square")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Text(LocalizedStringKey("settings_rate_subtext"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: "star.bubble.fill")
                                .foregroundColor(.yellow)
                        }
                    }

                    Link(destination: websiteURL) {
                        Label {
                            HStack {
                                Text(LocalizedStringKey("settings_visit_website"))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: "safari.fill")
                                .foregroundColor(.blue)
                        }
                    }

                    Link(destination: facebookURL) {
                        Label {
                            HStack {
                                Text(LocalizedStringKey("settings_facebook_page"))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: "hand.thumbsup.fill")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        .sheet(item: $activeGameCenterSheet) { sheetType in
            GameCenterView(state: sheetType.gcState)
        }
        .sheet(isPresented: $isShowingStore) {
            StoreView()
        }
    }
    #endif

    // MARK: - Road Sign Pack Rows
    private func trafficSignCardRow(for region: TrafficSignRegion) -> some View {
        let status = signPackManager.status(for: region)
        let isSelected = signPackManager.selectedRegion == region

        return HStack(spacing: 12) {
            Button(action: {
                signPackManager.selectedRegion = region
            }) {
                HStack(spacing: 12) {
                    Text(region.flagEmoji)
                        .font(.title2)
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(region.title)
                                .font(.body.weight(.medium))
                                .foregroundColor(.primary)
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(.accentColor)
                            }
                        }
                        Text(region.subtitle)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if signPackManager.supportsOnDemandDownloads {
                trafficSignPackActionControl(for: region, status: status)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }

    private func trafficSignListRow(for region: TrafficSignRegion) -> some View {
        let status = signPackManager.status(for: region)
        let isSelected = signPackManager.selectedRegion == region

        return HStack(spacing: 10) {
            Button(action: {
                signPackManager.selectedRegion = region
            }) {
                HStack(spacing: 10) {
                    Text(region.flagEmoji)
                        .font(.title3)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(region.title)
                                .font(.body)
                                .foregroundColor(.primary)
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(.accentColor)
                            }
                        }
                        Text(region.subtitle)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if signPackManager.supportsOnDemandDownloads {
                trafficSignPackActionControl(for: region, status: status)
            }
        }
    }

    @ViewBuilder
    private func trafficSignPackActionControl(for region: TrafficSignRegion, status: TrafficSignPackManager.PackStatus) -> some View {
        switch status {
        case .notDownloaded:
            Button(action: {
                Task {
                    _ = await signPackManager.download(region: region)
                }
            }) {
                Label(NSLocalizedString("traffic_signs_download_action", comment: "Download"), systemImage: "icloud.and.arrow.down")
                    .font(.caption.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(.blue)

        case .downloading(let progress):
            HStack(spacing: 6) {
                ProgressView(value: progress)
                    .frame(width: 56)
                Button(action: {
                    signPackManager.cancelDownload(region: region)
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }

        case .downloaded:
            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundColor(.green)
                    .font(.caption)
                Button(role: .destructive, action: {
                    pendingRemoveRegion = region
                }) {
                    Image(systemName: "trash")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .accessibilityLabel(LocalizedStringKey("traffic_signs_remove_action"))
            }
        }
    }
}

// MARK: - GameCenter Representable Wrapper (iOS/tvOS/macOS)
#if canImport(UIKit)
import UIKit

struct GameCenterView: UIViewControllerRepresentable {
    let state: GKGameCenterViewControllerState
    var leaderboardID: String? = nil
    @Environment(\.presentationMode) private var presentationMode

    func makeUIViewController(context: Context) -> GKGameCenterViewController {
        let gcVC: GKGameCenterViewController
        if let leaderID = leaderboardID, !leaderID.isEmpty {
            gcVC = GKGameCenterViewController(leaderboardID: leaderID, playerScope: .global, timeScope: .allTime)
        } else {
            gcVC = GKGameCenterViewController(state: state)
        }
        gcVC.gameCenterDelegate = context.coordinator
        return gcVC
    }

    func updateUIViewController(_ uiViewController: GKGameCenterViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, GKGameCenterControllerDelegate {
        var parent: GameCenterView

        init(_ parent: GameCenterView) {
            self.parent = parent
        }

        func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}
#elseif canImport(AppKit)
import AppKit

struct GameCenterView: NSViewControllerRepresentable {
    let state: GKGameCenterViewControllerState
    var leaderboardID: String? = nil
    @Environment(\.presentationMode) private var presentationMode

    func makeNSViewController(context: Context) -> GKGameCenterViewController {
        let gcVC: GKGameCenterViewController
        if let leaderID = leaderboardID, !leaderID.isEmpty {
            gcVC = GKGameCenterViewController(leaderboardID: leaderID, playerScope: .global, timeScope: .allTime)
        } else {
            gcVC = GKGameCenterViewController(state: state)
        }
        gcVC.gameCenterDelegate = context.coordinator
        return gcVC
    }

    func updateNSViewController(_ nsViewController: GKGameCenterViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, GKGameCenterControllerDelegate {
        var parent: GameCenterView

        init(_ parent: GameCenterView) {
            self.parent = parent
        }

        func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}
#endif

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
