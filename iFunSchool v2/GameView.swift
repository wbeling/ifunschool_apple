import SwiftUI
#if canImport(GameKit)
import GameKit
#endif

struct GameView: View {
    @StateObject private var viewModel: GameViewModel
    @ObservedObject private var audioService = AudioService.shared
    @Environment(\.presentationMode) private var presentationMode
    @State private var showAbortAlert: Bool = false
    var onDismiss: (() -> Void)? = nil

    init(viewModel: GameViewModel, onDismiss: (() -> Void)? = nil) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onDismiss = onDismiss
    }

    init(gameType: GameType, level: GameLevel, onDismiss: (() -> Void)? = nil) {
        _viewModel = StateObject(wrappedValue: GameViewModel(gameType: gameType, level: level, autoStart: false))
        self.onDismiss = onDismiss
    }

    var body: some View {
        Group {
            if viewModel.isGameOver {
                gameOverView
            } else {
                gamePlayContent
            }
        }
        .background(FunColors.bgColor.ignoresSafeArea())
        #if os(iOS) || os(tvOS) || os(visionOS)
        .navigationBarHidden(true)
        #endif
        .onAppear {
            #if os(tvOS)
            GKAccessPoint.shared.isActive = false
            #endif
            if viewModel.currentQuestion == nil && !viewModel.isGameOver {
                viewModel.startNewGame()
            }
        }
        .onDisappear {
            #if os(tvOS)
            if GKLocalPlayer.local.isAuthenticated {
                GKAccessPoint.shared.isActive = true
            }
            #endif
            viewModel.abortGame()
        }
        .onChange(of: showAbortAlert) { isPresented in
            viewModel.isPaused = isPresented
        }
        #if os(tvOS) || os(macOS)
        .onExitCommand {
            if viewModel.isGameOver {
                dismissView()
            } else if !showAbortAlert {
                showAbortAlert = true
            }
        }
        #endif
        .alert(
            NSLocalizedString("alert_quit_title", comment: "Quit Title"),
            isPresented: $showAbortAlert
        ) {
            Button(NSLocalizedString("alert_quit_action", comment: "Quit"), role: .destructive) {
                viewModel.abortGame()
                dismissView()
            }
            Button(NSLocalizedString("common_cancel", comment: "Cancel"), role: .cancel) { }
        } message: {
            Text(NSLocalizedString("alert_quit_message", comment: "Quit Message"))
        }
    }

    private func dismissView() {
        if let onDismiss = onDismiss {
            onDismiss()
        } else {
            presentationMode.wrappedValue.dismiss()
        }
    }

    // MARK: - Game Gameplay Content
    private var gamePlayContent: some View {
        GeometryReader { proxy in
            if isCompactLandscape(for: proxy.size) {
                compactLandscapeGamePlayContent(size: proxy.size)
            } else {
                standardGamePlayContent
                    .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
    }

    private func isCompactLandscape(for size: CGSize) -> Bool {
        #if os(tvOS)
        return false
        #else
        return size.width > size.height && size.height < 580
        #endif
    }

    private var standardGamePlayContent: some View {
        VStack(spacing: 0) {
            // Header Bar (Quit, Progress & Score, Game Title)
            headerBar

            // Question Countdown Timer Bar
            timerProgressBar
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 16)

            // Main Question Card
            if let question = viewModel.currentQuestion {
                questionCard(question: question)
                    .padding(.horizontal, 16)
            } else {
                Spacer()
            }

            Spacer(minLength: 16)

            // 4 Answer Options (2x2 Grid)
            if let question = viewModel.currentQuestion {
                answerGrid(question: question)
            }

            Spacer(minLength: 24)
        }
        .padding(.horizontal, 16)
    }

    private func compactLandscapeGamePlayContent(size: CGSize) -> some View {
        let horizontalInset: CGFloat = 16
        let topChromeHeight: CGFloat = 68
        let bottomInset: CGFloat = 10
        let bodyWidth = max(200, size.width - horizontalInset * 2)
        let bodyHeight = max(160, size.height - topChromeHeight - bottomInset)

        return VStack(spacing: 0) {
            compactLandscapeHeaderBar

            compactLandscapeTimerBar

            if let question = viewModel.currentQuestion {
                if viewModel.isMemoryPhase, let gridItems = question.memoryGridItems, !gridItems.isEmpty {
                    // During memory grid preview, use full width so all tiles fit comfortably
                    questionCard(
                        question: question,
                        isCompactLandscape: true,
                        availableBodySize: CGSize(width: bodyWidth, height: bodyHeight)
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // Side-by-side split: Question on the left, 2x2 answers on the right
                    HStack(spacing: 14) {
                        questionCard(
                            question: question,
                            isCompactLandscape: true,
                            availableBodySize: CGSize(
                                width: max(120, (bodyWidth - 14) * 0.5),
                                height: bodyHeight
                            )
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                        answerGrid(question: question, isCompactLandscape: true)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                Spacer()
            }
        }
        .padding(.horizontal, horizontalInset)
        .padding(.bottom, bottomInset)
        .frame(width: size.width, height: size.height, alignment: .top)
    }

    private var compactLandscapeHeaderBar: some View {
        HStack(spacing: 8) {
            Button(action: {
                showAbortAlert = true
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.subheadline.bold())
                    Text(LocalizedStringKey("btn_quit"))
                        .font(.subheadline)
                        .lineLimit(1)
                }
                .fixedSize()
                .foregroundColor(.red)
            }
            .buttonStyle(FunHeaderButtonStyle())

            Text(viewModel.gameType.title)
                .font(.subheadline.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .foregroundColor(.primary)

            Spacer(minLength: 8)

            HStack(spacing: 4) {
                Image(systemName: "number.circle.fill")
                    .font(.caption)
                    .foregroundColor(.blue)
                Text("\(viewModel.currentQuestionIndex) / \(viewModel.totalQuestions)")
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .fixedSize()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(10)

            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .font(.caption)
                    .foregroundColor(.orange)
                Text("\(Int(viewModel.gameScore)) pts")
                    .font(.caption.weight(.bold))
                    .lineLimit(1)
                    .fixedSize()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Color.orange.opacity(0.1))
            .cornerRadius(10)
        }
        .padding(.top, 6)
        .padding(.bottom, 4)
    }

    private var compactLandscapeTimerBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))

                if viewModel.isMemoryPhase && viewModel.currentQuestion?.memoryGridItems != nil {
                    let ratio = min(max(viewModel.memoryPreviewCountdown / max(1.0, viewModel.currentQuestion?.memoryPreviewSeconds ?? 1.0), 0), 1)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.purple)
                        .frame(width: geometry.size.width * CGFloat(ratio))
                        .animation(.linear(duration: 0.1), value: viewModel.memoryPreviewCountdown)
                } else {
                    let ratio = min(max(viewModel.timeRemaining / max(1.0, viewModel.maxQuestionTime), 0), 1)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(timerColor)
                        .frame(width: geometry.size.width * CGFloat(ratio))
                        .animation(.linear(duration: 0.05), value: viewModel.timeRemaining)
                }
            }
        }
        .frame(height: 8)
        .padding(.bottom, 10)
    }

    // MARK: - Header Bar
    private var headerBar: some View {
        VStack(spacing: 4) {
            HStack(alignment: .center, spacing: 8) {
                Button(action: {
                    showAbortAlert = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.headline)
                        Text(LocalizedStringKey("btn_quit"))
                            .font(.body)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundColor(.red)
                }
                .buttonStyle(FunHeaderButtonStyle())

                Spacer(minLength: 8)

                HStack(spacing: 8) {
                    // Question Counter
                    HStack(spacing: 5) {
                        Image(systemName: "number.circle.fill")
                            .foregroundColor(.blue)
                        Text("\(viewModel.currentQuestionIndex) / \(viewModel.totalQuestions)")
                            .font(progressCounterFont.monospacedDigit())
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)

                    // Total Score
                    HStack(spacing: 5) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.orange)
                        Text("\(Int(viewModel.gameScore)) pts")
                            .font(progressCounterFont.weight(.bold).monospacedDigit())
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(12)
                }
            }

            Text(viewModel.gameType.title)
                .font(headerTitleFont)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 8)
        }
        .padding(.vertical, 8)
    }

    // MARK: - Timer Bar
    private var timerProgressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.gray.opacity(0.2))

                if viewModel.isMemoryPhase && viewModel.currentQuestion?.memoryGridItems != nil {
                    // Memory Grid Preview Countdown
                    let ratio = min(max(viewModel.memoryPreviewCountdown / max(1.0, viewModel.currentQuestion?.memoryPreviewSeconds ?? 1.0), 0), 1)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.purple)
                        .frame(width: geometry.size.width * CGFloat(ratio))
                        .animation(.linear(duration: 0.1), value: viewModel.memoryPreviewCountdown)
                } else {
                    // Question Timer Countdown
                    let ratio = min(max(viewModel.timeRemaining / max(1.0, viewModel.maxQuestionTime), 0), 1)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(timerColor)
                        .frame(width: geometry.size.width * CGFloat(ratio))
                        .animation(.linear(duration: 0.05), value: viewModel.timeRemaining)
                }
            }
        }
        .frame(height: 10)
    }

    private var timerColor: Color {
        let ratio = viewModel.timeRemaining / max(1.0, viewModel.maxQuestionTime)
        if ratio > 0.5 {
            return .green
        } else if ratio > 0.25 {
            return .orange
        } else {
            return .red
        }
    }

    // MARK: - Question Card
    private func questionCard(
        question: Question,
        isCompactLandscape: Bool = false,
        availableBodySize: CGSize? = nil
    ) -> some View {
        let effectiveFlagMaxHeight: CGFloat = {
            if isCompactLandscape, let bodySize = availableBodySize {
                return min(max(flagMaxHeight, 160), max(88, bodySize.height - 68))
            }
            return flagMaxHeight
        }()
        let effectiveFlagMaxWidth: CGFloat = {
            if isCompactLandscape, let bodySize = availableBodySize {
                return min(flagMaxWidth, max(120, bodySize.width - 36))
            }
            return flagMaxWidth
        }()

        return VStack(spacing: isCompactLandscape ? 10 : 16) {
            if viewModel.isMemoryPhase {
                if let gridItems = question.memoryGridItems, !gridItems.isEmpty {
                    // Memory Grid Preview Phase (Multiple shapes displayed at once)
                    VStack(spacing: isCompactLandscape ? 8 : 14) {
                        HStack(spacing: 6) {
                            Image(systemName: "eye.fill")
                                .font(isCompactLandscape ? .subheadline.bold() : bannerTitleFont)
                                .foregroundColor(.purple)
                            Text(NSLocalizedString("game_try_to_remember", comment: "Try to remember:"))
                                .font(isCompactLandscape ? .subheadline.bold() : bannerTitleFont)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .foregroundColor(.purple)
                            Spacer()
                            Text(String(format: "%.1fs", viewModel.memoryPreviewCountdown))
                                .font(isCompactLandscape ? .subheadline.bold().monospacedDigit() : bannerTitleFont)
                                .lineLimit(1)
                                .foregroundColor(.purple)
                        }
                        .padding(.horizontal, 8)

                        if isCompactLandscape, let bodySize = availableBodySize {
                            let gridSpacing: CGFloat = 8
                            let count = gridItems.count
                            let colCount: Int = count <= 8 ? 4 : (count <= 18 ? 6 : 8)
                            let rowCount = max(1, Int(ceil(Double(count) / Double(colCount))))
                            let availW = max(120, bodySize.width - 32)
                            let availH = max(80, bodySize.height - 64)
                            let maxTileW = (availW - CGFloat(colCount - 1) * gridSpacing) / CGFloat(colCount)
                            let maxTileH = (availH - CGFloat(rowCount - 1) * gridSpacing) / CGFloat(rowCount)
                            let tileSize = max(32, min(maxTileW, maxTileH, memoryShapeTileSize))
                            let iconSize = tileSize * 0.65
                            let columns = Array(
                                repeating: GridItem(.fixed(tileSize), spacing: gridSpacing),
                                count: colCount
                            )

                            LazyVGrid(columns: columns, alignment: .center, spacing: gridSpacing) {
                                ForEach(gridItems) { item in
                                    Image(systemName: item.shapeSymbol)
                                        .font(.system(size: iconSize))
                                        .foregroundColor(colorFromName(item.colorName))
                                        .frame(width: tileSize, height: tileSize)
                                        .background(FunColors.bgColor3)
                                        .cornerRadius(min(14, tileSize * 0.2))
                                        .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 1)
                                }
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            let columns = [
                                GridItem(.adaptive(minimum: memoryGridColumnRange.min, maximum: memoryGridColumnRange.max), spacing: 14)
                            ]

                            HStack {
                                Spacer(minLength: 0)
                                LazyVGrid(columns: columns, alignment: .center, spacing: 14) {
                                    ForEach(gridItems) { item in
                                        Image(systemName: item.shapeSymbol)
                                            .font(.system(size: memoryShapeIconSize))
                                            .foregroundColor(colorFromName(item.colorName))
                                            .frame(width: memoryShapeTileSize, height: memoryShapeTileSize)
                                            .background(FunColors.bgColor3)
                                            .cornerRadius(14)
                                            .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 1)
                                    }
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 8)
                        }
                    }
                } else if let steps = question.memorySteps, !steps.isEmpty, viewModel.currentMemoryStepIndex < steps.count {
                    // Memory Sequential Steps (Addition, Subtraction, Operations)
                    let currentStepItem = steps[viewModel.currentMemoryStepIndex]

                    VStack(spacing: isCompactLandscape ? 8 : 12) {
                        Text(question.subtext ?? NSLocalizedString("prompt_memory_math_subtext", comment: "Memorize operations:"))
                            .font(subtextFontSize)
                            .lineLimit(2)
                            .minimumScaleFactor(0.6)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)

                        Text(currentStepItem)
                            .font(.system(size: memoryStepMaxSize, weight: .bold, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.3)
                            .foregroundColor(.blue)
                            .layoutPriority(1)
                            .transition(.scale.combined(with: .opacity))
                            .id("math_\(viewModel.currentMemoryStepIndex)")

                        Text(String(format: NSLocalizedString("game_step_format", comment: "Step %d of %d"), viewModel.currentMemoryStepIndex + 1, steps.count))
                            .font(subtextFontSize.weight(.bold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, isCompactLandscape ? 4 : 12)
                }
            } else {
                // Post-Memory Question Prompt or Standard Question
                if let subtext = question.subtext {
                    Text(subtext)
                        .font(subtextFontSize)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                if let flagImageName = question.flagImageName {
                    // Image Display (Flags, Clocks, Music, Traffic Signs, Template Silhouettes)
                    VStack(spacing: isCompactLandscape ? 6 : 10) {
                        #if canImport(UIKit)
                        if let uiImage = UIImage(named: flagImageName) ?? UIImage(named: "\(flagImageName).png") {
                            if question.promptImageIsTemplate {
                                Image(uiImage: uiImage)
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: effectiveFlagMaxWidth, maxHeight: effectiveFlagMaxHeight)
                            } else {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: effectiveFlagMaxWidth, maxHeight: effectiveFlagMaxHeight)
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    )
                                    .shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 3)
                            }
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.blue.opacity(0.1))
                                    .frame(width: effectiveFlagMaxWidth * 0.75, height: effectiveFlagMaxHeight * 0.75)

                                Image(systemName: viewModel.gameType.usesTrafficSigns ? "signpost.right.fill" : "flag.fill")
                                    .font(.system(size: effectiveFlagMaxHeight * 0.35))
                                    .foregroundColor(viewModel.gameType.usesTrafficSigns ? .red : .blue)
                            }
                        }
                        #elseif canImport(AppKit)
                        if let nsImage = NSImage(named: flagImageName) ?? NSImage(named: "\(flagImageName).png") {
                            if question.promptImageIsTemplate {
                                Image(nsImage: nsImage)
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: effectiveFlagMaxWidth, maxHeight: effectiveFlagMaxHeight)
                            } else {
                                Image(nsImage: nsImage)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: effectiveFlagMaxWidth, maxHeight: effectiveFlagMaxHeight)
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    )
                                    .shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 3)
                            }
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.blue.opacity(0.1))
                                    .frame(width: effectiveFlagMaxWidth * 0.75, height: effectiveFlagMaxHeight * 0.75)

                                Image(systemName: viewModel.gameType.usesTrafficSigns ? "signpost.right.fill" : "flag.fill")
                                    .font(.system(size: effectiveFlagMaxHeight * 0.35))
                                    .foregroundColor(viewModel.gameType.usesTrafficSigns ? .red : .blue)
                            }
                        }
                        #endif

                        if let caption = question.promptImageCaption, !caption.isEmpty {
                            Text(caption)
                                .font(.system(size: isCompactLandscape ? 22 : 28, weight: .bold, design: .rounded))
                                .lineLimit(2)
                                .minimumScaleFactor(0.5)
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(Color.secondary.opacity(0.12))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.vertical, 4)
                } else if let balancePuzzle = question.balanceScalePuzzle {
                    BalanceScalePuzzleView(puzzle: balancePuzzle, isCompact: isCompactLandscape)
                        .padding(.vertical, isCompactLandscape ? 2 : 6)
                } else if let compassPrompt = question.compassPrompt {
                    CompassRoseView(prompt: compassPrompt, isCompact: isCompactLandscape)
                        .padding(.vertical, isCompactLandscape ? 2 : 6)
                } else if let logicPrompt = question.logicGatePrompt {
                    LogicGateView(prompt: logicPrompt, isCompact: isCompactLandscape)
                        .padding(.vertical, isCompactLandscape ? 2 : 6)
                } else if let patternPrompt = question.patternMatrixPrompt {
                    PatternMatrixPromptView(prompt: patternPrompt, isCompact: isCompactLandscape)
                        .padding(.vertical, isCompactLandscape ? 2 : 6)
                } else if let coordPrompt = question.coordinateGridPrompt {
                    CoordinateGridView(prompt: coordPrompt, isCompact: isCompactLandscape)
                        .padding(.vertical, isCompactLandscape ? 2 : 6)
                } else if let fracPrompt = question.fractionVisualPrompt {
                    FractionVisualView(prompt: fracPrompt, isCompact: isCompactLandscape)
                        .padding(.vertical, isCompactLandscape ? 2 : 6)
                } else if let trafficPrompt = question.trafficPriorityPrompt {
                    VStack(spacing: isCompactLandscape ? 4 : 8) {
                        Text(question.text)
                            .font(.system(size: isCompactLandscape ? 16 : 20, weight: .bold, design: .rounded))
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                        IntersectionTrafficView(prompt: trafficPrompt, isCompact: isCompactLandscape)
                        if viewModel.isFeedbackShowing, let rule = question.promptImageCaption, !rule.isEmpty {
                            Text(rule)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.primary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.teal.opacity(0.18))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.vertical, isCompactLandscape ? 2 : 6)
                } else if let symbolName = question.promptSymbolName {
                    // SF Symbol Visual Prompt
                    VStack(spacing: isCompactLandscape ? 6 : 12) {
                        let symbolSize: CGFloat = {
                            #if os(tvOS)
                            return min(effectiveFlagMaxHeight * 0.72, 150)
                            #else
                            return min(effectiveFlagMaxHeight * 0.65, 110)
                            #endif
                        }()
                        let symbolColor = question.promptSymbolColorName.map { colorFromName($0) } ?? .primary

                        if let geometryShape = GeometryShapeKind(symbolName: symbolName) {
                            GeometryShapeView(shape: geometryShape, color: symbolColor, size: symbolSize)
                                .frame(minHeight: symbolSize)
                        } else if let safetyKind = SafetySymbolKind(rawValue: symbolName) {
                            SafetySymbolView(kind: safetyKind, size: isCompactLandscape ? 94 : 132)
                                .frame(minHeight: isCompactLandscape ? 94 : 132)
                        } else {
                            Image(systemName: symbolName)
                                .font(.system(size: symbolSize, weight: .semibold))
                                .foregroundColor(symbolColor)
                                .frame(minHeight: symbolSize)
                        }

                        if let caption = question.promptImageCaption, !caption.isEmpty {
                            Text(caption)
                                .font(.system(size: isCompactLandscape ? 22 : 28, weight: .bold, design: .rounded))
                                .lineLimit(2)
                                .minimumScaleFactor(0.5)
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(Color.secondary.opacity(0.12))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.vertical, 6)
                } else if let audioPrompt = question.audioPrompt {
                    audioPromptView(
                        question: question,
                        audioPrompt: audioPrompt,
                        isCompactLandscape: isCompactLandscape
                    )
                } else {
                    // Formula or Question Prompt
                    Text(question.text)
                        .font(.system(size: questionTextMaxSize, weight: .bold, design: .rounded))
                        .lineLimit((isCompactLandscape || question.text.count > 26) ? 3 : 2)
                        .minimumScaleFactor(0.35)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                        .padding(.vertical, isCompactLandscape ? 4 : 8)
                        .layoutPriority(1)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: isCompactLandscape ? .infinity : nil)
        .padding(.vertical, isCompactLandscape ? 12 : 20)
        .padding(.horizontal, isCompactLandscape ? 16 : 20)
        .background(FunColors.bgColor2)
        .cornerRadius(16)
        .overlay(
            Group {
                if !viewModel.isMemoryPhase, let priorStatus = viewModel.currentQuestionPriorStatus {
                    QuestionHistoryBadge(
                        status: priorStatus,
                        size: questionHistoryBadgeSize(isCompactLandscape: isCompactLandscape)
                    )
                    .padding(questionHistoryBadgeInset(isCompactLandscape: isCompactLandscape))
                }
            },
            alignment: .topTrailing
        )
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }

    private func questionHistoryBadgeSize(isCompactLandscape: Bool) -> QuestionHistoryBadge.Size {
        #if os(tvOS)
        return .large
        #else
        return isCompactLandscape ? .compact : .regular
        #endif
    }

    private func questionHistoryBadgeInset(isCompactLandscape: Bool) -> CGFloat {
        #if os(tvOS)
        return 16
        #else
        return isCompactLandscape ? 8 : 10
        #endif
    }

    @ViewBuilder
    private func audioPromptView(
        question: Question,
        audioPrompt: AudioPrompt,
        isCompactLandscape: Bool
    ) -> some View {
        let isMuted = !audioService.isSoundEnabled
        let isPlaying = audioService.isPromptAudioPlaying
        let iconName: String = {
            if isMuted { return "speaker.slash.fill" }
            if isPlaying { return "waveform" }
            return question.autoPlayAudioPrompt ? "play.circle.fill" : "speaker.wave.2.fill"
        }()
        let accentColor: Color = isMuted ? .orange : (isPlaying ? .indigo : .blue)
        let statusText: String = {
            if isMuted { return NSLocalizedString("audio_muted_tap_enable", comment: "Sound muted - tap to unmute & play") }
            if isPlaying { return NSLocalizedString("audio_listening", comment: "Listening...") }
            if !question.autoPlayAudioPrompt {
                return NSLocalizedString("spelling_listen_button", comment: "Listen")
            }
            return NSLocalizedString("audio_replay", comment: "Play / Replay Audio")
        }()

        VStack(spacing: isCompactLandscape ? 8 : 12) {
            if !question.text.isEmpty {
                Text(question.text)
                    .font(.system(size: question.autoPlayAudioPrompt ? (isCompactLandscape ? 20 : 24) : questionTextMaxSize, weight: .bold, design: .rounded))
                    .lineLimit(2)
                    .minimumScaleFactor(question.autoPlayAudioPrompt ? 0.5 : 0.35)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
            }

            if !question.autoPlayAudioPrompt {
                Button(action: {
                    viewModel.replayAudioPrompt()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: iconName)
                            .font(.system(size: isCompactLandscape ? 16 : 18, weight: .bold))
                            .foregroundColor(accentColor)
                            .scaleEffect(isPlaying ? 1.08 : 1.0)
                            .animation(
                                isPlaying ? .easeInOut(duration: 0.45).repeatForever(autoreverses: true) : .default,
                                value: isPlaying
                            )
                        Text(statusText)
                            .font(isCompactLandscape ? .subheadline.bold() : .headline.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .foregroundColor(.primary)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, isCompactLandscape ? 8 : 10)
                    .background(accentColor.opacity(0.12))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(accentColor.opacity(isPlaying ? 0.8 : 0.35), lineWidth: 1.5)
                    )
                }
                .buttonStyle(FunActionButtonStyle(cornerRadius: 24, scaleOnFocus: true))
                .accessibilityIdentifier("btn_replay_audio")
                .disabled(viewModel.isFeedbackShowing)
            } else {
                Button(action: {
                    viewModel.replayAudioPrompt()
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: iconName)
                            .font(.system(size: isCompactLandscape ? 24 : 30, weight: .bold))
                            .foregroundColor(accentColor)
                            .scaleEffect(isPlaying ? 1.08 : 1.0)
                            .animation(
                                isPlaying ? .easeInOut(duration: 0.45).repeatForever(autoreverses: true) : .default,
                                value: isPlaying
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(statusText)
                                .font(isCompactLandscape ? .subheadline.bold() : .headline.bold())
                                .lineLimit(2)
                                .minimumScaleFactor(0.75)
                                .foregroundColor(.primary)

                            if viewModel.audioReplayCount > 0 && !isMuted {
                                Text(String(format: NSLocalizedString("audio_replays_count", comment: "Replays: %d"), viewModel.audioReplayCount))
                                    .font(.caption2.weight(.medium))
                                    .foregroundColor(.secondary)
                            }
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, isCompactLandscape ? 10 : 12)
                    .frame(maxWidth: 360)
                    .background(accentColor.opacity(0.12))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(accentColor.opacity(isPlaying ? 0.8 : 0.35), lineWidth: 2)
                    )
                }
                .buttonStyle(FunActionButtonStyle(cornerRadius: 16, scaleOnFocus: true))
                .accessibilityIdentifier("btn_replay_audio")
                .disabled(viewModel.isFeedbackShowing)
            }

            if viewModel.isFeedbackShowing, let reveal = question.promptImageCaption, !reveal.isEmpty {
                Text(reveal)
                    .font(.system(size: isCompactLandscape ? 18 : 22, weight: .bold, design: .rounded))
                    .lineLimit(2)
                    .minimumScaleFactor(0.5)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Color.secondary.opacity(0.14))
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, 4)
    }

    private func colorFromName(_ name: String) -> Color {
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

    private func colorFromHex(_ hex: String) -> Color {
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

    // MARK: - Answer Grid (Variable 2 / 4 / 6 Grid)
    private func answerGrid(question: Question, isCompactLandscape: Bool = false) -> some View {
        let optionCount = question.options.count
        let columnsPerRow = (optionCount == 3 || optionCount > 4) ? 3 : 2
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: columnsPerRow)

        return Group {
            if viewModel.isMemoryPhase {
                // Placeholder notice during memory preview phase
                VStack(spacing: 8) {
                    ProgressView()
                        .scaleEffect(1.2)
                    Text(NSLocalizedString("game_memorize_grid_notice", comment: "Memorize grid"))
                        .font(subtextFontSize)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 12)
                }
                .frame(
                    maxWidth: .infinity,
                    minHeight: isCompactLandscape ? nil : answerButtonMinHeight * 2 + 12,
                    maxHeight: isCompactLandscape ? .infinity : nil
                )
                .background(FunColors.bgColor2.opacity(0.6))
                .cornerRadius(16)
                .padding(.horizontal, isCompactLandscape ? 0 : 8)
            } else {
                VStack(spacing: isCompactLandscape ? 8 : 12) {
                    if isCompactLandscape {
                        let rowStarts = Array(stride(from: 0, to: optionCount, by: columnsPerRow))
                        VStack(spacing: 10) {
                            ForEach(rowStarts, id: \.self) { rowStart in
                                HStack(spacing: 10) {
                                    ForEach(rowStart..<min(rowStart + columnsPerRow, optionCount), id: \.self) { idx in
                                        answerOptionButton(
                                            index: idx,
                                            question: question,
                                            isCompactLandscape: true
                                        )
                                    }
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(0..<optionCount, id: \.self) { idx in
                                answerOptionButton(
                                    index: idx,
                                    question: question,
                                    isCompactLandscape: false
                                )
                            }
                        }
                    }

                    if case .multiSelect = question.interactionMode {
                        multiSelectConfirmButton(isCompactLandscape: isCompactLandscape)
                    } else if case .tapToOrder(let correctOrder) = question.interactionMode {
                        tapToOrderControls(expectedCount: correctOrder.count, isCompactLandscape: isCompactLandscape)
                    }
                }
            }
        }
    }

    private func multiSelectConfirmButton(isCompactLandscape: Bool) -> some View {
        let isEnabled = !viewModel.selectedMultiIndices.isEmpty && !viewModel.isFeedbackShowing
        return Button(action: {
            viewModel.submitMultiSelectAnswer()
        }) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(isCompactLandscape ? .body.bold() : .title3.bold())
                Text(NSLocalizedString("game_confirm_selection", comment: "Confirm"))
                    .font(isCompactLandscape ? .callout.bold() : .headline.bold())
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: isCompactLandscape ? 38 : confirmButtonHeight)
            .background(isEnabled ? Color.blue : Color.gray.opacity(0.45))
            .cornerRadius(14)
        }
        .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))
        .accessibilityIdentifier("btn_confirm_answer")
        .disabled(!isEnabled)
    }

    private func tapToOrderControls(expectedCount: Int, isCompactLandscape: Bool) -> some View {
        let canReset = !viewModel.selectedOrderIndices.isEmpty && !viewModel.isFeedbackShowing
        let canConfirm = viewModel.selectedOrderIndices.count == expectedCount && !viewModel.isFeedbackShowing
        let buttonHeight = isCompactLandscape ? 38 : confirmButtonHeight

        return HStack(spacing: 10) {
            Button(action: {
                viewModel.resetOrderSelection()
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(isCompactLandscape ? .body.bold() : .headline.bold())
                    Text(NSLocalizedString("game_reset_order", comment: "Reset"))
                        .font(isCompactLandscape ? .callout.bold() : .headline.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .foregroundColor(canReset ? .primary : .secondary)
                .padding(.horizontal, 14)
                .frame(height: buttonHeight)
                .background(FunColors.bgColor2)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(canReset ? Color.blue.opacity(0.4) : Color.gray.opacity(0.25), lineWidth: 1.5)
                )
            }
            .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))
            .accessibilityIdentifier("btn_reset_order")
            .disabled(!canReset)

            Button(action: {
                viewModel.submitTapToOrderAnswer()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(isCompactLandscape ? .body.bold() : .title3.bold())
                    Text(NSLocalizedString("game_confirm_selection", comment: "Confirm"))
                        .font(isCompactLandscape ? .callout.bold() : .headline.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: buttonHeight)
                .background(canConfirm ? Color.blue : Color.gray.opacity(0.45))
                .cornerRadius(14)
            }
            .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))
            .accessibilityIdentifier("btn_confirm_order")
            .disabled(!canConfirm)
        }
    }

    private var confirmButtonHeight: CGFloat {
        #if os(tvOS)
        return 64
        #elseif os(macOS)
        return 46
        #else
        return isIPad ? 52 : 46
        #endif
    }

    private func optionTileMinHeight(for optionCount: Int, hasVisual: Bool) -> CGFloat {
        if optionCount == 2 {
            return answerButtonMinHeight * 1.15
        }
        if optionCount > 4 {
            return hasVisual ? max(64, answerButtonMinHeight * 0.92) : max(54, answerButtonMinHeight * 0.80)
        }
        return hasVisual ? max(78, answerButtonMinHeight * 1.12) : answerButtonMinHeight
    }

    private func answerOptionButton(index idx: Int, question: Question, isCompactLandscape: Bool) -> some View {
        let optionText = question.options[idx]
        let optionCount = question.options.count
        let baseFontSize = isCompactLandscape ? compactLandscapeAnswerOptionMaxSize : answerOptionMaxSize
        let optionFontSize = optionCount > 4 ? baseFontSize * 0.85 : baseFontSize
        let visual: OptionVisual? = {
            guard let visuals = question.optionVisuals, idx < visuals.count else { return nil }
            return visuals[idx]
        }()
        let hasNonTextVisual: Bool = {
            guard let visual = visual else { return false }
            if case .text = visual { return false }
            return true
        }()

        return Button(action: {
            viewModel.selectAnswer(index: idx)
        }) {
            ZStack(alignment: .topTrailing) {
                optionContentView(
                    optionText: optionText,
                    visual: visual,
                    index: idx,
                    question: question,
                    optionFontSize: optionFontSize,
                    isCompactLandscape: isCompactLandscape
                )
                .frame(
                    maxWidth: .infinity,
                    minHeight: isCompactLandscape ? nil : optionTileMinHeight(for: optionCount, hasVisual: hasNonTextVisual),
                    maxHeight: isCompactLandscape ? .infinity : nil
                )

                if case .multiSelect(let correctIndices) = question.interactionMode {
                    multiSelectBadge(index: idx, correctIndices: correctIndices)
                        .padding(6)
                } else if case .tapToOrder(let correctOrder) = question.interactionMode {
                    tapToOrderBadge(index: idx, correctOrder: correctOrder)
                        .padding(6)
                } else if hasNonTextVisual && viewModel.isFeedbackShowing {
                    if idx == question.correctIndex {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption.bold())
                            .foregroundColor(.green)
                            .background(Circle().fill(FunColors.bgColor2))
                            .padding(6)
                    } else if idx == viewModel.selectedAnswerIndex {
                        Image(systemName: "xmark.circle.fill")
                            .font(.caption.bold())
                            .foregroundColor(.red)
                            .background(Circle().fill(FunColors.bgColor2))
                            .padding(6)
                    }
                }
            }
            .background(buttonBackgroundColor(for: idx, question: question))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(buttonBorderColor(for: idx, question: question), lineWidth: hasNonTextVisual && viewModel.isFeedbackShowing ? 3 : 2)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(FunAnswerButtonStyle())
        .accessibilityIdentifier("btn_answer_\(idx)")
        .disabled(viewModel.isFeedbackShowing)
    }

    @ViewBuilder
    private func optionContentView(
        optionText: String,
        visual: OptionVisual?,
        index idx: Int,
        question: Question,
        optionFontSize: CGFloat,
        isCompactLandscape: Bool
    ) -> some View {
        switch visual {
        case .image(let imageName, let isTemplate):
            optionImageTile(
                imageName: imageName,
                isTemplate: isTemplate,
                fallbackText: optionText,
                index: idx,
                question: question,
                isCompactLandscape: isCompactLandscape,
                isDenseGrid: question.options.count > 4
            )
        case .symbol(let symbolName, let colorName):
            if let safetyKind = SafetySymbolKind(rawValue: symbolName) {
                SafetySymbolView(kind: safetyKind, size: isCompactLandscape ? 46 : 64)
                    .padding(6)
            } else {
                VStack(spacing: 4) {
                    Image(systemName: symbolName)
                        .font(.system(size: isCompactLandscape ? 26 : 32, weight: .semibold))
                        .foregroundColor(colorName.map { colorFromName($0) } ?? buttonTextColor(for: idx, question: question))
                    if !optionText.isEmpty {
                        Text(optionText)
                            .font(.system(size: max(12, optionFontSize * 0.48), weight: .semibold, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .foregroundColor(buttonTextColor(for: idx, question: question))
                    }
                }
                .padding(8)
            }
        case .colorSwatch(let hex, let label):
            let isDense = question.options.count > 4
            VStack(spacing: isDense ? 4 : 6) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(colorFromHex(hex))
                    .frame(maxWidth: .infinity)
                    .frame(height: isCompactLandscape ? (isDense ? 34 : 42) : (isDense ? 44 : 54))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.primary.opacity(0.18), lineWidth: 1)
                    )
                if let label = label, !label.isEmpty {
                    Text(label)
                        .font(.system(size: isCompactLandscape ? 11 : 12, weight: .semibold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .foregroundColor(buttonTextColor(for: idx, question: question))
                }
            }
            .padding(isDense ? 6 : 8)
        case .patternCell(let cell):
            PatternCellView(cell: cell, size: isCompactLandscape ? 46 : 62)
                .padding(4)
        case .text, .none:
            Text(optionText)
                .font(.system(size: optionFontSize, weight: .bold, design: .rounded))
                .lineLimit(2)
                .minimumScaleFactor(0.25)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .foregroundColor(buttonTextColor(for: idx, question: question))
        }
    }

    @ViewBuilder
    private func optionImageTile(
        imageName: String,
        isTemplate: Bool,
        fallbackText: String,
        index idx: Int,
        question: Question,
        isCompactLandscape: Bool,
        isDenseGrid: Bool
    ) -> some View {
        let maxHeight: CGFloat = {
            #if os(tvOS)
            return isDenseGrid ? 74 : 90
            #else
            if isCompactLandscape {
                return isDenseGrid ? 44 : 58
            }
            return isDenseGrid ? 52 : 66
            #endif
        }()
        #if canImport(UIKit)
        if let uiImage = UIImage(named: imageName) ?? UIImage(named: "\(imageName).png") {
            if isTemplate {
                Image(uiImage: uiImage)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(buttonTextColor(for: idx, question: question))
                    .frame(maxHeight: maxHeight)
                    .padding(6)
            } else {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: maxHeight)
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.gray.opacity(0.28), lineWidth: 1)
                    )
                    .padding(6)
            }
        } else {
            Text(fallbackText)
                .font(.headline.bold())
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .padding(8)
        }
        #elseif canImport(AppKit)
        if let nsImage = NSImage(named: imageName) ?? NSImage(named: "\(imageName).png") {
            if isTemplate {
                Image(nsImage: nsImage)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(buttonTextColor(for: idx, question: question))
                    .frame(maxHeight: maxHeight)
                    .padding(6)
            } else {
                Image(nsImage: nsImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: maxHeight)
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.gray.opacity(0.28), lineWidth: 1)
                    )
                    .padding(6)
            }
        } else {
            Text(fallbackText)
                .font(.headline.bold())
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .padding(8)
        }
        #endif
    }

    @ViewBuilder
    private func multiSelectBadge(index: Int, correctIndices: Set<Int>) -> some View {
        let isSelected = viewModel.selectedMultiIndices.contains(index)
        if viewModel.isFeedbackShowing {
            let isCorrectOption = correctIndices.contains(index)
            if isCorrectOption && isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.caption.bold())
                    .foregroundColor(.green)
            } else if isCorrectOption && !isSelected {
                Image(systemName: "checkmark.circle")
                    .font(.caption.bold())
                    .foregroundColor(.orange)
            } else if !isCorrectOption && isSelected {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption.bold())
                    .foregroundColor(.red)
            }
        } else {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.caption.bold())
                .foregroundColor(isSelected ? .blue : .secondary.opacity(0.5))
        }
    }

    @ViewBuilder
    private func tapToOrderBadge(index: Int, correctOrder: [Int]) -> some View {
        let userPos = viewModel.selectedOrderIndices.firstIndex(of: index)
        if viewModel.isFeedbackShowing {
            let correctPos = correctOrder.firstIndex(of: index)
            if let correctPos = correctPos {
                let correctRank = correctPos + 1
                if userPos == correctPos {
                    Image(systemName: "\(correctRank).circle.fill")
                        .font(.callout.bold())
                        .foregroundColor(.green)
                } else if userPos != nil {
                    HStack(spacing: 2) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.caption.bold())
                            .foregroundColor(.red)
                        Image(systemName: "\(correctRank).circle.fill")
                            .font(.callout.bold())
                            .foregroundColor(.green)
                    }
                } else {
                    Image(systemName: "\(correctRank).circle.fill")
                        .font(.callout.bold())
                        .foregroundColor(.orange)
                }
            }
        } else if let userPos = userPos {
            Image(systemName: "\(userPos + 1).circle.fill")
                .font(.callout.bold())
                .foregroundColor(.blue)
        } else {
            Image(systemName: "circle")
                .font(.caption.bold())
                .foregroundColor(.secondary.opacity(0.45))
        }
    }

    private func buttonBackgroundColor(for index: Int, question: Question) -> Color {
        if case .multiSelect(let correctIndices) = question.interactionMode {
            let isSelected = viewModel.selectedMultiIndices.contains(index)
            guard viewModel.isFeedbackShowing else {
                return isSelected ? Color.blue.opacity(0.18) : FunColors.bgColor2
            }
            let isCorrectOption = correctIndices.contains(index)
            if isCorrectOption && isSelected {
                return Color.green.opacity(0.22)
            } else if isCorrectOption && !isSelected {
                return Color.green.opacity(0.14)
            } else if !isCorrectOption && isSelected {
                return Color.red.opacity(0.20)
            } else {
                return FunColors.bgColor2.opacity(0.5)
            }
        }

        if case .tapToOrder(let correctOrder) = question.interactionMode {
            let userPos = viewModel.selectedOrderIndices.firstIndex(of: index)
            guard viewModel.isFeedbackShowing else {
                return userPos != nil ? Color.blue.opacity(0.18) : FunColors.bgColor2
            }
            let correctPos = correctOrder.firstIndex(of: index)
            if let userPos = userPos, userPos == correctPos {
                return Color.green.opacity(0.22)
            } else if userPos != nil {
                return Color.red.opacity(0.20)
            } else {
                return FunColors.bgColor2.opacity(0.5)
            }
        }

        guard viewModel.isFeedbackShowing else {
            return FunColors.bgColor2
        }

        if index == question.correctIndex {
            return Color.green.opacity(0.2)
        } else if index == viewModel.selectedAnswerIndex {
            return Color.red.opacity(0.2)
        } else {
            return FunColors.bgColor2.opacity(0.5)
        }
    }

    private func buttonBorderColor(for index: Int, question: Question) -> Color {
        if case .multiSelect(let correctIndices) = question.interactionMode {
            let isSelected = viewModel.selectedMultiIndices.contains(index)
            guard viewModel.isFeedbackShowing else {
                return isSelected ? Color.blue : Color.blue.opacity(0.2)
            }
            let isCorrectOption = correctIndices.contains(index)
            if isCorrectOption && isSelected {
                return Color.green
            } else if isCorrectOption && !isSelected {
                return Color.orange
            } else if !isCorrectOption && isSelected {
                return Color.red
            } else {
                return Color.clear
            }
        }

        if case .tapToOrder(let correctOrder) = question.interactionMode {
            let userPos = viewModel.selectedOrderIndices.firstIndex(of: index)
            guard viewModel.isFeedbackShowing else {
                return userPos != nil ? Color.blue : Color.blue.opacity(0.2)
            }
            let correctPos = correctOrder.firstIndex(of: index)
            if let userPos = userPos, userPos == correctPos {
                return Color.green
            } else if userPos != nil {
                return Color.red
            } else {
                return Color.orange
            }
        }

        guard viewModel.isFeedbackShowing else {
            return Color.blue.opacity(0.2)
        }

        if index == question.correctIndex {
            return Color.green
        } else if index == viewModel.selectedAnswerIndex {
            return Color.red
        } else {
            return Color.clear
        }
    }

    private func buttonTextColor(for index: Int, question: Question) -> Color {
        if case .multiSelect(let correctIndices) = question.interactionMode {
            let isSelected = viewModel.selectedMultiIndices.contains(index)
            guard viewModel.isFeedbackShowing else {
                return isSelected ? .blue : .primary
            }
            let isCorrectOption = correctIndices.contains(index)
            if isCorrectOption && isSelected {
                return .green
            } else if isCorrectOption && !isSelected {
                return .orange
            } else if !isCorrectOption && isSelected {
                return .red
            } else {
                return .secondary
            }
        }

        if case .tapToOrder(let correctOrder) = question.interactionMode {
            let userPos = viewModel.selectedOrderIndices.firstIndex(of: index)
            guard viewModel.isFeedbackShowing else {
                return userPos != nil ? .blue : .primary
            }
            let correctPos = correctOrder.firstIndex(of: index)
            if let userPos = userPos, userPos == correctPos {
                return .green
            } else if userPos != nil {
                return .red
            } else {
                return .orange
            }
        }

        guard viewModel.isFeedbackShowing else {
            return .primary
        }

        if index == question.correctIndex {
            return .green
        } else if index == viewModel.selectedAnswerIndex {
            return .red
        } else {
            return .secondary
        }
    }

    // MARK: - Game Over Summary View
    private var gameOverView: some View {
        GameOverSummaryView(
            earnedStars: viewModel.earnedStars,
            gameScore: Int(viewModel.gameScore),
            correctCount: viewModel.correctCount,
            wrongCount: viewModel.wrongCount,
            isNewHighScore: viewModel.isNewHighScore,
            newlyUnlockedAchievements: viewModel.newlyUnlockedAchievements,
            gameOverTitle: gameOverTitle,
            gameOverButtonMinHeight: gameOverButtonMinHeight,
            isCompactLandscapeCheck: { size in isCompactLandscape(for: size) },
            onPlayAgain: {
                viewModel.isGameOver = false
                viewModel.startNewGame()
            },
            onMainMenu: {
                viewModel.isGameOver = false
                dismissView()
            }
        )
        .background(FunColors.bgColor.ignoresSafeArea())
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

    // MARK: - Platform Responsive Typography & Dimensions
    private var isIPad: Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .pad
        #elseif os(visionOS)
        return true
        #else
        return false
        #endif
    }

    private var questionTextMaxSize: CGFloat {
        #if os(tvOS)
        return 110
        #elseif os(macOS)
        return 72
        #else
        return isIPad ? 76 : 56
        #endif
    }

    private var memoryStepMaxSize: CGFloat {
        #if os(tvOS)
        return 140
        #elseif os(macOS)
        return 96
        #else
        return isIPad ? 96 : 76
        #endif
    }

    private var answerOptionMaxSize: CGFloat {
        #if os(tvOS)
        return 56
        #elseif os(macOS)
        return 38
        #else
        return isIPad ? 40 : 32
        #endif
    }

    private var compactLandscapeAnswerOptionMaxSize: CGFloat {
        #if os(macOS)
        return 32
        #else
        return isIPad ? 34 : 28
        #endif
    }

    private var answerButtonMinHeight: CGFloat {
        #if os(tvOS)
        return 96
        #elseif os(macOS)
        return 72
        #else
        return isIPad ? 76 : 64
        #endif
    }

    private var gameOverButtonMinHeight: CGFloat {
        #if os(tvOS)
        return 80
        #else
        return 52
        #endif
    }

    private var memoryShapeIconSize: CGFloat {
        #if os(tvOS)
        return 88
        #elseif os(macOS)
        return 64
        #else
        return isIPad ? 68 : 54
        #endif
    }

    private var memoryShapeTileSize: CGFloat {
        #if os(tvOS)
        return 116
        #elseif os(macOS)
        return 84
        #else
        return isIPad ? 88 : 72
        #endif
    }

    private var memoryGridColumnRange: (min: CGFloat, max: CGFloat) {
        #if os(tvOS)
        return (116, 150)
        #elseif os(macOS)
        return (84, 110)
        #else
        return isIPad ? (88, 110) : (72, 90)
        #endif
    }

    private var flagMaxWidth: CGFloat {
        #if os(tvOS)
        return 360
        #elseif os(macOS)
        return 260
        #else
        return isIPad ? 280 : 220
        #endif
    }

    private var flagMaxHeight: CGFloat {
        #if os(tvOS)
        return 210
        #elseif os(macOS)
        return 150
        #else
        return isIPad ? 160 : 130
        #endif
    }

    private var subtextFontSize: Font {
        #if os(tvOS)
        return .title3
        #elseif os(macOS)
        return .body
        #else
        return isIPad ? .body : .subheadline
        #endif
    }

    private var bannerTitleFont: Font {
        #if os(tvOS)
        return .title2.bold()
        #elseif os(macOS)
        return .title3.bold()
        #else
        return isIPad ? .title3.bold() : .headline.bold()
        #endif
    }

    private var headerTitleFont: Font {
        #if os(tvOS)
        return .title2.bold()
        #elseif os(macOS)
        return .title3.bold()
        #else
        return isIPad ? .title3.bold() : .headline.bold()
        #endif
    }

    private var progressCounterFont: Font {
        #if os(tvOS)
        return .title3.weight(.semibold)
        #elseif os(macOS)
        return .body.weight(.semibold)
        #else
        return isIPad ? .body.weight(.semibold) : .subheadline.weight(.semibold)
        #endif
    }
}

