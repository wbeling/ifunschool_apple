import Foundation

// MARK: - Computing: Balance Scale Logic (63)

enum ScaleTokenShape: String, CaseIterable, Hashable {
    case circle
    case square
    case triangle
    case diamond
    case star
    case hexagon
    case heart
    case moon

    var symbolName: String {
        switch self {
        case .circle: return "circle.fill"
        case .square: return "square.fill"
        case .triangle: return "triangle.fill"
        case .diamond: return "diamond.fill"
        case .star: return "star.fill"
        case .hexagon: return "hexagon.fill"
        case .heart: return "heart.fill"
        case .moon: return "moon.fill"
        }
    }

    var localizedName: String {
        NSLocalizedString("scale_shape_\(rawValue)", comment: rawValue.capitalized)
    }
}

struct ScaleToken: Equatable, Hashable, Identifiable {
    let id: Int
    let shape: ScaleTokenShape
    let colorName: String

    static let colorPalette: [String] = [
        "RED", "BLUE", "GREEN", "ORANGE", "PURPLE", "TEAL", "PINK", "BROWN"
    ]
}

enum ScaleRelation: String, Equatable, Hashable {
    case leftHeavier
    case rightHeavier
    case balanced

    var flipped: ScaleRelation {
        switch self {
        case .leftHeavier: return .rightHeavier
        case .rightHeavier: return .leftHeavier
        case .balanced: return .balanced
        }
    }
}

struct BalanceScaleClue: Equatable, Hashable {
    let left: [ScaleToken]
    let right: [ScaleToken]
    let relation: ScaleRelation
}

enum BalanceScaleGoal: String, Equatable, Hashable {
    case heaviest
    case lightest
    case secondHeaviest
    case orderLightToHeavy

    var promptKey: String {
        switch self {
        case .heaviest: return "prompt_scale_heaviest"
        case .lightest: return "prompt_scale_lightest"
        case .secondHeaviest: return "prompt_scale_second_heaviest"
        case .orderLightToHeavy: return "prompt_scale_order_asc"
        }
    }
}

struct BalanceScalePuzzle: Equatable, Hashable {
    let tokens: [ScaleToken]
    let clues: [BalanceScaleClue]
    let goal: BalanceScaleGoal

    var signature: String {
        let tokenPart = tokens
            .sorted { $0.id < $1.id }
            .map { "\($0.id):\($0.shape.rawValue)-\($0.colorName)" }
            .joined(separator: ",")
        let cluePart = clues.map { clue in
            let l = clue.left.map { String($0.id) }.joined(separator: "+")
            let r = clue.right.map { String($0.id) }.joined(separator: "+")
            let op: String
            switch clue.relation {
            case .leftHeavier: op = ">"
            case .rightHeavier: op = "<"
            case .balanced: op = "="
            }
            return "\(l)\(op)\(r)"
        }.joined(separator: ";")
        return "\(goal.rawValue)|\(tokenPart)|\(cluePart)"
    }
}

// MARK: - Exact Phase-I Simplex Feasibility Solver

/// Solves exact feasibility of homogeneous linear systems of strict (`>`/`<`) and equality (`=`)
/// balance-scale clues over positive real weights (`w_i > 0`).
///
/// By homogeneity, `∃ w > 0` satisfying all clues iff `∃ w >= 1` satisfying `eq == 0` and
/// `strict >= 1`. Likewise, `∀ w > 0: w_a > w_b` iff `{clues(>= 1), w_i >= 1, w_b - w_a >= 0}`
/// is infeasible.
struct BalanceScaleSolver {

    private enum RawOp {
        case eq
        case ge
    }

    private struct RawConstraint {
        var coeffs: [Double] // coefficients on w_0 ... w_{n-1}
        let op: RawOp
        let rhs: Double
    }

    private static let eps = 1e-9

    static func isConsistent(tokenCount: Int, clues: [BalanceScaleClue]) -> Bool {
        guard tokenCount >= 2 else { return false }
        let constraints = makeConstraints(tokenCount: tokenCount, clues: clues)
        return isFeasible(variableCount: tokenCount, constraints: constraints)
    }

