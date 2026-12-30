#!/usr/bin/env swift
import Foundation
import AppKit
import CoreGraphics

// Exact 203-country list from QuestionGenerator.swift
let allCountries: [String] = [
    "People's Republic of China", "India", "United States", "Indonesia", "Brazil", "Pakistan", "Nigeria", "Russia", "Japan", "Mexico",
    "Philippines", "Vietnam", "Germany", "Egypt", "Ethiopia", "Iran", "Turkey", "France", "United Kingdom", "Italy",
    "South Africa", "South Korea", "Spain", "Colombia", "Poland", "Australia", "Austria", "Belgium", "Bosnia and Herzegovina", "Chile",
    "Croatia", "Cuba", "Cyprus", "Czech Republic", "Estonia", "Finland", "Hungary", "Iceland", "Iraq", "Ireland",
    "Israel", "Luxembourg", "Macedonia", "Portugal", "Slovakia", "Slovenia", "Ukraine", "Vatican City", "Zimbabwe", "Sudan",
    "Algeria", "Canada", "Morocco", "Abkhazia", "Afghanistan", "Albania", "Andorra", "Angola", "Antigua and Barbuda", "Argentina",
    "Armenia", "Azerbaijan", "Bahamas", "Bahrain", "Bangladesh", "Barbados", "Belarus", "Belize", "Benin", "Bhutan",
    "Bolivia", "Botswana", "Brunei", "Bulgaria", "Burkina Faso", "Burundi", "Cambodia", "Cameroon", "Cape Verde", "Central African Republic",
    "Chad", "Comoros", "Costa Rica", "Cote d'Ivoire", "Democratic Republic of the Congo", "Denmark", "Djibouti", "Dominica", "Dominican Republic", "East Timor",
    "Ecuador", "El Salvador", "Equatorial Guinea", "Eritrea", "Federated States of Micronesia", "Fiji", "Gabon", "Gambia", "Georgia", "Ghana",
    "Greece", "Grenada", "Guatemala", "Guinea", "Guinea-Bissau", "Guyana", "Haiti", "Honduras", "Jamaica", "Jordan",
    "Kazakhstan", "Kenya", "Kiribati", "Kosovo", "Kuwait", "Kyrgyzstan", "Laos", "Latvia", "Lebanon", "Lesotho",
    "Liberia", "Libya", "Liechtenstein", "Lithuania", "Madagascar", "Malawi", "Malaysia", "Maldives", "Mali", "Malta",
    "Marshall Islands", "Mauritania", "Mauritius", "Moldova", "Monaco", "Mongolia", "Montenegro", "Mozambique", "Myanmar", "Nagorno-Karabakh",
    "Namibia", "Nauru", "Nepal", "Netherlands", "New Zealand", "Nicaragua", "Niger", "North Korea", "Norway", "Oman",
    "Palau", "Palestine", "Panama", "Papua New Guinea", "Paraguay", "Peru", "Qatar", "Republic of China", "Republic of the Congo", "Romania",
    "Rwanda", "Saint Kitts and Nevis", "Saint Lucia", "Saint Vincent and the Grenadines", "Samoa", "San Marino", "Sao Tome and Principe", "Saudi Arabia", "Senegal", "Serbia",
    "Seychelles", "Sierra Leone", "Singapore", "Solomon Islands", "Somalia", "Somaliland", "South Ossetia", "Sri Lanka", "Suriname", "Swaziland",
    "Sweden", "Switzerland", "Syria", "Tajikistan", "Tanzania", "Thailand", "Togo", "Tonga", "Transnistria", "Trinidad and Tobago",
    "Tunisia", "Turkish Republic of Northern Cyprus", "Turkmenistan", "Tuvalu", "Uganda", "United Arab Emirates", "Uruguay", "Uzbekistan", "Vanuatu", "Venezuela",
    "Western Sahara", "Yemen", "Zambia"
]

struct Feature {
    let props: [String: Any]
    let rings: [[(Double, Double)]] // array of polygons, we store outer rings only for bounding & simplify; full multiPolygon as [[[ (Double, Double) ]]]
    let polygons: [[[(Double, Double)]]]
}

