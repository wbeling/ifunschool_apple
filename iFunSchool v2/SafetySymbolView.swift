import SwiftUI

struct SafetySymbolView: View {
    let kind: SafetySymbolKind
    var size: CGFloat = 120
    @Environment(\.colorScheme) private var colorScheme

    private var ink: Color {
        colorScheme == .dark ? .white : Color(red: 0.10, green: 0.11, blue: 0.13)
    }

    private var cardBg: Color {
        colorScheme == .dark ? Color.white.opacity(0.08) : Color.white
    }

    var body: some View {
        Canvas { ctx, canvasSize in
            let s = min(canvasSize.width, canvasSize.height)
            let cx = canvasSize.width * 0.5
            let cy = canvasSize.height * 0.5
            let rect = CGRect(x: cx - s * 0.46, y: cy - s * 0.46, width: s * 0.92, height: s * 0.92)
            draw(kind, in: rect, ctx: &ctx)
        }
        .frame(width: size, height: size)
        .accessibilityLabel(kind.rawValue)
    }

    // MARK: - Top-Level Dispatch

    private func draw(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        switch kind {
        // GHS (9)
        case .safety_ghs_explosive, .safety_ghs_flammable, .safety_ghs_oxidizer, .safety_ghs_gas,
             .safety_ghs_corrosive, .safety_ghs_toxic, .safety_ghs_irritant, .safety_ghs_health,
             .safety_ghs_environment:
            drawGHS(kind, in: r, ctx: &ctx)

        // ISO Warning (14)
        case .safety_w_general, .safety_w_radioactive, .safety_w_laser, .safety_w_non_ionizing,
             .safety_w_magnetic, .safety_w_biohazard, .safety_w_cold, .safety_w_slippery,
             .safety_w_voltage, .safety_w_hot, .safety_w_autostart, .safety_w_flammable,
             .safety_w_crush_hands, .safety_w_battery:
            drawISOWarning(kind, in: r, ctx: &ctx)

        // ISO Prohibition (9)
        case .safety_p_no_smoking, .safety_p_no_flame, .safety_p_no_pedestrians, .safety_p_not_drinkable,
             .safety_p_no_pacemaker, .safety_p_do_not_touch, .safety_p_no_water_extinguish,
             .safety_p_no_phones, .safety_p_no_photo:
            drawISOProhibition(kind, in: r, ctx: &ctx)

        // ISO Mandatory (6)
        case .safety_m_ear, .safety_m_eye, .safety_m_gloves, .safety_m_helmet,
             .safety_m_mask, .safety_m_wash_hands:
            drawISOMandatory(kind, in: r, ctx: &ctx)

        // ISO Emergency & Fire (5)
        case .safety_e_exit, .safety_e_first_aid, .safety_e_assembly, .safety_e_aed, .safety_f_extinguisher:
            drawISOEmergency(kind, in: r, ctx: &ctx)

        // Recycling & Eco (19)
        case .safety_rec_01_pet, .safety_rec_02_hdpe, .safety_rec_03_pvc, .safety_rec_04_ldpe,
             .safety_rec_05_pp, .safety_rec_06_ps, .safety_rec_07_other,
             .safety_rec_20_pap, .safety_rec_21_pap, .safety_rec_40_fe, .safety_rec_41_alu, .safety_rec_70_gl,
             .safety_rec_mobius, .safety_rec_weee, .safety_rec_tidy_man, .safety_rec_green_dot,
             .safety_rec_food_safe, .safety_rec_pao_12m, .safety_rec_compostable:
            drawRecycling(kind, in: r, ctx: &ctx)

        // Laundry Wash & Bleach (12)
        case .safety_lw_normal, .safety_lw_30, .safety_lw_40, .safety_lw_60, .safety_lw_95,
             .safety_lw_gentle, .safety_lw_delicate, .safety_lw_hand, .safety_lw_no_wash,
             .safety_lb_any, .safety_lb_non_chlorine, .safety_lb_no_bleach:
            drawLaundryWashBleach(kind, in: r, ctx: &ctx)

        // Laundry Dry (9)
        case .safety_ld_tumble, .safety_ld_tumble_low, .safety_ld_tumble_normal, .safety_ld_no_tumble,
             .safety_ld_line, .safety_ld_flat, .safety_ld_drip, .safety_ld_shade, .safety_ld_no_wring:
            drawLaundryDry(kind, in: r, ctx: &ctx)

        // Laundry Iron & Dry Clean (10)
        case .safety_li_low, .safety_li_med, .safety_li_high, .safety_li_no_iron, .safety_li_no_steam,
             .safety_lc_any_a, .safety_lc_p, .safety_lc_f, .safety_lc_wet_w, .safety_lc_no_dryclean:
            drawLaundryIronClean(kind, in: r, ctx: &ctx)

        // Shipping & Electronics (15)
        case .safety_sh_fragile, .safety_sh_this_way_up, .safety_sh_keep_dry, .safety_sh_keep_sun,
             .safety_sh_no_hooks, .safety_sh_center_gravity,
             .safety_el_ce, .safety_el_double_insulated, .safety_el_indoor,
             .safety_el_dc, .safety_el_ac, .safety_el_earth, .safety_el_standby,
             .safety_el_under_3, .safety_el_estimated:
            drawShippingElectronics(kind, in: r, ctx: &ctx)
        }
    }

    // MARK: - Primitive Helpers

    private func drawText(_ str: String, at pt: CGPoint, size: CGFloat, color: Color, weight: Font.Weight = .bold, design: Font.Design = .rounded, ctx: inout GraphicsContext) {
        let t = Text(str).font(.system(size: max(6, size), weight: weight, design: design)).foregroundColor(color)
        ctx.draw(t, at: pt, anchor: .center)
    }

