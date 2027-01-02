import SwiftUI
import Combine

struct StreakView: View {
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    @StateObject private var streakTracker = StreakTracker.shared
    @StateObject private var storeKitService = StoreKitService.shared

    @State private var refreshTrigger: Bool = false
    @State private var isShowingStore: Bool = false
    @State private var nowDate: Date = StreakTracker.shared.currentTrustedDate
    @State private var expandedScheduleCategory: GameCategory? = nil

    private let countdownTimer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    // MARK: - Derived Schedule Metrics
    private var maxDays: Int { streakTracker.maxStreakDays }
    private var daysPlayed: Int { min(streakTracker.streakCount, maxDays) }
    private var unlockedMediumCount: Int {
        GameCategory.totalUnlockedMediumCount(forDay: daysPlayed, maxDays: maxDays)
    }
    private var totalMediumCount: Int { GameType.availableCases.count }
    private var nextUpcomingUnlock: (day: Int, games: [GameType])? {
        GameCategory.nextUpcomingMediumUnlock(afterDay: daysPlayed, maxDays: maxDays)
    }
    private var hasPlayedToday: Bool { streakTracker.hasPlayedToday }
    private var isMaxDaysReached: Bool { daysPlayed >= maxDays }
    private var isSubscriber: Bool { storeKitService.isSubscriptionActive }
    private var isUnlimited: Bool { storeKitService.isStarLimitUnlocked }

    private var nextDayCountdownText: String {
        streakTracker.formattedTimeUntilNextDay(from: nowDate)
    }