    static func isForcedHeavier(_ a: Int, than b: Int, tokenCount: Int, clues: [BalanceScaleClue]) -> Bool {
        guard a != b, a >= 0, a < tokenCount, b >= 0, b < tokenCount else { return false }
        guard isConsistent(tokenCount: tokenCount, clues: clues) else { return false }

        var constraints = makeConstraints(tokenCount: tokenCount, clues: clues)
        // Negation: w_b - w_a >= 0
        var neg = Array(repeating: 0.0, count: tokenCount)
        neg[b] = 1.0
        neg[a] = -1.0
        constraints.append(RawConstraint(coeffs: neg, op: .ge, rhs: 0.0))
        return !isFeasible(variableCount: tokenCount, constraints: constraints)
    }

    static func uniqueSingleAnswer(for puzzle: BalanceScalePuzzle) -> Int? {
        let ids = puzzle.tokens.map(\.id)
        let n = ids.count
        guard n >= 2 else { return nil }
        guard isConsistent(tokenCount: n, clues: puzzle.clues) else { return nil }

        // Index lookup in case token IDs are 0..<n
        switch puzzle.goal {
        case .heaviest:
            let winners = (0..<n).filter { cand in
                (0..<n).allSatisfy { other in
                    other == cand || isForcedHeavier(cand, than: other, tokenCount: n, clues: puzzle.clues)
                }
            }
            return winners.count == 1 ? winners[0] : nil

        case .lightest:
            let winners = (0..<n).filter { cand in
                (0..<n).allSatisfy { other in
                    other == cand || isForcedHeavier(other, than: cand, tokenCount: n, clues: puzzle.clues)
                }
            }
            return winners.count == 1 ? winners[0] : nil

        case .secondHeaviest:
            guard n >= 3 else { return nil }
            let maxWinners = (0..<n).filter { cand in
                (0..<n).allSatisfy { other in
                    other == cand || isForcedHeavier(cand, than: other, tokenCount: n, clues: puzzle.clues)
                }
            }
            guard maxWinners.count == 1, let heaviest = maxWinners.first else { return nil }
            let rest = (0..<n).filter { $0 != heaviest }
            let seconds = rest.filter { cand in
                isForcedHeavier(heaviest, than: cand, tokenCount: n, clues: puzzle.clues) &&
                rest.allSatisfy { other in
                    other == cand || isForcedHeavier(cand, than: other, tokenCount: n, clues: puzzle.clues)
                }
            }
            return seconds.count == 1 ? seconds[0] : nil

        case .orderLightToHeavy:
            return nil
        }
    }

    static func uniqueLightToHeavyOrder(for puzzle: BalanceScalePuzzle) -> [Int]? {
        let n = puzzle.tokens.count
        guard n >= 2 else { return nil }
        guard isConsistent(tokenCount: n, clues: puzzle.clues) else { return nil }

        var heavierCounts = Array(repeating: 0, count: n)
        for i in 0..<n {
            for j in (i + 1)..<n {
                if isForcedHeavier(i, than: j, tokenCount: n, clues: puzzle.clues) {
                    heavierCounts[i] += 1
                } else if isForcedHeavier(j, than: i, tokenCount: n, clues: puzzle.clues) {
                    heavierCounts[j] += 1
                } else {
                    return nil
                }
            }
        }
        // Must be a strict permutation of 0..<n (complete total order)
        guard Set(heavierCounts).count == n else { return nil }
        return (0..<n).sorted { heavierCounts[$0] < heavierCounts[$1] }
    }

    static func hasNoRedundantClue(for puzzle: BalanceScalePuzzle) -> Bool {
        guard puzzle.clues.count > 1 else { return true }
        switch puzzle.goal {
        case .heaviest, .lightest, .secondHeaviest:
            guard uniqueSingleAnswer(for: puzzle) != nil else { return false }
            for skipIdx in 0..<puzzle.clues.count {
                var reduced = puzzle.clues
                reduced.remove(at: skipIdx)
                let sub = BalanceScalePuzzle(tokens: puzzle.tokens, clues: reduced, goal: puzzle.goal)
                if uniqueSingleAnswer(for: sub) != nil {
                    return false
                }
            }
            return true
        case .orderLightToHeavy:
            guard uniqueLightToHeavyOrder(for: puzzle) != nil else { return false }
            for skipIdx in 0..<puzzle.clues.count {
                var reduced = puzzle.clues
                reduced.remove(at: skipIdx)
                let sub = BalanceScalePuzzle(tokens: puzzle.tokens, clues: reduced, goal: puzzle.goal)
                if uniqueLightToHeavyOrder(for: sub) != nil {
                    return false
                }
            }
            return true
        }
    }

