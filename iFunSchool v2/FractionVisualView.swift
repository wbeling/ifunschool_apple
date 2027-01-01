import SwiftUI

struct FractionVisualView: View {
    let prompt: FractionVisualPrompt
    var isCompact: Bool = false
    var isSpatial: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    private func fillColor(for name: String) -> Color {
        switch name {
        case "teal":   return Color(red: 0.08, green: 0.68, blue: 0.66)
        case "orange": return Color(red: 0.96, green: 0.50, blue: 0.08)
        case "purple": return Color(red: 0.56, green: 0.28, blue: 0.90)
        case "green":  return Color(red: 0.16, green: 0.70, blue: 0.34)
        default:       return Color(red: 0.18, green: 0.48, blue: 0.96)
        }
    }

    private var cardBackground: Color {
        isSpatial ? Color.white.opacity(0.10) : (colorScheme == .dark ? Color.white.opacity(0.06) : Color.white)
    }

    private var cardBorder: Color {
        isSpatial ? Color.white.opacity(0.28) : Color.blue.opacity(0.24)
    }

    private var emptySliceFill: Color {
        isSpatial ? Color.white.opacity(0.12) : (colorScheme == .dark ? Color.white.opacity(0.09) : Color.gray.opacity(0.12))
    }

    private var strokeColor: Color {
        isSpatial ? Color.white.opacity(0.86) : (colorScheme == .dark ? .white.opacity(0.82) : Color(red: 0.18, green: 0.22, blue: 0.30))
    }

    var body: some View {
        VStack(spacing: isCompact ? 6 : 10) {
            switch prompt.layout {
            case .single(let fig):
                figureView(fig, isPair: false)

            case .operation(let left, let op, let right):
                HStack(spacing: isCompact ? 8 : 14) {
                    figureView(left, isPair: true)
                    Text(op)
                        .font(.system(size: isSpatial ? 34 : (isCompact ? 24 : 30), weight: .bold, design: .rounded))
                        .foregroundColor(isSpatial ? .white : .primary)
                    figureView(right, isPair: true)
                }

            case .compare(let left, let right):
                HStack(spacing: isCompact ? 12 : 20) {
                    figureView(left, isPair: true)
                    figureView(right, isPair: true)
                }
            }

            if let caption = prompt.caption, !caption.isEmpty {
                Text(caption)
                    .font(.system(size: isSpatial ? 24 : (isCompact ? 18 : 22), weight: .bold, design: .rounded))
                    .foregroundColor(isSpatial ? .white : .primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Color.secondary.opacity(isSpatial ? 0.24 : 0.12))
                    .cornerRadius(8)
            }
        }
        .padding(.horizontal, isCompact ? 10 : 16)
        .padding(.vertical, isCompact ? 8 : 12)
        .background(cardBackground)
        .cornerRadius(isSpatial ? 18 : 14)
        .overlay(
            RoundedRectangle(cornerRadius: isSpatial ? 18 : 14)
                .stroke(cardBorder, lineWidth: 1.4)
        )
    }

