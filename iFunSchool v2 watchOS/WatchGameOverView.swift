import SwiftUI

struct WatchGameOverView: View {
    @ObservedObject var viewModel: GameViewModel
    let onPlayAgain: () -> Void
    let onDone: () -> Void

    private var accuracy: Double {
        Double(viewModel.correctCount) / Double(max(1, viewModel.totalQuestions))
    }

    private var headerIconName: String {
        if accuracy >= 1.0 { return "crown.fill" }
        if accuracy >= 0.7 { return "checkmark.seal.fill" }
        return "sparkles"
    }

    private var headerColor: Color {
        if accuracy >= 1.0 { return .yellow }
        if accuracy >= 0.7 { return .green }
        return .blue
    }

    private var summaryTitle: String {
        if accuracy >= 1.0 {
            return NSLocalizedString("gameover_perfect", comment: "Perfect!")
        } else if accuracy >= 0.8 {
            return NSLocalizedString("gameover_great", comment: "Great Job!")
        } else if accuracy >= 0.6 {
            return NSLocalizedString("gameover_good", comment: "Good Work!")
        } else if accuracy >= 0.4 {
            return NSLocalizedString("gameover_practice", comment: "Keep Practicing!")
        } else {
            return NSLocalizedString("gameover_try_again", comment: "Try Again!")
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Image(systemName: headerIconName)
                    .font(.system(size: 32))
                    .foregroundColor(headerColor)
                    .padding(.top, 4)

                Text(summaryTitle)
                    .font(.headline.bold())
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)

                VStack(spacing: 6) {
                    HStack {
                        Text(NSLocalizedString("gameover_correct_answers", comment: "Correct"))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(viewModel.correctCount) / \(viewModel.totalQuestions)")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundColor(.green)
                    }

                    if viewModel.wrongCount > 0 {
                        HStack {
                            Text(NSLocalizedString("gameover_wrong_missed", comment: "Wrong"))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("\(viewModel.wrongCount)")
                                .font(.caption.bold().monospacedDigit())
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(10)
                .background(Color.white.opacity(0.08))
                .cornerRadius(10)

                Button(action: onPlayAgain) {
                    Text(NSLocalizedString("gameover_play_again", comment: "Play Again"))
                        .font(.callout.bold())
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)

                Button(action: onDone) {
                    Text(NSLocalizedString("gameover_main_menu", comment: "Main Menu"))
                        .font(.callout)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .padding(.horizontal, 6)
        }
    }
}
