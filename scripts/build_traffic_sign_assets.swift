#!/usr/bin/env swift
import AppKit
import CoreGraphics
import Foundation

struct SourceEntry: Decodable {
    let wikimedia_file: String
    let source_url: String
    let svg_url: String
    let license: String
    let value_note: String
    let flip_horizontal: Bool?
    let level: String?
    let label: String?
}

struct SignMeta {
    let key: String
    let level: String
    let englishAnswer: String
}

struct RegionConfig {
    let code: String
    let folderName: String
    let odrTag: String
    let manifestName: String
    let swiftBlockMarker: String
    let displayName: String
}

let regionsByCode: [String: RegionConfig] = [
    "eu": RegionConfig(
        code: "eu",
        folderName: "TrafficSigns",
        odrTag: "traffic_signs_eu",
        manifestName: "traffic_signs_sources.json",
        swiftBlockMarker: "europeanTrafficSignsStorage",
        displayName: "EUROPEAN"
    ),
    "pl": RegionConfig(
        code: "pl",
        folderName: "TrafficSignsPL",
        odrTag: "traffic_signs_pl",
        manifestName: "traffic_signs_sources_pl.json",
        swiftBlockMarker: "polishTrafficSignsStorage",
        displayName: "POLISH"
    ),
    "us": RegionConfig(
        code: "us",
        folderName: "TrafficSignsUS",
        odrTag: "traffic_signs_us",
        manifestName: "traffic_signs_sources_us.json",
        swiftBlockMarker: "usTrafficSignsStorage",
        displayName: "US MUTCD"
    ),
]

let fm = FileManager.default
let repoRoot = URL(fileURLWithPath: fm.currentDirectoryPath)
let rawRoot = URL(fileURLWithPath: "/tmp/traffic_signs_raw")
let swiftSourceURL = repoRoot.appendingPathComponent("iFunSchool v2/QuestionGenerator+TrackAGraphics.swift")
let scratchDir = URL(fileURLWithPath: "/Users/wojciechbeling/.gemini/antigravity/brain/520ad7dc-f978-4511-8195-a203b83bc5c9/scratch")

try fm.createDirectory(at: scratchDir, withIntermediateDirectories: true)

// Parse CLI args
let args = Array(CommandLine.arguments.dropFirst())
var selectedRegions: [String] = []
var retagOnly = false
var i = 0
while i < args.count {
    let a = args[i]
    if a == "--all" {
        selectedRegions = ["eu", "pl", "us"]
    } else if a == "--retag-only" {
        retagOnly = true
    } else if a == "--region", i + 1 < args.count {
        selectedRegions = [args[i + 1]]
        i += 1
    } else {
        fatalError("Unknown argument: \(a). Use --region eu|pl|us or --all [--retag-only]")
    }
    i += 1
}
if selectedRegions.isEmpty {
    selectedRegions = ["eu"]
}

func parseSignMetadataFromSwift(marker: String, fallbackMarkers: [String] = []) -> [SignMeta]? {
    guard let src = try? String(contentsOf: swiftSourceURL, encoding: .utf8) else { return nil }
    let candidates = [marker] + fallbackMarkers
    var startIdx: String.Index? = nil
    for m in candidates {
        if let r = src.range(of: "private static let \(m):") ?? src.range(of: "static let \(m):") ?? src.range(of: m) {
            startIdx = r.lowerBound
            break
        }
    }
    guard let start = startIdx else { return nil }
    let afterStart = src[start...]
    guard let endRange = afterStart.range(of: "\n    ]\n") else { return nil }
    let block = String(afterStart[..<endRange.upperBound])

    let pattern = #"TrafficSignItem\(key:\s*"([^"]+)",\s*assetName:\s*"[^"]+",\s*answers:\s*\["en":\s*"([^"]+)".*?level:\s*\.(\w+)\)"#
    guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return nil }
    let ns = block as NSString
    let matches = regex.matches(in: block, range: NSRange(location: 0, length: ns.length))
    guard !matches.isEmpty else { return nil }
    return matches.map { m in
        SignMeta(
            key: ns.substring(with: m.range(at: 1)),
            level: ns.substring(with: m.range(at: 3)),
            englishAnswer: ns.substring(with: m.range(at: 2))
        )
    }
}

