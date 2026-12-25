import SwiftUI

struct WatchGameView: View {
    @StateObject private var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss

    init(gameType: GameType, level: GameLevel) {
        _viewModel = StateObject(
            wrappedValue: GameViewModel(
                gameType: gameType,
                level: level,
                totalQuestions: 10,
                autoStart: false,
                sessionMode: .untimedCasual
            )
        )
    }

    var body: some View {
        Group {
            if viewModel.isGameOver {
                WatchGameOverView(
                    viewModel: viewModel,
                    onPlayAgain: {
                        viewModel.startNewGame()
                    },
                    onDone: {
                        dismiss()
                    }
                )
            } else {
                gameplayView
            }
        }
        .navigationTitle(viewModel.gameType.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if viewModel.currentQuestion == nil && !viewModel.isGameOver {
                viewModel.startNewGame()
            }
        }
        .onDisappear {
            viewModel.abortGame()
        }
    }

    private var gameplayView: some View {
        VStack(spacing: 6) {
            topStatusBar

            if let question = viewModel.currentQuestion {
                promptSection(question: question)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                if !viewModel.isMemoryPhase {
                    answerGrid(question: question)
                }
            } else {
                Spacer()
                ProgressView()
                Spacer()
            }
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 2)
    }

    private var topStatusBar: some View {
        HStack {
            Text("\(viewModel.currentQuestionIndex) / \(viewModel.totalQuestions)")
                .font(.caption2.weight(.semibold).monospacedDigit())
                .foregroundColor(.blue)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.blue.opacity(0.18))
                .cornerRadius(6)

            Spacer()

            Text(viewModel.level.title)
                .font(.caption2.weight(.semibold))
                .foregroundColor(viewModel.level.badgeColor)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
    }

    @ViewBuilder
    private func promptSection(question: Question) -> some View {
        if viewModel.isMemoryPhase,
           let steps = question.memorySteps,
           !steps.isEmpty,
           viewModel.currentMemoryStepIndex < steps.count {
            let currentStep = steps[viewModel.currentMemoryStepIndex]
            VStack(spacing: 4) {
                Text(question.subtext ?? NSLocalizedString("prompt_memory_math_subtext", comment: "Memorize operations:"))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(currentStep)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(.blue)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .transition(.scale.combined(with: .opacity))
                    .id("watch_mem_\(viewModel.currentMemoryStepIndex)")

                Text(String(format: NSLocalizedString("game_step_format", comment: "Step %d of %d"), viewModel.currentMemoryStepIndex + 1, steps.count))
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(8)
            .background(Color.white.opacity(0.08))
            .cornerRadius(12)
        } else if let flagImageName = question.flagImageName {
            VStack(spacing: 4) {
                Image(flagImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 52)
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.white.opacity(0.25), lineWidth: 1)
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .overlay(watchHistoryBadge, alignment: .topTrailing)
        } else {
            VStack(spacing: 2) {
                if let subtext = question.subtext, !subtext.isEmpty {
                    Text(subtext)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }

                Text(question.text)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.45)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .padding(.horizontal, 6)
            .background(Color.white.opacity(0.08))
            .cornerRadius(10)
            .overlay(watchHistoryBadge, alignment: .topTrailing)
        }
    }

    @ViewBuilder
    private var watchHistoryBadge: some View {
        if !viewModel.isMemoryPhase, let priorStatus = viewModel.currentQuestionPriorStatus {
            QuestionHistoryBadge(status: priorStatus, size: .watch)
                .padding(4)
        }
    }

    private func answerGrid(question: Question) -> some View {
        let columns = [
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6)
        ]

        return LazyVGrid(columns: columns, spacing: 6) {
            ForEach(0..<question.options.count, id: \.self) { index in
                answerButton(index: index, question: question)
            }
        }
    }

    private func answerButton(index: Int, question: Question) -> some View {
        Button {
            viewModel.selectAnswer(index: index)
        } label: {
            Text(question.options[index])
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(buttonTextColor(for: index, question: question))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.45)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, minHeight: 38)
                .background(buttonBackgroundColor(for: index, question: question))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(buttonBorderColor(for: index, question: question), lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
        .disabled(viewModel.isFeedbackShowing)
    }

    private func buttonBackgroundColor(for index: Int, question: Question) -> Color {
        guard viewModel.isFeedbackShowing else {
            return Color.white.opacity(0.14)
        }
        if index == question.correctIndex {
            return Color.green.opacity(0.28)
        } else if index == viewModel.selectedAnswerIndex {
            return Color.red.opacity(0.28)
        }
        return Color.white.opacity(0.06)
    }

    private func buttonBorderColor(for index: Int, question: Question) -> Color {
        guard viewModel.isFeedbackShowing else {
            return Color.white.opacity(0.18)
        }
        if index == question.correctIndex {
            return .green
        } else if index == viewModel.selectedAnswerIndex {
            return .red
        }
        return .clear
    }

    private func buttonTextColor(for index: Int, question: Question) -> Color {
        guard viewModel.isFeedbackShowing else {
            return .primary
        }
        if index == question.correctIndex {
            return .green
        } else if index == viewModel.selectedAnswerIndex {
            return .red
        }
        return .secondary
    }
}
