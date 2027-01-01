import Foundation

// MARK: - Everyday Skills: Money, Discounts & Making Change (64)

extension QuestionGenerator {

    private func moneyFormat(_ key: String, fallback: String) -> String {
        let localized = NSLocalizedString(key, comment: "")
        return localized != key ? localized : fallback
    }

    func formatMoney(cents: Int) -> String {
        let absCents = abs(cents)
        let whole = absCents / 100
        let rem = absCents % 100
        let sign = cents < 0 ? "-" : ""
        let lang = currentPreferredLanguageCode()

        switch lang {
        case "pl":
            return rem == 0
                ? "\(sign)\(whole) zł"
                : String(format: "%@%d,%02d zł", sign, whole, rem)
        case "de", "es", "fr":
            return rem == 0
                ? "\(sign)\(whole) €"
                : String(format: "%@%d,%02d €", sign, whole, rem)
        case "he":
            return rem == 0
                ? "\u{2066}\(sign)₪\(whole)\u{2069}"
                : String(format: "\u{2066}%@₪%d.%02d\u{2069}", sign, whole, rem)
        default:
            return rem == 0
                ? "\(sign)$\(whole)"
                : String(format: "%@$%d.%02d", sign, whole, rem)
        }
    }

    private func makeMoneyOptions(correctCents: Int, traps: [Int], stepCents: Int) -> ([String], Int) {
        let safeCorrect = max(1, correctCents)
        var chosen: [Int] = [safeCorrect]
        var seenFormatted = Set<String>([formatMoney(cents: safeCorrect)])

        func tryAdd(_ cents: Int) {
            guard cents > 0, chosen.count < 4 else { return }
            let formatted = formatMoney(cents: cents)
            if seenFormatted.insert(formatted).inserted {
                chosen.append(cents)
            }
        }

        for trap in traps {
            tryAdd(trap)
        }

        let safeStep = max(10, stepCents)
        let candidateOffsets = [
            safeStep, -safeStep,
            safeStep * 2, -safeStep * 2,
            100, -100,
            200, -200,
            50, -50,
            25, -25,
            10, -10,
            500, -500
        ]
        for delta in candidateOffsets.shuffled() {
            tryAdd(safeCorrect + delta)
        }

        var extra = 1
        while chosen.count < 4 {
            tryAdd(safeCorrect + extra * safeStep)
            extra += 1
        }

        chosen.shuffle()
        let options = chosen.map { formatMoney(cents: $0) }
        let correctIndex = chosen.firstIndex(of: safeCorrect) ?? 0
        return (options, correctIndex)
    }

    private func smallestBill(strictlyGreaterThan costCents: Int, from bills: [Int]) -> Int {
        for bill in bills.sorted() where bill > costCents {
            return bill
        }
        return ((costCents / 1000) + 1) * 1000
    }

