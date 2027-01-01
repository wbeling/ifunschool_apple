import Foundation
import Combine
import SwiftUI

enum GameSessionMode {
    case timedScored
    case untimedCasual
}

class GameViewModel: ObservableObject {
    let gameType: GameType
    let level: GameLevel
    let sessionMode: GameSessionMode
    let hasTrackedQuestionPool: Bool
    private let requestedQuestionCount: Int

    private var activePlayerID: String {
        #if os(watchOS)
        return "watch_local"
        #else
        return ScoreStorage.shared.activePlayerID
        #endif
    }

    private static var defaultSessionMode: GameSessionMode {
        #if os(watchOS)
        return .untimedCasual
        #else
        return .timedScored
        #endif
    }

    @Published var currentQuestionIndex: Int = 0
    @Published var totalQuestions: Int = 15
    private var pregeneratedQuestions: [Question] = []
    @Published var currentQuestion: Question? = nil
    @Published var currentQuestionPriorStatus: ItemStatus? = nil

    @Published var timeRemaining: Double = 0.0
    @Published var maxQuestionTime: Double = 20.0
    @Published var questionScore: Double = 0.0
    @Published var gameScore: Double = 0.0

    @Published var correctCount: Int = 0
    @Published var wrongCount: Int = 0

    @Published var selectedAnswerIndex: Int? = nil
    @Published var selectedMultiIndices: Set<Int> = []
    @Published var selectedOrderIndices: [Int] = []
    @Published var isFeedbackShowing: Bool = false
    @Published var isGameOver: Bool = false
    @Published var earnedStars: Int = 0

    // Memory Phase animation state
    @Published var isMemoryPhase: Bool = false
    @Published var currentMemoryStepIndex: Int = 0
    @Published var memoryPreviewCountdown: Double = 0.0

    // Audio Prompt coordination state (B1)
    @Published var isAwaitingInitialAudio: Bool = false
    @Published var audioReplayCount: Int = 0
    @Published var isPaused: Bool = false

    @Published var isNewHighScore: Bool = false
    @Published var isNewStarsRecord: Bool = false
    @Published var newlyUnlockedAchievements: [String] = []

    private var timerSubscription: AnyCancellable?
    private var memoryTimerSubscription: AnyCancellable?
    private var audioStartFallbackWorkItem: DispatchWorkItem?

    init(
        gameType: GameType,
        level: GameLevel,
        currentQuestion: Question? = nil,
        currentQuestionPriorStatus: ItemStatus? = nil,
        totalQuestions: Int? = nil,
        currentQuestionIndex: Int = 1,
        timeRemaining: Double = 15.0,
        gameScore: Double = 0.0,
        autoStart: Bool = false,
        sessionMode: GameSessionMode = GameViewModel.defaultSessionMode
    ) {
        self.gameType = gameType
        self.level = level
        self.sessionMode = sessionMode
        self.hasTrackedQuestionPool = QuestionGenerator.shared.hasTrackedQuestionPool(gameType: gameType, level: level)
        let resolvedCount = totalQuestions ?? QuestionGenerator.shared.TotalQuestions(for: level)
        self.requestedQuestionCount = resolvedCount
        self.totalQuestions = resolvedCount
        self.maxQuestionTime = max(1.0, currentQuestion?.maxTime ?? QuestionGenerator.shared.getMaxTime(for: level))
        self.currentQuestion = currentQuestion
        self.currentQuestionPriorStatus = currentQuestionPriorStatus
        self.currentQuestionIndex = currentQuestionIndex
        self.timeRemaining = timeRemaining
        self.gameScore = gameScore
        
        if autoStart {
            startNewGame()
        }
    }

    func startNewGame() {
        currentQuestionIndex = 0
        currentQuestionPriorStatus = nil
        gameScore = 0.0
        correctCount = 0
        wrongCount = 0
        isGameOver = false
        isPaused = false
        earnedStars = 0
        isNewHighScore = false
        isNewStarsRecord = false
        newlyUnlockedAchievements = []
        
        self.pregeneratedQuestions = QuestionGenerator.shared.generateGameQuestions(
            gameType: gameType,
            level: level,
            playerID: activePlayerID,
            count: requestedQuestionCount
        )
        self.totalQuestions = pregeneratedQuestions.count
        #if !os(watchOS)
        if sessionMode == .timedScored {
            if gameType.suppressesBackgroundMusic {
                AudioService.shared.stopMusic()
            } else {
                AudioService.shared.startMusic()
            }
        }
        #endif
        loadNextQuestion()
    }

