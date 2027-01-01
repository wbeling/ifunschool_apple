import Foundation

// MARK: - Coordinate Grids & Transformations Models (Pure Foundation)

struct GridPoint: Equatable, Hashable {
    let x: Int
    let y: Int
    let label: String
    let colorName: String

    var signatureToken: String {
        "\(label)(\(x),\(y))"
    }
}

enum GridMirrorLine: String, Equatable {
    case none
    case xAxis
    case yAxis
    case diagYEqualsX
    case diagYEqualsNegX
}

struct GridLineOverlay: Equatable {
    let m: Int
    let b: Int
}

struct CoordinateGridPrompt: Equatable {
    let minCoord: Int
    let maxCoord: Int
    let points: [GridPoint]
    let showGuides: Bool
    let showQuadrantLabels: Bool
    let connectPoints: Bool
    let mirrorLine: GridMirrorLine
    let lineOverlay: GridLineOverlay?
    let badgeText: String?

    var signature: String {
        let pts = points.map(\.signatureToken).joined(separator: "_")
        let lineSig = lineOverlay.map { "L\($0.m)_\($0.b)" } ?? "Ln"
        return "CG_\(minCoord)_\(maxCoord)_\(pts)_g\(showGuides ? 1 : 0)_q\(showQuadrantLabels ? 1 : 0)_c\(connectPoints ? 1 : 0)_\(mirrorLine.rawValue)_\(lineSig)_\(badgeText ?? "")"
    }
}

// MARK: - Exact Coordinate Transformation Math Helpers

enum CoordMath {
    static func reflectX(_ x: Int, _ y: Int) -> (Int, Int) { (x, -y) }
    static func reflectY(_ x: Int, _ y: Int) -> (Int, Int) { (-x, y) }
    static func reflectOrigin(_ x: Int, _ y: Int) -> (Int, Int) { (-x, -y) }
    static func reflectYEqualsX(_ x: Int, _ y: Int) -> (Int, Int) { (y, x) }
    static func reflectYEqualsNegX(_ x: Int, _ y: Int) -> (Int, Int) { (-y, -x) }
    static func rotate90CW(_ x: Int, _ y: Int) -> (Int, Int) { (y, -x) }
    static func rotate90CCW(_ x: Int, _ y: Int) -> (Int, Int) { (-y, x) }

    static func quadrant(_ x: Int, _ y: Int) -> String? {
        if x > 0 && y > 0 { return "I" }
        if x < 0 && y > 0 { return "II" }
        if x < 0 && y < 0 { return "III" }
        if x > 0 && y < 0 { return "IV" }
        return nil
    }