    @ViewBuilder
    private func figureView(_ fig: FractionFigure, isPair: Bool) -> some View {
        let pieSize: CGFloat = {
            if isSpatial { return isPair ? 118 : 168 }
            #if os(tvOS)
            return isPair ? 132 : 176
            #else
            return isPair ? (isCompact ? 84 : 112) : (isCompact ? 108 : 146)
            #endif
        }()
        let barW: CGFloat = {
            if isSpatial { return isPair ? 148 : 280 }
            #if os(tvOS)
            return isPair ? 168 : 300
            #else
            return isPair ? (isCompact ? 108 : 138) : (isCompact ? 200 : 252)
            #endif
        }()
        let barH: CGFloat = isSpatial ? 56 : (isCompact ? 40 : 54)

        VStack(spacing: 4) {
            Canvas { ctx, size in
                let fill = fillColor(for: fig.colorName)
                let empty = emptySliceFill
                let stroke = strokeColor
                if fig.shape == .pie {
                    drawPie(ctx: ctx, size: size, shaded: fig.shaded, total: max(1, fig.total), fill: fill, empty: empty, stroke: stroke)
                } else {
                    drawBar(ctx: ctx, size: size, shaded: fig.shaded, total: max(1, fig.total), fill: fill, empty: empty, stroke: stroke)
                }
            }
            .frame(
                width: fig.shape == .pie ? pieSize : barW,
                height: fig.shape == .pie ? pieSize : barH
            )

            if let label = fig.label, !label.isEmpty {
                Text(label)
                    .font(.system(size: isSpatial ? 18 : (isCompact ? 14 : 16), weight: .semibold, design: .rounded))
                    .foregroundColor(isSpatial ? .white.opacity(0.88) : .secondary)
            }
        }
    }

    private func drawPie(
        ctx: GraphicsContext,
        size: CGSize,
        shaded: Int,
        total: Int,
        fill: Color,
        empty: Color,
        stroke: Color
    ) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radius = max(10, min(size.width, size.height) / 2 - 4)
        let circleRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)

        // Empty base disc
        ctx.fill(Path(ellipseIn: circleRect), with: .color(empty))

        // Shaded wedges clockwise from 12 o'clock
        let clampedShaded = max(0, min(shaded, total))
        let startBase = -Double.pi / 2.0
        for i in 0..<clampedShaded {
            let a0 = startBase + (2.0 * Double.pi * Double(i) / Double(total))
            let a1 = startBase + (2.0 * Double.pi * Double(i + 1) / Double(total))
            var wedge = Path()
            wedge.move(to: center)
            wedge.addArc(center: center, radius: radius, startAngle: .radians(a0), endAngle: .radians(a1), clockwise: false)
            wedge.closeSubpath()
            ctx.fill(wedge, with: .color(fill))
        }

        // Radial dividers
        for i in 0..<total {
            let angle = startBase + (2.0 * Double.pi * Double(i) / Double(total))
            var spoke = Path()
            spoke.move(to: center)
            spoke.addLine(to: CGPoint(x: center.x + CGFloat(cos(angle)) * radius, y: center.y + CGFloat(sin(angle)) * radius))
            ctx.stroke(spoke, with: .color(stroke), lineWidth: 1.5)
        }

        // Outer border
        ctx.stroke(Path(ellipseIn: circleRect), with: .color(stroke), lineWidth: 2.0)
    }

    private func drawBar(
        ctx: GraphicsContext,
        size: CGSize,
        shaded: Int,
        total: Int,
        fill: Color,
        empty: Color,
        stroke: Color
    ) {
        let rect = CGRect(x: 2, y: 2, width: size.width - 4, height: size.height - 4)
        let corner: CGFloat = 8
        let outerPath = Path(roundedRect: rect, cornerRadius: corner)
        ctx.fill(outerPath, with: .color(empty))

        let clampedShaded = max(0, min(shaded, total))
        let sliceW = rect.width / CGFloat(total)

        ctx.drawLayer { layerCtx in
            layerCtx.clip(to: outerPath)
            if clampedShaded > 0 {
                let filledRect = CGRect(x: rect.minX, y: rect.minY, width: sliceW * CGFloat(clampedShaded), height: rect.height)
                layerCtx.fill(Path(filledRect), with: .color(fill))
            }
            for i in 1..<total {
                let x = rect.minX + sliceW * CGFloat(i)
                var div = Path()
                div.move(to: CGPoint(x: x, y: rect.minY))
                div.addLine(to: CGPoint(x: x, y: rect.maxY))
                layerCtx.stroke(div, with: .color(stroke), lineWidth: 1.5)
            }
        }

        ctx.stroke(outerPath, with: .color(stroke), lineWidth: 2.0)
    }
}
