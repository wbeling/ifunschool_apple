import SwiftUI

struct IntersectionTrafficView: View {
    let prompt: TrafficPriorityPrompt
    var isCompact: Bool = false
    var isSpatial: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    private var boardSide: CGFloat {
        if isSpatial { return 256 }
        #if os(tvOS)
        return 250
        #else
        return isCompact ? 148 : 228
        #endif
    }

    private func vehicleColor(for name: String) -> Color {
        switch name {
        case "red":    return Color(red: 0.88, green: 0.22, blue: 0.24)
        case "green":  return Color(red: 0.16, green: 0.68, blue: 0.36)
        case "orange": return Color(red: 0.96, green: 0.54, blue: 0.10)
        case "purple": return Color(red: 0.58, green: 0.30, blue: 0.88)
        default:       return Color(red: 0.16, green: 0.48, blue: 0.94)
        }
    }

    private var missingArm: IntersectionArm? {
        if case .tJunction(let m) = prompt.shape { return m }
        return nil
    }

    var body: some View {
        let side = boardSide
        let grassFill: Color = colorScheme == .dark
            ? Color(red: 0.14, green: 0.25, blue: 0.18)
            : Color(red: 0.72, green: 0.86, blue: 0.68)
        let asphaltFill: Color = colorScheme == .dark
            ? Color(red: 0.22, green: 0.24, blue: 0.27)
            : Color(red: 0.34, green: 0.37, blue: 0.41)
        let curbStroke: Color = colorScheme == .dark
            ? Color.white.opacity(0.28)
            : Color(red: 0.86, green: 0.87, blue: 0.89)
        let laneLineColor = Color.white.opacity(0.75)

        ZStack(alignment: .topTrailing) {
            Canvas { ctx, size in
                let w = size.width
                let h = size.height
                let cx = w / 2
                let cy = h / 2
                let roadW = w * 0.40
                let halfR = roadW / 2
                let laneOff = roadW * 0.25

                // 1. Background grass/sidewalk
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(grassFill))

                // 2. Asphalt road arms
                var road = Path()
                road.addRect(CGRect(x: cx - halfR, y: cy - halfR, width: roadW, height: roadW))
                if missingArm != .south {
                    road.addRect(CGRect(x: cx - halfR, y: cy + halfR, width: roadW, height: h - (cy + halfR)))
                }
                if missingArm != .north {
                    road.addRect(CGRect(x: cx - halfR, y: 0, width: roadW, height: cy - halfR))
                }
                if missingArm != .east {
                    road.addRect(CGRect(x: cx + halfR, y: cy - halfR, width: w - (cx + halfR), height: roadW))
                }
                if missingArm != .west {
                    road.addRect(CGRect(x: 0, y: cy - halfR, width: cx - halfR, height: roadW))
                }
                ctx.fill(road, with: .color(asphaltFill))

                // 3. Curbs / outer road borders
                let curbStyle = StrokeStyle(lineWidth: 2.2)
                func drawLine(_ p1: CGPoint, _ p2: CGPoint, color: Color, style: StrokeStyle) {
                    var p = Path()
                    p.move(to: p1); p.addLine(to: p2)
                    ctx.stroke(p, with: .color(color), style: style)
                }

                if missingArm != .north {
                    drawLine(CGPoint(x: cx - halfR, y: 0), CGPoint(x: cx - halfR, y: cy - halfR), color: curbStroke, style: curbStyle)
                    drawLine(CGPoint(x: cx + halfR, y: 0), CGPoint(x: cx + halfR, y: cy - halfR), color: curbStroke, style: curbStyle)
                } else {
                    drawLine(CGPoint(x: cx - halfR, y: cy - halfR), CGPoint(x: cx + halfR, y: cy - halfR), color: curbStroke, style: curbStyle)
                }
                if missingArm != .south {
                    drawLine(CGPoint(x: cx - halfR, y: cy + halfR), CGPoint(x: cx - halfR, y: h), color: curbStroke, style: curbStyle)
                    drawLine(CGPoint(x: cx + halfR, y: cy + halfR), CGPoint(x: cx + halfR, y: h), color: curbStroke, style: curbStyle)
                } else {
                    drawLine(CGPoint(x: cx - halfR, y: cy + halfR), CGPoint(x: cx + halfR, y: cy + halfR), color: curbStroke, style: curbStyle)
                }
                if missingArm != .west {
                    drawLine(CGPoint(x: 0, y: cy - halfR), CGPoint(x: cx - halfR, y: cy - halfR), color: curbStroke, style: curbStyle)
                    drawLine(CGPoint(x: 0, y: cy + halfR), CGPoint(x: cx - halfR, y: cy + halfR), color: curbStroke, style: curbStyle)
                } else {
                    drawLine(CGPoint(x: cx - halfR, y: cy - halfR), CGPoint(x: cx - halfR, y: cy + halfR), color: curbStroke, style: curbStyle)
                }
                if missingArm != .east {
                    drawLine(CGPoint(x: cx + halfR, y: cy - halfR), CGPoint(x: w, y: cy - halfR), color: curbStroke, style: curbStyle)
                    drawLine(CGPoint(x: cx + halfR, y: cy + halfR), CGPoint(x: w, y: cy + halfR), color: curbStroke, style: curbStyle)
                } else {
                    drawLine(CGPoint(x: cx + halfR, y: cy - halfR), CGPoint(x: cx + halfR, y: cy + halfR), color: curbStroke, style: curbStyle)
                }

                // 4. Dashed center lane dividers + stop bars
                let dashStyle = StrokeStyle(lineWidth: 1.5, dash: [w * 0.032, w * 0.028])
                let stopStyle = StrokeStyle(lineWidth: 2.2)
                if missingArm != .north {
                    drawLine(CGPoint(x: cx, y: 0), CGPoint(x: cx, y: cy - halfR - 2), color: laneLineColor, style: dashStyle)
                    let sx0 = prompt.handedness == .rightHand ? cx - halfR + 3 : cx + 2
                    let sx1 = prompt.handedness == .rightHand ? cx - 2 : cx + halfR - 3
                    drawLine(CGPoint(x: sx0, y: cy - halfR), CGPoint(x: sx1, y: cy - halfR), color: .white.opacity(0.85), style: stopStyle)
                }
                if missingArm != .south {
                    drawLine(CGPoint(x: cx, y: cy + halfR + 2), CGPoint(x: cx, y: h), color: laneLineColor, style: dashStyle)
                    let sx0 = prompt.handedness == .rightHand ? cx + 2 : cx - halfR + 3
                    let sx1 = prompt.handedness == .rightHand ? cx + halfR - 3 : cx - 2
                    drawLine(CGPoint(x: sx0, y: cy + halfR), CGPoint(x: sx1, y: cy + halfR), color: .white.opacity(0.85), style: stopStyle)
                }
                if missingArm != .west {
                    drawLine(CGPoint(x: 0, y: cy), CGPoint(x: cx - halfR - 2, y: cy), color: laneLineColor, style: dashStyle)
                    let sy0 = prompt.handedness == .rightHand ? cy + 2 : cy - halfR + 3
                    let sy1 = prompt.handedness == .rightHand ? cy + halfR - 3 : cy - 2
                    drawLine(CGPoint(x: cx - halfR, y: sy0), CGPoint(x: cx - halfR, y: sy1), color: .white.opacity(0.85), style: stopStyle)
                }
                if missingArm != .east {
                    drawLine(CGPoint(x: cx + halfR + 2, y: cy), CGPoint(x: w, y: cy), color: laneLineColor, style: dashStyle)
                    let sy0 = prompt.handedness == .rightHand ? cy - halfR + 3 : cy + 2
                    let sy1 = prompt.handedness == .rightHand ? cy - 2 : cy + halfR - 3
                    drawLine(CGPoint(x: cx + halfR, y: sy0), CGPoint(x: cx + halfR, y: sy1), color: .white.opacity(0.85), style: stopStyle)
                }

                // 5. Optional Tram Rails
                if let track = prompt.tramTrack {
                    let railColor = Color(white: 0.78).opacity(0.75)
                    let rOff: CGFloat = 3.2
                    if (track.armA == .south && track.armB == .north) || (track.armA == .north && track.armB == .south) {
                        for dx in [-rOff, rOff] {
                            let x = cx + (prompt.handedness == .rightHand ? laneOff : -laneOff) * 0.15 + dx
                            drawLine(CGPoint(x: x, y: 0), CGPoint(x: x, y: h), color: railColor, style: StrokeStyle(lineWidth: 1.4))
                        }
                    } else if (track.armA == .east && track.armB == .west) || (track.armA == .west && track.armB == .east) {
                        for dy in [-rOff, rOff] {
                            let y = cy + (prompt.handedness == .rightHand ? laneOff : -laneOff) * 0.15 + dy
                            drawLine(CGPoint(x: 0, y: y), CGPoint(x: w, y: y), color: railColor, style: StrokeStyle(lineWidth: 1.4))
                        }
                    }
                }

                // 6. Directional Turn Arrows ahead of vehicles
                let signSign: CGFloat = prompt.handedness == .rightHand ? 1.0 : -1.0
                for v in prompt.vehicles {
                    drawTurnArrow(ctx: ctx, vehicle: v, cx: cx, cy: cy, halfR: halfR, laneOff: laneOff, handSign: signSign, scale: w / 228.0)
                }

                // 7. Traffic Signs beside each controlled approach curb
                for (arm, control) in prompt.controls where control != .none {
                    if missingArm == arm { continue }
                    let pos = signPosition(for: arm, cx: cx, cy: cy, halfR: halfR, handSign: signSign, offset: w * 0.088)
                    drawControlSign(ctx: ctx, control: control, at: pos, arm: arm, size: w * 0.115)
                }

                // 8. Top-down Vehicles
                for v in prompt.vehicles {
                    drawVehicle(ctx: ctx, vehicle: v, cx: cx, cy: cy, halfR: halfR, laneOff: laneOff, handSign: signSign, w: w)
                }
            }
            .frame(width: side, height: side)
            .clipShape(RoundedRectangle(cornerRadius: isSpatial ? 18 : 14))
            .overlay(
                RoundedRectangle(cornerRadius: isSpatial ? 18 : 14)
                    .stroke(isSpatial ? Color.white.opacity(0.32) : Color.teal.opacity(0.35), lineWidth: 1.6)
            )

            Text(prompt.handedness.shortBadge)
                .font(.system(size: isCompact ? 9 : 10, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.black.opacity(0.62))
                .clipShape(Capsule())
                .padding(6)
        }
    }

