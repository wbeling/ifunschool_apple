import SwiftUI
#if canImport(GameKit)
import GameKit
#endif

struct GameView: View {
    @StateObject private var viewModel: GameViewModel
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
        #if os(iOS) || os(tvOS)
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
            // Header Bar (Quit, Game Title, Round Info)
            headerBar

            // Question Progress & Score Bar
            questionProgressBar
                .padding(.vertical, 12)

            // Question Countdown Timer Bar
            timerProgressBar
                .padding(.horizontal, 16)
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

            Text(viewModel.level.title)
                .font(.caption2.bold())
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(viewModel.level == .godlike ? Color.black : Color.secondary.opacity(0.15))
                .foregroundColor(viewModel.level == .godlike ? Color.white : Color.secondary)
                .cornerRadius(6)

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
        HStack(spacing: 10) {
            if viewModel.isMemoryPhase {
                Text(NSLocalizedString("game_memorize_phase", comment: "Memorize Phase"))
                    .font(.caption2.bold())
                    .foregroundColor(.purple)
                    .lineLimit(1)
            }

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

            if viewModel.isMemoryPhase && viewModel.currentQuestion?.memoryGridItems != nil {
                Text(String(format: "%.1fs", viewModel.memoryPreviewCountdown))
                    .font(.caption2.bold().monospacedDigit())
                    .foregroundColor(.purple)
                    .fixedSize()
            } else {
                Text(String(format: "%.1fs", viewModel.timeRemaining))
                    .font(.caption2.bold().monospacedDigit())
                    .foregroundColor(timerColor)
                    .fixedSize()
            }
        }
        .padding(.bottom, 10)
    }

    // MARK: - Header Bar
    private var headerBar: some View {
        VStack(spacing: 4) {
            HStack(alignment: .center) {
                Button(action: {
                    showAbortAlert = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.headline)
                        Text(LocalizedStringKey("btn_quit"))
                            .font(.body)
                    }
                    .foregroundColor(.red)
                }
                .buttonStyle(FunHeaderButtonStyle())

                Spacer()

                Text(viewModel.level.title)
                    .font(headerLevelFont)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(viewModel.level == .godlike ? Color.black : Color.secondary.opacity(0.15))
                    .foregroundColor(viewModel.level == .godlike ? Color.white : Color.secondary)
                    .cornerRadius(8)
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

    // MARK: - Question Progress & Score Bar
    private var questionProgressBar: some View {
        HStack {
            // Question Counter
            HStack(spacing: 6) {
                Image(systemName: "number.circle.fill")
                    .foregroundColor(.blue)
                Text("\(viewModel.currentQuestionIndex) / \(viewModel.totalQuestions)")
                    .font(progressCounterFont)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)

            Spacer()

            // Total Score
            HStack(spacing: 6) {
                Image(systemName: "star.fill")
                    .foregroundColor(.orange)
                Text("\(Int(viewModel.gameScore)) pts")
                    .font(progressCounterFont.weight(.bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.orange.opacity(0.1))
            .cornerRadius(12)
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Timer Bar
    private var timerProgressBar: some View {
        VStack(spacing: 4) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gray.opacity(0.2))

                    if viewModel.isMemoryPhase && viewModel.currentQuestion?.memoryGridItems != nil {
                        // Memory Grid Preview Countdown
                        let ratio = viewModel.memoryPreviewCountdown / max(1.0, viewModel.currentQuestion?.memoryPreviewSeconds ?? 1.0)
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.purple)
                            .frame(width: geometry.size.width * CGFloat(ratio))
                            .animation(.linear(duration: 0.1), value: viewModel.memoryPreviewCountdown)
                    } else {
                        // Question Timer Countdown
                        RoundedRectangle(cornerRadius: 6)
                            .fill(timerColor)
                            .frame(width: geometry.size.width * CGFloat(viewModel.timeRemaining / max(1.0, viewModel.maxQuestionTime)))
                            .animation(.linear(duration: 0.05), value: viewModel.timeRemaining)
                    }
                }
            }
            .frame(height: 10)

            HStack {
                Text(viewModel.isMemoryPhase ? NSLocalizedString("game_memorize_phase", comment: "Memorize Phase") : NSLocalizedString("game_time_left", comment: "Time Left"))
                    .font(timerLabelFont)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundColor(.secondary)
                Spacer()
                if viewModel.isMemoryPhase && viewModel.currentQuestion?.memoryGridItems != nil {
                    Text(String(format: "%.1fs", viewModel.memoryPreviewCountdown))
                        .font(timerLabelFont.bold())
                        .lineLimit(1)
                        .foregroundColor(.purple)
                } else {
                    Text(String(format: "%.1fs", viewModel.timeRemaining))
                        .font(timerLabelFont.bold())
                        .lineLimit(1)
                        .foregroundColor(timerColor)
                }
            }
        }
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

                                Image(systemName: "flag.fill")
                                    .font(.system(size: effectiveFlagMaxHeight * 0.35))
                                    .foregroundColor(.blue)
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

                                Image(systemName: "flag.fill")
                                    .font(.system(size: effectiveFlagMaxHeight * 0.35))
                                    .foregroundColor(.blue)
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

                        Image(systemName: symbolName)
                            .font(.system(size: symbolSize, weight: .semibold))
                            .foregroundColor(symbolColor)
                            .frame(minHeight: symbolSize)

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
                } else {
                    // Formula or Question Prompt
                    Text(question.text)
                        .font(.system(size: questionTextMaxSize, weight: .bold, design: .rounded))
                        .lineLimit(isCompactLandscape ? 3 : 2)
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
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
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

    // MARK: - Answer Grid (2x2 Grid)
    private func answerGrid(question: Question, isCompactLandscape: Bool = false) -> some View {
        let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]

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
            } else if isCompactLandscape {
                let rowStarts = Array(stride(from: 0, to: question.options.count, by: 2))
                VStack(spacing: 10) {
                    ForEach(rowStarts, id: \.self) { rowStart in
                        HStack(spacing: 10) {
                            ForEach(rowStart..<min(rowStart + 2, question.options.count), id: \.self) { idx in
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
                    ForEach(0..<question.options.count, id: \.self) { idx in
                        answerOptionButton(
                            index: idx,
                            question: question,
                            isCompactLandscape: false
                        )
                    }
                }
            }
        }
    }

    private func answerOptionButton(index idx: Int, question: Question, isCompactLandscape: Bool) -> some View {
        let optionText = question.options[idx]
        let optionFontSize = isCompactLandscape ? compactLandscapeAnswerOptionMaxSize : answerOptionMaxSize

        return Button(action: {
            viewModel.selectAnswer(index: idx)
        }) {
            Text(optionText)
                .font(.system(size: optionFontSize, weight: .bold, design: .rounded))
                .lineLimit(2)
                .minimumScaleFactor(0.25)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .foregroundColor(buttonTextColor(for: idx, question: question))
                .frame(
                    maxWidth: .infinity,
                    minHeight: isCompactLandscape ? nil : answerButtonMinHeight,
                    maxHeight: isCompactLandscape ? .infinity : nil
                )
                .background(buttonBackgroundColor(for: idx, question: question))
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(buttonBorderColor(for: idx, question: question), lineWidth: 2)
                )
                .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(FunAnswerButtonStyle())
        .accessibilityIdentifier("btn_answer_\(idx)")
        .disabled(viewModel.isFeedbackShowing)
    }

    private func buttonBackgroundColor(for index: Int, question: Question) -> Color {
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
        GeometryReader { proxy in
            if isCompactLandscape(for: proxy.size) {
                compactLandscapeGameOverView(size: proxy.size)
            } else {
                standardGameOverView
                    .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
        .background(FunColors.bgColor.ignoresSafeArea())
    }

    private var standardGameOverView: some View {
        VStack(spacing: 24) {
            Spacer()

            // Star Rating Header
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    ForEach(1...5, id: \.self) { star in
                        if star <= viewModel.earnedStars {
                            if star == 5 {
                                Image(systemName: "star.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.yellow)
                            } else {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 36))
                                    .foregroundColor(.gray)
                            }
                        } else {
                            Image(systemName: "star")
                                .font(.system(size: 36))
                                .foregroundColor(.gray.opacity(0.3))
                        }
                    }
                }

                Text(gameOverTitle)
                    .font(.largeTitle.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }

            // New High Score Badge
            if viewModel.isNewHighScore {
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
            }

            // Achievement Unlocked Banner
            if !viewModel.newlyUnlockedAchievements.isEmpty {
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
                    ForEach(viewModel.newlyUnlockedAchievements, id: \.self) { ach in
                        Text(ach)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.orange.opacity(0.15))
                .cornerRadius(12)
                .transition(.scale(scale: 0.85).combined(with: .opacity))
            }

            // Score Details Card
            VStack(spacing: 16) {
                HStack {
                    Text(NSLocalizedString("gameover_final_score", comment: "Final Score"))
                    Spacer()
                    Text("\(Int(viewModel.gameScore)) pts")
                        .font(.title3.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }

                Divider()

                HStack {
                    Text(NSLocalizedString("gameover_correct_answers", comment: "Correct Answers"))
                    Spacer()
                    Text("\(viewModel.correctCount) / \(viewModel.totalQuestions)")
                        .font(.body.bold())
                        .foregroundColor(.green)
                }

                HStack {
                    Text(NSLocalizedString("gameover_wrong_missed", comment: "Wrong / Missed"))
                    Spacer()
                    Text("\(viewModel.wrongCount)")
                        .font(.body.bold())
                        .foregroundColor(.red)
                }
            }
            .padding(20)
            .background(FunColors.bgColor2)
            .cornerRadius(16)

            Spacer()

            // Bottom Action Buttons
            VStack(spacing: 12) {
                Button(action: {
                    viewModel.isGameOver = false
                    viewModel.startNewGame()
                }) {
                    Text(NSLocalizedString("gameover_play_again", comment: "Play Again"))
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Color.blue)
                        .cornerRadius(14)
                }
                .buttonStyle(FunActionButtonStyle(cornerRadius: 14))

                Button(action: {
                    viewModel.isGameOver = false
                    dismissView()
                }) {
                    Text(NSLocalizedString("gameover_main_menu", comment: "Main Menu"))
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(14)
                }
                .buttonStyle(FunActionButtonStyle(cornerRadius: 14))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .padding(.horizontal, 20)
    }

    private func compactLandscapeGameOverView(size: CGSize) -> some View {
        HStack(spacing: 20) {
            // Left: Stars, Title & Badges
            VStack(spacing: 10) {
                HStack(spacing: 6) {
                    ForEach(1...5, id: \.self) { star in
                        if star <= viewModel.earnedStars {
                            if star == 5 {
                                Image(systemName: "star.circle.fill")
                                    .font(.system(size: 34))
                                    .foregroundColor(.yellow)
                            } else {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 30))
                                    .foregroundColor(.gray)
                            }
                        } else {
                            Image(systemName: "star")
                                .font(.system(size: 30))
                                .foregroundColor(.gray.opacity(0.3))
                        }
                    }
                }

                Text(gameOverTitle)
                    .font(.title.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                if viewModel.isNewHighScore {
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
                }

                if !viewModel.newlyUnlockedAchievements.isEmpty {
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
                        ForEach(viewModel.newlyUnlockedAchievements, id: \.self) { ach in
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
                }
            }
            .frame(maxWidth: .infinity)

            // Right: Score Details & Action Buttons
            VStack(spacing: 12) {
                VStack(spacing: 10) {
                    HStack {
                        Text(NSLocalizedString("gameover_final_score", comment: "Final Score"))
                            .font(.subheadline)
                        Spacer()
                        Text("\(Int(viewModel.gameScore)) pts")
                            .font(.headline.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }

                    Divider()

                    HStack {
                        Text(NSLocalizedString("gameover_correct_answers", comment: "Correct Answers"))
                            .font(.subheadline)
                        Spacer()
                        Text("\(viewModel.correctCount) / \(viewModel.totalQuestions)")
                            .font(.subheadline.bold())
                            .foregroundColor(.green)
                    }

                    HStack {
                        Text(NSLocalizedString("gameover_wrong_missed", comment: "Wrong / Missed"))
                            .font(.subheadline)
                        Spacer()
                        Text("\(viewModel.wrongCount)")
                            .font(.subheadline.bold())
                            .foregroundColor(.red)
                    }
                }
                .padding(14)
                .background(FunColors.bgColor2)
                .cornerRadius(14)

                HStack(spacing: 10) {
                    Button(action: {
                        viewModel.isGameOver = false
                        viewModel.startNewGame()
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
                        viewModel.isGameOver = false
                        dismissView()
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

    private var headerLevelFont: Font {
        #if os(tvOS)
        return .body.bold()
        #else
        return .caption.bold()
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

    private var timerLabelFont: Font {
        #if os(tvOS)
        return .subheadline
        #else
        return .caption2
        #endif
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

#Preview("Game Over") {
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

#Preview("Live Game") {
    GameView(gameType: .addition, level: .easy)
}
