import SwiftUI

struct CoordinateGridView: View {
    let prompt: CoordinateGridPrompt
    var isCompact: Bool = false
    var isSpatial: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    private var gridDimension: CGFloat {
        if isSpatial { return 220 }
        #if os(tvOS)
        return 200
        #else
        return isCompact ? 128 : 172
        #endif
    }

    private func pointColor(for name: String) -> Color {
        switch name {
        case "orange": return Color(red: 0.96, green: 0.50, blue: 0.08)
        case "green":  return Color(red: 0.12, green: 0.66, blue: 0.34)
        case "red":    return Color(red: 0.88, green: 0.18, blue: 0.22)
        case "purple": return Color(red: 0.56, green: 0.28, blue: 0.90)
        default:       return Color(red: 0.16, green: 0.46, blue: 0.96)
        }
    }

    var body: some View {
        let dim = gridDimension
        let bgFill: Color = isSpatial ? Color.white.opacity(0.10) : (colorScheme == .dark ? Color.white.opacity(0.06) : Color.white)
        let borderColor: Color = isSpatial ? Color.white.opacity(0.28) : Color.blue.opacity(0.24)
        let minorLineColor: Color = isSpatial ? Color.white.opacity(0.16) : Color.secondary.opacity(0.22)
        let axisColor: Color = isSpatial ? Color.white.opacity(0.92) : (colorScheme == .dark ? .white.opacity(0.88) : Color(red: 0.15, green: 0.18, blue: 0.24))
        let tickColor: Color = isSpatial ? Color.white.opacity(0.76) : .secondary
        let lineColor: Color = isSpatial ? Color.cyan : Color(red: 0.18, green: 0.44, blue: 0.96)
        let mirrorColor = Color(red: 0.92, green: 0.36, blue: 0.72)

        VStack(spacing: isCompact ? 4 : 6) {
            Canvas { ctx, size in
                let pad: CGFloat = isSpatial ? 24 : (isCompact ? 16 : 20)
                let plot = CGRect(x: pad, y: pad, width: size.width - pad * 2, height: size.height - pad * 2)
                let span = CGFloat(prompt.maxCoord - prompt.minCoord)
                guard span > 0 else { return }

                let toScreen: (CGFloat, CGFloat) -> CGPoint = { gx, gy in
                    let sx = plot.minX + ((gx - CGFloat(prompt.minCoord)) / span) * plot.width
                    let sy = plot.maxY - ((gy - CGFloat(prompt.minCoord)) / span) * plot.height
                    return CGPoint(x: sx, y: sy)
                }

                // 1. Card background & border
                let card = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: isSpatial ? 18 : 14)
                ctx.fill(card, with: .color(bgFill))
                ctx.stroke(card, with: .color(borderColor), lineWidth: 1.4)

                // 2. Minor grid lines
                var gridPath = Path()
                for v in prompt.minCoord...prompt.maxCoord {
                    let gx = toScreen(CGFloat(v), CGFloat(prompt.minCoord))
                    let gxEnd = toScreen(CGFloat(v), CGFloat(prompt.maxCoord))
                    gridPath.move(to: gx)
                    gridPath.addLine(to: gxEnd)

                    let gy = toScreen(CGFloat(prompt.minCoord), CGFloat(v))
                    let gyEnd = toScreen(CGFloat(prompt.maxCoord), CGFloat(v))
                    gridPath.move(to: gy)
                    gridPath.addLine(to: gyEnd)
                }
                ctx.stroke(gridPath, with: .color(minorLineColor), lineWidth: 0.9)

                // 3. Quadrant watermarks
                if prompt.showQuadrantLabels && prompt.minCoord < 0 {
                    let wmFont = Font.system(size: isSpatial ? 18 : (isCompact ? 11 : 14), weight: .bold, design: .rounded)
                    let wmColor = isSpatial ? Color.white.opacity(0.18) : Color.secondary.opacity(0.22)
                    for (txt, gx, gy) in [("I", 2.8, 2.8), ("II", -2.8, 2.8), ("III", -2.8, -2.8), ("IV", 2.8, -2.8)] as [(String, CGFloat, CGFloat)] {
                        ctx.draw(Text(txt).font(wmFont).foregroundColor(wmColor), at: toScreen(gx, gy), anchor: .center)
                    }
                }

                // 4. Axes (x and y)
                let origin = toScreen(0, 0)
                let xStart = toScreen(CGFloat(prompt.minCoord), 0)
                let xEnd = toScreen(CGFloat(prompt.maxCoord), 0)
                let yStart = toScreen(0, CGFloat(prompt.minCoord))
                let yEnd = toScreen(0, CGFloat(prompt.maxCoord))

                var axes = Path()
                axes.move(to: xStart)
                axes.addLine(to: xEnd)
                axes.move(to: yStart)
                axes.addLine(to: yEnd)
                ctx.stroke(axes, with: .color(axisColor), style: StrokeStyle(lineWidth: isSpatial ? 2.4 : 1.9, lineCap: .round))

                // Axis arrowheads + labels
                let arr: CGFloat = isSpatial ? 6 : 4.5
                var heads = Path()
                heads.move(to: CGPoint(x: xEnd.x - arr, y: xEnd.y - arr * 0.7))
                heads.addLine(to: xEnd)
                heads.addLine(to: CGPoint(x: xEnd.x - arr, y: xEnd.y + arr * 0.7))
                heads.move(to: CGPoint(x: yEnd.x - arr * 0.7, y: yEnd.y + arr))
                heads.addLine(to: yEnd)
                heads.addLine(to: CGPoint(x: yEnd.x + arr * 0.7, y: yEnd.y + arr))
                ctx.stroke(heads, with: .color(axisColor), style: StrokeStyle(lineWidth: isSpatial ? 2.2 : 1.7, lineCap: .round, lineJoin: .round))

                let labelSize: CGFloat = isSpatial ? 13 : (isCompact ? 9 : 11)
                ctx.draw(Text("x").font(.system(size: labelSize, weight: .bold, design: .rounded)).foregroundColor(axisColor), at: CGPoint(x: xEnd.x + 8, y: xEnd.y), anchor: .center)
                ctx.draw(Text("y").font(.system(size: labelSize, weight: .bold, design: .rounded)).foregroundColor(axisColor), at: CGPoint(x: yEnd.x, y: yEnd.y - 9), anchor: .center)

                // Tick labels
                let tickValues: [Int] = prompt.minCoord == 0 ? [1, 2, 3, 4, 5] : [-4, -2, 2, 4]
                let tickFont = Font.system(size: isSpatial ? 11 : (isCompact ? 7.5 : 9), weight: .semibold, design: .monospaced)
                for tv in tickValues {
                    let tx = toScreen(CGFloat(tv), 0)
                    let ty = toScreen(0, CGFloat(tv))
                    ctx.draw(Text("\(tv)").font(tickFont).foregroundColor(tickColor), at: CGPoint(x: tx.x, y: tx.y + (isCompact ? 7 : 9)), anchor: .center)
                    ctx.draw(Text("\(tv)").font(tickFont).foregroundColor(tickColor), at: CGPoint(x: ty.x - (isCompact ? 8 : 10), y: ty.y), anchor: .center)
                }
                if prompt.minCoord == 0 {
                    ctx.draw(Text("0").font(tickFont).foregroundColor(tickColor), at: CGPoint(x: origin.x - 7, y: origin.y + 8), anchor: .center)
                }

                // 5. Optional Mirror Line
                if prompt.mirrorLine != .none {
                    var mp = Path()
                    switch prompt.mirrorLine {
                    case .xAxis:
                        mp.move(to: xStart); mp.addLine(to: xEnd)
                    case .yAxis:
                        mp.move(to: yStart); mp.addLine(to: yEnd)
                    case .diagYEqualsX:
                        mp.move(to: toScreen(CGFloat(prompt.minCoord), CGFloat(prompt.minCoord)))
                        mp.addLine(to: toScreen(CGFloat(prompt.maxCoord), CGFloat(prompt.maxCoord)))
                    case .diagYEqualsNegX:
                        mp.move(to: toScreen(CGFloat(prompt.minCoord), CGFloat(prompt.maxCoord)))
                        mp.addLine(to: toScreen(CGFloat(prompt.maxCoord), CGFloat(prompt.minCoord)))
                    case .none:
                        break
                    }
                    ctx.stroke(mp, with: .color(mirrorColor), style: StrokeStyle(lineWidth: isSpatial ? 3.2 : 2.6, lineCap: .round, dash: [6, 4]))
                }

                // 6. Optional Full Line Overlay (y = mx + b)
                if let overlay = prompt.lineOverlay {
                    var segPts: [CGPoint] = []
                    let minF = CGFloat(prompt.minCoord)
                    let maxF = CGFloat(prompt.maxCoord)
                    let mF = CGFloat(overlay.m)
                    let bF = CGFloat(overlay.b)
                    // Check intersections with left/right bounds
                    let yLeft = mF * minF + bF
                    if yLeft >= minF && yLeft <= maxF { segPts.append(toScreen(minF, yLeft)) }
                    let yRight = mF * maxF + bF
                    if yRight >= minF && yRight <= maxF { segPts.append(toScreen(maxF, yRight)) }
                    if overlay.m != 0 {
                        let xBot = (minF - bF) / mF
                        if xBot > minF && xBot < maxF { segPts.append(toScreen(xBot, minF)) }
                        let xTop = (maxF - bF) / mF
                        if xTop > minF && xTop < maxF { segPts.append(toScreen(xTop, maxF)) }
                    }
                    if segPts.count >= 2 {
                        var lp = Path()
                        lp.move(to: segPts[0])
                        lp.addLine(to: segPts[1])
                        ctx.stroke(lp, with: .color(lineColor), style: StrokeStyle(lineWidth: isSpatial ? 3.0 : 2.4, lineCap: .round))
                    }
                }

                // 7. Dashed projection guides for points
                if prompt.showGuides {
                    var gp = Path()
                    for pt in prompt.points where pt.label != "O" {
                        let sp = toScreen(CGFloat(pt.x), CGFloat(pt.y))
                        let sx = toScreen(CGFloat(pt.x), 0)
                        let sy = toScreen(0, CGFloat(pt.y))
                        gp.move(to: sp); gp.addLine(to: sx)
                        gp.move(to: sp); gp.addLine(to: sy)
                    }
                    ctx.stroke(gp, with: .color(lineColor.opacity(0.60)), style: StrokeStyle(lineWidth: 1.3, dash: [4, 3]))
                }

                // 8. Connecting segment between points[0] and points[1]
                if prompt.connectPoints && prompt.points.count >= 2 {
                    let p0 = toScreen(CGFloat(prompt.points[0].x), CGFloat(prompt.points[0].y))
                    let p1 = toScreen(CGFloat(prompt.points[1].x), CGFloat(prompt.points[1].y))
                    var seg = Path()
                    seg.move(to: p0)
                    seg.addLine(to: p1)
                    ctx.stroke(seg, with: .color(lineColor), style: StrokeStyle(lineWidth: isSpatial ? 3.0 : 2.2, lineCap: .round))
                }

                // 9. Plotted points & labels
                let dotR: CGFloat = isSpatial ? 6.5 : (isCompact ? 4.2 : 5.2)
                let ptFont = Font.system(size: isSpatial ? 14 : (isCompact ? 9.5 : 11.5), weight: .bold, design: .rounded)
                for pt in prompt.points {
                    let sp = toScreen(CGFloat(pt.x), CGFloat(pt.y))
                    let col = pointColor(for: pt.colorName)
                    let halo = Path(ellipseIn: CGRect(x: sp.x - dotR - 2, y: sp.y - dotR - 2, width: (dotR + 2) * 2, height: (dotR + 2) * 2))
                    ctx.fill(halo, with: .color(bgFill))
                    ctx.fill(Path(ellipseIn: CGRect(x: sp.x - dotR, y: sp.y - dotR, width: dotR * 2, height: dotR * 2)), with: .color(col))

                    let offX: CGFloat = pt.x >= 0 ? (dotR + 8) : -(dotR + 8)
                    let offY: CGFloat = pt.y >= 0 ? -(dotR + 6) : (dotR + 6)
                    ctx.draw(Text(pt.label).font(ptFont).foregroundColor(col), at: CGPoint(x: sp.x + offX, y: sp.y + offY), anchor: .center)
                }
            }
            .frame(width: dim, height: dim)

            if let badge = prompt.badgeText, !badge.isEmpty {
                Text(badge)
                    .font(.system(size: isSpatial ? 18 : (isCompact ? 11 : 13), weight: .bold, design: .rounded))
                    .foregroundColor(isSpatial ? .white : .blue)
                    .padding(.horizontal, isCompact ? 8 : 12)
                    .padding(.vertical, isCompact ? 2 : 4)
                    .background(Color.blue.opacity(isSpatial ? 0.30 : 0.12))
                    .cornerRadius(8)
            }
        }
    }
}