    func loadNextQuestion() {
        guard !isGameOver else { return }
        stopTimer()
        stopMemoryTimer()
        cancelAudioStartCoordinator()
        #if !os(watchOS)
        AudioService.shared.stopAudioPrompt()
        #endif
        selectedAnswerIndex = nil
        selectedMultiIndices = []
        selectedOrderIndices = []
        audioReplayCount = 0
        isAwaitingInitialAudio = false
        isPaused = false
        isFeedbackShowing = false

        if currentQuestionIndex >= totalQuestions {
            finishGame()
            return
        }

        currentQuestionIndex += 1
        let questionIndex = currentQuestionIndex - 1
        guard questionIndex >= 0 && questionIndex < pregeneratedQuestions.count else {
            finishGame()
            return
        }
        let question = pregeneratedQuestions[questionIndex]
        self.currentQuestion = question
        if hasTrackedQuestionPool && !question.itemKey.isEmpty {
            self.currentQuestionPriorStatus = ItemProgressTracker.shared.getStatus(
                for: question.itemKey,
                playerID: activePlayerID
            )
        } else {
            self.currentQuestionPriorStatus = nil
        }
        self.maxQuestionTime = max(1.0, question.maxTime)
        self.timeRemaining = question.maxTime
        self.questionScore = question.maxTime * QuestionGenerator.shared.scoreMultiplier(for: level)

        if let steps = question.memorySteps, !steps.isEmpty {
            startMemoryStepsPhase(stepsCount: steps.count)
        } else if let gridItems = question.memoryGridItems, !gridItems.isEmpty, let previewSecs = question.memoryPreviewSeconds {
            startMemoryGridPhase(seconds: previewSecs)
        } else if let audioPrompt = question.audioPrompt, question.autoPlayAudioPrompt {
            isMemoryPhase = false
            startInitialAudioCoordination(prompt: audioPrompt, questionID: question.id)
        } else {
            isMemoryPhase = false
            startTimer()
        }
    }