    private func vehicleCenter(arm: IntersectionArm, cx: CGFloat, cy: CGFloat, dist: CGFloat, laneOff: CGFloat, handSign: CGFloat) -> CGPoint {
        switch arm {
        case .south: return CGPoint(x: cx + laneOff * handSign, y: cy + dist)
        case .east:  return CGPoint(x: cx + dist, y: cy - laneOff * handSign)
        case .north: return CGPoint(x: cx - laneOff * handSign, y: cy - dist)
        case .west:  return CGPoint(x: cx - dist, y: cy + laneOff * handSign)
        }
    }

    private func signPosition(for arm: IntersectionArm, cx: CGFloat, cy: CGFloat, halfR: CGFloat, handSign: CGFloat, offset: CGFloat) -> CGPoint {
        let edgeDist = halfR + offset
        switch arm {
        case .south: return CGPoint(x: cx + (halfR + offset * 0.9) * handSign, y: cy + edgeDist * 0.95)
        case .east:  return CGPoint(x: cx + edgeDist * 0.95, y: cy - (halfR + offset * 0.9) * handSign)
        case .north: return CGPoint(x: cx - (halfR + offset * 0.9) * handSign, y: cy - edgeDist * 0.95)
        case .west:  return CGPoint(x: cx - edgeDist * 0.95, y: cy + (halfR + offset * 0.9) * handSign)
        }
    }

