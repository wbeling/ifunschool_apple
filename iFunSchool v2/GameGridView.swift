//
//  GameGridView.swift
//  iFunSchool
//
//  Created by Wojciech Beling on 14/11/2026.
//  Copyright © 2026 Beling.pl. All rights reserved.
//

import SwiftUI

// MARK: - Category Filter Chip Bar
struct GameCategoryChipBar: View {
    let selectedCategory: GameCategory?
    let horizontalPadding: CGFloat
    let onSelect: (GameCategory?) -> Void

    private func chipId(for category: GameCategory?) -> String {
        category?.rawValue ?? "all"
    }

    var body: some View {
        ScrollViewReader { scrollProxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    // "All" chip
                    Button(action: { onSelect(nil) }) {
                        HStack(spacing: 6) {
                            Image(systemName: "square.grid.2x2.fill")
                                .font(.subheadline)
                            Text(LocalizedStringKey("category_all"))
                                .font(.subheadline.bold())
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(selectedCategory == nil ? Color.blue : Color.secondary.opacity(0.12))
                        .foregroundColor(selectedCategory == nil ? .white : .primary)
                        .cornerRadius(20)
                    }
                    .buttonStyle(FunActionButtonStyle(cornerRadius: 20))
                    .id(chipId(for: nil))
                    .accessibilityIdentifier("category_chip_all")

                    ForEach(GameCategory.allCases) { category in
                        let isSelected = (selectedCategory == category)
                        Button(action: { onSelect(category) }) {
                            HStack(spacing: 6) {
                                Image(systemName: category.systemIcon)
                                    .font(.subheadline)
                                    .foregroundColor(isSelected ? .white : category.color)
                                Text(category.title)
                                    .font(.subheadline.bold())
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(isSelected ? category.color : Color.secondary.opacity(0.12))
                            .foregroundColor(isSelected ? .white : .primary)
                            .cornerRadius(20)
                        }
                        .buttonStyle(FunActionButtonStyle(cornerRadius: 20))
                        .id(chipId(for: category))
                        .accessibilityIdentifier("category_chip_\(category.rawValue)")
                    }
                }
                .padding(.horizontal, horizontalPadding)
                .padding(.vertical, 6)
            }
            .onChange(of: selectedCategory) { newCategory in
                withAnimation(.easeInOut(duration: 0.2)) {
                    scrollProxy.scrollTo(chipId(for: newCategory), anchor: .center)
                }
            }
        }
        #if os(tvOS)
        .focusSection()
        #endif
    }
}

// MARK: - Category Section Header
struct GameCategorySectionHeader: View {
    let category: GameCategory
    let itemCount: Int
    let earnedGoldStars: Int?
    let totalGoldStars: Int?
    let isCollapsed: Bool
    let isCollapsible: Bool
    let onToggleCollapse: () -> Void

    private var iconSize: CGFloat {
        #if os(tvOS)
        return 48
        #else
        return 32
        #endif
    }

    private var headerContent: some View {
        let earned = earnedGoldStars ?? 0
        let total = totalGoldStars ?? 0
        let masteryTier = CategoryMasteryTier.tier(earned: earned, total: total)
        let progress: CGFloat = total > 0 ? CGFloat(min(1.0, Double(earned) / Double(total))) : 0

        return VStack(spacing: 8) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9)
                        .fill(category.color.opacity(0.16))
                        .frame(width: iconSize, height: iconSize)