func loadFeatures(path: String) -> [Feature] {
    let url = URL(fileURLWithPath: path)
    let data = try! Data(contentsOf: url)
    let json = try! JSONSerialization.jsonObject(with: data) as! [String: Any]
    let feats = json["features"] as! [[String: Any]]
    var out: [Feature] = []
    for f in feats {
        guard let props = f["properties"] as? [String: Any],
              let geom = f["geometry"] as? [String: Any],
              let gType = geom["type"] as? String else { continue }
        var polys: [[[(Double, Double)]]] = []
        if gType == "Polygon", let coords = geom["coordinates"] as? [[[NSNumber]]] {
            polys.append(coords.map { ring in ring.map { ($0[0].doubleValue, $0[1].doubleValue) } })
        } else if gType == "MultiPolygon", let mcoords = geom["coordinates"] as? [[[[NSNumber]]]] {
            for p in mcoords {
                polys.append(p.map { ring in ring.map { ($0[0].doubleValue, $0[1].doubleValue) } })
            }
        }
        out.append(Feature(props: props, rings: [], polygons: polys))
    }
    return out
}

func ringArea(_ ring: [(Double, Double)]) -> Double {
    guard ring.count >= 3 else { return 0 }
    var sum = 0.0
    for i in 0..<ring.count {
        let j = (i + 1) % ring.count
        sum += ring[i].0 * ring[j].1 - ring[j].0 * ring[i].1
    }
    return abs(sum) * 0.5
}

func ringCentroid(_ ring: [(Double, Double)]) -> (Double, Double) {
    guard !ring.isEmpty else { return (0, 0) }
    var sx = 0.0, sy = 0.0
    for p in ring { sx += p.0; sy += p.1 }
    return (sx / Double(ring.count), sy / Double(ring.count))
}

let prefer10mSet: Set<String> = [
    "Andorra", "Antigua and Barbuda", "Bahrain", "Barbados", "Brunei", "Cape Verde",
    "Comoros", "Cyprus", "Dominica", "Federated States of Micronesia", "Grenada",
    "Kiribati", "Liechtenstein", "Luxembourg", "Maldives", "Malta", "Marshall Islands",
    "Mauritius", "Monaco", "Nauru", "Palau", "Palestine", "Saint Kitts and Nevis",
    "Saint Lucia", "Saint Vincent and the Grenadines", "Samoa", "San Marino",
    "Sao Tome and Principe", "Seychelles", "Singapore", "Tonga", "Tuvalu", "Vatican City"
]

enum SourceTag { case c50, c10, sub50, sub50_sua3, brk50 }

let explicitMapping: [String: (String, SourceTag)] = [
    "People's Republic of China": ("China", .c50),
    "Republic of China": ("Taiwan", .c50),
    "United States": ("United States of America", .c50),
    "Cote d'Ivoire": ("Ivory Coast", .c50),
    "Swaziland": ("eSwatini", .c50),
    "Macedonia": ("North Macedonia", .c50),
    "East Timor": ("Timor-Leste", .c50),
    "Federated States of Micronesia": ("Federated States of Micronesia", .c10),
    "Vatican City": ("Vatican", .c10),
    "Turkish Republic of Northern Cyprus": ("Northern Cyprus", .c50),
    "Nagorno-Karabakh": ("Artsakh", .brk50),
    "South Ossetia": ("South Ossetia", .brk50),
    "Abkhazia": ("Abkhazia", .brk50),
    "Transnistria": ("Transnistria", .brk50),
    "Somaliland": ("Somaliland", .c50),
    "Czech Republic": ("Czechia", .c50),
    "Bahamas": ("The Bahamas", .c50),
    "Gambia": ("The Gambia", .c50),
    "Cape Verde": ("Cabo Verde", .c50),
    "Sao Tome and Principe": ("São Tomé and Principe", .c10),
    "Dominican Republic": ("Dominican Rep.", .c50),
    "Central African Republic": ("Central African Rep.", .c50),
    "Equatorial Guinea": ("Eq. Guinea", .c50),
    "Bosnia and Herzegovina": ("Bosnia and Herz.", .c50),
    "Solomon Islands": ("Solomon Is.", .c50),
    "Marshall Islands": ("Marshall Is.", .c10),
    "Antigua and Barbuda": ("Antigua and Barb.", .c10),
    "Saint Kitts and Nevis": ("St. Kitts and Nevis", .c10),
    "Saint Vincent and the Grenadines": ("St. Vin. and Gren.", .c10),
    "France": ("FXX", .sub50_sua3),
    "Denmark": ("DNK", .sub50_sua3),
    "Netherlands": ("NLD", .sub50_sua3),
    "Norway": ("NOR", .sub50_sua3)
]

