import SwiftUI

struct SpatialGameBoardView: View {
    @ObservedObject var viewModel: GameViewModel
    @ObservedObject private var audioService = AudioService.shared
    @State private var showAbortAlert: Bool = false
    let onReturnToMenu: () -> Void

    var body: some View {
        ZStack {
            Group {
                if viewModel.isGameOver {
                    gameOverBoard
                } else {
                    gameplayBoard
                }
            }
            .blur(radius: showAbortAlert ? 6 : 0)
            .opacity(showAbortAlert ? 0.35 : 1.0)
            .allowsHitTesting(!showAbortAlert)

            if showAbortAlert {
                quitConfirmationOverlay
                    .transition(.scale(scale: 0.92).combined(with: .opacity))
            }
        }
        .frame(width: 1480, height: 860)
        .padding(36)
        .glassBackgroundEffect(in: RoundedRectangle(cornerRadius: 36))
        .onChange(of: showAbortAlert) { _, isPresented in
            viewModel.isPaused = isPresented
        }
    }

    private var quitConfirmationOverlay: some View {
        VStack(spacing: 24) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 54))
                .foregroundColor(.orange)

            Text(NSLocalizedString("alert_quit_title", comment: "Quit Title"))
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)

            Text(NSLocalizedString("alert_quit_message", comment: "Quit Message"))
                .font(.title2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 540)

            HStack(spacing: 24) {
                Button(role: .cancel) {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        showAbortAlert = false
                    }
                } label: {
                    Text(NSLocalizedString("common_cancel", comment: "Cancel"))
                        .font(.title2.bold())
                        .frame(minWidth: 200, minHeight: 54)
                }
                .buttonStyle(.bordered)

                Button(role: .destructive) {
                    showAbortAlert = false
                    viewModel.abortGame()
                    onReturnToMenu()
                } label: {
                    Text(NSLocalizedString("alert_quit_action", comment: "Quit"))
                        .font(.title2.bold())
                        .frame(minWidth: 200, minHeight: 54)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
        }
        .padding(44)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color.white.opacity(0.25), lineWidth: 1.5)
        )
    }

    // MARK: - Gameplay Board
    private var gameplayBoard: some View {
        VStack(spacing: 22) {
            headerBar
            timerBar

            if let question = viewModel.currentQuestion {
                questionPromptCard(question: question)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Spacer()
                ProgressView()
                    .scaleEffect(1.6)
                Spacer()
            }
        }
    }

    private var headerBar: some View {
        HStack(spacing: 18) {
            Button {
                withAnimation(.easeInOut(duration: 0.18)) {
                    showAbortAlert = true
                }
            } label: {
                Label(LocalizedStringKey("btn_quit"), systemImage: "chevron.left")
                    .font(.title3.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.bordered)
            .tint(.red)

            Text(viewModel.gameType.title)
                .font(.title.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer()

            HStack(spacing: 8) {
                Image(systemName: "number.circle.fill")
                    .font(.title3)
                    .foregroundColor(.blue)
                Text("\(viewModel.currentQuestionIndex) / \(viewModel.totalQuestions)")
                    .font(.title3.bold().monospacedDigit())
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(Color.blue.opacity(0.16))
            .clipShape(Capsule())

            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .font(.title3)
                    .foregroundColor(.orange)
                Text("\(Int(viewModel.gameScore)) pts")
                    .font(.title3.bold().monospacedDigit())
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(Color.orange.opacity(0.16))
            .clipShape(Capsule())
        }
    }

    private var timerBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.white.opacity(0.16))

                if viewModel.isMemoryPhase && viewModel.currentQuestion?.memoryGridItems != nil {
                    let ratio = min(max(viewModel.memoryPreviewCountdown / max(1.0, viewModel.currentQuestion?.memoryPreviewSeconds ?? 1.0), 0), 1)
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.purple)
                        .frame(width: geometry.size.width * CGFloat(ratio))
                } else {
                    let ratio = min(max(viewModel.timeRemaining / max(1.0, viewModel.maxQuestionTime), 0), 1)
                    RoundedRectangle(cornerRadius: 8)
                        .fill(timerColor)
                        .frame(width: geometry.size.width * CGFloat(ratio))
                }
            }
        }
        .frame(height: 16)
    }

    private var timerColor: Color {
        let ratio = viewModel.timeRemaining / max(1.0, viewModel.maxQuestionTime)
        if ratio > 0.5 { return .green }
        if ratio > 0.25 { return .orange }
        return .red
    }

    @ViewBuilder
    private func questionPromptCard(question: Question) -> some View {
        VStack(spacing: 16) {
            if viewModel.isMemoryPhase {
                if let gridItems = question.memoryGridItems, !gridItems.isEmpty {
                    memoryGridPreview(items: gridItems)
                } else if let steps = question.memorySteps, !steps.isEmpty, viewModel.currentMemoryStepIndex < steps.count {
                    memoryStepPreview(question: question, steps: steps)
                }
            } else {
                if let subtext = question.subtext, !subtext.isEmpty {
                    Text(subtext)
                        .font(.title.weight(.medium))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                        .multilineTextAlignment(.center)
                }

                if let flagImageName = question.flagImageName {
                    imagePrompt(question: question, imageName: flagImageName)
                } else if let balancePuzzle = question.balanceScalePuzzle {
                    BalanceScalePuzzleView(puzzle: balancePuzzle, isCompact: false, isSpatial: true)
                        .padding(.horizontal, 12)
                } else if let compassPrompt = question.compassPrompt {
                    CompassRoseView(prompt: compassPrompt, isCompact: false, isSpatial: true)
                } else if let logicPrompt = question.logicGatePrompt {
                    LogicGateView(prompt: logicPrompt, isCompact: false, isSpatial: true)
                        .padding(.horizontal, 12)
                } else if let patternPrompt = question.patternMatrixPrompt {
                    PatternMatrixPromptView(prompt: patternPrompt, isCompact: false, isSpatial: true)
                        .padding(.horizontal, 12)
                } else if let coordPrompt = question.coordinateGridPrompt {
                    CoordinateGridView(prompt: coordPrompt, isCompact: false, isSpatial: true)
                        .padding(.horizontal, 12)
                } else if let fracPrompt = question.fractionVisualPrompt {
                    FractionVisualView(prompt: fracPrompt, isCompact: false, isSpatial: true)
                        .padding(.horizontal, 12)
                } else if let trafficPrompt = question.trafficPriorityPrompt {
                    VStack(spacing: 10) {
                        Text(question.text)
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                        IntersectionTrafficView(prompt: trafficPrompt, isCompact: false, isSpatial: true)
                    }
                    .padding(.horizontal, 12)
                } else if let symbolName = question.promptSymbolName {
                    symbolPrompt(question: question, symbolName: symbolName)
                } else if question.audioPrompt != nil {
                    audioPromptSection(question: question)
                } else {
                    Text(question.text)
                        .font(.system(size: 112, weight: .bold, design: .rounded))
                        .lineLimit(3)
                        .minimumScaleFactor(0.35)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
        .background(Color.white.opacity(0.08))
        .cornerRadius(26)
        .overlay(
            Group {
                if !viewModel.isMemoryPhase, let priorStatus = viewModel.currentQuestionPriorStatus {
                    QuestionHistoryBadge(status: priorStatus, size: .large)
                        .padding(18)
                }
            },
            alignment: .topTrailing
        )
    }

    private func memoryGridPreview(items: [MemoryGridItem]) -> some View {
        let columns = [GridItem(.adaptive(minimum: 96, maximum: 116), spacing: 18)]
        return VStack(spacing: 18) {
            HStack {
                Label(NSLocalizedString("game_try_to_remember", comment: "Try to remember:"), systemImage: "eye.fill")
                    .font(.title2.bold())
                    .foregroundColor(.purple)
                Spacer()
                Text(String(format: "%.1fs", viewModel.memoryPreviewCountdown))
                    .font(.title2.bold().monospacedDigit())
                    .foregroundColor(.purple)
            }

            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(items) { item in
                    Image(systemName: item.shapeSymbol)
                        .font(.system(size: 54))
                        .foregroundColor(SpatialVisualHelper.colorFromName(item.colorName))
                        .frame(width: 96, height: 96)
                        .background(Color.white.opacity(0.10))
                        .cornerRadius(16)
                }
            }
        }
    }

    private func memoryStepPreview(question: Question, steps: [String]) -> some View {
        let stepText = steps[viewModel.currentMemoryStepIndex]
        return VStack(spacing: 18) {
            Text(question.subtext ?? NSLocalizedString("prompt_memory_math_subtext", comment: "Memorize operations:"))
                .font(.title2)
                .foregroundColor(.secondary)

            Text(stepText)
                .font(.system(size: 132, weight: .bold, design: .rounded))
                .foregroundColor(.blue)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .id("spatial_mem_\(viewModel.currentMemoryStepIndex)")

            Text(String(format: NSLocalizedString("game_step_format", comment: "Step %d of %d"), viewModel.currentMemoryStepIndex + 1, steps.count))
                .font(.title2.bold())
                .foregroundColor(.secondary)
        }
    }

    private func imagePrompt(question: Question, imageName: String) -> some View {
        VStack(spacing: 16) {
            if let uiImage = UIImage(named: imageName) ?? UIImage(named: "\(imageName).png") {
                if question.promptImageIsTemplate {
                    Image(uiImage: uiImage)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.primary)
                        .frame(maxWidth: 680, maxHeight: 380)
                } else {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 680, maxHeight: 380)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.28), lineWidth: 2)
                        )
                }
            }

            if let caption = question.promptImageCaption, !caption.isEmpty {
                Text(caption)
                    .font(.title.bold())
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.12))
                    .cornerRadius(12)
            }
        }
    }

    private func symbolPrompt(question: Question, symbolName: String) -> some View {
        let symbolColor = question.promptSymbolColorName.map { SpatialVisualHelper.colorFromName($0) } ?? .primary
        return VStack(spacing: 16) {
            if let geometryShape = GeometryShapeKind(symbolName: symbolName) {
                GeometryShapeView(shape: geometryShape, color: symbolColor, size: 220)
                    .frame(minHeight: 220)
            } else if let safetyKind = SafetySymbolKind(rawValue: symbolName) {
                SafetySymbolView(kind: safetyKind, size: 220)
                    .frame(minHeight: 220)
            } else {
                Image(systemName: symbolName)
                    .font(.system(size: 190, weight: .semibold))
                    .foregroundColor(symbolColor)
            }

            if let caption = question.promptImageCaption, !caption.isEmpty {
                Text(caption)
                    .font(.title.bold())
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.12))
                    .cornerRadius(12)
            }
        }
    }

    private func audioPromptSection(question: Question) -> some View {
        let isMuted = !audioService.isSoundEnabled
        let isPlaying = audioService.isPromptAudioPlaying
        let iconName = isMuted ? "speaker.slash.fill" : (isPlaying ? "waveform" : "play.circle.fill")
        let statusText = isMuted
            ? NSLocalizedString("audio_muted_tap_enable", comment: "Sound muted")
            : (isPlaying ? NSLocalizedString("audio_listening", comment: "Listening...") : NSLocalizedString("audio_replay", comment: "Replay Audio"))

        return VStack(spacing: 22) {
            if !question.text.isEmpty {
                Text(question.text)
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.5)
            }

            Button {
                viewModel.replayAudioPrompt()
            } label: {
                Label(statusText, systemImage: iconName)
                    .font(.title2.bold())
                    .padding(.horizontal, 30)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(isMuted ? .orange : (isPlaying ? .indigo : .blue))
            .disabled(viewModel.isFeedbackShowing)

            if viewModel.isFeedbackShowing, let reveal = question.promptImageCaption, !reveal.isEmpty {
                Text(reveal)
                    .font(.title.bold())
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.12))
                    .cornerRadius(12)
            }
        }
    }

    // MARK: - Game Over Board
    private var gameOverBoard: some View {
        SpatialGameOverBoardView(
            earnedStars: viewModel.earnedStars,
            gameScore: Int(viewModel.gameScore),
            correctCount: viewModel.correctCount,
            wrongCount: viewModel.wrongCount,
            isNewHighScore: viewModel.isNewHighScore,
            newlyUnlockedAchievements: viewModel.newlyUnlockedAchievements,
            gameOverTitle: gameOverTitle,
            onPlayAgain: {
                viewModel.isGameOver = false
                viewModel.startNewGame()
            },
            onReturnToMenu: {
                viewModel.isGameOver = false
                onReturnToMenu()
            }
        )
    }

    private var gameOverTitle: String {
        switch viewModel.earnedStars {
        case 5: return NSLocalizedString("gameover_perfect", comment: "PERFECT!")
        case 4: return NSLocalizedString("gameover_great", comment: "GREAT JOB!")
        case 3: return NSLocalizedString("gameover_good", comment: "GOOD EFFORT!")
        case 2: return NSLocalizedString("gameover_practice", comment: "KEEP PRACTICING!")
        default: return NSLocalizedString("gameover_try_again", comment: "TRY AGAIN!")
        }
    }
}

