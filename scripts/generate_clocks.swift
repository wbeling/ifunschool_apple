#!/usr/bin/env swift
import Foundation
import AppKit
import CoreGraphics

struct ClockSpec {
    let key: String
    let hour: Int
    let minute: Int
    let style: DialStyle
}

enum DialStyle: String {
    case numbered
    case minimalist
    case roman
}

let romanNumerals = ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"]

func specsForAllClocks() -> [ClockSpec] {
    var list: [ClockSpec] = []

    // Beginner (18): Full hours & half hours on numbered dial
    let beginnerTimes: [(Int, Int)] = [
        (1,0), (2,0), (3,0), (4,0), (5,0), (6,0),
        (7,0), (8,0), (9,0), (10,0), (11,0), (12,0),
        (1,30), (3,30), (5,30), (7,30), (9,30), (11,30)
    ]
    for (h, m) in beginnerTimes {
        list.append(ClockSpec(key: String(format: "clock_n_%02d%02d", h, m), hour: h, minute: m, style: .numbered))
    }

    // Easy (18): Quarter hours + 10-minute marks on numbered dial
    let easyTimes: [(Int, Int)] = [
        (1,15), (2,15), (4,15), (6,15), (8,15), (10,15),
        (3,45), (5,45), (7,45), (9,45), (11,45), (12,45),
        (1,10), (2,20), (4,40), (5,50), (8,20), (10,50)
    ]
    for (h, m) in easyTimes {
        list.append(ClockSpec(key: String(format: "clock_n_%02d%02d", h, m), hour: h, minute: m, style: .numbered))
    }

    // Medium (18): 5-minute intervals on numbered dial
    let mediumTimes: [(Int, Int)] = [
        (1,5), (2,25), (3,35), (4,55), (5,5), (6,25),
        (7,35), (8,55), (9,5), (10,25), (11,35), (12,55),
        (1,55), (3,5), (5,25), (7,55), (9,35), (11,5)
    ]
    for (h, m) in mediumTimes {
        list.append(ClockSpec(key: String(format: "clock_n_%02d%02d", h, m), hour: h, minute: m, style: .numbered))
    }

    // Hard (18): Exact 1-minute precision on numbered dial
    let hardTimes: [(Int, Int)] = [
        (1,7), (2,14), (3,22), (4,38), (5,47), (6,3),
        (7,19), (8,31), (9,44), (10,52), (11,13), (12,27),
        (1,41), (3,56), (5,18), (7,9), (9,28), (11,49)
    ]
    for (h, m) in hardTimes {
        list.append(ClockSpec(key: String(format: "clock_n_%02d%02d", h, m), hour: h, minute: m, style: .numbered))
    }

    // Ultimate (18): 9 minimalist + 9 Roman dials
    let ultimateMinTimes: [(Int, Int)] = [
        (1,20), (2,45), (4,10), (5,55), (7,15), (8,40), (10,5), (11,30), (12,50)
    ]
    for (h, m) in ultimateMinTimes {
        list.append(ClockSpec(key: String(format: "clock_m_%02d%02d", h, m), hour: h, minute: m, style: .minimalist))
    }
    let ultimateRomanTimes: [(Int, Int)] = [
        (1,35), (3,15), (4,50), (6,20), (7,45), (9,10), (10,40), (11,5), (12,25)
    ]
    for (h, m) in ultimateRomanTimes {
        list.append(ClockSpec(key: String(format: "clock_r_%02d%02d", h, m), hour: h, minute: m, style: .roman))
    }

    // Godlike (18): Minimalist dials specifically for time-offset questions (distinct times from Ultimate)
    let godlikeMinTimes: [(Int, Int)] = [
        (1,15), (2,30), (3,40), (4,25), (5,10), (6,50),
        (7,5), (8,55), (9,20), (10,35), (11,45), (12,10),
        (1,50), (3,5), (5,40), (6,15), (8,25), (9,55)
    ]
    for (h, m) in godlikeMinTimes {
        list.append(ClockSpec(key: String(format: "clock_m_%02d%02d", h, m), hour: h, minute: m, style: .minimalist))
    }

    return list
}

