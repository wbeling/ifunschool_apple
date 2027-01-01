import SwiftUI

struct PatternCellView: View {
    let cell: PatternCell
    var size: CGFloat = 56
    var isSpatial: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    private var cellBg: Color {
        if isSpatial { return Color.white.opacity(0.14) }
        return colorScheme == .dark ? Color.white.opacity(0.10) : Color.white
    }

    private var cellBorder: Color {
        if isSpatial { return Color.white.opacity(0.32) }
        return colorScheme == .dark ? Color.white.opacity(0.22) : Color.purple.opacity(0.24)
    }

    private var innerCutoutColor: Color {
        if isSpatial { return Color(red: 0.16, green: 0.17, blue: 0.24) }
        return colorScheme == .dark ? Color(red: 0.16, green: 0.16, blue: 0.20) : Color.white
    }

    private func swiftColor(for token: PatternColorToken) -> Color {
        switch token {
        case .blue:   return Color(red: 0.18, green: 0.48, blue: 0.96)
        case .red:    return Color(red: 0.90, green: 0.22, blue: 0.24)
        case .green:  return Color(red: 0.14, green: 0.68, blue: 0.34)
        case .orange: return Color(red: 0.96, green: 0.56, blue: 0.12)
        case .purple: return Color(red: 0.58, green: 0.30, blue: 0.92)
        case .teal:   return Color(red: 0.08, green: 0.68, blue: 0.72)
        }
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: max(6, size * 0.16))
                .fill(cellBg)
            RoundedRectangle(cornerRadius: max(6, size * 0.16))
                .stroke(cellBorder, lineWidth: isSpatial ? 1.8 : 1.3)

            switch cell {
            case .shapes(let shape, let color, let count, let rot, let isOutlined, let scale, let orbit):
                shapesContent(
                    shape: shape,
                    color: swiftColor(for: color),
                    count: max(1, min(4, count)),
                    rotationQuarter: rot,
                    isOutlined: isOutlined,
                    scale: scale,
                    orbitCorner: orbit
                )
            case .miniGrid(let mask, let color):
                miniGridContent(mask: mask, color: swiftColor(for: color))
            }
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder
    private func shapesContent(
        shape: PatternShapeToken,
        color: Color,
        count: Int,
        rotationQuarter: Int,
        isOutlined: Bool,
        scale: PatternScaleToken,
        orbitCorner: Int?
    ) -> some View {
        let kind = GeometryShapeKind(rawValue: shape.rawValue) ?? .circle
        let scaleFactor: CGFloat = {
            switch scale {
            case .small: return 0.42
            case .medium: return 0.56
            case .large: return 0.68
            }
        }()
        let singleSize = size * scaleFactor
        let multiSize = size * (count == 2 ? 0.33 : 0.27)
        let angle = Double(((rotationQuarter % 4) + 4) % 4) * 90.0

        ZStack {
            Group {
                if count == 1 {
                    oneShape(kind: kind, color: color, size: singleSize, isOutlined: isOutlined)
                } else if count == 2 {
                    HStack(spacing: size * 0.08) {
                        oneShape(kind: kind, color: color, size: multiSize, isOutlined: isOutlined)
                        oneShape(kind: kind, color: color, size: multiSize, isOutlined: isOutlined)
                    }
                } else if count == 3 {
                    VStack(spacing: size * 0.06) {
                        oneShape(kind: kind, color: color, size: multiSize, isOutlined: isOutlined)
                        HStack(spacing: size * 0.10) {
                            oneShape(kind: kind, color: color, size: multiSize, isOutlined: isOutlined)
                            oneShape(kind: kind, color: color, size: multiSize, isOutlined: isOutlined)
                        }
                    }
                } else {
                    VStack(spacing: size * 0.08) {
                        HStack(spacing: size * 0.10) {
                            oneShape(kind: kind, color: color, size: multiSize, isOutlined: isOutlined)
                            oneShape(kind: kind, color: color, size: multiSize, isOutlined: isOutlined)
                        }
                        HStack(spacing: size * 0.10) {
                            oneShape(kind: kind, color: color, size: multiSize, isOutlined: isOutlined)
                            oneShape(kind: kind, color: color, size: multiSize, isOutlined: isOutlined)
                        }
                    }
                }
            }
            .rotationEffect(.degrees(angle))

            if let corner = orbitCorner {
                let norm = ((corner % 4) + 4) % 4
                let alignment: Alignment = {
                    switch norm {
                    case 0: return .topLeading
                    case 1: return .topTrailing
                    case 2: return .bottomTrailing
                    default: return .bottomLeading
                    }
                }()
                let dotSize = max(5, size * 0.17)
                Circle()
                    .fill(isSpatial ? Color.white : (colorScheme == .dark ? Color.yellow : Color.primary))
                    .frame(width: dotSize, height: dotSize)
                    .padding(size * 0.10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
            }
        }
    }

    @ViewBuilder
    private func oneShape(kind: GeometryShapeKind, color: Color, size: CGFloat, isOutlined: Bool) -> some View {
        if isOutlined {
            ZStack {
                GeometryShapeView(shape: kind, color: color, size: size)
                GeometryShapeView(shape: kind, color: innerCutoutColor, size: size * 0.56)
            }
        } else {
            GeometryShapeView(shape: kind, color: color, size: size)
        }
    }

    private func miniGridContent(mask: UInt16, color: Color) -> some View {
        let gap = max(2, size * 0.06)
        let pad = size * 0.14
        let dotSize = (size - pad * 2 - gap * 2) / 3.0
        let emptyColor: Color = isSpatial ? .white.opacity(0.16) : .secondary.opacity(0.18)

        return VStack(spacing: gap) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: gap) {
                    ForEach(0..<3, id: \.self) { col in
                        let on = MiniGridMath.isSet(mask, row: row, col: col)
                        RoundedRectangle(cornerRadius: max(2, dotSize * 0.25))
                            .fill(on ? color : emptyColor)
                            .frame(width: dotSize, height: dotSize)
                    }
                }
            }
        }
    }
}

