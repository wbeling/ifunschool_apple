import SwiftUI

struct LogicGateView: View {
    let prompt: LogicGatePrompt
    var isCompact: Bool = false
    var isSpatial: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        switch prompt {
        case .singleGate(let gate, let inputs, let output, let showLabel, let isMystery):
            singleGateCanvas(gate: gate, inputs: inputs, output: output, showLabel: showLabel, isMystery: isMystery)
        case .circuit(let layout, let showLabels):
            circuitCanvas(layout: layout, showLabels: showLabels)
        case .truthTable(let title, let headers, let rows):
            truthTableCard(title: title, headers: headers, rows: rows)
        case .expressionCard(let expression):
            expressionCardView(expression: expression)
        }
    }

    // MARK: - Signal Colors

    private func wireColor(for signal: LogicSignal) -> Color {
        switch signal {
        case .high:
            return .green
        case .low:
            return isSpatial ? .white.opacity(0.45) : .secondary.opacity(0.65)
        case .unknown:
            return .orange
        case .variable:
            return isSpatial ? Color.cyan : Color.indigo
        }
    }

    private func badgeFill(for signal: LogicSignal) -> Color {
        switch signal {
        case .high:
            return Color.green.opacity(isSpatial ? 0.35 : 0.22)
        case .low:
            return isSpatial ? Color.white.opacity(0.14) : Color.secondary.opacity(0.14)
        case .unknown:
            return Color.orange.opacity(isSpatial ? 0.36 : 0.24)
        case .variable:
            return Color.indigo.opacity(isSpatial ? 0.38 : 0.16)
        }
    }

    private func badgeTextColor(for signal: LogicSignal) -> Color {
        switch signal {
        case .high:
            return isSpatial ? .white : .green
        case .low:
            return isSpatial ? .white.opacity(0.85) : .primary
        case .unknown:
            return isSpatial ? .white : .orange
        case .variable:
            return isSpatial ? .white : .indigo
        }
    }

    private var gateStrokeColor: Color {
        isSpatial ? .white.opacity(0.92) : .indigo
    }

    private var gateFillColor: Color {
        isSpatial ? Color.indigo.opacity(0.28) : Color.indigo.opacity(0.10)
    }

    private var gateLabelColor: Color {
        isSpatial ? .white : .primary
    }

    // MARK: - Single Gate Canvas (direct context.draw, zero Canvas.symbols)

    private func singleGateCanvas(
        gate: LogicGateType,
        inputs: [LogicSignal],
        output: LogicSignal,
        showLabel: Bool,
        isMystery: Bool
    ) -> some View {
        let height: CGFloat = isSpatial ? 170 : (isCompact ? 96 : 132)
        let maxW: CGFloat = isSpatial ? 420 : (isCompact ? 270 : 330)
        let lineW: CGFloat = isSpatial ? 3.2 : 2.4

        return Canvas { context, size in
            let w = size.width
            let h = size.height
            let gateW = min(w * 0.38, h * 1.15)
            let gateH = h * 0.56
            let gateRect = CGRect(
                x: (w - gateW) * 0.5,
                y: (h - gateH) * 0.5,
                width: gateW,
                height: gateH
            )

            let badgeR: CGFloat = isSpatial ? 20 : (isCompact ? 13 : 16)
            let leftBadgeX = max(badgeR + 6, gateRect.minX * 0.36)
            let rightBadgeX = min(w - badgeR - 6, w - gateRect.minX * 0.36)
            let wireRightStart = gate.hasInversionBubble && !isMystery
                ? gateRect.maxX + bubbleDiameter(for: gateRect)
                : gateRect.maxX

            // Input wires & badges
            let inputInset = gate.isUnary ? gateRect.minX : gateInputX(for: gate, in: gateRect)
            if inputs.count == 1 {
                let y = gateRect.midY
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: y), to: CGPoint(x: inputInset, y: y), color: wireColor(for: inputs[0]), lineWidth: lineW, in: &context)
                drawSignalBadge(inputs[0], center: CGPoint(x: leftBadgeX, y: y), radius: badgeR, in: &context)
            } else if inputs.count >= 2 {
                let topY = gateRect.minY + gateRect.height * 0.28
                let botY = gateRect.minY + gateRect.height * 0.72
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: topY), to: CGPoint(x: inputInset, y: topY), color: wireColor(for: inputs[0]), lineWidth: lineW, in: &context)
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: botY), to: CGPoint(x: inputInset, y: botY), color: wireColor(for: inputs[1]), lineWidth: lineW, in: &context)
                drawSignalBadge(inputs[0], center: CGPoint(x: leftBadgeX, y: topY), radius: badgeR, in: &context)
                drawSignalBadge(inputs[1], center: CGPoint(x: leftBadgeX, y: botY), radius: badgeR, in: &context)
            }

            // Output wire & badge
            drawWire(from: CGPoint(x: wireRightStart, y: gateRect.midY), to: CGPoint(x: rightBadgeX - badgeR, y: gateRect.midY), color: wireColor(for: output), lineWidth: lineW, in: &context)
            drawSignalBadge(output, center: CGPoint(x: rightBadgeX, y: gateRect.midY), radius: badgeR, in: &context)

            // Gate symbol
            drawGate(
                gate,
                in: gateRect,
                context: &context,
                strokeColor: gateStrokeColor,
                fillColor: gateFillColor,
                lineWidth: lineW,
                showLabel: showLabel,
                isMystery: isMystery
            )
        }
        .frame(maxWidth: maxW)
        .frame(height: height)
        .padding(.horizontal, 8)
    }

    // MARK: - Multi-Gate Circuit Canvas

    private func circuitCanvas(layout: LogicCircuitLayout, showLabels: Bool) -> some View {
        let isThreeGate: Bool = {
            if case .twoStageTree = layout { return true }
            return false
        }()

        let height: CGFloat = {
            if isThreeGate {
                return isSpatial ? 210 : (isCompact ? 114 : 162)
            } else {
                return isSpatial ? 185 : (isCompact ? 104 : 148)
            }
        }()
        let maxW: CGFloat = isSpatial ? 490 : (isCompact ? 320 : 380)
        let lineW: CGFloat = isSpatial ? 2.8 : 2.1

        return Canvas { context, size in
            let w = size.width
            let h = size.height
            let badgeR: CGFloat = isSpatial ? 17 : (isCompact ? 11.5 : 14)
            let midWireColor: Color = isSpatial ? .white.opacity(0.62) : .secondary.opacity(0.8)

            let col1X = w * 0.23
            let col2X = w * 0.58
            let leftBadgeX = max(badgeR + 4, w * 0.065)
            let rightBadgeX = min(w - badgeR - 4, w * 0.935)

            switch layout {
            case .unaryAfterBinary(let first, let second, let inA, let inB, let output):
                let g1W = w * 0.22
                let g1H = h * 0.48
                let g1Rect = CGRect(x: col1X, y: h * 0.5 - g1H * 0.5, width: g1W, height: g1H)
                let g2W = w * 0.16
                let g2H = h * 0.40
                let g2Rect = CGRect(x: col2X, y: h * 0.5 - g2H * 0.5, width: g2W, height: g2H)

                let in1X = gateInputX(for: first, in: g1Rect)
                let topY = g1Rect.minY + g1Rect.height * 0.28
                let botY = g1Rect.minY + g1Rect.height * 0.72
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: topY), to: CGPoint(x: in1X, y: topY), color: wireColor(for: inA), lineWidth: lineW, in: &context)
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: botY), to: CGPoint(x: in1X, y: botY), color: wireColor(for: inB), lineWidth: lineW, in: &context)
                drawSignalBadge(inA, center: CGPoint(x: leftBadgeX, y: topY), radius: badgeR, in: &context)
                drawSignalBadge(inB, center: CGPoint(x: leftBadgeX, y: botY), radius: badgeR, in: &context)

                let g1OutX = gateOutputX(for: first, in: g1Rect)
                drawWire(from: CGPoint(x: g1OutX, y: g1Rect.midY), to: CGPoint(x: g2Rect.minX, y: g2Rect.midY), color: midWireColor, lineWidth: lineW, in: &context)

                let g2OutX = gateOutputX(for: second, in: g2Rect)
                drawWire(from: CGPoint(x: g2OutX, y: g2Rect.midY), to: CGPoint(x: rightBadgeX - badgeR, y: g2Rect.midY), color: wireColor(for: output), lineWidth: lineW, in: &context)
                drawSignalBadge(output, center: CGPoint(x: rightBadgeX, y: g2Rect.midY), radius: badgeR, in: &context)

                drawGate(first, in: g1Rect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)
                drawGate(second, in: g2Rect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)

            case .binaryCascadeTop(let first, let second, let inA, let inB, let inC, let output):
                let gW = w * 0.21
                let gH = h * 0.40
                let g1Rect = CGRect(x: col1X, y: h * 0.11, width: gW, height: gH)
                let g2Rect = CGRect(x: col2X, y: h * 0.34, width: gW, height: gH)

                let in1X = gateInputX(for: first, in: g1Rect)
                let yA = g1Rect.minY + g1Rect.height * 0.28
                let yB = g1Rect.minY + g1Rect.height * 0.72
                let yC = g2Rect.minY + g2Rect.height * 0.72

                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yA), to: CGPoint(x: in1X, y: yA), color: wireColor(for: inA), lineWidth: lineW, in: &context)
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yB), to: CGPoint(x: in1X, y: yB), color: wireColor(for: inB), lineWidth: lineW, in: &context)
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yC), to: CGPoint(x: gateInputX(for: second, in: g2Rect), y: yC), color: wireColor(for: inC), lineWidth: lineW, in: &context)

                let g1OutX = gateOutputX(for: first, in: g1Rect)
                let g2TopY = g2Rect.minY + g2Rect.height * 0.28
                drawOrthogonalWire(from: CGPoint(x: g1OutX, y: g1Rect.midY), to: CGPoint(x: gateInputX(for: second, in: g2Rect), y: g2TopY), midX: (g1OutX + g2Rect.minX) * 0.52, color: midWireColor, lineWidth: lineW, in: &context)

                let g2OutX = gateOutputX(for: second, in: g2Rect)
                drawWire(from: CGPoint(x: g2OutX, y: g2Rect.midY), to: CGPoint(x: rightBadgeX - badgeR, y: g2Rect.midY), color: wireColor(for: output), lineWidth: lineW, in: &context)

                drawSignalBadge(inA, center: CGPoint(x: leftBadgeX, y: yA), radius: badgeR, in: &context)
                drawSignalBadge(inB, center: CGPoint(x: leftBadgeX, y: yB), radius: badgeR, in: &context)
                drawSignalBadge(inC, center: CGPoint(x: leftBadgeX, y: yC), radius: badgeR, in: &context)
                drawSignalBadge(output, center: CGPoint(x: rightBadgeX, y: g2Rect.midY), radius: badgeR, in: &context)

                drawGate(first, in: g1Rect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)
                drawGate(second, in: g2Rect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)

            case .binaryCascadeBottom(let first, let second, let inA, let inB, let inC, let output):
                let gW = w * 0.21
                let gH = h * 0.40
                let g1Rect = CGRect(x: col1X, y: h * 0.49, width: gW, height: gH)
                let g2Rect = CGRect(x: col2X, y: h * 0.26, width: gW, height: gH)

                let yA = g2Rect.minY + g2Rect.height * 0.28
                let yB = g1Rect.minY + g1Rect.height * 0.28
                let yC = g1Rect.minY + g1Rect.height * 0.72
                let in1X = gateInputX(for: first, in: g1Rect)

                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yA), to: CGPoint(x: gateInputX(for: second, in: g2Rect), y: yA), color: wireColor(for: inA), lineWidth: lineW, in: &context)
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yB), to: CGPoint(x: in1X, y: yB), color: wireColor(for: inB), lineWidth: lineW, in: &context)
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yC), to: CGPoint(x: in1X, y: yC), color: wireColor(for: inC), lineWidth: lineW, in: &context)

                let g1OutX = gateOutputX(for: first, in: g1Rect)
                let g2BotY = g2Rect.minY + g2Rect.height * 0.72
                drawOrthogonalWire(from: CGPoint(x: g1OutX, y: g1Rect.midY), to: CGPoint(x: gateInputX(for: second, in: g2Rect), y: g2BotY), midX: (g1OutX + g2Rect.minX) * 0.52, color: midWireColor, lineWidth: lineW, in: &context)

                let g2OutX = gateOutputX(for: second, in: g2Rect)
                drawWire(from: CGPoint(x: g2OutX, y: g2Rect.midY), to: CGPoint(x: rightBadgeX - badgeR, y: g2Rect.midY), color: wireColor(for: output), lineWidth: lineW, in: &context)

                drawSignalBadge(inA, center: CGPoint(x: leftBadgeX, y: yA), radius: badgeR, in: &context)
                drawSignalBadge(inB, center: CGPoint(x: leftBadgeX, y: yB), radius: badgeR, in: &context)
                drawSignalBadge(inC, center: CGPoint(x: leftBadgeX, y: yC), radius: badgeR, in: &context)
                drawSignalBadge(output, center: CGPoint(x: rightBadgeX, y: g2Rect.midY), radius: badgeR, in: &context)

                drawGate(first, in: g1Rect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)
                drawGate(second, in: g2Rect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)

            case .sharedTwoInputCascade(let first, let second, let useSecondFromA, let inA, let inB, let output):
                let gW = w * 0.21
                let gH = h * 0.39
                let g1Rect = CGRect(x: col1X, y: h * 0.17, width: gW, height: gH)
                let g2Rect = CGRect(x: col2X, y: h * 0.33, width: gW, height: gH)

                let yA = g1Rect.minY + g1Rect.height * 0.28
                let yB = g1Rect.minY + g1Rect.height * 0.72
                let in1X = gateInputX(for: first, in: g1Rect)
                let in2X = gateInputX(for: second, in: g2Rect)

                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yA), to: CGPoint(x: in1X, y: yA), color: wireColor(for: inA), lineWidth: lineW, in: &context)
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yB), to: CGPoint(x: in1X, y: yB), color: wireColor(for: inB), lineWidth: lineW, in: &context)

                // Stage 1 -> Stage 2 top input
                let g1OutX = gateOutputX(for: first, in: g1Rect)
                let g2TopY = g2Rect.minY + g2Rect.height * 0.28
                let g2BotY = g2Rect.minY + g2Rect.height * 0.72
                drawOrthogonalWire(from: CGPoint(x: g1OutX, y: g1Rect.midY), to: CGPoint(x: in2X, y: g2TopY), midX: (g1OutX + g2Rect.minX) * 0.50, color: midWireColor, lineWidth: lineW, in: &context)

                // Tap from A or B routed cleanly underneath stage 1 to stage 2 bottom input
                let tapX = leftBadgeX + badgeR + (in1X - (leftBadgeX + badgeR)) * (useSecondFromA ? 0.38 : 0.62)
                let tapY = useSecondFromA ? yA : yB
                let busY = h * 0.80
                let tapSignal = useSecondFromA ? inA : inB
                var tapPath = Path()
                tapPath.move(to: CGPoint(x: tapX, y: tapY))
                tapPath.addLine(to: CGPoint(x: tapX, y: busY))
                tapPath.addLine(to: CGPoint(x: in2X - w * 0.055, y: busY))
                tapPath.addLine(to: CGPoint(x: in2X - w * 0.055, y: g2BotY))
                tapPath.addLine(to: CGPoint(x: in2X, y: g2BotY))
                context.stroke(tapPath, with: .color(wireColor(for: tapSignal)), style: StrokeStyle(lineWidth: lineW, lineCap: .round, lineJoin: .round))

                // Junction dot
                let dotR = lineW * 1.45
                context.fill(Path(ellipseIn: CGRect(x: tapX - dotR, y: tapY - dotR, width: dotR * 2, height: dotR * 2)), with: .color(wireColor(for: tapSignal)))

                let g2OutX = gateOutputX(for: second, in: g2Rect)
                drawWire(from: CGPoint(x: g2OutX, y: g2Rect.midY), to: CGPoint(x: rightBadgeX - badgeR, y: g2Rect.midY), color: wireColor(for: output), lineWidth: lineW, in: &context)

                drawSignalBadge(inA, center: CGPoint(x: leftBadgeX, y: yA), radius: badgeR, in: &context)
                drawSignalBadge(inB, center: CGPoint(x: leftBadgeX, y: yB), radius: badgeR, in: &context)
                drawSignalBadge(output, center: CGPoint(x: rightBadgeX, y: g2Rect.midY), radius: badgeR, in: &context)

                drawGate(first, in: g1Rect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)
                drawGate(second, in: g2Rect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)

            case .twoStageTree(let top, let bottom, let fin, let inA, let inB, let inC, let inD, let output):
                let gW = w * 0.21
                let gH = h * 0.34
                let gTopRect = CGRect(x: col1X, y: h * 0.08, width: gW, height: gH)
                let gBotRect = CGRect(x: col1X, y: h * 0.58, width: gW, height: gH)
                let gFinRect = CGRect(x: col2X, y: h * 0.33, width: gW, height: gH)

                let yA = gTopRect.minY + gTopRect.height * 0.28
                let yB = gTopRect.minY + gTopRect.height * 0.72
                let yC = gBotRect.minY + gBotRect.height * 0.28
                let yD = gBotRect.minY + gBotRect.height * 0.72

                let topInX = gateInputX(for: top, in: gTopRect)
                let botInX = gateInputX(for: bottom, in: gBotRect)
                let finInX = gateInputX(for: fin, in: gFinRect)

                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yA), to: CGPoint(x: topInX, y: yA), color: wireColor(for: inA), lineWidth: lineW, in: &context)
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yB), to: CGPoint(x: topInX, y: yB), color: wireColor(for: inB), lineWidth: lineW, in: &context)
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yC), to: CGPoint(x: botInX, y: yC), color: wireColor(for: inC), lineWidth: lineW, in: &context)
                drawWire(from: CGPoint(x: leftBadgeX + badgeR, y: yD), to: CGPoint(x: botInX, y: yD), color: wireColor(for: inD), lineWidth: lineW, in: &context)

                let gTopOutX = gateOutputX(for: top, in: gTopRect)
                let gBotOutX = gateOutputX(for: bottom, in: gBotRect)
                let midWireX = (max(gTopOutX, gBotOutX) + gFinRect.minX) * 0.50

                drawOrthogonalWire(from: CGPoint(x: gTopOutX, y: gTopRect.midY), to: CGPoint(x: finInX, y: gFinRect.minY + gFinRect.height * 0.28), midX: midWireX, color: midWireColor, lineWidth: lineW, in: &context)
                drawOrthogonalWire(from: CGPoint(x: gBotOutX, y: gBotRect.midY), to: CGPoint(x: finInX, y: gFinRect.minY + gFinRect.height * 0.72), midX: midWireX, color: midWireColor, lineWidth: lineW, in: &context)

                let gFinOutX = gateOutputX(for: fin, in: gFinRect)
                drawWire(from: CGPoint(x: gFinOutX, y: gFinRect.midY), to: CGPoint(x: rightBadgeX - badgeR, y: gFinRect.midY), color: wireColor(for: output), lineWidth: lineW, in: &context)

                drawSignalBadge(inA, center: CGPoint(x: leftBadgeX, y: yA), radius: badgeR, in: &context)
                drawSignalBadge(inB, center: CGPoint(x: leftBadgeX, y: yB), radius: badgeR, in: &context)
                drawSignalBadge(inC, center: CGPoint(x: leftBadgeX, y: yC), radius: badgeR, in: &context)
                drawSignalBadge(inD, center: CGPoint(x: leftBadgeX, y: yD), radius: badgeR, in: &context)
                drawSignalBadge(output, center: CGPoint(x: rightBadgeX, y: gFinRect.midY), radius: badgeR, in: &context)

                drawGate(top, in: gTopRect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)
                drawGate(bottom, in: gBotRect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)
                drawGate(fin, in: gFinRect, context: &context, strokeColor: gateStrokeColor, fillColor: gateFillColor, lineWidth: lineW, showLabel: showLabels, isMystery: false)
            }
        }
        .frame(maxWidth: maxW)
        .frame(height: height)
        .padding(.horizontal, 6)
    }

    // MARK: - Gate Drawing Helpers

    private func bubbleDiameter(for rect: CGRect) -> CGFloat {
        max(7, min(14, rect.height * 0.16))
    }

    private func gateInputX(for gate: LogicGateType, in rect: CGRect) -> CGFloat {
        switch gate {
        case .or, .nor:
            return rect.minX + rect.width * 0.14
        case .xor, .xnor:
            return rect.minX + rect.width * 0.05
        default:
            return rect.minX
        }
    }

    private func gateOutputX(for gate: LogicGateType, in rect: CGRect) -> CGFloat {
        rect.maxX + (gate.hasInversionBubble ? bubbleDiameter(for: rect) : 0)
    }

    private func drawWire(from p1: CGPoint, to p2: CGPoint, color: Color, lineWidth: CGFloat, in context: inout GraphicsContext) {
        var path = Path()
        path.move(to: p1)
        path.addLine(to: p2)
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
    }

    private func drawOrthogonalWire(from p1: CGPoint, to p2: CGPoint, midX: CGFloat, color: Color, lineWidth: CGFloat, in context: inout GraphicsContext) {
        var path = Path()
        path.move(to: p1)
        path.addLine(to: CGPoint(x: midX, y: p1.y))
        path.addLine(to: CGPoint(x: midX, y: p2.y))
        path.addLine(to: p2)
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
    }

    private func drawSignalBadge(_ signal: LogicSignal, center: CGPoint, radius: CGFloat, in context: inout GraphicsContext) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        let circle = Path(ellipseIn: rect)
        context.fill(circle, with: .color(badgeFill(for: signal)))
        context.stroke(circle, with: .color(wireColor(for: signal)), lineWidth: isSpatial ? 2.2 : 1.7)

        let fontSize = radius * 1.12
        let text = Text(signal.displayText)
            .font(.system(size: fontSize, weight: .bold, design: .rounded))
            .foregroundColor(badgeTextColor(for: signal))
        context.draw(text, at: center, anchor: .center)
    }

    private func drawGate(
        _ gate: LogicGateType,
        in rect: CGRect,
        context: inout GraphicsContext,
        strokeColor: Color,
        fillColor: Color,
        lineWidth: CGFloat,
        showLabel: Bool,
        isMystery: Bool
    ) {
        let strokeStyle = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)

        if isMystery {
            let box = Path(roundedRect: rect, cornerRadius: rect.height * 0.18)
            context.fill(box, with: .color(Color.orange.opacity(isSpatial ? 0.28 : 0.16)))
            context.stroke(box, with: .color(.orange), style: strokeStyle)
            let q = Text("?")
                .font(.system(size: rect.height * 0.44, weight: .bold, design: .rounded))
                .foregroundColor(isSpatial ? .white : .orange)
            context.draw(q, at: CGPoint(x: rect.midX, y: rect.midY), anchor: .center)
            return
        }

        let bodyPath: Path
        switch gate {
        case .and, .nand:
            var p = Path()
            let r = rect.height * 0.5
            let arcCenterX = max(rect.minX + rect.width * 0.25, rect.maxX - r)
            p.move(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: arcCenterX, y: rect.minY))
            p.addArc(
                center: CGPoint(x: arcCenterX, y: rect.midY),
                radius: r,
                startAngle: .degrees(-90),
                endAngle: .degrees(90),
                clockwise: false
            )
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.closeSubpath()
            bodyPath = p

        case .or, .nor, .xor, .xnor:
            let backOffset = rect.width * ((gate == .xor || gate == .xnor) ? 0.14 : 0.0)
            let startX = rect.minX + backOffset
            var p = Path()
            p.move(to: CGPoint(x: startX, y: rect.minY))
            p.addQuadCurve(
                to: CGPoint(x: rect.maxX, y: rect.midY),
                control: CGPoint(x: startX + (rect.maxX - startX) * 0.62, y: rect.minY)
            )
            p.addQuadCurve(
                to: CGPoint(x: startX, y: rect.maxY),
                control: CGPoint(x: startX + (rect.maxX - startX) * 0.62, y: rect.maxY)
            )
            p.addQuadCurve(
                to: CGPoint(x: startX, y: rect.minY),
                control: CGPoint(x: startX + (rect.maxX - startX) * 0.26, y: rect.midY)
            )
            p.closeSubpath()
            bodyPath = p

            if gate == .xor || gate == .xnor {
                var extraArc = Path()
                extraArc.move(to: CGPoint(x: rect.minX, y: rect.minY))
                extraArc.addQuadCurve(
                    to: CGPoint(x: rect.minX, y: rect.maxY),
                    control: CGPoint(x: rect.minX + (rect.maxX - startX) * 0.26, y: rect.midY)
                )
                context.stroke(extraArc, with: .color(strokeColor), style: strokeStyle)
            }

        case .not:
            var p = Path()
            p.move(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.closeSubpath()
            bodyPath = p
        }

        context.fill(bodyPath, with: .color(fillColor))
        context.stroke(bodyPath, with: .color(strokeColor), style: strokeStyle)

        if gate.hasInversionBubble {
            let d = bubbleDiameter(for: rect)
            let bubbleRect = CGRect(x: rect.maxX, y: rect.midY - d * 0.5, width: d, height: d)
            let bubble = Path(ellipseIn: bubbleRect)
            let bubbleFill: Color = isSpatial ? Color.indigo.opacity(0.45) : (colorScheme == .dark ? Color.black.opacity(0.65) : Color.white)
            context.fill(bubble, with: .color(bubbleFill))
            context.stroke(bubble, with: .color(strokeColor), lineWidth: lineWidth * 0.9)
        }

        if showLabel {
            let fontSize = max(9, min(isSpatial ? 17 : 13, rect.height * (gate.label.count >= 4 ? 0.21 : 0.25)))
            let labelX: CGFloat = {
                if gate == .not { return rect.minX + rect.width * 0.34 }
                if gate == .xor || gate == .xnor { return rect.midX + rect.width * 0.08 }
                return rect.midX - (gate == .and || gate == .nand ? rect.width * 0.04 : 0)
            }()
            let text = Text(gate.label)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundColor(gateLabelColor)
            context.draw(text, at: CGPoint(x: labelX, y: rect.midY), anchor: .center)
        }
    }

    // MARK: - Truth Table Card

    private func truthTableCard(title: String, headers: [String], rows: [LogicTruthRow]) -> some View {
        let outHeader: String = {
            let v = NSLocalizedString("logic_table_out", comment: "Out")
            return v != "logic_table_out" ? v : "Out"
        }()
        let colCount = headers.count + 1
        let cellW: CGFloat = isSpatial ? 72 : (isCompact ? 42 : 54)
        let rowH: CGFloat = isSpatial ? 38 : (isCompact ? 21 : 28)
        let fontSize: CGFloat = isSpatial ? 20 : (isCompact ? 12 : 16)

        return VStack(spacing: isCompact ? 3 : 6) {
            Text(title)
                .font(.system(size: isSpatial ? 26 : (isCompact ? 15 : 20), weight: .bold, design: .rounded))
                .foregroundColor(title == "?" ? .orange : (isSpatial ? .white : .indigo))

            VStack(spacing: 2) {
                // Header row
                HStack(spacing: 2) {
                    ForEach(headers.indices, id: \.self) { idx in
                        Text(headers[idx])
                            .font(.system(size: fontSize - 1, weight: .bold, design: .monospaced))
                            .foregroundColor(isSpatial ? .white.opacity(0.9) : .secondary)
                            .frame(width: cellW, height: rowH)
                            .background(Color.indigo.opacity(isSpatial ? 0.30 : 0.12))
                    }
                    Text(outHeader)
                        .font(.system(size: fontSize - 1, weight: .bold, design: .rounded))
                        .foregroundColor(isSpatial ? .white : .indigo)
                        .frame(width: cellW + 8, height: rowH)
                        .background(Color.indigo.opacity(isSpatial ? 0.42 : 0.20))
                }

                // Data rows
                ForEach(rows.indices, id: \.self) { rowIdx in
                    let row = rows[rowIdx]
                    HStack(spacing: 2) {
                        ForEach(row.inputs.indices, id: \.self) { inIdx in
                            let val = row.inputs[inIdx]
                            Text(val ? "1" : "0")
                                .font(.system(size: fontSize, weight: .semibold, design: .monospaced))
                                .foregroundColor(val ? (isSpatial ? .white : .green) : (isSpatial ? .white.opacity(0.7) : .primary))
                                .frame(width: cellW, height: rowH)
                                .background(val ? Color.green.opacity(isSpatial ? 0.22 : 0.10) : Color.secondary.opacity(0.08))
                        }

                        if row.hideOutput {
                            Text("?")
                                .font(.system(size: fontSize + 1, weight: .bold, design: .rounded))
                                .foregroundColor(isSpatial ? .white : .orange)
                                .frame(width: cellW + 8, height: rowH)
                                .background(Color.orange.opacity(isSpatial ? 0.40 : 0.24))
                        } else {
                            Text(row.output ? "1" : "0")
                                .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                                .foregroundColor(row.output ? (isSpatial ? .white : .green) : (isSpatial ? .white.opacity(0.7) : .primary))
                                .frame(width: cellW + 8, height: rowH)
                                .background(row.output ? Color.green.opacity(isSpatial ? 0.30 : 0.16) : Color.secondary.opacity(0.08))
                        }
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSpatial ? Color.white.opacity(0.28) : Color.indigo.opacity(0.28), lineWidth: 1.5)
            )
            .frame(maxWidth: cellW * CGFloat(colCount) + 18)
        }
    }

    // MARK: - Boolean Algebra Expression Card

    private func expressionCardView(expression: String) -> some View {
        Text(expression)
            .font(.system(size: isSpatial ? 44 : (isCompact ? 22 : 30), weight: .bold, design: .monospaced))
            .foregroundColor(isSpatial ? .white : .primary)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.45)
            .padding(.horizontal, isCompact ? 14 : 22)
            .padding(.vertical, isCompact ? 12 : 20)
            .frame(maxWidth: isSpatial ? 520 : 380)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.indigo.opacity(isSpatial ? 0.32 : 0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.indigo.opacity(isSpatial ? 0.7 : 0.35), lineWidth: 2)
            )
            .padding(.horizontal, 8)
    }
}
