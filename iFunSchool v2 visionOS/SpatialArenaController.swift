import Foundation
import SwiftUI
import RealityKit

@MainActor
final class SpatialArenaController: ObservableObject {
    static let maxAnswerSlots = 6

    private struct AnswerSlotState {
        let anchor = Entity()
        let cardModel: ModelEntity
        var basePosition: SIMD3<Float> = .zero
        var baseYaw: Float = 0
        var isVisible: Bool = false
        var lastVisualState: Int = -1
        let phaseOffset: Float
        let freqX: Float
        let freqY: Float
        let freqZ: Float

        init(index: Int) {
            let mesh = MeshResource.generateBox(width: 0.34, height: 0.16, depth: 0.024, cornerRadius: 0.024)
            let material = SimpleMaterial(
                color: UIColor(white: 0.16, alpha: 0.88),
                roughness: 0.32,
                isMetallic: false
            )
            self.cardModel = ModelEntity(mesh: mesh, materials: [material])
            self.cardModel.name = "answer_\(index)"
            self.cardModel.components.set(CollisionComponent(shapes: [.generateBox(width: 0.36, height: 0.18, depth: 0.05)]))
            self.cardModel.components.set(InputTargetComponent())
            self.cardModel.components.set(HoverEffectComponent())

            self.phaseOffset = Float(index) * 1.17
            self.freqX = 0.85 + Float(index % 3) * 0.14
            self.freqY = 1.15 + Float(index % 2) * 0.19
            self.freqZ = 0.72 + Float((index + 1) % 3) * 0.13

            self.anchor.addChild(self.cardModel)
            self.anchor.isEnabled = false
        }
    }

    let rootEntity = Entity()
    private let boardAnchor = Entity()
    private let controlsAnchor = Entity()
    private var answerSlots: [AnswerSlotState] = []

    private var updateSubscription: EventSubscription?
    private var elapsedTime: Float = 0
    private var flyInProgress: Float = 1.0
    private var wereButtonsVisible: Bool = false
    private var wasFeedbackShowing: Bool = false

    init() {
        self.boardAnchor.position = SIMD3<Float>(0, 1.62, -1.72)
        self.boardAnchor.scale = SIMD3<Float>(repeating: 1.15)

        self.controlsAnchor.position = SIMD3<Float>(0, 0.72, -1.16)
        self.controlsAnchor.isEnabled = false

        self.rootEntity.addChild(self.boardAnchor)
        self.rootEntity.addChild(self.controlsAnchor)

        for idx in 0..<Self.maxAnswerSlots {
            let slot = AnswerSlotState(index: idx)
            self.answerSlots.append(slot)
            self.rootEntity.addChild(slot.anchor)
        }
    }

    func configureScene(content: RealityViewContent, attachments: RealityViewAttachments) {
        if rootEntity.parent == nil {
            content.add(rootEntity)
        }

        if let boardAttachment = attachments.entity(for: "board"),
           boardAttachment.parent !== boardAnchor {
            for child in boardAnchor.children {
                child.removeFromParent()
            }
            boardAttachment.position = .zero
            boardAnchor.addChild(boardAttachment)
        }

        if let controlsAttachment = attachments.entity(for: "controls"),
           controlsAttachment.parent !== controlsAnchor {
            for child in controlsAnchor.children {
                child.removeFromParent()
            }
            controlsAttachment.position = .zero
            controlsAnchor.addChild(controlsAttachment)
        }

        for idx in 0..<Self.maxAnswerSlots {
            let slotModel = answerSlots[idx].cardModel
            if let attachment = attachments.entity(for: "answer_\(idx)"),
               attachment.parent !== slotModel {
                for child in slotModel.children {
                    child.removeFromParent()
                }
                attachment.position = SIMD3<Float>(0, 0, 0.018)
                slotModel.addChild(attachment)
            }
        }

        if updateSubscription == nil {
            updateSubscription = content.subscribe(to: SceneEvents.Update.self) { [weak self] event in
                Task { @MainActor [weak self] in
                    self?.stepAnimation(deltaTime: Float(event.deltaTime))
                }
            }
        }
    }

