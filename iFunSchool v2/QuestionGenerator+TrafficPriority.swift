import Foundation

// MARK: - Game 77: Intersection Right-of-Way (Vienna Convention — RHT & LHT Mirror)

enum IntersectionArm: Int, CaseIterable, Equatable, Hashable {
    case south = 0  // Bottom approach, heading North
    case east = 1   // Right approach, heading West
    case north = 2  // Top approach, heading South
    case west = 3   // Left approach, heading East

    func rotated(byQuarterTurns k: Int) -> IntersectionArm {
        let idx = (rawValue + ((k % 4) + 4) % 4) % 4
        return IntersectionArm(rawValue: idx) ?? .south
    }

    func mirroredHorizontally() -> IntersectionArm {
        switch self {
        case .east: return .west
        case .west: return .east
        case .south: return .south
        case .north: return .north
        }
    }

    var opposite: IntersectionArm {
        rotated(byQuarterTurns: 2)
    }

    /// Arm approaching from the driver's priority side (right in RHT, left in LHT).
    func yieldArm(for handedness: DrivingHandedness) -> IntersectionArm {
        handedness == .rightHand ? rotated(byQuarterTurns: 1) : rotated(byQuarterTurns: 3)
    }
}

enum TurnIntent: String, Equatable, Hashable {
    case straight
    case left
    case right

    func mirrored() -> TurnIntent {
        switch self {
        case .left: return .right
        case .right: return .left
        case .straight: return .straight
        }
    }

    func crossesOncoming(for handedness: DrivingHandedness) -> Bool {
        handedness == .rightHand ? (self == .left) : (self == .right)
    }
}

enum VehicleKind: String, Equatable {
    case car
    case tram
}

enum RoadControl: Equatable {
    case none
    case priority
    case priorityBending(otherArm: IntersectionArm)
    case yield
    case stop
    case greenLight
    case redLight

    func transformed(mirror: Bool, rotate k: Int) -> RoadControl {
        switch self {
        case .priorityBending(let other):
            let m = mirror ? other.mirroredHorizontally() : other
            return .priorityBending(otherArm: m.rotated(byQuarterTurns: k))
        default:
            return self
        }
    }
}

enum IntersectionShape: Equatable {
    case crossroad
    case tJunction(missingArm: IntersectionArm)

    func transformed(mirror: Bool, rotate k: Int) -> IntersectionShape {
        switch self {
        case .crossroad:
            return .crossroad
        case .tJunction(let missing):
            let m = mirror ? missing.mirroredHorizontally() : missing
            return .tJunction(missingArm: m.rotated(byQuarterTurns: k))
        }
    }
}

struct TramTrack: Equatable {
    let armA: IntersectionArm
    let armB: IntersectionArm

    func transformed(mirror: Bool, rotate k: Int) -> TramTrack {
        let a = (mirror ? armA.mirroredHorizontally() : armA).rotated(byQuarterTurns: k)
        let b = (mirror ? armB.mirroredHorizontally() : armB).rotated(byQuarterTurns: k)
        return TramTrack(armA: a, armB: b)
    }
}

struct TrafficVehicle: Equatable {
    let id: String
    let arm: IntersectionArm
    let turn: TurnIntent
    let kind: VehicleKind
    let colorName: String
}

struct TrafficPriorityPrompt: Equatable {
    let shape: IntersectionShape
    let handedness: DrivingHandedness
    let controls: [IntersectionArm: RoadControl]
    let vehicles: [TrafficVehicle]
    let tramTrack: TramTrack?
    let scenarioID: String
    let ruleHintKey: String

    var signature: String {
        let vehSig = vehicles.map { "\($0.id):\($0.arm.rawValue):\($0.turn.rawValue):\($0.kind.rawValue)" }.sorted().joined(separator: ",")
        return "\(scenarioID)_\(handedness.rawValue)_\(vehSig)"
    }
}

// MARK: - Deterministic Right-of-Way Solver

enum TrafficPrioritySolver {
    enum SolveResult: Equatable {
        case ordered([String])
        case deadlock
        case ambiguous
    }

    private static func isSignalized(_ controls: [IntersectionArm: RoadControl]) -> Bool {
        controls.values.contains {
            if case .greenLight = $0 { return true }
            if case .redLight = $0 { return true }
            return false
        }
    }

