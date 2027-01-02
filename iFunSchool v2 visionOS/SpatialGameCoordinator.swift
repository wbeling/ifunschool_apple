import Foundation
import SwiftUI
import Combine

@MainActor
final class SpatialGameCoordinator: ObservableObject {
    static let immersiveSpaceID = "spatialGame"
    static let mainWindowID = "mainMenu"

    @Published var activeViewModel: GameViewModel? = nil
    @Published var activeGameItem: GameItem? = nil
    @Published var lastPlayedGame: GameItem? = nil
    @Published var isImmersiveSpaceOpen: Bool = false
    @Published var isTransitioningSpace: Bool = false

    func startGame(_ item: GameItem) {
        activeViewModel?.abortGame()
        activeGameItem = item
        lastPlayedGame = item
        let vm = GameViewModel(
            gameType: item.gameType,
            level: item.level,
            autoStart: false,
            sessionMode: .timedScored
        )
        activeViewModel = vm
        vm.startNewGame()
    }

    func endGame() {
        activeViewModel?.abortGame()
        activeViewModel = nil
        activeGameItem = nil
    }
}
