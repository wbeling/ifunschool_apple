import SwiftUI

struct WatchGameListView: View {
    @State private var selectedLevel: GameLevel = .beginner

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker(NSLocalizedString("label_difficulty", comment: "Difficulty"), selection: $selectedLevel) {
                        ForEach(GameLevel.watchOSLevels) { level in
                            Text(level.title)
                                .tag(level)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }

                Section(GameCategory.math.title) {
                    ForEach(GameType.watchOSMathGames) { gameType in
                        gameNavigationLink(for: gameType)
                    }
                }

                Section(NSLocalizedString("progress_cat_flags", comment: "Flags")) {
                    ForEach(GameType.watchOSFlagGames) { gameType in
                        gameNavigationLink(for: gameType)
                    }
                }

                Section(GameCategory.memory.title) {
                    ForEach(GameType.watchOSMemoryGames) { gameType in
                        gameNavigationLink(for: gameType)
                    }
                }
            }
            .navigationTitle("iFunSchool")
            .navigationDestination(for: WatchGameDestination.self) { dest in
                WatchGameView(gameType: dest.gameType, level: dest.level)
            }
        }
    }

    private func gameNavigationLink(for gameType: GameType) -> some View {
        NavigationLink(value: WatchGameDestination(gameType: gameType, level: selectedLevel)) {
            HStack(spacing: 10) {
                Image(systemName: gameType.systemIcon)
                    .font(.body)
                    .foregroundColor(gameType.categoryColor)
                    .frame(width: 24)

                Text(gameType.title)
                    .font(.callout.weight(.medium))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
        }
    }
}

private struct WatchGameDestination: Hashable {
    let gameType: GameType
    let level: GameLevel
}

extension WatchGameListView {
    // Kept as extension so navigationDestination attaches cleanly inside NavigationStack if refactored later.
}
