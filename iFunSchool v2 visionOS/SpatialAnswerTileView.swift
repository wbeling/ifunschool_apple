import SwiftUI

struct SpatialAnswerTileView: View {
    @ObservedObject var viewModel: GameViewModel
    let index: Int

    var body: some View {
        Group {
            if let question = viewModel.currentQuestion,
               index < question.options.count,
               !viewModel.isMemoryPhase,
               !viewModel.isGameOver {
                tileContent(question: question)
            } else {
                Color.clear
            }
        }
        .frame(width: 420, height: 200)
        .allowsHitTesting(false)
    }

    private func tileContent(question: Question) -> some View {
        let optionText = question.options[index]
        let visual: OptionVisual? = {
            guard let visuals = question.optionVisuals, index < visuals.count else { return nil }
            return visuals[index]
        }()

        return ZStack(alignment: .topTrailing) {
            VStack {
                switch visual {
                case .image(let imageName, let isTemplate):
                    if let uiImage = UIImage(named: imageName) ?? UIImage(named: "\(imageName).png") {
                        if isTemplate {
                            Image(uiImage: uiImage)
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(textColor(for: question))
                                .frame(maxHeight: 140)
                        } else {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 140)
                                .cornerRadius(10)
                        }
                    } else {
                        textView(optionText, question: question)
                    }
                case .symbol(let symbolName, let colorName):
                    if let safetyKind = SafetySymbolKind(rawValue: symbolName) {
                        SafetySymbolView(kind: safetyKind, size: 96)
                            .padding(8)
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: symbolName)
                                .font(.system(size: 58, weight: .semibold))
                                .foregroundColor(colorName.map { SpatialVisualHelper.colorFromName($0) } ?? textColor(for: question))
                            if !optionText.isEmpty {
                                Text(optionText)
                                    .font(.title3.bold())
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.5)
                                    .foregroundColor(textColor(for: question))
                            }
                        }
                    }
                case .colorSwatch(let hex, let label):
                    VStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(SpatialVisualHelper.colorFromHex(hex))
                            .frame(maxWidth: .infinity)
                            .frame(height: 108)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.35), lineWidth: 1.5)
                            )
                        if let label = label, !label.isEmpty {
                            Text(label)
                                .font(.headline.bold())
                                .lineLimit(1)
                                .foregroundColor(textColor(for: question))
                        }
                    }
                case .patternCell(let cell):
                    PatternCellView(cell: cell, size: 96, isSpatial: true)
                        .padding(6)
                    .padding(.horizontal, 16)
                case .text, .none:
                    textView(optionText, question: question)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(14)

            badgeView(question: question)
                .padding(12)
        }
    }

    private func textView(_ text: String, question: Question) -> some View {
        Text(text)
            .font(.system(size: 54, weight: .bold, design: .rounded))
            .lineLimit(2)
            .minimumScaleFactor(0.25)
            .multilineTextAlignment(.center)
            .foregroundColor(textColor(for: question))
    }

    @ViewBuilder
    private func badgeView(question: Question) -> some View {
        if case .multiSelect(let correctIndices) = question.interactionMode {
            let isSelected = viewModel.selectedMultiIndices.contains(index)
            if viewModel.isFeedbackShowing {
                if correctIndices.contains(index) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.green)
                } else if isSelected {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.red)
                }
            } else if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.white)
            }
        } else if case .tapToOrder = question.interactionMode {
            if let pos = viewModel.selectedOrderIndices.firstIndex(of: index) {
                Text("\(pos + 1)")
                    .font(.headline.bold())
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Color.blue))
            }
        } else if viewModel.isFeedbackShowing {
            if index == question.correctIndex {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.white)
            } else if index == viewModel.selectedAnswerIndex {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.white)
            }
        }
    }

    private func textColor(for question: Question) -> Color {
        if case .multiSelect = question.interactionMode {
            return .white
        }
        if case .tapToOrder = question.interactionMode {
            return .white
        }
        guard viewModel.isFeedbackShowing else {
            return .white
        }
        if index == question.correctIndex || index == viewModel.selectedAnswerIndex {
            return .white
        }
        return .white.opacity(0.55)
    }
}