    func tearDown() {
        updateSubscription?.cancel()
        updateSubscription = nil
        rootEntity.removeFromParent()
        wereButtonsVisible = false
        wasFeedbackShowing = false
        flyInProgress = 1.0
    }

    func syncState(viewModel: GameViewModel) {
        guard let question = viewModel.currentQuestion,
              !viewModel.isGameOver,
              !viewModel.isMemoryPhase else {
            controlsAnchor.isEnabled = false
            wereButtonsVisible = false
            wasFeedbackShowing = false
            for idx in 0..<answerSlots.count {
                answerSlots[idx].isVisible = false
                answerSlots[idx].anchor.isEnabled = false
            }
            return
        }

        if !wereButtonsVisible {
            flyInProgress = 0.0
        }
        wereButtonsVisible = true
        wasFeedbackShowing = viewModel.isFeedbackShowing

        let optionCount = min(question.options.count, Self.maxAnswerSlots)

        switch question.interactionMode {
        case .singleChoice:
            controlsAnchor.isEnabled = false
        case .multiSelect, .tapToOrder:
            controlsAnchor.isEnabled = true
        }

        let layout = Self.curvedArcLayout(optionCount: optionCount)
        for idx in 0..<answerSlots.count {
            if idx < optionCount {
                answerSlots[idx].isVisible = true
                answerSlots[idx].anchor.isEnabled = true
                answerSlots[idx].basePosition = layout[idx].position
                answerSlots[idx].baseYaw = layout[idx].yaw
                updateSlotMaterial(index: idx, viewModel: viewModel, question: question)
            } else {
                answerSlots[idx].isVisible = false
                answerSlots[idx].anchor.isEnabled = false
            }
        }
        applySlotTransforms()
    }

    func answerIndex(for entity: Entity) -> Int? {
        var current: Entity? = entity
        while let candidate = current {
            if candidate.name.hasPrefix("answer_"),
               let idx = Int(candidate.name.dropFirst("answer_".count)) {
                return idx
            }
            current = candidate.parent
        }
        return nil
    }

    private func updateSlotMaterial(index idx: Int, viewModel: GameViewModel, question: Question) {
        let visualState: Int
        let color: UIColor

        if case .multiSelect(let correctIndices) = question.interactionMode {
            let isSelected = viewModel.selectedMultiIndices.contains(idx)
            if viewModel.isFeedbackShowing {
                if correctIndices.contains(idx) {
                    visualState = 2
                    color = UIColor(red: 0.14, green: 0.62, blue: 0.30, alpha: 0.92)
                } else if isSelected {
                    visualState = 3
                    color = UIColor(red: 0.75, green: 0.20, blue: 0.20, alpha: 0.92)
                } else {
                    visualState = 4
                    color = UIColor(white: 0.14, alpha: 0.65)
                }
            } else if isSelected {
                visualState = 5
                color = UIColor(red: 0.14, green: 0.42, blue: 0.82, alpha: 0.92)
            } else {
                visualState = 1
                color = UIColor(white: 0.18, alpha: 0.88)
            }
        } else if case .tapToOrder = question.interactionMode {
            let isSelected = viewModel.selectedOrderIndices.contains(idx)
            if viewModel.isFeedbackShowing {
                let isCorrectOrder = viewModel.selectedOrderIndices == {
                    if case .tapToOrder(let order) = question.interactionMode { return order }
                    return []
                }()
                if isCorrectOrder {
                    visualState = 2
                    color = UIColor(red: 0.14, green: 0.62, blue: 0.30, alpha: 0.92)
                } else if isSelected {
                    visualState = 3
                    color = UIColor(red: 0.75, green: 0.20, blue: 0.20, alpha: 0.92)
                } else {
                    visualState = 4
                    color = UIColor(white: 0.14, alpha: 0.65)
                }
            } else if isSelected {
                visualState = 5
                color = UIColor(red: 0.14, green: 0.42, blue: 0.82, alpha: 0.92)
            } else {
                visualState = 1
                color = UIColor(white: 0.18, alpha: 0.88)
            }
        } else {
            if !viewModel.isFeedbackShowing {
                visualState = 1
                color = UIColor(white: 0.18, alpha: 0.88)
            } else if idx == question.correctIndex {
                visualState = 2
                color = UIColor(red: 0.14, green: 0.62, blue: 0.30, alpha: 0.92)
            } else if idx == viewModel.selectedAnswerIndex {
                visualState = 3
                color = UIColor(red: 0.75, green: 0.20, blue: 0.20, alpha: 0.92)
            } else {
                visualState = 4
                color = UIColor(white: 0.14, alpha: 0.65)
            }
        }

        if answerSlots[idx].lastVisualState != visualState {
            answerSlots[idx].lastVisualState = visualState
            let material = SimpleMaterial(color: color, roughness: 0.32, isMetallic: false)
            answerSlots[idx].cardModel.model?.materials = [material]
        }
    }