                    Image(systemName: category.systemIcon)
                        .font(iconFont)
                        .foregroundColor(category.color)
                }

                Text(category.title)
                    .font(titleFont)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text("\(itemCount)")
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.secondary.opacity(0.12)))

                if let iconName = masteryTier.iconName, let tierTitle = masteryTier.title {
                    HStack(spacing: 3) {
                        Image(systemName: iconName)
                            .font(.caption2.bold())
                        Text(tierTitle)
                            .font(.caption2.bold())
                            .lineLimit(1)
                    }
                    .foregroundColor(masteryTier == .master ? .orange : masteryTier.color)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(masteryTier.color.opacity(masteryTier == .master ? 0.22 : 0.16)))
                }

                Spacer(minLength: 8)

                if total > 0 {
                    HStack(spacing: 3) {
                        Image(systemName: "star.circle.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                        Text("\(earned)/\(total)")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                    }
                }

                if isCollapsible {
                    Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
                        .font(.subheadline.bold())
                        .foregroundColor(.secondary)
                        .padding(.trailing, 2)
                }
            }

            if total > 0 {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.secondary.opacity(0.14))
                        Capsule()
                            .fill(masteryTier == .master ? Color.yellow : category.color)
                            .frame(width: progress > 0 ? max(4, geo.size.width * progress) : 0)
                    }
                }
                .frame(height: 4)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(FunColors.bgColor2.opacity(0.75))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(category.color.opacity(0.22), lineWidth: 1)
        )
        .contentShape(Rectangle())
    }

    private var iconFont: Font {
        #if os(tvOS)
        return .title3.bold()
        #else
        return .subheadline.bold()
        #endif
    }

    private var titleFont: Font {
        #if os(tvOS)
        return .title2.bold()
        #else
        return .title3.bold()
        #endif
    }

    var body: some View {
        if isCollapsible {
            Button(action: onToggleCollapse) {
                headerContent
            }
            .buttonStyle(FunRowButtonStyle())
            .accessibilityIdentifier("category_header_\(category.rawValue)")
        } else {
            headerContent
                .accessibilityIdentifier("category_header_\(category.rawValue)")
        }
    }
}

struct GameGridView<Header: View>: View {
    let sections: [GameCategorySection]
    let selectedCategory: GameCategory?
    let expandedGameType: GameType?
    let totalGoldStars: Int
    @Binding var scrollToGameType: GameType?
    let isCategoryCollapsed: (GameCategory) -> Bool
    let onToggleCategoryCollapse: (GameCategory) -> Void
    let onToggleExpand: (GameType) -> Void
    let onPlay: (GameItem) -> Void
    let onOpenStore: () -> Void
    let onShowProgressGrid: (ProgressCategory) -> Void
    let header: Header

    init(
        sections: [GameCategorySection],
        selectedCategory: GameCategory?,
        expandedGameType: GameType?,
        totalGoldStars: Int,
        scrollToGameType: Binding<GameType?>,
        isCategoryCollapsed: @escaping (GameCategory) -> Bool,
        onToggleCategoryCollapse: @escaping (GameCategory) -> Void,
        onToggleExpand: @escaping (GameType) -> Void,
        onPlay: @escaping (GameItem) -> Void,
        onOpenStore: @escaping () -> Void,
        onShowProgressGrid: @escaping (ProgressCategory) -> Void,
        @ViewBuilder header: () -> Header
    ) {
        self.sections = sections
        self.selectedCategory = selectedCategory
        self.expandedGameType = expandedGameType
        self.totalGoldStars = totalGoldStars
        self._scrollToGameType = scrollToGameType
        self.isCategoryCollapsed = isCategoryCollapsed
        self.onToggleCategoryCollapse = onToggleCategoryCollapse
        self.onToggleExpand = onToggleExpand
        self.onPlay = onPlay
        self.onOpenStore = onOpenStore
        self.onShowProgressGrid = onShowProgressGrid
        self.header = header()
    }

    #if os(tvOS)
    @FocusState private var focusedTileType: GameType?
    #endif
    @FocusState private var focusedExpandedItemId: String?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    #if os(tvOS)
    @ScaledMetric(relativeTo: .headline) private var tvMinTileWidth: CGFloat = 240
    #elseif os(macOS)
    @ScaledMetric(relativeTo: .headline) private var compactMinTileWidth: CGFloat = 98
    @ScaledMetric(relativeTo: .headline) private var regularMinTileWidth: CGFloat = 145
    #else
    @ScaledMetric(relativeTo: .subheadline) private var compactMinTileWidth: CGFloat = 98
    @ScaledMetric(relativeTo: .subheadline) private var regularMinTileWidth: CGFloat = 145
    #endif
    @State private var containerWidth: CGFloat = 0

    private var defaultContainerWidth: CGFloat {
        #if os(tvOS)
        return 1920
        #elseif os(iOS)
        return 390
        #else
        return 900
        #endif
    }

    private var horizontalPadding: CGFloat {
        #if os(tvOS)
        return 36
        #else
        return 16
        #endif
    }

    private var colSpacing: CGFloat {
        #if os(tvOS)
        return 20
        #else
        return 12
        #endif
    }

    private var rowSpacing: CGFloat {
        #if os(tvOS)
        return 24
        #else
        return 14
        #endif
    }

    private var sectionSpacing: CGFloat {
        #if os(tvOS)
        return 32
        #else
        return 22
        #endif
    }

