#!/usr/bin/env swift
import Foundation
import AppKit
import CoreGraphics

enum SignShape {
    case octagonStop
    case yieldTriangle
    case warningTriangle
    case redCircleFill
    case redRingWhiteFill
    case greyRingEnd
    case blueCircle
    case blueSquare
    case yellowDiamond
    case yellowDiamondEnd
    case whiteRectZone
    case stAndrewsCross
}

struct SignSpec {
    let key: String
    let shape: SignShape
    let drawContent: (CGContext, CGRect) -> Void
}

let signRed = NSColor(calibratedRed: 0.84, green: 0.11, blue: 0.14, alpha: 1.0)
let signBlue = NSColor(calibratedRed: 0.05, green: 0.33, blue: 0.68, alpha: 1.0)
let signGreen = NSColor(calibratedRed: 0.05, green: 0.45, blue: 0.25, alpha: 1.0)
let signYellow = NSColor(calibratedRed: 0.98, green: 0.78, blue: 0.05, alpha: 1.0)
let signOrange = NSColor(calibratedRed: 0.96, green: 0.48, blue: 0.04, alpha: 1.0)
let signInk = NSColor(calibratedRed: 0.09, green: 0.10, blue: 0.12, alpha: 1.0)
let signGrey = NSColor(calibratedWhite: 0.42, alpha: 1.0)

func drawText(_ text: String, in rect: CGRect, font: NSFont, color: NSColor) {
    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
    let attr = NSAttributedString(string: text, attributes: attrs)
    let sz = attr.size()
    attr.draw(at: NSPoint(x: rect.midX - sz.width / 2.0, y: rect.midY - sz.height / 2.0))
}

func drawSymbol(_ name: String, in rect: CGRect, color: NSColor, weight: NSFont.Weight = .bold) {
    let pointSize = min(rect.width, rect.height) * 0.78
    let cfg = NSImage.SymbolConfiguration(pointSize: pointSize, weight: weight)
    guard let base = NSImage(systemSymbolName: name, accessibilityDescription: nil)?.withSymbolConfiguration(cfg) else {
        fatalError("Missing SF Symbol on macOS: \(name)")
    }
    let img = NSImage(size: base.size)
    img.lockFocus()
    color.set()
    let bRect = NSRect(origin: .zero, size: base.size)
    base.draw(in: bRect)
    bRect.fill(using: .sourceAtop)
    img.unlockFocus()

    let aspect = base.size.width / max(1, base.size.height)
    var drawW = rect.width
    var drawH = drawW / aspect
    if drawH > rect.height {
        drawH = rect.height
        drawW = drawH * aspect
    }
    let dst = NSRect(x: rect.midX - drawW / 2, y: rect.midY - drawH / 2, width: drawW, height: drawH)
    img.draw(in: dst)
}

func drawRedSlash(ctx: CGContext, center: CGPoint, radius: CGFloat, lineWidth: CGFloat, flip: Bool = false) {
    ctx.saveGState()
    ctx.setStrokeColor(signRed.cgColor)
    ctx.setLineWidth(lineWidth)
    ctx.setLineCap(.butt)
    let dx = cos(CGFloat.pi / 4.0) * radius
    let dy = sin(CGFloat.pi / 4.0) * radius
    if flip {
        ctx.move(to: CGPoint(x: center.x - dx, y: center.y - dy))
        ctx.addLine(to: CGPoint(x: center.x + dx, y: center.y + dy))
    } else {
        ctx.move(to: CGPoint(x: center.x - dx, y: center.y + dy))
        ctx.addLine(to: CGPoint(x: center.x + dx, y: center.y - dy))
    }
    ctx.strokePath()
    ctx.restoreGState()
}

