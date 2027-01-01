import Foundation

// MARK: - Logic Gates & Boolean Algebra Models

enum LogicGateType: String, CaseIterable, Equatable {
    case and
    case or
    case xor
    case not
    case nand
    case nor
    case xnor

    var label: String {
        rawValue.uppercased()
    }

    var isUnary: Bool {
        self == .not
    }

    var hasInversionBubble: Bool {
        switch self {
        case .not, .nand, .nor, .xnor:
            return true
        case .and, .or, .xor:
            return false
        }
    }

    func evaluate(_ a: Bool, _ b: Bool = false) -> Bool {
        switch self {
        case .and:  return a && b
        case .or:   return a || b
        case .xor:  return a != b
        case .not:  return !a
        case .nand: return !(a && b)
        case .nor:  return !(a || b)
        case .xnor: return a == b
        }
    }

    static let binaryGates: [LogicGateType] = [.and, .or, .xor, .nand, .nor, .xnor]
}

enum LogicSignal: Equatable {
    case low
    case high
    case unknown
    case variable(String)

    var displayText: String {
        switch self {
        case .low: return "0"
        case .high: return "1"
        case .unknown: return "?"
        case .variable(let name): return name
        }
    }

    var signatureToken: String {
        switch self {
        case .low: return "0"
        case .high: return "1"
        case .unknown: return "Q"
        case .variable(let name): return "V\(name)"
        }
    }

    var boolValue: Bool? {
        switch self {
        case .low: return false
        case .high: return true
        case .unknown, .variable: return nil
        }
    }

    static func fromBool(_ value: Bool) -> LogicSignal {
        value ? .high : .low
    }
}

struct LogicTruthRow: Equatable {
    let inputs: [Bool]
    let output: Bool
    let hideOutput: Bool

    var signatureToken: String {
        let ins = inputs.map { $0 ? "1" : "0" }.joined()
        return "\(ins)=\(output ? "1" : "0")\(hideOutput ? "H" : "")"
    }
}

enum LogicCircuitLayout: Equatable {
    case unaryAfterBinary(first: LogicGateType, second: LogicGateType, inA: LogicSignal, inB: LogicSignal, output: LogicSignal)
    case binaryCascadeTop(first: LogicGateType, second: LogicGateType, inA: LogicSignal, inB: LogicSignal, inC: LogicSignal, output: LogicSignal)
    case binaryCascadeBottom(first: LogicGateType, second: LogicGateType, inA: LogicSignal, inB: LogicSignal, inC: LogicSignal, output: LogicSignal)
    case twoStageTree(top: LogicGateType, bottom: LogicGateType, finalGate: LogicGateType, inA: LogicSignal, inB: LogicSignal, inC: LogicSignal, inD: LogicSignal, output: LogicSignal)
    case sharedTwoInputCascade(first: LogicGateType, second: LogicGateType, useSecondFromA: Bool, inA: LogicSignal, inB: LogicSignal, output: LogicSignal)

    func evaluate(a: Bool, b: Bool, c: Bool = false, d: Bool = false) -> Bool {
        switch self {
        case .unaryAfterBinary(let first, let second, _, _, _):
            return second.evaluate(first.evaluate(a, b))
        case .binaryCascadeTop(let first, let second, _, _, _, _):
            return second.evaluate(first.evaluate(a, b), c)
        case .binaryCascadeBottom(let first, let second, _, _, _, _):
            return second.evaluate(a, first.evaluate(b, c))
        case .twoStageTree(let top, let bottom, let finalGate, _, _, _, _, _):
            return finalGate.evaluate(top.evaluate(a, b), bottom.evaluate(c, d))
        case .sharedTwoInputCascade(let first, let second, let useSecondFromA, _, _, _):
            let mid = first.evaluate(a, b)
            return second.evaluate(mid, useSecondFromA ? a : b)
        }
    }

    var signatureToken: String {
        switch self {
        case .unaryAfterBinary(let f, let s, let a, let b, let out):
            return "UAB_\(f.rawValue)_\(s.rawValue)_\(a.signatureToken)\(b.signatureToken)_\(out.signatureToken)"
        case .binaryCascadeTop(let f, let s, let a, let b, let c, let out):
            return "BCT_\(f.rawValue)_\(s.rawValue)_\(a.signatureToken)\(b.signatureToken)\(c.signatureToken)_\(out.signatureToken)"
        case .binaryCascadeBottom(let f, let s, let a, let b, let c, let out):
            return "BCB_\(f.rawValue)_\(s.rawValue)_\(a.signatureToken)\(b.signatureToken)\(c.signatureToken)_\(out.signatureToken)"
        case .twoStageTree(let t, let b, let fin, let inA, let inB, let inC, let inD, let out):
            return "TST_\(t.rawValue)_\(b.rawValue)_\(fin.rawValue)_\(inA.signatureToken)\(inB.signatureToken)\(inC.signatureToken)\(inD.signatureToken)_\(out.signatureToken)"
        case .sharedTwoInputCascade(let f, let s, let useA, let a, let b, let out):
            return "STC_\(f.rawValue)_\(s.rawValue)_\(useA ? "A" : "B")_\(a.signatureToken)\(b.signatureToken)_\(out.signatureToken)"
        }
    }
}

enum LogicGatePrompt: Equatable {
    case singleGate(gate: LogicGateType, inputs: [LogicSignal], output: LogicSignal, showGateLabel: Bool, isMysteryGate: Bool)
    case circuit(layout: LogicCircuitLayout, showGateLabels: Bool)
    case truthTable(title: String, inputHeaders: [String], rows: [LogicTruthRow])
    case expressionCard(expression: String)