private struct SpatialGameOverBoardView: View {
    let earnedStars: Int
    let gameScore: Int
    let correctCount: Int
    let wrongCount: Int
    let isNewHighScore: Bool
    let newlyUnlockedAchievements: [String]
    let gameOverTitle: String
    let onPlayAgain: () -> Void
    let onReturnToMenu: () -> Void

    @StateObject private var animator = GameOverAnimationCoordinator()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 8)

            GameOverStarsView(
                earnedStars: earnedStars,
                starSize: 54,
                goldStarSize: 60,
                spacing: 14,
                onSequenceFinished: {
                    animator.startPostStarSequence(
                        targetScore: gameScore,
                        targetCorrect: correctCount,
                        targetWrong: wrongCount,
                        earnedStars: earnedStars,
                        isNewHighScore: isNewHighScore,
                        hasAchievements: !newlyUnlockedAchievements.isEmpty,
                        reduceMotion: reduceMotion
                    )
                }
            )

            Text(gameOverTitle)
                .font(.system(size: 52, weight: .bold, design: .rounded))
                .opacity(animator.showTitle ? 1 : 0)
                .scaleEffect(animator.showTitle ? 1 : 0.88)

            if isNewHighScore {
                Label(NSLocalizedString("gameover_new_high_score", comment: "NEW HIGH SCORE!"), systemImage: "crown.fill")
                    .font(.title3.bold())
                    .foregroundColor(.yellow)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Color.yellow.opacity(0.18))
                    .clipShape(Capsule())
                    .opacity(animator.showHighScore ? 1 : 0)
                    .scaleEffect(animator.showHighScore ? 1 : 0.72)
                    .offset(y: animator.showHighScore ? 0 : 10)
            }

            if !newlyUnlockedAchievements.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "trophy.fill")
                        .font(.title3)
                        .foregroundColor(.orange)
                    Text(newlyUnlockedAchievements.joined(separator: " • "))
                        .font(.headline.bold())
                        .foregroundColor(.orange)
                        .lineLimit(1)
                }
                .opacity(animator.showAchievements ? 1 : 0)
                .scaleEffect(animator.showAchievements ? 1 : 0.76)
                .offset(y: animator.showAchievements ? 0 : 12)
            }

            HStack(spacing: 24) {
                spatialStatBox(
                    icon: "trophy.fill",
                    value: "\(animator.displayedScore) pts",
                    title: NSLocalizedString("gameover_final_score", comment: "Final Score"),
                    color: .blue,
                    isBoxVisible: animator.showScoreBox,
                    isMetaVisible: animator.showScoreMeta,
                    isBouncing: animator.scoreBoxBounce
                )

                spatialStatBox(
                    icon: "checkmark.circle.fill",
                    value: "\(animator.displayedCorrect)",
                    title: NSLocalizedString("gameover_correct_answers", comment: "Correct Answers"),
                    color: .green,
                    isBoxVisible: animator.showCorrectBox,
                    isMetaVisible: animator.showCorrectMeta,
                    isBouncing: animator.correctBoxBounce
                )

                spatialStatBox(
                    icon: "xmark.circle.fill",
                    value: "\(animator.displayedWrong)",
                    title: NSLocalizedString("gameover_wrong_missed", comment: "Wrong / Missed"),
                    color: .red,
                    isBoxVisible: animator.showWrongBox,
                    isMetaVisible: animator.showWrongMeta,
                    isBouncing: animator.wrongBoxBounce
                )
            }
            .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 8)

            HStack(spacing: 28) {
                Button {
                    animator.cancel()
                    onPlayAgain()
                } label: {
                    Text(NSLocalizedString("gameover_play_again", comment: "Play Again"))
                        .font(.title2.bold())
                        .frame(minWidth: 260, minHeight: 60)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)

                Button {
                    animator.cancel()
                    onReturnToMenu()
                } label: {
                    Text(NSLocalizedString("gameover_main_menu", comment: "Main Menu"))
                        .font(.title2.bold())
                        .frame(minWidth: 260, minHeight: 60)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(.vertical, 12)
        .onDisappear {
            animator.cancel()
        }
    }

    private func spatialStatBox(
        icon: String,
        value: String,
        title: String,
        color: Color,
        isBoxVisible: Bool,
        isMetaVisible: Bool,
        isBouncing: Bool
    ) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .opacity(isMetaVisible ? 1 : 0)
                .scaleEffect(isMetaVisible ? 1 : 0.45)

            Text(value)
                .font(.title.bold().monospacedDigit())
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .scaleEffect(isMetaVisible ? 1.0 : 1.18)

            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .opacity(isMetaVisible ? 1 : 0)
                .offset(y: isMetaVisible ? 0 : 6)
        }
        .padding(.vertical, 22)
        .padding(.horizontal, 24)
        .frame(minWidth: 220, maxWidth: 280, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(color.opacity(0.16))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(color.opacity(0.35), lineWidth: 1.5)
        )
        .opacity(isBoxVisible ? 1 : 0)
        .scaleEffect(isBoxVisible ? (isBouncing ? 1.07 : 1.0) : 0.80)
        .offset(y: isBoxVisible ? (isBouncing ? -8 : 0) : 16)
    }
}

enum SpatialVisualHelper {
    static func colorFromName(_ name: String) -> Color {
        switch name.uppercased() {
        case "RED": return .red
        case "BLUE": return .blue
        case "GREEN": return .green
        case "YELLOW": return .yellow
        case "PURPLE": return .purple
        case "ORANGE": return .orange
        case "INDIGO": return .indigo
        case "TEAL": return .teal
        case "PINK": return .pink
        case "CYAN": return .cyan
        case "BROWN": return .brown
        case "PRIMARY": return .primary
        default: return .blue
        }
    }

    static func colorFromHex(_ hex: String) -> Color {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        guard Scanner(string: cleaned).scanHexInt64(&int), cleaned.count == 6 else {
            return .gray
        }
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        return Color(red: r, green: g, blue: b)
    }
}