    private static func tier(for control: RoadControl, signalized: Bool) -> Int {
        if signalized {
            switch control {
            case .greenLight: return 3
            case .redLight: return 0
            default: return 1
            }
        }
        switch control {
        case .priority, .priorityBending: return 2
        case .none: return 1
        case .yield, .stop: return 0
        case .greenLight: return 3
        case .redLight: return 0
        }
    }

    static func solve(
        vehicles: [TrafficVehicle],
        controls: [IntersectionArm: RoadControl],
        handedness: DrivingHandedness,
        requireStrictTotalOrder: Bool = false
    ) -> SolveResult {
        guard !vehicles.isEmpty else { return .ordered([]) }
        let signalized = isSignalized(controls)
        let n = vehicles.count

        // Adjacency: edge i -> j means vehicle i must cross BEFORE vehicle j
        var adj = Array(repeating: Set<Int>(), count: n)
        var inDeg = Array(repeating: 0, count: n)

        func addEdge(_ before: Int, _ after: Int) {
            if before == after { return }
            if adj[before].insert(after).inserted {
                inDeg[after] += 1
            }
        }

        for i in 0..<n {
            for j in (i + 1)..<n {
                let u = vehicles[i]
                let v = vehicles[j]
                let tu = tier(for: controls[u.arm] ?? .none, signalized: signalized)
                let tv = tier(for: controls[v.arm] ?? .none, signalized: signalized)

                if tu != tv {
                    if tu > tv { addEdge(i, j) } else { addEdge(j, i) }
                    continue
                }

                // Equal control tier
                if u.kind == .tram && u.turn == .straight && v.kind == .car {
                    addEdge(i, j)
                    continue
                }
                if v.kind == .tram && v.turn == .straight && u.kind == .car {
                    addEdge(j, i)
                    continue
                }

                if v.arm == u.arm.yieldArm(for: handedness) {
                    addEdge(j, i) // v is on u's priority side (right in RHT, left in LHT)
                } else if u.arm == v.arm.yieldArm(for: handedness) {
                    addEdge(i, j)
                } else if v.arm == u.arm.opposite {
                    let uCross = u.turn.crossesOncoming(for: handedness)
                    let vCross = v.turn.crossesOncoming(for: handedness)
                    if uCross && !vCross {
                        addEdge(j, i)
                    } else if vCross && !uCross {
                        addEdge(i, j)
                    }
                }
            }
        }

        var order: [String] = []
        var ready = (0..<n).filter { inDeg[$0] == 0 }
        var visited = 0

        while !ready.isEmpty {
            if requireStrictTotalOrder && ready.count > 1 {
                return .ambiguous
            }
            let curr = ready.removeFirst()
            visited += 1
            order.append(vehicles[curr].id)
            for nxt in adj[curr] {
                inDeg[nxt] -= 1
                if inDeg[nxt] == 0 {
                    ready.append(nxt)
                }
            }
        }

        if visited < n {
            return .deadlock
        }
        return .ordered(order)
    }
}

// MARK: - Canonical Scenarios (Authored in RHT; Auto-Mirrored for LHT & Rotated 0/90/180/270)

struct TrafficCanonicalScenario {
    struct VehSpec {
        let arm: IntersectionArm
        let turn: TurnIntent
        let kind: VehicleKind
    }

    let id: String
    let level: GameLevel
    let shape: IntersectionShape
    let controls: [IntersectionArm: RoadControl]
    let vehicles: [VehSpec]
    let tramTrack: TramTrack?
    let expectsDeadlock: Bool
    let ruleHintKey: String
}

extension QuestionGenerator {

    private func trafLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    private func trafFormat(_ key: String, fallback: String, _ args: CVarArg...) -> String {
        let template = trafLocalized(key, fallback: fallback)
        return String(format: template, arguments: args)
    }

