import SwiftUI
import RealityKit

struct SpatialGameImmersiveView: View {
    @EnvironmentObject private var coordinator: SpatialGameCoordinator
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace
    @State private var isDismissingToMenu: Bool = false

    var body: some View {
        Group {
            if let viewModel = coordinator.activeViewModel {
                SpatialRealitySceneView(
                    viewModel: viewModel,
                    onReturnToMenu: {
                        returnToMainMenu()
                    }
                )
                .id(ObjectIdentifier(viewModel))
            } else {
                Color.clear
            }
        }
        .onAppear {
            coordinator.isImmersiveSpaceOpen = true
        }
        .onDisappear {
            coordinator.isImmersiveSpaceOpen = false
            if coordinator.activeViewModel != nil {
                coordinator.endGame()
                openWindow(id: SpatialGameCoordinator.mainWindowID)
            }
        }
    }

    private func returnToMainMenu() {
        guard !isDismissingToMenu else { return }
        isDismissingToMenu = true
        openWindow(id: SpatialGameCoordinator.mainWindowID)
        coordinator.endGame()
        Task {
            await dismissImmersiveSpace()
            coordinator.isImmersiveSpaceOpen = false
            isDismissingToMenu = false
        }
    }
}

private struct SpatialRealitySceneView: View {
    @ObservedObject var viewModel: GameViewModel
    @StateObject private var arena = SpatialArenaController()
    let onReturnToMenu: () -> Void

    var body: some View {
        RealityView { content, attachments in
            arena.configureScene(content: content, attachments: attachments)
            arena.syncState(viewModel: viewModel)
        } update: { content, attachments in
            arena.configureScene(content: content, attachments: attachments)
            arena.syncState(viewModel: viewModel)
        } attachments: {
            Attachment(id: "board") {
                SpatialGameBoardView(
                    viewModel: viewModel,
                    onReturnToMenu: onReturnToMenu
                )
            }

            ForEach(0..<SpatialArenaController.maxAnswerSlots, id: \.self) { idx in
                Attachment(id: "answer_\(idx)") {
                    SpatialAnswerTileView(viewModel: viewModel, index: idx)
                }
            }

            Attachment(id: "controls") {
                SpatialInteractionControlsView(viewModel: viewModel)
            }
        }
        .gesture(
            SpatialTapGesture()
                .targetedToAnyEntity()
                .onEnded { value in
                    if let idx = arena.answerIndex(for: value.entity) {
                        viewModel.selectAnswer(index: idx)
                    }
                }
        )
        .onDisappear {
            arena.tearDown()
        }
    }
}

private struct SpatialInteractionControlsView: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        if let question = viewModel.currentQuestion,
           !viewModel.isMemoryPhase,
           !viewModel.isGameOver {
            if case .multiSelect = question.interactionMode {
                Button {
                    viewModel.submitMultiSelectAnswer()
                } label: {
                    Label(NSLocalizedString("game_confirm_selection", comment: "Confirm"), systemImage: "checkmark.circle.fill")
                        .font(.title3.bold())
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .disabled(viewModel.selectedMultiIndices.isEmpty || viewModel.isFeedbackShowing)
                .glassBackgroundEffect()
            } else if case .tapToOrder(let expectedOrder) = question.interactionMode {
                HStack(spacing: 16) {
                    Button {
                        viewModel.resetOrderSelection()
                    } label: {
                        Label(NSLocalizedString("game_reset_order", comment: "Reset"), systemImage: "arrow.counterclockwise")
                            .font(.title3.bold())
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.selectedOrderIndices.isEmpty || viewModel.isFeedbackShowing)

                    Button {
                        viewModel.submitTapToOrderAnswer()
                    } label: {
                        Label(NSLocalizedString("game_confirm_selection", comment: "Confirm"), systemImage: "checkmark.circle.fill")
                            .font(.title3.bold())
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .disabled(viewModel.selectedOrderIndices.count != expectedOrder.count || viewModel.isFeedbackShowing)
                }
                .padding(12)
                .glassBackgroundEffect()
            }
        }
    }
}