    private func drawTurnArrow(
        ctx: GraphicsContext,
        vehicle: TrafficVehicle,
        cx: CGFloat,
        cy: CGFloat,
        halfR: CGFloat,
        laneOff: CGFloat,
        handSign: CGFloat,
        scale: CGFloat
    ) {
        let start = vehicleCenter(arm: vehicle.arm, cx: cx, cy: cy, dist: halfR + 6 * scale, laneOff: laneOff, handSign: handSign)
        let angleDeg: Double
        switch vehicle.arm {
        case .south: angleDeg = 0
        case .west:  angleDeg = 90
        case .north: angleDeg = 180
        case .east:  angleDeg = 270
        }

        ctx.drawLayer { layer in
            layer.translateBy(x: start.x, y: start.y)
            layer.rotate(by: .degrees(angleDeg))

            let len = halfR * 0.85
            var shaft = Path()
            let tip: CGPoint
            let tipDir: CGPoint

            switch vehicle.turn {
            case .straight:
                shaft.move(to: .zero)
                tip = CGPoint(x: 0, y: -len)
                shaft.addLine(to: tip)
                tipDir = CGPoint(x: 0, y: -1)
            case .left:
                shaft.move(to: .zero)
                tip = CGPoint(x: -len * 0.65, y: -len * 0.68)
                shaft.addQuadCurve(to: tip, control: CGPoint(x: 0, y: -len * 0.68))
                tipDir = CGPoint(x: -1, y: 0)
            case .right:
                shaft.move(to: .zero)
                tip = CGPoint(x: len * 0.65, y: -len * 0.56)
                shaft.addQuadCurve(to: tip, control: CGPoint(x: 0, y: -len * 0.56))
                tipDir = CGPoint(x: 1, y: 0)
            }

            let arrowColor = Color.white.opacity(0.88)
            layer.stroke(shaft, with: .color(arrowColor), style: StrokeStyle(lineWidth: 2.2 * scale, lineCap: .round))

            let head = 5.5 * scale
            var tri = Path()
            tri.move(to: CGPoint(x: tip.x + tipDir.x * head * 0.5, y: tip.y + tipDir.y * head * 0.5))
            tri.addLine(to: CGPoint(x: tip.x - tipDir.x * head - tipDir.y * head * 0.65, y: tip.y - tipDir.y * head + tipDir.x * head * 0.65))
            tri.addLine(to: CGPoint(x: tip.x - tipDir.x * head + tipDir.y * head * 0.65, y: tip.y - tipDir.y * head - tipDir.x * head * 0.65))
            tri.closeSubpath()
            layer.fill(tri, with: .color(arrowColor))
        }
    }

