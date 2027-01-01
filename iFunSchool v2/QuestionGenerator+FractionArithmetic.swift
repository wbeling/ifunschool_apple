import Foundation

// MARK: - Game 76: Visual & Arithmetic Fractions (Exact Rational Engine)

struct FractionValue: Equatable, Hashable, Comparable {
    let num: Int
    let den: Int

    init(_ rawNum: Int, _ rawDen: Int) {
        let safeDen = rawDen == 0 ? 1 : rawDen
        let sign = safeDen < 0 ? -1 : 1
        let n = rawNum * sign
        let d = abs(safeDen)
        if n == 0 {
            self.num = 0
            self.den = 1
        } else {
            let g = FractionValue.gcd(abs(n), d)
            self.num = n / g
            self.den = d / g
        }
    }

    static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let t = x % y
            x = y
            y = t
        }
        return max(1, x)
    }

    static func lcm(_ a: Int, _ b: Int) -> Int {
        guard a != 0 && b != 0 else { return 0 }
        return abs(a / gcd(a, b) * b)
    }

    static func + (lhs: FractionValue, rhs: FractionValue) -> FractionValue {
        FractionValue(lhs.num * rhs.den + rhs.num * lhs.den, lhs.den * rhs.den)
    }

    static func - (lhs: FractionValue, rhs: FractionValue) -> FractionValue {
        FractionValue(lhs.num * rhs.den - rhs.num * lhs.den, lhs.den * rhs.den)
    }

    static func * (lhs: FractionValue, rhs: FractionValue) -> FractionValue {
        FractionValue(lhs.num * rhs.num, lhs.den * rhs.den)
    }

    static func / (lhs: FractionValue, rhs: FractionValue) -> FractionValue {
        FractionValue(lhs.num * rhs.den, lhs.den * rhs.num)
    }

    static func < (lhs: FractionValue, rhs: FractionValue) -> Bool {
        lhs.num * rhs.den < rhs.num * lhs.den
    }

    var displayString: String {
        den == 1 ? "\(num)" : "\(num)/\(den)"
    }

    var isolatedString: String {
        "\u{2066}\(displayString)\u{2069}"
    }
}

enum FractionShapeKind: String, Equatable {
    case pie
    case bar
}

struct FractionFigure: Equatable {
    let shape: FractionShapeKind
    let shaded: Int
    let total: Int
    let colorName: String
    let label: String?

    var sig: String {
        "\(shape.rawValue):\(shaded)/\(total):\(colorName):\(label ?? "")"
    }
}

enum FractionVisualLayout: Equatable {
    case single(FractionFigure)
    case operation(left: FractionFigure, op: String, right: FractionFigure)
    case compare(left: FractionFigure, right: FractionFigure)
}

struct FractionVisualPrompt: Equatable {
    let layout: FractionVisualLayout
    let caption: String?

    var signature: String {
        let base: String
        switch layout {
        case .single(let f):
            base = "s_\(f.sig)"
        case .operation(let l, let op, let r):
            base = "op_\(l.sig)_\(op)_\(r.sig)"
        case .compare(let l, let r):
            base = "cmp_\(l.sig)_\(r.sig)"
        }
        return "\(base)_\(caption ?? "")"
    }
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func fracLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    private func fracFormat(_ key: String, fallback: String, _ args: CVarArg...) -> String {
        let template = fracLocalized(key, fallback: fallback)
        return String(format: template, arguments: args)
    }