struct PatternMatrixPromptView: View {
    let prompt: PatternMatrixPrompt
    var isCompact: Bool = false
    var isSpatial: Bool = false

    private func cellSize(for layout: PatternMatrixLayout) -> CGFloat {
        switch layout {
        case .sequence:
            if isSpatial { return 96 }
            #if os(tvOS)
            return 88
            #else
            return isCompact ? 50 : 66
            #endif
        case .grid2x2:
            if isSpatial { return 94 }
            #if os(tvOS)
            return 86
            #else
            return isCompact ? 48 : 68
            #endif
        case .grid3x3:
            if isSpatial { return 78 }
            #if os(tvOS)
            return 72
            #else
            return isCompact ? 40 : 56
            #endif
        }
    }

    private func questionTile(size: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: max(6, size * 0.16))
                .fill(Color.purple.opacity(isSpatial ? 0.34 : 0.16))
            RoundedRectangle(cornerRadius: max(6, size * 0.16))
                .stroke(Color.purple, style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
            Text("?")
                .font(.system(size: size * 0.48, weight: .bold, design: .rounded))
                .foregroundColor(isSpatial ? .white : .purple)
        }
        .frame(width: size, height: size)
    }

    var body: some View {
        let s = cellSize(for: prompt.layout)
        let gap: CGFloat = isSpatial ? 10 : (isCompact ? 4 : 7)

        switch prompt.layout {
        case .sequence(let cells):
            HStack(spacing: gap) {
                ForEach(0..<min(3, cells.count), id: \.self) { idx in
                    PatternCellView(cell: cells[idx], size: s, isSpatial: isSpatial)
                    Image(systemName: "chevron.right")
                        .font(.system(size: s * 0.22, weight: .bold))
                        .foregroundColor(.secondary.opacity(0.65))
                }
                questionTile(size: s)
            }

        case .grid2x2(let cells):
            VStack(spacing: gap) {
                HStack(spacing: gap) {
                    PatternCellView(cell: cells[0], size: s, isSpatial: isSpatial)
                    PatternCellView(cell: cells[1], size: s, isSpatial: isSpatial)
                }
                HStack(spacing: gap) {
                    PatternCellView(cell: cells[2], size: s, isSpatial: isSpatial)
                    questionTile(size: s)
                }
            }

        case .grid3x3(let cells):
            VStack(spacing: gap) {
                HStack(spacing: gap) {
                    PatternCellView(cell: cells[0], size: s, isSpatial: isSpatial)
                    PatternCellView(cell: cells[1], size: s, isSpatial: isSpatial)
                    PatternCellView(cell: cells[2], size: s, isSpatial: isSpatial)
                }
                HStack(spacing: gap) {
                    PatternCellView(cell: cells[3], size: s, isSpatial: isSpatial)
                    PatternCellView(cell: cells[4], size: s, isSpatial: isSpatial)
                    PatternCellView(cell: cells[5], size: s, isSpatial: isSpatial)
                }
                HStack(spacing: gap) {
                    PatternCellView(cell: cells[6], size: s, isSpatial: isSpatial)
                    PatternCellView(cell: cells[7], size: s, isSpatial: isSpatial)
                    questionTile(size: s)
                }
            }
        }
    }
}