    var body: some View {
        let effectiveWidth = containerWidth > 0 ? containerWidth : defaultContainerWidth
        let colCount = columnCount(for: effectiveWidth)
        let useCompactRowLayout = shouldUseCompactRowLayout(for: effectiveWidth)

        ScrollViewReader { scrollProxy in
            ScrollView {
                VStack(spacing: 0) {
                    header

                    LazyVStack(spacing: sectionSpacing) {
                        ForEach(sections) { section in
                            let collapsed = isCategoryCollapsed(section.category)
                            let rows = chunkedGroups(section.groups, size: colCount)

                            VStack(spacing: rowSpacing) {
                                GameCategorySectionHeader(
                                    category: section.category,
                                    itemCount: section.groups.count,
                                    earnedGoldStars: section.earnedGoldStars,
                                    totalGoldStars: section.totalPossibleGoldStars,
                                    isCollapsed: collapsed,
                                    isCollapsible: selectedCategory == nil,
                                    onToggleCollapse: {
                                        withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                                            onToggleCategoryCollapse(section.category)
                                        }
                                    }
                                )

                                if !collapsed {
                                    ForEach(Array(rows.enumerated()), id: \.offset) { rowIndex, rowGroups in
                                        VStack(spacing: 12) {
                                            HStack(alignment: .top, spacing: colSpacing) {
                                                ForEach(rowGroups) { group in
                                                    GameGridTileView(
                                                        group: group,
                                                        isExpanded: expandedGameType == group.gameType,
                                                        onTap: {
                                                            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                                                onToggleExpand(group.gameType)
                                                            }
                                                        }
                                                    )
                                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                    .id("grid_tile_\(group.gameType.rawValue)")
                                                    #if os(tvOS)
                                                    .focused($focusedTileType, equals: group.gameType)
                                                    #endif
                                                }

                                                // Pad incomplete last row so all grid cells share equal width
                                                if rowGroups.count < colCount {
                                                    ForEach(0..<(colCount - rowGroups.count), id: \.self) { _ in
                                                        Color.clear
                                                            .frame(height: 1)
                                                            .frame(maxWidth: .infinity)
                                                    }
                                                }
                                            }
                                            .fixedSize(horizontal: false, vertical: true)

                                            if let expandedGroup = rowGroups.first(where: { $0.gameType == expandedGameType }) {
                                                GameGridExpandedDetailView(
                                                    group: expandedGroup,
                                                    totalGoldStars: totalGoldStars,
                                                    isCompactRowLayout: useCompactRowLayout,
                                                    focusedExpandedItemId: $focusedExpandedItemId,
                                                    onClose: {
                                                        #if os(tvOS)
                                                        let closingType = expandedGroup.gameType
                                                        #endif
                                                        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                                            onToggleExpand(expandedGroup.gameType)
                                                        }
                                                        #if os(tvOS)
                                                        DispatchQueue.main.async {
                                                            focusedTileType = closingType
                                                        }
                                                        #endif
                                                    },
                                                    onPlay: onPlay,
                                                    onOpenStore: onOpenStore,
                                                    onShowProgressGrid: onShowProgressGrid
                                                )
                                                .id("grid_expanded_\(expandedGroup.gameType.rawValue)")
                                                .transition(.opacity.combined(with: .move(edge: .top)))
                                            }
                                        }
                                        .id("grid_row_\(section.category.rawValue)_\(rowIndex)")
                                    }
                                }
                            }
                            .id("category_section_\(section.category.rawValue)")
                            #if os(tvOS)
                            .focusSection()
                            #endif
                        }
                    }
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
            }
            // we need to support iOS 16.7
            .onChange(of: expandedGameType) { newType in
                guard let newType = newType else { return }
                #if os(tvOS)
                let firstItemId = sections
                    .flatMap(\.groups)
                    .first(where: { $0.gameType == newType })?
                    .levels
                    .first(where: { $0.hasGridActionButton })?
                    .id
                #endif
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        scrollProxy.scrollTo("grid_expanded_\(newType.rawValue)", anchor: .center)
                    }
                    #if os(tvOS)
                    if let firstItemId = firstItemId, expandedGameType == newType {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                            if expandedGameType == newType {
                                focusedExpandedItemId = firstItemId
                            }
                        }
                    }
                    #endif
                }
            }
            // we need to support iOS 16.7
            .onChange(of: scrollToGameType) { targetType in
                guard let targetType = targetType else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        scrollProxy.scrollTo("grid_expanded_\(targetType.rawValue)", anchor: .center)
                    }
                    scrollToGameType = nil
                }
            }
        }
        .background(
            GeometryReader { proxy in
                Color.clear
                    .preference(key: GameGridWidthPreferenceKey.self, value: proxy.size.width)
            }
        )
        .onPreferenceChange(GameGridWidthPreferenceKey.self) { width in
            if width > 0 && abs(width - containerWidth) > 0.5 {
                containerWidth = width
            }
        }
    }

    private func columnCount(for totalWidth: CGFloat) -> Int {
        let availableWidth = max(totalWidth - (horizontalPadding * 2), 200)
        #if os(tvOS)
        let minColumns = dynamicTypeSize.isAccessibilitySize ? 2 : (dynamicTypeSize > .large ? 3 : 4)
        let rawCount = Int((availableWidth + colSpacing) / (tvMinTileWidth + colSpacing))
        return min(max(rawCount, minColumns), 6)
        #else
        if totalWidth < 550 {
            let minColumns = dynamicTypeSize.isAccessibilitySize ? 1 : (dynamicTypeSize > .large ? 2 : 3)
            let rawCount = Int((availableWidth + colSpacing) / (compactMinTileWidth + colSpacing))
            return min(max(rawCount, minColumns), 4)
        } else {
            let minColumns = dynamicTypeSize.isAccessibilitySize ? 2 : (dynamicTypeSize > .large ? 3 : 4)
            let rawCount = Int((availableWidth + colSpacing) / (regularMinTileWidth + colSpacing))
            return min(max(rawCount, minColumns), 6)
        }
        #endif
    }

    private func shouldUseCompactRowLayout(for totalWidth: CGFloat) -> Bool {
        #if os(tvOS)
        return false
        #else
        return totalWidth < 550 || dynamicTypeSize.isAccessibilitySize
        #endif
    }

    private func chunkedGroups(_ array: [GameGroup], size: Int) -> [[GameGroup]] {
        guard size > 0 else { return [array] }
        return stride(from: 0, to: array.count, by: size).map {
            Array(array[$0..<min($0 + size, array.count)])
        }
    }
}