    private func drawVehicle(
        ctx: GraphicsContext,
        vehicle: TrafficVehicle,
        cx: CGFloat,
        cy: CGFloat,
        halfR: CGFloat,
        laneOff: CGFloat,
        handSign: CGFloat,
        w: CGFloat
    ) {
        let isTram = (vehicle.kind == .tram)
        let dist = halfR + (isTram ? w * 0.16 : w * 0.13)
        let pos = vehicleCenter(arm: vehicle.arm, cx: cx, cy: cy, dist: dist, laneOff: laneOff, handSign: handSign)
        let bodyW = isTram ? w * 0.115 : w * 0.115
        let bodyH = isTram ? w * 0.25 : w * 0.185

        let angleDeg: Double
        switch vehicle.arm {
        case .south: angleDeg = 0
        case .west:  angleDeg = 90
        case .north: angleDeg = 180
        case .east:  angleDeg = 270
        }

        ctx.drawLayer { layer in
            layer.translateBy(x: pos.x, y: pos.y)
            layer.rotate(by: .degrees(angleDeg))

            let rect = CGRect(x: -bodyW / 2, y: -bodyH / 2, width: bodyW, height: bodyH)
            let cr: CGFloat = isTram ? 4 : 6
            let path = Path(roundedRect: rect, cornerRadius: cr)
            let fill = isTram ? Color(red: 0.94, green: 0.78, blue: 0.12) : vehicleColor(for: vehicle.colorName)
            layer.fill(path, with: .color(fill))
            layer.stroke(path, with: .color(Color.black.opacity(0.65)), lineWidth: 1.5)

            // Windshield on front edge
            let wsRect = CGRect(x: -bodyW * 0.36, y: -bodyH * 0.36, width: bodyW * 0.72, height: bodyH * 0.22)
            layer.fill(Path(roundedRect: wsRect, cornerRadius: 2), with: .color(Color.cyan.opacity(0.45)))

            if isTram {
                // Roof stripe & pantograph diamond hint
                let bar = Path(CGRect(x: -bodyW * 0.32, y: bodyH * 0.20, width: bodyW * 0.64, height: 2.2))
                layer.fill(bar, with: .color(Color.black.opacity(0.55)))
                let panto = Path(CGRect(x: -bodyW * 0.16, y: -bodyH * 0.08, width: bodyW * 0.32, height: 2.0))
                layer.fill(panto, with: .color(Color.black.opacity(0.55)))
            } else {
                // Twin front headlights
                let hlW: CGFloat = bodyW * 0.18
                let hlH: CGFloat = 2.6
                layer.fill(Path(CGRect(x: -bodyW * 0.38, y: -bodyH / 2, width: hlW, height: hlH)), with: .color(.white.opacity(0.95)))
                layer.fill(Path(CGRect(x: bodyW * 0.20, y: -bodyH / 2, width: hlW, height: hlH)), with: .color(.white.opacity(0.95)))
            }

            // Turning blinker dot
            if vehicle.turn != .straight {
                let bx = vehicle.turn == .left ? -bodyW * 0.44 : bodyW * 0.34
                let blink = Path(ellipseIn: CGRect(x: bx, y: -bodyH * 0.48, width: 4.5, height: 4.5))
                layer.fill(blink, with: .color(Color(red: 1.0, green: 0.78, blue: 0.0)))
            }
        }

        // Upright badge letter drawn after rotation so text is always readable
        let txt = Text(vehicle.id)
            .font(.system(size: max(10, w * 0.068), weight: .heavy, design: .rounded))
            .foregroundColor(isTram ? .black : .white)
        ctx.draw(txt, at: pos, anchor: .center)
    }