    private func makeFractionOptions(
        correct: FractionValue,
        traps: [FractionValue]
    ) -> (options: [String], correctIndex: Int) {
        var usedValues: Set<FractionValue> = [correct]
        var usedStrings: Set<String> = [correct.isolatedString]
        var chosen: [FractionValue] = [correct]

        let allowNonPositive = correct.num <= 0

        for cand in traps.shuffled() where chosen.count < 4 {
            guard cand != correct, !usedValues.contains(cand) else { continue }
            guard allowNonPositive || cand.num > 0 else { continue }
            guard cand.den <= 36 && abs(cand.num) <= 99 else { continue }
            let disp = cand.isolatedString
            guard !usedStrings.contains(disp) else { continue }
            usedValues.insert(cand)
            usedStrings.insert(disp)
            chosen.append(cand)
        }

        // Clean nearby fallbacks
        let fallbackOffsets: [(Int, Int)] = [
            (1, correct.den), (-1, correct.den),
            (2, correct.den), (-2, correct.den),
            (0, max(2, correct.den + 1)), (0, max(2, correct.den - 1)),
            (1, max(2, correct.den + 1)), (1, max(2, correct.den + 2))
        ]
        for (dn, newDen) in fallbackOffsets where chosen.count < 4 {
            let cand = (dn == 0)
                ? FractionValue(max(1, correct.num), newDen)
                : FractionValue(correct.num + dn, newDen)
            guard !usedValues.contains(cand), (allowNonPositive || cand.num > 0) else { continue }
            let disp = cand.isolatedString
            guard !usedStrings.contains(disp) else { continue }
            usedValues.insert(cand)
            usedStrings.insert(disp)
            chosen.append(cand)
        }

        let extras = [
            FractionValue(1, 2), FractionValue(1, 3), FractionValue(2, 3),
            FractionValue(1, 4), FractionValue(3, 4), FractionValue(2, 5),
            FractionValue(3, 5), FractionValue(5, 6), FractionValue(3, 8),
            FractionValue(5, 8), FractionValue(4, 7), FractionValue(7, 8)
        ]
        for cand in extras.shuffled() where chosen.count < 4 {
            guard !usedValues.contains(cand) else { continue }
            let disp = cand.isolatedString
            guard !usedStrings.contains(disp) else { continue }
            usedValues.insert(cand)
            usedStrings.insert(disp)
            chosen.append(cand)
        }

        chosen.shuffle()
        let options = chosen.map(\.isolatedString)
        let correctIdx = chosen.firstIndex(of: correct) ?? 0
        return (options, correctIdx)
    }

    private func randomFracColor() -> String {
        ["blue", "teal", "orange", "purple", "green"].randomElement() ?? "blue"
    }

    private func randomFracShape() -> FractionShapeKind {
        Bool.random() ? .pie : .bar
    }