    private func strokeCross(in r: CGRect, color: Color, width: CGFloat, ctx: inout GraphicsContext) {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.move(to: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    private func pt(_ r: CGRect, _ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: r.minX + r.width * x, y: r.minY + r.height * y)
    }

    private func subRect(_ r: CGRect, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
        CGRect(x: r.minX + r.width * x, y: r.minY + r.height * y, width: r.width * w, height: r.height * h)
    }

    private func drawFlame(in r: CGRect, color: Color, ctx: inout GraphicsContext) {
        var p = Path()
        p.move(to: pt(r, 0.50, 0.96))
        p.addCurve(to: pt(r, 0.16, 0.58), control1: pt(r, 0.24, 0.92), control2: pt(r, 0.14, 0.74))
        p.addCurve(to: pt(r, 0.42, 0.18), control1: pt(r, 0.18, 0.42), control2: pt(r, 0.34, 0.34))
        p.addCurve(to: pt(r, 0.56, 0.04), control1: pt(r, 0.46, 0.12), control2: pt(r, 0.52, 0.08))
        p.addCurve(to: pt(r, 0.64, 0.36), control1: pt(r, 0.54, 0.18), control2: pt(r, 0.60, 0.26))
        p.addCurve(to: pt(r, 0.78, 0.26), control1: pt(r, 0.69, 0.34), control2: pt(r, 0.75, 0.30))
        p.addCurve(to: pt(r, 0.84, 0.62), control1: pt(r, 0.86, 0.38), control2: pt(r, 0.86, 0.50))
        p.addCurve(to: pt(r, 0.50, 0.96), control1: pt(r, 0.82, 0.80), control2: pt(r, 0.72, 0.94))
        p.closeSubpath()
        ctx.fill(p, with: .color(color))
    }

    private func drawBolt(in r: CGRect, color: Color, ctx: inout GraphicsContext) {
        var p = Path()
        p.move(to: pt(r, 0.58, 0.02))
        p.addLine(to: pt(r, 0.22, 0.54))
        p.addLine(to: pt(r, 0.50, 0.54))
        p.addLine(to: pt(r, 0.38, 0.98))
        p.addLine(to: pt(r, 0.78, 0.42))
        p.addLine(to: pt(r, 0.50, 0.42))
        p.closeSubpath()
        ctx.fill(p, with: .color(color))
    }

    private func drawSkull(in r: CGRect, color: Color, eyeColor: Color, ctx: inout GraphicsContext) {
        // Crossbones
        let lw = max(2, r.width * 0.09)
        var bones = Path()
        bones.move(to: pt(r, 0.14, 0.66))
        bones.addLine(to: pt(r, 0.86, 0.90))
        bones.move(to: pt(r, 0.86, 0.66))
        bones.addLine(to: pt(r, 0.14, 0.90))
        ctx.stroke(bones, with: .color(color), style: StrokeStyle(lineWidth: lw, lineCap: .round))
        // Cranium & jaw
        ctx.fill(Path(ellipseIn: subRect(r, 0.24, 0.08, 0.52, 0.48)), with: .color(color))
        ctx.fill(Path(roundedRect: subRect(r, 0.34, 0.44, 0.32, 0.20), cornerRadius: r.width * 0.06), with: .color(color))
        // Eyes & nose
        ctx.fill(Path(ellipseIn: subRect(r, 0.33, 0.26, 0.12, 0.13)), with: .color(eyeColor))
        ctx.fill(Path(ellipseIn: subRect(r, 0.55, 0.26, 0.12, 0.13)), with: .color(eyeColor))
        var nose = Path()
        nose.move(to: pt(r, 0.50, 0.39))
        nose.addLine(to: pt(r, 0.45, 0.48))
        nose.addLine(to: pt(r, 0.55, 0.48))
        nose.closeSubpath()
        ctx.fill(nose, with: .color(eyeColor))
    }

    private func drawStarburst(center: CGPoint, outerR: CGFloat, innerR: CGFloat, spikes: Int, color: Color, ctx: inout GraphicsContext) {
        var p = Path()
        let total = spikes * 2
        for i in 0..<total {
            let rad = Double(i) * .pi / Double(spikes) - .pi / 2.0
            let rr = (i % 2 == 0) ? outerR : innerR
            let point = CGPoint(x: center.x + CGFloat(cos(rad)) * rr, y: center.y + CGFloat(sin(rad)) * rr)
            if i == 0 { p.move(to: point) } else { p.addLine(to: point) }
        }
        p.closeSubpath()
        ctx.fill(p, with: .color(color))
    }

    // MARK: - 1. GHS Chemical Hazards (9)

    private func drawGHS(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        let ghsRed = Color(red: 0.86, green: 0.12, blue: 0.15)
        var diamond = Path()
        diamond.move(to: pt(r, 0.5, 0.03))
        diamond.addLine(to: pt(r, 0.97, 0.5))
        diamond.addLine(to: pt(r, 0.5, 0.97))
        diamond.addLine(to: pt(r, 0.03, 0.5))
        diamond.closeSubpath()
        ctx.fill(diamond, with: .color(.white))
        ctx.stroke(diamond, with: .color(ghsRed), style: StrokeStyle(lineWidth: max(2.5, r.width * 0.085), lineJoin: .miter))

        let inner = subRect(r, 0.25, 0.25, 0.50, 0.50)
        let black = Color.black

        switch kind {
        case .safety_ghs_explosive:
            drawStarburst(center: pt(inner, 0.34, 0.58), outerR: inner.width * 0.24, innerR: inner.width * 0.11, spikes: 7, color: black, ctx: &ctx)
            ctx.fill(Path(ellipseIn: subRect(inner, 0.16, 0.50, 0.28, 0.28)), with: .color(black))
            var rays = Path()
            for (x1, y1, x2, y2) in [(0.48, 0.42, 0.72, 0.16), (0.54, 0.48, 0.86, 0.34), (0.54, 0.58, 0.92, 0.56), (0.48, 0.68, 0.82, 0.82), (0.36, 0.40, 0.44, 0.12)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
                rays.move(to: pt(inner, x1, y1))
                rays.addLine(to: pt(inner, x2, y2))
            }
            ctx.stroke(rays, with: .color(black), style: StrokeStyle(lineWidth: max(1.5, r.width * 0.032), lineCap: .round))

        case .safety_ghs_flammable:
            drawFlame(in: subRect(inner, 0.08, 0.04, 0.84, 0.86), color: black, ctx: &ctx)
            ctx.fill(Path(roundedRect: subRect(inner, 0.12, 0.88, 0.76, 0.07), cornerRadius: 2), with: .color(black))

        case .safety_ghs_oxidizer:
            drawFlame(in: subRect(inner, 0.20, 0.00, 0.60, 0.54), color: black, ctx: &ctx)
            ctx.stroke(Path(ellipseIn: subRect(inner, 0.28, 0.46, 0.44, 0.40)), with: .color(black), lineWidth: max(2, r.width * 0.045))
            ctx.fill(Path(roundedRect: subRect(inner, 0.14, 0.86, 0.72, 0.07), cornerRadius: 2), with: .color(black))

        case .safety_ghs_gas:
            ctx.drawLayer { layer in
                layer.translateBy(x: inner.midX, y: inner.midY)
                layer.rotate(by: .degrees(-42))
                let cyl = CGRect(x: -inner.width * 0.44, y: -inner.height * 0.14, width: inner.width * 0.74, height: inner.height * 0.28)
                layer.fill(Path(roundedRect: cyl, cornerRadius: cyl.height * 0.48), with: .color(black))
                let neck = CGRect(x: cyl.maxX - 3, y: -cyl.height * 0.22, width: inner.width * 0.16, height: cyl.height * 0.44)
                layer.fill(Path(roundedRect: neck, cornerRadius: 2), with: .color(black))
            }

        case .safety_ghs_corrosive:
            let lw = max(1.6, r.width * 0.036)
            // Left bar & right hand
            ctx.fill(Path(roundedRect: subRect(inner, 0.02, 0.76, 0.40, 0.12), cornerRadius: 2), with: .color(black))
            ctx.fill(Path(roundedRect: subRect(inner, 0.54, 0.74, 0.42, 0.12), cornerRadius: 4), with: .color(black))
            // Two pouring test tubes
            var tubes = Path()
            tubes.move(to: pt(inner, 0.12, 0.10))
            tubes.addLine(to: pt(inner, 0.34, 0.38))
            tubes.move(to: pt(inner, 0.86, 0.10))
            tubes.addLine(to: pt(inner, 0.64, 0.38))
            ctx.stroke(tubes, with: .color(black), style: StrokeStyle(lineWidth: lw * 2.1, lineCap: .round))
            // Drops
            for dp in [(0.34, 0.54), (0.30, 0.66), (0.64, 0.54), (0.68, 0.66)] as [(CGFloat, CGFloat)] {
                ctx.fill(Path(ellipseIn: subRect(inner, dp.0 - 0.04, dp.1 - 0.04, 0.08, 0.11)), with: .color(black))
            }

        case .safety_ghs_toxic:
            drawSkull(in: subRect(inner, 0.02, 0.04, 0.96, 0.90), color: black, eyeColor: .white, ctx: &ctx)

        case .safety_ghs_irritant:
            drawText("!", at: CGPoint(x: inner.midX, y: inner.midY), size: r.height * 0.46, color: black, weight: .black, ctx: &ctx)

        case .safety_ghs_health:
            // Head
            ctx.fill(Path(ellipseIn: subRect(inner, 0.36, 0.04, 0.28, 0.28)), with: .color(black))
            // Shoulders & torso
            var body = Path()
            body.move(to: pt(inner, 0.14, 0.94))
            body.addLine(to: pt(inner, 0.18, 0.44))
            body.addQuadCurve(to: pt(inner, 0.82, 0.44), control: pt(inner, 0.50, 0.26))
            body.addLine(to: pt(inner, 0.86, 0.94))
            body.closeSubpath()
            ctx.fill(body, with: .color(black))
            drawStarburst(center: pt(inner, 0.50, 0.62), outerR: inner.width * 0.24, innerR: inner.width * 0.09, spikes: 6, color: .white, ctx: &ctx)

        case .safety_ghs_environment:
            // Ground slope
            var ground = Path()
            ground.move(to: pt(inner, 0.04, 0.72))
            ground.addLine(to: pt(inner, 0.56, 0.72))
            ground.addLine(to: pt(inner, 0.46, 0.88))
            ground.addLine(to: pt(inner, 0.04, 0.88))
            ground.closeSubpath()
            ctx.fill(ground, with: .color(black))
            // Dead tree
            var tree = Path()
            tree.move(to: pt(inner, 0.26, 0.72))
            tree.addLine(to: pt(inner, 0.26, 0.16))
            tree.move(to: pt(inner, 0.26, 0.46))
            tree.addLine(to: pt(inner, 0.08, 0.28))
            tree.move(to: pt(inner, 0.26, 0.36))
            tree.addLine(to: pt(inner, 0.44, 0.20))
            ctx.stroke(tree, with: .color(black), style: StrokeStyle(lineWidth: max(2, r.width * 0.04), lineCap: .round))
            // Dead fish
            ctx.fill(Path(ellipseIn: subRect(inner, 0.52, 0.56, 0.34, 0.18)), with: .color(black))
            var tail = Path()
            tail.move(to: pt(inner, 0.82, 0.65))
            tail.addLine(to: pt(inner, 0.96, 0.54))
            tail.addLine(to: pt(inner, 0.96, 0.76))
            tail.closeSubpath()
            ctx.fill(tail, with: .color(black))
            // Water line
            var wave = Path()
            wave.move(to: pt(inner, 0.46, 0.82))
            wave.addQuadCurve(to: pt(inner, 0.96, 0.82), control: pt(inner, 0.71, 0.70))
            ctx.stroke(wave, with: .color(black), style: StrokeStyle(lineWidth: max(1.6, r.width * 0.03), lineCap: .round))

        default:
            break
        }
    }

    // MARK: - 2. ISO 7010 Warning Signs (14)

    private func drawISOWarning(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        let yellow = Color(red: 0.98, green: 0.80, blue: 0.08)
        let black = Color.black

        var tri = Path()
        tri.move(to: pt(r, 0.50, 0.07))
        tri.addLine(to: pt(r, 0.95, 0.88))
        tri.addLine(to: pt(r, 0.05, 0.88))
        tri.closeSubpath()
        ctx.fill(tri, with: .color(yellow))
        ctx.stroke(tri, with: .color(black), style: StrokeStyle(lineWidth: max(2.5, r.width * 0.068), lineJoin: .round))

        let inner = subRect(r, 0.28, 0.34, 0.44, 0.44)
        let lw = max(1.8, r.width * 0.036)

        switch kind {
        case .safety_w_general:
            drawText("!", at: CGPoint(x: inner.midX, y: inner.midY + r.height * 0.02), size: r.height * 0.42, color: black, weight: .black, ctx: &ctx)

        case .safety_w_radioactive:
            let c = pt(inner, 0.50, 0.54)
            let outerR = inner.width * 0.42
            for startDeg in [30.0, 150.0, 270.0] {
                var blade = Path()
                blade.move(to: c)
                blade.addArc(center: c, radius: outerR, startAngle: .degrees(startDeg - 28), endAngle: .degrees(startDeg + 28), clockwise: false)
                blade.closeSubpath()
                ctx.fill(blade, with: .color(black))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - outerR * 0.30, y: c.y - outerR * 0.30, width: outerR * 0.60, height: outerR * 0.60)), with: .color(yellow))
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - outerR * 0.19, y: c.y - outerR * 0.19, width: outerR * 0.38, height: outerR * 0.38)), with: .color(black))

        case .safety_w_laser:
            drawStarburst(center: pt(inner, 0.34, 0.58), outerR: inner.width * 0.28, innerR: inner.width * 0.10, spikes: 8, color: black, ctx: &ctx)
            var ray = Path()
            ray.move(to: pt(inner, 0.34, 0.58))
            ray.addLine(to: pt(inner, 0.96, 0.58))
            ctx.stroke(ray, with: .color(black), style: StrokeStyle(lineWidth: lw, lineCap: .round))

        case .safety_w_non_ionizing:
            var ant = Path()
            ant.move(to: pt(inner, 0.50, 0.94))
            ant.addLine(to: pt(inner, 0.50, 0.44))
            ctx.stroke(ant, with: .color(black), style: StrokeStyle(lineWidth: lw, lineCap: .round))
            ctx.fill(Path(ellipseIn: subRect(inner, 0.42, 0.32, 0.16, 0.16)), with: .color(black))
            for radius in [0.22, 0.36] as [CGFloat] {
                var lArc = Path()
                lArc.addArc(center: pt(inner, 0.50, 0.40), radius: inner.width * radius, startAngle: .degrees(145), endAngle: .degrees(215), clockwise: false)
                ctx.stroke(lArc, with: .color(black), lineWidth: lw * 0.85)
                var rArc = Path()
                rArc.addArc(center: pt(inner, 0.50, 0.40), radius: inner.width * radius, startAngle: .degrees(-35), endAngle: .degrees(35), clockwise: false)
                ctx.stroke(rArc, with: .color(black), lineWidth: lw * 0.85)
            }

        case .safety_w_magnetic:
            var mag = Path()
            mag.move(to: pt(inner, 0.28, 0.26))
            mag.addLine(to: pt(inner, 0.28, 0.58))
            mag.addArc(center: pt(inner, 0.50, 0.58), radius: inner.width * 0.22, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
            mag.addLine(to: pt(inner, 0.72, 0.26))
            ctx.stroke(mag, with: .color(black), style: StrokeStyle(lineWidth: max(3, inner.width * 0.16), lineCap: .butt))
            ctx.fill(Path(CGRect(x: inner.minX + inner.width * 0.20, y: inner.minY + inner.height * 0.16, width: inner.width * 0.16, height: inner.height * 0.10)), with: .color(black))
            ctx.fill(Path(CGRect(x: inner.minX + inner.width * 0.64, y: inner.minY + inner.height * 0.16, width: inner.width * 0.16, height: inner.height * 0.10)), with: .color(black))

        case .safety_w_biohazard:
            let c = pt(inner, 0.50, 0.54)
            let cr = inner.width * 0.22
            for deg in [270.0, 30.0, 150.0] {
                let rad = deg * .pi / 180.0
                let ox = c.x + CGFloat(cos(rad)) * cr * 0.72
                let oy = c.y + CGFloat(sin(rad)) * cr * 0.72
                ctx.stroke(Path(ellipseIn: CGRect(x: ox - cr, y: oy - cr, width: cr * 2, height: cr * 2)), with: .color(black), lineWidth: max(2.0, inner.width * 0.085))
            }
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x - cr * 0.45, y: c.y - cr * 0.45, width: cr * 0.90, height: cr * 0.90)), with: .color(yellow), lineWidth: max(1.5, inner.width * 0.06))

        case .safety_w_cold:
            let c = pt(inner, 0.50, 0.54)
            let radLen = inner.width * 0.36
            var flake = Path()
            for i in 0..<3 {
                let a = Double(i) * .pi / 3.0
                flake.move(to: CGPoint(x: c.x - CGFloat(cos(a)) * radLen, y: c.y - CGFloat(sin(a)) * radLen))
                flake.addLine(to: CGPoint(x: c.x + CGFloat(cos(a)) * radLen, y: c.y + CGFloat(sin(a)) * radLen))
            }
            ctx.stroke(flake, with: .color(black), style: StrokeStyle(lineWidth: lw, lineCap: .round))

        case .safety_w_slippery:
            var floor = Path()
            floor.move(to: pt(inner, 0.12, 0.88))
            floor.addLine(to: pt(inner, 0.88, 0.88))
            ctx.stroke(floor, with: .color(black), style: StrokeStyle(lineWidth: lw, lineCap: .round))
            ctx.fill(Path(ellipseIn: subRect(inner, 0.54, 0.18, 0.16, 0.16)), with: .color(black))
            var fig = Path()
            fig.move(to: pt(inner, 0.56, 0.36))
            fig.addLine(to: pt(inner, 0.42, 0.62))
            fig.addLine(to: pt(inner, 0.62, 0.72))
            fig.addLine(to: pt(inner, 0.54, 0.86))
            fig.move(to: pt(inner, 0.42, 0.62))
            fig.addLine(to: pt(inner, 0.24, 0.82))
            fig.move(to: pt(inner, 0.50, 0.44))
            fig.addLine(to: pt(inner, 0.30, 0.42))
            ctx.stroke(fig, with: .color(black), style: StrokeStyle(lineWidth: max(2.2, inner.width * 0.085), lineCap: .round, lineJoin: .round))

        case .safety_w_voltage:
            drawBolt(in: subRect(inner, 0.22, 0.06, 0.56, 0.86), color: black, ctx: &ctx)

        case .safety_w_hot:
            ctx.fill(Path(roundedRect: subRect(inner, 0.16, 0.76, 0.68, 0.12), cornerRadius: 2), with: .color(black))
            for x in [0.30, 0.50, 0.70] as [CGFloat] {
                var w = Path()
                w.move(to: pt(inner, x, 0.68))
                w.addCurve(to: pt(inner, x, 0.24), control1: pt(inner, x - 0.09, 0.52), control2: pt(inner, x + 0.09, 0.38))
                ctx.stroke(w, with: .color(black), style: StrokeStyle(lineWidth: lw, lineCap: .round))
            }

        case .safety_w_autostart:
            let c = pt(inner, 0.50, 0.56)
            var arc1 = Path()
            arc1.addArc(center: c, radius: inner.width * 0.30, startAngle: .degrees(-150), endAngle: .degrees(-20), clockwise: false)
            ctx.stroke(arc1, with: .color(black), style: StrokeStyle(lineWidth: lw, lineCap: .round))
            var arc2 = Path()
            arc2.addArc(center: c, radius: inner.width * 0.30, startAngle: .degrees(30), endAngle: .degrees(160), clockwise: false)
            ctx.stroke(arc2, with: .color(black), style: StrokeStyle(lineWidth: lw, lineCap: .round))
            ctx.fill(Path(ellipseIn: subRect(inner, 0.40, 0.46, 0.20, 0.20)), with: .color(black))

        case .safety_w_flammable:
            drawFlame(in: subRect(inner, 0.18, 0.14, 0.64, 0.74), color: black, ctx: &ctx)

        case .safety_w_crush_hands:
            // Top & bottom crushing plates
            ctx.fill(Path(CGRect(x: inner.minX + inner.width * 0.16, y: inner.minY + inner.height * 0.24, width: inner.width * 0.68, height: inner.height * 0.12)), with: .color(black))
            ctx.fill(Path(CGRect(x: inner.minX + inner.width * 0.16, y: inner.minY + inner.height * 0.76, width: inner.width * 0.68, height: inner.height * 0.12)), with: .color(black))
            // Hand silhouette between plates
            ctx.fill(Path(roundedRect: subRect(inner, 0.28, 0.50, 0.42, 0.20), cornerRadius: 3), with: .color(black))
            var arrows = Path()
            arrows.move(to: pt(inner, 0.50, 0.08))
            arrows.addLine(to: pt(inner, 0.50, 0.26))
            ctx.stroke(arrows, with: .color(black), style: StrokeStyle(lineWidth: lw, lineCap: .round))

        case .safety_w_battery:
            ctx.stroke(Path(roundedRect: subRect(inner, 0.18, 0.40, 0.64, 0.44), cornerRadius: 3), with: .color(black), lineWidth: lw)
            ctx.fill(Path(CGRect(x: inner.minX + inner.width * 0.28, y: inner.minY + inner.height * 0.30, width: inner.width * 0.12, height: inner.height * 0.10)), with: .color(black))
            ctx.fill(Path(CGRect(x: inner.minX + inner.width * 0.60, y: inner.minY + inner.height * 0.30, width: inner.width * 0.12, height: inner.height * 0.10)), with: .color(black))
            drawBolt(in: subRect(inner, 0.36, 0.44, 0.28, 0.36), color: black, ctx: &ctx)

        default:
            break
        }
    }

    // MARK: - 3. ISO 7010 Prohibition Signs (9)

    private func drawISOProhibition(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        let red = Color(red: 0.86, green: 0.15, blue: 0.15)
        let black = Color.black
        let rimW = max(3, r.width * 0.105)
        let circle = Path(ellipseIn: r.insetBy(dx: rimW * 0.5, dy: rimW * 0.5))
        ctx.fill(circle, with: .color(.white))

        let inner = subRect(r, 0.24, 0.24, 0.52, 0.52)
        let lw = max(1.8, r.width * 0.036)

        switch kind {
        case .safety_p_no_smoking:
            ctx.fill(Path(CGRect(x: inner.minX + inner.width * 0.06, y: inner.minY + inner.height * 0.56, width: inner.width * 0.72, height: inner.height * 0.16)), with: .color(black))
            ctx.fill(Path(CGRect(x: inner.minX + inner.width * 0.82, y: inner.minY + inner.height * 0.56, width: inner.width * 0.12, height: inner.height * 0.16)), with: .color(black))
            var smoke = Path()
            smoke.move(to: pt(inner, 0.86, 0.48))
            smoke.addCurve(to: pt(inner, 0.74, 0.14), control1: pt(inner, 0.96, 0.36), control2: pt(inner, 0.66, 0.28))
            ctx.stroke(smoke, with: .color(black), style: StrokeStyle(lineWidth: lw, lineCap: .round))

        case .safety_p_no_flame:
            drawFlame(in: subRect(inner, 0.18, 0.06, 0.64, 0.74), color: black, ctx: &ctx)
            var match = Path()
            match.move(to: pt(inner, 0.20, 0.86))
            match.addLine(to: pt(inner, 0.80, 0.86))
            ctx.stroke(match, with: .color(black), style: StrokeStyle(lineWidth: lw * 1.4, lineCap: .round))

        case .safety_p_no_pedestrians:
            ctx.fill(Path(ellipseIn: subRect(inner, 0.42, 0.06, 0.20, 0.20)), with: .color(black))
            var p = Path()
            p.move(to: pt(inner, 0.50, 0.28))
            p.addLine(to: pt(inner, 0.46, 0.58))
            p.addLine(to: pt(inner, 0.28, 0.92))
            p.move(to: pt(inner, 0.46, 0.58))
            p.addLine(to: pt(inner, 0.72, 0.92))
            p.move(to: pt(inner, 0.48, 0.36))
            p.addLine(to: pt(inner, 0.26, 0.54))
            p.move(to: pt(inner, 0.48, 0.36))
            p.addLine(to: pt(inner, 0.74, 0.52))
            ctx.stroke(p, with: .color(black), style: StrokeStyle(lineWidth: max(2.2, inner.width * 0.10), lineCap: .round, lineJoin: .round))

        case .safety_p_not_drinkable:
            var tap = Path()
            tap.move(to: pt(inner, 0.12, 0.28))
            tap.addLine(to: pt(inner, 0.52, 0.28))
            tap.addLine(to: pt(inner, 0.52, 0.44))
            ctx.stroke(tap, with: .color(black), style: StrokeStyle(lineWidth: lw * 1.5, lineCap: .round, lineJoin: .round))
            ctx.fill(Path(ellipseIn: subRect(inner, 0.46, 0.50, 0.12, 0.14)), with: .color(black))
            var cup = Path()
            cup.move(to: pt(inner, 0.32, 0.68))
            cup.addLine(to: pt(inner, 0.38, 0.92))
            cup.addLine(to: pt(inner, 0.66, 0.92))
            cup.addLine(to: pt(inner, 0.72, 0.68))
            ctx.stroke(cup, with: .color(black), style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round))

        case .safety_p_no_pacemaker:
            var heart = Path()
            heart.move(to: pt(inner, 0.50, 0.86))
            heart.addCurve(to: pt(inner, 0.14, 0.38), control1: pt(inner, 0.20, 0.68), control2: pt(inner, 0.10, 0.50))
            heart.addArc(center: pt(inner, 0.32, 0.34), radius: inner.width * 0.18, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            heart.addArc(center: pt(inner, 0.68, 0.34), radius: inner.width * 0.18, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            heart.addCurve(to: pt(inner, 0.50, 0.86), control1: pt(inner, 0.90, 0.50), control2: pt(inner, 0.80, 0.68))
            ctx.fill(heart, with: .color(black))
            var ecg = Path()
            ecg.move(to: pt(inner, 0.18, 0.50))
            ecg.addLine(to: pt(inner, 0.38, 0.50))
            ecg.addLine(to: pt(inner, 0.46, 0.32))
            ecg.addLine(to: pt(inner, 0.56, 0.68))
            ecg.addLine(to: pt(inner, 0.64, 0.50))
            ecg.addLine(to: pt(inner, 0.82, 0.50))
            ctx.stroke(ecg, with: .color(.white), style: StrokeStyle(lineWidth: lw * 0.8, lineCap: .round, lineJoin: .round))

        case .safety_p_do_not_touch:
            ctx.fill(Path(roundedRect: subRect(inner, 0.10, 0.78, 0.80, 0.12), cornerRadius: 2), with: .color(black))
            ctx.fill(Path(roundedRect: subRect(inner, 0.30, 0.42, 0.40, 0.30), cornerRadius: 6), with: .color(black))
            var fingers = Path()
            for fx in [0.34, 0.44, 0.54, 0.64] as [CGFloat] {
                fingers.move(to: pt(inner, fx, 0.44))
                fingers.addLine(to: pt(inner, fx, 0.16))
            }
            ctx.stroke(fingers, with: .color(black), style: StrokeStyle(lineWidth: max(2.2, inner.width * 0.08), lineCap: .round))

        case .safety_p_no_water_extinguish:
            drawFlame(in: subRect(inner, 0.24, 0.36, 0.52, 0.56), color: black, ctx: &ctx)
            for dx in [0.30, 0.50, 0.70] as [CGFloat] {
                ctx.fill(Path(ellipseIn: subRect(inner, dx - 0.05, 0.10, 0.10, 0.14)), with: .color(black))
            }

        case .safety_p_no_phones:
            ctx.stroke(Path(roundedRect: subRect(inner, 0.30, 0.10, 0.40, 0.80), cornerRadius: r.width * 0.05), with: .color(black), lineWidth: lw * 1.2)
            ctx.fill(Path(ellipseIn: subRect(inner, 0.45, 0.76, 0.10, 0.10)), with: .color(black))

        case .safety_p_no_photo:
            ctx.fill(Path(roundedRect: subRect(inner, 0.10, 0.32, 0.80, 0.50), cornerRadius: r.width * 0.05), with: .color(black))
            ctx.fill(Path(roundedRect: subRect(inner, 0.34, 0.20, 0.32, 0.14), cornerRadius: 3), with: .color(black))
            ctx.fill(Path(ellipseIn: subRect(inner, 0.34, 0.42, 0.32, 0.32)), with: .color(.white))
            ctx.fill(Path(ellipseIn: subRect(inner, 0.41, 0.49, 0.18, 0.18)), with: .color(black))

        default:
            break
        }

        // Red outer ring + 45° diagonal slash
        ctx.stroke(circle, with: .color(red), lineWidth: rimW)
        var slash = Path()
        let c = CGPoint(x: r.midX, y: r.midY)
        let sr = (r.width * 0.5) - rimW * 0.5
        slash.move(to: CGPoint(x: c.x - sr * 0.707, y: c.y - sr * 0.707))
        slash.addLine(to: CGPoint(x: c.x + sr * 0.707, y: c.y + sr * 0.707))
        ctx.stroke(slash, with: .color(red), style: StrokeStyle(lineWidth: rimW * 0.92, lineCap: .butt))
    }

    // MARK: - 4. ISO 7010 Mandatory PPE (6)

    private func drawISOMandatory(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        let blue = Color(red: 0.11, green: 0.31, blue: 0.76)
        let white = Color.white
        ctx.fill(Path(ellipseIn: r), with: .color(blue))
        let inner = subRect(r, 0.20, 0.20, 0.60, 0.60)
        let lw = max(2, r.width * 0.042)

        switch kind {
        case .safety_m_ear:
            ctx.fill(Path(ellipseIn: subRect(inner, 0.26, 0.22, 0.48, 0.56)), with: .color(white))
            var band = Path()
            band.addArc(center: pt(inner, 0.50, 0.48), radius: inner.width * 0.34, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            ctx.stroke(band, with: .color(white), style: StrokeStyle(lineWidth: lw * 1.2, lineCap: .round))
            ctx.fill(Path(roundedRect: subRect(inner, 0.10, 0.38, 0.16, 0.30), cornerRadius: 5), with: .color(white))
            ctx.fill(Path(roundedRect: subRect(inner, 0.74, 0.38, 0.16, 0.30), cornerRadius: 5), with: .color(white))

        case .safety_m_eye:
            ctx.stroke(Path(roundedRect: subRect(inner, 0.08, 0.34, 0.38, 0.30), cornerRadius: 6), with: .color(white), lineWidth: lw * 1.2)
            ctx.stroke(Path(roundedRect: subRect(inner, 0.54, 0.34, 0.38, 0.30), cornerRadius: 6), with: .color(white), lineWidth: lw * 1.2)
            var bridge = Path()
            bridge.move(to: pt(inner, 0.46, 0.48))
            bridge.addLine(to: pt(inner, 0.54, 0.48))
            ctx.stroke(bridge, with: .color(white), lineWidth: lw * 1.2)

        case .safety_m_gloves:
            ctx.fill(Path(roundedRect: subRect(inner, 0.26, 0.46, 0.48, 0.40), cornerRadius: 6), with: .color(white))
            var fingers = Path()
            for (fx, topY) in [(0.30, 0.16), (0.42, 0.10), (0.54, 0.12), (0.66, 0.20), (0.18, 0.42)] as [(CGFloat, CGFloat)] {
                fingers.move(to: pt(inner, fx, 0.50))
                fingers.addLine(to: pt(inner, fx, topY))
            }
            ctx.stroke(fingers, with: .color(white), style: StrokeStyle(lineWidth: max(2.6, inner.width * 0.10), lineCap: .round))

        case .safety_m_helmet:
            var dome = Path()
            dome.addArc(center: pt(inner, 0.50, 0.62), radius: inner.width * 0.36, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            dome.closeSubpath()
            ctx.fill(dome, with: .color(white))
            ctx.fill(Path(roundedRect: subRect(inner, 0.08, 0.60, 0.84, 0.12), cornerRadius: 4), with: .color(white))
            ctx.fill(Path(roundedRect: subRect(inner, 0.44, 0.18, 0.12, 0.24), cornerRadius: 3), with: .color(white))

        case .safety_m_mask:
            ctx.fill(Path(roundedRect: subRect(inner, 0.18, 0.36, 0.64, 0.38), cornerRadius: 8), with: .color(white))
            var straps = Path()
            straps.move(to: pt(inner, 0.04, 0.40))
            straps.addLine(to: pt(inner, 0.20, 0.44))
            straps.move(to: pt(inner, 0.96, 0.40))
            straps.addLine(to: pt(inner, 0.80, 0.44))
            straps.move(to: pt(inner, 0.06, 0.66))
            straps.addLine(to: pt(inner, 0.20, 0.62))
            straps.move(to: pt(inner, 0.94, 0.66))
            straps.addLine(to: pt(inner, 0.80, 0.62))
            ctx.stroke(straps, with: .color(white), style: StrokeStyle(lineWidth: lw, lineCap: .round))

        case .safety_m_wash_hands:
            for (dx, dy) in [(0.34, 0.20), (0.50, 0.12), (0.66, 0.22), (0.42, 0.36), (0.58, 0.38)] as [(CGFloat, CGFloat)] {
                ctx.fill(Path(ellipseIn: subRect(inner, dx - 0.05, dy - 0.05, 0.10, 0.14)), with: .color(white))
            }
            ctx.fill(Path(roundedRect: subRect(inner, 0.14, 0.62, 0.72, 0.18), cornerRadius: 6), with: .color(white))
            ctx.fill(Path(roundedRect: subRect(inner, 0.22, 0.52, 0.56, 0.12), cornerRadius: 4), with: .color(white))

        default:
            break
        }
    }

    // MARK: - 5. ISO 7010 Emergency & Fire (5)

    private func drawISOEmergency(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        let isFire = (kind == .safety_f_extinguisher)
        let bg = isFire ? Color(red: 0.84, green: 0.14, blue: 0.14) : Color(red: 0.08, green: 0.50, blue: 0.24)
        let white = Color.white
        ctx.fill(Path(roundedRect: r, cornerRadius: r.width * 0.12), with: .color(bg))
        let inner = subRect(r, 0.14, 0.14, 0.72, 0.72)
        let lw = max(2, r.width * 0.045)

        switch kind {
        case .safety_e_exit:
            // Doorframe on right
            ctx.fill(Path(CGRect(x: inner.minX + inner.width * 0.60, y: inner.minY + inner.height * 0.06, width: inner.width * 0.34, height: inner.height * 0.88)), with: .color(white))
            ctx.fill(Path(CGRect(x: inner.minX + inner.width * 0.68, y: inner.minY + inner.height * 0.16, width: inner.width * 0.18, height: inner.height * 0.68)), with: .color(bg))
            // Running person
            ctx.fill(Path(ellipseIn: subRect(inner, 0.28, 0.18, 0.16, 0.16)), with: .color(white))
            var run = Path()
            run.move(to: pt(inner, 0.34, 0.36))
            run.addLine(to: pt(inner, 0.28, 0.62))
            run.addLine(to: pt(inner, 0.10, 0.86))
            run.move(to: pt(inner, 0.28, 0.62))
            run.addLine(to: pt(inner, 0.52, 0.86))
            run.move(to: pt(inner, 0.32, 0.42))
            run.addLine(to: pt(inner, 0.56, 0.48))
            run.move(to: pt(inner, 0.32, 0.42))
            run.addLine(to: pt(inner, 0.12, 0.54))
            ctx.stroke(run, with: .color(white), style: StrokeStyle(lineWidth: max(2.2, inner.width * 0.095), lineCap: .round, lineJoin: .round))

        case .safety_e_first_aid:
            ctx.fill(Path(roundedRect: subRect(inner, 0.36, 0.10, 0.28, 0.80), cornerRadius: 2), with: .color(white))
            ctx.fill(Path(roundedRect: subRect(inner, 0.10, 0.36, 0.80, 0.28), cornerRadius: 2), with: .color(white))

        case .safety_e_assembly:
            // 3 people silhouettes
            for px in [0.28, 0.50, 0.72] as [CGFloat] {
                ctx.fill(Path(ellipseIn: subRect(inner, px - 0.07, 0.28, 0.14, 0.14)), with: .color(white))
                ctx.fill(Path(roundedRect: subRect(inner, px - 0.08, 0.44, 0.16, 0.30), cornerRadius: 4), with: .color(white))
            }
            // 4 corner arrows pointing in
            var arr = Path()
            for (x1, y1, x2, y2) in [(0.04, 0.04, 0.20, 0.20), (0.96, 0.04, 0.80, 0.20), (0.04, 0.96, 0.20, 0.80), (0.96, 0.96, 0.80, 0.80)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
                arr.move(to: pt(inner, x1, y1))
                arr.addLine(to: pt(inner, x2, y2))
            }
            ctx.stroke(arr, with: .color(white), style: StrokeStyle(lineWidth: lw, lineCap: .round))

        case .safety_e_aed:
            var heart = Path()
            heart.move(to: pt(inner, 0.50, 0.90))
            heart.addCurve(to: pt(inner, 0.10, 0.38), control1: pt(inner, 0.18, 0.70), control2: pt(inner, 0.06, 0.50))
            heart.addArc(center: pt(inner, 0.30, 0.34), radius: inner.width * 0.20, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            heart.addArc(center: pt(inner, 0.70, 0.34), radius: inner.width * 0.20, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            heart.addCurve(to: pt(inner, 0.50, 0.90), control1: pt(inner, 0.94, 0.50), control2: pt(inner, 0.82, 0.70))
            ctx.fill(heart, with: .color(white))
            drawBolt(in: subRect(inner, 0.36, 0.30, 0.28, 0.44), color: bg, ctx: &ctx)

        case .safety_f_extinguisher:
            ctx.fill(Path(roundedRect: subRect(inner, 0.34, 0.30, 0.32, 0.62), cornerRadius: inner.width * 0.12), with: .color(white))
            ctx.fill(Path(roundedRect: subRect(inner, 0.44, 0.16, 0.12, 0.16), cornerRadius: 2), with: .color(white))
            var hose = Path()
            hose.move(to: pt(inner, 0.44, 0.22))
            hose.addLine(to: pt(inner, 0.18, 0.22))
            hose.addLine(to: pt(inner, 0.18, 0.52))
            hose.move(to: pt(inner, 0.50, 0.16))
            hose.addLine(to: pt(inner, 0.76, 0.10))
            ctx.stroke(hose, with: .color(white), style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round))

        default:
            break
        }
    }

    // MARK: - 6. Recycling, Resin & Eco Codes (19)

    private func drawRecyclingTriangle(in r: CGRect, color: Color, lw: CGFloat, ctx: inout GraphicsContext) {
        var tri = Path()
        tri.move(to: pt(r, 0.50, 0.08))
        tri.addLine(to: pt(r, 0.90, 0.80))
        tri.addLine(to: pt(r, 0.10, 0.80))
        tri.closeSubpath()
        ctx.stroke(tri, with: .color(color), style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round, dash: [r.width * 0.38, r.width * 0.10]))
        // Small arrowheads on sides
        var tips = Path()
        tips.move(to: pt(r, 0.68, 0.38))
        tips.addLine(to: pt(r, 0.74, 0.48))
        tips.addLine(to: pt(r, 0.62, 0.46))
        tips.move(to: pt(r, 0.52, 0.80))
        tips.addLine(to: pt(r, 0.42, 0.86))
        tips.addLine(to: pt(r, 0.42, 0.74))
        tips.move(to: pt(r, 0.30, 0.44))
        tips.addLine(to: pt(r, 0.24, 0.34))
        tips.addLine(to: pt(r, 0.36, 0.34))
        ctx.stroke(tips, with: .color(color), style: StrokeStyle(lineWidth: lw * 0.85, lineCap: .round, lineJoin: .round))
    }

    private func drawRecycling(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        let ecoGreen = Color(red: 0.11, green: 0.58, blue: 0.28)
        let lw = max(2.0, r.width * 0.068)

        let codeMap: [SafetySymbolKind: (String, String)] = [
            .safety_rec_01_pet: ("01", "PET"),
            .safety_rec_02_hdpe: ("02", "HDPE"),
            .safety_rec_03_pvc: ("03", "PVC"),
            .safety_rec_04_ldpe: ("04", "LDPE"),
            .safety_rec_05_pp: ("05", "PP"),
            .safety_rec_06_ps: ("06", "PS"),
            .safety_rec_07_other: ("07", "OTHER"),
            .safety_rec_20_pap: ("20", "PAP"),
            .safety_rec_21_pap: ("21", "PAP"),
            .safety_rec_40_fe: ("40", "FE"),
            .safety_rec_41_alu: ("41", "ALU"),
            .safety_rec_70_gl: ("70", "GL")
        ]

        if let (num, abbr) = codeMap[kind] {
            drawRecyclingTriangle(in: subRect(r, 0.04, 0.02, 0.92, 0.84), color: ecoGreen, lw: lw, ctx: &ctx)
            drawText(num, at: pt(r, 0.50, 0.50), size: r.height * 0.26, color: ink, weight: .black, design: .monospaced, ctx: &ctx)
            drawText(abbr, at: pt(r, 0.50, 0.89), size: r.height * 0.18, color: ecoGreen, weight: .heavy, ctx: &ctx)
            return
        }

        switch kind {
        case .safety_rec_mobius:
            drawRecyclingTriangle(in: subRect(r, 0.04, 0.08, 0.92, 0.88), color: ecoGreen, lw: lw * 1.25, ctx: &ctx)

        case .safety_rec_weee:
            // Bottom solid bar
            ctx.fill(Path(CGRect(x: r.minX + r.width * 0.22, y: r.minY + r.height * 0.84, width: r.width * 0.56, height: r.height * 0.10)), with: .color(ink))
            // Wheeled bin
            ctx.stroke(Path(roundedRect: subRect(r, 0.30, 0.24, 0.40, 0.44), cornerRadius: 2), with: .color(ink), lineWidth: max(1.8, r.width * 0.048))
            var lid = Path()
            lid.move(to: pt(r, 0.26, 0.20))
            lid.addLine(to: pt(r, 0.74, 0.20))
            ctx.stroke(lid, with: .color(ink), style: StrokeStyle(lineWidth: max(2, r.width * 0.055), lineCap: .round))
            ctx.fill(Path(ellipseIn: subRect(r, 0.34, 0.68, 0.12, 0.12)), with: .color(ink))
            ctx.fill(Path(ellipseIn: subRect(r, 0.54, 0.68, 0.12, 0.12)), with: .color(ink))
            strokeCross(in: subRect(r, 0.14, 0.10, 0.72, 0.68), color: ink, width: max(2.2, r.width * 0.058), ctx: &ctx)

        case .safety_rec_tidy_man:
            // Person on left dropping into bin on right
            ctx.fill(Path(ellipseIn: subRect(r, 0.22, 0.12, 0.18, 0.18)), with: .color(ink))
            ctx.fill(Path(roundedRect: subRect(r, 0.20, 0.32, 0.22, 0.34), cornerRadius: 5), with: .color(ink))
            var limbs = Path()
            limbs.move(to: pt(r, 0.26, 0.64))
            limbs.addLine(to: pt(r, 0.26, 0.90))
            limbs.move(to: pt(r, 0.36, 0.64))
            limbs.addLine(to: pt(r, 0.36, 0.90))
            limbs.move(to: pt(r, 0.40, 0.38))
            limbs.addLine(to: pt(r, 0.66, 0.42))
            ctx.stroke(limbs, with: .color(ink), style: StrokeStyle(lineWidth: max(2.2, r.width * 0.065), lineCap: .round))
            ctx.fill(Path(ellipseIn: subRect(r, 0.68, 0.44, 0.09, 0.09)), with: .color(ink))
            ctx.stroke(Path(CGRect(x: r.minX + r.width * 0.60, y: r.minY + r.height * 0.56, width: r.width * 0.26, height: r.height * 0.32)), with: .color(ink), lineWidth: max(1.8, r.width * 0.045))

        case .safety_rec_green_dot:
            let c = pt(r, 0.50, 0.50)
            let rad = r.width * 0.40
            let darkG = Color(red: 0.04, green: 0.42, blue: 0.20)
            let lightG = Color(red: 0.48, green: 0.78, blue: 0.24)
            var left = Path()
            left.addArc(center: c, radius: rad, startAngle: .degrees(90), endAngle: .degrees(270), clockwise: false)
            left.addLine(to: pt(r, 0.54, 0.14))
            left.closeSubpath()
            ctx.fill(left, with: .color(darkG))
            var right = Path()
            right.addArc(center: c, radius: rad, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
            right.addLine(to: pt(r, 0.46, 0.86))
            right.closeSubpath()
            ctx.fill(right, with: .color(lightG))
            // Inner wave cutout
            var swirl = Path()
            swirl.move(to: pt(r, 0.50, 0.18))
            swirl.addCurve(to: pt(r, 0.50, 0.82), control1: pt(r, 0.24, 0.34), control2: pt(r, 0.76, 0.66))
            ctx.stroke(swirl, with: .color(cardBg), style: StrokeStyle(lineWidth: max(2.5, r.width * 0.09), lineCap: .round))

        case .safety_rec_food_safe:
            // Wine glass on left
            var g = Path()
            g.move(to: pt(r, 0.20, 0.14))
            g.addLine(to: pt(r, 0.46, 0.14))
            g.addLine(to: pt(r, 0.44, 0.44))
            g.addQuadCurve(to: pt(r, 0.22, 0.44), control: pt(r, 0.33, 0.60))
            g.closeSubpath()
            ctx.fill(g, with: .color(ink))
            var stem = Path()
            stem.move(to: pt(r, 0.33, 0.54))
            stem.addLine(to: pt(r, 0.33, 0.86))
            stem.move(to: pt(r, 0.20, 0.86))
            stem.addLine(to: pt(r, 0.46, 0.86))
            ctx.stroke(stem, with: .color(ink), style: StrokeStyle(lineWidth: max(2, r.width * 0.055), lineCap: .round))
            // Fork on right
            var fork = Path()
            fork.move(to: pt(r, 0.70, 0.86))
            fork.addLine(to: pt(r, 0.70, 0.14))
            fork.move(to: pt(r, 0.60, 0.14))
            fork.addLine(to: pt(r, 0.60, 0.40))
            fork.addLine(to: pt(r, 0.80, 0.40))
            fork.addLine(to: pt(r, 0.80, 0.14))
            ctx.stroke(fork, with: .color(ink), style: StrokeStyle(lineWidth: max(2, r.width * 0.055), lineCap: .round, lineJoin: .round))

        case .safety_rec_pao_12m:
            // Open cosmetic jar
            ctx.stroke(Path(roundedRect: subRect(r, 0.20, 0.40, 0.60, 0.46), cornerRadius: r.width * 0.05), with: .color(ink), lineWidth: max(2, r.width * 0.052))
            // Tilted lid
            ctx.drawLayer { layer in
                layer.translateBy(x: r.minX + r.width * 0.42, y: r.minY + r.height * 0.24)
                layer.rotate(by: .degrees(-26))
                layer.stroke(Path(roundedRect: CGRect(x: -r.width * 0.26, y: -r.height * 0.06, width: r.width * 0.56, height: r.height * 0.12), cornerRadius: 3), with: .color(ink), lineWidth: max(2, r.width * 0.048))
            }
            drawText("12M", at: pt(r, 0.50, 0.63), size: r.height * 0.24, color: ink, weight: .black, ctx: &ctx)

        case .safety_rec_compostable:
            ctx.stroke(Path(ellipseIn: subRect(r, 0.10, 0.10, 0.80, 0.80)), with: .color(ecoGreen), lineWidth: max(2.2, r.width * 0.06))
            var stem = Path()
            stem.move(to: pt(r, 0.50, 0.78))
            stem.addLine(to: pt(r, 0.50, 0.34))
            ctx.stroke(stem, with: .color(ecoGreen), style: StrokeStyle(lineWidth: max(2.2, r.width * 0.06), lineCap: .round))
            var leafL = Path()
            leafL.move(to: pt(r, 0.50, 0.54))
            leafL.addQuadCurve(to: pt(r, 0.26, 0.32), control: pt(r, 0.26, 0.52))
            leafL.addQuadCurve(to: pt(r, 0.50, 0.54), control: pt(r, 0.46, 0.32))
            ctx.fill(leafL, with: .color(ecoGreen))
            var leafR = Path()
            leafR.move(to: pt(r, 0.50, 0.48))
            leafR.addQuadCurve(to: pt(r, 0.76, 0.26), control: pt(r, 0.74, 0.48))
            leafR.addQuadCurve(to: pt(r, 0.50, 0.48), control: pt(r, 0.54, 0.26))
            ctx.fill(leafR, with: .color(ecoGreen))

        default:
            break
        }
    }

    // MARK: - 7. Laundry: Wash & Bleach (12)

    private func drawWashtub(in r: CGRect, bars: Int = 0, ctx: inout GraphicsContext) {
        let lw = max(2.2, r.width * 0.062)
        var tub = Path()
        tub.move(to: pt(r, 0.08, 0.24))
        tub.addLine(to: pt(r, 0.22, 0.72))
        tub.addLine(to: pt(r, 0.78, 0.72))
        tub.addLine(to: pt(r, 0.92, 0.24))
        ctx.stroke(tub, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round))

        var water = Path()
        water.move(to: pt(r, 0.13, 0.36))
        water.addCurve(to: pt(r, 0.50, 0.36), control1: pt(r, 0.26, 0.28), control2: pt(r, 0.38, 0.44))
        water.addCurve(to: pt(r, 0.87, 0.36), control1: pt(r, 0.62, 0.28), control2: pt(r, 0.74, 0.44))
        ctx.stroke(water, with: .color(ink), style: StrokeStyle(lineWidth: lw * 0.85, lineCap: .round))

        if bars >= 1 {
            var b = Path()
            b.move(to: pt(r, 0.22, 0.82))
            b.addLine(to: pt(r, 0.78, 0.82))
            ctx.stroke(b, with: .color(ink), style: StrokeStyle(lineWidth: lw * 0.85, lineCap: .round))
        }
        if bars >= 2 {
            var b2 = Path()
            b2.move(to: pt(r, 0.22, 0.92))
            b2.addLine(to: pt(r, 0.78, 0.92))
            ctx.stroke(b2, with: .color(ink), style: StrokeStyle(lineWidth: lw * 0.85, lineCap: .round))
        }
    }

    private func drawLaundryWashBleach(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        let lw = max(2.2, r.width * 0.062)
        switch kind {
        case .safety_lw_normal:
            drawWashtub(in: r, ctx: &ctx)
        case .safety_lw_30:
            drawWashtub(in: r, ctx: &ctx)
            drawText("30°", at: pt(r, 0.50, 0.55), size: r.height * 0.22, color: ink, ctx: &ctx)
        case .safety_lw_40:
            drawWashtub(in: r, ctx: &ctx)
            drawText("40°", at: pt(r, 0.50, 0.55), size: r.height * 0.22, color: ink, ctx: &ctx)
        case .safety_lw_60:
            drawWashtub(in: r, ctx: &ctx)
            drawText("60°", at: pt(r, 0.50, 0.55), size: r.height * 0.22, color: ink, ctx: &ctx)
        case .safety_lw_95:
            drawWashtub(in: r, ctx: &ctx)
            drawText("95°", at: pt(r, 0.50, 0.55), size: r.height * 0.22, color: ink, ctx: &ctx)
        case .safety_lw_gentle:
            drawWashtub(in: r, bars: 1, ctx: &ctx)
        case .safety_lw_delicate:
            drawWashtub(in: r, bars: 2, ctx: &ctx)
        case .safety_lw_hand:
            drawWashtub(in: r, ctx: &ctx)
            // Hand dipping in
            var hand = Path()
            hand.move(to: pt(r, 0.58, 0.10))
            hand.addLine(to: pt(r, 0.44, 0.50))
            hand.addQuadCurve(to: pt(r, 0.58, 0.56), control: pt(r, 0.50, 0.62))
            hand.addLine(to: pt(r, 0.72, 0.16))
            ctx.stroke(hand, with: .color(ink), style: StrokeStyle(lineWidth: lw * 0.85, lineCap: .round, lineJoin: .round))
        case .safety_lw_no_wash:
            drawWashtub(in: r, ctx: &ctx)
            strokeCross(in: subRect(r, 0.10, 0.14, 0.80, 0.72), color: ink, width: lw, ctx: &ctx)

        case .safety_lb_any, .safety_lb_non_chlorine, .safety_lb_no_bleach:
            var tri = Path()
            tri.move(to: pt(r, 0.50, 0.12))
            tri.addLine(to: pt(r, 0.90, 0.84))
            tri.addLine(to: pt(r, 0.10, 0.84))
            tri.closeSubpath()
            ctx.stroke(tri, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineJoin: .round))

            if kind == .safety_lb_non_chlorine {
                var stripes = Path()
                stripes.move(to: pt(r, 0.40, 0.84))
                stripes.addLine(to: pt(r, 0.62, 0.34))
                stripes.move(to: pt(r, 0.62, 0.84))
                stripes.addLine(to: pt(r, 0.76, 0.56))
                ctx.stroke(stripes, with: .color(ink), style: StrokeStyle(lineWidth: lw * 0.85, lineCap: .round))
            } else if kind == .safety_lb_no_bleach {
                strokeCross(in: subRect(r, 0.12, 0.18, 0.76, 0.68), color: ink, width: lw, ctx: &ctx)
            }
        default:
            break
        }
    }

    // MARK: - 8. Laundry: Drying (9)

    private func drawLaundryDry(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        let lw = max(2.2, r.width * 0.062)
        let box = subRect(r, 0.12, 0.12, 0.76, 0.76)

        if kind == .safety_ld_no_wring {
            var cloth = Path()
            cloth.move(to: pt(r, 0.16, 0.50))
            cloth.addCurve(to: pt(r, 0.84, 0.50), control1: pt(r, 0.34, 0.22), control2: pt(r, 0.66, 0.78))
            cloth.move(to: pt(r, 0.16, 0.50))
            cloth.addCurve(to: pt(r, 0.84, 0.50), control1: pt(r, 0.34, 0.78), control2: pt(r, 0.66, 0.22))
            ctx.stroke(cloth, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round))
            strokeCross(in: subRect(r, 0.14, 0.18, 0.72, 0.64), color: ink, width: lw, ctx: &ctx)
            return
        }

        ctx.stroke(Path(box), with: .color(ink), lineWidth: lw)

        switch kind {
        case .safety_ld_tumble, .safety_ld_tumble_low, .safety_ld_tumble_normal, .safety_ld_no_tumble:
            ctx.stroke(Path(ellipseIn: box.insetBy(dx: box.width * 0.10, dy: box.height * 0.10)), with: .color(ink), lineWidth: lw * 0.9)
            let dotR = box.width * 0.065
            if kind == .safety_ld_tumble_low {
                ctx.fill(Path(ellipseIn: CGRect(x: box.midX - dotR, y: box.midY - dotR, width: dotR * 2, height: dotR * 2)), with: .color(ink))
            } else if kind == .safety_ld_tumble_normal {
                ctx.fill(Path(ellipseIn: CGRect(x: box.midX - dotR * 2.5, y: box.midY - dotR, width: dotR * 2, height: dotR * 2)), with: .color(ink))
                ctx.fill(Path(ellipseIn: CGRect(x: box.midX + dotR * 0.5, y: box.midY - dotR, width: dotR * 2, height: dotR * 2)), with: .color(ink))
            } else if kind == .safety_ld_no_tumble {
                strokeCross(in: subRect(r, 0.04, 0.14, 0.92, 0.72), color: ink, width: lw, ctx: &ctx)
            }

        case .safety_ld_line:
            var arc = Path()
            arc.move(to: pt(box, 0.02, 0.06))
            arc.addQuadCurve(to: pt(box, 0.98, 0.06), control: pt(box, 0.50, 0.44))
            ctx.stroke(arc, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round))

        case .safety_ld_flat:
            var bar = Path()
            bar.move(to: pt(box, 0.18, 0.50))
            bar.addLine(to: pt(box, 0.82, 0.50))
            ctx.stroke(bar, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round))

        case .safety_ld_drip:
            var lines = Path()
            for lx in [0.28, 0.50, 0.72] as [CGFloat] {
                lines.move(to: pt(box, lx, 0.18))
                lines.addLine(to: pt(box, lx, 0.82))
            }
            ctx.stroke(lines, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round))

        case .safety_ld_shade:
            var shade = Path()
            shade.move(to: pt(box, 0.0, 0.36))
            shade.addLine(to: pt(box, 0.36, 0.0))
            shade.move(to: pt(box, 0.0, 0.62))
            shade.addLine(to: pt(box, 0.62, 0.0))
            ctx.stroke(shade, with: .color(ink), style: StrokeStyle(lineWidth: lw * 0.9, lineCap: .round))

        default:
            break
        }
    }

    // MARK: - 9. Laundry: Iron & Dry Clean (10)

    private func drawIron(in r: CGRect, dots: Int, noIron: Bool, noSteam: Bool, ctx: inout GraphicsContext) {
        let lw = max(2.2, r.width * 0.062)
        var iron = Path()
        iron.move(to: pt(r, 0.12, 0.68))
        iron.addLine(to: pt(r, 0.88, 0.68))
        iron.addLine(to: pt(r, 0.88, 0.28))
        iron.addLine(to: pt(r, 0.34, 0.28))
        iron.move(to: pt(r, 0.12, 0.68))
        iron.addQuadCurve(to: pt(r, 0.88, 0.44), control: pt(r, 0.28, 0.42))
        ctx.stroke(iron, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round))

        let dotR = r.width * 0.048
        let y = r.minY + r.height * 0.56
        if dots == 1 {
            ctx.fill(Path(ellipseIn: CGRect(x: r.midX - dotR, y: y - dotR, width: dotR * 2, height: dotR * 2)), with: .color(ink))
        } else if dots == 2 {
            for dx in [-1.6, 1.6] as [CGFloat] {
                ctx.fill(Path(ellipseIn: CGRect(x: r.midX + dx * dotR - dotR, y: y - dotR, width: dotR * 2, height: dotR * 2)), with: .color(ink))
            }
        } else if dots == 3 {
            for dx in [-2.6, 0, 2.6] as [CGFloat] {
                ctx.fill(Path(ellipseIn: CGRect(x: r.midX + dx * dotR - dotR, y: y - dotR, width: dotR * 2, height: dotR * 2)), with: .color(ink))
            }
        }

        if noIron {
            strokeCross(in: subRect(r, 0.08, 0.18, 0.84, 0.64), color: ink, width: lw, ctx: &ctx)
        }
        if noSteam {
            var steam = Path()
            for sx in [0.34, 0.50, 0.66] as [CGFloat] {
                steam.move(to: pt(r, sx, 0.74))
                steam.addLine(to: pt(r, sx, 0.88))
            }
            ctx.stroke(steam, with: .color(ink), style: StrokeStyle(lineWidth: lw * 0.75, lineCap: .round))
            strokeCross(in: subRect(r, 0.24, 0.70, 0.52, 0.22), color: ink, width: lw * 0.85, ctx: &ctx)
        }
    }

    private func drawLaundryIronClean(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        let lw = max(2.2, r.width * 0.062)
        switch kind {
        case .safety_li_low:      drawIron(in: r, dots: 1, noIron: false, noSteam: false, ctx: &ctx)
        case .safety_li_med:      drawIron(in: r, dots: 2, noIron: false, noSteam: false, ctx: &ctx)
        case .safety_li_high:     drawIron(in: r, dots: 3, noIron: false, noSteam: false, ctx: &ctx)
        case .safety_li_no_iron:  drawIron(in: r, dots: 0, noIron: true, noSteam: false, ctx: &ctx)
        case .safety_li_no_steam: drawIron(in: r, dots: 0, noIron: false, noSteam: true, ctx: &ctx)

        case .safety_lc_any_a, .safety_lc_p, .safety_lc_f, .safety_lc_wet_w, .safety_lc_no_dryclean:
            ctx.stroke(Path(ellipseIn: r.insetBy(dx: r.width * 0.12, dy: r.height * 0.12)), with: .color(ink), lineWidth: lw)
            if kind == .safety_lc_no_dryclean {
                strokeCross(in: subRect(r, 0.10, 0.18, 0.80, 0.64), color: ink, width: lw, ctx: &ctx)
            } else {
                let letter: String = {
                    switch kind {
                    case .safety_lc_any_a: return "A"
                    case .safety_lc_p: return "P"
                    case .safety_lc_f: return "F"
                    case .safety_lc_wet_w: return "W"
                    default: return ""
                    }
                }()
                drawText(letter, at: pt(r, 0.50, 0.50), size: r.height * 0.42, color: ink, weight: .bold, ctx: &ctx)
            }
        default:
            break
        }
    }

    // MARK: - 10. Shipping & Electronics (15)

    private func drawShippingElectronics(_ kind: SafetySymbolKind, in r: CGRect, ctx: inout GraphicsContext) {
        let lw = max(2.2, r.width * 0.062)

        switch kind {
        case .safety_sh_fragile:
            var glass = Path()
            glass.move(to: pt(r, 0.30, 0.12))
            glass.addLine(to: pt(r, 0.70, 0.12))
            glass.addLine(to: pt(r, 0.68, 0.44))
            glass.addQuadCurve(to: pt(r, 0.32, 0.44), control: pt(r, 0.50, 0.62))
            glass.closeSubpath()
            ctx.fill(glass, with: .color(ink))
            // Crack
            var crack = Path()
            crack.move(to: pt(r, 0.52, 0.12))
            crack.addLine(to: pt(r, 0.46, 0.28))
            crack.addLine(to: pt(r, 0.56, 0.36))
            crack.addLine(to: pt(r, 0.50, 0.48))
            ctx.stroke(crack, with: .color(cardBg), style: StrokeStyle(lineWidth: lw * 0.75, lineCap: .round, lineJoin: .round))
            var stem = Path()
            stem.move(to: pt(r, 0.50, 0.52))
            stem.addLine(to: pt(r, 0.50, 0.88))
            stem.move(to: pt(r, 0.30, 0.88))
            stem.addLine(to: pt(r, 0.70, 0.88))
            ctx.stroke(stem, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round))

        case .safety_sh_this_way_up:
            var base = Path()
            base.move(to: pt(r, 0.16, 0.86))
            base.addLine(to: pt(r, 0.84, 0.86))
            ctx.stroke(base, with: .color(ink), style: StrokeStyle(lineWidth: lw * 1.1, lineCap: .round))
            for ax in [0.34, 0.66] as [CGFloat] {
                var a = Path()
                a.move(to: pt(r, ax, 0.76))
                a.addLine(to: pt(r, ax, 0.22))
                ctx.stroke(a, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round))
                var head = Path()
                head.move(to: pt(r, ax, 0.12))
                head.addLine(to: pt(r, ax - 0.12, 0.32))
                head.addLine(to: pt(r, ax + 0.12, 0.32))
                head.closeSubpath()
                ctx.fill(head, with: .color(ink))
            }

        case .safety_sh_keep_dry:
            var canopy = Path()
            canopy.addArc(center: pt(r, 0.50, 0.52), radius: r.width * 0.34, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            canopy.closeSubpath()
            ctx.fill(canopy, with: .color(ink))
            var handle = Path()
            handle.move(to: pt(r, 0.50, 0.52))
            handle.addLine(to: pt(r, 0.50, 0.82))
            handle.addArc(center: pt(r, 0.42, 0.82), radius: r.width * 0.08, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
            ctx.stroke(handle, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round))
            for (dx, dy) in [(0.24, 0.18), (0.50, 0.10), (0.76, 0.18)] as [(CGFloat, CGFloat)] {
                ctx.fill(Path(ellipseIn: subRect(r, dx - 0.04, dy - 0.04, 0.08, 0.12)), with: .color(ink))
            }

        case .safety_sh_keep_sun:
            // Sun upper-left
            ctx.fill(Path(ellipseIn: subRect(r, 0.16, 0.14, 0.24, 0.24)), with: .color(ink))
            // Roof separating sun & box
            var roof = Path()
            roof.move(to: pt(r, 0.14, 0.62))
            roof.addLine(to: pt(r, 0.52, 0.36))
            roof.addLine(to: pt(r, 0.88, 0.62))
            ctx.stroke(roof, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round))
            ctx.fill(Path(roundedRect: subRect(r, 0.38, 0.58, 0.36, 0.30), cornerRadius: 3), with: .color(ink))

        case .safety_sh_no_hooks:
            var hook = Path()
            hook.move(to: pt(r, 0.54, 0.14))
            hook.addLine(to: pt(r, 0.54, 0.58))
            hook.addArc(center: pt(r, 0.40, 0.62), radius: r.width * 0.14, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
            ctx.stroke(hook, with: .color(ink), style: StrokeStyle(lineWidth: lw * 1.15, lineCap: .round))
            strokeCross(in: subRect(r, 0.16, 0.14, 0.68, 0.72), color: Color(red: 0.86, green: 0.15, blue: 0.15), width: lw, ctx: &ctx)

        case .safety_sh_center_gravity:
            let c = pt(r, 0.50, 0.50)
            let rad = r.width * 0.34
            var q1 = Path()
            q1.move(to: c)
            q1.addArc(center: c, radius: rad, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
            q1.closeSubpath()
            ctx.fill(q1, with: .color(ink))
            var q3 = Path()
            q3.move(to: c)
            q3.addArc(center: c, radius: rad, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
            q3.closeSubpath()
            ctx.fill(q3, with: .color(ink))
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x - rad, y: c.y - rad, width: rad * 2, height: rad * 2)), with: .color(ink), lineWidth: lw * 0.9)
            var cross = Path()
            cross.move(to: pt(r, 0.50, 0.06))
            cross.addLine(to: pt(r, 0.50, 0.94))
            cross.move(to: pt(r, 0.06, 0.50))
            cross.addLine(to: pt(r, 0.94, 0.50))
            ctx.stroke(cross, with: .color(ink), style: StrokeStyle(lineWidth: lw * 0.75, lineCap: .round))

        case .safety_el_ce:
            var ce = Path()
            ce.addArc(center: pt(r, 0.34, 0.50), radius: r.width * 0.24, startAngle: .degrees(90), endAngle: .degrees(270), clockwise: false)
            ctx.stroke(ce, with: .color(ink), style: StrokeStyle(lineWidth: max(3, r.width * 0.088), lineCap: .butt))
            var e = Path()
            e.addArc(center: pt(r, 0.74, 0.50), radius: r.width * 0.24, startAngle: .degrees(90), endAngle: .degrees(270), clockwise: false)
            ctx.stroke(e, with: .color(ink), style: StrokeStyle(lineWidth: max(3, r.width * 0.088), lineCap: .butt))
            var mid = Path()
            mid.move(to: pt(r, 0.52, 0.50))
            mid.addLine(to: pt(r, 0.72, 0.50))
            ctx.stroke(mid, with: .color(ink), style: StrokeStyle(lineWidth: max(3, r.width * 0.088), lineCap: .butt))

        case .safety_el_double_insulated:
            ctx.stroke(Path(subRect(r, 0.14, 0.14, 0.72, 0.72)), with: .color(ink), lineWidth: lw)
            ctx.stroke(Path(subRect(r, 0.30, 0.30, 0.40, 0.40)), with: .color(ink), lineWidth: lw)

        case .safety_el_indoor:
            var house = Path()
            house.move(to: pt(r, 0.12, 0.46))
            house.addLine(to: pt(r, 0.50, 0.14))
            house.addLine(to: pt(r, 0.88, 0.46))
            house.move(to: pt(r, 0.22, 0.40))
            house.addLine(to: pt(r, 0.22, 0.86))
            house.addLine(to: pt(r, 0.78, 0.86))
            house.addLine(to: pt(r, 0.78, 0.40))
            ctx.stroke(house, with: .color(ink), style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round))
            var arrow = Path()
            arrow.move(to: pt(r, 0.10, 0.64))
            arrow.addLine(to: pt(r, 0.56, 0.64))
            ctx.stroke(arrow, with: .color(ink), style: StrokeStyle(lineWidth: lw * 0.9, lineCap: .round))
            var tip = Path()
            tip.move(to: pt(r, 0.64, 0.64))
            tip.addLine(to: pt(r, 0.48, 0.54))
            tip.addLine(to: pt(r, 0.48, 0.74))
            tip.closeSubpath()
            ctx.fill(tip, with: .color(ink))

        case .safety_el_dc:
            var dc = Path()
            dc.move(to: pt(r, 0.12, 0.36))
            dc.addLine(to: pt(r, 0.88, 0.36))
            for dx in [0.12, 0.42, 0.72] as [CGFloat] {
                dc.move(to: pt(r, dx, 0.64))
                dc.addLine(to: pt(r, dx + 0.16, 0.64))
            }
            ctx.stroke(dc, with: .color(ink), style: StrokeStyle(lineWidth: max(2.8, r.width * 0.085), lineCap: .round))

        case .safety_el_ac:
            var ac = Path()
            ac.move(to: pt(r, 0.12, 0.52))
            ac.addCurve(to: pt(r, 0.88, 0.52), control1: pt(r, 0.34, 0.08), control2: pt(r, 0.66, 0.96))
            ctx.stroke(ac, with: .color(ink), style: StrokeStyle(lineWidth: max(3, r.width * 0.088), lineCap: .round))

        case .safety_el_earth:
            var gnd = Path()
            gnd.move(to: pt(r, 0.50, 0.16))
            gnd.addLine(to: pt(r, 0.50, 0.54))
            gnd.move(to: pt(r, 0.16, 0.54))
            gnd.addLine(to: pt(r, 0.84, 0.54))
            gnd.move(to: pt(r, 0.28, 0.70))
            gnd.addLine(to: pt(r, 0.72, 0.70))
            gnd.move(to: pt(r, 0.40, 0.86))
            gnd.addLine(to: pt(r, 0.60, 0.86))
            ctx.stroke(gnd, with: .color(ink), style: StrokeStyle(lineWidth: max(2.5, r.width * 0.072), lineCap: .round))

        case .safety_el_standby:
            var arc = Path()
            arc.addArc(center: pt(r, 0.50, 0.54), radius: r.width * 0.34, startAngle: .degrees(-52), endAngle: .degrees(232), clockwise: false)
            ctx.stroke(arc, with: .color(ink), style: StrokeStyle(lineWidth: max(3, r.width * 0.085), lineCap: .round))
            var stem = Path()
            stem.move(to: pt(r, 0.50, 0.12))
            stem.addLine(to: pt(r, 0.50, 0.48))
            ctx.stroke(stem, with: .color(ink), style: StrokeStyle(lineWidth: max(3, r.width * 0.085), lineCap: .round))

        case .safety_el_under_3:
            let red = Color(red: 0.86, green: 0.15, blue: 0.15)
            let rimW = max(3, r.width * 0.10)
            let circle = Path(ellipseIn: r.insetBy(dx: rimW * 0.5, dy: rimW * 0.5))
            ctx.fill(circle, with: .color(.white))
            drawText("0-3", at: pt(r, 0.50, 0.50), size: r.height * 0.32, color: .black, weight: .black, ctx: &ctx)
            ctx.stroke(circle, with: .color(red), lineWidth: rimW)
            var slash = Path()
            let sr = r.width * 0.5 - rimW * 0.5
            slash.move(to: CGPoint(x: r.midX - sr * 0.707, y: r.midY - sr * 0.707))
            slash.addLine(to: CGPoint(x: r.midX + sr * 0.707, y: r.midY + sr * 0.707))
            ctx.stroke(slash, with: .color(red), style: StrokeStyle(lineWidth: rimW * 0.88))

        case .safety_el_estimated:
            drawText("℮", at: pt(r, 0.50, 0.50), size: r.height * 0.76, color: ink, weight: .black, design: .serif, ctx: &ctx)

        default:
            break
        }
    }
}
