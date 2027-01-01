import Foundation

// MARK: - Pure Gregorian Calendar & Time-Zone Engine

enum CalendarMath {
    static func isLeapYear(_ year: Int) -> Bool {
        (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)
    }

    static func daysInMonth(_ month: Int, year: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12: return 31
        case 4, 6, 9, 11: return 30
        case 2: return isLeapYear(year) ? 29 : 28
        default: return 30
        }
    }

    /// Converts a Gregorian calendar date to Julian Day Number (exact integer arithmetic).
    static func julianDayNumber(year: Int, month: Int, day: Int) -> Int {
        let a = (14 - month) / 12
        let y = year + 4800 - a
        let m = month + 12 * a - 3
        return day + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400 - 32045
    }

    /// Exact day difference (date2 - date1).
    static func daysBetween(y1: Int, m1: Int, d1: Int, y2: Int, m2: Int, d2: Int) -> Int {
        julianDayNumber(year: y2, month: m2, day: d2) - julianDayNumber(year: y1, month: m1, day: d1)
    }

    /// Adds positive or negative days to a Gregorian date.
    static func addDays(year: Int, month: Int, day: Int, delta: Int) -> (year: Int, month: Int, day: Int) {
        var y = year
        var m = month
        var d = day + delta

        while d > daysInMonth(m, year: y) {
            d -= daysInMonth(m, year: y)
            m += 1
            if m > 12 {
                m = 1
                y += 1
            }
        }
        while d < 1 {
            m -= 1
            if m < 1 {
                m = 12
                y -= 1
            }
            d += daysInMonth(m, year: y)
        }
        return (y, m, d)
    }

    /// Weekday index: 0 = Monday ... 6 = Sunday.
    static func shiftWeekday(_ weekday: Int, by delta: Int) -> Int {
        ((weekday + delta) % 7 + 7) % 7
    }

    /// Shifts clock time (and optional weekday 0=Mon..6=Sun) by deltaMinutes using floor division.
    static func shiftTime(weekday: Int?, hour: Int, minute: Int, deltaMinutes: Int) -> (dayShift: Int, weekday: Int?, hour: Int, minute: Int) {
        let total = hour * 60 + minute + deltaMinutes
        let dayMinutes = 1440
        let dayShift: Int
        if total >= 0 {
            dayShift = total / dayMinutes
        } else {
            dayShift = -((-total + dayMinutes - 1) / dayMinutes)
        }
        let rem = total - dayShift * dayMinutes
        let newHour = rem / 60
        let newMinute = rem % 60
        let newWeekday = weekday.map { shiftWeekday($0, by: dayShift) }
        return (dayShift, newWeekday, newHour, newMinute)
    }
}

// MARK: - World Time-Zone Cities (Explicit Standard UTC Offsets, Zero DST Ambiguity)

struct WorldTimeZoneCity {
    let name: String
    let offsetMinutes: Int

    var formattedOffset: String {
        if offsetMinutes == 0 { return "UTC+0" }
        let sign = offsetMinutes >= 0 ? "+" : "−"
        let absMin = abs(offsetMinutes)
        let h = absMin / 60
        let m = absMin % 60
        if m == 0 {
            return "UTC\(sign)\(h)"
        }
        return String(format: "UTC%@%d:%02d", sign, h, m)
    }

    var displayLabel: String {
        "\(name) (\(formattedOffset))"
    }

    static let wholeHourCities: [WorldTimeZoneCity] = [
        .init(name: "Honolulu", offsetMinutes: -600),
        .init(name: "Anchorage", offsetMinutes: -540),
        .init(name: "San Francisco", offsetMinutes: -480),
        .init(name: "Los Angeles", offsetMinutes: -480),
        .init(name: "Denver", offsetMinutes: -420),
        .init(name: "Chicago", offsetMinutes: -360),
        .init(name: "Mexico City", offsetMinutes: -360),
        .init(name: "New York", offsetMinutes: -300),
        .init(name: "Toronto", offsetMinutes: -300),
        .init(name: "Buenos Aires", offsetMinutes: -180),
        .init(name: "São Paulo", offsetMinutes: -180),
        .init(name: "London", offsetMinutes: 0),
        .init(name: "Lisbon", offsetMinutes: 0),
        .init(name: "Warsaw", offsetMinutes: 60),
        .init(name: "Paris", offsetMinutes: 60),
        .init(name: "Berlin", offsetMinutes: 60),
        .init(name: "Cairo", offsetMinutes: 120),
        .init(name: "Athens", offsetMinutes: 120),
        .init(name: "Istanbul", offsetMinutes: 180),
        .init(name: "Nairobi", offsetMinutes: 180),
        .init(name: "Dubai", offsetMinutes: 240),
        .init(name: "Bangkok", offsetMinutes: 420),
        .init(name: "Singapore", offsetMinutes: 480),
        .init(name: "Beijing", offsetMinutes: 480),
        .init(name: "Tokyo", offsetMinutes: 540),
        .init(name: "Seoul", offsetMinutes: 540),
        .init(name: "Sydney", offsetMinutes: 600),
        .init(name: "Auckland", offsetMinutes: 720)
    ]