    func generateMoneyDiscounts(level: GameLevel, maxTime: Double) -> Question {
        let multiplier: Double
        switch level {
        case .beginner: multiplier = 1.0
        case .easy: multiplier = 1.1
        case .medium: multiplier = 1.2
        case .hard: multiplier = 1.35
        case .ultimate: multiplier = 1.45
        case .godlike: multiplier = 1.55
        }
        let t = maxTime * multiplier
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            if roll < 45 {
                return makeMoneyChangeQuestion(level: level, maxTime: t)
            } else if roll < 75 {
                return makeShoppingTotalQuestion(level: level, maxTime: t)
            } else {
                return makeDiscountFinalPriceQuestion(level: level, maxTime: t)
            }
        case .easy:
            if roll < 38 {
                return makeMoneyChangeQuestion(level: level, maxTime: t)
            } else if roll < 70 {
                return makeDiscountFinalPriceQuestion(level: level, maxTime: t)
            } else {
                return makeShoppingTotalQuestion(level: level, maxTime: t)
            }
        case .medium:
            if roll < 30 {
                return makeMoneyChangeQuestion(level: level, maxTime: t)
            } else if roll < 56 {
                return makeDiscountFinalPriceQuestion(level: level, maxTime: t)
            } else if roll < 78 {
                return makeDiscountSavedQuestion(maxTime: t)
            } else {
                return makeTipTaxQuestion(level: level, maxTime: t)
            }
        case .hard:
            if roll < 28 {
                return makeCartChangeQuestion(level: level, maxTime: t)
            } else if roll < 54 {
                return makeDiscountedChangeQuestion(maxTime: t)
            } else if roll < 78 {
                return makeBundleUnitPriceQuestion(maxTime: t)
            } else {
                return makeTipTaxQuestion(level: level, maxTime: t)
            }
        case .ultimate:
            if roll < 28 {
                return makeReverseOriginalPriceQuestion(level: level, maxTime: t)
            } else if roll < 56 {
                return makeStackedPercentQuestion(level: level, maxTime: t)
            } else if roll < 78 {
                return makeSplitBillQuestion(maxTime: t)
            } else {
                return makeBestDealQuestion(level: level, maxTime: t)
            }
        case .godlike:
            if roll < 28 {
                return makeReverseOriginalPriceQuestion(level: level, maxTime: t)
            } else if roll < 56 {
                return makeStackedPercentQuestion(level: level, maxTime: t)
            } else if roll < 78 {
                return makeCartChangeQuestion(level: level, maxTime: t)
            } else {
                return makeBestDealQuestion(level: level, maxTime: t)
            }
        }
    }

    // MARK: - Individual Exact-Integer-Cent Generators

    private func makeMoneyChangeQuestion(level: GameLevel, maxTime: Double) -> Question {
        let paid: Int
        let cost: Int
        let step: Int
        switch level {
        case .beginner:
            paid = [1000, 2000, 5000].randomElement()!
            let maxWhole = (paid / 100) - 1
            cost = Int.random(in: 2...max(2, maxWhole)) * 100
            step = 100
        case .easy:
            paid = [2000, 5000, 10000].randomElement()!
            let maxHalf = (paid / 50) - 2
            cost = Int.random(in: 4...max(4, maxHalf)) * 50
            step = 50
        default:
            paid = [1000, 2000, 5000, 10000].randomElement()!
            let maxNick = (paid / 5) - 3
            var c = Int.random(in: 21...max(21, maxNick)) * 5
            if c % 100 == 0 { c += 35 }
            cost = c
            step = 50
        }

        let change = paid - cost
        let traps = [change + 100, change - 100, change + 10, change - 10, change + 50, change - 50]
        let (options, correctIdx) = makeMoneyOptions(correctCents: change, traps: traps, stepCents: step)
        let fmt = moneyFormat("money_paid_cost_format", fallback: "Paid %@ • Cost %@")
        let text = String(format: fmt, formatMoney(cents: paid), formatMoney(cents: cost))

        return Question(
            text: text,
            subtext: NSLocalizedString("prompt_money_change", comment: "How much change?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeShoppingTotalQuestion(level: GameLevel, maxTime: Double) -> Question {
        let total: Int
        let text: String
        let traps: [Int]
        let step: Int

        if level == .beginner {
            if Bool.random() {
                let a = Int.random(in: 2...12) * 100
                let b = Int.random(in: 2...12) * 100
                total = a + b
                text = "\(formatMoney(cents: a)) + \(formatMoney(cents: b))"
                traps = [total + 100, total - 100, total + 200]
            } else {
                let a = Int.random(in: 2...8) * 100
                let b = Int.random(in: 2...8) * 100
                let c = Int.random(in: 1...6) * 100
                total = a + b + c
                text = "\(formatMoney(cents: a)) + \(formatMoney(cents: b)) + \(formatMoney(cents: c))"
                traps = [total + 100, total - 100, a + b]
            }
            step = 100
        } else {
            if Bool.random() {
                let qty = Int.random(in: 2...5)
                let unit = Int.random(in: 3...15) * 50
                total = qty * unit
                text = "\(qty) × \(formatMoney(cents: unit))"
                traps = [(qty + 1) * unit, (qty - 1) * unit, total + 50, total - 50]
            } else {
                let a = Int.random(in: 3...18) * 50
                let b = Int.random(in: 3...18) * 50
                total = a + b
                text = "\(formatMoney(cents: a)) + \(formatMoney(cents: b))"
                traps = [total + 50, total - 50, total + 100, total - 100]
            }
            step = 50
        }

        let (options, correctIdx) = makeMoneyOptions(correctCents: total, traps: traps, stepCents: step)
        return Question(
            text: text,
            subtext: NSLocalizedString("prompt_money_total", comment: "What is the total cost?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func pickExactPercentPair(percentages: [Int], baseMultipliers: [Int], minWhole: Int, maxWhole: Int) -> (baseCents: Int, pct: Int) {
        let pct = percentages.randomElement()!
        // Choose baseCents in multiples of 100 cents such that (baseCents * pct) % 100 == 0 (always true for whole dollars!)
        let divisor = baseMultipliers.randomElement() ?? 10
        let start = max(1, minWhole / divisor)
        let end = max(start, maxWhole / divisor)
        let baseWhole = Int.random(in: start...end) * divisor
        let baseCents = baseWhole * 100
        return (baseCents, pct)
    }

    private func makeDiscountFinalPriceQuestion(level: GameLevel, maxTime: Double) -> Question {
        let base: Int
        let pct: Int
        let step: Int
        switch level {
        case .beginner:
            let p = [50, 10].randomElement()!
            let unit = (p == 50) ? 2 : 10
            let k = (p == 50) ? Int.random(in: 4...25) : Int.random(in: 1...9)
            base = k * unit * 100
            pct = p
            step = (p == 50) ? 200 : 100
        case .easy:
            let p = [10, 20, 25, 50].randomElement()!
            let unit: Int
            switch p {
            case 10: unit = 10
            case 20: unit = 5
            case 25: unit = 4
            default: unit = 2
            }
            base = Int.random(in: 2...14) * unit * 100
            pct = p
            step = 200
        default:
            let p = [15, 20, 25, 30, 40].randomElement()!
            let unit: Int
            switch p {
            case 15: unit = 20
            case 25: unit = 4
            case 30, 40: unit = 10
            default: unit = 5
            }
            base = Int.random(in: 2...12) * unit * 100
            pct = p
            step = 300
        }

        let discount = (base * pct) / 100
        let sale = base - discount
        let traps = [discount, base - pct * 100, sale + step, sale - step]
        let (options, correctIdx) = makeMoneyOptions(correctCents: sale, traps: traps, stepCents: step)

        return Question(
            text: "\(formatMoney(cents: base))  (-\(pct)%)",
            subtext: NSLocalizedString("prompt_money_sale_price", comment: "What is the final price?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeDiscountSavedQuestion(maxTime: Double) -> Question {
        let p = [10, 15, 20, 25, 30, 40].randomElement()!
        let unit: Int
        switch p {
        case 15: unit = 20
        case 25: unit = 4
        case 10, 30, 40: unit = 10
        default: unit = 5
        }
        let base = Int.random(in: 2...12) * unit * 100
        let saved = (base * p) / 100
        let finalPrice = base - saved
        let traps = [finalPrice, saved + 200, saved - 200, saved * 2]
        let (options, correctIdx) = makeMoneyOptions(correctCents: saved, traps: traps, stepCents: 100)

        return Question(
            text: "\(formatMoney(cents: base))  (-\(p)%)",
            subtext: NSLocalizedString("prompt_money_saved", comment: "How much do you save?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeTipTaxQuestion(level: GameLevel, maxTime: Double) -> Question {
        let p: Int
        let unit: Int
        if level == .medium {
            p = [10, 20].randomElement()!
            unit = (p == 10) ? 10 : 5
        } else {
            p = [8, 15, 20, 25].randomElement()!
            switch p {
            case 8: unit = 25
            case 15: unit = 20
            case 25: unit = 4
            default: unit = 5
            }
        }
        let base = Int.random(in: 2...9) * unit * 100
        let extra = (base * p) / 100
        let total = base + extra
        let traps = [base - extra, extra, total + 100, total - 100, base + p * 100]
        let (options, correctIdx) = makeMoneyOptions(correctCents: total, traps: traps, stepCents: 200)

        return Question(
            text: "\(formatMoney(cents: base))  (+\(p)%)",
            subtext: NSLocalizedString("prompt_money_sale_price", comment: "What is the final price?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeCartChangeQuestion(level: GameLevel, maxTime: Double) -> Question {
        let paidFmt = moneyFormat("money_paid_format", fallback: "Paid %@")

        if level == .godlike {
            let pct = [10, 20, 25, 30, 40].randomElement()!
            let qty = Int.random(in: 2...4)
            let unitBase = Int.random(in: 4...22) * 100
            let subtotal = qty * unitBase
            let sale = subtotal - (subtotal * pct) / 100
            let paid = smallestBill(strictlyGreaterThan: sale, from: [5000, 10000, 20000])
            let change = paid - sale
            let traps = [paid - subtotal, change + 200, change - 200, change + 100, change - 100]
            let (options, correctIdx) = makeMoneyOptions(correctCents: change, traps: traps, stepCents: 100)
            let text = "\(qty) × \(formatMoney(cents: unitBase)) (-\(pct)%) • \(String(format: paidFmt, formatMoney(cents: paid)))"

            return Question(
                text: text,
                subtext: NSLocalizedString("prompt_money_change", comment: "How much change?"),
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime
            )
        } else {
            let qty = Int.random(in: 2...4)
            let unit = Int.random(in: 5...18) * 50
            let extra = Int.random(in: 3...24) * 25
            let total = qty * unit + extra
            let paid = smallestBill(strictlyGreaterThan: total, from: [2000, 5000, 10000])
            let change = paid - total
            let traps = [change + 100, change - 100, change + 50, change - 50, change + 25]
            let (options, correctIdx) = makeMoneyOptions(correctCents: change, traps: traps, stepCents: 50)
            let text = "\(qty) × \(formatMoney(cents: unit)) + \(formatMoney(cents: extra)) • \(String(format: paidFmt, formatMoney(cents: paid)))"

            return Question(
                text: text,
                subtext: NSLocalizedString("prompt_money_change", comment: "How much change?"),
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime
            )
        }
    }

    private func makeDiscountedChangeQuestion(maxTime: Double) -> Question {
        let p = [10, 20, 25, 50].randomElement()!
        let unit: Int
        switch p {
        case 10: unit = 10
        case 20: unit = 5
        case 25: unit = 4
        default: unit = 2
        }
        let base = Int.random(in: 2...9) * unit * 100
        let discount = (base * p) / 100
        let sale = base - discount
        let paid = smallestBill(strictlyGreaterThan: sale, from: [2000, 5000, 10000])
        let change = paid - sale
        let traps = [paid - base, paid - discount, change + 200, change - 200, change + 100]
        let (options, correctIdx) = makeMoneyOptions(correctCents: change, traps: traps, stepCents: 200)
        let paidFmt = moneyFormat("money_paid_format", fallback: "Paid %@")
        let text = "\(formatMoney(cents: base)) (-\(p)%) • \(String(format: paidFmt, formatMoney(cents: paid)))"

        return Question(
            text: text,
            subtext: NSLocalizedString("prompt_money_change", comment: "How much change?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeBundleUnitPriceQuestion(maxTime: Double) -> Question {
        let qty = [3, 4, 5, 6, 8].randomElement()!
        let unit = Int.random(in: 5...39) * 25 // $1.25 .. $9.75
        let bundle = qty * unit
        let traps = [unit + 25, unit - 25, unit + 50, unit - 50, unit + 100]
        let (options, correctIdx) = makeMoneyOptions(correctCents: unit, traps: traps, stepCents: 25)
        let dealFmt = moneyFormat("money_deal_format", fallback: "%d for %@")
        let text = String(format: dealFmt, qty, formatMoney(cents: bundle))

        return Question(
            text: text,
            subtext: NSLocalizedString("prompt_money_unit_price", comment: "What is the price per item?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeReverseOriginalPriceQuestion(level: GameLevel, maxTime: Double) -> Question {
        let pcts = (level == .ultimate) ? [10, 20, 25, 50] : [15, 20, 25, 30, 35, 40]
        let pct = pcts.randomElement()!
        let origUnit: Int
        switch pct {
        case 15, 35: origUnit = 20
        case 25: origUnit = 4
        case 10, 30, 40: origUnit = 10
        case 50: origUnit = 2
        default: origUnit = 5
        }
        let orig = Int.random(in: 3...12) * origUnit * 100
        let sale = orig - (orig * pct) / 100
        // Classic naive trap: multiplying sale by (1 + pct/100)
        let naiveTrap = (sale * (100 + pct)) / 100
        let traps = [naiveTrap, sale + pct * 100, orig + 500, orig - 500, orig + 200]
        let (options, correctIdx) = makeMoneyOptions(correctCents: orig, traps: traps, stepCents: 200)
        let fmt = moneyFormat("money_after_discount_format", fallback: "After -%d%%: %@")
        let text = String(format: fmt, pct, formatMoney(cents: sale))

        return Question(
            text: text,
            subtext: NSLocalizedString("prompt_money_original_price", comment: "What was the original price?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeStackedPercentQuestion(level: GameLevel, maxTime: Double) -> Question {
        // (p1Pct, p2SignedPct, baseStepDollars) — guarantees both steps yield exact integer cents!
        let combos: [(Int, Int, Int)]
        if level == .ultimate {
            combos = [
                (20, -10, 50),
                (25, -20, 20),
                (50, -10, 20),
                (20, -25, 20),
                (10, -20, 50)
            ]
        } else {
            combos = [
                (25, 10, 40),
                (20, 15, 25),
                (20, 25, 25),
                (30, 10, 50),
                (20, -15, 25),
                (25, -10, 40)
            ]
        }

        let (p1, p2, stepDollars) = combos.randomElement()!
        let orig = Int.random(in: 2...8) * stepDollars * 100
        let after1 = orig - (orig * p1) / 100
        let finalCents = after1 + (after1 * p2) / 100

        // Classic naive trap: adding the percentages directly!
        let naivePct = -p1 + p2
        let naiveTrap = orig + (orig * naivePct) / 100
        let traps = [naiveTrap, after1, finalCents + 200, finalCents - 200, finalCents + 500]
        let (options, correctIdx) = makeMoneyOptions(correctCents: finalCents, traps: traps, stepCents: 200)

        let part1 = "-\(p1)%"
        let part2 = p2 >= 0 ? "+\(p2)%" : "\(p2)%"
        let thenFmt = moneyFormat("money_then_format", fallback: "%@, then %@")
        let text = "\(formatMoney(cents: orig))  (\(String(format: thenFmt, part1, part2)))"

        return Question(
            text: text,
            subtext: NSLocalizedString("prompt_money_sale_price", comment: "What is the final price?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeSplitBillQuestion(maxTime: Double) -> Question {
        let people = [2, 3, 4, 5].randomElement()!
        let tipPct = [10, 15, 20].randomElement()!
        // Search clean whole-dollar base amounts guaranteed exact
        var validBases: [Int] = []
        for b in stride(from: 20, through: 240, by: 5) {
            let bCents = b * 100
            if (bCents * tipPct) % 100 == 0 {
                let total = bCents + (bCents * tipPct) / 100
                if total % people == 0 && total / people % 50 == 0 {
                    validBases.append(bCents)
                }
            }
        }
        let base = validBases.randomElement() ?? 8000
        let total = base + (base * tipPct) / 100
        let perPerson = total / people
        let baseOnlyShare = base / people
        let traps = [baseOnlyShare, perPerson + 100, perPerson - 100, perPerson + 200, perPerson - 200]
        let (options, correctIdx) = makeMoneyOptions(correctCents: perPerson, traps: traps, stepCents: 100)

        return Question(
            text: "\(formatMoney(cents: base)) (+\(tipPct)%) ÷ \(people)",
            subtext: NSLocalizedString("prompt_money_split_bill", comment: "How much does each person pay?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeBestDealQuestion(level: GameLevel, maxTime: Double) -> Question {
        let qtys = Array([2, 3, 4, 5, 6, 8].shuffled().prefix(4))
        let unitStep = (level == .ultimate) ? 50 : 25
        let baseUnit = Int.random(in: (level == .ultimate ? 3 : 6)...(level == .ultimate ? 10 : 18)) * unitStep

        var unitPrices: [Int] = []
        for i in 0..<4 {
            unitPrices.append(baseUnit + i * unitStep)
        }
        unitPrices.shuffle()

        var deals: [(qty: Int, unit: Int, total: Int)] = []
        for i in 0..<4 {
            deals.append((qty: qtys[i], unit: unitPrices[i], total: qtys[i] * unitPrices[i]))
        }

        let dealFmt = moneyFormat("money_deal_format", fallback: "%d for %@")
        let options = deals.map { String(format: dealFmt, $0.qty, formatMoney(cents: $0.total)) }
        let minUnit = unitPrices.min() ?? baseUnit
        let correctIdx = deals.firstIndex { $0.unit == minUnit } ?? 0

        return Question(
            text: NSLocalizedString("money_best_deal_header", comment: "Best unit price"),
            subtext: NSLocalizedString("prompt_money_best_deal", comment: "Which deal is cheapest per item?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }
}
