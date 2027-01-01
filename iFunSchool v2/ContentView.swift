import SwiftUI
import StoreKit

enum GameMenuDisplayMode: String, CaseIterable, Identifiable {
    case grid
    case list

    static let storageKey = "gameMenuDisplayMode"

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .grid: return LocalizedStringKey("view_mode_grid")
        case .list: return LocalizedStringKey("view_mode_list")
        }
    }

    var systemIcon: String {
        switch self {
        case .grid: return "square.grid.2x2.fill"
        case .list: return "list.bullet"
        }
    }
}

struct ContentView: View {
    @StateObject private var viewModel = GameListViewModel()
    @StateObject private var storeKitService = StoreKitService.shared

    @State private var isShowingStore = false
    @State private var selectedTab: MainTab = .games
    @State private var selectedProgressCategory: ProgressCategory = .addition
    @State private var selectedProgressFilter: ProgressFilter = .all
    @State private var activeGameItem: GameItem? = nil
    @State private var pendingSignGameItem: GameItem? = nil
    @State private var pendingDrivingSideGameItem: GameItem? = nil
    @State private var scrollToGameId: String? = nil
    @State private var scrollToGameType: GameType? = nil
    @AppStorage(GameMenuDisplayMode.storageKey) private var displayMode: GameMenuDisplayMode = .grid

    #if os(visionOS)
    @EnvironmentObject private var spatialCoordinator: SpatialGameCoordinator
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @Environment(\.dismissWindow) private var dismissWindow
    #endif