    static let halfHourCities: [WorldTimeZoneCity] = [
        .init(name: "St. John's", offsetMinutes: -210),
        .init(name: "Mumbai", offsetMinutes: 330),
        .init(name: "New Delhi", offsetMinutes: 330),
        .init(name: "Yangon", offsetMinutes: 390),
        .init(name: "Adelaide", offsetMinutes: 570)
    ]
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func calLocalized(_ key: String, fallback: String) -> String {
        let value = NSLocalizedString(key, comment: "")
        return value != key ? value : fallback
    }

    private func calFormat(_ key: String, fallback: String, _ args: CVarArg...) -> String {
        let template = calLocalized(key, fallback: fallback)
        return String(format: template, arguments: args)
    }

    private func calMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 12
        case .easy: return 14
        case .medium: return 16
        case .hard: return 18
        case .ultimate: return 20
        case .godlike: return 22
        }
    }

    private func calWeekdayName(_ index: Int, short: Bool) -> String {
        let safe = ((index % 7) + 7) % 7
        let fullFallbacks = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
        let shortFallbacks = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        let key = short ? "cal_weekday_short_\(safe)" : "cal_weekday_\(safe)"
        return calLocalized(key, fallback: short ? shortFallbacks[safe] : fullFallbacks[safe])
    }

    private func calMonthName(_ month: Int, short: Bool) -> String {
        let safe = max(1, min(12, month))
        let fullFallbacks = ["", "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
        let shortFallbacks = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        let key = short ? "cal_month_short_\(safe)" : "cal_month_\(safe)"
        return calLocalized(key, fallback: short ? shortFallbacks[safe] : fullFallbacks[safe])
    }

    private func calClock(_ hour: Int, _ minute: Int) -> String {
        String(format: "%02d:%02d", hour, minute)
    }

    private func calDuration(minutes: Int) -> String {
        let absMin = abs(minutes)
        let h = absMin / 60
        let m = absMin % 60
        if h == 0 { return "\(m)m" }
        if m == 0 { return "\(h)h" }
        return "\(h)h \(m)m"
    }

    private func calDaysText(_ count: Int) -> String {
        calFormat("cal_days_unit_format", fallback: "%d days", count)
    }

    private func calMonthsText(_ count: Int) -> String {
        calFormat("cal_months_unit_format", fallback: "%d months", count)
    }

    private func calNextDaySuffix() -> String {
        calLocalized("cal_next_day_suffix", fallback: "(+1d)")
    }

    private func makeFourOptions(correct: String, candidates: [String]) -> (options: [String], correctIndex: Int) {
        var list: [String] = [correct]
        var seen: Set<String> = [correct]
        for cand in candidates {
            if !seen.contains(cand) {
                seen.insert(cand)
                list.append(cand)
                if list.count == 4 { break }
            }
        }
        list.shuffle()
        return (list, list.firstIndex(of: correct) ?? 0)
    }

    func generateCalendarTimeZones(level: GameLevel, maxTime: Double) -> Question {
        let timeLimit = calMaxTime(for: level)
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            if roll < 25 {
                return makeDaysInMonthQuestion(maxTime: timeLimit)
            } else if roll < 50 {
                return makeWeekdayStepQuestion(range: 1...6, allowBackward: false, maxTime: timeLimit)
            } else if roll < 78 {
                return makeSameDayTimeQuestion(minuteStep: 15, crossHourOnly: false, maxTime: timeLimit)
            } else {
                return makeMonthStepQuestion(maxTime: timeLimit)
            }

        case .easy:
            if roll < 28 {
                return makeSameDayTimeQuestion(minuteStep: 5, crossHourOnly: true, maxTime: timeLimit)
            } else if roll < 52 {
                return makeWeekdayStepQuestion(range: 7...25, allowBackward: false, maxTime: timeLimit)
            } else if roll < 76 {
                return makeBasicLeapYearQuestion(maxTime: timeLimit)
            } else {
                return makeTimeZoneQuestion(maxDeltaHours: 4, requireSameDay: true, includeHalfHour: false, includeWeekday: false, maxTime: timeLimit)
            }

        case .medium:
            if roll < 22 {
                return makeBackwardTimeQuestion(maxTime: timeLimit)
            } else if roll < 44 {
                return makeMidnightCrossingTimeQuestion(maxTime: timeLimit)
            } else if roll < 64 {
                return makeDateAddQuestion(dayRange: 5...18, requireMonthCross: true, includeYear: false, maxTime: timeLimit)
            } else if roll < 84 {
                return makeTimeZoneQuestion(maxDeltaHours: 9, requireSameDay: true, includeHalfHour: false, includeWeekday: false, maxTime: timeLimit)
            } else {
                return makeWeekdayStepQuestion(range: 8...20, allowBackward: true, maxTime: timeLimit)
            }

        case .hard:
            if roll < 26 {
                return makeCenturyLeapYearQuestion(maxTime: timeLimit)
            } else if roll < 52 {
                return makeTimeZoneQuestion(maxDeltaHours: 16, requireSameDay: false, includeHalfHour: false, includeWeekday: true, requireDayShift: true, maxTime: timeLimit)
            } else if roll < 76 {
                return makeDaysBetweenDatesQuestion(maxTime: timeLimit)
            } else {
                return makeWeekdayStepQuestion(range: 30...100, allowBackward: true, maxTime: timeLimit)
            }

        case .ultimate:
            if roll < 28 {
                return makeFlightArrivalQuestion(requireDayShift: false, maxTime: timeLimit)
            } else if roll < 56 {
                return makeTimeZoneQuestion(maxDeltaHours: 14, requireSameDay: false, includeHalfHour: true, includeWeekday: true, requireDayShift: false, maxTime: timeLimit)
            } else if roll < 78 {
                return makeDateAddQuestion(dayRange: 40...120, requireMonthCross: true, includeYear: true, maxTime: timeLimit)
            } else {
                return makeYearWeekdayShiftQuestion(yearDeltaRange: 1...1, maxTime: timeLimit)
            }

        case .godlike:
            if roll < 28 {
                return makeFlightArrivalQuestion(requireDayShift: true, maxTime: timeLimit)
            } else if roll < 54 {
                return makeReverseFlightDurationQuestion(maxTime: timeLimit)
            } else if roll < 76 {
                return makeYearWeekdayShiftQuestion(yearDeltaRange: 2...6, maxTime: timeLimit)
            } else {
                return makeMultiSelectLeapYearQuestion(maxTime: timeLimit)
            }
        }
    }

    // MARK: - Beginner & Easy Builders

    private func makeDaysInMonthQuestion(maxTime: Double) -> Question {
        let months = [1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
        let month = months.randomElement() ?? 4
        let correct = "\(CalendarMath.daysInMonth(month, year: 2025))"
        let built = makeFourOptions(correct: correct, candidates: ["28", "29", "30", "31"])
        return Question(
            text: calMonthName(month, short: false),
            subtext: calLocalized("cal_subtext_days_in_month", fallback: "How many days are in this month?"),
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime
        )
    }

    private func makeMonthStepQuestion(maxTime: Double) -> Question {
        let start = Int.random(in: 1...12)
        let delta = Int.random(in: 1...6)
        let target = ((start - 1 + delta) % 12) + 1
        let correct = calMonthName(target, short: false)
        let cands = [1, -1, 2, -2, 3, -3, 4].map { calMonthName(((target - 1 + $0) % 12 + 12) % 12 + 1, short: false) }
        let built = makeFourOptions(correct: correct, candidates: cands.shuffled())
        return Question(
            text: "\(calMonthName(start, short: false)) + \(calMonthsText(delta))",
            subtext: calLocalized("cal_subtext_month_step", fallback: "Which month will it be?"),
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime
        )
    }

    private func makeWeekdayStepQuestion(range: ClosedRange<Int>, allowBackward: Bool, maxTime: Double) -> Question {
        let start = Int.random(in: 0..<7)
        let isBackward = allowBackward && Bool.random()
        let amount = Int.random(in: range)
        let delta = isBackward ? -amount : amount
        let target = CalendarMath.shiftWeekday(start, by: delta)
        let correct = calWeekdayName(target, short: false)
        let cands = [1, -1, 2, -2, 3, -3, 4].map { calWeekdayName(CalendarMath.shiftWeekday(target, by: $0), short: false) }
        let built = makeFourOptions(correct: correct, candidates: cands.shuffled())
        let sign = isBackward ? "−" : "+"
        return Question(
            text: "\(calWeekdayName(start, short: true)) \(sign) \(calDaysText(amount))",
            subtext: calLocalized("cal_subtext_weekday_math", fallback: "What day of the week will it be?"),
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime
        )
    }

    private func makeSameDayTimeQuestion(minuteStep: Int, crossHourOnly: Bool, maxTime: Double) -> Question {
        let askElapsed = Bool.random()
        for _ in 0..<80 {
            let startH = Int.random(in: 6...17)
            let startM = (Int.random(in: 0..<(60 / minuteStep))) * minuteStep
            let durSteps = crossHourOnly ? Int.random(in: (60 / minuteStep)...(240 / minuteStep)) : Int.random(in: (45 / minuteStep)...(270 / minuteStep))
            let durMin = durSteps * minuteStep
            if crossHourOnly && (startM + (durMin % 60)) < 60 { continue }
            let endTotal = startH * 60 + startM + durMin
            if endTotal >= 23 * 60 + 55 { continue }
            let endH = endTotal / 60
            let endM = endTotal % 60

            if askElapsed {
                let correct = calDuration(minutes: durMin)
                let offsets = [-60, 60, -30, 30, -15, 15, -minuteStep * 2, minuteStep * 2]
                let cands = offsets.compactMap { off -> String? in
                    let v = durMin + off
                    return v > 0 ? calDuration(minutes: v) : nil
                }
                let built = makeFourOptions(correct: correct, candidates: cands.shuffled())
                if built.options.count == 4 {
                    return Question(
                        text: "\(calClock(startH, startM)) → \(calClock(endH, endM))",
                        subtext: calLocalized("cal_subtext_elapsed_time", fallback: "How much time elapsed?"),
                        options: built.options,
                        correctIndex: built.correctIndex,
                        maxTime: maxTime
                    )
                }
            } else {
                let correct = calClock(endH, endM)
                let offsets = [-60, 60, -30, 30, -15, 15, -10, 10]
                let cands = offsets.map { off -> String in
                    let res = CalendarMath.shiftTime(weekday: nil, hour: endH, minute: endM, deltaMinutes: off)
                    return calClock(res.hour, res.minute)
                }
                let built = makeFourOptions(correct: correct, candidates: cands.shuffled())
                if built.options.count == 4 {
                    return Question(
                        text: "\(calClock(startH, startM)) + \(calDuration(minutes: durMin))",
                        subtext: calLocalized("cal_subtext_end_time", fallback: "What is the resulting time?"),
                        options: built.options,
                        correctIndex: built.correctIndex,
                        maxTime: maxTime
                    )
                }
            }
        }
        return Question(
            text: "09:00 → 12:30",
            subtext: calLocalized("cal_subtext_elapsed_time", fallback: "How much time elapsed?"),
            options: ["3h 30m", "2h 30m", "4h 30m", "3h 00m"],
            correctIndex: 0,
            maxTime: maxTime
        )
    }

    private func makeBasicLeapYearQuestion(maxTime: Double) -> Question {
        if Bool.random() {
            let base = Int.random(in: 1984...2044)
            let leapBase = base - (base % 4)
            let leapYear = (leapBase % 100 == 0 && leapBase % 400 != 0) ? leapBase + 4 : leapBase
            let cands = [leapYear + 1, leapYear + 2, leapYear + 3, leapYear - 1, leapYear - 2, leapYear - 3]
                .filter { !CalendarMath.isLeapYear($0) }
            let built = makeFourOptions(correct: "\(leapYear)", candidates: cands.shuffled().map(String.init))
            return Question(
                text: "366 = ?",
                subtext: calLocalized("cal_subtext_which_leap_year", fallback: "Which year is a leap year?"),
                options: built.options,
                correctIndex: built.correctIndex,
                maxTime: maxTime
            )
        } else {
            let year = Int.random(in: 1996...2040)
            let correct = "\(CalendarMath.daysInMonth(2, year: year))"
            let built = makeFourOptions(correct: correct, candidates: ["28", "29", "30", "31"])
            return Question(
                text: "\(calMonthName(2, short: false)) \(year)",
                subtext: calLocalized("cal_subtext_days_in_month", fallback: "How many days are in this month?"),
                options: built.options,
                correctIndex: built.correctIndex,
                maxTime: maxTime
            )
        }
    }

    // MARK: - Medium Builders

    private func makeBackwardTimeQuestion(maxTime: Double) -> Question {
        let startH = Int.random(in: 10...22)
        let startM = Int.random(in: 0..<12) * 5
        let durMin = Int.random(in: 13...60) * 5
        let end = CalendarMath.shiftTime(weekday: nil, hour: startH, minute: startM, deltaMinutes: -durMin)
        let correct = calClock(end.hour, end.minute)
        let wrongAdd = CalendarMath.shiftTime(weekday: nil, hour: startH, minute: startM, deltaMinutes: durMin)
        let cands = [
            calClock(wrongAdd.hour, wrongAdd.minute),
            calClock(CalendarMath.shiftTime(weekday: nil, hour: end.hour, minute: end.minute, deltaMinutes: 60).hour, end.minute),
            calClock(CalendarMath.shiftTime(weekday: nil, hour: end.hour, minute: end.minute, deltaMinutes: -60).hour, end.minute),
            calClock(CalendarMath.shiftTime(weekday: nil, hour: end.hour, minute: end.minute, deltaMinutes: 15).hour, CalendarMath.shiftTime(weekday: nil, hour: end.hour, minute: end.minute, deltaMinutes: 15).minute),
            calClock(CalendarMath.shiftTime(weekday: nil, hour: end.hour, minute: end.minute, deltaMinutes: -15).hour, CalendarMath.shiftTime(weekday: nil, hour: end.hour, minute: end.minute, deltaMinutes: -15).minute)
        ]
        let built = makeFourOptions(correct: correct, candidates: cands)
        return Question(
            text: "\(calClock(startH, startM)) − \(calDuration(minutes: durMin))",
            subtext: calLocalized("cal_subtext_end_time", fallback: "What is the resulting time?"),
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime
        )
    }

    private func makeMidnightCrossingTimeQuestion(maxTime: Double) -> Question {
        let startH = Int.random(in: 20...23)
        let startM = Int.random(in: 0..<12) * 5
        let durMin = Int.random(in: 24...84) * 5
        let shifted = CalendarMath.shiftTime(weekday: nil, hour: startH, minute: startM, deltaMinutes: durMin)
        let end = (shifted.dayShift >= 1) ? shifted : CalendarMath.shiftTime(weekday: nil, hour: startH, minute: startM, deltaMinutes: durMin + 180)
        let finalDur = ((end.hour * 60 + end.minute) + 1440 - (startH * 60 + startM))

        if Bool.random() {
            let correct = calClock(end.hour, end.minute)
            let cands = [-60, 60, -30, 30, -15, 15].map { off -> String in
                let r = CalendarMath.shiftTime(weekday: nil, hour: end.hour, minute: end.minute, deltaMinutes: off)
                return calClock(r.hour, r.minute)
            }
            let built = makeFourOptions(correct: correct, candidates: cands.shuffled())
            return Question(
                text: "\(calClock(startH, startM)) + \(calDuration(minutes: finalDur))",
                subtext: calLocalized("cal_subtext_end_time", fallback: "What is the resulting time?"),
                options: built.options,
                correctIndex: built.correctIndex,
                maxTime: maxTime
            )
        } else {
            let correct = calDuration(minutes: finalDur)
            let cands = [-60, 60, -30, 30, -15, 15].compactMap { off -> String? in
                let v = finalDur + off
                return v > 0 ? calDuration(minutes: v) : nil
            }
            let built = makeFourOptions(correct: correct, candidates: cands.shuffled())
            return Question(
                text: "\(calClock(startH, startM)) → \(calClock(end.hour, end.minute)) \(calNextDaySuffix())",
                subtext: calLocalized("cal_subtext_elapsed_time", fallback: "How much time elapsed?"),
                options: built.options,
                correctIndex: built.correctIndex,
                maxTime: maxTime
            )
        }
    }

    private func makeDateAddQuestion(dayRange: ClosedRange<Int>, requireMonthCross: Bool, includeYear: Bool, maxTime: Double) -> Question {
        let yearPool = [2023, 2024, 2025, 2026, 2028]
        for _ in 0..<80 {
            let year = yearPool.randomElement() ?? 2025
            let month = Int.random(in: 1...12)
            let maxD = CalendarMath.daysInMonth(month, year: year)
            let day = requireMonthCross && dayRange.upperBound < 25 ? Int.random(in: max(1, maxD - 10)...maxD) : Int.random(in: 1...maxD)
            let delta = Int.random(in: dayRange)
            let target = CalendarMath.addDays(year: year, month: month, day: day, delta: delta)
            if requireMonthCross && target.month == month && target.year == year { continue }

            let fmt: ((Int, Int, Int)) -> String = { d in
                let base = "\(self.calMonthName(d.1, short: true)) \(d.2)"
                return (includeYear && d.0 != year) ? "\(base), \(d.0)" : base
            }

            let correct = fmt(target)
            let cands = [-2, -1, 1, 2, 3, -3, 7].map { off -> String in
                fmt(CalendarMath.addDays(year: target.year, month: target.month, day: target.day, delta: off))
            }
            let built = makeFourOptions(correct: correct, candidates: cands.shuffled())
            let startLabel = includeYear || month == 2 || (month == 1 && delta > 30)
                ? "\(calMonthName(month, short: true)) \(day), \(year)"
                : "\(calMonthName(month, short: true)) \(day)"

            return Question(
                text: "\(startLabel) + \(calDaysText(delta))",
                subtext: calLocalized("cal_subtext_date_add", fallback: "What date will it be?"),
                options: built.options,
                correctIndex: built.correctIndex,
                maxTime: maxTime
            )
        }
        return makeDateAddQuestion(dayRange: 5...10, requireMonthCross: false, includeYear: true, maxTime: maxTime)
    }

    // MARK: - Hard Builders

    private func makeCenturyLeapYearQuestion(maxTime: Double) -> Question {
        let nonLeapCenturies = [1700, 1800, 1900, 2100, 2200, 2300]
        let leapCenturies = [1600, 2000, 2400]
        let regularLeaps = [1996, 2004, 2008, 2012, 2016, 2020, 2024, 2028, 2032]

        if Bool.random() {
            // Which IS a leap year? (1 leap century + 3 non-leap centuries/years)
            let correct = "\(leapCenturies.randomElement() ?? 2000)"
            let cands = nonLeapCenturies.shuffled().map(String.init)
            let built = makeFourOptions(correct: correct, candidates: cands)
            return Question(
                text: "366 = ?",
                subtext: calLocalized("cal_subtext_which_leap_year", fallback: "Which year is a leap year?"),
                options: built.options,
                correctIndex: built.correctIndex,
                maxTime: maxTime
            )
        } else {
            // Which is NOT a leap year? (1 non-leap century + 3 genuine leap years)
            let trap = "\(nonLeapCenturies.randomElement() ?? 1900)"
            let cands = (leapCenturies + regularLeaps).shuffled().map(String.init)
            let built = makeFourOptions(correct: trap, candidates: cands)
            return Question(
                text: "365 ≠ 366",
                subtext: calLocalized("cal_subtext_which_not_leap_year", fallback: "Which year is NOT a leap year?"),
                options: built.options,
                correctIndex: built.correctIndex,
                maxTime: maxTime
            )
        }
    }

    private func makeDaysBetweenDatesQuestion(maxTime: Double) -> Question {
        let includeFeb = Bool.random()
        let year = [2023, 2024, 2025, 2026, 2028].randomElement() ?? 2024
        let month: Int
        let day: Int
        let delta: Int

        if includeFeb {
            month = 2
            day = Int.random(in: 12...25)
            delta = Int.random(in: 10...26)
        } else {
            month = Int.random(in: 1...11)
            let maxD = CalendarMath.daysInMonth(month, year: year)
            day = Int.random(in: max(1, maxD - 12)...maxD)
            delta = Int.random(in: 15...48)
        }

        let end = CalendarMath.addDays(year: year, month: month, day: day, delta: delta)
        let exact = CalendarMath.daysBetween(y1: year, m1: month, d1: day, y2: end.year, m2: end.month, d2: end.day)
        let correct = calDaysText(exact)
        let cands = [-2, -1, 1, 2, 3].compactMap { off -> String? in
            let v = exact + off
            return v > 0 ? calDaysText(v) : nil
        }
        let built = makeFourOptions(correct: correct, candidates: cands.shuffled())

        let startStr = "\(calMonthName(month, short: true)) \(day)"
        let endStr = "\(calMonthName(end.month, short: true)) \(end.day) (\(year))"

        return Question(
            text: "\(startStr) → \(endStr)",
            subtext: calLocalized("cal_subtext_days_between", fallback: "How many days between these dates?"),
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime
        )
    }

    // MARK: - Time-Zone Builders (Easy through Ultimate)

    private func makeTimeZoneQuestion(
        maxDeltaHours: Int,
        requireSameDay: Bool,
        includeHalfHour: Bool,
        includeWeekday: Bool,
        requireDayShift: Bool = false,
        maxTime: Double
    ) -> Question {
        let maxDeltaMin = maxDeltaHours * 60
        let poolA = includeHalfHour ? (WorldTimeZoneCity.wholeHourCities + WorldTimeZoneCity.halfHourCities) : WorldTimeZoneCity.wholeHourCities

        for _ in 0..<180 {
            let from: WorldTimeZoneCity
            let to: WorldTimeZoneCity
            if includeHalfHour {
                if Bool.random() {
                    from = WorldTimeZoneCity.wholeHourCities.randomElement()!
                    to = WorldTimeZoneCity.halfHourCities.randomElement()!
                } else {
                    from = WorldTimeZoneCity.halfHourCities.randomElement()!
                    to = WorldTimeZoneCity.wholeHourCities.randomElement()!
                }
            } else {
                from = poolA.randomElement()!
                to = poolA.randomElement()!
            }
            if from.name == to.name { continue }
            let deltaMin = to.offsetMinutes - from.offsetMinutes
            if deltaMin == 0 || abs(deltaMin) > maxDeltaMin { continue }

            let startWeekday = includeWeekday ? Int.random(in: 0..<7) : nil
            let startH = requireDayShift ? (deltaMin > 0 ? Int.random(in: 14...23) : Int.random(in: 0...10)) : Int.random(in: 0...23)
            let startM = includeHalfHour ? ([0, 15, 30, 45].randomElement() ?? 0) : ([0, 30].randomElement() ?? 0)
            let res = CalendarMath.shiftTime(weekday: startWeekday, hour: startH, minute: startM, deltaMinutes: deltaMin)

            if requireSameDay && res.dayShift != 0 { continue }
            if requireDayShift && res.dayShift == 0 { continue }

            let fmt: ((Int?, Int, Int)) -> String = { t in
                if let wd = t.0 {
                    return "\(self.calWeekdayName(wd, short: true)) \(self.calClock(t.1, t.2))"
                }
                return self.calClock(t.1, t.2)
            }

            let correct = fmt((res.weekday, res.hour, res.minute))
            var cands: [String] = []
            // Trap 1: wrong direction offset
            let wrongSign = CalendarMath.shiftTime(weekday: startWeekday, hour: startH, minute: startM, deltaMinutes: -deltaMin)
            cands.append(fmt((wrongSign.weekday, wrongSign.hour, wrongSign.minute)))
            // Trap 2: wrong weekday (same clock time) when weekday shown
            if let wd = res.weekday {
                cands.append(fmt((CalendarMath.shiftWeekday(wd, by: res.dayShift > 0 ? -1 : 1), res.hour, res.minute)))
            }
            // Trap 3: off by ±1h, ±30m, ±2h
            for off in [60, -60, 30, -30, 120, -120] {
                let shifted = CalendarMath.shiftTime(weekday: res.weekday, hour: res.hour, minute: res.minute, deltaMinutes: off)
                cands.append(fmt((shifted.weekday, shifted.hour, shifted.minute)))
            }

            let built = makeFourOptions(correct: correct, candidates: cands)
            if built.options.count == 4 {
                let startTimeStr = includeWeekday && startWeekday != nil
                    ? "\(calWeekdayName(startWeekday!, short: true)) \(calClock(startH, startM))"
                    : calClock(startH, startM)
                return Question(
                    text: "\(from.displayLabel) \(startTimeStr)\n→ \(to.displayLabel)",
                    subtext: calLocalized("cal_subtext_timezone", fallback: "What is the local time there?"),
                    options: built.options,
                    correctIndex: built.correctIndex,
                    maxTime: maxTime
                )
            }
        }
        return makeSameDayTimeQuestion(minuteStep: 30, crossHourOnly: true, maxTime: maxTime)
    }

    // MARK: - Ultimate & Godlike Builders

    private func makeFlightArrivalQuestion(requireDayShift: Bool, maxTime: Double) -> Question {
        let cities = WorldTimeZoneCity.wholeHourCities
        for _ in 0..<180 {
            let from = cities.randomElement()!
            let to = cities.randomElement()!
            if from.name == to.name { continue }
            let tzDelta = to.offsetMinutes - from.offsetMinutes
            if abs(tzDelta) < 180 { continue }

            let flightMin = Int.random(in: 12...54) * 15 // 3h to 13h 30m
            let startWD = requireDayShift ? Int.random(in: 0..<7) : nil
            let startH = requireDayShift ? (tzDelta > 0 ? Int.random(in: 16...23) : Int.random(in: 0...11)) : Int.random(in: 6...14)
            let startM = [0, 15, 30, 45].randomElement() ?? 0
            let totalDelta = flightMin + tzDelta
            let res = CalendarMath.shiftTime(weekday: startWD, hour: startH, minute: startM, deltaMinutes: totalDelta)

            if requireDayShift && res.dayShift == 0 { continue }
            if !requireDayShift && res.dayShift != 0 { continue }

            let fmt: ((Int?, Int, Int)) -> String = { t in
                if let wd = t.0 {
                    return "\(self.calWeekdayName(wd, short: true)) \(self.calClock(t.1, t.2))"
                }
                return self.calClock(t.1, t.2)
            }

            let correct = fmt((res.weekday, res.hour, res.minute))
            var cands: [String] = []
            // Trap: wrong sign on time zone
            let wrongTZ = CalendarMath.shiftTime(weekday: startWD, hour: startH, minute: startM, deltaMinutes: flightMin - tzDelta)
            cands.append(fmt((wrongTZ.weekday, wrongTZ.hour, wrongTZ.minute)))
            // Trap: forgot time zone altogether
            let noTZ = CalendarMath.shiftTime(weekday: startWD, hour: startH, minute: startM, deltaMinutes: flightMin)
            cands.append(fmt((noTZ.weekday, noTZ.hour, noTZ.minute)))
            // Trap: wrong day (same clock)
            if let wd = res.weekday {
                cands.append(fmt((CalendarMath.shiftWeekday(wd, by: -1), res.hour, res.minute)))
                cands.append(fmt((CalendarMath.shiftWeekday(wd, by: 1), res.hour, res.minute)))
            }
            for off in [60, -60, 30, -30, 120] {
                let s = CalendarMath.shiftTime(weekday: res.weekday, hour: res.hour, minute: res.minute, deltaMinutes: off)
                cands.append(fmt((s.weekday, s.hour, s.minute)))
            }

            let built = makeFourOptions(correct: correct, candidates: cands)
            if built.options.count == 4 {
                let startStr = startWD != nil
                    ? "\(calWeekdayName(startWD!, short: true)) \(calClock(startH, startM))"
                    : calClock(startH, startM)
                return Question(
                    text: "\(from.displayLabel) \(startStr)\n+\(calDuration(minutes: flightMin)) → \(to.displayLabel)",
                    subtext: calLocalized("cal_subtext_flight_arrival", fallback: "What is the local arrival time?"),
                    options: built.options,
                    correctIndex: built.correctIndex,
                    maxTime: maxTime
                )
            }
        }
        return makeTimeZoneQuestion(maxDeltaHours: 10, requireSameDay: !requireDayShift, includeHalfHour: false, includeWeekday: requireDayShift, requireDayShift: requireDayShift, maxTime: maxTime)
    }

    private func makeReverseFlightDurationQuestion(maxTime: Double) -> Question {
        let allCities = WorldTimeZoneCity.wholeHourCities + WorldTimeZoneCity.halfHourCities
        for _ in 0..<180 {
            let from = allCities.randomElement()!
            let to = allCities.randomElement()!
            if from.name == to.name { continue }
            let tzDelta = to.offsetMinutes - from.offsetMinutes
            if tzDelta == 0 || abs(tzDelta) > 600 { continue }

            let flightMin = Int.random(in: 8...48) * 15 // 2h to 12h
            let startH = Int.random(in: 6...23)
            let startM = [0, 5, 10, 15, 20, 25, 30, 40, 45, 50].randomElement() ?? 0
            let arr = CalendarMath.shiftTime(weekday: nil, hour: startH, minute: startM, deltaMinutes: flightMin + tzDelta)
            if arr.dayShift < 0 || arr.dayShift > 1 { continue }

            let correct = calDuration(minutes: flightMin)
            let wrongNoTZ = flightMin + tzDelta
            let wrongSign = flightMin + 2 * tzDelta
            var cands: [String] = []
            if wrongNoTZ > 30 { cands.append(calDuration(minutes: wrongNoTZ)) }
            if wrongSign > 30 { cands.append(calDuration(minutes: wrongSign)) }
            for off in [60, -60, 30, -30, 90, -90, 120] {
                if flightMin + off > 30 {
                    cands.append(calDuration(minutes: flightMin + off))
                }
            }
            let built = makeFourOptions(correct: correct, candidates: cands)
            if built.options.count == 4 {
                let arrSuffix = arr.dayShift == 1 ? " \(calNextDaySuffix())" : ""
                return Question(
                    text: "\(from.displayLabel) \(calClock(startH, startM))\n→ \(to.displayLabel) \(calClock(arr.hour, arr.minute))\(arrSuffix)",
                    subtext: calLocalized("cal_subtext_flight_duration", fallback: "How long is the flight?"),
                    options: built.options,
                    correctIndex: built.correctIndex,
                    maxTime: maxTime
                )
            }
        }
        return makeSameDayTimeQuestion(minuteStep: 5, crossHourOnly: true, maxTime: maxTime)
    }

    private func makeYearWeekdayShiftQuestion(yearDeltaRange: ClosedRange<Int>, maxTime: Double) -> Question {
        let startYear = Int.random(in: 2018...2030)
        let yearDelta = Int.random(in: yearDeltaRange)
        let endYear = startYear + yearDelta
        let month = Int.random(in: 1...12)
        var day = Int.random(in: 1...28)
        if month == 2 && CalendarMath.isLeapYear(startYear) && CalendarMath.isLeapYear(endYear) && Bool.random() {
            day = 28
        }
        let startWD = Int.random(in: 0..<7)
        let diffDays = CalendarMath.daysBetween(y1: startYear, m1: month, d1: day, y2: endYear, m2: month, d2: day)
        let endWD = CalendarMath.shiftWeekday(startWD, by: diffDays)

        let correct = calWeekdayName(endWD, short: false)
        let cands = [1, -1, 2, -2, 3, -3].map { calWeekdayName(CalendarMath.shiftWeekday(endWD, by: $0), short: false) }
        let built = makeFourOptions(correct: correct, candidates: cands.shuffled())

        let mName = calMonthName(month, short: true)
        return Question(
            text: "\(mName) \(day), \(startYear) = \(calWeekdayName(startWD, short: true))\n→ \(mName) \(day), \(endYear) = ?",
            subtext: calLocalized("cal_subtext_weekday_math", fallback: "What day of the week will it be?"),
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime
        )
    }

    private func makeMultiSelectLeapYearQuestion(maxTime: Double) -> Question {
        let leapPool = [1600, 1996, 2000, 2004, 2012, 2016, 2020, 2024, 2028, 2032, 2400]
        let nonLeapPool = [1700, 1800, 1900, 2019, 2021, 2022, 2023, 2025, 2026, 2100, 2200, 2300]

        let numCorrect = Int.random(in: 1...3)
        var pickedYears = Array(leapPool.shuffled().prefix(numCorrect)) + Array(nonLeapPool.shuffled().prefix(4 - numCorrect))
        // Ensure at least one century trap appears often
        let centuryTraps = [1700, 1800, 1900, 2100, 2200, 2300]
        if pickedYears.filter({ centuryTraps.contains($0) }).isEmpty, numCorrect < 4 {
            let unusedTraps = centuryTraps.filter { !pickedYears.contains($0) }
            if let trap = unusedTraps.randomElement(),
               let replaceIdx = pickedYears.firstIndex(where: { !CalendarMath.isLeapYear($0) }) {
                pickedYears[replaceIdx] = trap
            }
        }
        pickedYears.sort()
        let options = pickedYears.map(String.init)
        var correctIndices = Set<Int>()
        for (idx, yr) in pickedYears.enumerated() {
            if CalendarMath.isLeapYear(yr) {
                correctIndices.insert(idx)
            }
        }

        return Question(
            text: "366?",
            subtext: calLocalized("cal_subtext_multiselect_leap", fallback: "Select all leap years:"),
            options: options,
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