// MARK: - Game Over Animation Coordinator

@MainActor
final class GameOverAnimationCoordinator: ObservableObject {
    @Published var showTitle: Bool = false
    @Published var showHighScore: Bool = false
    @Published var showAchievements: Bool = false

    @Published var showScoreBox: Bool = false
    @Published var displayedScore: Int = 0
    @Published var showScoreMeta: Bool = false
    @Published var scoreBoxBounce: Bool = false

    @Published var showCorrectBox: Bool = false
    @Published var displayedCorrect: Int = 0
    @Published var showCorrectMeta: Bool = false
    @Published var correctBoxBounce: Bool = false

    @Published var showWrongBox: Bool = false
    @Published var displayedWrong: Int = 0
    @Published var showWrongMeta: Bool = false
    @Published var wrongBoxBounce: Bool = false

    private var sequenceTask: Task<Void, Never>?
    private var hasStarted: Bool = false

    func cancel() {
        sequenceTask?.cancel()
        sequenceTask = nil
    }

    func startPostStarSequence(
        targetScore: Int,
        targetCorrect: Int,
        targetWrong: Int,
        earnedStars: Int,
        isNewHighScore: Bool,
        hasAchievements: Bool,
        reduceMotion: Bool
    ) {
        guard !hasStarted else { return }
        hasStarted = true

        if reduceMotion {
            displayedScore = targetScore
            displayedCorrect = targetCorrect
            displayedWrong = targetWrong
            withAnimation(.easeOut(duration: 0.25)) {
                showTitle = true
                showHighScore = isNewHighScore
                showAchievements = hasAchievements
                showScoreBox = true
                showScoreMeta = true
                showCorrectBox = true
                showCorrectMeta = true
                showWrongBox = true
                showWrongMeta = true
            }
            return
        }

        sequenceTask = Task { [weak self] in
            guard let self = self else { return }

            // 1. Title
            withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                self.showTitle = true
            }
            try? await Task.sleep(nanoseconds: 260_000_000)
            guard !Task.isCancelled else { return }

            // 2. High Score & Achievements
            if isNewHighScore {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
                    self.showHighScore = true
                }
                HapticService.shared.playLightImpact()
                try? await Task.sleep(nanoseconds: 360_000_000)
                guard !Task.isCancelled else { return }
            }

