import SwiftUI

struct BalanceScalePuzzleView: View {
    let puzzle: BalanceScalePuzzle
    var isCompact: Bool = false
    var isSpatial: Bool = false

    private var scaleHeight: CGFloat {
        if isSpatial { return 155 }
        #if os(tvOS)
        return 140
        #else
        return isCompact ? 92 : 112
        #endif
    }

    private var maxScaleWidth: CGFloat {
        if isSpatial { return 300 }
        #if os(tvOS)
        return 320
        #else
        return isCompact ? 195 : 210
        #endif
    }

    var body: some View {
        let count = puzzle.clues.count
        let spacing: CGFloat = isSpatial ? 18 : (isCompact ? 8 : 10)
        let isSingleRow = count <= 2 || (count == 3 && (isSpatial || isCompact))
        let cols = (count == 3 && (isSpatial || isCompact)) ? 3 : 2
        let rows = isSingleRow ? 1 : 2
        let totalHeight = CGFloat(rows) * scaleHeight + CGFloat(rows - 1) * spacing

        GeometryReader { geo in
            let availableForCard = (geo.size.width - spacing * CGFloat(cols - 1)) / CGFloat(cols)
            let cardWidth = max(110, min(maxScaleWidth, availableForCard))

            Group {
                if isSingleRow {
                    HStack(spacing: spacing) {
                        ForEach(Array(puzzle.clues.enumerated()), id: \.offset) { _, clue in
                            SingleBalanceScaleView(clue: clue, isCompact: isCompact, isSpatial: isSpatial)
                                .frame(width: cardWidth, height: scaleHeight)
                        }
                    }
                } else {
                    VStack(spacing: spacing) {
                        HStack(spacing: spacing) {
                            ForEach(0..<min(2, count), id: \.self) { idx in
                                SingleBalanceScaleView(clue: puzzle.clues[idx], isCompact: isCompact, isSpatial: isSpatial)
                                    .frame(width: cardWidth, height: scaleHeight)
                            }
                        }
                        HStack(spacing: spacing) {
                            ForEach(2..<min(4, count), id: \.self) { idx in
                                SingleBalanceScaleView(clue: puzzle.clues[idx], isCompact: isCompact, isSpatial: isSpatial)
                                    .frame(width: cardWidth, height: scaleHeight)
                            }
                        }
                    }
                }
            }
            .frame(width: geo.size.width, height: totalHeight, alignment: .center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: totalHeight)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("balance_scale_puzzle_view")
    }
}

struct SingleBalanceScaleView: View {
    private struct PanSymbolItem: Identifiable {
        let id: String
        let token: ScaleToken
    }

    let clue: BalanceScaleClue
    var isCompact: Bool = false
    var isSpatial: Bool = false

    private var panSymbolItems: [PanSymbolItem] {
        let leftItems = clue.left.enumerated().map { PanSymbolItem(id: "L_\($0.offset)", token: $0.element) }
        let rightItems = clue.right.enumerated().map { PanSymbolItem(id: "R_\($0.offset)", token: $0.element) }
        return leftItems + rightItems
    }

    private var tiltRadians: CGFloat {
        let degrees: CGFloat
        switch clue.relation {
        case .leftHeavier: degrees = -12.5
        case .rightHeavier: degrees = 12.5
        case .balanced: degrees = 0.0
        }
        return degrees * .pi / 180.0
    }

    private var tokenPointSize: CGFloat {
        let maxOnPan = max(clue.left.count, clue.right.count)
        if isSpatial {
            return maxOnPan >= 3 ? 28 : (maxOnPan == 2 ? 34 : 42)
        }
        if isCompact {
            return maxOnPan >= 3 ? 16 : (maxOnPan == 2 ? 19 : 24)
        }
        return maxOnPan >= 3 ? 18 : (maxOnPan == 2 ? 22 : 28)
    }

