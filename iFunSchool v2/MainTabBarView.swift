//
//  MainTabBarView.swift
//  iFunSchool
//
//  Created by Wojciech Beling on 12/12/2026.
//  Copyright © 2026 Beling.pl. All rights reserved.
//

import SwiftUI

enum MainTab: Int, CaseIterable, Identifiable, Hashable {
    case games
    case progress
    case streak
    case profile
    case settings

    var id: Int { rawValue }

    var iconName: String {
        switch self {
        case .games: return "gamecontroller.fill"
        case .progress: return "book.fill"
        case .streak: return "calendar.badge.clock"
        case .profile: return "person.crop.circle.fill"
        case .settings: return "gearshape.fill"
        }
    }

    var titleKey: LocalizedStringKey {
        switch self {
        case .games: return "tab_games"
        case .progress: return "tab_progress"
        case .streak: return "tab_streak"
        case .profile: return "tab_profile"
        case .settings: return "tab_settings"
        }
    }

    var accentColor: Color {
        switch self {
        case .games: return .blue
        case .progress: return .green
        case .streak: return .orange
        case .profile: return .red
        case .settings: return .blue
        }
    }

    var accessibilityIdentifier: String {
        switch self {
        case .games: return "tab_games"
        case .progress: return "tab_progress"
        case .streak: return "tab_streak"
        case .profile: return "tab_profile"
        case .settings: return "tab_settings"
        }
    }
}

struct FunTabBar: View {
    @Binding var selectedTab: MainTab
    var focusedTab: FocusState<MainTab?>.Binding

    var body: some View {
        tabRow
            #if os(tvOS)
            .padding(.horizontal, 40)
            .padding(.vertical, 10)
            .focusSection()
            #else
            .padding(.horizontal, 8)
            .padding(.top, 6)
            .padding(.bottom, 6)
            #endif
            .background(.ultraThinMaterial)
            #if os(tvOS)
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color.gray.opacity(0.2)),
                alignment: .bottom
            )
            #else
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color.gray.opacity(0.2)),
                alignment: .top
            )
            #endif
    }

    private var tabRow: some View {
        #if os(tvOS)
        let spacing: CGFloat = 16
        #else
        let spacing: CGFloat = 4
        #endif

        return HStack(spacing: spacing) {
            ForEach(MainTab.allCases) { tab in
                tabButton(for: tab)
            }
        }
    }

    private func tabButton(for tab: MainTab) -> some View {
        let isSelected = (selectedTab == tab)

        return Button {
            HapticService.shared.playSelection()
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedTab = tab
            }
            #if os(tvOS)
            DispatchQueue.main.async {
                focusedTab.wrappedValue = tab
            }
            #endif
        } label: {
            VStack(spacing: 3) {
                #if os(tvOS)
                Image(systemName: tab.iconName)
                    .font(.title3)
                Text(tab.titleKey)
                    .font(.caption.weight(isSelected ? .bold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                #else
                Image(systemName: tab.iconName)
                    .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                Text(tab.titleKey)
                    .font(.caption2.weight(isSelected ? .bold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                #endif
            }
            #if !os(tvOS)
            .foregroundColor(isSelected ? tab.accentColor : .secondary)
            #endif
            .frame(maxWidth: .infinity)
            #if os(tvOS)
            .padding(.vertical, 12)
            #else
            .padding(.vertical, 6)
            #endif
            .contentShape(Rectangle())
        }
        .buttonStyle(FunTabButtonStyle(isSelected: isSelected, accentColor: tab.accentColor))
        .focused(focusedTab, equals: tab)
        .accessibilityIdentifier(tab.accessibilityIdentifier)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    struct PreviewHost: View {
        @State private var tab: MainTab = .games
        @FocusState private var focused: MainTab?

        var body: some View {
            VStack {
                Spacer()
                FunTabBar(selectedTab: $tab, focusedTab: $focused)
            }
            .background(FunColors.bgColor)
        }
    }
    return PreviewHost()
}