            if hasAchievements {
                withAnimation(.spring(response: 0.44, dampingFraction: 0.62)) {
                    self.showAchievements = true
                }
                HapticService.shared.playSuccess()
                try? await Task.sleep(nanoseconds: 520_000_000)
                guard !Task.isCancelled else { return }
            } else if !isNewHighScore {
                try? await Task.sleep(nanoseconds: 180_000_000)
                guard !Task.isCancelled else { return }
            }

            // 3. Box 1: Final Score (points first, then icon & label)
            withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                self.showScoreBox = true
            }
            try? await Task.sleep(nanoseconds: 240_000_000)
            guard !Task.isCancelled else { return }

            if targetScore > 0 {
                let steps = min(max(24, targetScore), 42)
                for step in 1...steps {
                    guard !Task.isCancelled else { return }
                    let progress = Double(step) / Double(steps)
                    let eased = 1.0 - pow(1.0 - progress, 2.3)
                    let value = (step == steps) ? targetScore : min(targetScore, Int((Double(targetScore) * eased).rounded()))
                    self.displayedScore = value
                    if step % 6 == 0 || step == steps {
                        HapticService.shared.playSelection()
                    }
                    let delayMs: UInt64 = UInt64(22.0 + (20.0 * progress * progress))
                    try? await Task.sleep(nanoseconds: delayMs * 1_000_000)
                }
            } else {
                try? await Task.sleep(nanoseconds: 340_000_000)
            }
            guard !Task.isCancelled else { return }

            try? await Task.sleep(nanoseconds: 180_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.34, dampingFraction: 0.62)) {
                self.showScoreMeta = true
            }
            HapticService.shared.playLightImpact()
            try? await Task.sleep(nanoseconds: 380_000_000)
            guard !Task.isCancelled else { return }

            // 4. Box 2: Correct Answers (0, 1, 2... omitting "/15", then icon & label)
            withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                self.showCorrectBox = true
            }
            try? await Task.sleep(nanoseconds: 240_000_000)
            guard !Task.isCancelled else { return }

            if targetCorrect > 0 {
                for n in 1...targetCorrect {
                    guard !Task.isCancelled else { return }
                    self.displayedCorrect = n
                    if targetCorrect <= 8 || n.isMultiple(of: 2) || n == targetCorrect {
                        HapticService.shared.playSelection()
                    }
                    let delayMs: UInt64
                    if n == targetCorrect {
                        delayMs = 120
                    } else if n >= targetCorrect - 2 {
                        delayMs = 95
                    } else {
                        delayMs = 62
                    }
                    try? await Task.sleep(nanoseconds: delayMs * 1_000_000)
                }
            } else {
                try? await Task.sleep(nanoseconds: 340_000_000)
            }
            guard !Task.isCancelled else { return }

            try? await Task.sleep(nanoseconds: 160_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.34, dampingFraction: 0.62)) {
                self.showCorrectMeta = true
            }
            HapticService.shared.playLightImpact()
            try? await Task.sleep(nanoseconds: 380_000_000)
            guard !Task.isCancelled else { return }

            // 5. Box 3: Wrong / Missed (0, 1, 2..., then icon & label)
            withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                self.showWrongBox = true
            }
            try? await Task.sleep(nanoseconds: 240_000_000)
            guard !Task.isCancelled else { return }

            if targetWrong > 0 {
                for n in 1...targetWrong {
                    guard !Task.isCancelled else { return }
                    self.displayedWrong = n
                    if targetWrong <= 8 || n.isMultiple(of: 2) || n == targetWrong {
                        HapticService.shared.playSelection()
                    }
                    let delayMs: UInt64 = (n >= targetWrong - 1) ? 105 : 75
                    try? await Task.sleep(nanoseconds: delayMs * 1_000_000)
                }
            } else {
                try? await Task.sleep(nanoseconds: 360_000_000)
            }
            guard !Task.isCancelled else { return }

            try? await Task.sleep(nanoseconds: 160_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.34, dampingFraction: 0.62)) {
                self.showWrongMeta = true
            }
            HapticService.shared.playLightImpact()
            try? await Task.sleep(nanoseconds: 260_000_000)
            guard !Task.isCancelled else { return }

            // 6. Celebratory staggered wave bounce across all 3 boxes
            withAnimation(.spring(response: 0.26, dampingFraction: 0.42)) {
                self.scoreBoxBounce = true
            }
            if earnedStars == 5 {
                HapticService.shared.playSuccess()
            } else {
                HapticService.shared.playLightImpact()
            }
            try? await Task.sleep(nanoseconds: 85_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(.spring(response: 0.26, dampingFraction: 0.42)) {
                self.correctBoxBounce = true
            }
            try? await Task.sleep(nanoseconds: 85_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(.spring(response: 0.26, dampingFraction: 0.42)) {
                self.wrongBoxBounce = true
            }
            try? await Task.sleep(nanoseconds: 150_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(.spring(response: 0.36, dampingFraction: 0.48)) {
                self.scoreBoxBounce = false
            }
            try? await Task.sleep(nanoseconds: 80_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(.spring(response: 0.36, dampingFraction: 0.48)) {
                self.correctBoxBounce = false
            }
            try? await Task.sleep(nanoseconds: 80_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(.spring(response: 0.36, dampingFraction: 0.48)) {
                self.wrongBoxBounce = false
            }
        }
    }
}

// MARK: - Animated Game Over Summary View

private struct GameOverSummaryView: View {
    let earnedStars: Int
    let gameScore: Int
    let correctCount: Int
    let wrongCount: Int
    let isNewHighScore: Bool
    let newlyUnlockedAchievements: [String]
    let gameOverTitle: String
    let gameOverButtonMinHeight: CGFloat
    let isCompactLandscapeCheck: (CGSize) -> Bool
    let onPlayAgain: () -> Void
    let onMainMenu: () -> Void

    @StateObject private var animator = GameOverAnimationCoordinator()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            if isCompactLandscapeCheck(proxy.size) {
                compactLandscapeGameOverView(size: proxy.size)
            } else {
                standardGameOverView
                    .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
        .onDisappear {
            animator.cancel()
        }
    }

    private func triggerPostStarSequence() {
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

    private var standardGameOverView: some View {
        VStack(spacing: 24) {
            Spacer()

            // Star Rating Header
            VStack(spacing: 12) {
                GameOverStarsView(
                    earnedStars: earnedStars,
                    starSize: 36,
                    goldStarSize: 40,
                    spacing: 8,
                    onSequenceFinished: triggerPostStarSequence
                )

                Text(gameOverTitle)
                    .font(.largeTitle.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .opacity(animator.showTitle ? 1 : 0)
                    .scaleEffect(animator.showTitle ? 1 : 0.88)
            }

            // New High Score Badge
            if isNewHighScore {
                HStack {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.yellow)
                    Text(NSLocalizedString("gameover_new_high_score", comment: "NEW HIGH SCORE!"))
                        .font(.headline.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundColor(.yellow)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.yellow.opacity(0.15))
                .cornerRadius(20)
                .opacity(animator.showHighScore ? 1 : 0)
                .scaleEffect(animator.showHighScore ? 1 : 0.72)
                .offset(y: animator.showHighScore ? 0 : 10)
            }

            // Achievement Unlocked Banner
            if !newlyUnlockedAchievements.isEmpty {
                VStack(spacing: 4) {
                    HStack {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(.orange)
                        Text(NSLocalizedString("gameover_achievement_unlocked", comment: "Achievement Unlocked!"))
                            .font(.subheadline.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .foregroundColor(.orange)
                    }
                    ForEach(newlyUnlockedAchievements, id: \.self) { ach in
                        Text(ach)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.orange.opacity(0.15))
                .cornerRadius(12)
                .opacity(animator.showAchievements ? 1 : 0)
                .scaleEffect(animator.showAchievements ? 1 : 0.76)
                .offset(y: animator.showAchievements ? 0 : 12)
            }

            // Score Details Boxes
            gameOverStatBoxes(compact: false)

            Spacer()

            // Bottom Action Buttons
            #if os(tvOS)
            HStack(spacing: 40) {
                gameOverPlayAgainButton
                gameOverMainMenuButton
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            #else
            VStack(spacing: 12) {
                gameOverPlayAgainButton
                gameOverMainMenuButton
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            #endif
        }
        .padding(.horizontal, 20)
    }

    private var gameOverPlayAgainButton: some View {
        Button(action: {
            animator.cancel()
            onPlayAgain()
        }) {
            Text(NSLocalizedString("gameover_play_again", comment: "Play Again"))
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 16)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: gameOverButtonMinHeight)
                .background(Color.blue)
                .cornerRadius(14)
        }
        .buttonStyle(FunActionButtonStyle(cornerRadius: 14))
    }

    private var gameOverMainMenuButton: some View {
        Button(action: {
            animator.cancel()
            onMainMenu()
        }) {
            Text(NSLocalizedString("gameover_main_menu", comment: "Main Menu"))
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 16)
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity, minHeight: gameOverButtonMinHeight)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(14)
        }
        .buttonStyle(FunActionButtonStyle(cornerRadius: 14))
    }

    private func compactLandscapeGameOverView(size: CGSize) -> some View {
        HStack(spacing: 20) {
            // Left: Stars, Title & Badges
            VStack(spacing: 10) {
                GameOverStarsView(
                    earnedStars: earnedStars,
                    starSize: 30,
                    goldStarSize: 34,
                    spacing: 6,
                    onSequenceFinished: triggerPostStarSequence
                )

                Text(gameOverTitle)
                    .font(.title.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .opacity(animator.showTitle ? 1 : 0)
                    .scaleEffect(animator.showTitle ? 1 : 0.88)

                if isNewHighScore {
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                        Text(NSLocalizedString("gameover_new_high_score", comment: "NEW HIGH SCORE!"))
                            .font(.subheadline.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .foregroundColor(.yellow)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.yellow.opacity(0.15))
                    .cornerRadius(16)
                    .opacity(animator.showHighScore ? 1 : 0)
                    .scaleEffect(animator.showHighScore ? 1 : 0.72)
                    .offset(y: animator.showHighScore ? 0 : 10)
                }

                if !newlyUnlockedAchievements.isEmpty {
                    VStack(spacing: 3) {
                        HStack(spacing: 6) {
                            Image(systemName: "trophy.fill")
                                .foregroundColor(.orange)
                            Text(NSLocalizedString("gameover_achievement_unlocked", comment: "Achievement Unlocked!"))
                                .font(.caption.bold())
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .foregroundColor(.orange)
                        }
                        ForEach(newlyUnlockedAchievements, id: \.self) { ach in
                            Text(ach)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange.opacity(0.15))
                    .cornerRadius(10)
                    .opacity(animator.showAchievements ? 1 : 0)
                    .scaleEffect(animator.showAchievements ? 1 : 0.76)
                    .offset(y: animator.showAchievements ? 0 : 12)
                }
            }
            .frame(maxWidth: .infinity)

            // Right: Score Details & Action Buttons
            VStack(spacing: 12) {
                gameOverStatBoxes(compact: true)

                HStack(spacing: 10) {
                    Button(action: {
                        animator.cancel()
                        onPlayAgain()
                    }) {
                        Text(NSLocalizedString("gameover_play_again", comment: "Play Again"))
                            .font(.subheadline.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    .buttonStyle(FunActionButtonStyle(cornerRadius: 12))

                    Button(action: {
                        animator.cancel()
                        onMainMenu()
                    }) {
                        Text(NSLocalizedString("gameover_main_menu", comment: "Main Menu"))
                            .font(.subheadline.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                    }
                    .buttonStyle(FunActionButtonStyle(cornerRadius: 12))
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .frame(width: size.width, height: size.height, alignment: .center)
    }

    private func gameOverStatBoxes(compact: Bool) -> some View {
        #if os(tvOS)
        let spacing: CGFloat = 24
        #else
        let spacing: CGFloat = compact ? 8 : 12
        #endif

        return HStack(spacing: spacing) {
            gameOverStatBox(
                icon: "trophy.fill",
                value: "\(animator.displayedScore) pts",
                title: NSLocalizedString("gameover_final_score", comment: "Final Score"),
                color: .blue,
                compact: compact,
                isBoxVisible: animator.showScoreBox,
                isMetaVisible: animator.showScoreMeta,
                isBouncing: animator.scoreBoxBounce
            )

            gameOverStatBox(
                icon: "checkmark.circle.fill",
                value: "\(animator.displayedCorrect)",
                title: NSLocalizedString("gameover_correct_answers", comment: "Correct Answers"),
                color: .green,
                compact: compact,
                isBoxVisible: animator.showCorrectBox,
                isMetaVisible: animator.showCorrectMeta,
                isBouncing: animator.correctBoxBounce
            )

            gameOverStatBox(
                icon: "xmark.circle.fill",
                value: "\(animator.displayedWrong)",
                title: NSLocalizedString("gameover_wrong_missed", comment: "Wrong / Missed"),
                color: .red,
                compact: compact,
                isBoxVisible: animator.showWrongBox,
                isMetaVisible: animator.showWrongMeta,
                isBouncing: animator.wrongBoxBounce
            )
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func gameOverStatBox(
        icon: String,
        value: String,
        title: String,
        color: Color,
        compact: Bool,
        isBoxVisible: Bool,
        isMetaVisible: Bool,
        isBouncing: Bool
    ) -> some View {
        #if os(tvOS)
        let cornerRadius: CGFloat = 20
        let iconFont: Font = .title2
        let valueFont: Font = .title2.bold()
        let titleFont: Font = .callout.weight(.medium)
        let verticalPadding: CGFloat = 20
        let horizontalPadding: CGFloat = 14
        let stackSpacing: CGFloat = 10
        #else
        let cornerRadius: CGFloat = compact ? 14 : 16
        let iconFont: Font = compact ? .body : .title3
        let valueFont: Font = compact ? .headline.bold() : .title3.bold()
        let titleFont: Font = compact ? .caption2.weight(.medium) : .caption.weight(.medium)
        let verticalPadding: CGFloat = compact ? 10 : 14
        let horizontalPadding: CGFloat = compact ? 6 : 8
        let stackSpacing: CGFloat = compact ? 4 : 8
        #endif

        return VStack(spacing: stackSpacing) {
            Image(systemName: icon)
                .font(iconFont)
                .foregroundColor(color)
                .opacity(isMetaVisible ? 1 : 0)
                .scaleEffect(isMetaVisible ? 1 : 0.45)

            Text(value)
                .font(valueFont)
                .monospacedDigit()
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .scaleEffect(isMetaVisible ? 1.0 : 1.18)

            Text(title)
                .font(titleFont)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .opacity(isMetaVisible ? 1 : 0)
                .offset(y: isMetaVisible ? 0 : 6)
        }
        .padding(.vertical, verticalPadding)
        .padding(.horizontal, horizontalPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(color.opacity(0.14))
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(color.opacity(0.32), lineWidth: 1.25)
        )
        .opacity(isBoxVisible ? 1 : 0)
        .scaleEffect(isBoxVisible ? (isBouncing ? 1.07 : 1.0) : 0.80)
        .offset(y: isBoxVisible ? (isBouncing ? -8 : 0) : 16)
    }
}

// MARK: - Animated Game Over Stars View

struct GameOverStarsView: View {
    let earnedStars: Int
    let starSize: CGFloat
    let goldStarSize: CGFloat
    let spacing: CGFloat
    var onSequenceFinished: (() -> Void)? = nil

    private enum LastStarPhase {
        case hidden
        case slamming
        case settled
    }

    private struct BurstParticle: Identifiable {
        let id: Int
        let angle: Double
        let distanceFactor: CGFloat
        let sizeFactor: CGFloat
        let symbolName: String
        let usesPrimaryColor: Bool
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var revealedRegularStars: Set<Int> = []
    @State private var regularRingVisible: Set<Int> = []
    @State private var regularRingExpanded: Set<Int> = []

    @State private var lastStarVisible: Bool = false
    @State private var lastStarPhase: LastStarPhase = .hidden
    @State private var bangBurstExpanded: Bool = false
    @State private var bangBurstOpacity: Double = 0.0
    @State private var bangFlashOpacity: Double = 0.0
    @State private var goldGlowActive: Bool = false
    @State private var rowShakeOffset: CGSize = .zero

    private var clampedStars: Int {
        min(max(earnedStars, 0), 5)
    }

    private var slotDimension: CGFloat {
        max(starSize, goldStarSize) + 6
    }

    private var burstParticles: [BurstParticle] {
        let count = clampedStars == 5 ? 10 : 8
        let symbols = ["star.fill", "sparkle", "circle.fill"]
        let distanceFactors: [CGFloat] = [1.35, 1.05, 1.48, 1.15, 1.40, 1.08, 1.45, 1.18, 1.38, 1.12]
        let sizeFactors: [CGFloat] = [0.28, 0.22, 0.24, 0.18, 0.26, 0.20, 0.25, 0.19, 0.24, 0.21]

        return (0..<count).map { index in
            let baseAngle = (Double(index) / Double(count)) * (2.0 * .pi) - (.pi / 2.0)
            let jitter = (index.isMultiple(of: 2) ? 0.08 : -0.07)
            return BurstParticle(
                id: index,
                angle: baseAngle + jitter,
                distanceFactor: distanceFactors[index % distanceFactors.count],
                sizeFactor: sizeFactors[index % sizeFactors.count],
                symbolName: symbols[index % symbols.count],
                usesPrimaryColor: index.isMultiple(of: 2)
            )
        }
    }

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(1...5, id: \.self) { star in
                starSlot(for: star)
                    .zIndex(star == clampedStars ? 10 : Double(star))
            }
        }
        .offset(rowShakeOffset)
        .task(id: clampedStars) {
            await runStarSequence()
        }
    }

    @ViewBuilder
    private func starSlot(for star: Int) -> some View {
        let isEarned = star <= clampedStars
        let isLastEarned = (star == clampedStars && clampedStars > 0)
        let isGoldStar = (star == 5)
        let isRegularRevealed = revealedRegularStars.contains(star)
        let primaryBurstColor: Color = isGoldStar ? .yellow : .orange
        let secondaryBurstColor: Color = isGoldStar ? .orange : .gray

        ZStack {
            // Base empty star socket (keeps layout completely stable)
            Image(systemName: "star")
                .font(.system(size: starSize))
                .foregroundColor(.gray.opacity(0.3))
                .opacity((isLastEarned && lastStarPhase == .settled) || isRegularRevealed ? 0.15 : 1.0)

            if isEarned && !isLastEarned {
                // Subtle expanding ring pulse for regular sequential stars
                Circle()
                    .stroke(Color.gray.opacity(0.45), lineWidth: 2)
                    .frame(width: starSize, height: starSize)
                    .scaleEffect(regularRingExpanded.contains(star) ? 1.55 : 0.45)
                    .opacity(regularRingVisible.contains(star) ? 0.65 : 0.0)
                    .allowsHitTesting(false)

                Image(systemName: "star.fill")
                    .font(.system(size: starSize))
                    .foregroundColor(.gray)
                    .scaleEffect(isRegularRevealed ? 1.0 : 0.05)
                    .rotationEffect(.degrees(isRegularRevealed ? 0 : -32))
                    .offset(y: isRegularRevealed ? 0 : -12)
                    .opacity(isRegularRevealed ? 1.0 : 0.0)
            }

            if isLastEarned {
                // Impact flash glow
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                primaryBurstColor.opacity(0.85),
                                secondaryBurstColor.opacity(0.35),
                                Color.clear
                            ]),
                            center: .center,
                            startRadius: 2,
                            endRadius: slotDimension * 1.1
                        )
                    )
                    .frame(width: slotDimension * 2.1, height: slotDimension * 2.1)
                    .scaleEffect(bangBurstExpanded ? 1.35 : 0.45)
                    .opacity(bangFlashOpacity)
                    .allowsHitTesting(false)

                // Outer shockwave ring
                Circle()
                    .stroke(primaryBurstColor, lineWidth: isGoldStar ? 3.5 : 3.0)
                    .frame(width: slotDimension, height: slotDimension)
                    .scaleEffect(bangBurstExpanded ? (isGoldStar ? 2.45 : 2.1) : 0.35)
                    .opacity(bangBurstOpacity * 0.9)
                    .allowsHitTesting(false)

                // Inner shockwave ring
                Circle()
                    .stroke(secondaryBurstColor, lineWidth: 2.0)
                    .frame(width: slotDimension, height: slotDimension)
                    .scaleEffect(bangBurstExpanded ? (isGoldStar ? 1.85 : 1.6) : 0.25)
                    .opacity(bangBurstOpacity * 0.7)
                    .allowsHitTesting(false)

                // Radial burst particles
                ForEach(burstParticles) { particle in
                    let radius = starSize * particle.distanceFactor * (isGoldStar ? 1.15 : 1.0)
                    let dx = bangBurstExpanded ? CGFloat(cos(particle.angle)) * radius : 0
                    let dy = bangBurstExpanded ? CGFloat(sin(particle.angle)) * radius : 0

                    Image(systemName: particle.symbolName)
                        .font(.system(size: starSize * particle.sizeFactor, weight: .bold))
                        .foregroundColor(particle.usesPrimaryColor ? primaryBurstColor : secondaryBurstColor)
                        .offset(x: dx, y: dy)
                        .scaleEffect(bangBurstExpanded ? 0.35 : 1.05)
                        .rotationEffect(.degrees(bangBurstExpanded ? 90 : 0))
                        .opacity(bangBurstOpacity)
                        .allowsHitTesting(false)
                }

                // Final star that slams in with a bang
                Image(systemName: isGoldStar ? "star.circle.fill" : "star.fill")
                    .font(.system(size: isGoldStar ? goldStarSize : starSize))
                    .foregroundColor(isGoldStar ? .yellow : .gray)
                    .shadow(
                        color: isGoldStar && goldGlowActive ? Color.yellow.opacity(0.65) : Color.clear,
                        radius: isGoldStar && goldGlowActive ? 10 : 0
                    )
                    .scaleEffect(lastStarScale(isGoldStar: isGoldStar))
                    .rotationEffect(.degrees(lastStarRotation))
                    .offset(y: lastStarOffsetY)
                    .opacity(lastStarVisible ? 1.0 : 0.0)
            }
        }
        .frame(width: slotDimension, height: slotDimension)
    }

    private func lastStarScale(isGoldStar: Bool) -> CGFloat {
        switch lastStarPhase {
        case .hidden:
            return isGoldStar ? 3.2 : 2.7
        case .slamming:
            return 0.78
        case .settled:
            return 1.0
        }
    }

    private var lastStarRotation: Double {
        switch lastStarPhase {
        case .hidden:
            return -28
        case .slamming:
            return 7
        case .settled:
            return 0
        }
    }

    private var lastStarOffsetY: CGFloat {
        switch lastStarPhase {
        case .hidden:
            return -(starSize * 1.25)
        case .slamming:
            return 4
        case .settled:
            return 0
        }
    }

    @MainActor
    private func resetAnimationState() {
        revealedRegularStars = []
        regularRingVisible = []
        regularRingExpanded = []
        lastStarVisible = false
        lastStarPhase = .hidden
        bangBurstExpanded = false
        bangBurstOpacity = 0.0
        bangFlashOpacity = 0.0
        goldGlowActive = false
        rowShakeOffset = .zero
    }

    @MainActor
    private func runStarSequence() async {
        resetAnimationState()

        guard clampedStars > 0 else {
            if !reduceMotion {
                try? await Task.sleep(nanoseconds: 300_000_000)
                guard !Task.isCancelled else { return }
            }
            onSequenceFinished?()
            return
        }

        if reduceMotion {
            withAnimation(.easeOut(duration: 0.25)) {
                if clampedStars > 1 {
                    revealedRegularStars = Set(1..<clampedStars)
                }
                lastStarVisible = true
                lastStarPhase = .settled
                goldGlowActive = (clampedStars == 5)
            }
            try? await Task.sleep(nanoseconds: 100_000_000)
            guard !Task.isCancelled else { return }
            onSequenceFinished?()
            return
        }

        // Initial beat so the player's eyes settle on the result screen
        try? await Task.sleep(nanoseconds: 220_000_000)
        guard !Task.isCancelled else { return }

        // 1. Reveal regular stars one by one (1, 2, 3, ...)
        if clampedStars > 1 {
            for star in 1..<clampedStars {
                guard !Task.isCancelled else { return }

                regularRingVisible.insert(star)
                withAnimation(.spring(response: 0.34, dampingFraction: 0.54)) {
                    _ = revealedRegularStars.insert(star)
                }
                HapticService.shared.playLightImpact()

                try? await Task.sleep(nanoseconds: 20_000_000)
                guard !Task.isCancelled else { return }

                withAnimation(.easeOut(duration: 0.34)) {
                    _ = regularRingExpanded.insert(star)
                }
                withAnimation(.easeIn(duration: 0.26).delay(0.05)) {
                    _ = regularRingVisible.remove(star)
                }

                // Pause before the next star (slightly longer anticipation before the final star)
                let isBeforeLast = (star == clampedStars - 1)
                let pauseNs: UInt64 = isBeforeLast
                    ? (clampedStars == 5 ? 380_000_000 : 320_000_000)
                    : 215_000_000
                try? await Task.sleep(nanoseconds: pauseNs)
            }
        }

        guard !Task.isCancelled else { return }

        // 2. Final star slams in with a bang!
        let isGoldStar = (clampedStars == 5)
        withAnimation(.easeOut(duration: 0.07)) {
            lastStarVisible = true
        }
        withAnimation(.easeIn(duration: 0.16)) {
            lastStarPhase = .slamming
        }

        // Wait until the exact moment of impact
        try? await Task.sleep(nanoseconds: 155_000_000)
        guard !Task.isCancelled else { return }

        // Impact: haptics, shockwave, sparks, flash, rebound, and whole-row jolt
        HapticService.shared.playHeavyImpact()
        if isGoldStar {
            HapticService.shared.playSuccess()
        }

        bangBurstExpanded = false
        bangBurstOpacity = 1.0
        bangFlashOpacity = 0.95

        withAnimation(.spring(response: 0.38, dampingFraction: 0.42)) {
            lastStarPhase = .settled
        }
        if isGoldStar {
            withAnimation(.easeInOut(duration: 0.35)) {
                goldGlowActive = true
            }
        }

        // Start impact jolt on the star row
        let joltScale: CGFloat = isGoldStar ? 1.25 : 1.0
        withAnimation(.easeOut(duration: 0.045)) {
            rowShakeOffset = CGSize(width: -4.0 * joltScale, height: 5.0 * joltScale)
        }

        // One frame later, expand shockwave & burst particles outward while fading
        try? await Task.sleep(nanoseconds: 20_000_000)
        guard !Task.isCancelled else { return }

        withAnimation(.easeOut(duration: isGoldStar ? 0.62 : 0.50)) {
            bangBurstExpanded = true
        }
        withAnimation(.easeIn(duration: isGoldStar ? 0.52 : 0.42).delay(0.06)) {
            bangBurstOpacity = 0.0
        }
        withAnimation(.easeOut(duration: 0.34)) {
            bangFlashOpacity = 0.0
        }

        // Complete damped shake recovery
        try? await Task.sleep(nanoseconds: 30_000_000)
        guard !Task.isCancelled else { return }
        withAnimation(.easeInOut(duration: 0.055)) {
            rowShakeOffset = CGSize(width: 3.8 * joltScale, height: -2.2 * joltScale)
        }

        try? await Task.sleep(nanoseconds: 55_000_000)
        guard !Task.isCancelled else { return }
        withAnimation(.easeInOut(duration: 0.055)) {
            rowShakeOffset = CGSize(width: -2.2 * joltScale, height: 1.2 * joltScale)
        }

        try? await Task.sleep(nanoseconds: 55_000_000)
        guard !Task.isCancelled else { return }
        withAnimation(.spring(response: 0.22, dampingFraction: 0.6)) {
            rowShakeOffset = .zero
        }

        try? await Task.sleep(nanoseconds: 180_000_000)
        guard !Task.isCancelled else { return }
        onSequenceFinished?()
    }
}

// MARK: - Previews

#Preview("Standard Game (Math)") {
    GameView(
        viewModel: .mock(
            gameType: .addition,
            level: .easy,
            question: Question(
                text: "8 + 5 = ?", 
                subtext: "Calculate the sum",
                options: ["11", "13", "14", "12"],
                correctIndex: 1,
                maxTime: 20.0
            ),
            totalQuestions: 15,
            currentQuestionIndex: 3,
            timeRemaining: 14.5,
            gameScore: 150.0
        )
    )
}

#Preview("Flag Game (Image)") {
    GameView(
        viewModel: .mock(
            gameType: .flags,
            level: .medium,
            question: Question(
                itemKey: "country_Poland",
                text: "Poland",
                subtext: "Select the correct country",
                options: ["France", "Poland", "Germany", "Italy"],
                correctIndex: 1,
                maxTime: 20.0,
                flagImageName: "Poland"
            ),
            currentQuestionPriorStatus: .incorrect,
            totalQuestions: 15,
            currentQuestionIndex: 5,
            timeRemaining: 18.0,
            gameScore: 320.0
        )
    )
}

#Preview("Answer Feedback (Correct Selected)") {
    GameView(
        viewModel: .mock(
            gameType: .multiplication,
            level: .easy,
            question: Question(
                text: "6 × 7 = ?",
                subtext: "Calculate the product",
                options: ["36", "42", "48", "49"],
                correctIndex: 1,
                maxTime: 20.0
            ),
            totalQuestions: 15,
            currentQuestionIndex: 7,
            timeRemaining: 12.0,
            gameScore: 480.0,
            selectedAnswerIndex: 1,
            isFeedbackShowing: true
        )
    )
}

#Preview("Memory Math (Step: +5)") {
    GameView(viewModel: .mockMemoryMath(step: "+5"))
}

#Preview("Memory Shapes (Grid)") {
    GameView(viewModel: .mockMemoryShapes())
}

#Preview("Long Text Scaling") {
    GameView(
        viewModel: .mock(
            gameType: .flags,
            level: .hard,
            question: Question(
                text: "Democratic Republic of the Congo",
                subtext: "Which country has this national flag?",
                options: [
                    "Democratic Republic of the Congo",
                    "Central African Republic",
                    "Saint Vincent and the Grenadines",
                    "Federated States of Micronesia"
                ],
                correctIndex: 0,
                maxTime: 20.0,
                flagImageName: "Poland"
            ),
            totalQuestions: 15,
            currentQuestionIndex: 8,
            timeRemaining: 16.0,
            gameScore: 750.0
        )
    )
}

#Preview("Game Over (4 Stars)") {
    GameView(
        viewModel: .mock(
            gameType: .addition,
            level: .easy,
            totalQuestions: 15,
            gameScore: 1250.0,
            isGameOver: true,
            earnedStars: 4,
            correctCount: 14,
            wrongCount: 1
        )
    )
}

#Preview("Game Over (5 Stars - Gold)") {
    GameView(
        viewModel: .mock(
            gameType: .addition,
            level: .easy,
            totalQuestions: 15,
            gameScore: 1500.0,
            isGameOver: true,
            earnedStars: 5,
            correctCount: 15,
            wrongCount: 0
        )
    )
}

#Preview("Live Game") {
    GameView(gameType: .addition, level: .easy)
}