    static func formatPoint(_ x: Int, _ y: Int) -> String {
        "(\(x), \(y))"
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

    static func reducedSlope(dx: Int, dy: Int) -> String {
        guard dx != 0 else { return "∞" }
        if dy == 0 { return "0" }
        let neg = (dx < 0) != (dy < 0)
        let g = gcd(dx, dy)
        let num = abs(dy) / g
        let den = abs(dx) / g
        let sign = neg ? "-" : ""
        if den == 1 { return "\(sign)\(num)" }
        return "\(sign)\(num)/\(den)"
    }

    static func formatLineEquation(m: Int, b: Int) -> String {
        if m == 0 { return "y = \(b)" }
        let slopeTerm: String
        if m == 1 {
            slopeTerm = "x"
        } else if m == -1 {
            slopeTerm = "-x"
        } else {
            slopeTerm = "\(m)x"
        }
        if b == 0 { return "y = \(slopeTerm)" }
        if b > 0 { return "y = \(slopeTerm) + \(b)" }
        return "y = \(slopeTerm) - \(abs(b))"
    }
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func coordLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    private func coordFormat(_ key: String, fallback: String, _ args: CVarArg...) -> String {
        let template = coordLocalized(key, fallback: fallback)
        return String(format: template, arguments: args)
    }

    private func coordMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 12
        case .easy: return 14
        case .medium: return 16
        case .hard: return 18
        case .ultimate: return 20
        case .godlike: return 24
        }
    }

    private func buildPointOptions(correct: (Int, Int), traps: [(Int, Int)]) -> (options: [String], correctIndex: Int) {
        let correctStr = CoordMath.formatPoint(correct.0, correct.1)
        var list: [String] = [correctStr]
        var seen: Set<String> = [correctStr]

        let extras: [(Int, Int)] = [
            (correct.1, correct.0),
            (-correct.0, correct.1),
            (correct.0, -correct.1),
            (-correct.0, -correct.1),
            (correct.0 + 1, correct.1),
            (correct.0 - 1, correct.1),
            (correct.0, correct.1 + 1),
            (correct.0, correct.1 - 1),
            (correct.0 + 2, correct.1 - 1)
        ]

        for pt in traps + extras {
            let s = CoordMath.formatPoint(pt.0, pt.1)
            if !seen.contains(s) {
                seen.insert(s)
                list.append(s)
                if list.count == 4 { break }
            }
        }
        list.shuffle()
        return (list, list.firstIndex(of: correctStr) ?? 0)
    }

    private func buildStringOptions(correct: String, traps: [String]) -> (options: [String], correctIndex: Int) {
        var list: [String] = [correct]
        var seen: Set<String> = [correct]
        for t in traps where !seen.contains(t) {
            seen.insert(t)
            list.append(t)
            if list.count == 4 { break }
        }
        list.shuffle()
        return (list, list.firstIndex(of: correct) ?? 0)
    }

    private func formatShiftBadge(dx: Int, dy: Int) -> String {
        var parts: [String] = []
        if dx > 0 { parts.append("+\(dx) →") }
        if dx < 0 { parts.append("−\(abs(dx)) ←") }
        if dy > 0 { parts.append("+\(dy) ↑") }
        if dy < 0 { parts.append("−\(abs(dy)) ↓") }
        return parts.joined(separator: ", ")
    }

    func generateCoordinateGrid(level: GameLevel, maxTime: Double) -> Question {
        let timeLimit = coordMaxTime(for: level)
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            return roll < 65
                ? makeReadPointQuestion(minCoord: 0, maxCoord: 5, requireNegative: false, maxTime: timeLimit)
                : makeTranslateQuestion(minCoord: 0, maxCoord: 5, singleAxisOnly: true, maxTime: timeLimit)

        case .easy:
            if roll < 42 {
                return makeReadPointQuestion(minCoord: -5, maxCoord: 5, requireNegative: true, maxTime: timeLimit)
            } else if roll < 74 {
                return makeQuadrantQuestion(maxTime: timeLimit)
            } else {
                return makeTranslateQuestion(minCoord: -5, maxCoord: 5, singleAxisOnly: true, maxTime: timeLimit)
            }

        case .medium:
            if roll < 34 {
                return makeReflectionQuestion(mirror: .xAxis, maxTime: timeLimit)
            } else if roll < 66 {
                return makeReflectionQuestion(mirror: .yAxis, maxTime: timeLimit)
            } else if roll < 86 {
                return makeTranslateQuestion(minCoord: -5, maxCoord: 5, singleAxisOnly: false, maxTime: timeLimit)
            } else {
                return makeQuadrantQuestion(maxTime: timeLimit)
            }

        case .hard:
            if roll < 26 {
                return makeOriginReflectionQuestion(maxTime: timeLimit)
            } else if roll < 54 {
                return makeRotation90Question(clockwise: Bool.random(), maxTime: timeLimit)
            } else if roll < 78 {
                return makeMidpointQuestion(maxTime: timeLimit)
            } else {
                return makeManhattanDistanceQuestion(maxTime: timeLimit)
            }

        case .ultimate:
            if roll < 28 {
                return makeReflectionQuestion(mirror: Bool.random() ? .diagYEqualsX : .diagYEqualsNegX, maxTime: timeLimit)
            } else if roll < 56 {
                return makeSlopeQuestion(maxTime: timeLimit)
            } else if roll < 80 {
                return makeEuclideanDistanceQuestion(maxTime: timeLimit)
            } else {
                return makeTwoStepTransformQuestion(compoundHard: false, maxTime: timeLimit)
            }

        case .godlike:
            if roll < 28 {
                return makeTwoStepTransformQuestion(compoundHard: true, maxTime: timeLimit)
            } else if roll < 56 {
                return makeLineEquationQuestion(maxTime: timeLimit)
            } else if roll < 76 {
                return makeReverseMidpointQuestion(maxTime: timeLimit)
            } else {
                return makeMultiSelectCoordQuestion(maxTime: timeLimit)
            }
        }
    }

    // MARK: - Beginner & Easy Builders

    private func makeReadPointQuestion(minCoord: Int, maxCoord: Int, requireNegative: Bool, maxTime: Double) -> Question {
        var x = 0
        var y = 0
        for _ in 0..<60 {
            x = Int.random(in: (minCoord == 0 ? 1 : -4)...4)
            y = Int.random(in: (minCoord == 0 ? 1 : -4)...4)
            if x == 0 && y == 0 { continue }
            if x == y { continue }
            if requireNegative && x >= 0 && y >= 0 { continue }
            break
        }
        let built = buildPointOptions(
            correct: (x, y),
            traps: [(y, x), (-x, y), (x, -y), (x + 1, y), (x, y - 1)]
        )
        let sub = coordLocalized("coord_subtext_read_point", fallback: "What are the coordinates of P?")
        return Question(
            text: "P = ?",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: minCoord,
                maxCoord: maxCoord,
                points: [GridPoint(x: x, y: y, label: "P", colorName: "blue")],
                showGuides: true,
                showQuadrantLabels: minCoord < 0,
                connectPoints: false,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: nil
            )
        )
    }

    private func makeQuadrantQuestion(maxTime: Double) -> Question {
        let x = [-4, -3, -2, -1, 1, 2, 3, 4].randomElement() ?? -2
        let y = [-4, -3, -2, -1, 1, 2, 3, 4].randomElement() ?? 3
        let correct = CoordMath.quadrant(x, y) ?? "I"
        let opts = ["I", "II", "III", "IV"].shuffled()
        let sub = coordLocalized("coord_subtext_quadrant", fallback: "Which quadrant is point P in?")
        return Question(
            text: "P = \(CoordMath.formatPoint(x, y))",
            subtext: sub,
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [GridPoint(x: x, y: y, label: "P", colorName: "purple")],
                showGuides: false,
                showQuadrantLabels: false,
                connectPoints: false,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: nil
            )
        )
    }

    private func makeTranslateQuestion(minCoord: Int, maxCoord: Int, singleAxisOnly: Bool, maxTime: Double) -> Question {
        var x = 1, y = 1, dx = 2, dy = 0
        for _ in 0..<80 {
            let startMin = minCoord == 0 ? 0 : -4
            let startMax = minCoord == 0 ? 4 : 4
            let ax = Int.random(in: startMin...startMax)
            let ay = Int.random(in: startMin...startMax)
            let tdx: Int
            let tdy: Int
            if singleAxisOnly {
                if Bool.random() {
                    tdx = [-3, -2, -1, 1, 2, 3].randomElement() ?? 2
                    tdy = 0
                } else {
                    tdx = 0
                    tdy = [-3, -2, -1, 1, 2, 3].randomElement() ?? 2
                }
            } else {
                tdx = [-3, -2, -1, 1, 2, 3].randomElement() ?? 2
                tdy = [-3, -2, -1, 1, 2, 3].randomElement() ?? -2
            }
            let nx = ax + tdx
            let ny = ay + tdy
            if nx >= minCoord && nx <= maxCoord && ny >= minCoord && ny <= maxCoord && (nx != ax || ny != ay) {
                x = ax; y = ay; dx = tdx; dy = tdy
                break
            }
        }
        let target = (x + dx, y + dy)
        let badge = formatShiftBadge(dx: dx, dy: dy)
        let built = buildPointOptions(
            correct: target,
            traps: [(x - dx, y - dy), (x + dy, y + dx), (target.0 + 1, target.1), (target.0, target.1 - 1)]
        )
        let sub = coordLocalized("coord_subtext_translate", fallback: "Find the new coordinates of P:")
        return Question(
            text: "P\(CoordMath.formatPoint(x, y))  \(badge)",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: minCoord,
                maxCoord: maxCoord,
                points: [GridPoint(x: x, y: y, label: "P", colorName: "green")],
                showGuides: true,
                showQuadrantLabels: minCoord < 0,
                connectPoints: false,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: badge
            )
        )
    }

    // MARK: - Reflection & Rotation Builders

    private func makeReflectionQuestion(mirror: GridMirrorLine, maxTime: Double) -> Question {
        var x = 2, y = 4
        for _ in 0..<80 {
            x = [-4, -3, -2, -1, 1, 2, 3, 4].randomElement() ?? 2
            y = [-4, -3, -2, -1, 1, 2, 3, 4].randomElement() ?? 4
            if abs(x) != abs(y) { break }
        }
        let target: (Int, Int)
        let subKey: String
        let fallback: String
        let badge: String
        switch mirror {
        case .xAxis:
            target = CoordMath.reflectX(x, y)
            subKey = "coord_subtext_reflect_x"
            fallback = "Reflect P across the x-axis:"
            badge = "Mirror: x-axis"
        case .yAxis:
            target = CoordMath.reflectY(x, y)
            subKey = "coord_subtext_reflect_y"
            fallback = "Reflect P across the y-axis:"
            badge = "Mirror: y-axis"
        case .diagYEqualsX:
            target = CoordMath.reflectYEqualsX(x, y)
            subKey = "coord_subtext_reflect_yx"
            fallback = "Reflect P across y = x:"
            badge = "Mirror: y = x"
        default:
            target = CoordMath.reflectYEqualsNegX(x, y)
            subKey = "coord_subtext_reflect_neg_yx"
            fallback = "Reflect P across y = −x:"
            badge = "Mirror: y = −x"
        }

        let built = buildPointOptions(
            correct: target,
            traps: [CoordMath.reflectX(x, y), CoordMath.reflectY(x, y), CoordMath.reflectOrigin(x, y), CoordMath.reflectYEqualsX(x, y), CoordMath.reflectYEqualsNegX(x, y)]
        )
        let sub = coordLocalized(subKey, fallback: fallback)
        return Question(
            text: "\(badge) • P\(CoordMath.formatPoint(x, y))",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [GridPoint(x: x, y: y, label: "P", colorName: "orange")],
                showGuides: true,
                showQuadrantLabels: true,
                connectPoints: false,
                mirrorLine: mirror,
                lineOverlay: nil,
                badgeText: badge
            )
        )
    }

    private func makeOriginReflectionQuestion(maxTime: Double) -> Question {
        var x = 2, y = -3
        for _ in 0..<60 {
            x = [-4, -3, -2, -1, 1, 2, 3, 4].randomElement() ?? 2
            y = [-4, -3, -2, -1, 1, 2, 3, 4].randomElement() ?? -3
            if abs(x) != abs(y) { break }
        }
        let target = CoordMath.reflectOrigin(x, y)
        let built = buildPointOptions(
            correct: target,
            traps: [CoordMath.reflectX(x, y), CoordMath.reflectY(x, y), CoordMath.rotate90CW(x, y), CoordMath.rotate90CCW(x, y)]
        )
        let sub = coordLocalized("coord_subtext_reflect_origin", fallback: "Reflect P across the origin (180°):")
        return Question(
            text: "180° • P\(CoordMath.formatPoint(x, y))",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [
                    GridPoint(x: x, y: y, label: "P", colorName: "red"),
                    GridPoint(x: 0, y: 0, label: "O", colorName: "purple")
                ],
                showGuides: true,
                showQuadrantLabels: true,
                connectPoints: true,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: "180° @ (0, 0)"
            )
        )
    }

    private func makeRotation90Question(clockwise: Bool, maxTime: Double) -> Question {
        var x = 2, y = 4
        for _ in 0..<60 {
            x = [-4, -3, -2, -1, 1, 2, 3, 4].randomElement() ?? 2
            y = [-4, -3, -2, -1, 1, 2, 3, 4].randomElement() ?? 4
            if abs(x) != abs(y) { break }
        }
        let target = clockwise ? CoordMath.rotate90CW(x, y) : CoordMath.rotate90CCW(x, y)
        let sub = clockwise
            ? coordLocalized("coord_subtext_rotate_cw", fallback: "Rotate P 90° clockwise around (0, 0):")
            : coordLocalized("coord_subtext_rotate_ccw", fallback: "Rotate P 90° counter-clockwise around (0, 0):")
        let badge = clockwise ? "90° CW ↻" : "90° CCW ↺"
        let built = buildPointOptions(
            correct: target,
            traps: [CoordMath.rotate90CW(x, y), CoordMath.rotate90CCW(x, y), CoordMath.reflectOrigin(x, y), CoordMath.reflectX(x, y), CoordMath.reflectY(x, y)]
        )
        return Question(
            text: "\(badge) • P\(CoordMath.formatPoint(x, y))",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [GridPoint(x: x, y: y, label: "P", colorName: "blue")],
                showGuides: true,
                showQuadrantLabels: true,
                connectPoints: false,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: badge
            )
        )
    }

    // MARK: - Segment, Slope, Distance & Line Builders

    private func makeMidpointQuestion(maxTime: Double) -> Question {
        var ax = -2, ay = -2, bx = 4, by = 2
        for _ in 0..<80 {
            let tAx = Int.random(in: -4...4)
            let tAy = Int.random(in: -4...4)
            let tBx = Int.random(in: -4...4)
            let tBy = Int.random(in: -4...4)
            if (tAx == tBx && tAy == tBy) { continue }
            if ((tAx + tBx) % 2 == 0) && ((tAy + tBy) % 2 == 0) && (abs(tAx - tBx) >= 2 || abs(tAy - tBy) >= 2) {
                ax = tAx; ay = tAy; bx = tBx; by = tBy
                break
            }
        }
        let mx = (ax + bx) / 2
        let my = (ay + by) / 2
        let built = buildPointOptions(correct: (mx, my), traps: [(mx + 1, my), (mx, my + 1), (ax + bx, ay + by), (my, mx)])
        let sub = coordLocalized("coord_subtext_midpoint", fallback: "Find the midpoint of segment AB:")
        return Question(
            text: "A\(CoordMath.formatPoint(ax, ay)), B\(CoordMath.formatPoint(bx, by))",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [
                    GridPoint(x: ax, y: ay, label: "A", colorName: "blue"),
                    GridPoint(x: bx, y: by, label: "B", colorName: "orange")
                ],
                showGuides: false,
                showQuadrantLabels: false,
                connectPoints: true,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: "M = ?"
            )
        )
    }

    private func makeReverseMidpointQuestion(maxTime: Double) -> Question {
        var ax = -2, ay = 1, mx = 1, my = 0
        for _ in 0..<80 {
            let tAx = Int.random(in: -4...4)
            let tAy = Int.random(in: -4...4)
            let tMx = Int.random(in: -2...2)
            let tMy = Int.random(in: -2...2)
            let bx = 2 * tMx - tAx
            let by = 2 * tMy - tAy
            if (tAx != tMx || tAy != tMy) && abs(bx) <= 5 && abs(by) <= 5 && (abs(bx) <= 4 || abs(by) <= 4) {
                ax = tAx; ay = tAy; mx = tMx; my = tMy
                break
            }
        }
        let target = (2 * mx - ax, 2 * my - ay)
        let built = buildPointOptions(
            correct: target,
            traps: [(mx + (mx - ax) / 2, my + (my - ay) / 2), (2 * ax - mx, 2 * ay - my), (target.0 + 1, target.1), (target.0, target.1 - 1)]
        )
        let sub = coordLocalized("coord_subtext_reverse_midpoint", fallback: "M is the midpoint of AB. Find B:")
        return Question(
            text: "A\(CoordMath.formatPoint(ax, ay)), M\(CoordMath.formatPoint(mx, my))",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [
                    GridPoint(x: ax, y: ay, label: "A", colorName: "blue"),
                    GridPoint(x: mx, y: my, label: "M", colorName: "purple")
                ],
                showGuides: false,
                showQuadrantLabels: false,
                connectPoints: true,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: "B = ?"
            )
        )
    }

    private func makeManhattanDistanceQuestion(maxTime: Double) -> Question {
        var ax = -2, ay = 1, bx = 3, by = -2
        for _ in 0..<60 {
            let tAx = Int.random(in: -4...4)
            let tAy = Int.random(in: -4...4)
            let tBx = Int.random(in: -4...4)
            let tBy = Int.random(in: -4...4)
            let d = abs(tAx - tBx) + abs(tAy - tBy)
            if d >= 3 && d <= 12 && tAx != tBx && tAy != tBy {
                ax = tAx; ay = tAy; bx = tBx; by = tBy
                break
            }
        }
        let dist = abs(ax - bx) + abs(ay - by)
        let traps = [dist - 1, dist + 1, dist + 2, dist - 2, max(1, abs(abs(ax - bx) - abs(ay - by)))].filter { $0 > 0 && $0 != dist }
        let built = buildStringOptions(correct: "\(dist)", traps: traps.map(String.init))
        let sub = coordLocalized("coord_subtext_manhattan", fallback: "Find the grid (Manhattan) distance A → B:")
        return Question(
            text: "A\(CoordMath.formatPoint(ax, ay)) → B\(CoordMath.formatPoint(bx, by))",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [
                    GridPoint(x: ax, y: ay, label: "A", colorName: "green"),
                    GridPoint(x: bx, y: by, label: "B", colorName: "red")
                ],
                showGuides: false,
                showQuadrantLabels: false,
                connectPoints: false,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: "|Δx| + |Δy| = ?"
            )
        )
    }

    private func makeEuclideanDistanceQuestion(maxTime: Double) -> Question {
        let triples: [(Int, Int, Int)] = [
            (3, 4, 5), (4, 3, 5), (-3, 4, 5), (3, -4, 5), (-4, 3, 5), (4, -3, 5),
            (6, 8, 10), (8, 6, 10), (0, 6, 6), (6, 0, 6), (0, 7, 7), (7, 0, 7), (0, 8, 8), (8, 0, 8)
        ]
        var ax = -2, ay = -2, bx = 1, by = 2, dist = 5
        for _ in 0..<80 {
            let t = triples.randomElement()!
            let startX = Int.random(in: -4...4)
            let startY = Int.random(in: -4...4)
            let endX = startX + t.0
            let endY = startY + t.1
            if abs(endX) <= 4 && abs(endY) <= 4 {
                ax = startX; ay = startY; bx = endX; by = endY; dist = t.2
                break
            }
        }
        let built = buildStringOptions(
            correct: "\(dist)",
            traps: [dist + 1, dist + 2, abs(ax - bx) + abs(ay - by), max(1, dist - 1), dist + 3].filter { $0 > 0 && $0 != dist }.map(String.init)
        )
        let sub = coordLocalized("coord_subtext_distance", fallback: "Find the exact distance between A and B:")
        return Question(
            text: "A\(CoordMath.formatPoint(ax, ay)), B\(CoordMath.formatPoint(bx, by))",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [
                    GridPoint(x: ax, y: ay, label: "A", colorName: "blue"),
                    GridPoint(x: bx, y: by, label: "B", colorName: "red")
                ],
                showGuides: false,
                showQuadrantLabels: false,
                connectPoints: true,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: "d(A, B) = ?"
            )
        )
    }

    private func makeSlopeQuestion(maxTime: Double) -> Question {
        var ax = -2, ay = -1, bx = 2, by = 3
        for _ in 0..<80 {
            let tAx = Int.random(in: -4...3)
            let tAy = Int.random(in: -4...4)
            let tBx = Int.random(in: -3...4)
            let tBy = Int.random(in: -4...4)
            if tAx != tBx && abs(tBx - tAx) <= 4 && abs(tBy - tAy) <= 4 {
                ax = tAx; ay = tAy; bx = tBx; by = tBy
                break
            }
        }
        let dx = bx - ax
        let dy = by - ay
        let correct = CoordMath.reducedSlope(dx: dx, dy: dy)
        let pool = [
            CoordMath.reducedSlope(dx: dx, dy: -dy),
            CoordMath.reducedSlope(dx: dy, dy: dx),
            CoordMath.reducedSlope(dx: dx, dy: dy + 1),
            "1", "-1", "2", "-2", "1/2", "-1/2", "0"
        ].filter { $0 != "∞" && $0 != correct }
        let built = buildStringOptions(correct: correct, traps: pool)
        let sub = coordLocalized("coord_subtext_slope", fallback: "What is the slope of line AB?")
        return Question(
            text: "A\(CoordMath.formatPoint(ax, ay)), B\(CoordMath.formatPoint(bx, by))",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [
                    GridPoint(x: ax, y: ay, label: "A", colorName: "blue"),
                    GridPoint(x: bx, y: by, label: "B", colorName: "orange")
                ],
                showGuides: false,
                showQuadrantLabels: false,
                connectPoints: true,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: "m = Δy / Δx"
            )
        )
    }

    private func makeTwoStepTransformQuestion(compoundHard: Bool, maxTime: Double) -> Question {
        var x = 2, y = 3
        for _ in 0..<80 {
            x = [-4, -3, -2, -1, 1, 2, 3, 4].randomElement() ?? 2
            y = [-4, -3, -2, -1, 1, 2, 3, 4].randomElement() ?? 3
            if abs(x) != abs(y) { break }
        }
        let target: (Int, Int)
        let badge: String
        let mirror: GridMirrorLine

        if !compoundHard {
            let reflectXAxis = Bool.random()
            let mid = reflectXAxis ? CoordMath.reflectX(x, y) : CoordMath.reflectY(x, y)
            var dx = [-2, -1, 1, 2].randomElement() ?? 1
            var dy = [-2, -1, 1, 2].randomElement() ?? -1
            if abs(mid.0 + dx) > 5 { dx = -dx }
            if abs(mid.1 + dy) > 5 { dy = -dy }
            target = (mid.0 + dx, mid.1 + dy)
            mirror = reflectXAxis ? .xAxis : .yAxis
            badge = (reflectXAxis ? "Reflect x" : "Reflect y") + " → " + formatShiftBadge(dx: dx, dy: dy)
        } else {
            if Bool.random() {
                let cw = Bool.random()
                let mid = cw ? CoordMath.rotate90CW(x, y) : CoordMath.rotate90CCW(x, y)
                let rx = Bool.random()
                target = rx ? CoordMath.reflectX(mid.0, mid.1) : CoordMath.reflectY(mid.0, mid.1)
                mirror = rx ? .xAxis : .yAxis
                badge = (cw ? "90° CW" : "90° CCW") + " → " + (rx ? "Reflect x" : "Reflect y")
            } else {
                let mid = CoordMath.reflectYEqualsX(x, y)
                var dx = [-2, -1, 1, 2].randomElement() ?? 1
                var dy = [-2, -1, 1, 2].randomElement() ?? -1
                if abs(mid.0 + dx) > 5 { dx = -dx }
                if abs(mid.1 + dy) > 5 { dy = -dy }
                target = (mid.0 + dx, mid.1 + dy)
                mirror = .diagYEqualsX
                badge = "y = x → " + formatShiftBadge(dx: dx, dy: dy)
            }
        }

        let built = buildPointOptions(
            correct: target,
            traps: [CoordMath.reflectOrigin(x, y), CoordMath.reflectX(x, y), CoordMath.reflectY(x, y), (target.1, target.0), (-target.0, target.1)]
        )
        let sub = coordLocalized("coord_subtext_two_step", fallback: "Apply both transformations to P:")
        return Question(
            text: "P\(CoordMath.formatPoint(x, y))  \(badge)",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [GridPoint(x: x, y: y, label: "P", colorName: "purple")],
                showGuides: true,
                showQuadrantLabels: true,
                connectPoints: false,
                mirrorLine: mirror,
                lineOverlay: nil,
                badgeText: badge
            )
        )
    }

    private func makeLineEquationQuestion(maxTime: Double) -> Question {
        let m = [-2, -1, 1, 2].randomElement() ?? 2
        let b = [-3, -2, -1, 0, 1, 2, 3].randomElement() ?? 1
        let correct = CoordMath.formatLineEquation(m: m, b: b)

        var linePts: [GridPoint] = [GridPoint(x: 0, y: b, label: "A", colorName: "blue")]
        let x2 = abs(m * 1 + b) <= 4 ? 1 : -1
        linePts.append(GridPoint(x: x2, y: m * x2 + b, label: "B", colorName: "orange"))

        let traps = [
            CoordMath.formatLineEquation(m: -m, b: b),
            CoordMath.formatLineEquation(m: m, b: -b),
            CoordMath.formatLineEquation(m: -m, b: -b),
            CoordMath.formatLineEquation(m: m == 1 ? 2 : 1, b: b),
            CoordMath.formatLineEquation(m: m == -1 ? -2 : -1, b: b),
            CoordMath.formatLineEquation(m: m, b: b == 0 ? 1 : b + 1),
            CoordMath.formatLineEquation(m: m, b: b - 1),
            CoordMath.formatLineEquation(m: -m, b: b + 1),
            CoordMath.formatLineEquation(m: m, b: b + 2)
        ]
        let built = buildStringOptions(correct: correct, traps: traps)
        let sub = coordLocalized("coord_subtext_line_eq", fallback: "What is the equation of this line?")
        return Question(
            text: "y = ?",
            subtext: sub,
            options: built.options,
            correctIndex: built.correctIndex,
            maxTime: maxTime,
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: linePts,
                showGuides: false,
                showQuadrantLabels: false,
                connectPoints: false,
                mirrorLine: .none,
                lineOverlay: GridLineOverlay(m: m, b: b),
                badgeText: "y = mx + b"
            )
        )
    }

    private func makeMultiSelectCoordQuestion(maxTime: Double) -> Question {
        if Bool.random() {
            // Select all points on y = mx + b
            let m = [-2, -1, 1, 2].randomElement() ?? 1
            let b = [-2, -1, 0, 1, 2].randomElement() ?? 1
            let eq = CoordMath.formatLineEquation(m: m, b: b)
            var onLine: [(Int, Int)] = []
            var offLine: [(Int, Int)] = []
            for x in -3...3 {
                let yOn = m * x + b
                if abs(yOn) <= 5 {
                    onLine.append((x, yOn))
                }
                for dy in [-2, -1, 1, 2] {
                    let yOff = yOn + dy
                    if abs(yOff) <= 5 {
                        offLine.append((x, yOff))
                    }
                }
            }
            let numCorrect = min(max(1, Int.random(in: 1...3)), onLine.count)
            var chosen = Array(onLine.shuffled().prefix(numCorrect)) + Array(offLine.shuffled().prefix(4 - numCorrect))
            chosen = Array(Set(chosen.map { "\($0.0),\($0.1)" })).compactMap { str -> (Int, Int)? in
                let p = str.split(separator: ",")
                guard p.count == 2, let x = Int(p[0]), let y = Int(p[1]) else { return nil }
                return (x, y)
            }
            // Pad if dedup shrank below 4
            for pt in offLine.shuffled() where chosen.count < 4 && !chosen.contains(where: { $0.0 == pt.0 && $0.1 == pt.1 }) {
                chosen.append(pt)
            }
            chosen.shuffle()
            var correctIndices = Set<Int>()
            for (idx, pt) in chosen.enumerated() where pt.1 == m * pt.0 + b {
                correctIndices.insert(idx)
            }
            if !correctIndices.isEmpty && correctIndices.count < 4 {
                let sub = coordLocalized("coord_subtext_multiselect_line", fallback: "Select all points on this line:")
                return Question(
                    text: eq,
                    subtext: sub,
                    options: chosen.map { CoordMath.formatPoint($0.0, $0.1) },
                    correctIndex: correctIndices.min() ?? 0,
                    maxTime: maxTime,
                    interactionMode: .multiSelect(correctIndices: correctIndices),
                    coordinateGridPrompt: CoordinateGridPrompt(
                        minCoord: -5,
                        maxCoord: 5,
                        points: [],
                        showGuides: false,
                        showQuadrantLabels: false,
                        connectPoints: false,
                        mirrorLine: .none,
                        lineOverlay: GridLineOverlay(m: m, b: b),
                        badgeText: eq
                    )
                )
            }
        }

        // Select all points in Quadrant II / III / IV
        let targetQuad = ["II", "III", "IV"].randomElement() ?? "II"
        var matching: [(Int, Int)] = []
        var nonMatching: [(Int, Int)] = []
        for x in [-4, -3, -2, -1, 1, 2, 3, 4] {
            for y in [-4, -3, -2, -1, 1, 2, 3, 4] {
                if CoordMath.quadrant(x, y) == targetQuad {
                    matching.append((x, y))
                } else {
                    nonMatching.append((x, y))
                }
            }
        }
        let numCorrect = Int.random(in: 1...3)
        var chosen = Array(matching.shuffled().prefix(numCorrect)) + Array(nonMatching.shuffled().prefix(4 - numCorrect))
        chosen.shuffle()
        var correctIndices = Set<Int>()
        for (idx, pt) in chosen.enumerated() where CoordMath.quadrant(pt.0, pt.1) == targetQuad {
            correctIndices.insert(idx)
        }
        let sub = coordFormat("coord_subtext_multiselect_quad_format", fallback: "Select all points in Quadrant %@:", targetQuad)
        return Question(
            text: "Q \(targetQuad)",
            subtext: sub,
            options: chosen.map { CoordMath.formatPoint($0.0, $0.1) },
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime,
            interactionMode: .multiSelect(correctIndices: correctIndices),
            coordinateGridPrompt: CoordinateGridPrompt(
                minCoord: -5,
                maxCoord: 5,
                points: [],
                showGuides: false,
                showQuadrantLabels: false,
                connectPoints: false,
                mirrorLine: .none,
                lineOverlay: nil,
                badgeText: "Q \(targetQuad)"
            )
        )
    }
}