    private func stepAnimation(deltaTime: Float) {
        let dt = min(deltaTime, 0.05)
        if !wasFeedbackShowing {
            elapsedTime += dt
        }
        if flyInProgress < 1.0 {
            flyInProgress = min(1.0, flyInProgress + dt * 2.4)
        }
        applySlotTransforms()
    }

    private func applySlotTransforms() {
        // Ease-out cubic for initial fly-in
        let t = flyInProgress
        let easedFlyIn = 1.0 - pow(1.0 - t, 3.0)
        let flyOffsetZ = (1.0 - easedFlyIn) * -0.45
        let flyOffsetY = (1.0 - easedFlyIn) * -0.10
        let scale: Float = 0.85 + 0.15 * easedFlyIn

        for idx in 0..<answerSlots.count {
            let slot = answerSlots[idx]
            guard slot.isVisible else { continue }

            let phase = elapsedTime + slot.phaseOffset
            let dx = sin(phase * slot.freqX) * 0.034
            let dy = cos(phase * slot.freqY) * 0.026
            let dz = sin(phase * slot.freqZ + 0.8) * 0.028

            slot.anchor.position = slot.basePosition + SIMD3<Float>(dx, dy + flyOffsetY, dz + flyOffsetZ)
            let swayYaw = sin(phase * 0.7) * 0.035
            let swayPitch = cos(phase * 0.9) * 0.025
            slot.anchor.orientation = simd_quatf(angle: slot.baseYaw + swayYaw, axis: [0, 1, 0]) *
                simd_quatf(angle: swayPitch, axis: [1, 0, 0])
            slot.anchor.scale = SIMD3<Float>(repeating: scale)
        }
    }

    private static func curvedArcLayout(optionCount: Int) -> [(position: SIMD3<Float>, yaw: Float)] {
        switch optionCount {
        case 2:
            return [
                (SIMD3<Float>(-0.30, 1.05, -1.14), 0.14),
                (SIMD3<Float>(0.30, 1.05, -1.14), -0.14)
            ]
        case 5, 6:
            return [
                (SIMD3<Float>(-0.44, 1.18, -1.18), 0.20),
                (SIMD3<Float>(0.0, 1.20, -1.24), 0.0),
                (SIMD3<Float>(0.44, 1.18, -1.18), -0.20),
                (SIMD3<Float>(-0.38, 0.94, -1.06), 0.18),
                (SIMD3<Float>(0.0, 0.96, -1.12), 0.0),
                (SIMD3<Float>(0.38, 0.94, -1.06), -0.18)
            ]
        default:
            return [
                (SIMD3<Float>(-0.33, 1.18, -1.18), 0.15),
                (SIMD3<Float>(0.33, 1.18, -1.18), -0.15),
                (SIMD3<Float>(-0.27, 0.95, -1.06), 0.12),
                (SIMD3<Float>(0.27, 0.95, -1.06), -0.12)
            ]
        }
    }
}