print("Loading GeoJSON datasets...")
let c50 = loadFeatures(path: "/tmp/ne_geo/ne_50m_admin_0_countries.geojson")
let c10 = loadFeatures(path: "/tmp/ne_geo/ne_10m_admin_0_countries.geojson")
let sub50 = loadFeatures(path: "/tmp/ne_geo/ne_50m_admin_0_map_subunits.geojson")
let brk50 = loadFeatures(path: "/tmp/ne_geo/ne_50m_admin_0_breakaway_disputed_areas.geojson")

func matchesName(_ f: Feature, _ target: String) -> Bool {
    for k in ["ADMIN", "NAME", "NAME_LONG", "BRK_NAME", "SUBUNIT"] {
        if let v = f.props[k] as? String, v == target { return true }
    }
    return false
}

func findFeature(for country: String) -> Feature? {
    if let (target, tag) = explicitMapping[country] {
        switch tag {
        case .c50: return c50.first { matchesName($0, target) }
        case .c10: return c10.first { matchesName($0, target) }
        case .sub50: return sub50.first { matchesName($0, target) }
        case .sub50_sua3: return sub50.first { ($0.props["SU_A3"] as? String) == target }
        case .brk50: return brk50.first { matchesName($0, target) }
        }
    }
    if prefer10mSet.contains(country), let f = c10.first(where: { matchesName($0, country) }) {
        return f
    }
    return c50.first(where: { matchesName($0, country) })
        ?? c10.first(where: { matchesName($0, country) })
        ?? sub50.first(where: { matchesName($0, country) })
        ?? brk50.first(where: { matchesName($0, country) })
}

let archipelagoSet: Set<String> = [
    "Indonesia", "Philippines", "Japan", "Bahamas", "Maldives", "Cape Verde",
    "Comoros", "Fiji", "Solomon Islands", "Vanuatu", "Seychelles", "Tonga",
    "Samoa", "Federated States of Micronesia", "Marshall Islands", "Kiribati",
    "Palau", "Tuvalu", "New Zealand", "Antigua and Barbuda", "Saint Kitts and Nevis",
    "Saint Vincent and the Grenadines", "Trinidad and Tobago", "Sao Tome and Principe",
    "United Kingdom", "Greece", "Denmark", "United States"
]

func unwrapLon(_ lon: Double, refLon: Double) -> Double {
    var x = lon
    while x - refLon > 180.0 { x -= 360.0 }
    while x - refLon < -180.0 { x += 360.0 }
    return x
}

