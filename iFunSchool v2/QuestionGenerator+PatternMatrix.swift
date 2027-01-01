import Foundation

// MARK: - Visual Pattern & Matrix Reasoning Models (IQ-style, language-independent)

enum PatternShapeToken: String, CaseIterable, Equatable, Hashable {
    case triangle = "triangle.fill"
    case square = "square.fill"
    case pentagon = "pentagon.fill"
    case hexagon = "hexagon.fill"
    case diamond = "diamond.fill"
    case circle = "circle.fill"

    /// Odd-order rotational symmetry guarantees 0°, 90°, 180°, 270° are all visually distinct.
    static let asymmetricRotationShapes: [PatternShapeToken] = [.triangle, .pentagon]
}

enum PatternColorToken: String, CaseIterable, Equatable, Hashable {
    case blue
    case red
    case green
    case orange
    case purple
    case teal
}

enum PatternScaleToken: Int, CaseIterable, Equatable, Hashable {
    case small = 0
    case medium = 1
    case large = 2
}

enum PatternCell: Equatable, Hashable {
    case shapes(
        shape: PatternShapeToken,
        color: PatternColorToken,
        count: Int,
        rotationQuarter: Int,
        isOutlined: Bool,
        scale: PatternScaleToken,
        orbitCorner: Int?
    )
    case miniGrid(mask: UInt16, color: PatternColorToken)

    var signature: String {
        switch self {
        case .shapes(let shape, let color, let count, let rot, let outlined, let scale, let orbit):
            let normRot = ((rot % 4) + 4) % 4
            let orbitStr = orbit.map { String((($0 % 4) + 4) % 4) } ?? "n"
            return "S_\(shape.rawValue)_\(color.rawValue)_c\(count)_r\(normRot)_o\(outlined ? 1 : 0)_s\(scale.rawValue)_d\(orbitStr)"
        case .miniGrid(let mask, let color):
            return "G_\(mask)_\(color.rawValue)"
        }
    }
}

enum PatternMatrixRuleKind: String, Equatable {
    case sequence
    case analogy2x2
    case latinSquare
    case rowRotation
    case miniGridMirror
    case miniGridUnion
    case miniGridIntersection
    case miniGridXOR
    case miniGridCompound
}

enum PatternMatrixLayout: Equatable {
    case sequence([PatternCell])   // 3 cells + '?'
    case grid2x2([PatternCell])    // 3 cells [0, 1, 2] + '?'
    case grid3x3([PatternCell])    // 8 cells [0...7] + '?'

    var cells: [PatternCell] {
        switch self {
        case .sequence(let c), .grid2x2(let c), .grid3x3(let c): return c
        }
    }
}

struct PatternMatrixPrompt: Equatable {
    let layout: PatternMatrixLayout
    let ruleKind: PatternMatrixRuleKind

    var signature: String {
        let joined = layout.cells.map(\.signature).joined(separator: "|")
        return "PM_\(ruleKind.rawValue)_\(joined)"
    }
}

// MARK: - 3x3 Mini-Grid Bitmask Helpers

enum MiniGridMath {
    static func bit(row: Int, col: Int) -> UInt16 {
        UInt16(1) << (row * 3 + col)
    }

    static func isSet(_ mask: UInt16, row: Int, col: Int) -> Bool {
        (mask & bit(row: row, col: col)) != 0
    }

    static func bitCount(_ mask: UInt16) -> Int {
        Int((mask & 0x1FF).nonzeroBitCount)
    }

    /// (r, c) -> (c, 2 - r)
    static func rotateCW(_ mask: UInt16) -> UInt16 {
        var out: UInt16 = 0
        for r in 0..<3 {
            for c in 0..<3 {
                if isSet(mask, row: r, col: c) {
                    out |= bit(row: c, col: 2 - r)
                }
            }
        }
        return out
    }

    /// (r, c) -> (r, 2 - c)
    static func flipHorizontal(_ mask: UInt16) -> UInt16 {
        var out: UInt16 = 0
        for r in 0..<3 {
            for c in 0..<3 {
                if isSet(mask, row: r, col: c) {
                    out |= bit(row: r, col: 2 - c)
                }
            }
        }
        return out
    }

    /// (r, c) -> (2 - r, c)
    static func flipVertical(_ mask: UInt16) -> UInt16 {
        var out: UInt16 = 0
        for r in 0..<3 {
            for c in 0..<3 {
                if isSet(mask, row: r, col: c) {
                    out |= bit(row: 2 - r, col: c)
                }
            }
        }
        return out
    }

    static func flipOneBit(_ mask: UInt16, index: Int) -> UInt16 {
        (mask ^ (UInt16(1) << (index % 9))) & 0x1FF
    }