    private func drawControlSign(ctx: GraphicsContext, control: RoadControl, at pos: CGPoint, arm: IntersectionArm, size: CGFloat) {
        let r = size * 0.46
        switch control {
        case .none:
            return

        case .priority:
            var d = Path()
            d.move(to: CGPoint(x: pos.x, y: pos.y - r))
            d.addLine(to: CGPoint(x: pos.x + r, y: pos.y))
            d.addLine(to: CGPoint(x: pos.x, y: pos.y + r))
            d.addLine(to: CGPoint(x: pos.x - r, y: pos.y))
            d.closeSubpath()
            ctx.fill(d, with: .color(.white))
            ctx.stroke(d, with: .color(.black.opacity(0.7)), lineWidth: 1.2)
            var inner = Path()
            let ir = r * 0.72
            inner.move(to: CGPoint(x: pos.x, y: pos.y - ir))
            inner.addLine(to: CGPoint(x: pos.x + ir, y: pos.y))
            inner.addLine(to: CGPoint(x: pos.x, y: pos.y + ir))
            inner.addLine(to: CGPoint(x: pos.x - ir, y: pos.y))
            inner.closeSubpath()
            ctx.fill(inner, with: .color(Color(red: 0.98, green: 0.80, blue: 0.08)))

        case .priorityBending(let otherArm):
            let sq = CGRect(x: pos.x - r, y: pos.y - r, width: r * 2, height: r * 2)
            let p = Path(roundedRect: sq, cornerRadius: 3)
            ctx.fill(p, with: .color(.white))
            ctx.stroke(p, with: .color(.black.opacity(0.8)), lineWidth: 1.3)

            // Draw thin subordinate arms + thick bending priority elbow
            func armEnd(_ a: IntersectionArm) -> CGPoint {
                let d = r * 0.78
                switch a {
                case .south: return CGPoint(x: pos.x, y: pos.y + d)
                case .north: return CGPoint(x: pos.x, y: pos.y - d)
                case .east:  return CGPoint(x: pos.x + d, y: pos.y)
                case .west:  return CGPoint(x: pos.x - d, y: pos.y)
                }
            }
            for a in IntersectionArm.allCases where a != arm && a != otherArm {
                var thin = Path()
                thin.move(to: pos); thin.addLine(to: armEnd(a))
                ctx.stroke(thin, with: .color(.black.opacity(0.5)), lineWidth: 1.5)
            }
            var thick = Path()
            thick.move(to: armEnd(arm))
            thick.addLine(to: pos)
            thick.addLine(to: armEnd(otherArm))
            ctx.stroke(thick, with: .color(.black), style: StrokeStyle(lineWidth: 3.6, lineCap: .round, lineJoin: .round))

        case .yield:
            var tri = Path()
            tri.move(to: CGPoint(x: pos.x - r, y: pos.y - r * 0.75))
            tri.addLine(to: CGPoint(x: pos.x + r, y: pos.y - r * 0.75))
            tri.addLine(to: CGPoint(x: pos.x, y: pos.y + r))
            tri.closeSubpath()
            ctx.fill(tri, with: .color(.white))
            ctx.stroke(tri, with: .color(Color(red: 0.86, green: 0.14, blue: 0.16)), style: StrokeStyle(lineWidth: 2.8, lineJoin: .round))

        case .stop:
            var oct = Path()
            for i in 0..<8 {
                let a = (Double(i) * 45.0 + 22.5) * .pi / 180.0
                let pt = CGPoint(x: pos.x + CGFloat(cos(a)) * r, y: pos.y + CGFloat(sin(a)) * r)
                if i == 0 { oct.move(to: pt) } else { oct.addLine(to: pt) }
            }
            oct.closeSubpath()
            ctx.fill(oct, with: .color(Color(red: 0.86, green: 0.12, blue: 0.14)))
            ctx.stroke(oct, with: .color(.white), lineWidth: 1.4)
            let stopTxt = Text("STOP")
                .font(.system(size: max(5, r * 0.56), weight: .black, design: .rounded))
                .foregroundColor(.white)
            ctx.draw(stopTxt, at: pos, anchor: .center)

        case .greenLight, .redLight:
            let box = CGRect(x: pos.x - r * 0.58, y: pos.y - r * 1.05, width: r * 1.16, height: r * 2.10)
            let bp = Path(roundedRect: box, cornerRadius: 4)
            ctx.fill(bp, with: .color(Color(white: 0.12)))
            ctx.stroke(bp, with: .color(.white.opacity(0.65)), lineWidth: 1.0)
            let lampR = r * 0.36
            let topC = CGRect(x: pos.x - lampR, y: pos.y - r * 0.78, width: lampR * 2, height: lampR * 2)
            let botC = CGRect(x: pos.x - lampR, y: pos.y + r * 0.08, width: lampR * 2, height: lampR * 2)
            let isGreen = (control == .greenLight)
            ctx.fill(Path(ellipseIn: topC), with: .color(isGreen ? Color.red.opacity(0.25) : Color(red: 1.0, green: 0.18, blue: 0.20)))
            ctx.fill(Path(ellipseIn: botC), with: .color(isGreen ? Color(red: 0.16, green: 0.90, blue: 0.36) : Color.green.opacity(0.25)))
        }
    }
}