func renderSilhouette(country: String, feature: Feature, pixelSize: Int) -> Data? {
    var polys = feature.polygons
    guard !polys.isEmpty else { return nil }

    // Country-specific geographic filtering to keep iconic silhouettes legible
    polys = polys.filter { poly in
        guard let outer = poly.first, !outer.isEmpty else { return false }
        let (lon, lat) = ringCentroid(outer)
        switch country {
        case "United States":
            // Keep contiguous 48 + Alaska; drop Hawaii/Pacific territories which stretch bounding box across ocean
            return lon > -172 && lon < -64 && lat > 24 && lat < 72
        case "Chile":
            return lon > -80 // exclude Easter Island
        case "Ecuador":
            return lon > -82 // exclude Galapagos
        case "Australia":
            return lon > 110 && lon < 156 && lat > -45 && lat < -9 // exclude Macquarie/Christmas/Cocos
        case "New Zealand":
            return lon > 164 || lon < -175 // close archipelago without far subantarctic islands if needed
        case "Portugal":
            return lon > -11 // mainland Portugal without distant Azores/Madeira
        case "Spain":
            return lon > -10 && lat > 35 // Iberian Spain + Balearics without distant Canaries
        case "Russia":
            return lat > 40 && (lon > 18 || lon < -160) // drop tiny Kaliningrad? Actually Kaliningrad is tiny and right next to Poland, totally fine! Keep Chukotka!
        case "South Africa":
            return lat > -36 // exclude Prince Edward Islands
        default:
            return true
        }
    }
    if polys.isEmpty { polys = feature.polygons }

    // Identify largest polygon to determine reference lon & centroid
    var maxArea = -1.0
    var refLon = 0.0
    var refLat = 0.0
    for poly in polys {
        if let outer = poly.first {
            let a = ringArea(outer)
            if a > maxArea {
                maxArea = a
                let c = ringCentroid(outer)
                refLon = c.0
                refLat = c.1
            }
        }
    }

    // For non-archipelagos, filter distant tiny islands (> 15 deg from ref center if area < 2% of mainland)
    let isArchipelago = archipelagoSet.contains(country)
    let filteredPolys = polys.filter { poly in
        guard let outer = poly.first else { return false }
        let a = ringArea(outer)
        let c = ringCentroid(outer)
        let dLon = abs(unwrapLon(c.0, refLon: refLon) - refLon)
        let dLat = abs(c.1 - refLat)
        if !isArchipelago && (dLon > 15.0 || dLat > 15.0) && a < maxArea * 0.05 {
            return false
        }
        return true
    }
    let activePolys = filteredPolys.isEmpty ? polys : filteredPolys

    let cosLat = max(0.35, cos(refLat * Double.pi / 180.0))

    // Unwrap and project to planar (x, y)
    let projectedPolys: [[[(Double, Double)]]] = activePolys.map { poly in
        poly.map { ring in
            ring.map { pt in
                let ulon = unwrapLon(pt.0, refLon: refLon)
                return ((ulon - refLon) * cosLat, pt.1)
            }
        }
    }

    var minX = Double.greatestFiniteMagnitude, maxX = -Double.greatestFiniteMagnitude
    var minY = Double.greatestFiniteMagnitude, maxY = -Double.greatestFiniteMagnitude
    for poly in projectedPolys {
        for ring in poly {
            for (x, y) in ring {
                if x < minX { minX = x }
                if x > maxX { maxX = x }
                if y < minY { minY = y }
                if y > maxY { maxY = y }
            }
        }
    }

    let spanX = max(1e-6, maxX - minX)
    let spanY = max(1e-6, maxY - minY)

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

    let size = CGFloat(pixelSize)
    let pad = size * 0.08
    let drawW = size - pad * 2
    let drawH = size - pad * 2
    let scale = min(drawW / CGFloat(spanX), drawH / CGFloat(spanY))
    let usedW = CGFloat(spanX) * scale
    let usedH = CGFloat(spanY) * scale
    let offsetX = (size - usedW) / 2.0
    let offsetY = (size - usedH) / 2.0

    let path = CGMutablePath()
    for poly in projectedPolys {
        for ring in poly {
            guard ring.count >= 3 else { continue }
            for (idx, pt) in ring.enumerated() {
                let px = offsetX + CGFloat(pt.0 - minX) * scale
                let py = offsetY + CGFloat(pt.1 - minY) * scale
                if idx == 0 { path.move(to: CGPoint(x: px, y: py)) }
                else { path.addLine(to: CGPoint(x: px, y: py)) }
            }
            path.closeSubpath()
        }
    }

    ctx.setFillColor(NSColor.black.cgColor)
    ctx.addPath(path)
    ctx.fillPath(using: .evenOdd)

    // For fragmented island nations (Maldives, Kiribati, Tuvalu, Micronesia, etc.), add crisp outline boost so tiny islands stay visible
    if isArchipelago || maxX - minX < 0.05 {
        ctx.setStrokeColor(NSColor.black.cgColor)
        ctx.setLineWidth(max(1.5, size * 0.008))
        ctx.setLineJoin(.round)
        ctx.addPath(path)
        ctx.strokePath()
    }

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

func templateContentsJSON(assetName: String) -> String {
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
        "template-rendering-intent" : "template"
      }
    }
    """
}

let fm = FileManager.default
let outRoot = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("Imagea/AssetsV2.xcassets/Silhouettes")
try fm.createDirectory(at: outRoot, withIntermediateDirectories: true)

var count = 0
for country in allCountries {
    guard let feat = findFeature(for: country) else {
        fatalError("No GeoJSON feature found for \(country)")
    }
    let assetName = "silhouette_\(country.replacingOccurrences(of: " ", with: "_"))"
    let dir = outRoot.appendingPathComponent("\(assetName).imageset")
    try fm.createDirectory(at: dir, withIntermediateDirectories: true)

    guard let data2x = renderSilhouette(country: country, feature: feat, pixelSize: 440),
          let data3x = renderSilhouette(country: country, feature: feat, pixelSize: 660) else {
        fatalError("Failed to render silhouette for \(country)")
    }
    try data2x.write(to: dir.appendingPathComponent("\(assetName)@2x.png"))
    try data3x.write(to: dir.appendingPathComponent("\(assetName)@3x.png"))
    try templateContentsJSON(assetName: assetName).write(to: dir.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
    count += 1
}
print("Generated \(count) template silhouette imagesets in \(outRoot.path)")