    static func randomMask(minBits: Int, maxBits: Int) -> UInt16 {
        for _ in 0..<80 {
            let m = UInt16.random(in: 1...511)
            let cnt = bitCount(m)
            if cnt >= minBits && cnt <= maxBits { return m }
        }
        return 0b101_010_001
    }
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func patternLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    private func patternMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 14
        case .easy: return 16
        case .medium: return 18
        case .hard: return 20
        case .ultimate: return 24
        case .godlike: return 28
        }
    }

    private func buildPatternQuestion(
        prompt: PatternMatrixPrompt,
        correct: PatternCell,
        distractors: [PatternCell],
        maxTime: Double
    ) -> Question {
        var chosen: [PatternCell] = [correct]
        var seen: Set<String> = [correct.signature]

        for d in distractors {
            let sig = d.signature
            if !seen.contains(sig) {
                seen.insert(sig)
                chosen.append(d)
                if chosen.count == 4 { break }
            }
        }

        // Guaranteed unique fallback mutations if needed
        if chosen.count < 4 {
            switch correct {
            case .shapes(let s, let c, let cnt, let rot, let out, let sc, let orb):
                let fallbacks: [PatternCell] = [
                    .shapes(shape: s, color: PatternColorToken.allCases.first { $0 != c } ?? .red, count: cnt, rotationQuarter: rot, isOutlined: out, scale: sc, orbitCorner: orb),
                    .shapes(shape: PatternShapeToken.allCases.first { $0 != s } ?? .square, color: c, count: cnt, rotationQuarter: rot, isOutlined: out, scale: sc, orbitCorner: orb),
                    .shapes(shape: s, color: c, count: (cnt % 4) + 1, rotationQuarter: rot, isOutlined: out, scale: sc, orbitCorner: orb),
                    .shapes(shape: s, color: c, count: cnt, rotationQuarter: (rot + 1) % 4, isOutlined: !out, scale: sc, orbitCorner: orb)
                ]
                for fb in fallbacks where !seen.contains(fb.signature) {
                    seen.insert(fb.signature)
                    chosen.append(fb)
                    if chosen.count == 4 { break }
                }
            case .miniGrid(let mask, let color):
                for bitIdx in (0..<9).shuffled() {
                    let fb = PatternCell.miniGrid(mask: MiniGridMath.flipOneBit(mask, index: bitIdx), color: color)
                    if !seen.contains(fb.signature) {
                        seen.insert(fb.signature)
                        chosen.append(fb)
                        if chosen.count == 4 { break }
                    }
                }
            }
        }

        chosen.shuffle()
        let correctIndex = chosen.firstIndex(of: correct) ?? 0
        let subKey: String
        let fallback: String
        switch prompt.layout {
        case .sequence:
            subKey = "pattern_subtext_next"
            fallback = "What comes next (?)?"
        case .grid2x2, .grid3x3:
            subKey = "pattern_subtext_matrix"
            fallback = "Complete the pattern (?):"
        }
        let sub = patternLocalized(subKey, fallback: fallback)

        return Question(
            text: sub,
            subtext: sub,
            options: chosen.map(\.signature),
            correctIndex: correctIndex,
            maxTime: maxTime,
            optionVisuals: chosen.map { .patternCell($0) },
            patternMatrixPrompt: prompt
        )
    }

    func generatePatternMatrix(level: GameLevel, maxTime: Double) -> Question {
        let timeLimit = patternMaxTime(for: level)
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            return roll < 60
                ? makeBeginnerSequence(maxTime: timeLimit)
                : makeSimpleAnalogy2x2(advanced: false, maxTime: timeLimit)

        case .easy:
            if roll < 45 {
                return makeEasyRotationSequence(maxTime: timeLimit)
            } else if roll < 75 {
                return makeEasyAttributeSequence(maxTime: timeLimit)
            } else {
                return makeSimpleAnalogy2x2(advanced: true, maxTime: timeLimit)
            }

        case .medium:
            if roll < 42 {
                return makeLatinSquare3x3(attributes: 1, maxTime: timeLimit)
            } else if roll < 72 {
                return makeDualAttributeSequence(maxTime: timeLimit)
            } else {
                return makeMiniGridMirror2x2(maxTime: timeLimit)
            }

        case .hard:
            if roll < 42 {
                return makeLatinSquare3x3(attributes: 2, maxTime: timeLimit)
            } else if roll < 70 {
                return makeRowRotation3x3(maxTime: timeLimit)
            } else {
                return makeMiniGridBinaryOp3x3(rule: .miniGridUnion, maxTime: timeLimit)
            }

        case .ultimate:
            if roll < 38 {
                return makeLatinSquare3x3(attributes: 3, maxTime: timeLimit)
            } else if roll < 72 {
                return makeMiniGridBinaryOp3x3(rule: .miniGridXOR, maxTime: timeLimit)
            } else {
                return makeMiniGridBinaryOp3x3(rule: .miniGridIntersection, maxTime: timeLimit)
            }

        case .godlike:
            if roll < 42 {
                return makeCompoundFourAttr3x3(maxTime: timeLimit)
            } else if roll < 72 {
                return makeMiniGridCompound3x3(maxTime: timeLimit)
            } else {
                return makeMiniGridBinaryOp3x3(rule: .miniGridXOR, tightNearMiss: true, maxTime: timeLimit)
            }
        }
    }

    // MARK: - Beginner

    private func makeBeginnerSequence(maxTime: Double) -> Question {
        let mode = Int.random(in: 0..<3)
        if mode == 0 {
            // Alternating shape A, B, A -> B
            let shapes = PatternShapeToken.allCases.shuffled()
            let sA = shapes[0], sB = shapes[1], sC = shapes[2], sD = shapes[3]
            let color = PatternColorToken.allCases.randomElement() ?? .blue
            let cell: (PatternShapeToken) -> PatternCell = {
                .shapes(shape: $0, color: color, count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
            }
            let seq = [cell(sA), cell(sB), cell(sA)]
            let correct = cell(sB)
            let distractors = [cell(sA), cell(sC), cell(sD)]
            return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .sequence(seq), ruleKind: .sequence), correct: correct, distractors: distractors, maxTime: maxTime)
        } else if mode == 1 {
            // Alternating color A, B, A -> B
            let shape = PatternShapeToken.allCases.randomElement() ?? .circle
            let cols = PatternColorToken.allCases.shuffled()
            let cell: (PatternColorToken) -> PatternCell = {
                .shapes(shape: shape, color: $0, count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
            }
            let seq = [cell(cols[0]), cell(cols[1]), cell(cols[0])]
            let correct = cell(cols[1])
            let distractors = [cell(cols[0]), cell(cols[2]), cell(cols[3])]
            return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .sequence(seq), ruleKind: .sequence), correct: correct, distractors: distractors, maxTime: maxTime)
        } else {
            // Count 1, 2, 3 -> 4
            let shape = PatternShapeToken.allCases.randomElement() ?? .square
            let color = PatternColorToken.allCases.randomElement() ?? .green
            let cell: (Int) -> PatternCell = {
                .shapes(shape: shape, color: color, count: $0, rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil)
            }
            let seq = [cell(1), cell(2), cell(3)]
            let correct = cell(4)
            let distractors = [cell(1), cell(2), cell(3)]
            return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .sequence(seq), ruleKind: .sequence), correct: correct, distractors: distractors, maxTime: maxTime)
        }
    }

    private func makeSimpleAnalogy2x2(advanced: Bool, maxTime: Double) -> Question {
        let shapes = PatternShapeToken.allCases.shuffled()
        let cols = PatternColorToken.allCases.shuffled()

        if !advanced {
            if Bool.random() {
                // Row changes color: [s0, c0] -> [s0, c1], so [s1, c0] -> [s1, c1]
                let c0 = PatternCell.shapes(shape: shapes[0], color: cols[0], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                let c1 = PatternCell.shapes(shape: shapes[0], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                let c2 = PatternCell.shapes(shape: shapes[1], color: cols[0], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                let correct = PatternCell.shapes(shape: shapes[1], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                let d = [
                    PatternCell.shapes(shape: shapes[1], color: cols[0], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil),
                    PatternCell.shapes(shape: shapes[0], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil),
                    PatternCell.shapes(shape: shapes[1], color: cols[2], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                ]
                return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .grid2x2([c0, c1, c2]), ruleKind: .analogy2x2), correct: correct, distractors: d, maxTime: maxTime)
            } else {
                // Row changes shape: [s0, c0] -> [s1, c0], so [s0, c1] -> [s1, c1]
                let c0 = PatternCell.shapes(shape: shapes[0], color: cols[0], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                let c1 = PatternCell.shapes(shape: shapes[1], color: cols[0], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                let c2 = PatternCell.shapes(shape: shapes[0], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                let correct = PatternCell.shapes(shape: shapes[1], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                let d = [
                    PatternCell.shapes(shape: shapes[0], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil),
                    PatternCell.shapes(shape: shapes[1], color: cols[0], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil),
                    PatternCell.shapes(shape: shapes[2], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                ]
                return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .grid2x2([c0, c1, c2]), ruleKind: .analogy2x2), correct: correct, distractors: d, maxTime: maxTime)
            }
        } else {
            // Rotate +90° OR toggle outline OR +1 count
            let asymShape = PatternShapeToken.asymmetricRotationShapes.randomElement() ?? .triangle
            let mode = Int.random(in: 0..<3)
            if mode == 0 {
                let r0 = Int.random(in: 0..<4)
                let c0 = PatternCell.shapes(shape: asymShape, color: cols[0], count: 1, rotationQuarter: r0, isOutlined: false, scale: .large, orbitCorner: nil)
                let c1 = PatternCell.shapes(shape: asymShape, color: cols[0], count: 1, rotationQuarter: (r0 + 1) % 4, isOutlined: false, scale: .large, orbitCorner: nil)
                let c2 = PatternCell.shapes(shape: asymShape, color: cols[1], count: 1, rotationQuarter: r0, isOutlined: false, scale: .large, orbitCorner: nil)
                let correct = PatternCell.shapes(shape: asymShape, color: cols[1], count: 1, rotationQuarter: (r0 + 1) % 4, isOutlined: false, scale: .large, orbitCorner: nil)
                let d = [
                    PatternCell.shapes(shape: asymShape, color: cols[1], count: 1, rotationQuarter: r0, isOutlined: false, scale: .large, orbitCorner: nil),
                    PatternCell.shapes(shape: asymShape, color: cols[1], count: 1, rotationQuarter: (r0 + 2) % 4, isOutlined: false, scale: .large, orbitCorner: nil),
                    PatternCell.shapes(shape: asymShape, color: cols[1], count: 1, rotationQuarter: (r0 + 3) % 4, isOutlined: false, scale: .large, orbitCorner: nil)
                ]
                return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .grid2x2([c0, c1, c2]), ruleKind: .analogy2x2), correct: correct, distractors: d, maxTime: maxTime)
            } else if mode == 1 {
                let baseCnt = Int.random(in: 1...2)
                let c0 = PatternCell.shapes(shape: shapes[0], color: cols[0], count: baseCnt, rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil)
                let c1 = PatternCell.shapes(shape: shapes[0], color: cols[0], count: baseCnt + 1, rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil)
                let c2 = PatternCell.shapes(shape: shapes[1], color: cols[1], count: baseCnt, rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil)
                let correct = PatternCell.shapes(shape: shapes[1], color: cols[1], count: baseCnt + 1, rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil)
                let d = [
                    PatternCell.shapes(shape: shapes[1], color: cols[1], count: baseCnt, rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil),
                    PatternCell.shapes(shape: shapes[1], color: cols[1], count: min(4, baseCnt + 2), rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil),
                    PatternCell.shapes(shape: shapes[0], color: cols[1], count: baseCnt + 1, rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil)
                ]
                return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .grid2x2([c0, c1, c2]), ruleKind: .analogy2x2), correct: correct, distractors: d, maxTime: maxTime)
            } else {
                let c0 = PatternCell.shapes(shape: shapes[0], color: cols[0], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                let c1 = PatternCell.shapes(shape: shapes[0], color: cols[0], count: 1, rotationQuarter: 0, isOutlined: true, scale: .large, orbitCorner: nil)
                let c2 = PatternCell.shapes(shape: shapes[1], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                let correct = PatternCell.shapes(shape: shapes[1], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: true, scale: .large, orbitCorner: nil)
                let d = [
                    PatternCell.shapes(shape: shapes[1], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil),
                    PatternCell.shapes(shape: shapes[0], color: cols[1], count: 1, rotationQuarter: 0, isOutlined: true, scale: .large, orbitCorner: nil),
                    PatternCell.shapes(shape: shapes[1], color: cols[0], count: 1, rotationQuarter: 0, isOutlined: true, scale: .large, orbitCorner: nil)
                ]
                return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .grid2x2([c0, c1, c2]), ruleKind: .analogy2x2), correct: correct, distractors: d, maxTime: maxTime)
            }
        }
    }

    // MARK: - Easy

    private func makeEasyRotationSequence(maxTime: Double) -> Question {
        let color = PatternColorToken.allCases.randomElement() ?? .blue
        let step = Bool.random() ? 1 : 3 // +90° CW or -90° CCW
        let start = Int.random(in: 0..<4)

        if Bool.random() {
            // Asymmetric shape rotating 90°
            let shape = PatternShapeToken.asymmetricRotationShapes.randomElement() ?? .triangle
            let cell: (Int) -> PatternCell = {
                .shapes(shape: shape, color: color, count: 1, rotationQuarter: (($0 % 4) + 4) % 4, isOutlined: false, scale: .large, orbitCorner: nil)
            }
            let seq = [cell(start), cell(start + step), cell(start + 2 * step)]
            let correct = cell(start + 3 * step)
            let d = [cell(start), cell(start + step), cell(start + 2 * step)]
            return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .sequence(seq), ruleKind: .sequence), correct: correct, distractors: d, maxTime: maxTime)
        } else {
            // Orbiting dot stepping around corners 0..3
            let shape = PatternShapeToken.allCases.randomElement() ?? .square
            let cell: (Int) -> PatternCell = {
                .shapes(shape: shape, color: color, count: 1, rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: (($0 % 4) + 4) % 4)
            }
            let seq = [cell(start), cell(start + step), cell(start + 2 * step)]
            let correct = cell(start + 3 * step)
            let d = [cell(start), cell(start + step), cell(start + 2 * step)]
            return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .sequence(seq), ruleKind: .sequence), correct: correct, distractors: d, maxTime: maxTime)
        }
    }

    private func makeEasyAttributeSequence(maxTime: Double) -> Question {
        let shape = PatternShapeToken.allCases.randomElement() ?? .hexagon
        let color = PatternColorToken.allCases.randomElement() ?? .orange
        let mode = Int.random(in: 0..<3)

        if mode == 0 {
            // Descending count 4, 3, 2 -> 1
            let cell: (Int) -> PatternCell = {
                .shapes(shape: shape, color: color, count: $0, rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil)
            }
            return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .sequence([cell(4), cell(3), cell(2)]), ruleKind: .sequence), correct: cell(1), distractors: [cell(2), cell(3), cell(4)], maxTime: maxTime)
        } else if mode == 1 {
            // Solid/Outline alternation
            let startOut = Bool.random()
            let cell: (Bool) -> PatternCell = {
                .shapes(shape: shape, color: color, count: 1, rotationQuarter: 0, isOutlined: $0, scale: .large, orbitCorner: nil)
            }
            let cols = PatternColorToken.allCases.filter { $0 != color }.shuffled()
            let correct = cell(!startOut)
            let d = [
                cell(startOut),
                .shapes(shape: shape, color: cols[0], count: 1, rotationQuarter: 0, isOutlined: !startOut, scale: .large, orbitCorner: nil),
                .shapes(shape: PatternShapeToken.allCases.first { $0 != shape } ?? .circle, color: color, count: 1, rotationQuarter: 0, isOutlined: !startOut, scale: .large, orbitCorner: nil)
            ]
            return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .sequence([cell(startOut), cell(!startOut), cell(startOut)]), ruleKind: .sequence), correct: correct, distractors: d, maxTime: maxTime)
        } else {
            // Scale cycling small -> medium -> large -> small
            let scales = [PatternScaleToken.small, .medium, .large]
            let offset = Int.random(in: 0..<3)
            let cell: (PatternScaleToken) -> PatternCell = {
                .shapes(shape: shape, color: color, count: 1, rotationQuarter: 0, isOutlined: false, scale: $0, orbitCorner: nil)
            }
            let seq = [cell(scales[offset]), cell(scales[(offset + 1) % 3]), cell(scales[(offset + 2) % 3])]
            let correct = cell(scales[offset])
            let otherCol = PatternColorToken.allCases.first { $0 != color } ?? .red
            let d = [
                cell(scales[(offset + 1) % 3]),
                cell(scales[(offset + 2) % 3]),
                .shapes(shape: shape, color: otherCol, count: 1, rotationQuarter: 0, isOutlined: false, scale: scales[offset], orbitCorner: nil)
            ]
            return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .sequence(seq), ruleKind: .sequence), correct: correct, distractors: d, maxTime: maxTime)
        }
    }

    // MARK: - Medium

    private func makeDualAttributeSequence(maxTime: Double) -> Question {
        let cols = PatternColorToken.allCases.shuffled()
        if Bool.random() {
            // Rotation +90° AND alternating color
            let shape = PatternShapeToken.asymmetricRotationShapes.randomElement() ?? .triangle
            let r0 = Int.random(in: 0..<4)
            let step = Bool.random() ? 1 : 3
            let cell: (Int, PatternColorToken) -> PatternCell = { rot, col in
                .shapes(shape: shape, color: col, count: 1, rotationQuarter: ((rot % 4) + 4) % 4, isOutlined: false, scale: .large, orbitCorner: nil)
            }
            let seq = [cell(r0, cols[0]), cell(r0 + step, cols[1]), cell(r0 + 2 * step, cols[0])]
            let correct = cell(r0 + 3 * step, cols[1])
            let d = [cell(r0 + 3 * step, cols[0]), cell(r0 + 2 * step, cols[1]), cell(r0 + step, cols[1])]
            return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .sequence(seq), ruleKind: .sequence), correct: correct, distractors: d, maxTime: maxTime)
        } else {
            // Count +1 AND alternating fill
            let shape = PatternShapeToken.allCases.randomElement() ?? .diamond
            let startOut = Bool.random()
            let cell: (Int, Bool) -> PatternCell = { cnt, out in
                .shapes(shape: shape, color: cols[0], count: cnt, rotationQuarter: 0, isOutlined: out, scale: .medium, orbitCorner: nil)
            }
            let seq = [cell(1, startOut), cell(2, !startOut), cell(3, startOut)]
            let correct = cell(4, !startOut)
            let d = [cell(4, startOut), cell(3, !startOut), cell(2, !startOut)]
            return buildPatternQuestion(prompt: PatternMatrixPrompt(layout: .sequence(seq), ruleKind: .sequence), correct: correct, distractors: d, maxTime: maxTime)
        }
    }

    private func makeMiniGridMirror2x2(maxTime: Double) -> Question {
        let color = PatternColorToken.allCases.randomElement() ?? .purple
        let horizontal = Bool.random()
        let transform: (UInt16) -> UInt16 = horizontal ? MiniGridMath.flipHorizontal : MiniGridMath.flipVertical

        var m0: UInt16 = 0
        var m2: UInt16 = 0
        for _ in 0..<80 {
            let a = MiniGridMath.randomMask(minBits: 3, maxBits: 5)
            let b = MiniGridMath.randomMask(minBits: 3, maxBits: 5)
            if transform(a) != a && transform(b) != b && a != b {
                m0 = a
                m2 = b
                break
            }
        }
        if m0 == 0 {
            m0 = horizontal ? 0b110_100_000 : 0b111_010_000
            m2 = horizontal ? 0b100_110_100 : 0b001_011_000
        }
        let m1 = transform(m0)
        let target = transform(m2)
        let correct = PatternCell.miniGrid(mask: target, color: color)
        let otherFlip = horizontal ? MiniGridMath.flipVertical(m2) : MiniGridMath.flipHorizontal(m2)
        let distractors: [PatternCell] = [
            .miniGrid(mask: m2, color: color),
            .miniGrid(mask: otherFlip, color: color),
            .miniGrid(mask: MiniGridMath.rotateCW(m2), color: color),
            .miniGrid(mask: MiniGridMath.flipOneBit(target, index: 4), color: color)
        ]
        return buildPatternQuestion(
            prompt: PatternMatrixPrompt(
                layout: .grid2x2([.miniGrid(mask: m0, color: color), .miniGrid(mask: m1, color: color), .miniGrid(mask: m2, color: color)]),
                ruleKind: .miniGridMirror
            ),
            correct: correct,
            distractors: distractors,
            maxTime: maxTime
        )
    }

    // MARK: - 3x3 Latin Squares (Medium=1, Hard=2, Ultimate=3)

    private func makeLatinSquare3x3(attributes: Int, maxTime: Double) -> Question {
        let shapes = Array(PatternShapeToken.allCases.shuffled().prefix(3))
        let colors = Array(PatternColorToken.allCases.shuffled().prefix(3))
        let counts = [1, 2, 3].shuffled()
        let scales = PatternScaleToken.allCases.shuffled()

        let shift1 = Bool.random() ? 1 : 2
        let shift2 = Bool.random() ? 1 : 2
        let shift3 = Bool.random() ? 1 : 2

        let singleAttrKind = Int.random(in: 0..<3)
        let dualAttrKind = Int.random(in: 0..<3)

        let makeCell: (Int, Int) -> PatternCell = { r, c in
            let i1 = (r + shift1 * c) % 3
            let i2 = (r * shift2 + c + 1) % 3
            let i3 = (r + shift3 * c + 2) % 3

            switch attributes {
            case 1:
                if singleAttrKind == 0 {
                    return .shapes(shape: shapes[i1], color: colors[0], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                } else if singleAttrKind == 1 {
                    return .shapes(shape: shapes[0], color: colors[i1], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                } else {
                    return .shapes(shape: shapes[0], color: colors[0], count: counts[i1], rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil)
                }
            case 2:
                if dualAttrKind == 0 {
                    return .shapes(shape: shapes[i1], color: colors[i2], count: 1, rotationQuarter: 0, isOutlined: false, scale: .large, orbitCorner: nil)
                } else if dualAttrKind == 1 {
                    return .shapes(shape: shapes[i1], color: colors[0], count: counts[i2], rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil)
                } else {
                    return .shapes(shape: shapes[0], color: colors[i1], count: 1, rotationQuarter: 0, isOutlined: false, scale: scales[i2], orbitCorner: nil)
                }
            default:
                return .shapes(shape: shapes[i1], color: colors[i2], count: counts[i3], rotationQuarter: 0, isOutlined: false, scale: .medium, orbitCorner: nil)
            }
        }

        var cells: [PatternCell] = []
        for r in 0..<3 {
            for c in 0..<3 {
                cells.append(makeCell(r, c))
            }
        }
        let target = cells.removeLast()

        var distractors: [PatternCell] = []
        if case .shapes(let s, let col, let cnt, let rot, let out, let sc, let orb) = target {
            distractors.append(.shapes(shape: shapes.first { $0 != s } ?? s, color: col, count: cnt, rotationQuarter: rot, isOutlined: out, scale: sc, orbitCorner: orb))
            distractors.append(.shapes(shape: s, color: colors.first { $0 != col } ?? col, count: cnt, rotationQuarter: rot, isOutlined: out, scale: sc, orbitCorner: orb))
            distractors.append(.shapes(shape: s, color: col, count: counts.first { $0 != cnt } ?? ((cnt % 3) + 1), rotationQuarter: rot, isOutlined: out, scale: sc, orbitCorner: orb))
            distractors.append(.shapes(shape: shapes.last { $0 != s } ?? s, color: colors.last { $0 != col } ?? col, count: cnt, rotationQuarter: rot, isOutlined: out, scale: sc, orbitCorner: orb))
            distractors.append(.shapes(shape: s, color: col, count: cnt, rotationQuarter: rot, isOutlined: out, scale: scales.first { $0 != sc } ?? .small, orbitCorner: orb))
        }

        return buildPatternQuestion(
            prompt: PatternMatrixPrompt(layout: .grid3x3(cells), ruleKind: .latinSquare),
            correct: target,
            distractors: distractors,
            maxTime: maxTime
        )
    }

    // MARK: - Hard: Row-wise Rotation 3x3

    private func makeRowRotation3x3(maxTime: Double) -> Question {
        let shape = PatternShapeToken.asymmetricRotationShapes.randomElement() ?? .triangle
        let colors = Array(PatternColorToken.allCases.shuffled().prefix(3))
        let baseRot = Int.random(in: 0..<4)
        let step = Bool.random() ? 1 : 3

        var cells: [PatternCell] = []
        for r in 0..<3 {
            let rowStart = (baseRot + r) % 4
            for c in 0..<3 {
                let rot = ((rowStart + c * step) % 4 + 4) % 4
                cells.append(.shapes(shape: shape, color: colors[r], count: 1, rotationQuarter: rot, isOutlined: false, scale: .large, orbitCorner: nil))
            }
        }
        let target = cells.removeLast()
        guard case .shapes(_, let tCol, _, let tRot, _, _, _) = target else {
            return makeLatinSquare3x3(attributes: 2, maxTime: maxTime)
        }
        let distractors: [PatternCell] = [
            .shapes(shape: shape, color: tCol, count: 1, rotationQuarter: (tRot + 1) % 4, isOutlined: false, scale: .large, orbitCorner: nil),
            .shapes(shape: shape, color: tCol, count: 1, rotationQuarter: (tRot + 2) % 4, isOutlined: false, scale: .large, orbitCorner: nil),
            .shapes(shape: shape, color: tCol, count: 1, rotationQuarter: (tRot + 3) % 4, isOutlined: false, scale: .large, orbitCorner: nil),
            .shapes(shape: shape, color: colors[0], count: 1, rotationQuarter: tRot, isOutlined: false, scale: .large, orbitCorner: nil)
        ]
        return buildPatternQuestion(
            prompt: PatternMatrixPrompt(layout: .grid3x3(cells), ruleKind: .rowRotation),
            correct: target,
            distractors: distractors,
            maxTime: maxTime
        )
    }

    // MARK: - Hard / Ultimate / Godlike: Mini-Grid Boolean Operations (OR / AND / XOR)

    private func makeMiniGridBinaryOp3x3(rule: PatternMatrixRuleKind, tightNearMiss: Bool = false, maxTime: Double) -> Question {
        let color = PatternColorToken.allCases.randomElement() ?? .blue
        let op: (UInt16, UInt16) -> UInt16 = {
            switch rule {
            case .miniGridUnion: return { $0 | $1 }
            case .miniGridIntersection: return { $0 & $1 }
            default: return { $0 ^ $1 }
            }
        }()

        var rows: [(UInt16, UInt16, UInt16)] = []
        for _ in 0..<3 {
            var found: (UInt16, UInt16, UInt16)? = nil
            for _ in 0..<120 {
                let a = MiniGridMath.randomMask(minBits: 3, maxBits: 6)
                let b = MiniGridMath.randomMask(minBits: 3, maxBits: 6)
                if a == b { continue }
                let c = op(a, b) & 0x1FF
                let cnt = MiniGridMath.bitCount(c)
                if rule == .miniGridUnion && cnt >= 3 && cnt <= 7 && c != a && c != b {
                    found = (a, b, c)
                    break
                } else if rule == .miniGridIntersection && cnt >= 2 && cnt <= 5 && c != a && c != b {
                    found = (a, b, c)
                    break
                } else if rule == .miniGridXOR && cnt >= 2 && cnt <= 7 && (a & b) != 0 && c != a && c != b {
                    found = (a, b, c)
                    break
                }
            }
            if let f = found {
                rows.append(f)
            } else {
                // Guaranteed valid fallback row
                let a: UInt16 = 0b110_110_000
                let b: UInt16 = 0b011_011_000
                rows.append((a, b, op(a, b) & 0x1FF))
            }
        }

        let cells: [PatternCell] = [
            .miniGrid(mask: rows[0].0, color: color), .miniGrid(mask: rows[0].1, color: color), .miniGrid(mask: rows[0].2, color: color),
            .miniGrid(mask: rows[1].0, color: color), .miniGrid(mask: rows[1].1, color: color), .miniGrid(mask: rows[1].2, color: color),
            .miniGrid(mask: rows[2].0, color: color), .miniGrid(mask: rows[2].1, color: color)
        ]
        let targetMask = rows[2].2
        let correct = PatternCell.miniGrid(mask: targetMask, color: color)

        var distractors: [PatternCell] = []
        if tightNearMiss {
            for idx in (0..<9).shuffled() {
                distractors.append(.miniGrid(mask: MiniGridMath.flipOneBit(targetMask, index: idx), color: color))
            }
        } else {
            distractors.append(.miniGrid(mask: rows[2].0 | rows[2].1, color: color))
            distractors.append(.miniGrid(mask: rows[2].0 & rows[2].1, color: color))
            distractors.append(.miniGrid(mask: rows[2].0 ^ rows[2].1, color: color))
            distractors.append(.miniGrid(mask: MiniGridMath.flipOneBit(targetMask, index: Int.random(in: 0..<9)), color: color))
            distractors.append(.miniGrid(mask: MiniGridMath.flipOneBit(targetMask, index: Int.random(in: 0..<9)), color: color))
        }

        return buildPatternQuestion(
            prompt: PatternMatrixPrompt(layout: .grid3x3(cells), ruleKind: rule),
            correct: correct,
            distractors: distractors,
            maxTime: maxTime
        )
    }

    // MARK: - Godlike: 4-Attribute Compound & Compound Mini-Grid

    private func makeCompoundFourAttr3x3(maxTime: Double) -> Question {
        let shapes = Array(PatternShapeToken.allCases.shuffled().prefix(3))
        let colors = Array(PatternColorToken.allCases.shuffled().prefix(3))
        let startCorner = Int.random(in: 0..<4)
        let startOut = Bool.random()

        var cells: [PatternCell] = []
        for r in 0..<3 {
            for c in 0..<3 {
                cells.append(
                    .shapes(
                        shape: shapes[(r + c) % 3],
                        color: colors[(r + 2 * c) % 3],
                        count: 1,
                        rotationQuarter: 0,
                        isOutlined: ((r + c) % 2 == 0) ? startOut : !startOut,
                        scale: .medium,
                        orbitCorner: (startCorner + r + c) % 4
                    )
                )
            }
        }
        let target = cells.removeLast()
        guard case .shapes(let s, let col, _, _, let out, _, let orb) = target else {
            return makeLatinSquare3x3(attributes: 3, maxTime: maxTime)
        }
        let oVal = orb ?? 0
        // Single-attribute near-miss distractors
        let distractors: [PatternCell] = [
            .shapes(shape: s, color: col, count: 1, rotationQuarter: 0, isOutlined: !out, scale: .medium, orbitCorner: oVal),
            .shapes(shape: s, color: col, count: 1, rotationQuarter: 0, isOutlined: out, scale: .medium, orbitCorner: (oVal + 1) % 4),
            .shapes(shape: s, color: colors.first { $0 != col } ?? col, count: 1, rotationQuarter: 0, isOutlined: out, scale: .medium, orbitCorner: oVal),
            .shapes(shape: shapes.first { $0 != s } ?? s, color: col, count: 1, rotationQuarter: 0, isOutlined: out, scale: .medium, orbitCorner: oVal)
        ]
        return buildPatternQuestion(
            prompt: PatternMatrixPrompt(layout: .grid3x3(cells), ruleKind: .latinSquare),
            correct: target,
            distractors: distractors,
            maxTime: maxTime
        )
    }

    private func makeMiniGridCompound3x3(maxTime: Double) -> Question {
        let color = PatternColorToken.allCases.randomElement() ?? .teal
        var base: UInt16 = 0b110_100_010
        for _ in 0..<80 {
            let m = MiniGridMath.randomMask(minBits: 3, maxBits: 5)
            if MiniGridMath.rotateCW(m) != m && MiniGridMath.flipVertical(m) != m {
                base = m
                break
            }
        }
        // Row rotates +90° CW across columns; moving down rows flips vertically
        var cells: [PatternCell] = []
        for r in 0..<3 {
            let rowBase = (r % 2 == 0) ? base : MiniGridMath.flipVertical(base)
            var current = rowBase
            for c in 0..<3 {
                if c > 0 { current = MiniGridMath.rotateCW(current) }
                cells.append(.miniGrid(mask: current, color: color))
            }
        }
        let target = cells.removeLast()
        guard case .miniGrid(let tMask, _) = target else {
            return makeMiniGridBinaryOp3x3(rule: .miniGridXOR, maxTime: maxTime)
        }
        let distractors: [PatternCell] = [
            .miniGrid(mask: MiniGridMath.rotateCW(tMask), color: color),
            .miniGrid(mask: MiniGridMath.flipHorizontal(tMask), color: color),
            .miniGrid(mask: MiniGridMath.flipVertical(tMask), color: color),
            .miniGrid(mask: MiniGridMath.flipOneBit(tMask, index: 2), color: color)
        ]
        return buildPatternQuestion(
            prompt: PatternMatrixPrompt(layout: .grid3x3(cells), ruleKind: .miniGridCompound),
            correct: target,
            distractors: distractors,
            maxTime: maxTime
        )
    }
}