    var body: some View {
        let standColor: Color = isSpatial ? .white.opacity(0.75) : .secondary.opacity(0.75)
        let beamColor: Color = isSpatial ? .white.opacity(0.92) : .primary.opacity(0.82)
        let panColor: Color = clue.relation == .balanced ? .green.opacity(0.85) : (isSpatial ? .white.opacity(0.85) : .primary.opacity(0.75))

        Canvas { context, size in
            let w = size.width
            let h = size.height
            let centerX = w * 0.5
            let baseY = h * 0.88
            let pivotY = h * 0.42
            let halfBeam = min(w * 0.36, h * 0.62)
            let cordLen = h * 0.25
            let panHalfWidth = max(20, min(w * 0.16, tokenPointSize * 1.45))

            // Base pedestal
            var basePath = Path()
            let baseRect = CGRect(
                x: centerX - halfBeam * 0.52,
                y: baseY,
                width: halfBeam * 1.04,
                height: max(5, h * 0.065)
            )
            basePath.addRoundedRect(in: baseRect, cornerSize: CGSize(width: 4, height: 4))
            context.fill(basePath, with: .color(standColor))

            // Vertical stand pillar
            var pillar = Path()
            pillar.move(to: CGPoint(x: centerX, y: baseY))
            pillar.addLine(to: CGPoint(x: centerX, y: pivotY))
            context.stroke(pillar, with: .color(standColor), style: StrokeStyle(lineWidth: isSpatial ? 6 : 4, lineCap: .round))

            // Fulcrum triangle
            var fulcrum = Path()
            let fHalf = isSpatial ? 11.0 : 7.0
            fulcrum.move(to: CGPoint(x: centerX, y: pivotY - fHalf * 0.4))
            fulcrum.addLine(to: CGPoint(x: centerX - fHalf, y: pivotY + fHalf * 1.15))
            fulcrum.addLine(to: CGPoint(x: centerX + fHalf, y: pivotY + fHalf * 1.15))
            fulcrum.closeSubpath()
            context.fill(fulcrum, with: .color(standColor))

            // Tilted beam endpoints
            let dx = cos(tiltRadians) * halfBeam
            let dy = sin(tiltRadians) * halfBeam
            let leftTip = CGPoint(x: centerX - dx, y: pivotY - dy)
            let rightTip = CGPoint(x: centerX + dx, y: pivotY + dy)

            var beam = Path()
            beam.move(to: leftTip)
            beam.addLine(to: rightTip)
            context.stroke(beam, with: .color(beamColor), style: StrokeStyle(lineWidth: isSpatial ? 7 : 4.5, lineCap: .round))

            // Pivot pin
            let pinR: CGFloat = isSpatial ? 6.5 : 4.5
            let pinRect = CGRect(x: centerX - pinR, y: pivotY - pinR, width: pinR * 2, height: pinR * 2)
            context.fill(Path(ellipseIn: pinRect), with: .color(clue.relation == .balanced ? .green : .indigo))

            // Draw both horizontal hanging pans
            drawPan(
                context: &context,
                tip: leftTip,
                cordLen: cordLen,
                panHalfWidth: panHalfWidth,
                panColor: panColor,
                tokens: clue.left,
                sidePrefix: "L"
            )
            drawPan(
                context: &context,
                tip: rightTip,
                cordLen: cordLen,
                panHalfWidth: panHalfWidth,
                panColor: panColor,
                tokens: clue.right,
                sidePrefix: "R"
            )

            // Crisp "=" badge centered directly above balanced fulcrum
            if clue.relation == .balanced, let eqSym = context.resolveSymbol(id: "EQ") {
                context.draw(eqSym, at: CGPoint(x: centerX, y: max(12, pivotY - (isSpatial ? 24 : 16))), anchor: .center)
            }
        } symbols: {
            ForEach(panSymbolItems) { entry in
                Image(systemName: entry.token.shape.symbolName)
                    .font(.system(size: tokenPointSize, weight: .semibold))
                    .foregroundColor(Self.color(for: entry.token.colorName))
                    .tag(entry.id)
            }
            Text("=")
                .font(.system(size: isSpatial ? 20 : 13, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, isSpatial ? 8 : 5)
                .padding(.vertical, 1)
                .background(Capsule().fill(Color.green))
                .tag("EQ")
        }
        .padding(.horizontal, isSpatial ? 8 : 4)
        .padding(.vertical, isSpatial ? 6 : 2)
        .background(
            RoundedRectangle(cornerRadius: isSpatial ? 18 : 12)
                .fill(Color.primary.opacity(isSpatial ? 0.08 : 0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: isSpatial ? 18 : 12)
                        .stroke(clue.relation == .balanced ? Color.green.opacity(0.35) : Color.primary.opacity(0.08), lineWidth: 1)
                )
        )
    }

    private func drawPan(
        context: inout GraphicsContext,
        tip: CGPoint,
        cordLen: CGFloat,
        panHalfWidth: CGFloat,
        panColor: Color,
        tokens: [ScaleToken],
        sidePrefix: String
    ) {
        let panY = tip.y + cordLen
        let leftEdge = CGPoint(x: tip.x - panHalfWidth, y: panY)
        let rightEdge = CGPoint(x: tip.x + panHalfWidth, y: panY)

        // Two angled cords holding the horizontal pan
        var cords = Path()
        cords.move(to: tip)
        cords.addLine(to: leftEdge)
        cords.move(to: tip)
        cords.addLine(to: rightEdge)
        context.stroke(cords, with: .color(panColor.opacity(0.55)), style: StrokeStyle(lineWidth: isSpatial ? 2.2 : 1.4))

        // Curved horizontal dish
        var dish = Path()
        dish.move(to: leftEdge)
        dish.addQuadCurve(
            to: rightEdge,
            control: CGPoint(x: tip.x, y: panY + (isSpatial ? 11 : 7))
        )
        context.stroke(dish, with: .color(panColor), style: StrokeStyle(lineWidth: isSpatial ? 4.5 : 3.0, lineCap: .round))

        // Position tokens neatly resting right on the pan
        let count = tokens.count
        guard count > 0 else { return }
        let spacing = min(tokenPointSize * 1.08, (panHalfWidth * 1.85) / CGFloat(max(1, count)))
        let totalSpan = spacing * CGFloat(count - 1)
        let startX = tip.x - totalSpan * 0.5
        let restingY = panY - tokenPointSize * 0.42

        for idx in 0..<count {
            let tag = "\(sidePrefix)_\(idx)"
            if let resolved = context.resolveSymbol(id: tag) {
                context.draw(resolved, at: CGPoint(x: startX + CGFloat(idx) * spacing, y: restingY), anchor: .center)
            }
        }
    }

    static func color(for name: String) -> Color {
        switch name.uppercased() {
        case "RED": return .red
        case "BLUE": return .blue
        case "GREEN": return .green
        case "YELLOW": return .yellow
        case "PURPLE": return .purple
        case "ORANGE": return .orange
        case "INDIGO": return .indigo
        case "TEAL": return .teal
        case "PINK": return .pink
        case "CYAN": return .cyan
        case "BROWN": return .brown
        case "PRIMARY": return .primary
        default: return .blue
        }
    }
}