    var body: some View {
        Group {
            #if os(tvOS)
            tvOSContent
            #else
            standardContent
            #endif
        }
        .background(FunColors.bgColor.ignoresSafeArea())
        .onAppear {
            streakTracker.refreshStreakData()
            nowDate = streakTracker.currentTrustedDate
            refreshTrigger.toggle()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("iFunSchoolStreakUpdated"))) { _ in
            nowDate = streakTracker.currentTrustedDate
            refreshTrigger.toggle()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("iFunSchoolScoreUpdated"))) { _ in
            refreshTrigger.toggle()
        }
        .onReceive(countdownTimer) { _ in
            let previousDay = PlayedDateRecord(date: nowDate)
            let updatedNow = streakTracker.currentTrustedDate
            nowDate = updatedNow
            if let prev = previousDay, let current = PlayedDateRecord(date: updatedNow), prev != current {
                streakTracker.refreshStreakData()
            }
        }
        .sheet(isPresented: $isShowingStore) {
            StoreView()
                #if os(macOS)
                .frame(minWidth: 640, idealWidth: 700, minHeight: 700, idealHeight: 780)
                #elseif os(tvOS)
                .frame(minWidth: 1100, idealWidth: 1300, maxWidth: 1500, minHeight: 800, idealHeight: 900, maxHeight: 1000)
                #endif
        }
    }

    // MARK: - Scrollable Title Header
    private var scrollableTitleHeader: some View {
        HStack(spacing: 10) {
            Image(systemName: "star.circle.fill")
                .font(.title2)
                .foregroundColor(.orange)
            Text(LocalizedStringKey("nav_streak"))
                .font(.title2.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer()
        }
    }

    // MARK: - tvOS Two-Column Layout
    #if os(tvOS)
    private var tvOSContent: some View {
        ScrollView {
            VStack(spacing: 0) {
                if isSubscriber {
                    VStack(spacing: 24) {
                        Button(action: {}) {
                            subscriberAllUnlockedCard
                        }
                        .buttonStyle(TVOSReadableCardButtonStyle(cornerRadius: 20))
                        .frame(maxWidth: 760)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 48)
                    .padding(.vertical, 64)
                } else {
                    VStack(alignment: .leading, spacing: 24) {
                        scrollableTitleHeader

                        HStack(alignment: .top, spacing: 36) {
                            // Left column: Calendar Page + Unlocked Medium Summary & Countdown
                            VStack(spacing: 24) {
                                Button(action: {}) {
                                    calendarPageCard(compact: false)
                                }
                                .buttonStyle(TVOSReadableCardButtonStyle(cornerRadius: 20))
                                .padding(.bottom, 6)

                                Button(action: {}) {
                                    unlockProgressCard
                                }
                                .buttonStyle(TVOSReadableCardButtonStyle(cornerRadius: 18))
                            }
                            .frame(width: 480)

                            // Right column: Category Schedule + How It Works + Store CTA
                            VStack(spacing: 24) {
                                categoryScheduleCard
                                rulesInfoCard
                                if !isUnlimited {
                                    storeCTACard
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 48)
                    .padding(.vertical, 32)
                }
            }
        }
    }
    #endif

    // MARK: - iOS / macOS Responsive Layout
    #if !os(tvOS)
    private var isRegularLayout: Bool {
        #if os(iOS)
        return horizontalSizeClass == .regular
        #else
        return true
        #endif
    }

    private var standardContent: some View {
        ScrollView {
            if isSubscriber {
                VStack(spacing: 20) {
                    subscriberAllUnlockedCard
                }
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, isRegularLayout ? 24 : 16)
                .padding(.top, 48)
                .padding(.bottom, 32)
            } else {
                VStack(spacing: 18) {
                    scrollableTitleHeader

                    if isRegularLayout {
                        HStack(alignment: .top, spacing: 18) {
                            calendarPageCard(compact: false)
                                .frame(width: 240)
                            unlockProgressCard
                                .frame(maxWidth: .infinity)
                        }
                    } else {
                        calendarPageCard(compact: true)
                        unlockProgressCard
                    }

                    categoryScheduleCard

                    rulesInfoCard

                    if !isUnlimited {
                        storeCTACard
                    }
                }
                .padding(.horizontal, isRegularLayout ? 24 : 16)
                .padding(.top, 18)
                .padding(.bottom, 32)
            }
        }
    }
    #endif

    // MARK: - Subscriber All Levels Unlocked Card
    private var subscriberAllUnlockedCard: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [FunColors.chalkboardGreen, .green],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 84, height: 84)

                Image(systemName: "crown.fill")
                    .font(.system(size: 38))
                    .foregroundColor(.yellow)
            }

            VStack(spacing: 8) {
                Text(LocalizedStringKey("streak_subscriber_all_unlocked_title"))
                    .font(.title2.bold())
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)

                Text(LocalizedStringKey("streak_subscriber_all_unlocked_desc"))
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 36)
        .frame(maxWidth: .infinity)
        .background(FunColors.bgColor2)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.green.opacity(0.35), lineWidth: 1.5)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
        .accessibilityIdentifier("subscriber_all_unlocked_card")
    }

    // MARK: - Tear-Off Calendar Page Card
    private func calendarPageCard(compact: Bool) -> some View {
        let progressFraction = maxDays > 0 ? CGFloat(daysPlayed) / CGFloat(maxDays) : 0

        return ZStack(alignment: .bottom) {
            // Stacked paper edge effect underneath
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.secondary.opacity(0.14))
                .offset(y: 6)
                .padding(.horizontal, 10)

            VStack(spacing: 0) {
                // Top Calendar Binding Header
                ZStack {
                    LinearGradient(
                        colors: [Color.orange, Color.red.opacity(0.88)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    VStack(spacing: 6) {
                        // Decorative calendar binder rings
                        HStack {
                            calendarRing
                            Spacer()
                            calendarRing
                        }
                        .padding(.horizontal, compact ? 42 : 28)

                        Text(LocalizedStringKey("star_limit_calendar_header"))
                            .font(.caption.bold())
                            .tracking(1.2)
                            .foregroundColor(.white.opacity(0.95))
                    }
                    .padding(.vertical, compact ? 10 : 12)
                }

                // Calendar Paper Body
                VStack(spacing: compact ? 10 : 12) {
                    VStack(spacing: 2) {
                        Text(LocalizedStringKey("calendar_day_label"))
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)

                        #if os(tvOS)
                        Text("\(daysPlayed)")
                            .font(.system(size: 74, weight: .heavy, design: .rounded))
                            .foregroundColor(.primary)
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)
                        #else
                        Text("\(daysPlayed)")
                            .font(.system(size: compact ? 56 : 62, weight: .heavy, design: .rounded))
                            .foregroundColor(.primary)
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)
                        #endif
                    }
                    .padding(.top, 4)

                    // Days Played Counter
                    Text(String(format: NSLocalizedString("star_limit_days_progress_format", comment: "X / Y days"), daysPlayed, maxDays))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.secondary)

                    // Progress Capsule toward all days
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.secondary.opacity(0.18))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.orange, .yellow],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(progressFraction > 0 ? 10 : 0, geo.size.width * progressFraction))
                        }
                    }
                    .frame(height: 10)
                    .padding(.horizontal, 6)

                    // Today Status Pill
                    todayStatusPill
                        .padding(.top, 2)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, compact ? 16 : 18)
                .frame(maxWidth: .infinity)
                .background(FunColors.bgColor2)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.orange.opacity(0.35), lineWidth: 1.5)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 5)
        }
        #if !os(tvOS)
        .padding(.bottom, 6)
        #endif
    }

    private var calendarRing: some View {
        ZStack {
            Circle()
                .fill(Color.black.opacity(0.22))
                .frame(width: 14, height: 14)
            Capsule()
                .fill(Color.white.opacity(0.92))
                .frame(width: 6, height: 14)
                .offset(y: -4)
        }
    }

    private var todayStatusPill: some View {
        let iconName: String
        let textKey: LocalizedStringKey
        let tintColor: Color

        if isMaxDaysReached {
            iconName = "checkmark.seal.fill"
            textKey = "star_limit_badge_max_reached"
            tintColor = .green
        } else if hasPlayedToday {
            iconName = "checkmark.circle.fill"
            textKey = "star_limit_badge_completed_today"
            tintColor = .green
        } else {
            iconName = "sparkles"
            textKey = "star_limit_badge_play_today"
            tintColor = .orange
        }

        return HStack(spacing: 6) {
            Image(systemName: iconName)
                .font(.caption.bold())
            Text(textKey)
                .font(.caption.bold())
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
        .foregroundColor(tintColor)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(tintColor.opacity(0.14))
        .cornerRadius(12)
    }

    // MARK: - Unlocked Medium Summary & Next Unlock Card
    private var unlockProgressCard: some View {
        let fraction = totalMediumCount > 0 ? CGFloat(unlockedMediumCount) / CGFloat(totalMediumCount) : 0

        return VStack(alignment: .leading, spacing: 14) {
            // Header with Medium Unlocked Count
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .center, spacing: 8) {
                    Text(LocalizedStringKey("calendar_medium_unlocked_title"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.secondary)

                    Spacer()

                    Text(String(format: NSLocalizedString("calendar_medium_unlocked_format", comment: "%d / %d unlocked"), unlockedMediumCount, totalMediumCount))
                        .font(.caption.bold())
                        .foregroundColor(isMaxDaysReached ? .green : .orange)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background((isMaxDaysReached ? Color.green : Color.orange).opacity(0.14))
                        .cornerRadius(10)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.secondary.opacity(0.16))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: isMaxDaysReached ? [.green, .mint] : [.orange, .yellow],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: fraction > 0 ? max(8, geo.size.width * fraction) : 0)
                    }
                }
                .frame(height: 8)
            }

            // Next Upcoming Unlocks
            if let upcoming = nextUpcomingUnlock {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.subheadline.bold())
                            .foregroundColor(.orange)
                        Text(String(format: NSLocalizedString("calendar_next_unlock_title", comment: "Next Unlock • Day %d"), upcoming.day))
                            .font(.subheadline.bold())
                            .foregroundColor(.primary)
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 8)], alignment: .leading, spacing: 8) {
                        ForEach(upcoming.games) { game in
                            HStack(spacing: 6) {
                                Image(systemName: game.systemIcon)
                                    .font(.caption.bold())
                                    .foregroundColor(game.category.color)
                                Text(game.title)
                                    .font(.caption.bold())
                                    .foregroundColor(.primary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(game.category.color.opacity(0.12))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(game.category.color.opacity(0.28), lineWidth: 1)
                            )
                        }
                    }
                }
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.headline)
                        .foregroundColor(.green)
                    Text(LocalizedStringKey("calendar_all_medium_unlocked"))
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.green)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Divider()

            // Countdown to Next Day
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: isMaxDaysReached ? "checkmark.seal.fill" : "clock.fill")
                    .font(.headline)
                    .foregroundColor(isMaxDaysReached ? .green : (hasPlayedToday ? .blue : .orange))
                    .frame(width: 24)

                Text(countdownMessage)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FunColors.bgColor2)
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(isMaxDaysReached ? Color.green.opacity(0.35) : Color.secondary.opacity(0.15), lineWidth: 1)
        )
    }

    private var countdownMessage: String {
        if isMaxDaysReached {
            return NSLocalizedString("calendar_all_medium_unlocked", comment: "All Medium levels unlocked")
        } else if hasPlayedToday {
            return String(
                format: NSLocalizedString("star_limit_next_day_after_play_format", comment: "Next day counted in X"),
                nextDayCountdownText
            )
        } else {
            return String(
                format: NSLocalizedString("star_limit_next_day_before_play_format", comment: "Play today, next day starts in X"),
                nextDayCountdownText
            )
        }
    }

    // MARK: - Dynamic Per-Category Unlock Schedule Card
    private var categoryScheduleCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "calendar")
                    .font(.headline)
                    .foregroundColor(.orange)
                Text(LocalizedStringKey("calendar_by_category_title"))
                    .font(.headline.bold())
                    .foregroundColor(.primary)
            }

            VStack(spacing: 10) {
                ForEach(GameCategory.allCases) { category in
                    categoryScheduleRow(for: category)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FunColors.bgColor2)
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.secondary.opacity(0.15), lineWidth: 1)
        )
    }

    private func cadenceLabel(for categoryCount: Int) -> String {
        guard categoryCount > 0 else { return "" }
        if categoryCount == maxDays {
            return NSLocalizedString("calendar_cat_every_day", comment: "1 per day")
        }
        let step = max(1, Int(round(Double(maxDays) / Double(categoryCount))))
        if maxDays % categoryCount == 0 {
            return String(format: NSLocalizedString("calendar_cat_every_n_days", comment: "Every %d days"), step)
        }
        return String(format: NSLocalizedString("calendar_cat_every_n_days", comment: "~Every %d days"), step)
    }

    @ViewBuilder
    private func categoryScheduleRow(for category: GameCategory) -> some View {
        let schedule = category.mediumSchedule(maxDays: maxDays)
        let total = schedule.count
        let unlocked = schedule.filter { $0.requiredDay <= daysPlayed }.count
        let progress: CGFloat = total > 0 ? CGFloat(unlocked) / CGFloat(total) : 0
        let nextItem = schedule.first(where: { $0.requiredDay > daysPlayed })
        let isExpanded = (expandedScheduleCategory == category)

        let toggleAction = {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                expandedScheduleCategory = isExpanded ? nil : category
            }
        }

        let headerRow = VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(category.color.opacity(0.16))
                        .frame(width: 30, height: 30)
                    Image(systemName: category.systemIcon)
                        .font(.caption.bold())
                        .foregroundColor(category.color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(category.title)
                            .font(.subheadline.bold())
                            .foregroundColor(.primary)
                            .lineLimit(1)

                        Text(cadenceLabel(for: total))
                            .font(.caption2.bold())
                            .foregroundColor(category.color)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(category.color.opacity(0.12)))
                    }

                    if let next = nextItem {
                        Text(String(format: NSLocalizedString("calendar_cat_next_format", comment: "Next: Day %d • %@"), next.requiredDay, next.game.title))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    } else {
                        Text(LocalizedStringKey("calendar_cat_all_unlocked"))
                            .font(.caption.bold())
                            .foregroundColor(.green)
                    }
                }

                Spacer(minLength: 6)

                Text("\(unlocked)/\(total)")
                    .font(.caption.bold())
                    .foregroundColor(unlocked == total ? .green : .secondary)

                Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.secondary.opacity(0.14))
                    Capsule()
                        .fill(unlocked == total ? Color.green : category.color)
                        .frame(width: progress > 0 ? max(4, geo.size.width * progress) : 0)
                }
            }
            .frame(height: 4)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())

        VStack(alignment: .leading, spacing: 6) {
            #if os(tvOS)
            Button(action: toggleAction) {
                headerRow
            }
            .buttonStyle(TVOSReadableRowButtonStyle(cornerRadius: 12))
            #else
            Button(action: toggleAction) {
                headerRow
            }
            .buttonStyle(.plain)
            #endif

            if isExpanded {
                VStack(spacing: 6) {
                    ForEach(schedule, id: \.game.id) { entry in
                        let isUnlockedByDay = entry.requiredDay <= daysPlayed
                        HStack(spacing: 8) {
                            Image(systemName: isUnlockedByDay ? "checkmark.circle.fill" : "lock.fill")
                                .font(.caption)
                                .foregroundColor(isUnlockedByDay ? .green : .orange)
                                .frame(width: 18)

                            Image(systemName: entry.game.systemIcon)
                                .font(.caption)
                                .foregroundColor(category.color)
                                .frame(width: 18)

                            Text(entry.game.title)
                                .font(.caption.weight(.medium))
                                .foregroundColor(isUnlockedByDay ? .primary : .secondary)
                                .lineLimit(1)

                            Spacer(minLength: 6)

                            Text("\(NSLocalizedString("streak_day_prefix", comment: "Day")) \(entry.requiredDay)")
                                .font(.caption2.bold())
                                .foregroundColor(isUnlockedByDay ? .green : .orange)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(Capsule().fill((isUnlockedByDay ? Color.green : Color.orange).opacity(0.14)))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                    }
                }
                .padding(.bottom, 6)
            }
        }
        .background(Color.secondary.opacity(0.06))
        .cornerRadius(12)
    }

    // MARK: - How It Works Card
    private var rulesInfoCard: some View {
        #if os(tvOS)
        let rowSpacing: CGFloat = 6
        #else
        let rowSpacing: CGFloat = 12
        #endif

        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .font(.headline)
                    .foregroundColor(.blue)
                Text(LocalizedStringKey("star_limit_how_it_works_title"))
                    .font(.headline.bold())
                    .foregroundColor(.primary)
            }

            VStack(alignment: .leading, spacing: rowSpacing) {
                infoRuleRow(
                    icon: "calendar.badge.plus",
                    color: .orange,
                    text: NSLocalizedString("star_limit_rule_different_days", comment: "Different days advance your schedule")
                )

                infoRuleRow(
                    icon: "star.fill",
                    color: .yellow,
                    text: NSLocalizedString("star_limit_rule_min_star", comment: "At least 1 star on any level")
                )

                infoRuleRow(
                    icon: "chart.line.uptrend.xyaxis",
                    color: .blue,
                    text: String(
                        format: NSLocalizedString("calendar_rule_days_proportional", comment: "Every category unlocks proportionally over %d days"),
                        maxDays
                    )
                )

                infoRuleRow(
                    icon: "rosette",
                    color: .purple,
                    text: NSLocalizedString("calendar_rule_category_stars", comment: "Easy and Medium also use Gold Stars earned in that category")
                )

                infoRuleRow(
                    icon: "crown.fill",
                    color: .green,
                    text: NSLocalizedString("calendar_rule_subscription_removes_all", comment: "Subscription unlocks all games immediately")
                )
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FunColors.bgColor2)
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.secondary.opacity(0.15), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func infoRuleRow(icon: String, color: Color, text: String) -> some View {
        #if os(tvOS)
        let boxSize: CGFloat = 46
        let corner: CGFloat = 12
        #else
        let boxSize: CGFloat = 34
        let corner: CGFloat = 9
        #endif

        let rowContent = HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: corner)
                    .fill(color.opacity(0.15))
                    .frame(width: boxSize, height: boxSize)
                Image(systemName: icon)
                    .font(.subheadline.bold())
                    .foregroundColor(color)
            }

            Text(text)
                .font(.subheadline)
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }

        #if os(tvOS)
        Button(action: {}) {
            rowContent
        }
        .buttonStyle(TVOSReadableRowButtonStyle(cornerRadius: 14))
        #else
        rowContent
        #endif
    }

    // MARK: - Store Subscription CTA Card
    @ViewBuilder
    private var storeCTACard: some View {
        let cardInner = VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [FunColors.chalkboardGreen, .blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 46, height: 46)
                    Image(systemName: "crown.fill")
                        .font(.title3)
                        .foregroundColor(.yellow)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(LocalizedStringKey("star_limit_store_cta_title"))
                        .font(.headline.bold())
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)

                    Text(LocalizedStringKey("star_limit_store_cta_desc"))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            #if os(tvOS)
            storeCTAButtonLabel
            #else
            Button(action: {
                isShowingStore = true
            }) {
                storeCTAButtonLabel
            }
            .buttonStyle(FunActionButtonStyle(cornerRadius: 14))
            .accessibilityIdentifier("btn_streak_open_store")
            #endif
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FunColors.chalkboardGreen.opacity(0.08))
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(FunColors.chalkboardGreen.opacity(0.35), lineWidth: 1.5)
        )

        #if os(tvOS)
        Button(action: {
            isShowingStore = true
        }) {
            cardInner
        }
        .buttonStyle(TVOSButtonStyle(cornerRadius: 18, lineWidth: 3.5))
        .accessibilityIdentifier("btn_streak_open_store")
        #else
        cardInner
        #endif
    }

    private var storeCTAButtonLabel: some View {
        HStack(spacing: 10) {
            Spacer()
            Image(systemName: "cart.fill")
                .font(.headline)
            Text(LocalizedStringKey("star_limit_open_store_button"))
                .font(.headline.bold())
            Spacer()
        }
        .foregroundColor(.white)
        .padding(.vertical, 14)
        .padding(.horizontal, 18)
        .background(FunColors.chalkboardGreen)
        .cornerRadius(14)
    }
}