func parseSignMetadataFromManifest(manifestURL: URL) throws -> [SignMeta] {
    let text = try String(contentsOf: manifestURL, encoding: .utf8)
    // Preserve JSON insertion order via regex or JSONSerialization? Use ordered regex on top-level keys + decoder.
    let decoded = try JSONDecoder().decode([String: SourceEntry].self, from: Data(text.utf8))
    let keyRegex = try NSRegularExpression(pattern: #"(?m)^  "([^"]+)": \{"#, options: [])
    let ns = text as NSString
    let orderedKeys = keyRegex.matches(in: text, range: NSRange(location: 0, length: ns.length)).map {
        ns.substring(with: $0.range(at: 1))
    }
    let keys = orderedKeys.count == decoded.count ? orderedKeys : decoded.keys.sorted()
    let levels = ["beginner", "easy", "medium", "hard", "ultimate", "godlike"]
    return keys.enumerated().map { idx, key in
        let entry = decoded[key]
        let lvl = entry?.level ?? levels[min(idx / 16, levels.count - 1)]
        let lbl = entry?.label ?? key
        return SignMeta(key: key, level: lvl, englishAnswer: lbl)
    }
}

func loadCGImage(from url: URL) -> CGImage? {
    guard let data = try? Data(contentsOf: url),
          let src = CGImageSourceCreateWithData(data as CFData, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
        return nil
    }
    return img
}

func tightAlphaBounds(of image: CGImage, threshold: UInt8 = 8) -> CGRect {
    let w = image.width
    let h = image.height
    let bytesPerPixel = 4
    let bytesPerRow = w * bytesPerPixel
    var pixels = [UInt8](repeating: 0, count: h * bytesPerRow)
    let cs = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: &pixels,
        width: w,
        height: h,
        bitsPerComponent: 8,
        bytesPerRow: bytesPerRow,
        space: cs,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        return CGRect(x: 0, y: 0, width: w, height: h)
    }
    ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))

    var minX = w
    var minY = h
    var maxX = -1
    var maxY = -1
    for y in 0..<h {
        let rowOffset = y * bytesPerRow
        for x in 0..<w {
            let alpha = pixels[rowOffset + x * 4 + 3]
            if alpha > threshold {
                if x < minX { minX = x }
                if x > maxX { maxX = x }
                if y < minY { minY = y }
                if y > maxY { maxY = y }
            }
        }
    }
    if maxX < minX || maxY < minY {
        return CGRect(x: 0, y: 0, width: w, height: h)
    }
    return CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1)
}

func renderNormalizedPNG(cropped: CGImage, pixelSize: Int, flipHorizontal: Bool = false) -> Data? {
    let size = CGFloat(pixelSize)
    let pad = size * 0.06
    let maxRect = CGRect(x: pad, y: pad, width: size - pad * 2, height: size - pad * 2)

    let cw = CGFloat(cropped.width)
    let ch = CGFloat(cropped.height)
    let scale = min(maxRect.width / max(1, cw), maxRect.height / max(1, ch))
    let drawW = cw * scale
    let drawH = ch * scale
    let dst = CGRect(
        x: (size - drawW) / 2.0,
        y: (size - drawH) / 2.0,
        width: drawW,
        height: drawH
    )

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
    ctx.clear(CGRect(x: 0, y: 0, width: size, height: size))
    ctx.interpolationQuality = .high
    if flipHorizontal {
        ctx.translateBy(x: size, y: 0)
        ctx.scaleBy(x: -1, y: 1)
    }
    ctx.draw(cropped, in: dst)
    NSGraphicsContext.restoreGraphicsState()

    return rep.representation(using: .png, properties: [:])
}