    private func fracMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 14
        case .easy: return 16
        case .medium: return 18
        case .hard: return 20
        case .ultimate: return 22
        case .godlike: return 25
        }
    }

    func generateFractionArithmetic(level: GameLevel, maxTime: Double) -> Question {
        let time = fracMaxTime(for: level)
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            return makeVisualReadQuestion(askUnshaded: roll >= 70, maxTime: time)

        case .easy:
            if roll < 40 {
                return makeVisualSimplifyQuestion(maxTime: time)
            } else if roll < 75 {
                return makeVisualSameDenOpQuestion(maxTime: time)
            }
            return makeEquivalentMultiSelectQuestion(maxTime: time)

        case .medium:
            if roll < 35 {
                return makeSameDenArithmeticQuestion(maxTime: time)
            } else if roll < 65 {
                return makeVisualUnlikeDenOpQuestion(maxTime: time)
            } else if roll < 85 {
                return makeNumericSimplifyQuestion(maxTime: time)
            }
            return makeOrderFractionsQuestion(tight: false, maxTime: time)

        case .hard:
            if roll < 55 {
                return makeUnlikeDenArithmeticQuestion(maxTime: time)
            } else if roll < 80 {
                return makeMultiplyFractionsQuestion(maxTime: time)
            }
            return makeOrderFractionsQuestion(tight: true, maxTime: time)

        case .ultimate:
            if roll < 55 {
                return Bool.random()
                    ? makeMultiplyFractionsQuestion(maxTime: time)
                    : makeDivideFractionsQuestion(maxTime: time)
            } else if roll < 80 {
                return makeMissingOperandQuestion(hard: false, maxTime: time)
            }
            return makeCompareMultiSelectQuestion(maxTime: time)

        case .godlike:
            if roll < 55 {
                return makeCompoundFractionQuestion(maxTime: time)
            } else if roll < 75 {
                return makeMissingOperandQuestion(hard: true, maxTime: time)
            }
            return Bool.random()
                ? makeExpressionMultiSelectQuestion(maxTime: time)
                : makeBetweenMultiSelectQuestion(maxTime: time)
        }
    }

    // MARK: - Beginner: Visual Pie/Bar Read

    private func makeVisualReadQuestion(askUnshaded: Bool, maxTime: Double) -> Question {
        var candidates: [(Int, Int)] = []
        for total in 2...6 {
            for shaded in 1..<total {
                let targetNum = askUnshaded ? (total - shaded) : shaded
                if FractionValue.gcd(targetNum, total) == 1 {
                    candidates.append((shaded, total))
                }
            }
        }
        let pair = candidates.randomElement() ?? (1, 2)
        let shaded = pair.0
        let total = pair.1
        let target = FractionValue(askUnshaded ? (total - shaded) : shaded, total)
        let complement = FractionValue(askUnshaded ? shaded : (total - shaded), total)

        let traps: [FractionValue] = [
            complement,
            FractionValue(max(1, target.num + 1), total + 1),
            FractionValue(max(1, target.num), total + 1),
            FractionValue(target.num + 1, total),
            FractionValue(max(1, target.num - 1), total)
        ]
        let (opts, idx) = makeFractionOptions(correct: target, traps: traps)
        let sub = askUnshaded
            ? fracLocalized("frac_subtext_unshaded", fallback: "What fraction is unshaded?")
            : fracLocalized("frac_subtext_shaded", fallback: "What fraction is shaded?")

        return Question(
            text: sub,
            subtext: nil,
            options: opts,
            correctIndex: idx,
            maxTime: maxTime,
            fractionVisualPrompt: FractionVisualPrompt(
                layout: .single(FractionFigure(shape: randomFracShape(), shaded: shaded, total: total, colorName: randomFracColor(), label: nil)),
                caption: nil
            )
        )
    }

    // MARK: - Easy: Visual Simplify & Same-Denom Op & Equivalent Multi-Select

    private func makeVisualSimplifyQuestion(maxTime: Double) -> Question {
        let pairs: [(Int, Int)] = [
            (2, 4), (2, 6), (3, 6), (4, 6), (2, 8), (4, 8), (6, 8),
            (3, 9), (6, 9), (2, 10), (4, 10), (6, 10), (8, 10),
            (2, 12), (3, 12), (4, 12), (6, 12), (8, 12), (9, 12), (10, 12)
        ]
        let (shaded, total) = pairs.randomElement() ?? (6, 8)
        let correct = FractionValue(shaded, total)
        let traps: [FractionValue] = [
            FractionValue(total - shaded, total),
            FractionValue(correct.num + 1, correct.den),
            FractionValue(max(1, correct.num - 1), correct.den),
            FractionValue(correct.num, max(2, correct.den + 1)),
            FractionValue(correct.den, max(1, correct.num))
        ]
        let (opts, idx) = makeFractionOptions(correct: correct, traps: traps)
        let sub = fracLocalized("frac_subtext_simplify_visual", fallback: "Simplify the shaded fraction")

        return Question(
            text: sub,
            subtext: nil,
            options: opts,
            correctIndex: idx,
            maxTime: maxTime,
            fractionVisualPrompt: FractionVisualPrompt(
                layout: .single(FractionFigure(shape: randomFracShape(), shaded: shaded, total: total, colorName: randomFracColor(), label: nil)),
                caption: "\u{2066}\(shaded)/\(total) = ?\u{2069}"
            )
        )
    }

    private func makeVisualSameDenOpQuestion(maxTime: Double) -> Question {
        let den = Int.random(in: 3...8)
        let isAdd = Bool.random()
        let a: Int
        let b: Int
        if isAdd {
            a = Int.random(in: 1...(den - 1))
            b = Int.random(in: 1...(den - a))
        } else {
            a = Int.random(in: 2...den)
            b = Int.random(in: 1...(a - 1))
        }
        let op = isAdd ? "+" : "−"
        let correct = isAdd ? FractionValue(a + b, den) : FractionValue(a - b, den)
        let wrongSum = isAdd ? FractionValue(a + b, den * 2) : FractionValue(max(1, a - b), den + 1)
        let wrongOp = isAdd ? FractionValue(max(1, abs(a - b)), den) : FractionValue(a + b, den)
        let (opts, idx) = makeFractionOptions(correct: correct, traps: [
            wrongSum,
            wrongOp,
            FractionValue(max(1, (isAdd ? a + b : a - b) + 1), den),
            FractionValue(max(1, (isAdd ? a + b : a - b) - 1), den)
        ])
        let shape = randomFracShape()
        let sub = fracLocalized("frac_subtext_visual_calc", fallback: "Calculate the visual fraction result")
        return Question(
            text: sub,
            subtext: nil,
            options: opts,
            correctIndex: idx,
            maxTime: maxTime,
            fractionVisualPrompt: FractionVisualPrompt(
                layout: .operation(
                    left: FractionFigure(shape: shape, shaded: a, total: den, colorName: "blue", label: "\u{2066}\(a)/\(den)\u{2069}"),
                    op: op,
                    right: FractionFigure(shape: shape, shaded: b, total: den, colorName: "orange", label: "\u{2066}\(b)/\(den)\u{2069}")
                ),
                caption: "\u{2066}\(a)/\(den) \(op) \(b)/\(den) = ?\u{2069}"
            )
        )
    }

    private func makeEquivalentMultiSelectQuestion(maxTime: Double) -> Question {
        let targets: [FractionValue] = [
            FractionValue(1, 2), FractionValue(1, 3), FractionValue(2, 3),
            FractionValue(1, 4), FractionValue(3, 4), FractionValue(2, 5)
        ]
        let target = targets.randomElement() ?? FractionValue(1, 2)
        var equivs: [(Int, Int)] = []
        for k in 2...6 {
            let n = target.num * k
            let d = target.den * k
            if d <= 30 { equivs.append((n, d)) }
        }
        var nonEquivs: [(Int, Int)] = []
        for d in 3...15 {
            for n in 1..<d where FractionValue(n, d) != target {
                nonEquivs.append((n, d))
            }
        }
        let targetCount = min(Int.random(in: 1...3), equivs.count)
        var rawChosen: [(Int, Int)] = []
        var usedStrings: Set<String> = []
        for pair in equivs.shuffled() where rawChosen.count < targetCount {
            let s = "\u{2066}\(pair.0)/\(pair.1)\u{2069}"
            if !usedStrings.contains(s) {
                usedStrings.insert(s)
                rawChosen.append(pair)
            }
        }
        for pair in nonEquivs.shuffled() where rawChosen.count < 4 {
            let s = "\u{2066}\(pair.0)/\(pair.1)\u{2069}"
            if !usedStrings.contains(s) {
                usedStrings.insert(s)
                rawChosen.append(pair)
            }
        }
        rawChosen.shuffle()
        var correctIndices = Set<Int>()
        for (idx, p) in rawChosen.enumerated() where FractionValue(p.0, p.1) == target {
            correctIndices.insert(idx)
        }
        let sub = fracFormat("frac_subtext_multiselect_eq", fallback: "Select all equal to %@", target.isolatedString)
        return Question(
            text: target.isolatedString,
            subtext: sub,
            options: rawChosen.map { "\u{2066}\($0.0)/\($0.1)\u{2069}" },
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime + 4,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    // MARK: - Medium: Same-Denom, Visual Unlike-Denom, Numeric Simplify, Order

    private func makeSameDenArithmeticQuestion(maxTime: Double) -> Question {
        let den = Int.random(in: 4...12)
        let isAdd = Bool.random()
        let a: Int
        let b: Int
        if isAdd {
            a = Int.random(in: 1...den)
            b = Int.random(in: 1...den)
        } else {
            a = Int.random(in: 2...(den + 3))
            b = Int.random(in: 1...(a - 1))
        }
        let op = isAdd ? "+" : "−"
        let fA = FractionValue(a, den)
        let fB = FractionValue(b, den)
        let correct = isAdd ? (fA + fB) : (fA - fB)
        let naiveDen = FractionValue(isAdd ? (a + b) : max(1, a - b), den * 2)
        let wrongOp = isAdd ? FractionValue(max(1, abs(a - b)), den) : (fA + fB)
        let (opts, idx) = makeFractionOptions(correct: correct, traps: [
            naiveDen,
            wrongOp,
            FractionValue(correct.num + 1, correct.den),
            FractionValue(max(1, correct.num - 1), correct.den)
        ])
        return Question(
            text: "\u{2066}\(a)/\(den) \(op) \(b)/\(den) = ?\u{2069}",
            subtext: fracLocalized("frac_subtext_calculate", fallback: "Calculate and simplify"),
            options: opts,
            correctIndex: idx,
            maxTime: maxTime
        )
    }

    private func makeVisualUnlikeDenOpQuestion(maxTime: Double) -> Question {
        let pairs: [((Int, Int), (Int, Int))] = [
            ((1, 2), (1, 4)), ((1, 2), (1, 6)), ((1, 3), (1, 6)),
            ((2, 3), (1, 6)), ((1, 2), (1, 8)), ((1, 4), (1, 8)),
            ((3, 4), (1, 8)), ((1, 2), (3, 8)), ((1, 3), (1, 9)),
            ((1, 4), (1, 12)), ((1, 3), (1, 12)), ((1, 2), (1, 10)),
            ((2, 5), (1, 10)), ((3, 5), (1, 10))
        ]
        let (pA, pB) = pairs.randomElement() ?? ((1, 2), (1, 4))
        let fA = FractionValue(pA.0, pA.1)
        let fB = FractionValue(pB.0, pB.1)
        let canSub = fA > fB
        let isAdd = !canSub || Bool.random()
        let op = isAdd ? "+" : "−"
        let correct = isAdd ? (fA + fB) : (fA - fB)
        let naive = isAdd ? FractionValue(pA.0 + pB.0, pA.1 + pB.1) : FractionValue(max(1, abs(pA.0 - pB.0)), max(2, abs(pA.1 - pB.1)))
        let (opts, idx) = makeFractionOptions(correct: correct, traps: [
            naive,
            isAdd ? (fA - fB) : (fA + fB),
            FractionValue(correct.num + 1, correct.den),
            FractionValue(correct.num, max(2, correct.den + 1))
        ])
        let shape = randomFracShape()
        return Question(
            text: fracLocalized("frac_subtext_visual_calc", fallback: "Calculate the visual fraction result"),
            subtext: nil,
            options: opts,
            correctIndex: idx,
            maxTime: maxTime,
            fractionVisualPrompt: FractionVisualPrompt(
                layout: .operation(
                    left: FractionFigure(shape: shape, shaded: pA.0, total: pA.1, colorName: "teal", label: "\u{2066}\(pA.0)/\(pA.1)\u{2069}"),
                    op: op,
                    right: FractionFigure(shape: shape, shaded: pB.0, total: pB.1, colorName: "purple", label: "\u{2066}\(pB.0)/\(pB.1)\u{2069}")
                ),
                caption: "\u{2066}\(pA.0)/\(pA.1) \(op) \(pB.0)/\(pB.1) = ?\u{2069}"
            )
        )
    }

    private func makeNumericSimplifyQuestion(maxTime: Double) -> Question {
        let baseOptions: [(Int, Int)] = [
            (1, 2), (1, 3), (2, 3), (1, 4), (3, 4), (1, 5), (2, 5), (3, 5), (4, 5),
            (1, 6), (5, 6), (2, 7), (3, 7), (3, 8), (5, 8)
        ]
        let (p, q) = baseOptions.randomElement() ?? (3, 4)
        let k = Int.random(in: 2...7)
        let correct = FractionValue(p, q)
        let traps: [FractionValue] = [
            FractionValue(p + 1, q),
            FractionValue(max(1, p - 1), q),
            FractionValue(p, max(2, q - 1)),
            FractionValue(p, q + 1),
            FractionValue(q, p)
        ]
        let (opts, idx) = makeFractionOptions(correct: correct, traps: traps)
        return Question(
            text: "\u{2066}\(p * k)/\(q * k)\u{2069}",
            subtext: fracLocalized("frac_subtext_simplify", fallback: "Simplify to lowest terms"),
            options: opts,
            correctIndex: idx,
            maxTime: maxTime
        )
    }

    // MARK: - Hard / Ultimate / Godlike Arithmetic

    private func makeUnlikeDenArithmeticQuestion(maxTime: Double) -> Question {
        var b = Int.random(in: 2...9)
        var d = Int.random(in: 2...9)
        var attempts = 0
        while (b == d || FractionValue.lcm(b, d) > 36) && attempts < 40 {
            b = Int.random(in: 2...9)
            d = Int.random(in: 2...9)
            attempts += 1
        }
        let a = Int.random(in: 1..<b)
        let c = Int.random(in: 1..<d)
        var fA = FractionValue(a, b)
        var fB = FractionValue(c, d)
        let isAdd = Bool.random()
        if !isAdd && fA < fB { swap(&fA, &fB) }
        if !isAdd && fA == fB { return makeUnlikeDenArithmeticQuestion(maxTime: maxTime) }

        let op = isAdd ? "+" : "−"
        let correct = isAdd ? (fA + fB) : (fA - fB)
        let naive = isAdd ? FractionValue(fA.num + fB.num, fA.den + fB.den) : FractionValue(max(1, abs(fA.num - fB.num)), max(2, abs(fA.den - fB.den)))
        let wrongOp = isAdd ? (fA > fB ? fA - fB : fB - fA) : (fA + fB)
        let (opts, idx) = makeFractionOptions(correct: correct, traps: [
            naive,
            wrongOp,
            FractionValue(correct.num + 1, correct.den),
            FractionValue(max(1, correct.num - 1), correct.den),
            FractionValue(correct.den, max(1, correct.num))
        ])
        return Question(
            text: "\u{2066}\(fA.displayString) \(op) \(fB.displayString) = ?\u{2069}",
            subtext: fracLocalized("frac_subtext_calculate", fallback: "Calculate and simplify"),
            options: opts,
            correctIndex: idx,
            maxTime: maxTime
        )
    }

    private func makeMultiplyFractionsQuestion(maxTime: Double) -> Question {
        let b = Int.random(in: 2...9)
        let d = Int.random(in: 2...9)
        let a = Int.random(in: 1...min(b + 2, 9))
        let c = Int.random(in: 1...min(d + 2, 9))
        let fA = FractionValue(a, b)
        let fB = FractionValue(c, d)
        let correct = fA * fB
        guard correct.den <= 24 else { return makeMultiplyFractionsQuestion(maxTime: maxTime) }

        let (opts, idx) = makeFractionOptions(correct: correct, traps: [
            fA / fB,
            fA + fB,
            FractionValue(correct.den, max(1, correct.num)),
            FractionValue(correct.num + 1, correct.den),
            FractionValue(max(1, correct.num), correct.den + 1)
        ])
        return Question(
            text: "\u{2066}\(fA.displayString) × \(fB.displayString) = ?\u{2069}",
            subtext: fracLocalized("frac_subtext_calculate", fallback: "Calculate and simplify"),
            options: opts,
            correctIndex: idx,
            maxTime: maxTime
        )
    }

    private func makeDivideFractionsQuestion(maxTime: Double) -> Question {
        let b = Int.random(in: 2...9)
        let d = Int.random(in: 2...9)
        let a = Int.random(in: 1...min(b + 1, 8))
        let c = Int.random(in: 1...min(d + 1, 8))
        let fA = FractionValue(a, b)
        let fB = FractionValue(c, d)
        let correct = fA / fB
        guard correct.den <= 24 && correct.num <= 30 else { return makeDivideFractionsQuestion(maxTime: maxTime) }

        let (opts, idx) = makeFractionOptions(correct: correct, traps: [
            fA * fB, // Forgot to invert
            fB / fA, // Inverted the wrong fraction
            FractionValue(correct.den, max(1, correct.num)),
            FractionValue(correct.num + 1, correct.den)
        ])
        return Question(
            text: "\u{2066}\(fA.displayString) ÷ \(fB.displayString) = ?\u{2069}",
            subtext: fracLocalized("frac_subtext_calculate", fallback: "Calculate and simplify"),
            options: opts,
            correctIndex: idx,
            maxTime: maxTime
        )
    }

    private func makeMissingOperandQuestion(hard: Bool, maxTime: Double) -> Question {
        let den = Int.random(in: 2...8)
        let fA = FractionValue(Int.random(in: 1..<den), den)
        let fX = FractionValue(Int.random(in: 1...5), Int.random(in: 2...6))

        let text: String
        let traps: [FractionValue]
        if hard {
            if Bool.random() {
                let res = fX / fA
                guard res.den <= 20 && res.num <= 24 else { return makeMissingOperandQuestion(hard: true, maxTime: maxTime) }
                text = "\u{2066}? ÷ \(fA.displayString) = \(res.displayString)\u{2069}"
                traps = [res / fA, fA / res, res + fA]
            } else {
                let res = fA / fX
                guard res.den <= 20 && res.num <= 24 else { return makeMissingOperandQuestion(hard: true, maxTime: maxTime) }
                text = "\u{2066}\(fA.displayString) ÷ ? = \(res.displayString)\u{2069}"
                traps = [fA * res, res / fA, FractionValue(fX.den, fX.num)]
            }
        } else {
            if Bool.random() {
                let res = fA + fX
                guard res.den <= 20 else { return makeMissingOperandQuestion(hard: false, maxTime: maxTime) }
                text = "\u{2066}\(fA.displayString) + ? = \(res.displayString)\u{2069}"
                traps = [res + fA, fA, FractionValue(fX.num + 1, fX.den)]
            } else {
                let res = fX * fA
                guard res.den <= 20 else { return makeMissingOperandQuestion(hard: false, maxTime: maxTime) }
                text = "\u{2066}? × \(fA.displayString) = \(res.displayString)\u{2069}"
                traps = [res * fA, fA / res, FractionValue(fX.den, fX.num)]
            }
        }

        let (opts, idx) = makeFractionOptions(correct: fX, traps: traps)
        return Question(
            text: text,
            subtext: fracLocalized("frac_subtext_missing", fallback: "Find the missing fraction"),
            options: opts,
            correctIndex: idx,
            maxTime: maxTime
        )
    }

    private func makeCompoundFractionQuestion(maxTime: Double) -> Question {
        let smallPool: [FractionValue] = [
            FractionValue(1, 2), FractionValue(1, 3), FractionValue(2, 3),
            FractionValue(1, 4), FractionValue(3, 4), FractionValue(1, 5),
            FractionValue(2, 5), FractionValue(3, 5), FractionValue(1, 6), FractionValue(5, 6)
        ]

        for _ in 0..<80 {
            let a = smallPool.randomElement()!
            let b = smallPool.randomElement()!
            let c = smallPool.randomElement()!
            let pattern = Int.random(in: 0..<4)

            switch pattern {
            case 0: // (a + b) × c
                let res = (a + b) * c
                if res.num > 0 && res.den <= 24 && res.num <= 30 {
                    let (opts, idx) = makeFractionOptions(correct: res, traps: [a + b * c, (a + b) / c, res + c])
                    return Question(
                        text: "\u{2066}(\(a.displayString) + \(b.displayString)) × \(c.displayString)\u{2069}",
                        subtext: fracLocalized("frac_subtext_calculate", fallback: "Calculate and simplify"),
                        options: opts,
                        correctIndex: idx,
                        maxTime: maxTime
                    )
                }
            case 1: // (a − b) × c
                guard a > b else { continue }
                let res = (a - b) * c
                if res.num > 0 && res.den <= 24 && res.num <= 30 {
                    let (opts, idx) = makeFractionOptions(correct: res, traps: [(a + b) * c, (a - b) / c, a - b * c])
                    return Question(
                        text: "\u{2066}(\(a.displayString) − \(b.displayString)) × \(c.displayString)\u{2069}",
                        subtext: fracLocalized("frac_subtext_calculate", fallback: "Calculate and simplify"),
                        options: opts,
                        correctIndex: idx,
                        maxTime: maxTime
                    )
                }
            case 2: // a + b × c (precedence!)
                let res = a + b * c
                if res.num > 0 && res.den <= 24 && res.num <= 30 {
                    let (opts, idx) = makeFractionOptions(correct: res, traps: [(a + b) * c, a + b / c, res + FractionValue(1, 6)])
                    return Question(
                        text: "\u{2066}\(a.displayString) + \(b.displayString) × \(c.displayString)\u{2069}",
                        subtext: fracLocalized("frac_subtext_calculate", fallback: "Calculate and simplify"),
                        options: opts,
                        correctIndex: idx,
                        maxTime: maxTime
                    )
                }
            default: // (a + b) ÷ c
                let res = (a + b) / c
                if res.num > 0 && res.den <= 24 && res.num <= 30 {
                    let (opts, idx) = makeFractionOptions(correct: res, traps: [(a + b) * c, a + b / c, FractionValue(res.den, max(1, res.num))])
                    return Question(
                        text: "\u{2066}(\(a.displayString) + \(b.displayString)) ÷ \(c.displayString)\u{2069}",
                        subtext: fracLocalized("frac_subtext_calculate", fallback: "Calculate and simplify"),
                        options: opts,
                        correctIndex: idx,
                        maxTime: maxTime
                    )
                }
            }
        }
        return makeUnlikeDenArithmeticQuestion(maxTime: maxTime)
    }

    // MARK: - Tap-to-Order & Multi-Select Helpers

    private func makeOrderFractionsQuestion(tight: Bool, maxTime: Double) -> Question {
        let pool: [FractionValue] = tight
            ? [
                FractionValue(1, 3), FractionValue(2, 5), FractionValue(3, 7), FractionValue(1, 2),
                FractionValue(4, 7), FractionValue(3, 5), FractionValue(5, 8), FractionValue(2, 3),
                FractionValue(5, 7), FractionValue(3, 4), FractionValue(7, 9), FractionValue(5, 6)
            ]
            : [
                FractionValue(1, 6), FractionValue(1, 4), FractionValue(1, 3), FractionValue(1, 2),
                FractionValue(2, 3), FractionValue(3, 4), FractionValue(5, 6), FractionValue(7, 8)
            ]

        var chosen: [FractionValue] = []
        var used: Set<FractionValue> = []
        for f in pool.shuffled() where chosen.count < 4 {
            if !used.contains(f) {
                used.insert(f)
                chosen.append(f)
            }
        }
        let ascending = Bool.random()
        let correctOrder = chosen.indices.sorted { i, j in
            ascending ? (chosen[i] < chosen[j]) : (chosen[i] > chosen[j])
        }
        let prompt = ascending
            ? fracLocalized("frac_subtext_order_asc", fallback: "Order fractions: Smallest → Largest")
            : fracLocalized("frac_subtext_order_desc", fallback: "Order fractions: Largest → Smallest")
        return Question(
            text: prompt,
            subtext: prompt,
            options: chosen.map(\.isolatedString),
            correctIndex: correctOrder.first ?? 0,
            maxTime: maxTime + 4,
            interactionMode: .tapToOrder(correctOrder: correctOrder)
        )
    }

    private func makeCompareMultiSelectQuestion(maxTime: Double) -> Question {
        let threshold = [FractionValue(1, 2), FractionValue(2, 3), FractionValue(1, 3)].randomElement()!
        var bigger: [FractionValue] = []
        var smaller: [FractionValue] = []
        var seen: Set<FractionValue> = []
        for d in 3...12 {
            for n in 1..<d {
                let f = FractionValue(n, d)
                guard !seen.contains(f), f != threshold else { continue }
                seen.insert(f)
                if f > threshold { bigger.append(f) } else { smaller.append(f) }
            }
        }
        let targetCount = Int.random(in: 1...3)
        var chosen = Array(bigger.shuffled().prefix(targetCount)) + Array(smaller.shuffled().prefix(4 - targetCount))
        chosen.shuffle()
        var correctIndices = Set<Int>()
        for (idx, f) in chosen.enumerated() where f > threshold {
            correctIndices.insert(idx)
        }
        let prompt = fracFormat("frac_subtext_multiselect_gt", fallback: "Select all greater than %@", threshold.isolatedString)
        return Question(
            text: "> \(threshold.isolatedString)",
            subtext: prompt,
            options: chosen.map(\.isolatedString),
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime + 3,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    private func makeBetweenMultiSelectQuestion(maxTime: Double) -> Question {
        let low = FractionValue(1, 2)
        let high = FractionValue(3, 4)
        var inside: [FractionValue] = []
        var outside: [FractionValue] = []
        var seen: Set<FractionValue> = []
        for d in 3...12 {
            for n in 1..<d {
                let f = FractionValue(n, d)
                guard !seen.contains(f), f != low, f != high else { continue }
                seen.insert(f)
                if f > low && f < high { inside.append(f) } else { outside.append(f) }
            }
        }
        let targetCount = min(Int.random(in: 1...3), inside.count)
        var chosen = Array(inside.shuffled().prefix(targetCount)) + Array(outside.shuffled().prefix(4 - targetCount))
        chosen.shuffle()
        var correctIndices = Set<Int>()
        for (idx, f) in chosen.enumerated() where f > low && f < high {
            correctIndices.insert(idx)
        }
        let prompt = fracFormat("frac_subtext_multiselect_between", fallback: "Select all between %@ and %@", low.isolatedString, high.isolatedString)
        return Question(
            text: "\u{2066}1/2 … 3/4\u{2069}",
            subtext: prompt,
            options: chosen.map(\.isolatedString),
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime + 4,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    private func makeExpressionMultiSelectQuestion(maxTime: Double) -> Question {
        let exprBank: [(String, FractionValue)] = [
            ("1/4 + 1/4", FractionValue(1, 2)),
            ("3/4 − 1/4", FractionValue(1, 2)),
            ("2/3 × 3/4", FractionValue(1, 2)),
            ("1/6 + 1/3", FractionValue(1, 2)),
            ("1/4 ÷ 1/2", FractionValue(1, 2)),
            ("5/6 − 1/3", FractionValue(1, 2)),
            ("1/3 + 1/3", FractionValue(2, 3)),
            ("1 − 1/3", FractionValue(2, 3)),
            ("1/2 ÷ 3/4", FractionValue(2, 3)),
            ("4/5 × 5/6", FractionValue(2, 3)),
            ("1/2 + 1/4", FractionValue(3, 4)),
            ("1 − 1/4", FractionValue(3, 4)),
            ("3/5 × 5/4", FractionValue(3, 4)),
            ("3/8 ÷ 1/2", FractionValue(3, 4)),
            ("1/2 + 1/3", FractionValue(5, 6)),
            ("1/4 + 1/3", FractionValue(7, 12)),
            ("2/3 × 1/2", FractionValue(1, 3)),
            ("1 − 1/2", FractionValue(1, 2)),
            ("5/8 − 1/8", FractionValue(1, 2)),
            ("2/5 + 1/5", FractionValue(3, 5))
        ]
        let target = [FractionValue(1, 2), FractionValue(2, 3), FractionValue(3, 4)].randomElement()!
        let matches = exprBank.filter { $0.1 == target }.shuffled()
        let nonMatches = exprBank.filter { $0.1 != target }.shuffled()
        let count = min(Int.random(in: 1...3), matches.count)
        var chosen = Array(matches.prefix(count)) + Array(nonMatches.prefix(4 - count))
        chosen.shuffle()
        var correctIndices = Set<Int>()
        for (idx, e) in chosen.enumerated() where e.1 == target {
            correctIndices.insert(idx)
        }
        let prompt = fracFormat("frac_subtext_multiselect_eq", fallback: "Select all equal to %@", target.isolatedString)
        return Question(
            text: target.isolatedString,
            subtext: prompt,
            options: chosen.map { "\u{2066}\($0.0)\u{2069}" },
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime + 5,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