    init() {
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-UITestOpenStreak") {
            _selectedTab = State(initialValue: .streak)
        } else if args.contains("-UITestOpenProgressFlags") {
            _selectedTab = State(initialValue: .progress)
            _selectedProgressCategory = State(initialValue: .flags)
        } else if args.contains("-UITestOpenFlagsGame") {
            _activeGameItem = State(initialValue: GameItem(
                id: "15_1",
                gameType: .flags,
                level: .easy,
                requiredGoldStars: 0,
                requiredSilverStars: 0
            ))
        } else if args.contains("-UITestOpenElementsGame") {
            _activeGameItem = State(initialValue: GameItem(
                id: "14_1",
                gameType: .chemNames,
                level: .easy,
                requiredGoldStars: 0,
                requiredSilverStars: 0
            ))
        } else if args.contains("-UITestOpenMultiplicationGame") {
            _activeGameItem = State(initialValue: GameItem(
                id: "2_1",
                gameType: .multiplication,
                level: .easy,
                requiredGoldStars: 0,
                requiredSilverStars: 0
            ))
        } else if let customItem = Self.parseUITestGameItem(from: args) {
            _activeGameItem = State(initialValue: customItem)
        }
    }

    private static func parseUITestGameItem(from args: [String]) -> GameItem? {
        let prefix = "-UITestOpenGame="
        guard let arg = args.first(where: { $0.hasPrefix(prefix) }) else { return nil }
        let value = String(arg.dropFirst(prefix.count))
        let parts = value.split(separator: "_")
        guard parts.count == 2,
              let typeRaw = Int(parts[0]),
              let levelRaw = Int(parts[1]),
              let gameType = GameType(rawValue: typeRaw),
              let level = GameLevel(rawValue: levelRaw) else {
            return nil
        }
        return GameItem(
            id: "\(typeRaw)_\(levelRaw)",
            gameType: gameType,
            level: level,
            requiredGoldStars: 0,
            requiredSilverStars: 0
        )
    }

    var body: some View {
        ZStack {
            mainMenuContentView
                #if !os(visionOS)
                .disabled(activeGameItem != nil)
                .accessibilityHidden(activeGameItem != nil)
                #endif

            #if !os(visionOS)
            if let game = activeGameItem {
                GameView(
                    gameType: game.gameType,
                    level: game.level,
                    onDismiss: {
                        let playedId = activeGameItem?.id
                        let playedType = activeGameItem?.gameType
                        let playedLevel = activeGameItem?.level
                        withAnimation(.easeInOut(duration: 0.25)) {
                            activeGameItem = nil
                        }
                        if let playedType = playedType {
                            viewModel.revealGame(gameType: playedType)
                        }
                        if displayMode == .grid {
                            if let playedType = playedType {
                                viewModel.expandedGameType = playedType
                                DispatchQueue.main.async {
                                    scrollToGameType = playedType
                                }
                            }
                        } else {
                            if let selLevel = viewModel.selectedLevel, let playedLevel = playedLevel, selLevel != playedLevel {
                                viewModel.selectedLevel = playedLevel
                            }
                            if let playedId = playedId {
                                viewModel.expandedGameId = playedId
                                DispatchQueue.main.async {
                                    scrollToGameId = playedId
                                }
                            }
                        }
                    }
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .trailing)))
                .zIndex(1)
            }
            #endif
        }
        .onAppear {
            handleUITestLaunchArguments()
            #if os(visionOS)
            if let game = activeGameItem {
                startSpatialSession(for: game)
            } else if let played = spatialCoordinator.lastPlayedGame {
                viewModel.loadUserScores()
                scrollBackToPlayedGame(played)
                spatialCoordinator.lastPlayedGame = nil
            }
            #endif
        }
        #if os(visionOS)
        .onChange(of: activeGameItem?.id) { newId in
            if let game = activeGameItem, newId != nil {
                startSpatialSession(for: game)
            }
        }
        #endif
    }

    #if os(visionOS)
    private func startSpatialSession(for game: GameItem) {
        guard !spatialCoordinator.isTransitioningSpace else { return }
        spatialCoordinator.isTransitioningSpace = true
        spatialCoordinator.startGame(game)

        Task {
            defer { spatialCoordinator.isTransitioningSpace = false }
            if spatialCoordinator.isImmersiveSpaceOpen {
                activeGameItem = nil
                dismissWindow(id: SpatialGameCoordinator.mainWindowID)
                return
            }

            let result = await openImmersiveSpace(id: SpatialGameCoordinator.immersiveSpaceID)
            switch result {
            case .opened:
                spatialCoordinator.isImmersiveSpaceOpen = true
                activeGameItem = nil
                dismissWindow(id: SpatialGameCoordinator.mainWindowID)
            case .userCancelled, .error:
                spatialCoordinator.endGame()
                activeGameItem = nil
            @unknown default:
                spatialCoordinator.endGame()
                activeGameItem = nil
            }
        }
    }

    private func scrollBackToPlayedGame(_ playedGame: GameItem) {
        viewModel.revealGame(gameType: playedGame.gameType)
        if displayMode == .grid {
            viewModel.expandedGameType = playedGame.gameType
            DispatchQueue.main.async {
                scrollToGameType = playedGame.gameType
            }
        } else {
            if let selLevel = viewModel.selectedLevel, selLevel != playedGame.level {
                viewModel.selectedLevel = playedGame.level
            }
            viewModel.expandedGameId = playedGame.id
            DispatchQueue.main.async {
                scrollToGameId = playedGame.id
            }
        }
    }
    #endif

    private func handleUITestLaunchArguments() {
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-UITestOpenStreak") {
            selectedTab = .streak
        } else if args.contains("-UITestOpenProgressFlags") {
            selectedTab = .progress
            selectedProgressCategory = .flags
        } else if args.contains("-UITestOpenFlagsGame") {
            activeGameItem = GameItem(
                id: "15_1",
                gameType: .flags,
                level: .easy,
                requiredGoldStars: 0,
                requiredSilverStars: 0
            )
        } else if args.contains("-UITestOpenElementsGame") {
            activeGameItem = GameItem(
                id: "14_1",
                gameType: .chemNames,
                level: .easy,
                requiredGoldStars: 0,
                requiredSilverStars: 0
            )
        } else if args.contains("-UITestOpenMultiplicationGame") {
            activeGameItem = GameItem(
                id: "2_1",
                gameType: .multiplication,
                level: .easy,
                requiredGoldStars: 0,
                requiredSilverStars: 0
            )
        } else if let customItem = Self.parseUITestGameItem(from: args) {
            activeGameItem = customItem
        }
    }

    // MARK: - Main Menu Layout
    private var mainMenuContentView: some View {
        platformTabView
            .sheet(isPresented: $isShowingStore) {
                StoreView()
                    #if os(macOS)
                    .frame(minWidth: 640, idealWidth: 700, minHeight: 700, idealHeight: 780)
                    #elseif os(tvOS)
                    .frame(minWidth: 1100, idealWidth: 1300, maxWidth: 1500, minHeight: 800, idealHeight: 900, maxHeight: 1000)
                    #endif
            }
            .sheet(item: $pendingSignGameItem) { signGame in
                TrafficSignPickerSheet(
                    game: signGame,
                    onStart: { _ in
                        pendingSignGameItem = nil
                        DispatchQueue.main.async {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                activeGameItem = signGame
                            }
                        }
                    },
                    onCancel: {
                        pendingSignGameItem = nil
                    }
                )
                #if os(macOS)
                .frame(minWidth: 500, idealWidth: 540, minHeight: 460, idealHeight: 500)
                #elseif os(tvOS)
                .frame(minWidth: 960, idealWidth: 1100, minHeight: 680, idealHeight: 740)
                #endif
            }
            .sheet(item: $pendingDrivingSideGameItem) { drivingGame in
                DrivingSidePickerSheet(
                    game: drivingGame,
                    onStart: { _ in
                        pendingDrivingSideGameItem = nil
                        DispatchQueue.main.async {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                activeGameItem = drivingGame
                            }
                        }
                    },
                    onCancel: {
                        pendingDrivingSideGameItem = nil
                    }
                )
                #if os(macOS)
                .frame(minWidth: 500, idealWidth: 540, minHeight: 440, idealHeight: 480)
                #elseif os(tvOS)
                .frame(minWidth: 960, idealWidth: 1100, minHeight: 660, idealHeight: 720)
                #endif
            }
    }

    @ViewBuilder
    private var platformTabView: some View {
        #if os(iOS)
        if #available(iOS 26.0, *) {
            modernTabView
                .tabBarMinimizeBehavior(.onScrollDown)
        } else if #available(iOS 18.0, *) {
            modernTabView
        } else {
            legacyTabView
        }
        #elseif os(macOS)
        if #available(macOS 15.0, *) {
            modernTabView
                .tabViewStyle(.sidebarAdaptable)
        } else {
            legacyMacOSSidebarView
        }
        #elseif os(tvOS)
        if #available(tvOS 18.0, *) {
            modernTabView
        } else {
            legacyTabView
        }
        #else
        modernTabView
        #endif
    }

    @available(iOS 18.0, macOS 15.0, tvOS 18.0, visionOS 2.0, *)
    private var modernTabView: some View {
        TabView(selection: $selectedTab) {
            Tab(MainTab.games.titleKey, systemImage: MainTab.games.iconName, value: MainTab.games) {
                gamesTabContent
                    .background(FunColors.bgColor.ignoresSafeArea())
            }

            Tab(MainTab.progress.titleKey, systemImage: MainTab.progress.iconName, value: MainTab.progress) {
                ProgressGridView(
                    selectedCategory: $selectedProgressCategory,
                    selectedFilter: $selectedProgressFilter
                )
            }

            Tab(MainTab.streak.titleKey, systemImage: MainTab.streak.iconName, value: MainTab.streak) {
                StreakView()
            }

            Tab(MainTab.profile.titleKey, systemImage: MainTab.profile.iconName, value: MainTab.profile) {
                ProfileView()
            }

            Tab(MainTab.settings.titleKey, systemImage: MainTab.settings.iconName, value: MainTab.settings) {
                SettingsView()
            }
        }
        .tint(selectedTab.accentColor)
    }

    #if os(iOS) || os(tvOS)
    private var legacyTabView: some View {
        TabView(selection: $selectedTab) {
            gamesTabContent
                .background(FunColors.bgColor.ignoresSafeArea())
                .tabItem {
                    Label(MainTab.games.titleKey, systemImage: MainTab.games.iconName)
                }
                .tag(MainTab.games)

            ProgressGridView(
                selectedCategory: $selectedProgressCategory,
                selectedFilter: $selectedProgressFilter
            )
            .tabItem {
                Label(MainTab.progress.titleKey, systemImage: MainTab.progress.iconName)
            }
            .tag(MainTab.progress)

            StreakView()
                .tabItem {
                    Label(MainTab.streak.titleKey, systemImage: MainTab.streak.iconName)
                }
                .tag(MainTab.streak)

            ProfileView()
                .tabItem {
                    Label(MainTab.profile.titleKey, systemImage: MainTab.profile.iconName)
                }
                .tag(MainTab.profile)

            SettingsView()
                .tabItem {
                    Label(MainTab.settings.titleKey, systemImage: MainTab.settings.iconName)
                }
                .tag(MainTab.settings)
        }
        .tint(selectedTab.accentColor)
    }
    #endif

    #if os(macOS)
    private var legacyMacOSSidebarView: some View {
        NavigationSplitView {
            List(
                MainTab.allCases,
                selection: Binding<MainTab?>(
                    get: { selectedTab },
                    set: { if let tab = $0 { selectedTab = tab } }
                )
            ) { tab in
                Label(tab.titleKey, systemImage: tab.iconName)
                    .tag(tab)
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 210, max: 260)
        } detail: {
            switch selectedTab {
            case .games:
                gamesTabContent
                    .background(FunColors.bgColor.ignoresSafeArea())
            case .progress:
                ProgressGridView(
                    selectedCategory: $selectedProgressCategory,
                    selectedFilter: $selectedProgressFilter
                )
            case .streak:
                StreakView()
            case .profile:
                ProfileView()
            case .settings:
                SettingsView()
            }
        }
        .tint(selectedTab.accentColor)
    }
    #endif

    private func requestStartGame(_ game: GameItem) {
        if game.isUnlocked {
            if game.gameType.usesTrafficSigns {
                pendingSignGameItem = game
            } else if game.gameType.usesDrivingHandedness {
                pendingDrivingSideGameItem = game
            } else {
                withAnimation(.easeInOut(duration: 0.25)) {
                    activeGameItem = game
                }
            }
        } else if game.isPurchaseGated {
            isShowingStore = true
        }
    }

    // MARK: - Games Tab Content
    @ViewBuilder
    private var gamesTabContent: some View {
        if displayMode == .grid {
            GameGridView(
                sections: viewModel.categorizedGameGroups,
                selectedCategory: viewModel.selectedCategory,
                expandedGameType: viewModel.expandedGameType,
                totalGoldStars: viewModel.totalGoldStars,
                scrollToGameType: $scrollToGameType,
                isCategoryCollapsed: { category in
                    viewModel.isCategoryCollapsed(category)
                },
                onToggleCategoryCollapse: { category in
                    viewModel.toggleCategoryCollapse(category)
                },
                onToggleExpand: { gameType in
                    viewModel.toggleGridExpand(gameType: gameType)
                },
                onPlay: { game in
                    requestStartGame(game)
                },
                onOpenStore: {
                    isShowingStore = true
                },
                onShowProgressGrid: { category in
                    selectedProgressCategory = category
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = .progress
                    }
                },
                header: {
                    VStack(spacing: 0) {
                        gamesScrollableHeader
                        GameCategoryChipBar(
                            selectedCategory: viewModel.selectedCategory,
                            horizontalPadding: gamesHeaderHorizontalPadding,
                            onSelect: { category in
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    viewModel.selectCategory(category)
                                }
                            }
                        )
                        .padding(.top, 8)
                    }
                }
            )
        } else {
            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(spacing: 0) {
                        gamesScrollableHeader

                        GameCategoryChipBar(
                            selectedCategory: viewModel.selectedCategory,
                            horizontalPadding: gamesHeaderHorizontalPadding,
                            onSelect: { category in
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    viewModel.selectCategory(category)
                                }
                            }
                        )
                        .padding(.top, 8)

                        levelSelectorBar
                            .padding(.top, 2)

                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.categorizedFilteredGames) { section in
                                let collapsed = viewModel.isCategoryCollapsed(section.category)

                                VStack(spacing: 12) {
                                    GameCategorySectionHeader(
                                        category: section.category,
                                        itemCount: section.games.count,
                                        earnedGoldStars: section.earnedGoldStars,
                                        totalGoldStars: section.totalPossibleGoldStars,
                                        isCollapsed: collapsed,
                                        isCollapsible: viewModel.selectedCategory == nil,
                                        onToggleCollapse: {
                                            withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                                                viewModel.toggleCategoryCollapse(section.category)
                                            }
                                        }
                                    )

                                    if !collapsed {
                                        ForEach(section.games) { game in
                                            GameRowView(
                                                game: game,
                                                isExpanded: viewModel.expandedGameId == game.id,
                                                rawGoldStars: viewModel.totalGoldStars,
                                                onTap: {
                                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                                        viewModel.toggleExpand(gameId: game.id)
                                                    }
                                                },
                                                onPlay: {
                                                    requestStartGame(game)
                                                },
                                                onShowProgressGrid: {
                                                    selectedProgressCategory = categoryForGameType(game.gameType)
                                                    withAnimation(.easeInOut(duration: 0.2)) {
                                                        selectedTab = .progress
                                                    }
                                                }
                                            )
                                            .id(game.id)
                                        }
                                    }
                                }
                                .id("list_category_section_\(section.category.rawValue)")
                                #if os(tvOS)
                                .focusSection()
                                #endif
                            }
                        }
                        .padding(.horizontal, gamesHeaderHorizontalPadding)
                        .padding(.top, 8)
                        .padding(.bottom, 24)
                    }
                }
                .onScrollTargetChange(of: scrollToGameId) { targetId in
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            scrollProxy.scrollTo(targetId, anchor: .center)
                        }
                        scrollToGameId = nil
                    }
                }
            }
        }
    }

    private var gamesHeaderHorizontalPadding: CGFloat {
        #if os(tvOS)
        return 36
        #else
        return 16
        #endif
    }

    // MARK: - Scrollable Games Top Header
    private var gamesScrollableHeader: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Text(LocalizedStringKey("nav_app_title"))
                    .font(.title2.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer(minLength: 8)
            }

            starsSummaryCardContent
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(FunColors.bgColor2)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                )
        }
        .padding(.horizontal, gamesHeaderHorizontalPadding)
        .padding(.top, 12)
    }

    // MARK: - Level Selector Horizontal Bar
    private var levelSelectorBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(GameLevel.allCases) { lvl in
                    FilterChip(
                        title: lvl.title,
                        isSelected: viewModel.selectedLevel == lvl,
                        action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                viewModel.selectedLevel = (viewModel.selectedLevel == lvl ? nil : lvl)
                            }
                        }
                    )
                }
            }
            .padding(.horizontal, gamesHeaderHorizontalPadding)
            .padding(.vertical, 8)
        }
        #if os(tvOS)
        .focusSection()
        #endif
    }

    // MARK: - Stars & Score Summary Card Content
    @ViewBuilder
    private var starsSummaryCardContent: some View {
        if #available(iOS 16.0, macOS 13.0, tvOS 16.0, *) {
            ViewThatFits(in: .horizontal) {
                // 1. Full Summary (with text labels) when enough horizontal space exists
                starsSummaryContent(showLabels: true)

                // 2. Compact Summary (stars + number, total points only) when space is constrained
                starsSummaryContent(showLabels: false)
            }
        } else {
            HorizontalFitFallback(
                full: starsSummaryContent(showLabels: true),
                compact: starsSummaryContent(showLabels: false)
            )
        }
    }

    @ViewBuilder
    private func starsSummaryContent(showLabels: Bool) -> some View {
        HStack(spacing: showLabels ? 16 : 12) {
            // Total Gold Stars
            HStack(spacing: 6) {
                Image(systemName: "star.circle.fill")
                    .font(.title2)
                    .foregroundColor(.yellow)

                if showLabels {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text("\(viewModel.totalGoldStars)")
                                .font(.headline)
                                .foregroundColor(.primary)

                            if viewModel.isStarLimitReached {
                                Image(systemName: "lock.fill")
                                    .font(.caption.bold())
                                    .foregroundColor(.orange)
                            }
                        }
                        Text(LocalizedStringKey("footer_gold_stars"))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                } else {
                    HStack(spacing: 3) {
                        Text("\(viewModel.totalGoldStars)")
                            .font(.headline)
                            .foregroundColor(.primary)

                        if viewModel.isStarLimitReached {
                            Image(systemName: "lock.fill")
                                .font(.caption2.bold())
                                .foregroundColor(.orange)
                        }
                    }
                }
            }

            Spacer(minLength: 8)

            // Total Silver / Cumulative Stars
            HStack(spacing: 6) {
                Image(systemName: "star.fill")
                    .font(.title2)
                    .foregroundColor(.gray)

                if showLabels {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(viewModel.totalSilverStars)")
                            .font(.headline)
                            .foregroundColor(.primary)
                        Text(LocalizedStringKey("footer_silver_stars"))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                } else {
                    Text("\(viewModel.totalSilverStars)")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
            }

            Spacer(minLength: 8)

            // Total Score Counter
            if showLabels {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(Int(viewModel.totalScore))")
                        .font(.title3.bold())
                        .foregroundColor(.blue)
                    Text(LocalizedStringKey("footer_total_score"))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "trophy.fill")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                    Text("\(Int(viewModel.totalScore))")
                        .font(.headline.bold())
                        .foregroundColor(.blue)
                }
            }
        }
    }

    private func categoryForGameType(_ gameType: GameType) -> ProgressCategory {
        gameType.progressCategory ?? .addition
    }
}