    var signature: String {
        switch self {
        case .singleGate(let gate, let inputs, let output, let showLabel, let isMystery):
            let ins = inputs.map(\.signatureToken).joined()
            return "SG_\(gate.rawValue)_\(ins)_\(output.signatureToken)_\(showLabel ? 1 : 0)_\(isMystery ? 1 : 0)"
        case .circuit(let layout, let showLabels):
            return "CIR_\(layout.signatureToken)_\(showLabels ? 1 : 0)"
        case .truthTable(let title, let headers, let rows):
            let rowSig = rows.map(\.signatureToken).joined(separator: "_")
            return "TT_\(title)_\(headers.joined())_\(rowSig)"
        case .expressionCard(let expression):
            return "EXP_\(expression)"
        }
    }
}

// MARK: - Truth-Table Boolean Expression Verifier

private indirect enum LogicBoolExpr {
    case varA
    case varB
    case varC
    case const(Bool)
    case not(LogicBoolExpr)
    case bin(LogicGateType, LogicBoolExpr, LogicBoolExpr)

    func eval(a: Bool, b: Bool, c: Bool) -> Bool {
        switch self {
        case .varA: return a
        case .varB: return b
        case .varC: return c
        case .const(let v): return v
        case .not(let inner): return !inner.eval(a: a, b: b, c: c)
        case .bin(let gate, let lhs, let rhs):
            return gate.evaluate(lhs.eval(a: a, b: b, c: c), rhs.eval(a: a, b: b, c: c))
        }
    }

    func truthMask3() -> UInt8 {
        var mask: UInt8 = 0
        for idx in 0..<8 {
            let a = (idx & 4) != 0
            let b = (idx & 2) != 0
            let c = (idx & 1) != 0
            if eval(a: a, b: b, c: c) {
                mask |= (1 << idx)
            }
        }
        return mask
    }
}

private struct LogicAlgebraRule {
    let promptText: String
    let answerLabel: String
    let answerExpr: LogicBoolExpr
    let distractorPool: [(label: String, expr: LogicBoolExpr)]
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func logicLocalized(_ key: String, fallback: String) -> String {
        let value = NSLocalizedString(key, comment: "")
        return value != key ? value : fallback
    }

