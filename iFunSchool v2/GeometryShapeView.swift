import SwiftUI

enum GeometryShapeKind: String, CaseIterable {
    case triangle = "triangle.fill"
    case square = "square.fill"
    case rectangle = "rectangle.fill"
    case pentagon = "pentagon.fill"
    case hexagon = "hexagon.fill"
    case octagon = "octagon.fill"
    case diamond = "diamond.fill"
    case rhombus = "rhombus.fill"
    case oval = "oval.fill"
    case circle = "circle.fill"
    case capsule = "capsule.fill"
    case cube = "cube.fill"
    case cylinder = "cylinder.fill"
    case cone = "cone.fill"
    case pyramid = "pyramid.fill"

    init?(symbolName: String) {
        self.init(rawValue: symbolName)
    }
}

struct GeometryShapeView: View {
    let shape: GeometryShapeKind
    let color: Color
    let size: CGFloat

    var body: some View {
        switch shape {
        case .triangle:
            SharpTriangleShape()
                .fill(color)
                .frame(width: size * 1.04, height: size * 0.90)
        case .square:
            Rectangle()
                .fill(color)
                .frame(width: size * 0.88, height: size * 0.88)
        case .rectangle:
            Rectangle()
                .fill(color)
                .frame(width: size * 1.32, height: size * 0.82)
        case .pentagon:
            RegularPolygonShape(sides: 5, rotationDegrees: -90)
                .fill(color)
                .frame(width: size * 0.98, height: size * 0.94)
        case .hexagon:
            RegularPolygonShape(sides: 6, rotationDegrees: -90)
                .fill(color)
                .frame(width: size * 0.90, height: size * 1.00)
        case .octagon:
            RegularPolygonShape(sides: 8, rotationDegrees: -67.5)
                .fill(color)
                .frame(width: size * 0.94, height: size * 0.94)
        case .diamond:
            SharpDiamondShape()
                .fill(color)
                .frame(width: size * 0.96, height: size * 0.96)
        case .rhombus:
            SharpDiamondShape()
                .fill(color)
                .frame(width: size * 0.62, height: size * 1.00)
        case .oval:
            Ellipse()
                .fill(color)
                .frame(width: size * 1.32, height: size * 0.84)
        case .circle:
            Circle()
                .fill(color)
                .frame(width: size * 0.94, height: size * 0.94)
        case .capsule:
            Capsule()
                .fill(color)
                .frame(width: size * 1.32, height: size * 0.72)
        case .cube:
            SharpCubeView(color: color, size: size * 0.98)
        case .cylinder:
            SharpCylinderView(color: color, size: size * 0.98)
        case .cone:
            SharpConeShape()
                .fill(color)
                .frame(width: size * 0.92, height: size * 0.96)
        case .pyramid:
            SharpPyramidView(color: color, size: size * 0.98)
        }
    }
}

private struct SharpTriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        guard rect.width > 0 && rect.height > 0 else { return Path() }
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

private struct RegularPolygonShape: Shape {
    let sides: Int
    let rotationDegrees: Double

    func path(in rect: CGRect) -> Path {
        guard sides >= 3, rect.width > 0, rect.height > 0 else { return Path() }
        let rawPoints: [CGPoint] = (0..<sides).map { i in
            let angle = (rotationDegrees + Double(i) * (360.0 / Double(sides))) * .pi / 180.0
            return CGPoint(x: cos(angle), y: sin(angle))
        }
        let minX = rawPoints.map(\.x).min() ?? -1
        let maxX = rawPoints.map(\.x).max() ?? 1
        let minY = rawPoints.map(\.y).min() ?? -1
        let maxY = rawPoints.map(\.y).max() ?? 1
        let rawW = maxX - minX
        let rawH = maxY - minY
        guard rawW > 0, rawH > 0 else { return Path() }

        let scale = min(rect.width / rawW, rect.height / rawH)
        let offsetX = rect.midX - ((minX + maxX) / 2) * scale
        let offsetY = rect.midY - ((minY + maxY) / 2) * scale

        var p = Path()
        for (idx, pt) in rawPoints.enumerated() {
            let mapped = CGPoint(x: pt.x * scale + offsetX, y: pt.y * scale + offsetY)
            if idx == 0 {
                p.move(to: mapped)
            } else {
                p.addLine(to: mapped)
            }
        }
        p.closeSubpath()
        return p
    }
}

private struct SharpDiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        guard rect.width > 0 && rect.height > 0 else { return Path() }
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

private struct SharpConeShape: Shape {
    func path(in rect: CGRect) -> Path {
        guard rect.width > 0 && rect.height > 0 else { return Path() }
        let apex = CGPoint(x: rect.midX, y: rect.minY)
        let rx = rect.width * 0.5
        let ry = rect.height * 0.16
        let cy = rect.maxY - ry
        let d = cy - apex.y

        let ratio = min(0.99, ry / max(1e-4, d))
        let yt = -ry * ratio
        let xt = rx * sqrt(max(0, 1 - ratio * ratio))

        let rightTangent = CGPoint(x: rect.midX + xt, y: cy + yt)
        let leftTangent = CGPoint(x: rect.midX - xt, y: cy + yt)

        let startAngle = atan2((rightTangent.y - cy) / ry, (rightTangent.x - rect.midX) / rx)
        let endAngle = atan2((leftTangent.y - cy) / ry, (leftTangent.x - rect.midX) / rx)

        var p = Path()
        p.move(to: apex)
        p.addLine(to: rightTangent)

        let steps = 48
        let sweep = endAngle >= startAngle ? (endAngle - startAngle) : (endAngle + 2 * .pi - startAngle)
        for i in 1...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let angle = startAngle + sweep * t
            let pt = CGPoint(x: rect.midX + rx * cos(angle), y: cy + ry * sin(angle))
            p.addLine(to: pt)
        }
        p.closeSubpath()
        return p
    }
}