// MARK: - Xcode #Preview Gallery

private func previewScenario(_ id: String, handedness: DrivingHandedness, rotation: Int = 0) -> TrafficPriorityPrompt {
    let sc = QuestionGenerator.trafficCanonicalScenarios.first { $0.id == id } ?? QuestionGenerator.trafficCanonicalScenarios[0]
    return QuestionGenerator.buildTrafficPrompt(from: sc, handedness: handedness, rotation: rotation, shuffleLabels: false)
}

#Preview("RHT — Priority vs Yield (Beginner)") {
    IntersectionTrafficView(prompt: previewScenario("beg_prio_yield", handedness: .rightHand))
        .padding()
}

#Preview("RHT — Bending Priority + Tram (Hard)") {
    IntersectionTrafficView(prompt: previewScenario("god_bend_tram_turn", handedness: .rightHand))
        .padding()
}

#Preview("LHT (UK) — Left Lane & Right Turn") {
    IntersectionTrafficView(prompt: previewScenario("easy_prio_2cars_turn", handedness: .leftHand))
        .padding()
}

#Preview("LHT (UK) — T-Junction & Give Way") {
    IntersectionTrafficView(prompt: previewScenario("med_tjunc_prio_turn", handedness: .leftHand))
        .padding()
}

#Preview("Traffic Lights — Opposing Turn") {
    IntersectionTrafficView(prompt: previewScenario("easy_green_turn_red", handedness: .rightHand))
        .padding()
}

#Preview("Godlike — 4-Way Deadlock") {
    IntersectionTrafficView(prompt: previewScenario("god_deadlock_straight", handedness: .rightHand))
        .padding()
}

#Preview("Gallery — Light & Dark") {
    ScrollView {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            VStack {
                Text("RHT Priority").font(.caption.bold())
                IntersectionTrafficView(prompt: previewScenario("beg_prio_yield", handedness: .rightHand), isCompact: true)
            }
            VStack {
                Text("LHT (UK) Turn").font(.caption.bold())
                IntersectionTrafficView(prompt: previewScenario("easy_prio_2cars_turn", handedness: .leftHand), isCompact: true)
            }
            VStack {
                Text("Bending + Tram").font(.caption.bold())
                IntersectionTrafficView(prompt: previewScenario("god_bend_tram_turn", handedness: .rightHand), isCompact: true)
            }
            VStack {
                Text("4-Way Deadlock").font(.caption.bold())
                IntersectionTrafficView(prompt: previewScenario("god_deadlock_straight", handedness: .rightHand), isCompact: true)
            }
        }
        .padding()
    }
}