    static let trafficCanonicalScenarios: [TrafficCanonicalScenario] = {
        typealias S = TrafficCanonicalScenario
        typealias V = TrafficCanonicalScenario.VehSpec

        return [
            // ── Beginner (8 scenarios — 2 cars, single crystal-clear rule) ──
            S(id: "beg_prio_yield", level: .beginner, shape: .crossroad,
              controls: [.south: .yield, .east: .priority, .north: .yield, .west: .priority],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_priority_beats_yield"),
            S(id: "beg_prio_stop", level: .beginner, shape: .crossroad,
              controls: [.south: .priority, .east: .stop, .north: .priority, .west: .stop],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .right, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_priority_beats_yield"),
            S(id: "beg_light_green_red", level: .beginner, shape: .crossroad,
              controls: [.south: .greenLight, .east: .redLight, .north: .greenLight, .west: .redLight],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_green_beats_red"),
            S(id: "beg_unmarked_rh_1", level: .beginner, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_yield_side"),
            S(id: "beg_unmarked_rh_2", level: .beginner, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .right, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_yield_side"),
            S(id: "beg_oncoming_turn", level: .beginner, shape: .crossroad,
              controls: [.south: .priority, .north: .priority, .east: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .north, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_oncoming_turn"),
            S(id: "beg_tjunc_prio", level: .beginner, shape: .tJunction(missingArm: .north),
              controls: [.south: .yield, .east: .priority, .west: .priority],
              vehicles: [V(arm: .south, turn: .right, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_priority_beats_yield"),
            S(id: "beg_tjunc_equal", level: .beginner, shape: .tJunction(missingArm: .north),
              controls: [.south: .none, .east: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .east, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_yield_side"),

            // ── Easy (8 scenarios — 3 cars, unique FIRST vehicle) ──
            S(id: "easy_prio_vs_2yield", level: .easy, shape: .crossroad,
              controls: [.south: .yield, .east: .priority, .north: .stop, .west: .priority],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car), V(arm: .north, turn: .right, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_priority_beats_yield"),
            S(id: "easy_green_turn_red", level: .easy, shape: .crossroad,
              controls: [.south: .greenLight, .north: .greenLight, .east: .redLight, .west: .redLight],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_oncoming_turn"),
            S(id: "easy_3car_unmarked_1", level: .easy, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car), V(arm: .north, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_yield_side"),
            S(id: "easy_3car_unmarked_2", level: .easy, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .west, turn: .straight, kind: .car), V(arm: .south, turn: .right, kind: .car), V(arm: .east, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_yield_side"),
            S(id: "easy_tjunc_3_equal", level: .easy, shape: .tJunction(missingArm: .north),
              controls: [.south: .none, .east: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .right, kind: .car), V(arm: .east, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_yield_side"),
            S(id: "easy_prio_2cars_turn", level: .easy, shape: .crossroad,
              controls: [.south: .priority, .north: .priority, .east: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_oncoming_turn"),
            S(id: "easy_prio_rh_2", level: .easy, shape: .crossroad,
              controls: [.south: .priority, .east: .priorityBending(otherArm: .south), .north: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car), V(arm: .west, turn: .right, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_bending_priority"),
            S(id: "easy_tram_equal_2", level: .easy, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .straight, kind: .tram), V(arm: .east, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: TramTrack(armA: .south, armB: .north), expectsDeadlock: false, ruleHintKey: "traffic_rule_tram_priority"),

            // ── Medium (8 scenarios — 3 cars, strict total order!) ──
            S(id: "med_chain_sen", level: .medium, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car), V(arm: .north, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_yield_side"),
            S(id: "med_chain_esw", level: .medium, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .east, turn: .right, kind: .car), V(arm: .south, turn: .straight, kind: .car), V(arm: .west, turn: .left, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_yield_side"),
            S(id: "med_prio_2_yield_1", level: .medium, shape: .crossroad,
              controls: [.south: .priority, .north: .priority, .east: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_oncoming_turn"),
            S(id: "med_prio_1_yield_2", level: .medium, shape: .crossroad,
              controls: [.south: .priority, .north: .priority, .east: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .left, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_priority_beats_yield"),
            S(id: "med_tjunc_sew", level: .medium, shape: .tJunction(missingArm: .north),
              controls: [.south: .none, .east: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .right, kind: .car), V(arm: .east, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_yield_side"),
            S(id: "med_tjunc_prio_turn", level: .medium, shape: .tJunction(missingArm: .north),
              controls: [.south: .yield, .east: .priority, .west: .priority],
              vehicles: [V(arm: .south, turn: .right, kind: .car), V(arm: .east, turn: .left, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_oncoming_turn"),
            S(id: "med_green_2_red_1", level: .medium, shape: .crossroad,
              controls: [.south: .greenLight, .north: .greenLight, .east: .redLight, .west: .redLight],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .north, turn: .right, kind: .car), V(arm: .west, turn: .right, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_green_beats_red"),
            S(id: "med_stop_vs_prio", level: .medium, shape: .crossroad,
              controls: [.east: .priority, .west: .priority, .south: .stop, .north: .stop],
              vehicles: [V(arm: .east, turn: .straight, kind: .car), V(arm: .west, turn: .left, kind: .car), V(arm: .south, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_priority_beats_yield"),

            // ── Hard (8 scenarios — Bending Priority + Trams, strict total order!) ──
            S(id: "hard_bend_se_nw", level: .hard, shape: .crossroad,
              controls: [.south: .priorityBending(otherArm: .east), .east: .priorityBending(otherArm: .south), .north: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .right, kind: .car), V(arm: .east, turn: .straight, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_bending_priority"),
            S(id: "hard_bend_sw_ne", level: .hard, shape: .crossroad,
              controls: [.south: .priorityBending(otherArm: .west), .west: .priorityBending(otherArm: .south), .north: .yield, .east: .yield],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car), V(arm: .north, turn: .left, kind: .car), V(arm: .east, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_bending_priority"),
            S(id: "hard_tram_unmarked_3", level: .hard, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .straight, kind: .tram), V(arm: .east, turn: .straight, kind: .car), V(arm: .north, turn: .straight, kind: .car)],
              tramTrack: TramTrack(armA: .south, armB: .north), expectsDeadlock: false, ruleHintKey: "traffic_rule_tram_priority"),
            S(id: "hard_tram_prio_3", level: .hard, shape: .crossroad,
              controls: [.south: .priority, .north: .priority, .east: .yield, .west: .yield],
              vehicles: [V(arm: .east, turn: .straight, kind: .tram), V(arm: .south, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: TramTrack(armA: .east, armB: .west), expectsDeadlock: false, ruleHintKey: "traffic_rule_priority_beats_yield"),
            S(id: "hard_tram_vs_2on_prio", level: .hard, shape: .crossroad,
              controls: [.south: .priority, .north: .priority, .east: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .straight, kind: .tram), V(arm: .north, turn: .left, kind: .car), V(arm: .east, turn: .right, kind: .car)],
              tramTrack: TramTrack(armA: .south, armB: .north), expectsDeadlock: false, ruleHintKey: "traffic_rule_tram_priority"),
            S(id: "hard_bend_tjunc", level: .hard, shape: .tJunction(missingArm: .west),
              controls: [.south: .priorityBending(otherArm: .east), .east: .priorityBending(otherArm: .south), .north: .yield],
              vehicles: [V(arm: .south, turn: .right, kind: .car), V(arm: .east, turn: .right, kind: .car), V(arm: .north, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_bending_priority"),
            S(id: "hard_bend_3_sub_stop", level: .hard, shape: .crossroad,
              controls: [.south: .priorityBending(otherArm: .east), .east: .priorityBending(otherArm: .south), .north: .yield, .west: .stop],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .left, kind: .car), V(arm: .north, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_bending_priority"),
            S(id: "hard_signal_3_turn", level: .hard, shape: .crossroad,
              controls: [.south: .greenLight, .north: .greenLight, .east: .redLight, .west: .redLight],
              vehicles: [V(arm: .south, turn: .straight, kind: .tram), V(arm: .north, turn: .left, kind: .car), V(arm: .east, turn: .straight, kind: .car)],
              tramTrack: TramTrack(armA: .south, armB: .north), expectsDeadlock: false, ruleHintKey: "traffic_rule_tram_priority"),

            // ── Ultimate (8 scenarios — 4-vehicle strict chains!) ──
            S(id: "ult_bend_4_se", level: .ultimate, shape: .crossroad,
              controls: [.south: .priorityBending(otherArm: .east), .east: .priorityBending(otherArm: .south), .north: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .right, kind: .car), V(arm: .east, turn: .left, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .west, turn: .right, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_bending_priority"),
            S(id: "ult_bend_4_sw", level: .ultimate, shape: .crossroad,
              controls: [.south: .priorityBending(otherArm: .west), .west: .priorityBending(otherArm: .south), .north: .yield, .east: .yield],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .west, turn: .right, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .east, turn: .left, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_bending_priority"),
            S(id: "ult_tram_4_unmarked", level: .ultimate, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .straight, kind: .tram), V(arm: .east, turn: .straight, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: TramTrack(armA: .south, armB: .north), expectsDeadlock: false, ruleHintKey: "traffic_rule_tram_priority"),
            S(id: "ult_tram_prio_4", level: .ultimate, shape: .crossroad,
              controls: [.south: .priority, .north: .priority, .east: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .straight, kind: .tram), V(arm: .north, turn: .left, kind: .car), V(arm: .east, turn: .left, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: TramTrack(armA: .south, armB: .north), expectsDeadlock: false, ruleHintKey: "traffic_rule_tram_priority"),
            S(id: "ult_tram_yield_4", level: .ultimate, shape: .crossroad,
              controls: [.south: .priority, .north: .priority, .east: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .tram), V(arm: .west, turn: .right, kind: .car)],
              tramTrack: TramTrack(armA: .east, armB: .west), expectsDeadlock: false, ruleHintKey: "traffic_rule_priority_beats_yield"),
            S(id: "ult_prio_4_oncoming", level: .ultimate, shape: .crossroad,
              controls: [.south: .priority, .north: .priority, .east: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car), V(arm: .west, turn: .left, kind: .car)],
              tramTrack: nil, expectsDeadlock: false, ruleHintKey: "traffic_rule_oncoming_turn"),
            S(id: "ult_bend_tram_4", level: .ultimate, shape: .crossroad,
              controls: [.south: .priorityBending(otherArm: .east), .east: .priorityBending(otherArm: .south), .north: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .straight, kind: .tram), V(arm: .east, turn: .straight, kind: .car), V(arm: .north, turn: .right, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: TramTrack(armA: .south, armB: .north), expectsDeadlock: false, ruleHintKey: "traffic_rule_tram_priority"),
            S(id: "ult_light_tram_4", level: .ultimate, shape: .crossroad,
              controls: [.south: .greenLight, .north: .greenLight, .east: .redLight, .west: .redLight],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .north, turn: .straight, kind: .tram), V(arm: .east, turn: .straight, kind: .car), V(arm: .west, turn: .left, kind: .car)],
              tramTrack: TramTrack(armA: .south, armB: .north), expectsDeadlock: false, ruleHintKey: "traffic_rule_green_beats_red"),

            // ── Godlike (8 scenarios — 4 ultra-tricky solvable + 4 true 4-way deadlocks!) ──
            S(id: "god_bend_tram_turn", level: .godlike, shape: .crossroad,
              controls: [.south: .priorityBending(otherArm: .east), .east: .priorityBending(otherArm: .south), .north: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .right, kind: .car), V(arm: .east, turn: .straight, kind: .tram), V(arm: .north, turn: .left, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: TramTrack(armA: .east, armB: .west), expectsDeadlock: false, ruleHintKey: "traffic_rule_bending_priority"),
            S(id: "god_tram_sub_bend", level: .godlike, shape: .crossroad,
              controls: [.south: .priorityBending(otherArm: .west), .west: .priorityBending(otherArm: .south), .north: .yield, .east: .yield],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .west, turn: .left, kind: .car), V(arm: .north, turn: .straight, kind: .tram), V(arm: .east, turn: .right, kind: .car)],
              tramTrack: TramTrack(armA: .north, armB: .south), expectsDeadlock: false, ruleHintKey: "traffic_rule_bending_priority"),
            S(id: "god_unmarked_tram_west", level: .godlike, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .west, turn: .straight, kind: .tram), V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .left, kind: .car), V(arm: .north, turn: .right, kind: .car)],
              tramTrack: TramTrack(armA: .west, armB: .east), expectsDeadlock: false, ruleHintKey: "traffic_rule_tram_priority"),
            S(id: "god_prio_tram_oncoming", level: .godlike, shape: .crossroad,
              controls: [.east: .priority, .west: .priority, .south: .stop, .north: .stop],
              vehicles: [V(arm: .east, turn: .straight, kind: .tram), V(arm: .west, turn: .left, kind: .car), V(arm: .south, turn: .straight, kind: .car), V(arm: .north, turn: .left, kind: .car)],
              tramTrack: TramTrack(armA: .east, armB: .west), expectsDeadlock: false, ruleHintKey: "traffic_rule_tram_priority"),
            // True 4-Way Deadlocks (cyclic yield!)
            S(id: "god_deadlock_straight", level: .godlike, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: true, ruleHintKey: "traffic_rule_deadlock"),
            S(id: "god_deadlock_turn", level: .godlike, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .left, kind: .car), V(arm: .east, turn: .left, kind: .car), V(arm: .north, turn: .left, kind: .car), V(arm: .west, turn: .left, kind: .car)],
              tramTrack: nil, expectsDeadlock: true, ruleHintKey: "traffic_rule_deadlock"),
            S(id: "god_deadlock_mixed", level: .godlike, shape: .crossroad,
              controls: [.south: .none, .east: .none, .north: .none, .west: .none],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .right, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .west, turn: .left, kind: .car)],
              tramTrack: nil, expectsDeadlock: true, ruleHintKey: "traffic_rule_deadlock"),
            S(id: "god_deadlock_yield", level: .godlike, shape: .crossroad,
              controls: [.south: .yield, .east: .yield, .north: .yield, .west: .yield],
              vehicles: [V(arm: .south, turn: .straight, kind: .car), V(arm: .east, turn: .straight, kind: .car), V(arm: .north, turn: .straight, kind: .car), V(arm: .west, turn: .straight, kind: .car)],
              tramTrack: nil, expectsDeadlock: true, ruleHintKey: "traffic_rule_deadlock")
        ]
    }()

    static func buildTrafficPrompt(
        from scenario: TrafficCanonicalScenario,
        handedness: DrivingHandedness,
        rotation: Int,
        shuffleLabels: Bool = true
    ) -> TrafficPriorityPrompt {
        let mirror = (handedness == .leftHand)
        var newControls: [IntersectionArm: RoadControl] = [:]
        for (arm, ctrl) in scenario.controls {
            let newArm = (mirror ? arm.mirroredHorizontally() : arm).rotated(byQuarterTurns: rotation)
            newControls[newArm] = ctrl.transformed(mirror: mirror, rotate: rotation)
        }

        let baseLabels = ["A", "B", "C", "D"]
        let colors = ["blue", "red", "green", "orange"]
        let labels = shuffleLabels ? Array(baseLabels.prefix(scenario.vehicles.count)).shuffled() : Array(baseLabels.prefix(scenario.vehicles.count))
        let colorPool = shuffleLabels ? colors.shuffled() : colors

        let newVehicles = scenario.vehicles.enumerated().map { idx, spec -> TrafficVehicle in
            let arm = (mirror ? spec.arm.mirroredHorizontally() : spec.arm).rotated(byQuarterTurns: rotation)
            let turn = mirror ? spec.turn.mirrored() : spec.turn
            return TrafficVehicle(
                id: labels[idx],
                arm: arm,
                turn: turn,
                kind: spec.kind,
                colorName: colorPool[idx % colorPool.count]
            )
        }

        return TrafficPriorityPrompt(
            shape: scenario.shape.transformed(mirror: mirror, rotate: rotation),
            handedness: handedness,
            controls: newControls,
            vehicles: newVehicles,
            tramTrack: scenario.tramTrack?.transformed(mirror: mirror, rotate: rotation),
            scenarioID: scenario.id,
            ruleHintKey: scenario.ruleHintKey
        )
    }

    // MARK: - Question Generator

    private func vehicleDisplayName(_ v: TrafficVehicle) -> String {
        if v.kind == .tram {
            return trafFormat("traffic_tram_label", fallback: "Tram %@", v.id)
        }
        return trafFormat("traffic_car_label", fallback: "Car %@", v.id)
    }

    private func ruleExplanation(for key: String, handedness: DrivingHandedness) -> String {
        switch key {
        case "traffic_rule_priority_beats_yield":
            return trafLocalized(key, fallback: "Priority road beats Yield / Stop")
        case "traffic_rule_green_beats_red":
            return trafLocalized(key, fallback: "Green light goes before Red light")
        case "traffic_rule_yield_side":
            return handedness == .rightHand
                ? trafLocalized("traffic_rule_right_hand", fallback: "Right-hand rule: yield to the right")
                : trafLocalized("traffic_rule_left_hand", fallback: "Left-hand rule: yield to the left")
        case "traffic_rule_oncoming_turn":
            return trafLocalized(key, fallback: "Turning across oncoming traffic yields")
        case "traffic_rule_bending_priority":
            return trafLocalized(key, fallback: "Bending priority road goes first")
        case "traffic_rule_tram_priority":
            return trafLocalized(key, fallback: "Straight tram wins on equal roads")
        case "traffic_rule_deadlock":
            return trafLocalized(key, fallback: "4-way deadlock: mutual agreement")
        default:
            return ""
        }
    }

    private func trafficMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 16
        case .easy: return 18
        case .medium: return 22
        case .hard: return 25
        case .ultimate: return 28
        case .godlike: return 30
        }
    }

    func generateTrafficPriority(level: GameLevel, maxTime: Double, handedness: DrivingHandedness = DrivingHandedness.selected) -> Question {
        let pool = Self.trafficCanonicalScenarios.filter { $0.level == level }
        let scenario = pool.randomElement() ?? Self.trafficCanonicalScenarios[0]
        let rot = Int.random(in: 0..<4)
        let prompt = Self.buildTrafficPrompt(from: scenario, handedness: handedness, rotation: rot, shuffleLabels: true)
        let solveResult = TrafficPrioritySolver.solve(vehicles: prompt.vehicles, controls: prompt.controls, handedness: handedness)
        let caption = ruleExplanation(for: prompt.ruleHintKey, handedness: handedness)
        let time = trafficMaxTime(for: level)
        let noPrioText = trafLocalized("traffic_no_strict_priority", fallback: "No strict priority (Mutual agreement)")

        let byID = Dictionary(uniqueKeysWithValues: prompt.vehicles.map { ($0.id, $0) })

        if case .deadlock = solveResult {
            let someVehicles = prompt.vehicles.shuffled().prefix(3).map { vehicleDisplayName($0) }
            var opts = Array(someVehicles) + [noPrioText]
            opts.shuffle()
            return Question(
                text: trafLocalized("traffic_prompt_first", fallback: "Which vehicle goes FIRST?"),
                subtext: nil,
                options: opts,
                correctIndex: opts.firstIndex(of: noPrioText) ?? 0,
                maxTime: time,
                promptImageCaption: caption,
                trafficPriorityPrompt: prompt
            )
        }

        guard case .ordered(let orderIDs) = solveResult, !orderIDs.isEmpty else {
            return Question(
                text: trafLocalized("traffic_prompt_first", fallback: "Which vehicle goes FIRST?"),
                options: [noPrioText, "A", "B", "C"],
                correctIndex: 0,
                maxTime: time,
                promptImageCaption: caption,
                trafficPriorityPrompt: prompt
            )
        }

        switch level {
        case .beginner:
            let opts = prompt.vehicles.map { vehicleDisplayName($0) }.shuffled()
            let correctLabel = byID[orderIDs[0]].map { vehicleDisplayName($0) } ?? opts[0]
            return Question(
                text: trafLocalized("traffic_prompt_first", fallback: "Which vehicle goes FIRST?"),
                subtext: nil,
                options: opts,
                correctIndex: opts.firstIndex(of: correctLabel) ?? 0,
                maxTime: time,
                promptImageCaption: caption,
                trafficPriorityPrompt: prompt
            )

        case .easy:
            let correctLabel = byID[orderIDs[0]].map { vehicleDisplayName($0) } ?? ""
            var opts = prompt.vehicles.map { vehicleDisplayName($0) }
            if opts.count == 3 { opts.append(noPrioText) }
            opts.shuffle()
            return Question(
                text: trafLocalized("traffic_prompt_first", fallback: "Which vehicle goes FIRST?"),
                subtext: nil,
                options: opts,
                correctIndex: opts.firstIndex(of: correctLabel) ?? 0,
                maxTime: time,
                promptImageCaption: caption,
                trafficPriorityPrompt: prompt
            )

        case .medium:
            return makeOrderChoiceQuestion(prompt: prompt, orderIDs: orderIDs, byID: byID, caption: caption, maxTime: time)

        case .hard:
            if prompt.vehicles.count == 4 && Bool.random() {
                return makeTapToOrderTrafficQuestion(prompt: prompt, orderIDs: orderIDs, byID: byID, caption: caption, maxTime: time)
            }
            return makeOrderChoiceQuestion(prompt: prompt, orderIDs: orderIDs, byID: byID, caption: caption, maxTime: time)

        case .ultimate:
            if Int.random(in: 0..<100) < 65 {
                return makeTapToOrderTrafficQuestion(prompt: prompt, orderIDs: orderIDs, byID: byID, caption: caption, maxTime: time)
            }
            let lastLabel = byID[orderIDs.last ?? ""].map { vehicleDisplayName($0) } ?? ""
            let opts = prompt.vehicles.map { vehicleDisplayName($0) }.shuffled()
            return Question(
                text: trafLocalized("traffic_prompt_last", fallback: "Which vehicle goes LAST?"),
                subtext: nil,
                options: opts,
                correctIndex: opts.firstIndex(of: lastLabel) ?? 0,
                maxTime: time,
                promptImageCaption: caption,
                trafficPriorityPrompt: prompt
            )

        case .godlike:
            if Bool.random() {
                return makeTapToOrderTrafficQuestion(prompt: prompt, orderIDs: orderIDs, byID: byID, caption: caption, maxTime: time)
            }
            let firstLabel = byID[orderIDs[0]].map { vehicleDisplayName($0) } ?? ""
            let otherLabels = orderIDs.dropFirst().prefix(2).compactMap { byID[$0] }.map { vehicleDisplayName($0) }
            var opts = [firstLabel] + otherLabels + [noPrioText]
            opts.shuffle()
            return Question(
                text: trafLocalized("traffic_prompt_first", fallback: "Which vehicle goes FIRST?"),
                subtext: nil,
                options: opts,
                correctIndex: opts.firstIndex(of: firstLabel) ?? 0,
                maxTime: time,
                promptImageCaption: caption,
                trafficPriorityPrompt: prompt
            )
        }
    }

    private func makeOrderChoiceQuestion(
        prompt: TrafficPriorityPrompt,
        orderIDs: [String],
        byID: [String: TrafficVehicle],
        caption: String,
        maxTime: Double
    ) -> Question {
        let correctStr = "\u{2066}\(orderIDs.joined(separator: " → "))\u{2069}"
        var used: Set<String> = [correctStr]
        var opts: [String] = [correctStr]
        var attempts = 0
        while opts.count < 4 && attempts < 50 {
            attempts += 1
            let perm = orderIDs.shuffled()
            let s = "\u{2066}\(perm.joined(separator: " → "))\u{2069}"
            if !used.contains(s) {
                used.insert(s)
                opts.append(s)
            }
        }
        opts.shuffle()
        return Question(
            text: trafLocalized("traffic_prompt_order_choice", fallback: "Choose the crossing order"),
            subtext: nil,
            options: opts,
            correctIndex: opts.firstIndex(of: correctStr) ?? 0,
            maxTime: maxTime,
            promptImageCaption: caption,
            trafficPriorityPrompt: prompt
        )
    }

    private func makeTapToOrderTrafficQuestion(
        prompt: TrafficPriorityPrompt,
        orderIDs: [String],
        byID: [String: TrafficVehicle],
        caption: String,
        maxTime: Double
    ) -> Question {
        let shuffled = prompt.vehicles.shuffled()
        let options = shuffled.map { vehicleDisplayName($0) }
        let correctOrder = orderIDs.compactMap { id in shuffled.firstIndex { $0.id == id } }
        return Question(
            text: trafLocalized("traffic_prompt_tap_order", fallback: "Tap vehicles in crossing order"),
            subtext: nil,
            options: options,
            correctIndex: correctOrder.first ?? 0,
            maxTime: maxTime + 4,
            promptImageCaption: caption,
            interactionMode: .tapToOrder(correctOrder: correctOrder),
            trafficPriorityPrompt: prompt
        )
    }
}