    private func startInitialAudioCoordination(prompt: AudioPrompt, questionID: UUID) {
        #if os(watchOS)
        isAwaitingInitialAudio = false
        startTimer()
        return
        #else
        guard AudioService.shared.isSoundEnabled else {
            isAwaitingInitialAudio = false
            startTimer()
            return
        }

        isAwaitingInitialAudio = true
        let maxHoldDelay = min(4.0, prompt.estimatedDuration + 0.4)
        let fallbackWork = DispatchWorkItem { [weak self] in
            guard let self = self,
                  !self.isGameOver,
                  !self.isFeedbackShowing,
                  self.currentQuestion?.id == questionID,
                  self.isAwaitingInitialAudio else { return }
            self.isAwaitingInitialAudio = false
            self.startTimer()
        }
        audioStartFallbackWorkItem = fallbackWork
        DispatchQueue.main.asyncAfter(deadline: .now() + maxHoldDelay, execute: fallbackWork)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            guard let self = self,
                  !self.isGameOver,
                  !self.isFeedbackShowing,
                  self.currentQuestion?.id == questionID else { return }

            AudioService.shared.playAudioPrompt(prompt) { [weak self] in
                guard let self = self,
                      !self.isGameOver,
                      !self.isFeedbackShowing,
                      self.currentQuestion?.id == questionID else { return }
                self.cancelAudioStartCoordinator()
                if self.isAwaitingInitialAudio {
                    self.isAwaitingInitialAudio = false
                    self.startTimer()
                }
            }
        }
        #endif
    }

    private func cancelAudioStartCoordinator() {
        audioStartFallbackWorkItem?.cancel()
        audioStartFallbackWorkItem = nil
    }

    func replayAudioPrompt() {
        #if !os(watchOS)
        guard !isGameOver, !isFeedbackShowing, let prompt = currentQuestion?.audioPrompt else { return }
        if !AudioService.shared.isSoundEnabled {
            AudioService.shared.isSoundEnabled = true
        }
        audioReplayCount += 1
        AudioService.shared.playAudioPrompt(prompt)
        #endif
    }

    private func startMemoryStepsPhase(stepsCount: Int) {
        guard !isGameOver else { return }
        isMemoryPhase = true
        currentMemoryStepIndex = 0
        stopMemoryTimer()

        let stepDuration: Double = 1.2
        memoryTimerSubscription = Timer.publish(every: stepDuration, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, !self.isGameOver else { return }
                if self.currentMemoryStepIndex < stepsCount - 1 {
                    self.currentMemoryStepIndex += 1
                    HapticService.shared.playSelection()
                } else {
                    // Memory sequence finished! Activate question countdown and answers grid
                    self.stopMemoryTimer()
                    self.isMemoryPhase = false
                    self.startTimer()
                }
            }
    }

    private func startMemoryGridPhase(seconds: Double) {
        guard !isGameOver else { return }
        isMemoryPhase = true
        memoryPreviewCountdown = seconds
        stopMemoryTimer()

        memoryTimerSubscription = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, !self.isGameOver else { return }
                if self.memoryPreviewCountdown > 0.1 {
                    self.memoryPreviewCountdown -= 0.1
                } else {
                    self.memoryPreviewCountdown = 0.0
                    self.stopMemoryTimer()
                    self.isMemoryPhase = false
                    self.startTimer()
                }
            }
    }

    private func stopMemoryTimer() {
        memoryTimerSubscription?.cancel()
        memoryTimerSubscription = nil
    }

    private func startTimer() {
        stopTimer()
        guard sessionMode == .timedScored, !isGameOver else { return }
        timerSubscription = Timer.publish(every: 0.05, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, !self.isFeedbackShowing, !self.isGameOver, !self.isMemoryPhase, !self.isPaused else { return }
                
                if self.timeRemaining > 0.05 {
                    self.timeRemaining -= 0.05
                    self.questionScore = self.timeRemaining * QuestionGenerator.shared.scoreMultiplier(for: self.level)
                } else {
                    self.timeRemaining = 0
                    self.questionScore = 0
                    self.handleTimeExpired()
                }
            }
    }

    private func stopTimer() {
        timerSubscription?.cancel()
        timerSubscription = nil
    }

    func selectAnswer(index: Int) {
        guard !isGameOver, !isMemoryPhase, !isFeedbackShowing, selectedAnswerIndex == nil, let question = currentQuestion else { return }

        if case .multiSelect = question.interactionMode {
            if selectedMultiIndices.contains(index) {
                selectedMultiIndices.remove(index)
            } else {
                selectedMultiIndices.insert(index)
            }
            HapticService.shared.playSelection()
            return
        }

        if case .tapToOrder = question.interactionMode {
            if let existingPos = selectedOrderIndices.firstIndex(of: index) {
                selectedOrderIndices.remove(at: existingPos)
            } else {
                selectedOrderIndices.append(index)
            }
            HapticService.shared.playSelection()
            return
        }

        stopTimer()
        cancelAudioStartCoordinator()
        isAwaitingInitialAudio = false
        #if !os(watchOS)
        AudioService.shared.stopAudioPrompt()
        #endif
        selectedAnswerIndex = index
        isFeedbackShowing = true

        let isCorrect = (index == question.correctIndex)
        ItemProgressTracker.shared.updateStatus(itemKey: question.itemKey, isCorrect: isCorrect, playerID: activePlayerID)

        if isCorrect {
            correctCount += 1
            if sessionMode == .timedScored {
                gameScore += questionScore
            }
            #if !os(watchOS)
            AudioService.shared.playGoodSound()
            #endif
            HapticService.shared.playSuccess()
        } else {
            wrongCount += 1
            #if !os(watchOS)
            AudioService.shared.playBadSound()
            #endif
            HapticService.shared.playError()
        }

        // Transition to next question after feedback delay
        let delay: Double = sessionMode == .untimedCasual ? 0.9 : 1.0
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self = self, !self.isGameOver else { return }
            self.loadNextQuestion()
        }
    }

    func submitMultiSelectAnswer() {
        guard !isGameOver, !isMemoryPhase, !isFeedbackShowing,
              let question = currentQuestion,
              case .multiSelect(let correctIndices) = question.interactionMode,
              !selectedMultiIndices.isEmpty else { return }

        stopTimer()
        cancelAudioStartCoordinator()
        isAwaitingInitialAudio = false
        #if !os(watchOS)
        AudioService.shared.stopAudioPrompt()
        #endif
        isFeedbackShowing = true

        let isCorrect = (selectedMultiIndices == correctIndices)
        ItemProgressTracker.shared.updateStatus(itemKey: question.itemKey, isCorrect: isCorrect, playerID: activePlayerID)

        if isCorrect {
            correctCount += 1
            if sessionMode == .timedScored {
                gameScore += questionScore
            }
            #if !os(watchOS)
            AudioService.shared.playGoodSound()
            #endif
            HapticService.shared.playSuccess()
        } else {
            wrongCount += 1
            #if !os(watchOS)
            AudioService.shared.playBadSound()
            #endif
            HapticService.shared.playError()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            guard let self = self, !self.isGameOver else { return }
            self.loadNextQuestion()
        }
    }

    func resetOrderSelection() {
        guard !isGameOver, !isMemoryPhase, !isFeedbackShowing, !selectedOrderIndices.isEmpty else { return }
        selectedOrderIndices = []
        HapticService.shared.playSelection()
    }

    func submitTapToOrderAnswer() {
        guard !isGameOver, !isMemoryPhase, !isFeedbackShowing,
              let question = currentQuestion,
              case .tapToOrder(let correctOrder) = question.interactionMode,
              selectedOrderIndices.count == correctOrder.count else { return }

        stopTimer()
        cancelAudioStartCoordinator()
        isAwaitingInitialAudio = false
        #if !os(watchOS)
        AudioService.shared.stopAudioPrompt()
        #endif
        isFeedbackShowing = true

        let isCorrect = (selectedOrderIndices == correctOrder)
        ItemProgressTracker.shared.updateStatus(itemKey: question.itemKey, isCorrect: isCorrect, playerID: activePlayerID)

        if isCorrect {
            correctCount += 1
            if sessionMode == .timedScored {
                gameScore += questionScore
            }
            #if !os(watchOS)
            AudioService.shared.playGoodSound()
            #endif
            HapticService.shared.playSuccess()
        } else {
            wrongCount += 1
            #if !os(watchOS)
            AudioService.shared.playBadSound()
            #endif
            HapticService.shared.playError()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [weak self] in
            guard let self = self, !self.isGameOver else { return }
            self.loadNextQuestion()
        }
    }

    private func handleTimeExpired() {
        guard sessionMode == .timedScored, !isGameOver else { return }
        stopTimer()
        cancelAudioStartCoordinator()
        isAwaitingInitialAudio = false
        #if !os(watchOS)
        AudioService.shared.stopAudioPrompt()
        #endif
        if let question = currentQuestion {
            ItemProgressTracker.shared.updateStatus(itemKey: question.itemKey, isCorrect: false, playerID: activePlayerID)
        }
        wrongCount += 1
        isFeedbackShowing = true
        selectedAnswerIndex = -1 // No answer selected in time
        #if !os(watchOS)
        AudioService.shared.playBadSound()
        #endif
        HapticService.shared.playError()

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self, !self.isGameOver else { return }
            self.loadNextQuestion()
        }
    }

    private func finishGame() {
        isGameOver = true
        stopTimer()
        stopMemoryTimer()
        cancelAudioStartCoordinator()
        #if !os(watchOS)
        AudioService.shared.stopAudioPrompt()
        #endif

        guard sessionMode == .timedScored else {
            return
        }

        #if !os(watchOS)
        let accuracy = Double(correctCount) / Double(max(1, totalQuestions))
        if accuracy >= 1.0 {
            earnedStars = 5 // Gold star!
        } else if accuracy >= 0.8 {
            earnedStars = 4
        } else if accuracy >= 0.6 {
            earnedStars = 3
        } else if accuracy >= 0.4 {
            earnedStars = 2
        } else if accuracy >= 0.2 {
            earnedStars = 1
        } else {
            earnedStars = 0
        }

        // Play Game Over Sound
        AudioService.shared.playGameOverSound()

        // 1. Save score to ScoreStorage
        let totalSecondsTaken = Int(maxQuestionTime * Double(totalQuestions) - timeRemaining)
        let saveResult = ScoreStorage.shared.saveScore(
            gameType: gameType,
            level: level,
            score: gameScore,
            stars: earnedStars,
            time: max(1, totalSecondsTaken)
        )

        self.isNewHighScore = saveResult.isNewHighScore
        self.isNewStarsRecord = saveResult.isNewStarsRecord

        if earnedStars > 0 {
            StreakTracker.shared.recordGameCompleted(stars: earnedStars, affectedLevel: level) { [weak self] in
                guard let self = self else { return }
                let totalGold = ScoreStorage.shared.totalGoldStars
                let totalSilver = ScoreStorage.shared.totalSilverStars
                let totalScore = ScoreStorage.shared.totalScore

                let newUnlocks = AchievementService.shared.evaluateAndReport(
                    totalGoldStars: totalGold,
                    totalSilverStars: totalSilver,
                    totalScore: totalScore,
                    affectedLevel: self.level
                )
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    self.newlyUnlockedAchievements = newUnlocks
                }
            }
        } else {
            let totalGold = ScoreStorage.shared.totalGoldStars
            let totalSilver = ScoreStorage.shared.totalSilverStars
            let totalScore = ScoreStorage.shared.totalScore

            let newUnlocks = AchievementService.shared.evaluateAndReport(
                totalGoldStars: totalGold,
                totalSilverStars: totalSilver,
                totalScore: totalScore,
                affectedLevel: self.level
            )
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                self.newlyUnlockedAchievements = newUnlocks
            }
        }

        // 3. Record Game Completed and check App Store Review Prompt metrics
        ReviewPromptService.shared.recordGameCompletedAndCheckReview()
        #endif
    }

    func abortGame() {
        isGameOver = true
        stopTimer()
        stopMemoryTimer()
        cancelAudioStartCoordinator()
        #if !os(watchOS)
        AudioService.shared.stopAudioPrompt()
        AudioService.shared.stopMusic()
        #endif
    }

    deinit {
        stopTimer()
        stopMemoryTimer()
        cancelAudioStartCoordinator()
        #if !os(watchOS)
        AudioService.shared.stopAudioPrompt()
        AudioService.shared.stopMusic()
        #endif
    }
    static func mock(
        gameType: GameType = .addition,
        level: GameLevel = .easy,
        question: Question? = nil,
        currentQuestionPriorStatus: ItemStatus? = nil,
        totalQuestions: Int = 15,
        currentQuestionIndex: Int = 1,
        timeRemaining: Double = 15.0,
        gameScore: Double = 120.0,
        selectedAnswerIndex: Int? = nil,
        isFeedbackShowing: Bool = false,
        isGameOver: Bool = false,
        earnedStars: Int = 0,
        correctCount: Int = 0,
        wrongCount: Int = 0,
        isMemoryPhase: Bool = false,
        currentMemoryStepIndex: Int = 0,
        memoryPreviewCountdown: Double = 0.0
    ) -> GameViewModel {
        let vm = GameViewModel(
            gameType: gameType,
            level: level,
            currentQuestion: question,
            currentQuestionPriorStatus: currentQuestionPriorStatus,
            totalQuestions: totalQuestions,
            currentQuestionIndex: currentQuestionIndex,
            timeRemaining: timeRemaining,
            gameScore: gameScore,
            autoStart: false
        )
        vm.selectedAnswerIndex = selectedAnswerIndex
        vm.isFeedbackShowing = isFeedbackShowing
        vm.isGameOver = isGameOver
        vm.earnedStars = earnedStars
        vm.correctCount = correctCount
        vm.wrongCount = wrongCount
        vm.isMemoryPhase = isMemoryPhase
        vm.currentMemoryStepIndex = currentMemoryStepIndex
        vm.memoryPreviewCountdown = memoryPreviewCountdown
        return vm
    }

    static func mockMemoryMath(step: String = "+5") -> GameViewModel {
        let playerID: String = {
            #if os(watchOS)
            return "watch_local"
            #else
            return ScoreStorage.shared.activePlayerID
            #endif
        }()
        let baseQuestion = QuestionGenerator.shared.generateGameQuestions(
            gameType: .memoryAdd,
            level: .easy,
            playerID: playerID,
            count: 1
        ).first

        var steps = baseQuestion?.memorySteps ?? [step, "+3", "-2", "+4"]
        if !steps.isEmpty {
            steps[0] = step
        }

        let memoryQuestion = Question(
            text: baseQuestion?.text ?? NSLocalizedString("prompt_memory_math_final", comment: "Final result"),
            subtext: baseQuestion?.subtext ?? NSLocalizedString("prompt_memory_math_subtext", comment: "Remember operations"),
            options: baseQuestion?.options ?? ["12", "15", "17", "20"],
            correctIndex: baseQuestion?.correctIndex ?? 1,
            maxTime: baseQuestion?.maxTime ?? 20.0,
            memorySteps: steps
        )

        return GameViewModel.mock(
            gameType: .memoryAdd,
            level: .easy,
            question: memoryQuestion,
            totalQuestions: 15,
            currentQuestionIndex: 1,
            timeRemaining: 15.0,
            gameScore: 100.0,
            isMemoryPhase: true,
            currentMemoryStepIndex: 0
        )
    }

    static func mockMemoryShapes() -> GameViewModel {
        let playerID: String = {
            #if os(watchOS)
            return "watch_local"
            #else
            return ScoreStorage.shared.activePlayerID
            #endif
        }()
        let generatedQuestion = QuestionGenerator.shared.generateGameQuestions(
            gameType: .memoryShapes,
            level: .easy,
            playerID: playerID,
            count: 1
        ).first ?? Question(
            text: "How many circles?",
            subtext: "Remember the shapes",
            options: ["2", "3", "4", "5"],
            correctIndex: 1,
            maxTime: 20.0,
            memoryGridItems: [
                MemoryGridItem(shapeSymbol: "circle.fill", colorName: "BLUE"),
                MemoryGridItem(shapeSymbol: "square.fill", colorName: "PURPLE"),
                MemoryGridItem(shapeSymbol: "triangle.fill", colorName: "ORANGE"),
                MemoryGridItem(shapeSymbol: "star.fill", colorName: "YELLOW"),
                MemoryGridItem(shapeSymbol: "circle.fill", colorName: "GREEN"),
                MemoryGridItem(shapeSymbol: "diamond.fill", colorName: "RED")
            ],
            memoryPreviewSeconds: 6.0
        )

        let countdown = generatedQuestion.memoryPreviewSeconds ?? 6.0

        return GameViewModel.mock(
            gameType: .memoryShapes,
            level: .easy,
            question: generatedQuestion,
            totalQuestions: 15,
            currentQuestionIndex: 2,
            timeRemaining: 15.0,
            gameScore: 160.0,
            isMemoryPhase: true,
            memoryPreviewCountdown: countdown
        )
    }
}