    private static func makeConstraints(tokenCount: Int, clues: [BalanceScaleClue]) -> [RawConstraint] {
        var result: [RawConstraint] = []
        result.reserveCapacity(clues.count + 1)
        for clue in clues {
            var coeffs = Array(repeating: 0.0, count: tokenCount)
            for t in clue.left where t.id >= 0 && t.id < tokenCount {
                coeffs[t.id] += 1.0
            }
            for t in clue.right where t.id >= 0 && t.id < tokenCount {
                coeffs[t.id] -= 1.0
            }
            switch clue.relation {
            case .balanced:
                result.append(RawConstraint(coeffs: coeffs, op: .eq, rhs: 0.0))
            case .leftHeavier:
                result.append(RawConstraint(coeffs: coeffs, op: .ge, rhs: 1.0))
            case .rightHeavier:
                let flipped = coeffs.map { -$0 }
                result.append(RawConstraint(coeffs: flipped, op: .ge, rhs: 1.0))
            }
        }
        return result
    }

    /// Runs Phase-I Simplex with Bland's rule over shifted variables `y_i = w_i - 1 >= 0`.
    private static func isFeasible(variableCount n: Int, constraints: [RawConstraint]) -> Bool {
        let m = constraints.count
        guard m > 0 else { return true }

        // Transform w_i = y_i + 1 so w_i >= 1 <=> y_i >= 0.
        // Classify each standardized row (with rhs >= 0) as:
        // - .le (slack only)
        // - .ge (surplus + artificial)
        // - .eq (artificial only)
        enum RowKind { case le, ge, eq }
        struct StdRow {
            var a: [Double]
            var rhs: Double
            let kind: RowKind
        }

        var rows: [StdRow] = []
        rows.reserveCapacity(m)
        for c in constraints {
            let sumC = c.coeffs.reduce(0.0, +)
            var a = c.coeffs
            var rhs = c.rhs - sumC
            let kind: RowKind
            switch c.op {
            case .eq:
                if rhs < 0 {
                    a = a.map { -$0 }
                    rhs = -rhs
                }
                kind = .eq
            case .ge:
                if rhs < 0 {
                    a = a.map { -$0 }
                    rhs = -rhs
                    kind = .le
                } else if rhs > 0 {
                    kind = .ge
                } else {
                    // rhs == 0: a·y >= 0 is satisfied by y = 0 (slack-friendly via -a·y <= 0)
                    a = a.map { -$0 }
                    rhs = 0.0
                    kind = .le
                }
            }
            rows.append(StdRow(a: a, rhs: rhs, kind: kind))
        }

        // Count extra columns: slacks/surpluses and artificials
        var slackCols = Array(repeating: -1, count: m)
        var artCols = Array(repeating: -1, count: m)
        var totalCols = n

        for i in 0..<m {
            switch rows[i].kind {
            case .le, .ge:
                slackCols[i] = totalCols
                totalCols += 1
            case .eq:
                break
            }
        }
        var artIndices: [Int] = []
        for i in 0..<m {
            switch rows[i].kind {
            case .ge, .eq:
                artCols[i] = totalCols
                artIndices.append(totalCols)
                totalCols += 1
            case .le:
                break
            }
        }

        // If no artificial variables are needed, y = 0 is immediately feasible!
        if artIndices.isEmpty { return true }

        // Build tableau: (m + 1) rows × (totalCols + 1) cols
        // Last row is objective row representing: z - Σ c_j x_j = rhs, minimizing z = Σ a_k.
        // In standard maximization of (-Σ a_k), objective row starts as:
        // row[m][j] = +1 for artificials, then subtract each artificial's basis row to price them out.
        var tab = Array(repeating: Array(repeating: 0.0, count: totalCols + 1), count: m + 1)
        var basis = Array(repeating: -1, count: m)

        for i in 0..<m {
            for j in 0..<n {
                tab[i][j] = rows[i].a[j]
            }
            tab[i][totalCols] = rows[i].rhs
            switch rows[i].kind {
            case .le:
                let sc = slackCols[i]
                tab[i][sc] = 1.0
                basis[i] = sc
            case .ge:
                let sc = slackCols[i]
                let ac = artCols[i]
                tab[i][sc] = -1.0
                tab[i][ac] = 1.0
                basis[i] = ac
            case .eq:
                let ac = artCols[i]
                tab[i][ac] = 1.0
                basis[i] = ac
            }
        }

        // Objective: minimize Σ a_k  <=>  z = Σ a_k, row[m]: -Σ_{nonbasic} r_j x_j + z = z0
        // Set row[m][ac] = 1, then subtract basis row i for each artificial row i so basic coeff becomes 0.
        // At optimality, z = tab[m][totalCols] (wait: if we do z - Σ a_k = 0 => row[m] - row[i] => rhs = -Σ rhs_i,
        // and we increase z when picking negative reduced cost!).
        // Cleaner convention: minimize z = Σ a_k => maximize w = -Σ a_k => w + Σ a_k = 0.
        // Start with tab[m][ac] = 1, tab[m][totalCols] = 0. Subtract row[i] for each i where basis[i] is artificial.
        // Then tab[m][totalCols] == -Σ a_k (<= 0), and we want to move entering col j with tab[m][j] < -eps!
        for ac in artIndices {
            tab[m][ac] = 1.0
        }
        for i in 0..<m where artCols[i] != -1 {
            for j in 0...totalCols {
                tab[m][j] -= tab[i][j]
            }
        }

        // Bland's rule Simplex loop
        let maxPivots = 250
        for _ in 0..<maxPivots {
            // Find entering column: smallest index j with tab[m][j] < -eps
            var enterCol = -1
            for j in 0..<totalCols {
                if tab[m][j] < -eps {
                    enterCol = j
                    break
                }
            }
            if enterCol == -1 {
                // Optimal reached! w = tab[m][totalCols] = -min(Σ a_k)
                return tab[m][totalCols] > -1e-6
            }

            // Find leaving row: minimum ratio rhs / a_ij for a_ij > eps; break ties by smallest basis[i]
            var leaveRow = -1
            var bestRatio = Double.infinity
            for i in 0..<m {
                let aij = tab[i][enterCol]
                if aij > eps {
                    let ratio = tab[i][totalCols] / aij
                    if ratio < bestRatio - eps {
                        bestRatio = ratio
                        leaveRow = i
                    } else if abs(ratio - bestRatio) <= eps {
                        if leaveRow == -1 || basis[i] < basis[leaveRow] {
                            leaveRow = i
                        }
                    }
                }
            }
            if leaveRow == -1 {
                return false
            }

            // Pivot around (leaveRow, enterCol)
            let pivotVal = tab[leaveRow][enterCol]
            for j in 0...totalCols {
                tab[leaveRow][j] /= pivotVal
            }
            for i in 0...m where i != leaveRow {
                let factor = tab[i][enterCol]
                if abs(factor) > eps {
                    for j in 0...totalCols {
                        tab[i][j] -= factor * tab[leaveRow][j]
                    }
                    tab[i][enterCol] = 0.0
                }
            }
            basis[leaveRow] = enterCol
        }

        return false
    }
}