// MARK: - Grid Icon Tile
struct GameGridTileView: View {
    let group: GameGroup
    let isExpanded: Bool
    let onTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    #if os(tvOS)
    @ScaledMetric(relativeTo: .headline) private var fallbackMinTitleHeight: CGFloat = 92
    #elseif os(macOS)
    @ScaledMetric(relativeTo: .headline) private var fallbackMinTitleHeight: CGFloat = 34
    #else
    @ScaledMetric(relativeTo: .subheadline) private var fallbackMinTitleHeight: CGFloat = 40
    #endif

    private var iconSize: CGFloat {
        #if os(tvOS)
        return 112
        #else
        return 52
        #endif
    }

    private var iconCornerRadius: CGFloat {
        #if os(tvOS)
        return 26
        #else
        return 14
        #endif
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                // Game Icon + optional Gold-Star Crown indicator
                ZStack(alignment: .topTrailing) {
                    ZStack {
                        CategoryIconBackground(
                            color: group.gameType.categoryColor,
                            cornerRadius: iconCornerRadius
                        )
                        .frame(width: iconSize, height: iconSize)

                        Image(systemName: group.gameType.systemIcon)
                            .font(iconSymbolFont)
                            .foregroundColor(.white)
                    }

                    if let crownLevel = group.highestGoldStarLevel {
                        Image(systemName: "crown.fill")
                            .font(.system(size: crownBadgeIconSize, weight: .bold))
                            .foregroundColor(crownLevel == .godlike ? .yellow : .white)
                            .padding(crownBadgePadding)
                            .background(Circle().fill(crownLevel.badgeColor))
                            .overlay(
                                Circle().stroke(
                                    crownLevel == .godlike ? Color.yellow.opacity(0.85) : FunColors.bgColor2,
                                    lineWidth: crownBadgeBorderWidth
                                )
                            )
                            .offset(x: 6, y: -6)
                    }
                }
                .padding(.top, 2)

                // Game Title
                titleView
                    .frame(maxHeight: .infinity, alignment: .center)

                // 6-Segment Mini Difficulty Indicator
                HStack(spacing: 3) {
                    ForEach(group.levels) { item in
                        segmentView(for: item)
                    }
                }
                .padding(.horizontal, 4)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(
            FunGridTileButtonStyle(
                isSelected: isExpanded,
                accentColor: group.gameType.categoryColor
            )
        )
        .accessibilityIdentifier("grid_tile_\(group.gameType.rawValue)")
    }