private struct SharpCubeView: View {
    let color: Color
    let size: CGFloat

    var body: some View {
        let r = size * 0.50
        let cx = size * 0.50
        let cy = size * 0.50
        let dx = r * cos(CGFloat.pi / 6)
        let dy = r * sin(CGFloat.pi / 6)
        let gap = max(1.2, size * 0.022)

        let top = CGPoint(x: cx, y: cy - r)
        let topRight = CGPoint(x: cx + dx, y: cy - dy)
        let bottomRight = CGPoint(x: cx + dx, y: cy + dy)
        let bottom = CGPoint(x: cx, y: cy + r)
        let bottomLeft = CGPoint(x: cx - dx, y: cy + dy)
        let topLeft = CGPoint(x: cx - dx, y: cy - dy)
        let center = CGPoint(x: cx, y: cy)

        let topOffset = CGSize(width: 0, height: -gap)
        let leftOffset = CGSize(width: -gap * cos(CGFloat.pi / 6), height: gap * sin(CGFloat.pi / 6))
        let rightOffset = CGSize(width: gap * cos(CGFloat.pi / 6), height: gap * sin(CGFloat.pi / 6))

        func polygonPath(_ pts: [CGPoint], offset: CGSize) -> Path {
            var p = Path()
            for (i, pt) in pts.enumerated() {
                let shifted = CGPoint(x: pt.x + offset.width, y: pt.y + offset.height)
                if i == 0 {
                    p.move(to: shifted)
                } else {
                    p.addLine(to: shifted)
                }
            }
            p.closeSubpath()
            return p
        }

        return ZStack {
            polygonPath([top, topRight, center, topLeft], offset: topOffset)
                .fill(color.opacity(0.68))
            polygonPath([topLeft, center, bottom, bottomLeft], offset: leftOffset)
                .fill(color)
            polygonPath([center, topRight, bottomRight, bottom], offset: rightOffset)
                .fill(color.opacity(0.84))
        }
        .frame(width: size, height: size)
    }
}

private struct SharpPyramidView: View {
    let color: Color
    let size: CGFloat

    var body: some View {
        let w = size * 0.96
        let h = size * 0.96
        let gap = max(1.2, size * 0.024)
        let apex = CGPoint(x: w * 0.5, y: 0)
        let frontBottom = CGPoint(x: w * 0.5, y: h)
        let leftBase = CGPoint(x: 0, y: h * 0.78)
        let rightBase = CGPoint(x: w, y: h * 0.78)

        let leftFace: Path = {
            var p = Path()
            p.move(to: CGPoint(x: apex.x - gap * 0.7, y: apex.y))
            p.addLine(to: CGPoint(x: frontBottom.x - gap * 0.7, y: frontBottom.y))
            p.addLine(to: leftBase)
            p.closeSubpath()
            return p
        }()

        let rightFace: Path = {
            var p = Path()
            p.move(to: CGPoint(x: apex.x + gap * 0.7, y: apex.y))
            p.addLine(to: rightBase)
            p.addLine(to: CGPoint(x: frontBottom.x + gap * 0.7, y: frontBottom.y))
            p.closeSubpath()
            return p
        }()

        return ZStack {
            leftFace.fill(color)
            rightFace.fill(color.opacity(0.76))
        }
        .frame(width: w, height: h)
    }
}

private struct SharpCylinderView: View {
    let color: Color
    let size: CGFloat

    var body: some View {
        let w = size * 0.78
        let h = size * 0.94
        let ellipseH = h * 0.28
        let ry = ellipseH * 0.5
        let gap = max(1.2, size * 0.024)

        let bodyPath: Path = {
            var p = Path()
            let topY = ry + gap
            let bottomY = h - ry
            let rx = w * 0.5
            let steps = 40

            for i in 0...steps {
                let t = CGFloat(i) / CGFloat(steps)
                let angle = CGFloat.pi - t * CGFloat.pi
                let pt = CGPoint(x: rx + rx * cos(angle), y: topY + ry * sin(angle))
                if i == 0 {
                    p.move(to: pt)
                } else {
                    p.addLine(to: pt)
                }
            }
            p.addLine(to: CGPoint(x: w, y: bottomY))
            for i in 1...steps {
                let t = CGFloat(i) / CGFloat(steps)
                let angle = t * CGFloat.pi
                let pt = CGPoint(x: rx + rx * cos(angle), y: bottomY + ry * sin(angle))
                p.addLine(to: pt)
            }
            p.closeSubpath()
            return p
        }()

        return ZStack(alignment: .top) {
            bodyPath.fill(color)
            Ellipse()
                .fill(color.opacity(0.65))
                .frame(width: w, height: ellipseH)
        }
        .frame(width: w, height: h)
    }
}