func drawDiagonalEndBars(ctx: CGContext, center: CGPoint, radius: CGFloat, w: CGFloat) {
    ctx.saveGState()
    ctx.addArc(center: center, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.clip()
    ctx.setStrokeColor(signInk.cgColor)
    ctx.setLineWidth(w * 0.025)
    for offset in stride(from: -w * 0.09, through: w * 0.09, by: w * 0.045) {
        ctx.move(to: CGPoint(x: center.x - radius + offset, y: center.y - radius))
        ctx.addLine(to: CGPoint(x: center.x + radius + offset, y: center.y + radius))
    }
    ctx.strokePath()
    ctx.restoreGState()
}

func drawArrow(ctx: CGContext, from: CGPoint, to: CGPoint, width: CGFloat, headLen: CGFloat, headWidth: CGFloat, color: NSColor) {
    let angle = atan2(to.y - from.y, to.x - from.x)
    let shaftEnd = CGPoint(x: to.x - cos(angle) * (headLen * 0.7), y: to.y - sin(angle) * (headLen * 0.7))
    ctx.setStrokeColor(color.cgColor)
    ctx.setLineWidth(width)
    ctx.setLineCap(.butt)
    ctx.move(to: from)
    ctx.addLine(to: shaftEnd)
    ctx.strokePath()

    let p1 = CGPoint(
        x: to.x - cos(angle) * headLen + sin(angle) * headWidth / 2,
        y: to.y - sin(angle) * headLen - cos(angle) * headWidth / 2
    )
    let p2 = CGPoint(
        x: to.x - cos(angle) * headLen - sin(angle) * headWidth / 2,
        y: to.y - sin(angle) * headLen + cos(angle) * headWidth / 2
    )
    ctx.setFillColor(color.cgColor)
    ctx.move(to: to)
    ctx.addLine(to: p1)
    ctx.addLine(to: p2)
    ctx.closePath()
    ctx.fillPath()
}

func drawRoundedTriangle(ctx: CGContext, p1: CGPoint, p2: CGPoint, p3: CGPoint, cornerRadius: CGFloat) -> CGPath {
    let path = CGMutablePath()
    path.move(to: CGPoint(x: (p1.x + p2.x) / 2, y: (p1.y + p2.y) / 2))
    path.addArc(tangent1End: p2, tangent2End: p3, radius: cornerRadius)
    path.addArc(tangent1End: p3, tangent2End: p1, radius: cornerRadius)
    path.addArc(tangent1End: p1, tangent2End: p2, radius: cornerRadius)
    path.closeSubpath()
    return path
}

func allSignSpecs() -> [SignSpec] {
    var s: [SignSpec] = []

    // MARK: Beginner (16)
    s.append(SignSpec(key: "sign_stop", shape: .octagonStop) { _, r in
        drawText("STOP", in: r, font: .systemFont(ofSize: r.height * 0.34, weight: .black), color: .white)
    })
    s.append(SignSpec(key: "sign_yield", shape: .yieldTriangle) { _, _ in })
    s.append(SignSpec(key: "sign_no_entry", shape: .redCircleFill) { ctx, r in
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fill(CGRect(x: r.midX - r.width * 0.42, y: r.midY - r.height * 0.11, width: r.width * 0.84, height: r.height * 0.22))
    })
    s.append(SignSpec(key: "sign_road_closed", shape: .redRingWhiteFill) { _, _ in })
    s.append(SignSpec(key: "sign_speed_30", shape: .redRingWhiteFill) { _, r in
        drawText("30", in: r, font: .systemFont(ofSize: r.height * 0.62, weight: .heavy), color: signInk)
    })
    s.append(SignSpec(key: "sign_speed_50", shape: .redRingWhiteFill) { _, r in
        drawText("50", in: r, font: .systemFont(ofSize: r.height * 0.62, weight: .heavy), color: signInk)
    })
    s.append(SignSpec(key: "sign_parking", shape: .blueSquare) { _, r in
        drawText("P", in: r, font: .systemFont(ofSize: r.height * 0.72, weight: .black), color: .white)
    })
    s.append(SignSpec(key: "sign_pedestrian_crossing", shape: .blueSquare) { ctx, r in
        let top = CGPoint(x: r.midX, y: r.maxY - r.height * 0.08)
        let left = CGPoint(x: r.minX + r.width * 0.08, y: r.minY + r.height * 0.10)
        let right = CGPoint(x: r.maxX - r.width * 0.08, y: r.minY + r.height * 0.10)
        let tri = drawRoundedTriangle(ctx: ctx, p1: top, p2: left, p3: right, cornerRadius: r.width * 0.04)
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.addPath(tri)
        ctx.fillPath()
        drawSymbol("figure.walk", in: CGRect(x: r.midX - r.width * 0.16, y: r.minY + r.height * 0.24, width: r.width * 0.32, height: r.height * 0.38), color: signInk)
        ctx.setFillColor(signInk.cgColor)
        for i in -2...2 {
            ctx.fill(CGRect(x: r.midX + CGFloat(i) * r.width * 0.11 - r.width * 0.03, y: r.minY + r.height * 0.13, width: r.width * 0.06, height: r.height * 0.08))
        }
    })
    s.append(SignSpec(key: "sign_one_way", shape: .blueSquare) { ctx, r in
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX, y: r.minY + r.height * 0.14), to: CGPoint(x: r.midX, y: r.maxY - r.height * 0.12), width: r.width * 0.16, headLen: r.height * 0.28, headWidth: r.width * 0.42, color: .white)
    })
    s.append(SignSpec(key: "sign_mandatory_straight", shape: .blueCircle) { ctx, r in
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX, y: r.minY + r.height * 0.10), to: CGPoint(x: r.midX, y: r.maxY - r.height * 0.10), width: r.width * 0.16, headLen: r.height * 0.28, headWidth: r.width * 0.42, color: .white)
    })
    s.append(SignSpec(key: "sign_mandatory_right", shape: .blueCircle) { ctx, r in
        drawArrow(ctx: ctx, from: CGPoint(x: r.minX + r.width * 0.10, y: r.midY), to: CGPoint(x: r.maxX - r.width * 0.10, y: r.midY), width: r.width * 0.16, headLen: r.width * 0.28, headWidth: r.height * 0.42, color: .white)
    })
    s.append(SignSpec(key: "sign_mandatory_left", shape: .blueCircle) { ctx, r in
        drawArrow(ctx: ctx, from: CGPoint(x: r.maxX - r.width * 0.10, y: r.midY), to: CGPoint(x: r.minX + r.width * 0.10, y: r.midY), width: r.width * 0.16, headLen: r.width * 0.28, headWidth: r.height * 0.42, color: .white)
    })
    s.append(SignSpec(key: "sign_general_danger", shape: .warningTriangle) { _, r in
        drawText("!", in: CGRect(x: r.minX, y: r.minY - r.height * 0.04, width: r.width, height: r.height), font: .systemFont(ofSize: r.height * 0.62, weight: .black), color: signInk)
    })
    s.append(SignSpec(key: "sign_no_pedestrians", shape: .redRingWhiteFill) { ctx, r in
        drawSymbol("figure.walk", in: r.insetBy(dx: r.width * 0.20, dy: r.height * 0.18), color: signInk)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.10)
    })
    s.append(SignSpec(key: "sign_no_bicycles", shape: .redRingWhiteFill) { ctx, r in
        drawSymbol("bicycle", in: r.insetBy(dx: r.width * 0.14, dy: r.height * 0.22), color: signInk)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.10)
    })
    s.append(SignSpec(key: "sign_no_trucks", shape: .redRingWhiteFill) { ctx, r in
        drawSymbol("truck.box.fill", in: r.insetBy(dx: r.width * 0.16, dy: r.height * 0.22), color: signInk)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.10)
    })

    // MARK: Easy (16) - Warning Triangles
    s.append(SignSpec(key: "sign_warn_curve_right", shape: .warningTriangle) { ctx, r in
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.11)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY + r.height * 0.14))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.12, y: r.midY - r.height * 0.04))
        ctx.addQuadCurve(to: CGPoint(x: r.midX + r.width * 0.16, y: r.midY + r.height * 0.12), control: CGPoint(x: r.midX - r.width * 0.05, y: r.midY + r.height * 0.12))
        ctx.strokePath()
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX + r.width * 0.05, y: r.midY + r.height * 0.12), to: CGPoint(x: r.midX + r.width * 0.26, y: r.midY + r.height * 0.12), width: r.width * 0.10, headLen: r.width * 0.16, headWidth: r.width * 0.24, color: signInk)
    })
    s.append(SignSpec(key: "sign_warn_curve_left", shape: .warningTriangle) { ctx, r in
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.11)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: r.midX + r.width * 0.12, y: r.minY + r.height * 0.14))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.12, y: r.midY - r.height * 0.04))
        ctx.addQuadCurve(to: CGPoint(x: r.midX - r.width * 0.16, y: r.midY + r.height * 0.12), control: CGPoint(x: r.midX + r.width * 0.05, y: r.midY + r.height * 0.12))
        ctx.strokePath()
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX - r.width * 0.05, y: r.midY + r.height * 0.12), to: CGPoint(x: r.midX - r.width * 0.26, y: r.midY + r.height * 0.12), width: r.width * 0.10, headLen: r.width * 0.16, headWidth: r.width * 0.24, color: signInk)
    })
    s.append(SignSpec(key: "sign_warn_double_curve", shape: .warningTriangle) { ctx, r in
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.10)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.08, y: r.minY + r.height * 0.14))
        ctx.addCurve(to: CGPoint(x: r.midX + r.width * 0.06, y: r.midY + r.height * 0.18), control1: CGPoint(x: r.midX + r.width * 0.18, y: r.midY - r.height * 0.08), control2: CGPoint(x: r.midX - r.width * 0.22, y: r.midY + r.height * 0.05))
        ctx.strokePath()
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX + r.width * 0.04, y: r.midY + r.height * 0.12), to: CGPoint(x: r.midX + r.width * 0.09, y: r.midY + r.height * 0.30), width: r.width * 0.09, headLen: r.width * 0.14, headWidth: r.width * 0.22, color: signInk)
    })
    s.append(SignSpec(key: "sign_warn_slippery", shape: .warningTriangle) { ctx, r in
        drawSymbol("car.fill", in: CGRect(x: r.midX - r.width * 0.18, y: r.midY - r.height * 0.06, width: r.width * 0.36, height: r.height * 0.30), color: signInk)
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.055)
        ctx.setLineCap(.round)
        for dx in [-r.width * 0.11, r.width * 0.11] {
            ctx.move(to: CGPoint(x: r.midX + dx, y: r.midY - r.height * 0.08))
            ctx.addQuadCurve(to: CGPoint(x: r.midX + dx - r.width * 0.06, y: r.minY + r.height * 0.12), control: CGPoint(x: r.midX + dx + r.width * 0.12, y: r.midY - r.height * 0.22))
        }
        ctx.strokePath()
    })
    s.append(SignSpec(key: "sign_warn_children", shape: .warningTriangle) { _, r in
        drawSymbol("figure.2", in: CGRect(x: r.midX - r.width * 0.22, y: r.minY + r.height * 0.12, width: r.width * 0.44, height: r.height * 0.46), color: signInk)
    })
    s.append(SignSpec(key: "sign_warn_roadworks", shape: .warningTriangle) { ctx, r in
        drawSymbol("figure.walk", in: CGRect(x: r.midX - r.width * 0.20, y: r.minY + r.height * 0.14, width: r.width * 0.28, height: r.height * 0.44), color: signInk)
        ctx.setFillColor(signInk.cgColor)
        // Gravel mound at bottom right
        ctx.move(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.12))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.13, y: r.minY + r.height * 0.28))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.26, y: r.minY + r.height * 0.12))
        ctx.closePath()
        ctx.fillPath()
    })
    s.append(SignSpec(key: "sign_warn_traffic_lights", shape: .warningTriangle) { ctx, r in
        let box = CGRect(x: r.midX - r.width * 0.09, y: r.minY + r.height * 0.12, width: r.width * 0.18, height: r.height * 0.46)
        ctx.setFillColor(signInk.cgColor)
        ctx.fill(box)
        let lights: [(CGFloat, NSColor)] = [
            (box.maxY - box.height * 0.20, signRed),
            (box.midY, signYellow),
            (box.minY + box.height * 0.20, signGreen)
        ]
        for (ly, col) in lights {
            ctx.setFillColor(col.cgColor)
            ctx.addArc(center: CGPoint(x: box.midX, y: ly), radius: box.width * 0.30, startAngle: 0, endAngle: .pi * 2, clockwise: false)
            ctx.fillPath()
        }
    })
    s.append(SignSpec(key: "sign_warn_deer", shape: .warningTriangle) { _, r in
        drawSymbol("hare.fill", in: CGRect(x: r.midX - r.width * 0.20, y: r.minY + r.height * 0.12, width: r.width * 0.40, height: r.height * 0.42), color: signInk)
    })
    s.append(SignSpec(key: "sign_warn_cattle", shape: .warningTriangle) { ctx, r in
        // Simple clean cow silhouette
        ctx.setFillColor(signInk.cgColor)
        let bx = r.midX - r.width * 0.14
        let by = r.minY + r.height * 0.20
        ctx.fill(CGRect(x: bx, y: by, width: r.width * 0.24, height: r.height * 0.14))
        ctx.fill(CGRect(x: bx - r.width * 0.08, y: by + r.height * 0.06, width: r.width * 0.10, height: r.height * 0.10)) // head
        ctx.fill(CGRect(x: bx + r.width * 0.01, y: by - r.height * 0.08, width: r.width * 0.04, height: r.height * 0.10))
        ctx.fill(CGRect(x: bx + r.width * 0.19, y: by - r.height * 0.08, width: r.width * 0.04, height: r.height * 0.10))
    })
    s.append(SignSpec(key: "sign_warn_narrow", shape: .warningTriangle) { ctx, r in
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.075)
        ctx.setLineCap(.round)
        for sign: CGFloat in [-1, 1] {
            ctx.move(to: CGPoint(x: r.midX + sign * r.width * 0.20, y: r.minY + r.height * 0.12))
            ctx.addLine(to: CGPoint(x: r.midX + sign * r.width * 0.20, y: r.minY + r.height * 0.26))
            ctx.addLine(to: CGPoint(x: r.midX + sign * r.width * 0.09, y: r.minY + r.height * 0.42))
            ctx.addLine(to: CGPoint(x: r.midX + sign * r.width * 0.09, y: r.minY + r.height * 0.56))
        }
        ctx.strokePath()
    })
    s.append(SignSpec(key: "sign_warn_bump", shape: .warningTriangle) { ctx, r in
        ctx.setFillColor(signInk.cgColor)
        let baseY = r.minY + r.height * 0.14
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.26, y: baseY))
        ctx.addQuadCurve(to: CGPoint(x: r.midX + r.width * 0.26, y: baseY), control: CGPoint(x: r.midX, y: baseY + r.height * 0.34))
        ctx.closePath()
        ctx.fillPath()
    })
    s.append(SignSpec(key: "sign_warn_steep_hill", shape: .warningTriangle) { ctx, r in
        ctx.setFillColor(signInk.cgColor)
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.26, y: r.minY + r.height * 0.12))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.26, y: r.minY + r.height * 0.34))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.26, y: r.minY + r.height * 0.12))
        ctx.closePath()
        ctx.fillPath()
        drawText("10%", in: CGRect(x: r.midX - r.width * 0.02, y: r.minY + r.height * 0.28, width: r.width * 0.24, height: r.height * 0.22), font: .systemFont(ofSize: r.height * 0.16, weight: .bold), color: signInk)
    })
    s.append(SignSpec(key: "sign_warn_falling_rocks", shape: .warningTriangle) { ctx, r in
        ctx.setFillColor(signInk.cgColor)
        ctx.move(to: CGPoint(x: r.midX + r.width * 0.02, y: r.minY + r.height * 0.12))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.26, y: r.minY + r.height * 0.12))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.26, y: r.minY + r.height * 0.44))
        ctx.closePath()
        ctx.fillPath()
        for (rx, ry, rad) in [(-0.08, 0.34, 0.045), (-0.14, 0.22, 0.055), (-0.04, 0.20, 0.04)] {
            ctx.addArc(center: CGPoint(x: r.midX + r.width * rx, y: r.minY + r.height * ry), radius: r.width * rad, startAngle: 0, endAngle: .pi * 2, clockwise: false)
            ctx.fillPath()
        }
    })
    s.append(SignSpec(key: "sign_warn_crosswind", shape: .warningTriangle) { ctx, r in
        // Windsock on pole
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.045)
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY + r.height * 0.12))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY + r.height * 0.54))
        ctx.strokePath()
        ctx.setFillColor(signRed.cgColor)
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY + r.height * 0.52))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.18, y: r.minY + r.height * 0.45))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.18, y: r.minY + r.height * 0.37))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY + r.height * 0.38))
        ctx.closePath()
        ctx.fillPath()
    })
    s.append(SignSpec(key: "sign_warn_two_way", shape: .warningTriangle) { ctx, r in
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX - r.width * 0.10, y: r.minY + r.height * 0.14), to: CGPoint(x: r.midX - r.width * 0.10, y: r.minY + r.height * 0.50), width: r.width * 0.065, headLen: r.width * 0.13, headWidth: r.width * 0.18, color: signInk)
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX + r.width * 0.10, y: r.minY + r.height * 0.50), to: CGPoint(x: r.midX + r.width * 0.10, y: r.minY + r.height * 0.14), width: r.width * 0.065, headLen: r.width * 0.13, headWidth: r.width * 0.18, color: signInk)
    })
    s.append(SignSpec(key: "sign_warn_icy", shape: .warningTriangle) { _, r in
        drawSymbol("snowflake", in: CGRect(x: r.midX - r.width * 0.19, y: r.minY + r.height * 0.12, width: r.width * 0.38, height: r.height * 0.40), color: signInk)
    })

    // MARK: Medium (16) - Mandatory & Prohibitory
    s.append(SignSpec(key: "sign_roundabout", shape: .blueCircle) { ctx, r in
        let rad = r.width * 0.30
        let c = CGPoint(x: r.midX, y: r.midY)
        for i in 0..<3 {
            let a0 = CGFloat(i) * (CGFloat.pi * 2 / 3) + 0.35
            let a1 = CGFloat(i) * (CGFloat.pi * 2 / 3) + (CGFloat.pi * 2 / 3) - 0.35
            ctx.setStrokeColor(NSColor.white.cgColor)
            ctx.setLineWidth(r.width * 0.11)
            ctx.setLineCap(.butt)
            ctx.addArc(center: c, radius: rad, startAngle: a0, endAngle: a1, clockwise: false)
            ctx.strokePath()
            // Arrowhead at a0 pointing clockwise-or-CCW tangentially toward a0-dir
            let tip = CGPoint(x: c.x + cos(a0 - 0.16) * rad, y: c.y + sin(a0 - 0.16) * rad)
            let tang = CGPoint(x: tip.x + sin(a0 - 0.08) * 14, y: tip.y - cos(a0 - 0.08) * 14)
            drawArrow(ctx: ctx, from: tang, to: tip, width: 0.5, headLen: r.width * 0.20, headWidth: r.width * 0.28, color: .white)
        }
    })
    s.append(SignSpec(key: "sign_cycle_path", shape: .blueCircle) { _, r in
        drawSymbol("bicycle", in: r.insetBy(dx: r.width * 0.14, dy: r.height * 0.18), color: .white)
    })
    s.append(SignSpec(key: "sign_pedestrian_path", shape: .blueCircle) { _, r in
        drawSymbol("figure.walk", in: r.insetBy(dx: r.width * 0.18, dy: r.height * 0.14), color: .white)
    })
    s.append(SignSpec(key: "sign_shared_path", shape: .blueCircle) { ctx, r in
        drawSymbol("figure.walk", in: CGRect(x: r.midX - r.width * 0.22, y: r.midY + r.height * 0.05, width: r.width * 0.44, height: r.height * 0.36), color: .white)
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fill(CGRect(x: r.minX + r.width * 0.04, y: r.midY - r.height * 0.025, width: r.width * 0.92, height: r.height * 0.05))
        drawSymbol("bicycle", in: CGRect(x: r.midX - r.width * 0.25, y: r.minY + r.height * 0.08, width: r.width * 0.50, height: r.height * 0.32), color: .white)
    })
    s.append(SignSpec(key: "sign_bus_lane", shape: .blueCircle) { _, r in
        drawSymbol("bus.fill", in: r.insetBy(dx: r.width * 0.16, dy: r.height * 0.16), color: .white)
    })
    s.append(SignSpec(key: "sign_min_speed_30", shape: .blueCircle) { _, r in
        drawText("30", in: r, font: .systemFont(ofSize: r.height * 0.58, weight: .heavy), color: .white)
    })
    s.append(SignSpec(key: "sign_keep_right", shape: .blueCircle) { ctx, r in
        drawArrow(ctx: ctx, from: CGPoint(x: r.minX + r.width * 0.22, y: r.maxY - r.height * 0.22), to: CGPoint(x: r.maxX - r.width * 0.18, y: r.minY + r.height * 0.18), width: r.width * 0.15, headLen: r.width * 0.26, headWidth: r.width * 0.38, color: .white)
    })
    s.append(SignSpec(key: "sign_no_overtaking", shape: .redRingWhiteFill) { _, r in
        drawSymbol("car.fill", in: CGRect(x: r.minX + r.width * 0.08, y: r.midY - r.height * 0.18, width: r.width * 0.40, height: r.height * 0.36), color: signRed)
        drawSymbol("car.fill", in: CGRect(x: r.maxX - r.width * 0.48, y: r.midY - r.height * 0.18, width: r.width * 0.40, height: r.height * 0.36), color: signInk)
    })
    s.append(SignSpec(key: "sign_no_truck_overtaking", shape: .redRingWhiteFill) { _, r in
        drawSymbol("truck.box.fill", in: CGRect(x: r.minX + r.width * 0.06, y: r.midY - r.height * 0.18, width: r.width * 0.44, height: r.height * 0.38), color: signRed)
        drawSymbol("car.fill", in: CGRect(x: r.maxX - r.width * 0.44, y: r.midY - r.height * 0.16, width: r.width * 0.38, height: r.height * 0.32), color: signInk)
    })
    s.append(SignSpec(key: "sign_no_u_turn", shape: .redRingWhiteFill) { ctx, r in
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.11)
        ctx.setLineCap(.butt)
        ctx.move(to: CGPoint(x: r.midX + r.width * 0.16, y: r.minY + r.height * 0.22))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.16, y: r.midY + r.height * 0.04))
        ctx.addArc(center: CGPoint(x: r.midX, y: r.midY + r.height * 0.04), radius: r.width * 0.16, startAngle: 0, endAngle: .pi, clockwise: false)
        ctx.strokePath()
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX - r.width * 0.16, y: r.midY + r.height * 0.04), to: CGPoint(x: r.midX - r.width * 0.16, y: r.minY + r.height * 0.20), width: r.width * 0.11, headLen: r.width * 0.18, headWidth: r.width * 0.26, color: signInk)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.10)
    })
    s.append(SignSpec(key: "sign_no_left_turn", shape: .redRingWhiteFill) { ctx, r in
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.12)
        ctx.move(to: CGPoint(x: r.midX + r.width * 0.12, y: r.minY + r.height * 0.18))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.12, y: r.midY + r.height * 0.06))
        ctx.addLine(to: CGPoint(x: r.minX + r.width * 0.24, y: r.midY + r.height * 0.06))
        ctx.strokePath()
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX, y: r.midY + r.height * 0.06), to: CGPoint(x: r.minX + r.width * 0.12, y: r.midY + r.height * 0.06), width: r.width * 0.12, headLen: r.width * 0.20, headWidth: r.width * 0.28, color: signInk)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.10)
    })
    s.append(SignSpec(key: "sign_no_right_turn", shape: .redRingWhiteFill) { ctx, r in
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.12)
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY + r.height * 0.18))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.12, y: r.midY + r.height * 0.06))
        ctx.addLine(to: CGPoint(x: r.maxX - r.width * 0.24, y: r.midY + r.height * 0.06))
        ctx.strokePath()
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX, y: r.midY + r.height * 0.06), to: CGPoint(x: r.maxX - r.width * 0.12, y: r.midY + r.height * 0.06), width: r.width * 0.12, headLen: r.width * 0.20, headWidth: r.width * 0.28, color: signInk)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.10)
    })
    s.append(SignSpec(key: "sign_no_horn", shape: .redRingWhiteFill) { ctx, r in
        drawSymbol("megaphone.fill", in: r.insetBy(dx: r.width * 0.20, dy: r.height * 0.22), color: signInk)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.10)
    })
    s.append(SignSpec(key: "sign_no_motorcycles", shape: .redRingWhiteFill) { ctx, r in
        drawSymbol("bicycle", in: CGRect(x: r.midX - r.width * 0.34, y: r.midY - r.height * 0.22, width: r.width * 0.68, height: r.height * 0.38), color: signInk)
        drawSymbol("figure.seated.side.right", in: CGRect(x: r.midX - r.width * 0.14, y: r.midY + r.height * 0.04, width: r.width * 0.28, height: r.height * 0.24), color: signInk)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.10)
    })
    s.append(SignSpec(key: "sign_end_restrictions", shape: .greyRingEnd) { ctx, r in
        drawDiagonalEndBars(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.72, w: r.width * 1.45)
    })
    s.append(SignSpec(key: "sign_end_speed_50", shape: .greyRingEnd) { ctx, r in
        drawText("50", in: r, font: .systemFont(ofSize: r.height * 0.60, weight: .heavy), color: signGrey)
        drawDiagonalEndBars(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.72, w: r.width * 1.45)
    })

    // MARK: Hard (16) - Priority, Highways, Rail
    s.append(SignSpec(key: "sign_priority_road", shape: .yellowDiamond) { _, _ in })
    s.append(SignSpec(key: "sign_end_priority_road", shape: .yellowDiamondEnd) { _, _ in })
    s.append(SignSpec(key: "sign_priority_crossroad", shape: .warningTriangle) { ctx, r in
        ctx.setFillColor(signInk.cgColor)
        ctx.fill(CGRect(x: r.midX - r.width * 0.055, y: r.minY + r.height * 0.10, width: r.width * 0.11, height: r.height * 0.44))
        ctx.fill(CGRect(x: r.midX - r.width * 0.18, y: r.minY + r.height * 0.28, width: r.width * 0.36, height: r.height * 0.07))
    })
    s.append(SignSpec(key: "sign_equal_crossroad", shape: .warningTriangle) { ctx, r in
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.09)
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.14, y: r.minY + r.height * 0.14))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.14, y: r.minY + r.height * 0.42))
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.14, y: r.minY + r.height * 0.42))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.14, y: r.minY + r.height * 0.14))
        ctx.strokePath()
    })
    s.append(SignSpec(key: "sign_merge_right", shape: .warningTriangle) { ctx, r in
        ctx.setFillColor(signInk.cgColor)
        ctx.fill(CGRect(x: r.midX - r.width * 0.08, y: r.minY + r.height * 0.12, width: r.width * 0.09, height: r.height * 0.42))
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.06)
        ctx.move(to: CGPoint(x: r.midX + r.width * 0.16, y: r.minY + r.height * 0.14))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.02, y: r.minY + r.height * 0.34))
        ctx.strokePath()
    })
    s.append(SignSpec(key: "sign_highway", shape: .blueSquare) { ctx, r in
        // Two converging carriageways + overpass bridge
        ctx.setFillColor(NSColor.white.cgColor)
        // Left carriageway
        ctx.move(to: CGPoint(x: r.minX + r.width * 0.14, y: r.minY + r.height * 0.08))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY + r.height * 0.08))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.04, y: r.maxY - r.height * 0.10))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.14, y: r.maxY - r.height * 0.10))
        ctx.closePath()
        ctx.fillPath()
        // Right carriageway
        ctx.move(to: CGPoint(x: r.maxX - r.width * 0.14, y: r.minY + r.height * 0.08))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.12, y: r.minY + r.height * 0.08))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.04, y: r.maxY - r.height * 0.10))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.14, y: r.maxY - r.height * 0.10))
        ctx.closePath()
        ctx.fillPath()
        // Overpass bar
        ctx.fill(CGRect(x: r.minX + r.width * 0.06, y: r.midY + r.height * 0.04, width: r.width * 0.88, height: r.height * 0.11))
    })
    s.append(SignSpec(key: "sign_end_highway", shape: .blueSquare) { ctx, r in
        // Same highway + red slash
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.move(to: CGPoint(x: r.minX + r.width * 0.14, y: r.minY + r.height * 0.08))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY + r.height * 0.08))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.04, y: r.maxY - r.height * 0.10))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.14, y: r.maxY - r.height * 0.10))
        ctx.closePath()
        ctx.fillPath()
        ctx.move(to: CGPoint(x: r.maxX - r.width * 0.14, y: r.minY + r.height * 0.08))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.12, y: r.minY + r.height * 0.08))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.04, y: r.maxY - r.height * 0.10))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.14, y: r.maxY - r.height * 0.10))
        ctx.closePath()
        ctx.fillPath()
        ctx.fill(CGRect(x: r.minX + r.width * 0.06, y: r.midY + r.height * 0.04, width: r.width * 0.88, height: r.height * 0.11))
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.62, lineWidth: r.width * 0.10, flip: true)
    })
    s.append(SignSpec(key: "sign_expressway", shape: .blueSquare) { _, r in
        drawSymbol("car.fill", in: r.insetBy(dx: r.width * 0.14, dy: r.height * 0.18), color: .white)
    })
    s.append(SignSpec(key: "sign_living_street", shape: .blueSquare) { ctx, r in
        drawSymbol("house.fill", in: CGRect(x: r.minX + r.width * 0.08, y: r.midY + r.height * 0.04, width: r.width * 0.36, height: r.height * 0.36), color: .white)
        drawSymbol("figure.2", in: CGRect(x: r.midX - r.width * 0.02, y: r.minY + r.height * 0.12, width: r.width * 0.32, height: r.height * 0.32), color: .white)
        drawSymbol("car.fill", in: CGRect(x: r.minX + r.width * 0.08, y: r.minY + r.height * 0.10, width: r.width * 0.32, height: r.height * 0.24), color: .white)
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.addArc(center: CGPoint(x: r.midX + r.width * 0.28, y: r.midY + r.height * 0.22), radius: r.width * 0.055, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.fillPath()
    })
    s.append(SignSpec(key: "sign_dead_end", shape: .blueSquare) { ctx, r in
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fill(CGRect(x: r.midX - r.width * 0.09, y: r.minY + r.height * 0.12, width: r.width * 0.18, height: r.height * 0.56))
        ctx.setFillColor(signRed.cgColor)
        ctx.fill(CGRect(x: r.midX - r.width * 0.24, y: r.maxY - r.height * 0.26, width: r.width * 0.48, height: r.height * 0.14))
    })
    s.append(SignSpec(key: "sign_level_crossing_barrier", shape: .warningTriangle) { ctx, r in
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.045)
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.22, y: r.minY + r.height * 0.18))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.22, y: r.minY + r.height * 0.18))
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.22, y: r.minY + r.height * 0.30))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.22, y: r.minY + r.height * 0.30))
        for xOff in [-0.16, -0.055, 0.055, 0.16] {
            ctx.move(to: CGPoint(x: r.midX + r.width * xOff, y: r.minY + r.height * 0.12))
            ctx.addLine(to: CGPoint(x: r.midX + r.width * xOff, y: r.minY + r.height * 0.35))
        }
        ctx.strokePath()
    })
    s.append(SignSpec(key: "sign_level_crossing_open", shape: .warningTriangle) { _, r in
        drawSymbol("train.side.front.car", in: CGRect(x: r.midX - r.width * 0.22, y: r.minY + r.height * 0.12, width: r.width * 0.44, height: r.height * 0.34), color: signInk)
    })
    s.append(SignSpec(key: "sign_st_andrews_cross", shape: .stAndrewsCross) { _, _ in })
    s.append(SignSpec(key: "sign_opening_bridge", shape: .warningTriangle) { ctx, r in
        ctx.setFillColor(signInk.cgColor)
        ctx.fill(CGRect(x: r.midX - r.width * 0.26, y: r.minY + r.height * 0.12, width: r.width * 0.16, height: r.height * 0.09))
        ctx.fill(CGRect(x: r.midX + r.width * 0.10, y: r.minY + r.height * 0.12, width: r.width * 0.16, height: r.height * 0.09))
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.06)
        ctx.move(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY + r.height * 0.19))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.06, y: r.minY + r.height * 0.38))
        ctx.strokePath()
    })
    s.append(SignSpec(key: "sign_quayside", shape: .warningTriangle) { ctx, r in
        ctx.setFillColor(signInk.cgColor)
        ctx.fill(CGRect(x: r.midX - r.width * 0.24, y: r.minY + r.height * 0.12, width: r.width * 0.22, height: r.height * 0.14))
        drawSymbol("car.fill", in: CGRect(x: r.midX - r.width * 0.10, y: r.minY + r.height * 0.26, width: r.width * 0.24, height: r.height * 0.20), color: signInk)
        ctx.setStrokeColor(signBlue.cgColor)
        ctx.setLineWidth(r.width * 0.04)
        ctx.move(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.14))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.26, y: r.minY + r.height * 0.14))
        ctx.strokePath()
    })
    s.append(SignSpec(key: "sign_tramway", shape: .warningTriangle) { _, r in
        drawSymbol("tram.fill", in: CGRect(x: r.midX - r.width * 0.18, y: r.minY + r.height * 0.12, width: r.width * 0.36, height: r.height * 0.42), color: signInk)
    })

    // MARK: Ultimate (16) - Lookalike Traps & Nuanced Rules
    s.append(SignSpec(key: "sign_no_parking", shape: .redRingWhiteFill) { ctx, r in
        ctx.setFillColor(signBlue.cgColor)
        ctx.addArc(center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.62, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.fillPath()
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.12)
    })
    s.append(SignSpec(key: "sign_no_stopping", shape: .redRingWhiteFill) { ctx, r in
        ctx.setFillColor(signBlue.cgColor)
        ctx.addArc(center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.62, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.fillPath()
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.12, flip: false)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.12, flip: true)
    })
    s.append(SignSpec(key: "sign_priority_over_oncoming", shape: .blueSquare) { ctx, r in
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX + r.width * 0.18, y: r.minY + r.height * 0.14), to: CGPoint(x: r.midX + r.width * 0.18, y: r.maxY - r.height * 0.12), width: r.width * 0.14, headLen: r.height * 0.24, headWidth: r.width * 0.30, color: .white)
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX - r.width * 0.20, y: r.maxY - r.height * 0.18), to: CGPoint(x: r.midX - r.width * 0.20, y: r.minY + r.height * 0.18), width: r.width * 0.10, headLen: r.height * 0.18, headWidth: r.width * 0.22, color: signRed)
    })
    s.append(SignSpec(key: "sign_give_way_oncoming", shape: .redRingWhiteFill) { ctx, r in
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX - r.width * 0.18, y: r.minY + r.height * 0.12), to: CGPoint(x: r.midX - r.width * 0.18, y: r.maxY - r.height * 0.12), width: r.width * 0.10, headLen: r.height * 0.20, headWidth: r.width * 0.24, color: signRed)
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX + r.width * 0.18, y: r.maxY - r.height * 0.10), to: CGPoint(x: r.midX + r.width * 0.18, y: r.minY + r.height * 0.10), width: r.width * 0.14, headLen: r.height * 0.24, headWidth: r.width * 0.30, color: signInk)
    })
    s.append(SignSpec(key: "sign_mandatory_straight_right", shape: .blueCircle) { ctx, r in
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX - r.width * 0.10, y: r.minY + r.height * 0.10), to: CGPoint(x: r.midX - r.width * 0.10, y: r.maxY - r.height * 0.10), width: r.width * 0.12, headLen: r.height * 0.22, headWidth: r.width * 0.30, color: .white)
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX - r.width * 0.10, y: r.midY - r.height * 0.08), to: CGPoint(x: r.maxX - r.width * 0.10, y: r.midY - r.height * 0.08), width: r.width * 0.12, headLen: r.width * 0.22, headWidth: r.height * 0.30, color: .white)
    })
    s.append(SignSpec(key: "sign_mandatory_left_right", shape: .blueCircle) { ctx, r in
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX, y: r.minY + r.height * 0.14), to: CGPoint(x: r.midX, y: r.midY + r.height * 0.06), width: r.width * 0.12, headLen: 0, headWidth: 0, color: .white)
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX, y: r.midY + r.height * 0.04), to: CGPoint(x: r.minX + r.width * 0.08, y: r.midY + r.height * 0.04), width: r.width * 0.12, headLen: r.width * 0.20, headWidth: r.height * 0.28, color: .white)
        drawArrow(ctx: ctx, from: CGPoint(x: r.midX, y: r.midY + r.height * 0.04), to: CGPoint(x: r.maxX - r.width * 0.08, y: r.midY + r.height * 0.04), width: r.width * 0.12, headLen: r.width * 0.20, headWidth: r.height * 0.28, color: .white)
    })
    s.append(SignSpec(key: "sign_end_no_overtaking", shape: .greyRingEnd) { ctx, r in
        drawSymbol("car.fill", in: CGRect(x: r.minX + r.width * 0.08, y: r.midY - r.height * 0.18, width: r.width * 0.40, height: r.height * 0.36), color: signGrey)
        drawSymbol("car.fill", in: CGRect(x: r.maxX - r.width * 0.48, y: r.midY - r.height * 0.18, width: r.width * 0.40, height: r.height * 0.36), color: signGrey)
        drawDiagonalEndBars(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.72, w: r.width * 1.45)
    })
    s.append(SignSpec(key: "sign_end_min_speed", shape: .blueCircle) { ctx, r in
        drawText("30", in: r, font: .systemFont(ofSize: r.height * 0.58, weight: .heavy), color: .white)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.68, lineWidth: r.width * 0.11, flip: true)
    })
    s.append(SignSpec(key: "sign_customs", shape: .redRingWhiteFill) { ctx, r in
        ctx.setFillColor(signInk.cgColor)
        ctx.fill(CGRect(x: r.minX + r.width * 0.04, y: r.midY - r.height * 0.055, width: r.width * 0.92, height: r.height * 0.11))
    })
    s.append(SignSpec(key: "sign_snow_chains", shape: .blueCircle) { _, r in
        drawSymbol("snowflake", in: r.insetBy(dx: r.width * 0.22, dy: r.height * 0.22), color: .white)
    })
    s.append(SignSpec(key: "sign_advisory_speed_60", shape: .blueSquare) { _, r in
        drawText("60", in: r, font: .systemFont(ofSize: r.height * 0.58, weight: .heavy), color: .white)
    })
    s.append(SignSpec(key: "sign_tunnel", shape: .blueSquare) { ctx, r in
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.addArc(center: CGPoint(x: r.midX, y: r.minY + r.height * 0.34), radius: r.width * 0.28, startAngle: 0, endAngle: .pi, clockwise: false)
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.28, y: r.minY + r.height * 0.14))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.28, y: r.minY + r.height * 0.14))
        ctx.closePath()
        ctx.fillPath()
    })
    s.append(SignSpec(key: "sign_zone_30", shape: .whiteRectZone) { ctx, r in
        ctx.setStrokeColor(signRed.cgColor)
        ctx.setLineWidth(r.width * 0.06)
        let inner = CGRect(x: r.midX - r.width * 0.28, y: r.minY + r.height * 0.24, width: r.width * 0.56, height: r.width * 0.56)
        ctx.addEllipse(in: inner)
        ctx.strokePath()
        drawText("30", in: inner, font: .systemFont(ofSize: inner.height * 0.52, weight: .heavy), color: signInk)
        drawText("ZONE", in: CGRect(x: r.minX, y: r.minY + r.height * 0.04, width: r.width, height: r.height * 0.20), font: .systemFont(ofSize: r.height * 0.14, weight: .black), color: signInk)
    })
    s.append(SignSpec(key: "sign_end_zone_30", shape: .whiteRectZone) { ctx, r in
        ctx.setStrokeColor(signGrey.cgColor)
        ctx.setLineWidth(r.width * 0.06)
        let inner = CGRect(x: r.midX - r.width * 0.28, y: r.minY + r.height * 0.24, width: r.width * 0.56, height: r.width * 0.56)
        ctx.addEllipse(in: inner)
        ctx.strokePath()
        drawText("30", in: inner, font: .systemFont(ofSize: inner.height * 0.52, weight: .heavy), color: signGrey)
        drawText("ZONE", in: CGRect(x: r.minX, y: r.minY + r.height * 0.04, width: r.width, height: r.height * 0.20), font: .systemFont(ofSize: r.height * 0.14, weight: .black), color: signGrey)
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.04)
        for off in [-r.width * 0.06, 0, r.width * 0.06] {
            ctx.move(to: CGPoint(x: r.minX + off + r.width * 0.10, y: r.minY + r.height * 0.08))
            ctx.addLine(to: CGPoint(x: r.maxX + off - r.width * 0.10, y: r.maxY - r.height * 0.08))
        }
        ctx.strokePath()
    })
    s.append(SignSpec(key: "sign_built_up_area", shape: .whiteRectZone) { _, r in
        drawSymbol("building.2.fill", in: r.insetBy(dx: r.width * 0.16, dy: r.height * 0.18), color: signInk)
    })
    s.append(SignSpec(key: "sign_end_built_up", shape: .whiteRectZone) { ctx, r in
        drawSymbol("building.2.fill", in: r.insetBy(dx: r.width * 0.16, dy: r.height * 0.18), color: signInk)
        drawRedSlash(ctx: ctx, center: CGPoint(x: r.midX, y: r.midY), radius: r.width * 0.45, lineWidth: r.width * 0.075, flip: true)
    })

    // MARK: Godlike (16) - Dimensions, Weights, Hazmat
    s.append(SignSpec(key: "sign_max_weight_3_5t", shape: .redRingWhiteFill) { _, r in
        drawText("3.5t", in: r, font: .systemFont(ofSize: r.height * 0.44, weight: .black), color: signInk)
    })
    s.append(SignSpec(key: "sign_max_axle_2t", shape: .redRingWhiteFill) { ctx, r in
        drawText("2t", in: CGRect(x: r.minX, y: r.midY - r.height * 0.04, width: r.width, height: r.height * 0.44), font: .systemFont(ofSize: r.height * 0.40, weight: .black), color: signInk)
        // Axle bar + two wheels at bottom
        ctx.setFillColor(signInk.cgColor)
        ctx.fill(CGRect(x: r.midX - r.width * 0.28, y: r.minY + r.height * 0.24, width: r.width * 0.56, height: r.height * 0.06))
        ctx.fill(CGRect(x: r.midX - r.width * 0.34, y: r.minY + r.height * 0.16, width: r.width * 0.10, height: r.height * 0.22))
        ctx.fill(CGRect(x: r.midX + r.width * 0.24, y: r.minY + r.height * 0.16, width: r.width * 0.10, height: r.height * 0.22))
    })
    s.append(SignSpec(key: "sign_max_height_3_8m", shape: .redRingWhiteFill) { ctx, r in
        drawText("3.8m", in: r, font: .systemFont(ofSize: r.height * 0.34, weight: .black), color: signInk)
        ctx.setFillColor(signInk.cgColor)
        // Top downward triangle & bottom upward triangle
        ctx.move(to: CGPoint(x: r.midX, y: r.maxY - r.height * 0.18))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.12, y: r.maxY - r.height * 0.04))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.12, y: r.maxY - r.height * 0.04))
        ctx.closePath()
        ctx.fillPath()
        ctx.move(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.18))
        ctx.addLine(to: CGPoint(x: r.midX - r.width * 0.12, y: r.minY + r.height * 0.04))
        ctx.addLine(to: CGPoint(x: r.midX + r.width * 0.12, y: r.minY + r.height * 0.04))
        ctx.closePath()
        ctx.fillPath()
    })
    s.append(SignSpec(key: "sign_max_width_2_2m", shape: .redRingWhiteFill) { ctx, r in
        drawText("2.2m", in: r, font: .systemFont(ofSize: r.height * 0.30, weight: .black), color: signInk)
        ctx.setFillColor(signInk.cgColor)
        // Left & right inward triangles
        ctx.move(to: CGPoint(x: r.minX + r.width * 0.14, y: r.midY))
        ctx.addLine(to: CGPoint(x: r.minX + r.width * 0.01, y: r.midY - r.height * 0.12))
        ctx.addLine(to: CGPoint(x: r.minX + r.width * 0.01, y: r.midY + r.height * 0.12))
        ctx.closePath()
        ctx.fillPath()
        ctx.move(to: CGPoint(x: r.maxX - r.width * 0.14, y: r.midY))
        ctx.addLine(to: CGPoint(x: r.maxX - r.width * 0.01, y: r.midY - r.height * 0.12))
        ctx.addLine(to: CGPoint(x: r.maxX - r.width * 0.01, y: r.midY + r.height * 0.12))
        ctx.closePath()
        ctx.fillPath()
    })
    s.append(SignSpec(key: "sign_max_length_10m", shape: .redRingWhiteFill) { _, r in
        drawSymbol("truck.box.fill", in: CGRect(x: r.midX - r.width * 0.28, y: r.midY + r.height * 0.02, width: r.width * 0.56, height: r.height * 0.34), color: signInk)
        drawText("10m", in: CGRect(x: r.minX, y: r.minY + r.height * 0.08, width: r.width, height: r.height * 0.30), font: .systemFont(ofSize: r.height * 0.28, weight: .black), color: signInk)
    })
    s.append(SignSpec(key: "sign_min_distance_70m", shape: .redRingWhiteFill) { _, r in
        drawSymbol("car.fill", in: CGRect(x: r.minX + r.width * 0.04, y: r.midY - r.height * 0.08, width: r.width * 0.32, height: r.height * 0.28), color: signInk)
        drawSymbol("car.fill", in: CGRect(x: r.maxX - r.width * 0.36, y: r.midY - r.height * 0.08, width: r.width * 0.32, height: r.height * 0.28), color: signInk)
        drawText("70m", in: CGRect(x: r.minX, y: r.minY + r.height * 0.08, width: r.width, height: r.height * 0.28), font: .systemFont(ofSize: r.height * 0.26, weight: .heavy), color: signInk)
    })
    s.append(SignSpec(key: "sign_no_hazmat", shape: .redRingWhiteFill) { ctx, r in
        let box = CGRect(x: r.midX - r.width * 0.22, y: r.midY + r.height * 0.04, width: r.width * 0.44, height: r.height * 0.26)
        ctx.setFillColor(signOrange.cgColor)
        ctx.fill(box)
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(r.width * 0.025)
        ctx.stroke(box)
        drawSymbol("truck.box.fill", in: CGRect(x: r.midX - r.width * 0.22, y: r.minY + r.height * 0.10, width: r.width * 0.44, height: r.height * 0.30), color: signInk)
    })
    s.append(SignSpec(key: "sign_no_explosives", shape: .redRingWhiteFill) { _, r in
        drawSymbol("flame.fill", in: CGRect(x: r.midX - r.width * 0.16, y: r.midY + r.height * 0.02, width: r.width * 0.32, height: r.height * 0.32), color: signOrange)
        drawSymbol("car.fill", in: CGRect(x: r.midX - r.width * 0.22, y: r.minY + r.height * 0.10, width: r.width * 0.44, height: r.height * 0.28), color: signInk)
    })
    s.append(SignSpec(key: "sign_no_water_pollutants", shape: .redRingWhiteFill) { ctx, r in
        drawSymbol("truck.box.fill", in: CGRect(x: r.midX - r.width * 0.22, y: r.midY - r.height * 0.02, width: r.width * 0.44, height: r.height * 0.32), color: signInk)
        ctx.setStrokeColor(signBlue.cgColor)
        ctx.setLineWidth(r.width * 0.05)
        for dy in [0.16, 0.24] {
            ctx.move(to: CGPoint(x: r.midX - r.width * 0.26, y: r.minY + r.height * dy))
            ctx.addQuadCurve(to: CGPoint(x: r.midX, y: r.minY + r.height * dy), control: CGPoint(x: r.midX - r.width * 0.13, y: r.minY + r.height * (dy + 0.05)))
            ctx.addQuadCurve(to: CGPoint(x: r.midX + r.width * 0.26, y: r.minY + r.height * dy), control: CGPoint(x: r.midX + r.width * 0.13, y: r.minY + r.height * (dy - 0.05)))
        }
        ctx.strokePath()
    })
    s.append(SignSpec(key: "sign_no_trailers", shape: .redRingWhiteFill) { ctx, r in
        ctx.setFillColor(signInk.cgColor)
        ctx.fill(CGRect(x: r.midX - r.width * 0.28, y: r.midY - r.height * 0.10, width: r.width * 0.42, height: r.height * 0.26))
        ctx.fill(CGRect(x: r.midX + r.width * 0.14, y: r.midY - r.height * 0.02, width: r.width * 0.18, height: r.height * 0.06))
        ctx.addArc(center: CGPoint(x: r.midX - r.width * 0.08, y: r.midY - r.height * 0.14), radius: r.width * 0.075, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.fillPath()
    })
    s.append(SignSpec(key: "sign_no_tractors", shape: .redRingWhiteFill) { ctx, r in
        ctx.setFillColor(signInk.cgColor)
        // Tractor body + cab + big rear wheel & small front wheel
        ctx.fill(CGRect(x: r.midX - r.width * 0.22, y: r.midY - r.height * 0.08, width: r.width * 0.36, height: r.height * 0.16))
        ctx.fill(CGRect(x: r.midX - r.width * 0.22, y: r.midY + r.height * 0.06, width: r.width * 0.18, height: r.height * 0.16))
        ctx.addArc(center: CGPoint(x: r.midX - r.width * 0.14, y: r.midY - r.height * 0.14), radius: r.width * 0.12, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.addArc(center: CGPoint(x: r.midX + r.width * 0.16, y: r.midY - r.height * 0.18), radius: r.width * 0.07, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.fillPath()
    })
    s.append(SignSpec(key: "sign_no_horse_carts", shape: .redRingWhiteFill) { ctx, r in
        drawSymbol("hare.fill", in: CGRect(x: r.midX, y: r.midY - r.height * 0.16, width: r.width * 0.30, height: r.height * 0.30), color: signInk)
        ctx.setFillColor(signInk.cgColor)
        ctx.fill(CGRect(x: r.midX - r.width * 0.28, y: r.midY - r.height * 0.08, width: r.width * 0.22, height: r.height * 0.14))
        ctx.addArc(center: CGPoint(x: r.midX - r.width * 0.18, y: r.midY - r.height * 0.14), radius: r.width * 0.08, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.fillPath()
    })
    s.append(SignSpec(key: "sign_emergency_phone", shape: .blueSquare) { _, r in
        drawSymbol("phone.fill", in: r.insetBy(dx: r.width * 0.18, dy: r.height * 0.18), color: .white)
    })
    s.append(SignSpec(key: "sign_first_aid", shape: .blueSquare) { ctx, r in
        let box = r.insetBy(dx: r.width * 0.14, dy: r.height * 0.14)
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fill(box)
        ctx.setFillColor(signRed.cgColor)
        ctx.fill(CGRect(x: box.midX - box.width * 0.14, y: box.minY + box.height * 0.16, width: box.width * 0.28, height: box.height * 0.68))
        ctx.fill(CGRect(x: box.minX + box.width * 0.16, y: box.midY - box.height * 0.14, width: box.width * 0.68, height: box.height * 0.28))
    })
    s.append(SignSpec(key: "sign_breakdown_bay", shape: .blueSquare) { _, r in
        drawSymbol("exclamationmark.triangle.fill", in: r.insetBy(dx: r.width * 0.16, dy: r.height * 0.18), color: signRed)
    })
    s.append(SignSpec(key: "sign_low_aircraft", shape: .warningTriangle) { _, r in
        drawSymbol("airplane", in: CGRect(x: r.midX - r.width * 0.20, y: r.minY + r.height * 0.12, width: r.width * 0.40, height: r.height * 0.38), color: signInk)
    })

    return s
}

func renderSign(spec: SignSpec, pixelSize: Int) -> Data? {
    let size = CGFloat(pixelSize)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { return nil }

    NSGraphicsContext.saveGraphicsState()
    guard let nsCtx = NSGraphicsContext(bitmapImageRep: rep) else {
        NSGraphicsContext.restoreGraphicsState()
        return nil
    }
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext

    let pad = size * 0.06
    let frame = CGRect(x: pad, y: pad, width: size - pad * 2, height: size - pad * 2)
    let center = CGPoint(x: size / 2, y: size / 2)
    var contentRect = frame.insetBy(dx: size * 0.12, dy: size * 0.12)

    switch spec.shape {
    case .octagonStop:
        let oct = CGMutablePath()
        let rad = frame.width / 2
        for i in 0..<8 {
            let a = CGFloat.pi / 8 + CGFloat(i) * (CGFloat.pi / 4)
            let p = CGPoint(x: center.x + cos(a) * rad, y: center.y + sin(a) * rad)
            if i == 0 { oct.move(to: p) } else { oct.addLine(to: p) }
        }
        oct.closeSubpath()
        ctx.setFillColor(signRed.cgColor)
        ctx.addPath(oct)
        ctx.fillPath()
        ctx.setStrokeColor(NSColor.white.cgColor)
        ctx.setLineWidth(size * 0.032)
        ctx.addPath(oct)
        ctx.strokePath()
        contentRect = frame.insetBy(dx: size * 0.08, dy: size * 0.14)

    case .yieldTriangle:
        let topL = CGPoint(x: frame.minX + size * 0.02, y: frame.maxY - size * 0.04)
        let topR = CGPoint(x: frame.maxX - size * 0.02, y: frame.maxY - size * 0.04)
        let bot = CGPoint(x: frame.midX, y: frame.minY + size * 0.04)
        let outer = drawRoundedTriangle(ctx: ctx, p1: topL, p2: topR, p3: bot, cornerRadius: size * 0.06)
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.addPath(outer)
        ctx.fillPath()
        ctx.setStrokeColor(signRed.cgColor)
        ctx.setLineWidth(size * 0.11)
        ctx.addPath(outer)
        ctx.strokePath()

    case .warningTriangle:
        let top = CGPoint(x: frame.midX, y: frame.maxY - size * 0.03)
        let botL = CGPoint(x: frame.minX + size * 0.02, y: frame.minY + size * 0.05)
        let botR = CGPoint(x: frame.maxX - size * 0.02, y: frame.minY + size * 0.05)
        let outer = drawRoundedTriangle(ctx: ctx, p1: top, p2: botR, p3: botL, cornerRadius: size * 0.06)
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.addPath(outer)
        ctx.fillPath()
        ctx.setStrokeColor(signRed.cgColor)
        ctx.setLineWidth(size * 0.105)
        ctx.addPath(outer)
        ctx.strokePath()
        contentRect = CGRect(x: frame.minX + size * 0.12, y: frame.minY + size * 0.12, width: frame.width - size * 0.24, height: frame.height - size * 0.24)

    case .redCircleFill:
        ctx.setFillColor(signRed.cgColor)
        ctx.fillEllipse(in: frame)
        contentRect = frame.insetBy(dx: size * 0.10, dy: size * 0.10)

    case .redRingWhiteFill:
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fillEllipse(in: frame)
        ctx.setStrokeColor(signRed.cgColor)
        ctx.setLineWidth(size * 0.115)
        ctx.strokeEllipse(in: frame.insetBy(dx: size * 0.057, dy: size * 0.057))
        contentRect = frame.insetBy(dx: size * 0.14, dy: size * 0.14)

    case .greyRingEnd:
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fillEllipse(in: frame)
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(size * 0.03)
        ctx.strokeEllipse(in: frame.insetBy(dx: size * 0.015, dy: size * 0.015))
        contentRect = frame.insetBy(dx: size * 0.14, dy: size * 0.14)

    case .blueCircle:
        ctx.setFillColor(signBlue.cgColor)
        ctx.fillEllipse(in: frame)
        ctx.setStrokeColor(NSColor.white.cgColor)
        ctx.setLineWidth(size * 0.025)
        ctx.strokeEllipse(in: frame.insetBy(dx: size * 0.025, dy: size * 0.025))
        contentRect = frame.insetBy(dx: size * 0.10, dy: size * 0.10)

    case .blueSquare:
        let rect = CGPath(roundedRect: frame, cornerWidth: size * 0.10, cornerHeight: size * 0.10, transform: nil)
        ctx.setFillColor(signBlue.cgColor)
        ctx.addPath(rect)
        ctx.fillPath()
        ctx.setStrokeColor(NSColor.white.cgColor)
        ctx.setLineWidth(size * 0.025)
        ctx.addPath(CGPath(roundedRect: frame.insetBy(dx: size * 0.025, dy: size * 0.025), cornerWidth: size * 0.08, cornerHeight: size * 0.08, transform: nil))
        ctx.strokePath()
        contentRect = frame.insetBy(dx: size * 0.06, dy: size * 0.06)

    case .yellowDiamond, .yellowDiamondEnd:
        let dia = CGMutablePath()
        dia.move(to: CGPoint(x: center.x, y: frame.maxY))
        dia.addLine(to: CGPoint(x: frame.maxX, y: center.y))
        dia.addLine(to: CGPoint(x: center.x, y: frame.minY))
        dia.addLine(to: CGPoint(x: frame.minX, y: center.y))
        dia.closeSubpath()
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.addPath(dia)
        ctx.fillPath()
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(size * 0.02)
        ctx.addPath(dia)
        ctx.strokePath()

        let innerDia = CGMutablePath()
        let inset = size * 0.12
        innerDia.move(to: CGPoint(x: center.x, y: frame.maxY - inset))
        innerDia.addLine(to: CGPoint(x: frame.maxX - inset, y: center.y))
        innerDia.addLine(to: CGPoint(x: center.x, y: frame.minY + inset))
        innerDia.addLine(to: CGPoint(x: frame.minX + inset, y: center.y))
        innerDia.closeSubpath()
        ctx.setFillColor(signYellow.cgColor)
        ctx.addPath(innerDia)
        ctx.fillPath()

        if case .yellowDiamondEnd = spec.shape {
            ctx.saveGState()
            ctx.addPath(dia)
            ctx.clip()
            ctx.setStrokeColor(signInk.cgColor)
            ctx.setLineWidth(size * 0.035)
            for off in [-size * 0.06, 0, size * 0.06] {
                ctx.move(to: CGPoint(x: frame.minX + off, y: frame.minY))
                ctx.addLine(to: CGPoint(x: frame.maxX + off, y: frame.maxY))
            }
            ctx.strokePath()
            ctx.restoreGState()
        }

    case .whiteRectZone:
        let rect = CGPath(roundedRect: frame, cornerWidth: size * 0.08, cornerHeight: size * 0.08, transform: nil)
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.addPath(rect)
        ctx.fillPath()
        ctx.setStrokeColor(signInk.cgColor)
        ctx.setLineWidth(size * 0.035)
        ctx.addPath(rect)
        ctx.strokePath()
        contentRect = frame.insetBy(dx: size * 0.06, dy: size * 0.06)

    case .stAndrewsCross:
        let diag: [(CGPoint, CGPoint)] = [
            (CGPoint(x: frame.minX + size * 0.06, y: frame.minY + size * 0.06), CGPoint(x: frame.maxX - size * 0.06, y: frame.maxY - size * 0.06)),
            (CGPoint(x: frame.minX + size * 0.06, y: frame.maxY - size * 0.06), CGPoint(x: frame.maxX - size * 0.06, y: frame.minY + size * 0.06))
        ]
        ctx.setLineCap(.butt)
        ctx.setStrokeColor(signRed.cgColor)
        ctx.setLineWidth(size * 0.16)
        for (a, b) in diag {
            ctx.move(to: a)
            ctx.addLine(to: b)
        }
        ctx.strokePath()
        ctx.setStrokeColor(NSColor.white.cgColor)
        ctx.setLineWidth(size * 0.09)
        for (a, b) in diag {
            ctx.move(to: a)
            ctx.addLine(to: b)
        }
        ctx.strokePath()
    }

    spec.drawContent(ctx, contentRect)

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

func contentsJSON(assetName: String) -> String {
    return """
    {
      "images" : [
        {
          "idiom" : "universal",
          "scale" : "1x"
        },
        {
          "filename" : "\(assetName)@2x.png",
          "idiom" : "universal",
          "scale" : "2x"
        },
        {
          "filename" : "\(assetName)@3x.png",
          "idiom" : "universal",
          "scale" : "3x"
        }
      ],
      "info" : {
        "author" : "xcode",
        "version" : 1
      }
    }
    """
}

let fm = FileManager.default
let outRoot = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("Imagea/AssetsV2.xcassets/TrafficSigns")
try fm.createDirectory(at: outRoot, withIntermediateDirectories: true)

let specs = allSignSpecs()
var seen = Set<String>()
for spec in specs {
    if seen.contains(spec.key) {
        fatalError("Duplicate sign key: \(spec.key)")
    }
    seen.insert(spec.key)
    let dir = outRoot.appendingPathComponent("\(spec.key).imageset")
    try fm.createDirectory(at: dir, withIntermediateDirectories: true)

    guard let data2x = renderSign(spec: spec, pixelSize: 440),
          let data3x = renderSign(spec: spec, pixelSize: 660) else {
        fatalError("Failed to render \(spec.key)")
    }
    try data2x.write(to: dir.appendingPathComponent("\(spec.key)@2x.png"))
    try data3x.write(to: dir.appendingPathComponent("\(spec.key)@3x.png"))
    try contentsJSON(assetName: spec.key).write(to: dir.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
}
print("Generated \(specs.count) traffic sign imagesets in \(outRoot.path)")