    @ViewBuilder
    private func segmentView(for item: GameItem) -> some View {
        let segmentHeight: CGFloat = {
            #if os(tvOS)
            return 7
            #else
            return 5
            #endif
        }()

        let baseColor: Color = {
            if item.level == .godlike {
                return colorScheme == .dark ? Color.yellow : Color.black
            }
            return item.level.badgeColor
        }()

        switch item.gameStatus {
        case .locked:
            Capsule()
                .fill(Color.gray.opacity(0.22))
                .frame(height: segmentHeight)
        case .unplayed:
            Capsule()
                .fill(baseColor.opacity(0.25))
                .overlay(
                    Capsule()
                        .stroke(baseColor.opacity(0.85), lineWidth: 1)
                )
                .frame(height: segmentHeight)
        case .standard:
            Capsule()
                .fill(baseColor.opacity(0.85))
                .frame(height: segmentHeight)
        case .perfect:
            Capsule()
                .fill(baseColor)
                .overlay(
                    Capsule()
                        .stroke(Color.yellow.opacity(item.level == .godlike ? 0.9 : 0.7), lineWidth: 1)
                )
                .frame(height: segmentHeight)
        }
    }

    private var iconSymbolFont: Font {
        return .title2
    }

    private var crownBadgeIconSize: CGFloat {
        #if os(tvOS)
        return 14
        #else
        return 9
        #endif
    }

    private var crownBadgePadding: CGFloat {
        #if os(tvOS)
        return 6
        #else
        return 4
        #endif
    }

    private var crownBadgeBorderWidth: CGFloat {
        #if os(tvOS)
        return 2
        #else
        return 1.5
        #endif
    }

    @ViewBuilder
    private var titleView: some View {
        let lineLimit = dynamicTypeSize.isAccessibilitySize ? 3 : 2
        let baseTitle = Text(group.gameType.title)
            .font(titleFont)
            .foregroundColor(.primary)
            .multilineTextAlignment(.center)
            .allowsTightening(true)
            .minimumScaleFactor(dynamicTypeSize.isAccessibilitySize ? 0.9 : 0.85)

        if #available(iOS 16.0, macOS 13.0, tvOS 16.0, *) {
            baseTitle
                .lineLimit(lineLimit, reservesSpace: true)
        } else {
            baseTitle
                .lineLimit(lineLimit)
                .frame(minHeight: fallbackMinTitleHeight, alignment: .center)
        }
    }

    private var titleFont: Font {
        #if os(tvOS) || os(macOS)
        return .headline
        #else
        return .subheadline.bold()
        #endif
    }
}

// MARK: - Inline Expanded Detail Panel (All 6 Difficulties)
struct GameGridExpandedDetailView: View {
    let group: GameGroup
    let totalGoldStars: Int
    var isCompactRowLayout: Bool = false
    var focusedExpandedItemId: FocusState<String?>.Binding
    let onClose: () -> Void
    let onPlay: (GameItem) -> Void
    let onOpenStore: () -> Void
    let onShowProgressGrid: (ProgressCategory) -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Detail Header
            HStack(spacing: 12) {
                ZStack {
                    CategoryIconBackground(
                        color: group.gameType.categoryColor,
                        cornerRadius: headerIconCornerRadius
                    )
                    .frame(width: headerIconSize, height: headerIconSize)

                    Image(systemName: group.gameType.systemIcon)
                        .font(.headline)
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(group.gameType.title)
                        .font(.headline.bold())
                        .foregroundColor(.primary)

                    let unlockedCount = group.levels.filter { $0.isUnlocked }.count
                    Text("\(unlockedCount) / \(group.levels.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if let progressCat = group.gameType.progressCategory {
                    Button(action: {
                        onShowProgressGrid(progressCat)
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "book.fill")
                            Text(LocalizedStringKey("nav_progress"))
                                .font(.caption.bold())
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.green.opacity(0.15))
                        .foregroundColor(.green)
                        .cornerRadius(8)
                    }
                    .buttonStyle(FunActionButtonStyle(cornerRadius: 8))
                }

                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(FunHeaderButtonStyle())
            }

            Divider()

            // Sublist of Difficulties
            let subscriptionLockedItems = group.levels.filter { !$0.isUnlocked && $0.lockReason == .requiresSubscription }
            let shouldCollapseSubscriptionLocked = subscriptionLockedItems.count > 1
            let regularItems = shouldCollapseSubscriptionLocked
                ? group.levels.filter { !(!$0.isUnlocked && $0.lockReason == .requiresSubscription) }
                : group.levels