func contentsJSON(assetName: String, odrTag: String) -> String {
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
      },
      "properties" : {
        "on-demand-resource-tags" : [
          "\(odrTag)"
        ]
      }
    }
    """
}

let folderContentsJSON = """
{
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
"""

func renderContactSheet(config: RegionConfig, level: String, signs: [SignMeta], renderedImages: [String: CGImage]) throws {
    let cols = 4
    let rows = 4
    let cellW: CGFloat = 310
    let cellH: CGFloat = 340
    let headerH: CGFloat = 60
    let pad: CGFloat = 20
    let sheetW = Int(pad * 2 + CGFloat(cols) * cellW)
    let sheetH = Int(headerH + pad * 2 + CGFloat(rows) * cellH)

    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: sheetW,
        pixelsHigh: sheetH,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { fatalError("Cannot allocate contact sheet") }

    NSGraphicsContext.saveGraphicsState()
    guard let nsCtx = NSGraphicsContext(bitmapImageRep: rep) else {
        NSGraphicsContext.restoreGraphicsState()
        fatalError("Cannot create contact sheet graphics context")
    }
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext

    ctx.setFillColor(NSColor(calibratedWhite: 0.92, alpha: 1.0).cgColor)
    ctx.fill(CGRect(x: 0, y: 0, width: sheetW, height: sheetH))

    let titleAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 28, weight: .bold),
        .foregroundColor: NSColor(calibratedWhite: 0.12, alpha: 1.0)
    ]
    NSAttributedString(string: "\(config.displayName) Traffic Signs — \(level.uppercased()) (\(signs.count))", attributes: titleAttrs)
        .draw(at: NSPoint(x: pad, y: CGFloat(sheetH) - headerH + 14))

    for (idx, sign) in signs.enumerated() {
        let r = idx / cols
        let c = idx % cols
        let x = pad + CGFloat(c) * cellW
        let y = CGFloat(sheetH) - headerH - pad - CGFloat(r + 1) * cellH

        let cardRect = CGRect(x: x + 8, y: y + 8, width: cellW - 16, height: cellH - 16)
        let cardPath = CGPath(roundedRect: cardRect, cornerWidth: 12, cornerHeight: 12, transform: nil)
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.addPath(cardPath)
        ctx.fillPath()
        ctx.setStrokeColor(NSColor(calibratedWhite: 0.78, alpha: 1.0).cgColor)
        ctx.setLineWidth(1.5)
        ctx.addPath(cardPath)
        ctx.strokePath()

        let imgBox = CGRect(x: cardRect.midX - 110, y: cardRect.maxY - 234, width: 220, height: 220)
        ctx.saveGState()
        ctx.clip(to: imgBox)
        let sq: CGFloat = 16
        var yy = imgBox.minY
        var rowFlip = 0
        while yy < imgBox.maxY {
            var xx = imgBox.minX
            var colFlip = rowFlip
            while xx < imgBox.maxX {
                ctx.setFillColor((colFlip % 2 == 0 ? NSColor(calibratedWhite: 0.96, alpha: 1) : NSColor(calibratedWhite: 0.89, alpha: 1)).cgColor)
                ctx.fill(CGRect(x: xx, y: yy, width: sq, height: sq))
                xx += sq
                colFlip += 1
            }
            yy += sq
            rowFlip += 1
        }
        ctx.restoreGState()

        if let cg = renderedImages[sign.key] {
            ctx.interpolationQuality = .high
            ctx.draw(cg, in: imgBox)
        }

        let para = NSMutableParagraphStyle()
        para.alignment = .center
        para.lineBreakMode = .byTruncatingTail

        let keyAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 12, weight: .semibold),
            .foregroundColor: NSColor(calibratedRed: 0.12, green: 0.25, blue: 0.55, alpha: 1.0),
            .paragraphStyle: para
        ]
        let ansAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 14, weight: .medium),
            .foregroundColor: NSColor(calibratedWhite: 0.10, alpha: 1.0),
            .paragraphStyle: para
        ]

        let keyRect = CGRect(x: cardRect.minX + 8, y: cardRect.minY + 46, width: cardRect.width - 16, height: 20)
        let ansRect = CGRect(x: cardRect.minX + 8, y: cardRect.minY + 8, width: cardRect.width - 16, height: 38)
        NSAttributedString(string: sign.key, attributes: keyAttrs).draw(in: keyRect)
        NSAttributedString(string: sign.englishAnswer, attributes: ansAttrs).draw(in: ansRect)
    }

    NSGraphicsContext.restoreGraphicsState()
    guard let png = rep.representation(using: .png, properties: [:]) else {
        fatalError("Failed to encode contact sheet for \(config.code) \(level)")
    }
    let outURL = scratchDir.appendingPathComponent("contact_sheet_\(config.code)_\(level).png")
    try png.write(to: outURL)
    print("Wrote contact sheet: \(outURL.path)")
}

func buildRegion(_ code: String) throws {
    guard let config = regionsByCode[code] else {
        fatalError("Unknown region: \(code)")
    }
    let manifestURL = repoRoot.appendingPathComponent("scripts/\(config.manifestName)")
    let manifest = try JSONDecoder().decode([String: SourceEntry].self, from: Data(contentsOf: manifestURL))
    let outRoot = repoRoot.appendingPathComponent("Imagea/AssetsV2.xcassets/\(config.folderName)")
    try fm.createDirectory(at: outRoot, withIntermediateDirectories: true)

    let folderContentsURL = outRoot.appendingPathComponent("Contents.json")
    if !fm.fileExists(atPath: folderContentsURL.path) {
        try folderContentsJSON.write(to: folderContentsURL, atomically: true, encoding: .utf8)
    }

    let fallback = code == "eu" ? ["trafficSignsStorage"] : []
    let allSigns: [SignMeta]
    if let parsed = parseSignMetadataFromSwift(marker: config.swiftBlockMarker, fallbackMarkers: fallback) {
        allSigns = parsed
    } else {
        allSigns = try parseSignMetadataFromManifest(manifestURL: manifestURL)
    }

    guard allSigns.count == 96 else {
        fatalError("Expected 96 signs for region \(code), found \(allSigns.count)")
    }

    var renderedImages: [String: CGImage] = [:]
    let regionRawDir = rawRoot.appendingPathComponent(code)

    for sign in allSigns {
        guard let entry = manifest[sign.key] else {
            fatalError("[\(code)] Missing manifest entry for \(sign.key)")
        }
        let dir = outRoot.appendingPathComponent("\(sign.key).imageset")
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)

        try contentsJSON(assetName: sign.key, odrTag: config.odrTag).write(
            to: dir.appendingPathComponent("Contents.json"),
            atomically: true,
            encoding: .utf8
        )

        let path2x = dir.appendingPathComponent("\(sign.key)@2x.png")
        let path3x = dir.appendingPathComponent("\(sign.key)@3x.png")

        if retagOnly && fm.fileExists(atPath: path2x.path) && fm.fileExists(atPath: path3x.path) {
            continue
        }

        let flipH = entry.flip_horizontal ?? false
        var rawURL = regionRawDir.appendingPathComponent("\(sign.key).png")
        if !fm.fileExists(atPath: rawURL.path) && code == "eu" {
            rawURL = rawRoot.appendingPathComponent("\(sign.key).png")
        }
        guard let raw = loadCGImage(from: rawURL) else {
            fatalError("[\(code)] Failed to load raw PNG for \(sign.key) at \(rawURL.path)")
        }
        let bounds = tightAlphaBounds(of: raw)
        guard let cropped = raw.cropping(to: bounds) else {
            fatalError("[\(code)] Failed to crop \(sign.key) with bounds \(bounds)")
        }

        guard let data2x = renderNormalizedPNG(cropped: cropped, pixelSize: 440, flipHorizontal: flipH),
              let data3x = renderNormalizedPNG(cropped: cropped, pixelSize: 660, flipHorizontal: flipH) else {
            fatalError("[\(code)] Failed to render normalized PNGs for \(sign.key)")
        }
        try data2x.write(to: path2x)
        try data3x.write(to: path3x)

        if let normCG = loadCGImage(from: path2x) {
            renderedImages[sign.key] = normCG
        }
    }

    if retagOnly {
        print("[\(code)] Re-tagged \(allSigns.count) imagesets with ODR tag '\(config.odrTag)' in \(outRoot.path)")
        return
    }

    print("[\(code)] Built \(allSigns.count) traffic sign imagesets (tag: \(config.odrTag)) in \(outRoot.path)")
    let levels = ["beginner", "easy", "medium", "hard", "ultimate", "godlike"]
    for level in levels {
        let subset = allSigns.filter { $0.level == level }
        try renderContactSheet(config: config, level: level, signs: subset, renderedImages: renderedImages)
    }
}

for code in selectedRegions {
    try buildRegion(code)
}