    private func logicMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 12
        case .easy: return 14
        case .medium: return 16
        case .hard: return 18
        case .ultimate: return 20
        case .godlike: return 22
        }
    }

    func generateLogicGatesQuestion(level: GameLevel, questionIndex: Int = 0) -> Question {
        let maxTime = logicMaxTime(for: level)
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            if roll < 45 {
                return makeSingleGateEvalQuestion(gates: [.and, .or, .not], maxTime: maxTime)
            } else if roll < 65 {
                return makeIdentifyGateSymbolQuestion(targetGates: [.and, .or, .not], optionPool: [.and, .or, .not, .xor], maxTime: maxTime)
            } else {
                return makeTruthTableMissingCellQuestion(gates: [.and, .or, .not], maxTime: maxTime)
            }

        case .easy:
            if roll < 45 {
                return makeSingleGateEvalQuestion(gates: [.xor, .nand, .nor, .xor, .nand, .nor, .and, .or, .not], maxTime: maxTime)
            } else if roll < 70 {
                return makeIdentifyGateSymbolQuestion(targetGates: [.and, .or, .xor, .not, .nand, .nor], optionPool: [.and, .or, .xor, .not, .nand, .nor], maxTime: maxTime)
            } else {
                return makeTruthTableIdentifyGateQuestion(targetGates: [.and, .or, .xor, .nand, .nor], pool: LogicGateType.binaryGates, maxTime: maxTime)
            }

        case .medium:
            if roll < 42 {
                return makeTwoGateCircuitEvalQuestion(
                    firstPool: [.and, .or, .xor],
                    secondBinaryPool: [.and, .or, .xor],
                    includeUnaryAfterBinary: true,
                    maxTime: maxTime
                )
            } else if roll < 64 {
                if Bool.random() {
                    return makeTruthTableIdentifyGateQuestion(targetGates: LogicGateType.binaryGates, pool: LogicGateType.binaryGates, maxTime: maxTime)
                } else {
                    return makeTruthTableMissingCellQuestion(gates: [.xor, .nand, .nor, .xnor], maxTime: maxTime)
                }
            } else {
                return makeCircuitToExpressionQuestion(maxTime: maxTime)
            }

        case .hard:
            if roll < 38 {
                return makeTwoGateCircuitEvalQuestion(
                    firstPool: [.nand, .nor, .xor, .xnor, .and, .or],
                    secondBinaryPool: [.nand, .nor, .xor, .xnor, .and, .or],
                    includeUnaryAfterBinary: true,
                    maxTime: maxTime
                )
            } else if roll < 68 {
                return makeSingleGateMissingInputQuestion(gates: [.and, .or, .xor, .nand, .nor, .xnor, .not], maxTime: maxTime)
            } else {
                return makeBooleanLawQuestion(rules: Self.hardBooleanRules, subtextKey: "logic_subtext_boolean_law", subtextFallback: "Simplify the Boolean expression:", maxTime: maxTime)
            }

        case .ultimate:
            if roll < 38 {
                return makeThreeGateTreeEvalQuestion(
                    gatePool: [.and, .or, .xor, .nand, .nor],
                    maxTime: maxTime
                )
            } else if roll < 70 {
                return makeBooleanLawQuestion(rules: Self.ultimateEquivalenceRules, subtextKey: "logic_subtext_equivalent_expr", subtextFallback: "Which expression is logically equivalent?", maxTime: maxTime)
            } else {
                return makeTwoGateMissingInputQuestion(maxTime: maxTime)
            }

        case .godlike:
            if roll < 34 {
                return makeThreeGateTreeEvalQuestion(
                    gatePool: [.nand, .nor, .xor, .xnor, .and, .or],
                    maxTime: maxTime
                )
            } else if roll < 68 {
                return makeBooleanLawQuestion(rules: Self.godlikeSimplificationRules, subtextKey: "logic_subtext_boolean_law", subtextFallback: "Simplify the Boolean expression:", maxTime: maxTime)
            } else {
                return makeMultiSelectCircuitQuestion(maxTime: maxTime)
            }
        }
    }

    // MARK: - Generators by Question Type

    private func makeSingleGateEvalQuestion(gates: [LogicGateType], maxTime: Double) -> Question {
        let gate = gates.randomElement() ?? .and
        let a = Bool.random()
        let b = Bool.random()
        let inputs: [LogicSignal] = gate.isUnary ? [.fromBool(a)] : [.fromBool(a), .fromBool(b)]
        let result = gate.isUnary ? gate.evaluate(a) : gate.evaluate(a, b)
        let options = ["0", "1"]
        let correctIndex = result ? 1 : 0
        let fallbackText = gate.isUnary
            ? "\(gate.label) \(a ? 1 : 0) = ?"
            : "\(a ? 1 : 0) \(gate.label) \(b ? 1 : 0) = ?"

        return Question(
            text: fallbackText,
            subtext: logicLocalized("logic_subtext_eval_output", fallback: "What is the output?"),
            options: options,
            correctIndex: correctIndex,
            maxTime: maxTime,
            logicGatePrompt: .singleGate(
                gate: gate,
                inputs: inputs,
                output: .unknown,
                showGateLabel: true,
                isMysteryGate: false
            )
        )
    }

    private func makeIdentifyGateSymbolQuestion(targetGates: [LogicGateType], optionPool: [LogicGateType], maxTime: Double) -> Question {
        let target = targetGates.randomElement() ?? .and
        let distractors = optionPool.filter { $0 != target }.shuffled().prefix(3)
        var chosen = [target] + Array(distractors)
        chosen.shuffle()
        let options = chosen.map(\.label)
        let correctIndex = chosen.firstIndex(of: target) ?? 0
        let inputs: [LogicSignal] = target.isUnary ? [.variable("A")] : [.variable("A"), .variable("B")]

        return Question(
            text: logicLocalized("logic_subtext_identify_gate", fallback: "Which logic gate is shown?"),
            subtext: logicLocalized("logic_subtext_identify_gate", fallback: "Which logic gate is shown?"),
            options: options,
            correctIndex: correctIndex,
            maxTime: maxTime,
            logicGatePrompt: .singleGate(
                gate: target,
                inputs: inputs,
                output: .variable("Q"),
                showGateLabel: false,
                isMysteryGate: false
            )
        )
    }

    private func makeTruthTableMissingCellQuestion(gates: [LogicGateType], maxTime: Double) -> Question {
        let gate = gates.randomElement() ?? .and
        let rows: [LogicTruthRow]
        let headers: [String]
        let targetOutput: Bool

        if gate.isUnary {
            headers = ["A"]
            let hideIdx = Int.random(in: 0..<2)
            rows = [false, true].enumerated().map { idx, a in
                LogicTruthRow(inputs: [a], output: gate.evaluate(a), hideOutput: idx == hideIdx)
            }
            targetOutput = rows[hideIdx].output
        } else {
            headers = ["A", "B"]
            let pairs: [(Bool, Bool)] = [(false, false), (false, true), (true, false), (true, true)]
            let hideIdx = Int.random(in: 0..<4)
            rows = pairs.enumerated().map { idx, pair in
                LogicTruthRow(inputs: [pair.0, pair.1], output: gate.evaluate(pair.0, pair.1), hideOutput: idx == hideIdx)
            }
            targetOutput = rows[hideIdx].output
        }

        return Question(
            text: "\(gate.label) — ?",
            subtext: logicLocalized("logic_subtext_truth_table_cell", fallback: "What is the missing value (?)?"),
            options: ["0", "1"],
            correctIndex: targetOutput ? 1 : 0,
            maxTime: maxTime,
            logicGatePrompt: .truthTable(title: gate.label, inputHeaders: headers, rows: rows)
        )
    }

    private func makeTruthTableIdentifyGateQuestion(targetGates: [LogicGateType], pool: [LogicGateType], maxTime: Double) -> Question {
        let target = targetGates.randomElement() ?? .xor
        let pairs: [(Bool, Bool)] = [(false, false), (false, true), (true, false), (true, true)]
        let rows = pairs.map { pair in
            LogicTruthRow(inputs: [pair.0, pair.1], output: target.evaluate(pair.0, pair.1), hideOutput: false)
        }
        let distractors = pool.filter { $0 != target }.shuffled().prefix(3)
        var chosen = [target] + Array(distractors)
        chosen.shuffle()

        return Question(
            text: logicLocalized("logic_subtext_truth_table_gate", fallback: "Which gate matches this truth table?"),
            subtext: logicLocalized("logic_subtext_truth_table_gate", fallback: "Which gate matches this truth table?"),
            options: chosen.map(\.label),
            correctIndex: chosen.firstIndex(of: target) ?? 0,
            maxTime: maxTime,
            logicGatePrompt: .truthTable(title: "?", inputHeaders: ["A", "B"], rows: rows)
        )
    }

    private func makeTwoGateCircuitEvalQuestion(
        firstPool: [LogicGateType],
        secondBinaryPool: [LogicGateType],
        includeUnaryAfterBinary: Bool,
        maxTime: Double
    ) -> Question {
        let mode = includeUnaryAfterBinary ? Int.random(in: 0..<3) : Int.random(in: 1..<3)
        let first = firstPool.randomElement() ?? .and
        let a = Bool.random()
        let b = Bool.random()
        let c = Bool.random()
        let layout: LogicCircuitLayout
        let result: Bool
        let fallbackText: String

        if mode == 0 {
            layout = .unaryAfterBinary(first: first, second: .not, inA: .fromBool(a), inB: .fromBool(b), output: .unknown)
            result = layout.evaluate(a: a, b: b)
            fallbackText = "NOT (\(a ? 1 : 0) \(first.label) \(b ? 1 : 0)) = ?"
        } else if mode == 1 {
            let second = secondBinaryPool.randomElement() ?? .or
            layout = .binaryCascadeTop(first: first, second: second, inA: .fromBool(a), inB: .fromBool(b), inC: .fromBool(c), output: .unknown)
            result = layout.evaluate(a: a, b: b, c: c)
            fallbackText = "(\(a ? 1 : 0) \(first.label) \(b ? 1 : 0)) \(second.label) \(c ? 1 : 0) = ?"
        } else {
            let second = secondBinaryPool.randomElement() ?? .and
            layout = .binaryCascadeBottom(first: first, second: second, inA: .fromBool(a), inB: .fromBool(b), inC: .fromBool(c), output: .unknown)
            result = layout.evaluate(a: a, b: b, c: c)
            fallbackText = "\(a ? 1 : 0) \(second.label) (\(b ? 1 : 0) \(first.label) \(c ? 1 : 0)) = ?"
        }

        return Question(
            text: fallbackText,
            subtext: logicLocalized("logic_subtext_circuit_output", fallback: "Evaluate the circuit output:"),
            options: ["0", "1"],
            correctIndex: result ? 1 : 0,
            maxTime: maxTime,
            logicGatePrompt: .circuit(layout: layout, showGateLabels: true)
        )
    }

    private func makeCircuitToExpressionQuestion(maxTime: Double) -> Question {
        let binaryPool: [LogicGateType] = [.and, .or, .xor, .nand, .nor]
        let style = Int.random(in: 0..<3)

        let first = binaryPool.randomElement() ?? .and
        let second = binaryPool.filter { $0 != first }.randomElement() ?? .or

        let layout: LogicCircuitLayout
        let correctLabel: String
        let correctExpr: LogicBoolExpr
        var candidateDistractors: [(String, LogicBoolExpr)] = []

        if style == 0 {
            layout = .unaryAfterBinary(first: first, second: .not, inA: .variable("A"), inB: .variable("B"), output: .variable("Q"))
            correctLabel = "NOT (A \(first.label) B)"
            correctExpr = .not(.bin(first, .varA, .varB))
            for alt in binaryPool {
                candidateDistractors.append(("NOT (A \(alt.label) B)", .not(.bin(alt, .varA, .varB))))
                candidateDistractors.append(("A \(alt.label) B", .bin(alt, .varA, .varB)))
            }
            candidateDistractors.append(("(NOT A) \(first.label) B", .bin(first, .not(.varA), .varB)))
            candidateDistractors.append(("A \(first.label) (NOT B)", .bin(first, .varA, .not(.varB))))
        } else if style == 1 {
            layout = .binaryCascadeTop(first: first, second: second, inA: .variable("A"), inB: .variable("B"), inC: .variable("C"), output: .variable("Q"))
            correctLabel = "(A \(first.label) B) \(second.label) C"
            correctExpr = .bin(second, .bin(first, .varA, .varB), .varC)
            candidateDistractors.append(("A \(first.label) (B \(second.label) C)", .bin(first, .varA, .bin(second, .varB, .varC))))
            candidateDistractors.append(("(A \(second.label) B) \(first.label) C", .bin(first, .bin(second, .varA, .varB), .varC)))
            candidateDistractors.append(("A \(second.label) (B \(first.label) C)", .bin(second, .varA, .bin(first, .varB, .varC))))
            for alt in binaryPool {
                candidateDistractors.append(("(A \(alt.label) B) \(second.label) C", .bin(second, .bin(alt, .varA, .varB), .varC)))
                candidateDistractors.append(("(A \(first.label) B) \(alt.label) C", .bin(alt, .bin(first, .varA, .varB), .varC)))
            }
        } else {
            layout = .binaryCascadeBottom(first: first, second: second, inA: .variable("A"), inB: .variable("B"), inC: .variable("C"), output: .variable("Q"))
            correctLabel = "A \(second.label) (B \(first.label) C)"
            correctExpr = .bin(second, .varA, .bin(first, .varB, .varC))
            candidateDistractors.append(("(A \(second.label) B) \(first.label) C", .bin(first, .bin(second, .varA, .varB), .varC)))
            candidateDistractors.append(("A \(first.label) (B \(second.label) C)", .bin(first, .varA, .bin(second, .varB, .varC))))
            candidateDistractors.append(("(A \(first.label) B) \(second.label) C", .bin(second, .bin(first, .varA, .varB), .varC)))
            for alt in binaryPool {
                candidateDistractors.append(("A \(alt.label) (B \(first.label) C)", .bin(alt, .varA, .bin(first, .varB, .varC))))
                candidateDistractors.append(("A \(second.label) (B \(alt.label) C)", .bin(second, .varA, .bin(alt, .varB, .varC))))
            }
        }

        let targetMask = correctExpr.truthMask3()
        var usedMasks: Set<UInt8> = [targetMask]
        var usedLabels: Set<String> = [correctLabel]
        var distractors: [String] = []

        for item in candidateDistractors.shuffled() {
            let mask = item.1.truthMask3()
            if !usedMasks.contains(mask) && !usedLabels.contains(item.0) {
                usedMasks.insert(mask)
                usedLabels.insert(item.0)
                distractors.append(item.0)
                if distractors.count == 3 { break }
            }
        }

        var options = [correctLabel] + distractors
        options.shuffle()
        let correctIndex = options.firstIndex(of: correctLabel) ?? 0

        return Question(
            text: logicLocalized("logic_subtext_circuit_expr", fallback: "Which expression matches this circuit?"),
            subtext: logicLocalized("logic_subtext_circuit_expr", fallback: "Which expression matches this circuit?"),
            options: options,
            correctIndex: correctIndex,
            maxTime: maxTime,
            logicGatePrompt: .circuit(layout: layout, showGateLabels: true)
        )
    }

    private func makeSingleGateMissingInputQuestion(gates: [LogicGateType], maxTime: Double) -> Question {
        for _ in 0..<60 {
            let gate = gates.randomElement() ?? .and
            if gate.isUnary {
                let unknownVal = Bool.random()
                let out = gate.evaluate(unknownVal)
                let altOut = gate.evaluate(!unknownVal)
                if out != altOut {
                    return Question(
                        text: "\(gate.label) ? = \(out ? 1 : 0)",
                        subtext: logicLocalized("logic_subtext_missing_input", fallback: "Find the missing input (?):"),
                        options: ["0", "1"],
                        correctIndex: unknownVal ? 1 : 0,
                        maxTime: maxTime,
                        logicGatePrompt: .singleGate(gate: gate, inputs: [.unknown], output: .fromBool(out), showGateLabel: true, isMysteryGate: false)
                    )
                }
            } else {
                let hideTop = Bool.random()
                let known = Bool.random()
                let unknownVal = Bool.random()
                let out = hideTop ? gate.evaluate(unknownVal, known) : gate.evaluate(known, unknownVal)
                let altOut = hideTop ? gate.evaluate(!unknownVal, known) : gate.evaluate(known, !unknownVal)
                if out != altOut {
                    let inputs: [LogicSignal] = hideTop ? [.unknown, .fromBool(known)] : [.fromBool(known), .unknown]
                    let fallback = hideTop
                        ? "? \(gate.label) \(known ? 1 : 0) = \(out ? 1 : 0)"
                        : "\(known ? 1 : 0) \(gate.label) ? = \(out ? 1 : 0)"
                    return Question(
                        text: fallback,
                        subtext: logicLocalized("logic_subtext_missing_input", fallback: "Find the missing input (?):"),
                        options: ["0", "1"],
                        correctIndex: unknownVal ? 1 : 0,
                        maxTime: maxTime,
                        logicGatePrompt: .singleGate(gate: gate, inputs: inputs, output: .fromBool(out), showGateLabel: true, isMysteryGate: false)
                    )
                }
            }
        }
        // Guaranteed unique fallback: 1 AND ? = 1 -> 1
        return Question(
            text: "1 AND ? = 1",
            subtext: logicLocalized("logic_subtext_missing_input", fallback: "Find the missing input (?):"),
            options: ["0", "1"],
            correctIndex: 1,
            maxTime: maxTime,
            logicGatePrompt: .singleGate(gate: .and, inputs: [.high, .unknown], output: .high, showGateLabel: true, isMysteryGate: false)
        )
    }

    private func makeTwoGateMissingInputQuestion(maxTime: Double) -> Question {
        let pool: [LogicGateType] = [.and, .or, .xor, .nand, .nor, .xnor]
        for _ in 0..<120 {
            let useUnary = Int.random(in: 0..<3) == 0
            let first = pool.randomElement() ?? .xor
            let unknownVal = Bool.random()

            if useUnary {
                let hideTop = Bool.random()
                let known = Bool.random()
                let a = hideTop ? unknownVal : known
                let b = hideTop ? known : unknownVal
                let layoutTrue = LogicCircuitLayout.unaryAfterBinary(first: first, second: .not, inA: .fromBool(a), inB: .fromBool(b), output: .unknown)
                let out = layoutTrue.evaluate(a: a, b: b)
                let altOut = layoutTrue.evaluate(a: hideTop ? !unknownVal : known, b: hideTop ? known : !unknownVal)
                if out != altOut {
                    let displayLayout = LogicCircuitLayout.unaryAfterBinary(
                        first: first,
                        second: .not,
                        inA: hideTop ? .unknown : .fromBool(known),
                        inB: hideTop ? .fromBool(known) : .unknown,
                        output: .fromBool(out)
                    )
                    let fallback = hideTop
                        ? "NOT (? \(first.label) \(known ? 1 : 0)) = \(out ? 1 : 0)"
                        : "NOT (\(known ? 1 : 0) \(first.label) ?) = \(out ? 1 : 0)"
                    return Question(
                        text: fallback,
                        subtext: logicLocalized("logic_subtext_missing_input", fallback: "Find the missing input (?):"),
                        options: ["0", "1"],
                        correctIndex: unknownVal ? 1 : 0,
                        maxTime: maxTime,
                        logicGatePrompt: .circuit(layout: displayLayout, showGateLabels: true)
                    )
                }
            } else {
                let second = pool.randomElement() ?? .xor
                let hideSlot = Int.random(in: 0..<3)
                let k1 = Bool.random()
                let k2 = Bool.random()
                let a = hideSlot == 0 ? unknownVal : k1
                let b = hideSlot == 1 ? unknownVal : (hideSlot == 0 ? k1 : k2)
                let c = hideSlot == 2 ? unknownVal : k2
                let layout = LogicCircuitLayout.binaryCascadeTop(first: first, second: second, inA: .fromBool(a), inB: .fromBool(b), inC: .fromBool(c), output: .unknown)
                let out = layout.evaluate(a: a, b: b, c: c)
                let altA = hideSlot == 0 ? !unknownVal : a
                let altB = hideSlot == 1 ? !unknownVal : b
                let altC = hideSlot == 2 ? !unknownVal : c
                let altOut = layout.evaluate(a: altA, b: altB, c: altC)
                if out != altOut {
                    let sigA: LogicSignal = hideSlot == 0 ? .unknown : .fromBool(a)
                    let sigB: LogicSignal = hideSlot == 1 ? .unknown : .fromBool(b)
                    let sigC: LogicSignal = hideSlot == 2 ? .unknown : .fromBool(c)
                    let displayLayout = LogicCircuitLayout.binaryCascadeTop(first: first, second: second, inA: sigA, inB: sigB, inC: sigC, output: .fromBool(out))
                    let fallback = "(\(sigA.displayText) \(first.label) \(sigB.displayText)) \(second.label) \(sigC.displayText) = \(out ? 1 : 0)"
                    return Question(
                        text: fallback,
                        subtext: logicLocalized("logic_subtext_missing_input", fallback: "Find the missing input (?):"),
                        options: ["0", "1"],
                        correctIndex: unknownVal ? 1 : 0,
                        maxTime: maxTime,
                        logicGatePrompt: .circuit(layout: displayLayout, showGateLabels: true)
                    )
                }
            }
        }
        return makeSingleGateMissingInputQuestion(gates: [.xor, .and, .or], maxTime: maxTime)
    }

    private func makeThreeGateTreeEvalQuestion(gatePool: [LogicGateType], maxTime: Double) -> Question {
        let top = gatePool.randomElement() ?? .and
        let bottom = gatePool.randomElement() ?? .or
        let fin = gatePool.randomElement() ?? .xor
        let a = Bool.random()
        let b = Bool.random()
        let c = Bool.random()
        let d = Bool.random()
        let layout = LogicCircuitLayout.twoStageTree(
            top: top,
            bottom: bottom,
            finalGate: fin,
            inA: .fromBool(a),
            inB: .fromBool(b),
            inC: .fromBool(c),
            inD: .fromBool(d),
            output: .unknown
        )
        let result = layout.evaluate(a: a, b: b, c: c, d: d)
        let fallbackText = "(\(a ? 1 : 0) \(top.label) \(b ? 1 : 0)) \(fin.label) (\(c ? 1 : 0) \(bottom.label) \(d ? 1 : 0)) = ?"

        return Question(
            text: fallbackText,
            subtext: logicLocalized("logic_subtext_circuit_output", fallback: "Evaluate the circuit output:"),
            options: ["0", "1"],
            correctIndex: result ? 1 : 0,
            maxTime: maxTime,
            logicGatePrompt: .circuit(layout: layout, showGateLabels: true)
        )
    }

    private func makeBooleanLawQuestion(
        rules: [LogicAlgebraRule],
        subtextKey: String,
        subtextFallback: String,
        maxTime: Double
    ) -> Question {
        let rule = rules.randomElement() ?? rules[0]
        let targetMask = rule.answerExpr.truthMask3()
        var usedMasks: Set<UInt8> = [targetMask]
        var usedLabels: Set<String> = [rule.answerLabel]
        var distractors: [String] = []

        for item in rule.distractorPool.shuffled() {
            let mask = item.expr.truthMask3()
            if !usedMasks.contains(mask) && !usedLabels.contains(item.label) {
                usedMasks.insert(mask)
                usedLabels.insert(item.label)
                distractors.append(item.label)
                if distractors.count == 3 { break }
            }
        }

        var options = [rule.answerLabel] + distractors
        options.shuffle()
        let correctIndex = options.firstIndex(of: rule.answerLabel) ?? 0

        return Question(
            text: rule.promptText,
            subtext: logicLocalized(subtextKey, fallback: subtextFallback),
            options: options,
            correctIndex: correctIndex,
            maxTime: maxTime,
            logicGatePrompt: .expressionCard(expression: rule.promptText)
        )
    }

    private func makeMultiSelectCircuitQuestion(maxTime: Double) -> Question {
        let binaryPool: [LogicGateType] = [.and, .or, .xor, .nand, .nor, .xnor]
        let pairs: [(Bool, Bool)] = [(false, false), (false, true), (true, false), (true, true)]
        let options = ["(0, 0)", "(0, 1)", "(1, 0)", "(1, 1)"]

        for _ in 0..<80 {
            let layout: LogicCircuitLayout
            if Bool.random() {
                let first = binaryPool.randomElement() ?? .and
                layout = .unaryAfterBinary(first: first, second: .not, inA: .variable("A"), inB: .variable("B"), output: .high)
            } else {
                let first = binaryPool.randomElement() ?? .xor
                let second = binaryPool.randomElement() ?? .and
                layout = .sharedTwoInputCascade(first: first, second: second, useSecondFromA: Bool.random(), inA: .variable("A"), inB: .variable("B"), output: .high)
            }

            var correctIndices = Set<Int>()
            for (idx, pair) in pairs.enumerated() {
                if layout.evaluate(a: pair.0, b: pair.1) {
                    correctIndices.insert(idx)
                }
            }

            if correctIndices.count >= 1 && correctIndices.count <= 3 {
                return Question(
                    text: logicLocalized("logic_subtext_multiselect_ones", fallback: "Select all (A, B) pairs where output = 1:"),
                    subtext: logicLocalized("logic_subtext_multiselect_ones", fallback: "Select all (A, B) pairs where output = 1:"),
                    options: options,
                    correctIndex: correctIndices.min() ?? 0,
                    maxTime: maxTime,
                    interactionMode: .multiSelect(correctIndices: correctIndices),
                    logicGatePrompt: .circuit(layout: layout, showGateLabels: true)
                )
            }
        }

        // Guaranteed non-trivial fallback: NOT(A AND B) outputs 1 for (0,0), (0,1), (1,0)
        let fallbackLayout = LogicCircuitLayout.unaryAfterBinary(first: .and, second: .not, inA: .variable("A"), inB: .variable("B"), output: .high)
        return Question(
            text: logicLocalized("logic_subtext_multiselect_ones", fallback: "Select all (A, B) pairs where output = 1:"),
            subtext: logicLocalized("logic_subtext_multiselect_ones", fallback: "Select all (A, B) pairs where output = 1:"),
            options: options,
            correctIndex: 0,
            maxTime: maxTime,
            interactionMode: .multiSelect(correctIndices: [0, 1, 2]),
            logicGatePrompt: .circuit(layout: fallbackLayout, showGateLabels: true)
        )
    }

    // MARK: - Verified Boolean Algebra Rule Banks

    private static let singleVarPool: [(String, LogicBoolExpr)] = [
        ("0", .const(false)),
        ("1", .const(true)),
        ("A", .varA),
        ("NOT A", .not(.varA)),
        ("B", .varB),
        ("NOT B", .not(.varB))
    ]

    private static let twoVarPool: [(String, LogicBoolExpr)] = [
        ("0", .const(false)),
        ("1", .const(true)),
        ("A", .varA),
        ("B", .varB),
        ("NOT A", .not(.varA)),
        ("NOT B", .not(.varB)),
        ("A AND B", .bin(.and, .varA, .varB)),
        ("A OR B", .bin(.or, .varA, .varB)),
        ("A XOR B", .bin(.xor, .varA, .varB)),
        ("A NAND B", .bin(.nand, .varA, .varB)),
        ("A NOR B", .bin(.nor, .varA, .varB)),
        ("A XNOR B", .bin(.xnor, .varA, .varB)),
        ("(NOT A) AND (NOT B)", .bin(.and, .not(.varA), .not(.varB))),
        ("(NOT A) OR (NOT B)", .bin(.or, .not(.varA), .not(.varB))),
        ("(NOT A) AND B", .bin(.and, .not(.varA), .varB)),
        ("A AND (NOT B)", .bin(.and, .varA, .not(.varB)))
    ]

    private static let hardBooleanRules: [LogicAlgebraRule] = [
        .init(promptText: "A AND 1 = ?", answerLabel: "A", answerExpr: .varA, distractorPool: singleVarPool),
        .init(promptText: "A AND 0 = ?", answerLabel: "0", answerExpr: .const(false), distractorPool: singleVarPool),
        .init(promptText: "A OR 0 = ?", answerLabel: "A", answerExpr: .varA, distractorPool: singleVarPool),
        .init(promptText: "A OR 1 = ?", answerLabel: "1", answerExpr: .const(true), distractorPool: singleVarPool),
        .init(promptText: "A AND A = ?", answerLabel: "A", answerExpr: .varA, distractorPool: singleVarPool),
        .init(promptText: "A OR A = ?", answerLabel: "A", answerExpr: .varA, distractorPool: singleVarPool),
        .init(promptText: "A AND (NOT A) = ?", answerLabel: "0", answerExpr: .const(false), distractorPool: singleVarPool),
        .init(promptText: "A OR (NOT A) = ?", answerLabel: "1", answerExpr: .const(true), distractorPool: singleVarPool),
        .init(promptText: "NOT (NOT A) = ?", answerLabel: "A", answerExpr: .varA, distractorPool: singleVarPool),
        .init(promptText: "A XOR 0 = ?", answerLabel: "A", answerExpr: .varA, distractorPool: singleVarPool),
        .init(promptText: "A XOR 1 = ?", answerLabel: "NOT A", answerExpr: .not(.varA), distractorPool: singleVarPool),
        .init(promptText: "A XOR A = ?", answerLabel: "0", answerExpr: .const(false), distractorPool: singleVarPool),
        .init(promptText: "A XOR (NOT A) = ?", answerLabel: "1", answerExpr: .const(true), distractorPool: singleVarPool),
        .init(promptText: "A XNOR A = ?", answerLabel: "1", answerExpr: .const(true), distractorPool: singleVarPool),
        .init(promptText: "A XNOR (NOT A) = ?", answerLabel: "0", answerExpr: .const(false), distractorPool: singleVarPool),
        .init(promptText: "A NAND 1 = ?", answerLabel: "NOT A", answerExpr: .not(.varA), distractorPool: singleVarPool),
        .init(promptText: "A NAND 0 = ?", answerLabel: "1", answerExpr: .const(true), distractorPool: singleVarPool),
        .init(promptText: "A NOR 0 = ?", answerLabel: "NOT A", answerExpr: .not(.varA), distractorPool: singleVarPool),
        .init(promptText: "A NOR 1 = ?", answerLabel: "0", answerExpr: .const(false), distractorPool: singleVarPool)
    ]

    private static let ultimateEquivalenceRules: [LogicAlgebraRule] = [
        .init(promptText: "NOT (A AND B)", answerLabel: "(NOT A) OR (NOT B)", answerExpr: .bin(.or, .not(.varA), .not(.varB)), distractorPool: twoVarPool),
        .init(promptText: "NOT (A OR B)", answerLabel: "(NOT A) AND (NOT B)", answerExpr: .bin(.and, .not(.varA), .not(.varB)), distractorPool: twoVarPool),
        .init(promptText: "A NAND A", answerLabel: "NOT A", answerExpr: .not(.varA), distractorPool: twoVarPool),
        .init(promptText: "A NOR A", answerLabel: "NOT A", answerExpr: .not(.varA), distractorPool: twoVarPool),
        .init(promptText: "NOT (A XOR B)", answerLabel: "A XNOR B", answerExpr: .bin(.xnor, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "NOT (A XNOR B)", answerLabel: "A XOR B", answerExpr: .bin(.xor, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "NOT (A NAND B)", answerLabel: "A AND B", answerExpr: .bin(.and, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "NOT (A NOR B)", answerLabel: "A OR B", answerExpr: .bin(.or, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "(NOT A) NAND (NOT B)", answerLabel: "A OR B", answerExpr: .bin(.or, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "(NOT A) NOR (NOT B)", answerLabel: "A AND B", answerExpr: .bin(.and, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "(A NAND B) NAND (A NAND B)", answerLabel: "A AND B", answerExpr: .bin(.and, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "(A NOR B) NOR (A NOR B)", answerLabel: "A OR B", answerExpr: .bin(.or, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "(A NAND A) NAND (B NAND B)", answerLabel: "A OR B", answerExpr: .bin(.or, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "(A NOR A) NOR (B NOR B)", answerLabel: "A AND B", answerExpr: .bin(.and, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "NOT ((NOT A) OR B)", answerLabel: "A AND (NOT B)", answerExpr: .bin(.and, .varA, .not(.varB)), distractorPool: twoVarPool),
        .init(promptText: "NOT (A OR (NOT B))", answerLabel: "(NOT A) AND B", answerExpr: .bin(.and, .not(.varA), .varB), distractorPool: twoVarPool)
    ]

    private static let godlikeSimplificationRules: [LogicAlgebraRule] = [
        .init(promptText: "A OR (A AND B) = ?", answerLabel: "A", answerExpr: .varA, distractorPool: twoVarPool),
        .init(promptText: "A AND (A OR B) = ?", answerLabel: "A", answerExpr: .varA, distractorPool: twoVarPool),
        .init(promptText: "B OR (A AND B) = ?", answerLabel: "B", answerExpr: .varB, distractorPool: twoVarPool),
        .init(promptText: "B AND (A OR B) = ?", answerLabel: "B", answerExpr: .varB, distractorPool: twoVarPool),
        .init(promptText: "(A AND B) OR (A AND NOT B) = ?", answerLabel: "A", answerExpr: .varA, distractorPool: twoVarPool),
        .init(promptText: "(A OR B) AND (A OR NOT B) = ?", answerLabel: "A", answerExpr: .varA, distractorPool: twoVarPool),
        .init(promptText: "(A AND B) OR (NOT A AND B) = ?", answerLabel: "B", answerExpr: .varB, distractorPool: twoVarPool),
        .init(promptText: "A OR ((NOT A) AND B) = ?", answerLabel: "A OR B", answerExpr: .bin(.or, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "A AND ((NOT A) OR B) = ?", answerLabel: "A AND B", answerExpr: .bin(.and, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "(A XOR B) XOR B = ?", answerLabel: "A", answerExpr: .varA, distractorPool: twoVarPool),
        .init(promptText: "(A XOR B) XOR A = ?", answerLabel: "B", answerExpr: .varB, distractorPool: twoVarPool),
        .init(promptText: "(A XOR B) XOR (A XOR B) = ?", answerLabel: "0", answerExpr: .const(false), distractorPool: twoVarPool),
        .init(promptText: "NOT (NOT A OR NOT B) = ?", answerLabel: "A AND B", answerExpr: .bin(.and, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "NOT (NOT A AND NOT B) = ?", answerLabel: "A OR B", answerExpr: .bin(.or, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "(A AND B) OR (NOT A AND NOT B) = ?", answerLabel: "A XNOR B", answerExpr: .bin(.xnor, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "(A AND NOT B) OR (NOT A AND B) = ?", answerLabel: "A XOR B", answerExpr: .bin(.xor, .varA, .varB), distractorPool: twoVarPool),
        .init(promptText: "A AND (NOT A OR NOT B) = ?", answerLabel: "A AND (NOT B)", answerExpr: .bin(.and, .varA, .not(.varB)), distractorPool: twoVarPool),
        .init(promptText: "A OR (NOT A AND NOT B) = ?", answerLabel: "A OR (NOT B)", answerExpr: .bin(.or, .varA, .not(.varB)), distractorPool: twoVarPool)
    ]
}