            VStack(spacing: 8) {
                ForEach(regularItems) { item in
                    GameGridDifficultyRow(
                        item: item,
                        totalGoldStars: totalGoldStars,
                        isCompactLayout: isCompactRowLayout,
                        focusedExpandedItemId: focusedExpandedItemId,
                        onPlay: { onPlay(item) },
                        onOpenStore: onOpenStore
                    )
                }

                if shouldCollapseSubscriptionLocked {
                    GameGridSubscriptionLockedRow(
                        levels: subscriptionLockedItems.map(\.level),
                        isCompactLayout: isCompactRowLayout
                    )
                }
            }
        }
        .padding(14)
        .background(FunColors.bgColor2)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(group.gameType.categoryColor.opacity(0.35), lineWidth: 1.5)
        )
        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.08), radius: 8, y: 3)
        #if os(tvOS)
        .focusSection()
        #endif
        .accessibilityIdentifier("grid_expanded_detail_\(group.gameType.rawValue)")
    }

    private var headerIconSize: CGFloat {
        #if os(tvOS)
        return 80
        #else
        return 36
        #endif
    }

    private var headerIconCornerRadius: CGFloat {
        #if os(tvOS)
        return 18
        #else
        return 10
        #endif
    }
}

// MARK: - Difficulty Row Inside Expanded Card
private struct GameGridDifficultyRow: View {
    let item: GameItem
    let totalGoldStars: Int
    let isCompactLayout: Bool
    var focusedExpandedItemId: FocusState<String?>.Binding
    let onPlay: () -> Void
    let onOpenStore: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Group {
            if isCompactLayout {
                // Two-line layout for narrow widths (e.g. iPhone portrait)
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        difficultyBadge
                        Spacer(minLength: 8)
                        actionControl
                    }

                    compactStatusSection
                }
            } else {
                // Single-line layout when ample horizontal space is available
                HStack(spacing: 12) {
                    difficultyBadge
                    wideStatusSection
                    Spacer(minLength: 8)
                    actionControl
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, isCompactLayout ? 10 : 8)
        .background(Color.secondary.opacity(0.06))
        .cornerRadius(12)
    }

    private var difficultyBadge: some View {
        Text(item.level.title)
            .font(.caption.bold())
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .frame(minWidth: badgeMinWidth)
            .background(levelBadgeBackground)
            .foregroundColor(item.level == .godlike ? .white : item.level.badgeColor)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(item.level == .godlike && colorScheme == .dark ? Color.yellow.opacity(0.5) : Color.clear, lineWidth: 1)
            )
    }

    private var starsView: some View {
        HStack(spacing: 3) {
            ForEach(1...4, id: \.self) { starIndex in
                Image(systemName: starIndex <= item.levelStars ? "star.fill" : "star")
                    .font(.caption2)
                    .foregroundColor(starIndex <= item.levelStars ? .gray : .gray.opacity(0.3))
            }

            Image(systemName: item.levelStars == 5 ? "star.circle.fill" : "star.circle")
                .font(.subheadline)
                .foregroundColor(item.levelStars == 5 ? .yellow : .yellow.opacity(0.4))
        }
    }

    private var newBadge: some View {
        Text(LocalizedStringKey("badge_new"))
            .font(.caption2.bold())
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color.green.opacity(0.2))
            .foregroundColor(.green)
            .cornerRadius(4)
    }

    @ViewBuilder
    private var wideStatusSection: some View {
        if item.isUnlocked {
            VStack(alignment: .leading, spacing: 3) {
                if item.levelStars > 0 {
                    starsView

                    Text("\(item.highScore) pts")
                        .font(.caption2.bold())
                        .foregroundColor(.blue)
                } else {
                    newBadge
                }
            }
        } else {
            HStack(spacing: 6) {
                Image(systemName: lockIconName)
                    .font(.caption)
                    .foregroundColor(lockIconColor)

                VStack(alignment: .leading, spacing: 2) {
                    lockReasonText
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)

                    if let progressText = lockProgressText {
                        lockProgressView(progressText)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var compactStatusSection: some View {
        if item.isUnlocked {
            if item.levelStars > 0 {
                HStack(spacing: 8) {
                    starsView

                    Spacer(minLength: 8)

                    Text("\(item.highScore) pts")
                        .font(.caption2.bold())
                        .foregroundColor(.blue)
                        .lineLimit(1)
                }
            } else {
                HStack {
                    newBadge
                    Spacer(minLength: 0)
                }
            }
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: lockIconName)
                    .font(.caption)
                    .foregroundColor(lockIconColor)

                lockReasonText
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                if let progressText = lockProgressText {
                    Spacer(minLength: 8)

                    lockProgressView(progressText)
                        .fixedSize()
                }
            }
        }
    }

    @ViewBuilder
    private var actionControl: some View {
        if item.isUnlocked {
            Button(action: onPlay) {
                HStack(spacing: 5) {
                    Image(systemName: "play.fill")
                        .font(.caption)
                    Text(item.levelStars > 0 ? LocalizedStringKey("btn_play_again") : LocalizedStringKey("btn_start_game"))
                        .font(.caption.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.blue)
                .cornerRadius(10)
            }
            .buttonStyle(FunActionButtonStyle(cornerRadius: 10))
            .focused(focusedExpandedItemId, equals: item.id)
            .accessibilityIdentifier("btn_start_game_\(item.id)")
        } else if isPurchaseGated {
            Button(action: onOpenStore) {
                HStack(spacing: 5) {
                    Image(systemName: "cart.fill")
                        .font(.caption)
                    Text(LocalizedStringKey("btn_subscribe"))
                        .font(.caption.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(FunColors.chalkboardGreen)
                .cornerRadius(10)
            }
            .buttonStyle(FunActionButtonStyle(cornerRadius: 10))
            .focused(focusedExpandedItemId, equals: item.id)
        } else {
            Text(LocalizedStringKey("badge_locked"))
                .font(.caption2.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.red.opacity(0.12))
                .foregroundColor(.red)
                .cornerRadius(6)
        }
    }

    private var badgeMinWidth: CGFloat {
        #if os(tvOS)
        return 130
        #else
        return 82
        #endif
    }

    private var levelBadgeBackground: Color {
        if item.level == .godlike {
            return colorScheme == .dark ? Color(white: 0.18) : Color.black
        }
        return item.level.badgeColor.opacity(0.16)
    }

    private var isPurchaseGated: Bool {
        item.isGridPurchaseGated
    }

    private var lockIconName: String {
        item.lockReason == .requiresStreakDay ? "calendar" : "lock.fill"
    }

    private var lockIconColor: Color {
        item.lockReason == .requiresStreakDay ? .orange : .red
    }

    private var lockProgressText: String? {
        if item.lockReason == .requiresStreakDay {
            let fmt = NSLocalizedString("lock_day_progress_format", comment: "Day %d / %d")
            return String(format: fmt, item.currentStreakDay, item.requiredStreakDay)
        }
        if item.level != .godlike && item.requiredGoldStars > 0 && item.lockReason == .notEnoughStars {
            let starsPart = "\(item.categoryGoldStars) / \(item.requiredGoldStars)"
            if item.level == .medium && item.requiredStreakDay > item.currentStreakDay {
                let dayFmt = NSLocalizedString("lock_day_progress_format", comment: "Day %d / %d")
                return starsPart + " • " + String(format: dayFmt, item.currentStreakDay, item.requiredStreakDay)
            }
            return starsPart
        }
        return nil
    }

    @ViewBuilder
    private func lockProgressView(_ progressText: String) -> some View {
        if item.lockReason == .notEnoughStars && item.level != .godlike && item.requiredGoldStars > 0 {
            HStack(spacing: 4) {
                Image(systemName: "star.circle.fill")
                    .font(.caption2)
                    .foregroundColor(.yellow)
                Text(progressText)
                    .font(.caption2.bold())
                    .foregroundColor(.orange)
            }
        } else {
            Text(progressText)
                .font(.caption2.bold())
                .foregroundColor(.orange)
        }
    }

    private var lockReasonText: Text {
        if item.lockReason == .requiresStreakDay {
            let formatStr = NSLocalizedString("lock_requires_day_msg", comment: "Unlocks on Day %d")
            return Text(String(format: formatStr, item.requiredStreakDay))
        } else if item.level == .godlike && (item.lockReason == .requiresPurchase || item.lockReason == .godlikeLocked) {
            return Text(NSLocalizedString("lock_reason_godlike", comment: "Unlock Godlike difficulty in Shop"))
        } else if item.lockReason == .requiresPurchase || item.lockReason == .requiresSubscription {
            return Text(NSLocalizedString("lock_reason_requires_purchase_msg", comment: "Unlock in Shop"))
        } else if item.requiredGoldStars > 0 {
            return Text.categoryGoldStarRequirement(
                requiredStars: item.requiredGoldStars,
                categoryTitle: item.gameType.category.title
            )
        } else {
            return Text(NSLocalizedString("lock_reason_not_enough_stars", comment: "Collect more stars"))
        }
    }
}

// MARK: - Collapsed Subscription-Locked Row (No Button / No Link)
private struct GameGridSubscriptionLockedRow: View {
    let levels: [GameLevel]
    let isCompactLayout: Bool

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Group {
            if #available(iOS 16.0, macOS 13.0, tvOS 16.0, *) {
                ViewThatFits(in: .horizontal) {
                    wideContent
                    compactContent
                }
            } else {
                if isCompactLayout {
                    compactContent
                } else {
                    wideContent
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.secondary.opacity(0.06))
        .cornerRadius(12)
    }

    private var wideContent: some View {
        HStack(spacing: 8) {
            badgesRow
            Spacer(minLength: 8)
            lockLabel
        }
    }

    private var compactContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            badgesRow
            lockLabel
        }
    }

    private var badgesRow: some View {
        HStack(spacing: 6) {
            ForEach(levels) { level in
                Text(level.title)
                    .font(.caption.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(levelBadgeBackground(for: level))
                    .foregroundColor(level == .godlike ? .white : level.badgeColor)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(level == .godlike && colorScheme == .dark ? Color.yellow.opacity(0.5) : Color.clear, lineWidth: 1)
                    )
            }
        }
    }

    private var lockLabel: some View {
        HStack(spacing: 5) {
            Image(systemName: "lock.fill")
                .font(.caption)
                .foregroundColor(.red)

            Text(LocalizedStringKey("lock_reason_godlike_title"))
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private func levelBadgeBackground(for level: GameLevel) -> Color {
        if level == .godlike {
            return colorScheme == .dark ? Color(white: 0.18) : Color.black
        }
        return level.badgeColor.opacity(0.16)
    }
}

private struct CategoryIconBackground: View {
    let color: Color
    let cornerRadius: CGFloat

    var body: some View {
        if #available(iOS 16.0, macOS 13.0, tvOS 16.0, *) {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(color.gradient)
        } else {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(color)
        }
    }
}

extension GameGridView where Header == EmptyView {
    init(
        sections: [GameCategorySection],
        selectedCategory: GameCategory?,
        expandedGameType: GameType?,
        totalGoldStars: Int,
        scrollToGameType: Binding<GameType?>,
        isCategoryCollapsed: @escaping (GameCategory) -> Bool,
        onToggleCategoryCollapse: @escaping (GameCategory) -> Void,
        onToggleExpand: @escaping (GameType) -> Void,
        onPlay: @escaping (GameItem) -> Void,
        onOpenStore: @escaping () -> Void,
        onShowProgressGrid: @escaping (ProgressCategory) -> Void
    ) {
        self.init(
            sections: sections,
            selectedCategory: selectedCategory,
            expandedGameType: expandedGameType,
            totalGoldStars: totalGoldStars,
            scrollToGameType: scrollToGameType,
            isCategoryCollapsed: isCategoryCollapsed,
            onToggleCategoryCollapse: onToggleCategoryCollapse,
            onToggleExpand: onToggleExpand,
            onPlay: onPlay,
            onOpenStore: onOpenStore,
            onShowProgressGrid: onShowProgressGrid,
            header: { EmptyView() }
        )
    }
}

private extension GameItem {
    var isGridPurchaseGated: Bool {
        isPurchaseGated
    }

    var hasGridActionButton: Bool {
        isUnlocked || isGridPurchaseGated
    }
}

private struct GameGridWidthPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

#Preview("GameGridView") {
    let sampleViewModel = GameListViewModel()
    return GameGridView(
        sections: sampleViewModel.categorizedGameGroups,
        selectedCategory: nil,
        expandedGameType: .addition,
        totalGoldStars: sampleViewModel.totalGoldStars,
        scrollToGameType: .constant(nil),
        isCategoryCollapsed: { _ in false },
        onToggleCategoryCollapse: { _ in },
        onToggleExpand: { _ in },
        onPlay: { _ in },
        onOpenStore: {},
        onShowProgressGrid: { _ in }
    )
    .background(FunColors.bgColor)
}