#if os(tvOS)
private struct TVOSReadableCardButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 18

    func makeBody(configuration: Configuration) -> some View {
        TVOSReadableCardButtonBody(configuration: configuration, cornerRadius: cornerRadius)
    }
}

private struct TVOSReadableCardButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let cornerRadius: CGFloat
    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        configuration.label
            .scaleEffect(isFocused ? 1.02 : 1.0)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        isFocused ? (colorScheme == .dark ? Color.white : Color.black) : Color.clear,
                        lineWidth: isFocused ? 3.5 : 0
                    )
            )
            .shadow(
                color: isFocused ? Color.black.opacity(colorScheme == .dark ? 0.5 : 0.22) : Color.clear,
                radius: isFocused ? 14 : 0,
                y: isFocused ? 6 : 0
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
    }
}

private struct TVOSReadableRowButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 14

    func makeBody(configuration: Configuration) -> some View {
        TVOSReadableRowButtonBody(configuration: configuration, cornerRadius: cornerRadius)
    }
}

private struct TVOSReadableRowButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let cornerRadius: CGFloat
    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        configuration.label
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(isFocused ? FunColors.fillColor.opacity(1.2) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        isFocused ? (colorScheme == .dark ? Color.white : Color.black) : Color.clear,
                        lineWidth: isFocused ? 2.5 : 0
                    )
            )
            .scaleEffect(isFocused ? 1.02 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: isFocused)
    }
}
#endif

#Preview {
    StreakView()
}
