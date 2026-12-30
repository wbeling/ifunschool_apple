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