// MARK: - Procedural Puzzle Generator

extension QuestionGenerator {

    private struct ScaleClueTemplate {
        let left: [Int]
        let right: [Int]
        let relation: ScaleRelation
    }

    private struct ScalePuzzleTemplate {
        let tokenCount: Int
        let clues: [ScaleClueTemplate]
        let allowedGoals: [BalanceScaleGoal]
        let requireNonRedundant: Bool

        init(
            tokenCount: Int,
            clues: [ScaleClueTemplate],
            allowedGoals: [BalanceScaleGoal],
            requireNonRedundant: Bool = false
        ) {
            self.tokenCount = tokenCount
            self.clues = clues
            self.allowedGoals = allowedGoals
            self.requireNonRedundant = requireNonRedundant
        }
    }

    private static let scaleTemplatesByLevel: [GameLevel: [ScalePuzzleTemplate]] = [
        .beginner: [
            // Simple 3-token transitive chain: w0 > w1 > w2
            ScalePuzzleTemplate(
                tokenCount: 3,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier),
                    ScaleClueTemplate(left: [1], right: [2], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest, .lightest],
                requireNonRedundant: true
            ),
            // Star heavier: w0 > w1, w0 > w2
            ScalePuzzleTemplate(
                tokenCount: 3,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier),
                    ScaleClueTemplate(left: [0], right: [2], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest],
                requireNonRedundant: true
            ),
            // Star lighter: w0 > w2, w1 > w2
            ScalePuzzleTemplate(
                tokenCount: 3,
                clues: [
                    ScaleClueTemplate(left: [0], right: [2], relation: .leftHeavier),
                    ScaleClueTemplate(left: [1], right: [2], relation: .leftHeavier)
                ],
                allowedGoals: [.lightest],
                requireNonRedundant: true
            )
        ],
        .easy: [
            // 4-token chain: w0 > w1 > w2 > w3
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier),
                    ScaleClueTemplate(left: [1], right: [2], relation: .leftHeavier),
                    ScaleClueTemplate(left: [2], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest, .lightest],
                requireNonRedundant: true
            ),
            // Tree for heaviest: w0 > w1, w1 > w2, w0 > w3
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier),
                    ScaleClueTemplate(left: [1], right: [2], relation: .leftHeavier),
                    ScaleClueTemplate(left: [0], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest],
                requireNonRedundant: true
            ),
            // Tree for lightest: w0 > w1, w1 > w3, w2 > w3
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier),
                    ScaleClueTemplate(left: [1], right: [3], relation: .leftHeavier),
                    ScaleClueTemplate(left: [2], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.lightest],
                requireNonRedundant: true
            )
        ],
        .medium: [
            // w1 = w2 + w2, w0 > w1, w2 > w3 => w0 > w1 > w2 > w3
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [1], right: [2, 2], relation: .balanced),
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier),
                    ScaleClueTemplate(left: [2], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest, .lightest],
                requireNonRedundant: true
            ),
            // 2 scales: w1 = w2 + w3, w0 > w1 => w0 is heaviest
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [1], right: [2, 3], relation: .balanced),
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest],
                requireNonRedundant: true
            ),
            // 2 scales: w0 > w1 + w2, w0 > w3 => w0 is heaviest
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1, 2], relation: .leftHeavier),
                    ScaleClueTemplate(left: [0], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest],
                requireNonRedundant: true
            ),
            // w0 = w1 + w2, w1 > w3, w2 > w3 => w0 heaviest, w3 lightest
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1, 2], relation: .balanced),
                    ScaleClueTemplate(left: [1], right: [3], relation: .leftHeavier),
                    ScaleClueTemplate(left: [2], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest, .lightest]
            )
        ],
        .hard: [
            // Cancellation! w0 + w3 = w1 + w2, w0 > w1, w1 > w2 => total order w0 > w1 > w2 > w3
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0, 3], right: [1, 2], relation: .balanced),
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier),
                    ScaleClueTemplate(left: [1], right: [2], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest, .lightest, .secondHeaviest],
                requireNonRedundant: true
            ),
            // w1 = w2 + w3, w0 > w1, w2 > w3 => total order w0 > w1 > w2 > w3
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [1], right: [2, 3], relation: .balanced),
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier),
                    ScaleClueTemplate(left: [2], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.secondHeaviest, .heaviest, .lightest],
                requireNonRedundant: true
            ),
            // w0 = w1 + w2, w1 = w2 + w3, w2 > w3 => total order w0 > w1 > w2 > w3
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1, 2], relation: .balanced),
                    ScaleClueTemplate(left: [1], right: [2, 3], relation: .balanced),
                    ScaleClueTemplate(left: [2], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.secondHeaviest, .lightest],
                requireNonRedundant: false
            )
        ],
        .ultimate: [
            // 4-token total order for tapToOrder or single choice:
            // w0 = w1 + w2, w1 = w2 + w3, w2 > w3
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1, 2], relation: .balanced),
                    ScaleClueTemplate(left: [1], right: [2, 3], relation: .balanced),
                    ScaleClueTemplate(left: [2], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.orderLightToHeavy, .secondHeaviest]
            ),
            // Cancellation 4-token total order:
            // w0 + w3 = w1 + w2, w0 > w1, w1 > w2
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0, 3], right: [1, 2], relation: .balanced),
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier),
                    ScaleClueTemplate(left: [1], right: [2], relation: .leftHeavier)
                ],
                allowedGoals: [.orderLightToHeavy, .secondHeaviest, .lightest],
                requireNonRedundant: true
            ),
            // 5-token additive chain: w0 > w1, w1 = w2 + w3, w2 = w3 + w4
            ScalePuzzleTemplate(
                tokenCount: 5,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier),
                    ScaleClueTemplate(left: [1], right: [2, 3], relation: .balanced),
                    ScaleClueTemplate(left: [2], right: [3, 4], relation: .balanced)
                ],
                allowedGoals: [.heaviest, .secondHeaviest, .lightest],
                requireNonRedundant: true
            ),
            // 5-token 4-scale substitution: w0 = w1 + w2, w1 = w2 + w3, w3 = w4 + w4
            ScalePuzzleTemplate(
                tokenCount: 5,
                clues: [
                    ScaleClueTemplate(left: [0], right: [1, 2], relation: .balanced),
                    ScaleClueTemplate(left: [1], right: [2, 3], relation: .balanced),
                    ScaleClueTemplate(left: [3], right: [4, 4], relation: .balanced),
                    ScaleClueTemplate(left: [2], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest, .secondHeaviest, .lightest]
            )
        ],
        .godlike: [
            // Classic Olympiad double-pan cancellation (4 tokens, 4 scales):
            // w0 + w3 = w1 + w2, w0 + w2 > w1 + w3 (proves w2 > w3 & w0 > w1)
            // plus w0 > w2 (or w1 > w2) => full total order w0 > w1 > w2 > w3
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0, 3], right: [1, 2], relation: .balanced),
                    ScaleClueTemplate(left: [0, 2], right: [1, 3], relation: .leftHeavier),
                    ScaleClueTemplate(left: [1], right: [2], relation: .leftHeavier)
                ],
                allowedGoals: [.orderLightToHeavy, .heaviest, .lightest, .secondHeaviest],
                requireNonRedundant: true
            ),
            // 4-token 4-scale mixed Olympiad:
            // w0 + w2 = w1 + w1, w1 + w3 = w2 + w2, w0 > w1, w2 > w3
            ScalePuzzleTemplate(
                tokenCount: 4,
                clues: [
                    ScaleClueTemplate(left: [0, 2], right: [1, 1], relation: .balanced),
                    ScaleClueTemplate(left: [1, 3], right: [2, 2], relation: .balanced),
                    ScaleClueTemplate(left: [2], right: [3], relation: .leftHeavier)
                ],
                allowedGoals: [.orderLightToHeavy, .secondHeaviest, .heaviest]
            ),
            // 5-token Olympiad cancellation:
            // w0 + w3 = w1 + w2, w0 + w2 > w1 + w3, w1 > w2, w4 > w0
            ScalePuzzleTemplate(
                tokenCount: 5,
                clues: [
                    ScaleClueTemplate(left: [0, 3], right: [1, 2], relation: .balanced),
                    ScaleClueTemplate(left: [0, 2], right: [1, 3], relation: .leftHeavier),
                    ScaleClueTemplate(left: [1], right: [2], relation: .leftHeavier),
                    ScaleClueTemplate(left: [4], right: [0], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest, .secondHeaviest, .lightest],
                requireNonRedundant: true
            ),
            // 5-token double-balance:
            // w0 + w4 = w1 + w2, w1 = w2 + w3, w2 > w3, w0 > w1
            ScalePuzzleTemplate(
                tokenCount: 5,
                clues: [
                    ScaleClueTemplate(left: [0, 4], right: [1, 2], relation: .balanced),
                    ScaleClueTemplate(left: [1], right: [2, 3], relation: .balanced),
                    ScaleClueTemplate(left: [2], right: [3], relation: .leftHeavier),
                    ScaleClueTemplate(left: [0], right: [1], relation: .leftHeavier)
                ],
                allowedGoals: [.heaviest, .secondHeaviest, .lightest]
            )
        ]
    ]

    func generateBalanceScales(level: GameLevel, maxTime: Double) -> Question {
        let templates = Self.scaleTemplatesByLevel[level] ?? Self.scaleTemplatesByLevel[.beginner]!
        let timeMultiplier: Double
        switch level {
        case .beginner: timeMultiplier = 1.15
        case .easy: timeMultiplier = 1.25
        case .medium: timeMultiplier = 1.35
        case .hard: timeMultiplier = 1.45
        case .ultimate: timeMultiplier = 1.55
        case .godlike: timeMultiplier = 1.65
        }
        let adjustedTime = maxTime * timeMultiplier

        // Try randomized templates verified by the exact Simplex solver
        for _ in 0..<24 {
            let template = templates.randomElement() ?? templates[0]
            let goal = template.allowedGoals.randomElement() ?? .heaviest

            // Sample unique shapes AND unique colors
            let shapes = Array(ScaleTokenShape.allCases.shuffled().prefix(template.tokenCount))
            let colors = Array(ScaleToken.colorPalette.shuffled().prefix(template.tokenCount))
            let tokens = (0..<template.tokenCount).map { idx in
                ScaleToken(id: idx, shape: shapes[idx], colorName: colors[idx])
            }

            // Build clues with randomized pan ordering and left/right flips
            let clues: [BalanceScaleClue] = template.clues.shuffled().map { ct in
                let leftTokens = ct.left.map { tokens[$0] }.shuffled()
                let rightTokens = ct.right.map { tokens[$0] }.shuffled()
                if Bool.random() {
                    return BalanceScaleClue(left: rightTokens, right: leftTokens, relation: ct.relation.flipped)
                } else {
                    return BalanceScaleClue(left: leftTokens, right: rightTokens, relation: ct.relation)
                }
            }

            let puzzle = BalanceScalePuzzle(tokens: tokens, clues: clues, goal: goal)
            if template.requireNonRedundant && !BalanceScaleSolver.hasNoRedundantClue(for: puzzle) {
                continue
            }

            if let q = buildScaleQuestion(from: puzzle, maxTime: adjustedTime) {
                return q
            }
        }

        // Guaranteed deterministic verified fallback
        let fallbackShapes = Array(ScaleTokenShape.allCases.prefix(3))
        let fallbackColors = Array(ScaleToken.colorPalette.prefix(3))
        let fallbackTokens = (0..<3).map { ScaleToken(id: $0, shape: fallbackShapes[$0], colorName: fallbackColors[$0]) }
        let fallbackClues = [
            BalanceScaleClue(left: [fallbackTokens[0]], right: [fallbackTokens[1]], relation: .leftHeavier),
            BalanceScaleClue(left: [fallbackTokens[1]], right: [fallbackTokens[2]], relation: .leftHeavier)
        ]
        let fallbackPuzzle = BalanceScalePuzzle(tokens: fallbackTokens, clues: fallbackClues, goal: .heaviest)
        return buildScaleQuestion(from: fallbackPuzzle, maxTime: adjustedTime)!
    }

    private func buildScaleQuestion(from puzzle: BalanceScalePuzzle, maxTime: Double) -> Question? {
        let shuffledTokens = puzzle.tokens.shuffled()
        let options = shuffledTokens.map { $0.shape.localizedName }
        let visuals: [OptionVisual] = shuffledTokens.map {
            .symbol(name: $0.shape.symbolName, colorName: $0.colorName)
        }
        let subtext = NSLocalizedString(puzzle.goal.promptKey, comment: "")

        switch puzzle.goal {
        case .heaviest, .lightest, .secondHeaviest:
            guard let answerTokenId = BalanceScaleSolver.uniqueSingleAnswer(for: puzzle),
                  let correctIndex = shuffledTokens.firstIndex(where: { $0.id == answerTokenId }) else {
                return nil
            }
            return Question(
                text: subtext,
                subtext: subtext,
                options: options,
                correctIndex: correctIndex,
                maxTime: maxTime,
                interactionMode: .singleChoice,
                optionVisuals: visuals,
                balanceScalePuzzle: puzzle
            )

        case .orderLightToHeavy:
            guard let tokenOrder = BalanceScaleSolver.uniqueLightToHeavyOrder(for: puzzle) else {
                return nil
            }
            let optionOrder = tokenOrder.compactMap { tid in
                shuffledTokens.firstIndex(where: { $0.id == tid })
            }
            guard optionOrder.count == shuffledTokens.count else { return nil }
            return Question(
                text: subtext,
                subtext: subtext,
                options: options,
                correctIndex: optionOrder.first ?? 0,
                maxTime: maxTime * 1.15,
                interactionMode: .tapToOrder(correctOrder: optionOrder),
                optionVisuals: visuals,
                balanceScalePuzzle: puzzle
            )
        }
    }
}