// MARK: - Filter Chip Component
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.bold())
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color.secondary.opacity(0.12))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
        .buttonStyle(FunActionButtonStyle())
        .accessibilityIdentifier("filter_chip_\(title)")
    }
}



// MARK: - Helper Status Pill
struct StatusPill: View {
    let title: String
    let value: String
    let color: Color
    let iconName: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: iconName)
                .font(.caption)
                .foregroundColor(color)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Text(value)
                    .font(.caption.bold())
                    .foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.12))
        .cornerRadius(8)
    }
}

private struct ContainerWidthPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private struct FullContentWidthPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

/// Measures whether the full horizontal footer fits within the available width on iOS versions prior to 16.0.
private struct HorizontalFitFallback<Full: View, Compact: View>: View {
    let full: Full
    let compact: Compact

    @State private var containerWidth: CGFloat = 0
    @State private var fullIdealWidth: CGFloat = 0

    private var showsFull: Bool {
        containerWidth == 0 || fullIdealWidth == 0 || fullIdealWidth <= containerWidth
    }

    var body: some View {
        ZStack {
            if showsFull {
                full
            } else {
                compact
            }
        }
        .frame(maxWidth: .infinity)
        .background(
            GeometryReader { proxy in
                Color.clear
                    .preference(key: ContainerWidthPreferenceKey.self, value: proxy.size.width)
            }
        )
        .background(
            full
                .fixedSize(horizontal: true, vertical: false)
                .hidden()
                .accessibilityHidden(true)
                .allowsHitTesting(false)
                .background(
                    GeometryReader { proxy in
                        Color.clear
                            .preference(key: FullContentWidthPreferenceKey.self, value: proxy.size.width)
                    }
                )
        )
        .onPreferenceChange(ContainerWidthPreferenceKey.self) { containerWidth = $0 }
        .onPreferenceChange(FullContentWidthPreferenceKey.self) { fullIdealWidth = $0 }
    }
}

fileprivate extension View {
    @ViewBuilder
    func onScrollTargetChange(of id: String?, action: @escaping (String) -> Void) -> some View {
        if #available(iOS 17.0, macOS 14.0, tvOS 17.0, *) {
            self.onChange(of: id) { _, newId in
                if let newId = newId {
                    action(newId)
                }
            }
        } else {
            self.onChange(of: id) { newId in
                if let newId = newId {
                    action(newId)
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Compact Phone preview (Bottom tab bar & compact stars summary)
            ContentView()
                .previewDisplayName("Compact iPhone (Bottom Tab Bar)")
                .previewLayout(.fixed(width: 393, height: 852))

            // Wide iPad/Mac preview (Bottom tab bar & labeled stars summary)
            ContentView()
                .previewDisplayName("Wide Screen (Bottom Tab Bar)")
                .previewLayout(.fixed(width: 820, height: 1180))
        }
    }
}