struct QuestionHistoryBadge: View {
    enum Size {
        case watch
        case compact
        case regular
        case large

        var iconSize: CGFloat {
            switch self {
            case .watch: return 13
            case .compact: return 16
            case .regular: return 18
            case .large: return 28
            }
        }

        var labelFontSize: CGFloat {
            switch self {
            case .watch: return 8.5
            case .compact: return 9.5
            case .regular: return 10.5
            case .large: return 16
            }
        }

        var pillHorizontalPadding: CGFloat {
            switch self {
            case .watch: return 4.5
            case .compact: return 6
            case .regular: return 7
            case .large: return 12
            }
        }

        var pillVerticalPadding: CGFloat {
            switch self {
            case .watch: return 1.5
            case .compact: return 2
            case .regular: return 2.5
            case .large: return 5
            }
        }
    }

    let status: ItemStatus
    var size: Size = .regular

    var body: some View {
        Group {
            switch status {
            case .correct:
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: size.iconSize, weight: .semibold))
                    .foregroundColor(.green)
                    .accessibilityLabel(NSLocalizedString("progress_filter_correct", comment: "Correct"))
            case .incorrect:
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: size.iconSize, weight: .semibold))
                    .foregroundColor(.red)
                    .accessibilityLabel(NSLocalizedString("progress_filter_incorrect", comment: "Incorrect"))
            case .notAsked:
                Text(NSLocalizedString("question_badge_new", comment: "NEW"))
                    .font(.system(size: size.labelFontSize, weight: .bold, design: .rounded))
                    .foregroundColor(.blue)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.horizontal, size.pillHorizontalPadding)
                    .padding(.vertical, size.pillVerticalPadding)
                    .background(Color.blue.opacity(0.15))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(Color.blue.opacity(0.3), lineWidth: 0.75)
                    )
                    .accessibilityLabel(NSLocalizedString("question_badge_new", comment: "New"))
            }
        }
        .accessibilityIdentifier("question_history_badge_\(status.rawValue)")
        .allowsHitTesting(false)
    }
}
