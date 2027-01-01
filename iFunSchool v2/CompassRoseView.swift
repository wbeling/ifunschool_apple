import SwiftUI

struct CompassRoseView: View {
    let prompt: CompassPrompt
    var isCompact: Bool = false
    var isSpatial: Bool = false

    private var dialDiameter: CGFloat {
        if isSpatial { return 210 }
        #if os(tvOS)
        return 190
        #else
        return isCompact ? 124 : 156
        #endif
    }

    var body: some View {
        let size = dialDiameter
        let dialFill: Color = isSpatial ? .white.opacity(0.10) : .primary.opacity(0.05)
        let bezelColor: Color = isSpatial ? .white.opacity(0.55) : .secondary.opacity(0.55)
        let majorTickColor: Color = isSpatial ? .white.opacity(0.92) : .primary.opacity(0.85)
        let minorTickColor: Color = isSpatial ? .white.opacity(0.45) : .secondary.opacity(0.5)
        let labelColor: Color = isSpatial ? .white : .primary
        let degColor: Color = isSpatial ? .white.opacity(0.7) : .secondary

        VStack(spacing: isCompact ? 6 : 10) {
            Canvas { context, canvasSize in
                let center = CGPoint(x: canvasSize.width * 0.5, y: canvasSize.height * 0.5)
                let outerR = min(canvasSize.width, canvasSize.height) * (prompt.showDegreeLabels ? 0.39 : 0.45)

                // Dial background + outer bezel ring
                let dialRect = CGRect(x: center.x - outerR, y: center.y - outerR, width: outerR * 2, height: outerR * 2)
                context.fill(Path(ellipseIn: dialRect), with: .color(dialFill))
                context.stroke(Path(ellipseIn: dialRect), with: .color(bezelColor), lineWidth: isSpatial ? 3.0 : 2.2)

                // Subtle inner guide ring
                let innerR = outerR * 0.72
                let innerRect = CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2, height: innerR * 2)
                context.stroke(Path(ellipseIn: innerRect), with: .color(minorTickColor.opacity(0.35)), lineWidth: 1.0)

                // 16 compass tick marks (every 22.5°)
                for step in 0..<16 {
                    let deg = Double(step) * 22.5
                    let rad = (deg - 90.0) * .pi / 180.0
                    let isCardinal = (step % 4 == 0)
                    let isIntercardinal = (step % 2 == 0) && !isCardinal
                    let tickLen: CGFloat = isCardinal ? outerR * 0.16 : (isIntercardinal ? outerR * 0.11 : outerR * 0.07)

                    let p1 = CGPoint(x: center.x + CGFloat(cos(rad)) * (outerR - tickLen),
                                     y: center.y + CGFloat(sin(rad)) * (outerR - tickLen))
                    let p2 = CGPoint(x: center.x + CGFloat(cos(rad)) * outerR,
                                     y: center.y + CGFloat(sin(rad)) * outerR)
                    var tick = Path()
                    tick.move(to: p1)
                    tick.addLine(to: p2)
                    context.stroke(
                        tick,
                        with: .color(isCardinal ? majorTickColor : minorTickColor),
                        style: StrokeStyle(lineWidth: isCardinal ? (isSpatial ? 3.5 : 2.6) : (isIntercardinal ? 1.8 : 1.1), lineCap: .round)
                    )
                }

                // Cardinal labels drawn directly (no Canvas.symbols IDs)
                if prompt.showCardinalLabels {
                    let labelR = outerR * 0.67
                    let cardinals: [(String, Double, Color)] = [
                        ("N", 0, .red),
                        ("E", 90, labelColor),
                        ("S", 180, labelColor),
                        ("W", 270, labelColor)
                    ]
                    let fontSize: CGFloat = isSpatial ? 19 : (isCompact ? 12 : 15)
                    for (txt, deg, col) in cardinals {
                        let rad = (deg - 90.0) * .pi / 180.0
                        let pt = CGPoint(x: center.x + CGFloat(cos(rad)) * labelR,
                                         y: center.y + CGFloat(sin(rad)) * labelR)
                        let text = Text(txt)
                            .font(.system(size: fontSize, weight: .bold, design: .rounded))
                            .foregroundColor(col)
                        context.draw(text, at: pt, anchor: .center)
                    }
                }

                // Degree labels around outer rim
                if prompt.showDegreeLabels {
                    let degR = outerR * 1.20
                    let degLabels: [(String, Double)] = [("0°", 0), ("90°", 90), ("180°", 180), ("270°", 270)]
                    let degFont: CGFloat = isSpatial ? 13 : (isCompact ? 9 : 11)
                    for (txt, deg) in degLabels {
                        let rad = (deg - 90.0) * .pi / 180.0
                        let pt = CGPoint(x: center.x + CGFloat(cos(rad)) * degR,
                                         y: center.y + CGFloat(sin(rad)) * degR)
                        let text = Text(txt)
                            .font(.system(size: degFont, weight: .semibold, design: .rounded))
                            .foregroundColor(degColor)
                        context.draw(text, at: pt, anchor: .center)
                    }
                }

                // Optional turn-sweep arc (for CW / CCW heading turn questions)
                if let turn = prompt.turnDegrees, abs(turn) > 0.1 {
                    let startRad = (prompt.bearingDegrees - 90.0) * .pi / 180.0
                    let endRad = (prompt.bearingDegrees + turn - 90.0) * .pi / 180.0
                    let arcR = outerR * 0.48
                    var arcPath = Path()
                    arcPath.addArc(
                        center: center,
                        radius: arcR,
                        startAngle: .radians(startRad),
                        endAngle: .radians(endRad),
                        clockwise: turn < 0
                    )
                    context.stroke(
                        arcPath,
                        with: .color(.teal),
                        style: StrokeStyle(lineWidth: isSpatial ? 5.0 : 3.5, lineCap: .round, dash: [6, 4])
                    )

                    // Arrowhead at end of turn arc
                    let tip = CGPoint(x: center.x + CGFloat(cos(endRad)) * arcR,
                                      y: center.y + CGFloat(sin(endRad)) * arcR)
                    let dir = turn > 0 ? 1.0 : -1.0
                    let tangent = endRad + dir * (.pi / 2.0)
                    let headLen: CGFloat = isSpatial ? 11 : 8
                    let pA = CGPoint(x: tip.x - CGFloat(cos(tangent - 0.55)) * headLen,
                                     y: tip.y - CGFloat(sin(tangent - 0.55)) * headLen)
                    let pB = CGPoint(x: tip.x - CGFloat(cos(tangent + 0.55)) * headLen,
                                     y: tip.y - CGFloat(sin(tangent + 0.55)) * headLen)
                    var head = Path()
                    head.move(to: tip)
                    head.addLine(to: pA)
                    head.addLine(to: pB)
                    head.closeSubpath()
                    context.fill(head, with: .color(.teal))
                }

                // Two-tone magnetic needle pointing along bearingDegrees
                let rad = (prompt.bearingDegrees - 90.0) * .pi / 180.0
                let perp = rad + .pi / 2.0
                let tipLen = outerR * 0.78
                let tailLen = outerR * 0.34
                let halfBase = outerR * 0.11

                let tipPt = CGPoint(x: center.x + CGFloat(cos(rad)) * tipLen,
                                    y: center.y + CGFloat(sin(rad)) * tipLen)
                let tailPt = CGPoint(x: center.x - CGFloat(cos(rad)) * tailLen,
                                     y: center.y - CGFloat(sin(rad)) * tailLen)
                let sideL = CGPoint(x: center.x + CGFloat(cos(perp)) * halfBase,
                                    y: center.y + CGFloat(sin(perp)) * halfBase)
                let sideR = CGPoint(x: center.x - CGFloat(cos(perp)) * halfBase,
                                    y: center.y - CGFloat(sin(perp)) * halfBase)

                var front = Path()
                front.move(to: tipPt)
                front.addLine(to: sideL)
                front.addLine(to: sideR)
                front.closeSubpath()
                context.fill(front, with: .color(.red))

                var back = Path()
                back.move(to: tailPt)
                back.addLine(to: sideL)
                back.addLine(to: sideR)
                back.closeSubpath()
                context.fill(back, with: .color(isSpatial ? .white.opacity(0.65) : .secondary.opacity(0.6)))

                // Center pivot pin
                let pinR: CGFloat = isSpatial ? 6.5 : 4.5
                let pinRect = CGRect(x: center.x - pinR, y: center.y - pinR, width: pinR * 2, height: pinR * 2)
                context.fill(Path(ellipseIn: pinRect), with: .color(labelColor))
            }
            .frame(width: size, height: size)

            if let caption = prompt.caption, !caption.isEmpty {
                Text(caption)
                    .font(.system(size: isSpatial ? 24 : (isCompact ? 15 : 18), weight: .bold, design: .rounded))
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                    .multilineTextAlignment(.center)
                    .foregroundColor(labelColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Color.secondary.opacity(0.12))
                    .cornerRadius(8)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("compass_rose_view")
    }
}