func renderClock(spec: ClockSpec, pixelSize: Int) -> Data? {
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

    // Flip to top-down or keep bottom-up? AppKit NSString drawing matches bottom-up NSGraphicsContext nicely!
    let center = CGPoint(x: size / 2.0, y: size / 2.0)
    let outerRadius = size * 0.45

    // Subtle drop shadow + crisp white dial
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -size * 0.01), blur: size * 0.025, color: NSColor(calibratedWhite: 0, alpha: 0.22).cgColor)
    ctx.setFillColor(NSColor(calibratedRed: 0.99, green: 0.99, blue: 1.0, alpha: 1.0).cgColor)
    ctx.addArc(center: center, radius: outerRadius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.fillPath()
    ctx.restoreGState()

    // Outer bezel ring
    ctx.setStrokeColor(NSColor(calibratedRed: 0.16, green: 0.22, blue: 0.30, alpha: 1.0).cgColor)
    ctx.setLineWidth(size * 0.026)
    ctx.addArc(center: center, radius: outerRadius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.strokePath()

    // Inner subtle ring
    ctx.setStrokeColor(NSColor(calibratedWhite: 0.85, alpha: 1.0).cgColor)
    ctx.setLineWidth(size * 0.005)
    ctx.addArc(center: center, radius: outerRadius * 0.94, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.strokePath()

    // 60 tick marks around dial (bottom-up: angle = pi/2 - i * pi/30)
    for i in 0..<60 {
        let angle = CGFloat.pi / 2.0 - CGFloat(i) * (CGFloat.pi * 2.0 / 60.0)
        let isHourTick = (i % 5 == 0)
        let rOut = outerRadius * 0.91
        let rIn = isHourTick ? outerRadius * (spec.style == .minimalist ? 0.77 : 0.81) : outerRadius * 0.86

        ctx.setStrokeColor(
            isHourTick
            ? NSColor(calibratedRed: 0.14, green: 0.18, blue: 0.24, alpha: 1.0).cgColor
            : NSColor(calibratedRed: 0.50, green: 0.55, blue: 0.62, alpha: 1.0).cgColor
        )
        ctx.setLineWidth(isHourTick ? size * (spec.style == .minimalist ? 0.016 : 0.012) : size * 0.005)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: center.x + cos(angle) * rIn, y: center.y + sin(angle) * rIn))
        ctx.addLine(to: CGPoint(x: center.x + cos(angle) * rOut, y: center.y + sin(angle) * rOut))
        ctx.strokePath()
    }

    // Numerals (if numbered or roman)
    if spec.style != .minimalist {
        let numRadius = outerRadius * 0.68
        let fontSize = spec.style == .numbered ? size * 0.09 : size * 0.068
        let font = spec.style == .numbered
            ? NSFont.systemFont(ofSize: fontSize, weight: .bold)
            : NSFont(name: "Georgia-Bold", size: fontSize) ?? NSFont.systemFont(ofSize: fontSize, weight: .bold)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor(calibratedRed: 0.13, green: 0.16, blue: 0.22, alpha: 1.0)
        ]

        for idx in 0..<12 {
            let label: String
            if spec.style == .numbered {
                label = idx == 0 ? "12" : "\(idx)"
            } else {
                label = romanNumerals[idx]
            }
            let angle = CGFloat.pi / 2.0 - CGFloat(idx) * (CGFloat.pi * 2.0 / 12.0)
            let p = CGPoint(x: center.x + cos(angle) * numRadius, y: center.y + sin(angle) * numRadius)
            let attrStr = NSAttributedString(string: label, attributes: attrs)
            let textSize = attrStr.size()
            attrStr.draw(at: NSPoint(x: p.x - textSize.width / 2.0, y: p.y - textSize.height / 2.0))
        }
    }

    // Hands: calculate true analog angles
    let hour12 = CGFloat(spec.hour % 12) + CGFloat(spec.minute) / 60.0
    let hourAngle = CGFloat.pi / 2.0 - hour12 * (CGFloat.pi * 2.0 / 12.0)
    let minuteAngle = CGFloat.pi / 2.0 - CGFloat(spec.minute) * (CGFloat.pi * 2.0 / 60.0)

    // Hour hand (thick, dark navy, shorter)
    let hourLen = outerRadius * 0.50
    let hourTail = outerRadius * 0.10
    ctx.setStrokeColor(NSColor(calibratedRed: 0.12, green: 0.15, blue: 0.22, alpha: 1.0).cgColor)
    ctx.setLineWidth(size * 0.030)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: center.x - cos(hourAngle) * hourTail, y: center.y - sin(hourAngle) * hourTail))
    ctx.addLine(to: CGPoint(x: center.x + cos(hourAngle) * hourLen, y: center.y + sin(hourAngle) * hourLen))
    ctx.strokePath()

    // Minute hand (slimmer, longer, accent teal/slate)
    let minLen = outerRadius * 0.78
    let minTail = outerRadius * 0.13
    ctx.setStrokeColor(NSColor(calibratedRed: 0.08, green: 0.38, blue: 0.48, alpha: 1.0).cgColor)
    ctx.setLineWidth(size * 0.018)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: center.x - cos(minuteAngle) * minTail, y: center.y - sin(minuteAngle) * minTail))
    ctx.addLine(to: CGPoint(x: center.x + cos(minuteAngle) * minLen, y: center.y + sin(minuteAngle) * minLen))
    ctx.strokePath()

    // Center cap
    ctx.setFillColor(NSColor(calibratedRed: 0.84, green: 0.24, blue: 0.20, alpha: 1.0).cgColor)
    ctx.addArc(center: center, radius: size * 0.025, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.fillPath()

    ctx.setFillColor(NSColor.white.cgColor)
    ctx.addArc(center: center, radius: size * 0.009, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.fillPath()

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
let outRoot = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("Imagea/AssetsV2.xcassets/Clocks")
try fm.createDirectory(at: outRoot, withIntermediateDirectories: true)

let specs = specsForAllClocks()
var seen = Set<String>()
for spec in specs {
    if seen.contains(spec.key) {
        fatalError("Duplicate clock key: \(spec.key)")
    }
    seen.insert(spec.key)
    let dir = outRoot.appendingPathComponent("\(spec.key).imageset")
    try fm.createDirectory(at: dir, withIntermediateDirectories: true)

    guard let data2x = renderClock(spec: spec, pixelSize: 440),
          let data3x = renderClock(spec: spec, pixelSize: 660) else {
        fatalError("Failed to render \(spec.key)")
    }
    try data2x.write(to: dir.appendingPathComponent("\(spec.key)@2x.png"))
    try data3x.write(to: dir.appendingPathComponent("\(spec.key)@3x.png"))
    try contentsJSON(assetName: spec.key).write(to: dir.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
}
print("Generated \(specs.count) clock imagesets in \(outRoot.path)")
