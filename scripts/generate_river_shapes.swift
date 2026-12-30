#!/usr/bin/env swift
import Foundation
import AppKit
import CoreGraphics

// MARK: - GeoJSON Models

struct CountryPolygon {
    let name: String
    let polygons: [[[(Double, Double)]]] // [polygon][ring][(lon, lat)]
    let bbox: (minLon: Double, minLat: Double, maxLon: Double, maxLat: Double)
}

struct RiverFeature {
    let name: String
    let nameEn: String
    let nameAlt: String
    let lines: [[(Double, Double)]]
    let bbox: (minLon: Double, minLat: Double, maxLon: Double, maxLat: Double)
    let sourceFile: String
}

struct RiverSpec {
    let id: String              // matches "river_shape_<id>"
    let names: [String]         // exact normalized `name`/`name_en` candidates
    let altNames: [String]      // fallback `name_alt` candidates (only used if `names` yields 0)
    let bbox: (Double, Double, Double, Double) // (minLon, minLat, maxLon, maxLat)
    let clipLine: ((Double, Double)) -> Bool   // optional point-level filter
    let sourceHint: (Double, Double)?          // (lon, lat) closest to headwaters; nil if disputed/multi-source
    let minSpanDeg: Double                     // minimum geographic span for recognizable context

    init(
        _ id: String,
        names: [String],
        altNames: [String] = [],
        bbox: (Double, Double, Double, Double),
        clip: @escaping ((Double, Double)) -> Bool = { _ in true },
        sourceHint: (Double, Double)? = nil,
        minSpanDeg: Double = 4.0
    ) {
        self.id = id
        self.names = names
        self.altNames = altNames
        self.bbox = bbox
        self.clipLine = clip
        self.sourceHint = sourceHint
        self.minSpanDeg = minSpanDeg
    }
}

func normalize(_ s: String) -> String {
    let folded = s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
    return folded
        .components(separatedBy: .whitespacesAndNewlines)
        .filter { !$0.isEmpty }
        .joined(separator: " ")
}

func computeBBox(_ lines: [[(Double, Double)]]) -> (Double, Double, Double, Double) {
    var minX = Double.greatestFiniteMagnitude
    var minY = Double.greatestFiniteMagnitude
    var maxX = -Double.greatestFiniteMagnitude
    var maxY = -Double.greatestFiniteMagnitude
    for line in lines {
        for (x, y) in line {
            if x < minX { minX = x }
            if y < minY { minY = y }
            if x > maxX { maxX = x }
            if y > maxY { maxY = y }
        }
    }
    return (minX, minY, maxX, maxY)
}

func bboxIntersects(_ a: (Double, Double, Double, Double), _ b: (Double, Double, Double, Double)) -> Bool {
    return !(a.2 < b.0 || a.0 > b.2 || a.3 < b.1 || a.1 > b.3)
}

func loadCountries(path: String) -> [CountryPolygon] {
    let data = try! Data(contentsOf: URL(fileURLWithPath: path))
    let json = try! JSONSerialization.jsonObject(with: data) as! [String: Any]
    let feats = json["features"] as! [[String: Any]]
    var out: [CountryPolygon] = []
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
        guard !polys.isEmpty else { continue }
        let flat = polys.flatMap { $0 }
        let bb = computeBBox(flat)
        let nm = (props["ADMIN"] as? String) ?? (props["NAME"] as? String) ?? ""
        out.append(CountryPolygon(name: nm, polygons: polys, bbox: bb))
    }
    return out
}

func loadRivers(paths: [String]) -> [RiverFeature] {
    var out: [RiverFeature] = []
    for path in paths {
        let fname = URL(fileURLWithPath: path).lastPathComponent
        let data = try! Data(contentsOf: URL(fileURLWithPath: path))
        let json = try! JSONSerialization.jsonObject(with: data) as! [String: Any]
        let feats = json["features"] as! [[String: Any]]
        for f in feats {
            guard let props = f["properties"] as? [String: Any],
                  let geom = f["geometry"] as? [String: Any],
                  let gType = geom["type"] as? String else { continue }
            var lines: [[(Double, Double)]] = []
            if gType == "LineString", let coords = geom["coordinates"] as? [[NSNumber]] {
                lines.append(coords.map { ($0[0].doubleValue, $0[1].doubleValue) })
            } else if gType == "MultiLineString", let mcoords = geom["coordinates"] as? [[[NSNumber]]] {
                for l in mcoords {
                    lines.append(l.map { ($0[0].doubleValue, $0[1].doubleValue) })
                }
            }
            guard !lines.isEmpty else { continue }
            let nm = (props["name"] as? String) ?? ""
            let en = (props["name_en"] as? String) ?? ""
            let alt = (props["name_alt"] as? String) ?? ""
            out.append(RiverFeature(
                name: normalize(nm),
                nameEn: normalize(en),
                nameAlt: alt,
                lines: lines,
                bbox: computeBBox(lines),
                sourceFile: fname
            ))
        }
    }
    return out
}

func splitAndClip(lines: [[(Double, Double)]], keep: ((Double, Double)) -> Bool) -> [[(Double, Double)]] {
    var result: [[(Double, Double)]] = []
    for line in lines {
        var current: [(Double, Double)] = []
        for pt in line {
            if keep(pt) {
                current.append(pt)
            } else {
                if current.count >= 2 { result.append(current) }
                current = []
            }
        }
        if current.count >= 2 { result.append(current) }
    }
    return result
}

func distSq(_ a: (Double, Double), _ b: (Double, Double)) -> Double {
    let dx = a.0 - b.0
    let dy = a.1 - b.1
    return dx * dx + dy * dy
}

func closestEndpoint(in lines: [[(Double, Double)]], to target: (Double, Double)) -> (Double, Double)? {
    var bestPt: (Double, Double)?
    var bestD = Double.greatestFiniteMagnitude
    for line in lines {
        guard let first = line.first, let last = line.last else { continue }
        for pt in [first, last] {
            let d = distSq(pt, target)
            if d < bestD {
                bestD = d
                bestPt = pt
            }
        }
    }
    return bestPt
}

// MARK: - All 96 River Specifications

let riverSpecs: [RiverSpec] = [
    // Beginner (16)
    RiverSpec("nile", names: ["nile", "el bahr el abyad", "bahr el jebel", "albert nile", "victoria nile"], bbox: (29, -1, 35, 32), sourceHint: nil, minSpanDeg: 8.0),
    RiverSpec("amazon", names: ["amazonas", "amazon", "solimoes", "maranon", "ucayali"], bbox: (-76, -10, -48, 2), sourceHint: (-71.7, -15.5), minSpanDeg: 8.0),
    RiverSpec("danube", names: ["danube", "donau"], bbox: (7, 42, 31, 50), sourceHint: (8.15, 47.95), minSpanDeg: 6.0),
    RiverSpec("rhine", names: ["rhine", "rhein", "rhin"], bbox: (4, 46, 10.5, 52.8), sourceHint: (8.67, 46.63), minSpanDeg: 5.0),
    RiverSpec("vistula", names: ["vistula", "wisla"], bbox: (18, 49.4, 22.5, 54.6), sourceHint: (19.0, 49.6), minSpanDeg: 4.5),
    RiverSpec("oder", names: ["oder", "odra"], bbox: (13.8, 49.4, 19.0, 54.0), sourceHint: (17.5, 49.6), minSpanDeg: 4.0),
    RiverSpec("elbe", names: ["elbe", "labe"], bbox: (8.5, 49.8, 16.2, 54.1), sourceHint: (15.5, 50.8), minSpanDeg: 4.5),
    RiverSpec("thames", names: ["thames"], bbox: (-2.5, 51.2, 1.2, 52.3), sourceHint: (-2.0, 51.7), minSpanDeg: 4.0),
    RiverSpec("seine", names: ["seine"], bbox: (0.0, 47.4, 5.2, 49.7), sourceHint: (4.7, 47.5), minSpanDeg: 4.5),
    RiverSpec("mississippi", names: ["mississippi"], bbox: (-96, 28.8, -88.5, 48.0), sourceHint: (-95.2, 47.2), minSpanDeg: 8.0),
    RiverSpec("volga", names: ["volga"], bbox: (32, 45.5, 50.5, 59.5), sourceHint: (32.5, 57.2), minSpanDeg: 8.0),
    RiverSpec("yangtze", names: ["yangtze", "chang jiang", "jinsha"], bbox: (90, 25, 122.5, 35.5), sourceHint: (91.0, 33.4), minSpanDeg: 10.0),
    RiverSpec("yellow", names: ["huang", "huang he", "yellow"], bbox: (95, 32, 120.0, 41.5), sourceHint: (96.0, 34.8), minSpanDeg: 10.0),
    RiverSpec("ganges", names: ["ganges", "ganga", "padma"], bbox: (77.5, 21.8, 91.2, 31.2), sourceHint: (79.0, 30.9), minSpanDeg: 7.0),
    RiverSpec("po", names: ["po"], bbox: (6.8, 44.5, 12.8, 45.5), sourceHint: (7.1, 44.7), minSpanDeg: 4.5),
    RiverSpec("tiber", names: ["tevere", "tiber"], bbox: (11.8, 41.6, 13.0, 43.9), sourceHint: (12.1, 43.8), minSpanDeg: 4.0),

    // Easy (16)
    RiverSpec("missouri", names: ["missouri"], bbox: (-113, 38.4, -89.8, 49.0), sourceHint: (-111.5, 45.9), minSpanDeg: 8.0),
    RiverSpec("loire", names: ["loire"], bbox: (-2.5, 44.7, 4.5, 48.1), sourceHint: (4.2, 44.8), minSpanDeg: 5.0),
    RiverSpec("rhone", names: ["rhone"], bbox: (4.4, 43.2, 8.6, 46.7), sourceHint: (8.4, 46.6), minSpanDeg: 4.5),
    RiverSpec("tagus", names: ["tajo", "tejo", "tagus"], bbox: (-9.6, 38.5, -1.5, 40.8), sourceHint: (-1.7, 40.3), minSpanDeg: 5.0),
    RiverSpec("ebro", names: ["ebro"], bbox: (-4.5, 40.6, 1.1, 43.2), sourceHint: (-4.2, 43.0), minSpanDeg: 4.5),
    RiverSpec("douro", names: ["duero", "douro"], bbox: (-9.0, 40.8, -2.2, 42.2), sourceHint: (-2.8, 42.0), minSpanDeg: 5.0),
    RiverSpec("dnieper", names: ["dnepr", "dnipro", "dnieper"], bbox: (29.8, 46.4, 35.6, 56.2), sourceHint: (33.7, 55.9), minSpanDeg: 6.0),
    RiverSpec("don", names: ["don"], bbox: (38.0, 46.9, 44.5, 54.2), sourceHint: (38.3, 54.0), minSpanDeg: 6.0),
    RiverSpec("tigris", names: ["tigris", "dicle"], bbox: (39.5, 30.5, 48.5, 38.6), sourceHint: (39.8, 38.4), minSpanDeg: 6.0),
    RiverSpec("euphrates", names: ["euphrates", "firat"], bbox: (37.5, 30.5, 48.5, 40.4), sourceHint: (41.3, 40.2), minSpanDeg: 6.0),
    RiverSpec("indus", names: ["indus"], bbox: (66.5, 23.8, 82.0, 36.2), sourceHint: (81.5, 31.3), minSpanDeg: 7.0),
    RiverSpec("mekong", names: ["mekong", "lancang"], bbox: (93.5, 9.5, 107.0, 34.0), sourceHint: (94.0, 33.2), minSpanDeg: 8.0),
    RiverSpec("congo", names: ["congo", "lualaba"], bbox: (12.0, -11.5, 29.0, 3.0), sourceHint: nil, minSpanDeg: 8.0),
    RiverSpec("niger", names: ["niger"], bbox: (-11.0, 4.5, 15.0, 17.2), sourceHint: (-10.7, 9.1), minSpanDeg: 8.0),
    RiverSpec("zambezi", names: ["zambezi"], bbox: (21.8, -20.5, 36.8, -11.2), sourceHint: (24.3, -11.4), minSpanDeg: 8.0),
    RiverSpec("colorado", names: ["colorado"], bbox: (-115.2, 31.4, -105.5, 40.6), sourceHint: (-105.8, 40.5), minSpanDeg: 6.5),

    // Medium (16)
    RiverSpec(
        "parana", names: ["parana"], bbox: (-61.0, -34.5, -50.2, -19.0),
        clip: { pt in pt.0 > -58.8 || pt.1 < -27.25 },
        sourceHint: (-50.5, -20.1), minSpanDeg: 8.0
    ),
    RiverSpec("orinoco", names: ["orinoco"], bbox: (-68.2, 2.0, -60.0, 9.8), sourceHint: (-63.4, 2.3), minSpanDeg: 6.5),
    RiverSpec("rio_grande", names: ["rio grande", "rio bravo"], bbox: (-108.0, 25.8, -96.8, 38.2), sourceHint: (-107.5, 37.8), minSpanDeg: 7.0),
    RiverSpec("saint_lawrence", names: ["st. lawrence", "saint lawrence", "saint-laurent"], bbox: (-76.8, 44.0, -64.5, 50.2), sourceHint: nil, minSpanDeg: 7.0),
    RiverSpec("yukon", names: ["yukon"], bbox: (-165.0, 60.0, -133.0, 67.0), sourceHint: (-134.8, 60.6), minSpanDeg: 8.0),
    RiverSpec("mackenzie", names: ["mackenzie"], bbox: (-136.5, 60.8, -117.0, 69.5), sourceHint: (-117.2, 61.2), minSpanDeg: 8.0),
    RiverSpec("brahmaputra", names: ["brahmaputra", "yarlung"], bbox: (82.0, 22.8, 96.5, 30.2), sourceHint: (82.2, 30.3), minSpanDeg: 7.0),
    RiverSpec("amur", names: ["amur", "heilong jiang"], bbox: (121.0, 47.0, 141.5, 54.0), sourceHint: nil, minSpanDeg: 8.0),
    RiverSpec("ob", names: ["ob"], bbox: (65.0, 52.0, 85.5, 67.0), sourceHint: (84.9, 52.4), minSpanDeg: 8.0),
    RiverSpec("yenisei", names: ["yenisey", "yenisei"], bbox: (82.0, 51.5, 95.5, 71.0), sourceHint: nil, minSpanDeg: 8.0),
    RiverSpec("lena", names: ["lena"], bbox: (107.0, 53.8, 130.5, 73.5), sourceHint: (108.0, 54.0), minSpanDeg: 8.0),
    RiverSpec("murray", names: ["murray"], bbox: (138.8, -36.5, 148.8, -33.8), sourceHint: (148.2, -36.5), minSpanDeg: 6.5),
    RiverSpec("ural", names: ["ural"], bbox: (51.0, 46.8, 59.8, 55.2), sourceHint: (59.5, 54.7), minSpanDeg: 6.5),
    RiverSpec("sava", names: ["sava", "save"], bbox: (13.8, 44.5, 20.8, 46.5), sourceHint: (14.1, 46.3), minSpanDeg: 4.5),
    RiverSpec("tisza", names: ["tisa", "tisza", "theiss"], bbox: (19.8, 45.0, 24.8, 48.5), sourceHint: (24.4, 48.1), minSpanDeg: 4.5),
    RiverSpec("main", names: ["main"], bbox: (8.1, 49.6, 11.7, 50.3), sourceHint: (11.5, 50.1), minSpanDeg: 4.0),

    // Hard (16)
    RiverSpec("bug", names: ["bug", "western bug"], bbox: (20.9, 49.7, 25.0, 52.7), sourceHint: (24.9, 49.9), minSpanDeg: 4.0),
    RiverSpec("narew", names: ["narew"], bbox: (20.6, 52.4, 24.0, 53.3), sourceHint: (23.8, 52.7), minSpanDeg: 4.0),
    RiverSpec("warta", names: ["warta", "warthe"], bbox: (14.6, 50.6, 19.6, 52.8), sourceHint: (19.4, 50.5), minSpanDeg: 4.0),
    RiverSpec("san", names: ["san"], bbox: (21.7, 49.0, 23.0, 50.8), sourceHint: (22.9, 49.0), minSpanDeg: 4.0),
    RiverSpec("drava", names: ["drau", "drava"], bbox: (12.2, 45.5, 19.1, 47.0), sourceHint: (12.3, 46.7), minSpanDeg: 4.5),
    RiverSpec("inn", names: ["inn"], bbox: (9.6, 46.4, 13.5, 48.6), sourceHint: (9.7, 46.4), minSpanDeg: 4.0),
    RiverSpec("moselle", names: ["mosel", "moselle"], bbox: (6.0, 48.0, 7.6, 50.4), sourceHint: (6.9, 47.9), minSpanDeg: 4.0),
    RiverSpec("weser", names: ["weser"], bbox: (8.4, 51.4, 9.8, 53.6), sourceHint: (9.6, 51.4), minSpanDeg: 4.0),
    RiverSpec("severn", names: ["severn"], bbox: (-3.8, 51.5, -2.0, 52.8), sourceHint: (-3.7, 52.5), minSpanDeg: 4.0),
    RiverSpec("shannon", names: ["shannon"], bbox: (-9.8, 52.5, -7.7, 54.3), sourceHint: (-7.9, 54.2), minSpanDeg: 4.0),
    RiverSpec("guadiana", names: ["guadiana"], bbox: (-7.6, 37.1, -2.7, 39.4), sourceHint: (-2.8, 39.0), minSpanDeg: 4.5),
    RiverSpec("guadalquivir", names: ["guadalquivir"], bbox: (-6.5, 36.7, -2.9, 38.1), sourceHint: (-2.9, 37.9), minSpanDeg: 4.5),
    RiverSpec("maritsa", names: ["maritsa", "evros", "meric"], bbox: (23.5, 40.7, 26.8, 42.3), sourceHint: (23.6, 42.1), minSpanDeg: 4.5),
    RiverSpec("vardar", names: ["vardar", "axios"], altNames: ["vardar", "axios"], bbox: (20.8, 40.5, 22.8, 42.2), sourceHint: (20.9, 41.8), minSpanDeg: 4.0),
    RiverSpec("jordan", names: ["jordan"], bbox: (35.4, 31.7, 35.8, 33.2), sourceHint: nil, minSpanDeg: 3.5),
    RiverSpec("irrawaddy", names: ["ayeyarwady", "irrawaddy"], bbox: (94.4, 15.6, 98.0, 27.6), sourceHint: (97.5, 25.7), minSpanDeg: 6.5),

    // Ultimate (16)
    RiverSpec("limpopo", names: ["limpopo"], bbox: (25.7, -25.4, 33.8, -22.1), sourceHint: (26.7, -25.2), minSpanDeg: 6.5),
    RiverSpec("orange", names: ["orange"], bbox: (16.4, -30.7, 29.5, -28.4), sourceHint: (29.0, -29.5), minSpanDeg: 7.0),
    RiverSpec("senegal", names: ["senegal"], bbox: (-16.6, 14.0, -10.8, 16.8), sourceHint: nil, minSpanDeg: 5.5),
    RiverSpec("volta", names: ["volta", "white volta", "nakanbe"], bbox: (-1.8, 5.7, 1.0, 11.5), sourceHint: (-1.5, 11.0), minSpanDeg: 5.5),
    RiverSpec("blue_nile", names: ["el bahr el azraq", "abay", "blue nile"], bbox: (32.4, 10.0, 38.6, 15.7), sourceHint: (37.4, 11.6), minSpanDeg: 6.0),
    RiverSpec("white_nile", names: ["el bahr el abyad", "bahr el jebel", "albert nile", "victoria nile", "white nile"], bbox: (30.5, 0.2, 33.5, 15.7), sourceHint: nil, minSpanDeg: 7.0),
    RiverSpec("kasai", names: ["kasai"], bbox: (16.0, -11.5, 22.8, -3.0), sourceHint: (19.0, -11.2), minSpanDeg: 6.5),
    RiverSpec("benue", names: ["benue"], bbox: (6.7, 7.6, 13.7, 9.5), sourceHint: (13.6, 7.7), minSpanDeg: 6.0),
    RiverSpec("ohio", names: ["ohio"], bbox: (-89.3, 36.9, -79.9, 40.8), sourceHint: (-80.0, 40.4), minSpanDeg: 6.5),
    RiverSpec("godavari", names: ["godavari"], bbox: (73.5, 16.6, 82.4, 19.9), sourceHint: (73.5, 19.9), minSpanDeg: 6.5),
    RiverSpec("krishna", names: ["krishna"], bbox: (73.6, 15.7, 81.1, 17.9), sourceHint: (73.7, 17.9), minSpanDeg: 6.5),
    RiverSpec("yamuna", names: ["yamuna"], bbox: (77.0, 25.4, 81.9, 31.1), sourceHint: (78.4, 31.0), minSpanDeg: 5.5),
    RiverSpec("sutlej", names: ["sutlej"], bbox: (70.8, 29.0, 81.6, 32.1), sourceHint: (81.4, 30.8), minSpanDeg: 6.5),
    RiverSpec("salween", names: ["salween", "nu"], bbox: (91.5, 16.4, 99.6, 32.5), sourceHint: (91.6, 32.1), minSpanDeg: 8.0),
    RiverSpec("red_vn", names: ["hong", "yuan", "red"], bbox: (100.4, 20.2, 106.8, 25.5), sourceHint: (100.5, 25.2), minSpanDeg: 5.5),
    RiverSpec("syr_darya", names: ["syr darya", "syrdarya"], bbox: (61.0, 40.0, 72.5, 46.2), sourceHint: nil, minSpanDeg: 7.0),

    // Godlike (16)
    RiverSpec("amu_darya", names: ["amu darya", "amudarya", "panj"], bbox: (58.8, 36.6, 73.5, 43.2), sourceHint: nil, minSpanDeg: 7.5),
    RiverSpec("irtysh", names: ["irtysh", "ertix"], bbox: (68.0, 46.5, 90.0, 61.3), sourceHint: (89.9, 47.0), minSpanDeg: 8.0),
    RiverSpec("angara", names: ["angara"], bbox: (93.0, 51.8, 105.0, 58.6), sourceHint: (104.8, 51.9), minSpanDeg: 7.0),
    RiverSpec("kolyma", names: ["kolyma"], bbox: (147.0, 61.8, 162.5, 69.6), sourceHint: (147.8, 62.0), minSpanDeg: 7.0),
    RiverSpec("pechora", names: ["pechora"], bbox: (51.5, 61.7, 59.5, 68.5), sourceHint: (59.4, 62.2), minSpanDeg: 6.5),
    RiverSpec("dniester", names: ["dniester", "dnister"], bbox: (22.9, 46.2, 30.4, 49.5), sourceHint: (22.9, 49.2), minSpanDeg: 5.0),
    RiverSpec("daugava", names: ["daugava", "western dvina"], bbox: (23.9, 54.9, 32.8, 57.2), sourceHint: (32.5, 56.9), minSpanDeg: 5.5),
    RiverSpec("neman", names: ["neman", "nemunas", "niemen"], bbox: (21.2, 53.3, 27.5, 55.3), sourceHint: (27.1, 53.3), minSpanDeg: 4.5),
    RiverSpec("prut", names: ["prut"], bbox: (24.5, 45.4, 28.6, 48.6), sourceHint: (24.6, 48.2), minSpanDeg: 4.0),
    RiverSpec("sao_francisco", names: ["sao francisco"], bbox: (-46.5, -20.5, -36.3, -8.5), sourceHint: (-46.4, -20.2), minSpanDeg: 7.5),
    RiverSpec("madeira", names: ["madeira"], bbox: (-65.6, -10.4, -58.7, -3.3), sourceHint: nil, minSpanDeg: 6.5),
    RiverSpec("rio_negro", names: ["negro", "rio negro"], bbox: (-68.2, -3.2, -59.8, 2.2), sourceHint: (-67.8, 1.8), minSpanDeg: 6.5),
    RiverSpec(
        "paraguay", names: ["parana"], bbox: (-59.5, -27.4, -55.0, -14.2),
        clip: { pt in pt.1 >= -27.32 && (pt.1 > -22.0 || pt.0 < -56.2) },
        sourceHint: (-56.4, -14.4), minSpanDeg: 7.5
    ),
    RiverSpec("uruguay", names: ["uruguay"], bbox: (-58.6, -34.2, -50.2, -27.0), sourceHint: (-50.5, -27.6), minSpanDeg: 6.5),
    RiverSpec("darling", names: ["darling"], bbox: (141.8, -34.2, 148.5, -29.3), sourceHint: (148.0, -29.5), minSpanDeg: 6.0),
    RiverSpec("columbia", names: ["columbia"], bbox: (-124.2, 45.5, -115.6, 52.2), sourceHint: (-115.9, 50.2), minSpanDeg: 6.5),
]

// MARK: - Rendering

func unwrapLon(_ lon: Double, refLon: Double) -> Double {
    var x = lon
    while x - refLon > 180.0 { x -= 360.0 }
    while x - refLon < -180.0 { x += 360.0 }
    return x
}

func renderRiverCard(
    lines: [[(Double, Double)]],
    sourcePt: (Double, Double)?,
    minSpanDeg: Double,
    countries: [CountryPolygon],
    pixelSize: Int
) -> Data? {
    let rawBB = computeBBox(lines)
    let rawSpanX = max(0.2, rawBB.2 - rawBB.0)
    let rawSpanY = max(0.2, rawBB.3 - rawBB.1)
    let refLon = (rawBB.0 + rawBB.2) * 0.5
    let refLat = (rawBB.1 + rawBB.3) * 0.5
    let cosLat = max(0.28, cos(refLat * Double.pi / 180.0))

    // Enforce comfortable context span & square-ish projected framing
    let baseProjW = rawSpanX * cosLat
    let baseProjH = rawSpanY
    let minProjSpan = minSpanDeg * max(0.55, cosLat)
    let paddedW = max(baseProjW * 1.48, minProjSpan)
    let paddedH = max(baseProjH * 1.48, minSpanDeg * 0.85)
    let side = max(paddedW, paddedH)

    let viewMinX = -side * 0.5
    let viewMaxX = side * 0.5
    let viewMinY = -side * 0.5
    let viewMaxY = side * 0.5

    // Lon/Lat query bbox for filtering country polygons
    let halfLonSpan = (side * 0.5) / cosLat + 2.0
    let halfLatSpan = side * 0.5 + 2.0
    let queryBB = (refLon - halfLonSpan, refLat - halfLatSpan, refLon + halfLonSpan, refLat + halfLatSpan)

    func proj(_ pt: (Double, Double)) -> (Double, Double) {
        let ulon = unwrapLon(pt.0, refLon: refLon)
        return ((ulon - refLon) * cosLat, pt.1 - refLat)
    }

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

    let rect = CGRect(x: 0, y: 0, width: size, height: size)
    let clipPath = CGPath(roundedRect: rect, cornerWidth: size * 0.08, cornerHeight: size * 0.08, transform: nil)
    ctx.addPath(clipPath)
    ctx.clip()

    // Subtle neutral water tint (works cleanly in both Light & Dark Mode)
    ctx.setFillColor(NSColor(calibratedRed: 10/255, green: 132/255, blue: 255/255, alpha: 0.08).cgColor)
    ctx.fill(rect)

    let scaleX = size / CGFloat(viewMaxX - viewMinX)
    let scaleY = size / CGFloat(viewMaxY - viewMinY)
    func toCanvas(_ pt: (Double, Double)) -> CGPoint {
        let p = proj(pt)
        return CGPoint(
            x: CGFloat(p.0 - viewMinX) * scaleX,
            y: CGFloat(p.1 - viewMinY) * scaleY
        )
    }

    // 1. Soft landmass silhouettes & subtle country borders (filter per-polygon so transoceanic territories/antimeridian islands never stretch lines across viewports)
    let landPath = CGMutablePath()
    for country in countries where bboxIntersects(country.bbox, queryBB) {
        for poly in country.polygons {
            let polyBB = computeBBox(poly)
            guard bboxIntersects(polyBB, queryBB) else { continue }
            for ring in poly {
                guard ring.count >= 3 else { continue }
                let ringBB = computeBBox([ring])
                guard bboxIntersects(ringBB, queryBB) else { continue }
                // Unwrap continuously relative to the ring's first point anchored near refLon
                var prevLon = unwrapLon(ring[0].0, refLon: refLon)
                for (i, pt) in ring.enumerated() {
                    var uLon = pt.0
                    if i > 0 {
                        while uLon - prevLon > 180.0 { uLon -= 360.0 }
                        while uLon - prevLon < -180.0 { uLon += 360.0 }
                    } else {
                        uLon = prevLon
                    }
                    prevLon = uLon
                    let cp = CGPoint(
                        x: CGFloat((uLon - refLon) * cosLat - viewMinX) * scaleX,
                        y: CGFloat((pt.1 - refLat) - viewMinY) * scaleY
                    )
                    if i == 0 { landPath.move(to: cp) }
                    else { landPath.addLine(to: cp) }
                }
                landPath.closeSubpath()
            }
        }
    }
    ctx.setFillColor(NSColor(calibratedRed: 135/255, green: 145/255, blue: 160/255, alpha: 0.25).cgColor)
    ctx.addPath(landPath)
    ctx.fillPath(using: .evenOdd)

    ctx.setStrokeColor(NSColor(calibratedRed: 120/255, green: 132/255, blue: 148/255, alpha: 0.45).cgColor)
    ctx.setLineWidth(max(1.0, size * 0.003))
    ctx.setLineJoin(.round)
    ctx.addPath(landPath)
    ctx.strokePath()

    // 2. River path (halo + bold azure line)
    let riverPath = CGMutablePath()
    for line in lines where line.count >= 2 {
        for (i, pt) in line.enumerated() {
            let cp = toCanvas(pt)
            if i == 0 { riverPath.move(to: cp) }
            else { riverPath.addLine(to: cp) }
        }
    }

    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)

    ctx.setStrokeColor(NSColor(calibratedWhite: 1.0, alpha: 0.72).cgColor)
    ctx.setLineWidth(size * 0.028)
    ctx.addPath(riverPath)
    ctx.strokePath()

    ctx.setStrokeColor(NSColor(calibratedRed: 10/255, green: 132/255, blue: 255/255, alpha: 1.0).cgColor)
    ctx.setLineWidth(size * 0.016)
    ctx.addPath(riverPath)
    ctx.strokePath()

    // 3. Optional orange source dot with crisp white ring
    if let sp = sourcePt {
        let cp = toCanvas(sp)
        let outerR = size * 0.025
        let innerR = size * 0.017

        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fillEllipse(in: CGRect(x: cp.x - outerR, y: cp.y - outerR, width: outerR * 2, height: outerR * 2))

        ctx.setFillColor(NSColor(calibratedRed: 255/255, green: 149/255, blue: 0/255, alpha: 1.0).cgColor)
        ctx.fillEllipse(in: CGRect(x: cp.x - innerR, y: cp.y - innerR, width: innerR * 2, height: innerR * 2))
    }

    // Subtle card frame border
    ctx.resetClip()
    ctx.setStrokeColor(NSColor(calibratedRed: 120/255, green: 132/255, blue: 148/255, alpha: 0.25).cgColor)
    ctx.setLineWidth(max(1.0, size * 0.004))
    ctx.addPath(clipPath)
    ctx.strokePath()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

func riverImagesetContentsJSON(assetName: String) -> String {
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

// MARK: - Main

print("Loading Natural Earth datasets...")
let countries = loadCountries(path: "/tmp/ne_geo/ne_50m_admin_0_countries.geojson")
let rivers = loadRivers(paths: [
    "/tmp/ne_geo/ne_10m_rivers_lake_centerlines.geojson",
    "/tmp/ne_geo/ne_10m_rivers_europe.geojson",
    "/tmp/ne_geo/ne_10m_rivers_north_america.geojson"
])
print("Loaded \(countries.count) countries and \(rivers.count) river features.")

let fm = FileManager.default
let outRoot = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("Imagea/AssetsV2.xcassets/RiverShapes")
try fm.createDirectory(at: outRoot, withIntermediateDirectories: true)

let folderContents = """
{
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
"""
try folderContents.write(to: outRoot.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)

var count = 0
for spec in riverSpecs {
    let targetNames = Set(spec.names.map { normalize($0) })
    var matched = rivers.filter { feat in
        let nameHit = targetNames.contains(feat.name) || targetNames.contains(feat.nameEn)
        return nameHit && bboxIntersects(feat.bbox, spec.bbox)
    }

    if matched.isEmpty && !spec.altNames.isEmpty {
        let altSet = Set(spec.altNames.map { normalize($0) })
        matched = rivers.filter { feat in
            let parts = feat.nameAlt.split(separator: "|").map { normalize(String($0)) }
            let altHit = parts.contains(where: { altSet.contains($0) })
            return altHit && bboxIntersects(feat.bbox, spec.bbox)
        }
    }

    // Prefer single authoritative source dataset when European/NA supplements duplicate lake_centerlines
    let hasGlobal = matched.contains(where: { $0.sourceFile == "ne_10m_rivers_lake_centerlines.geojson" })
    if hasGlobal {
        let globalOnly = matched.filter { $0.sourceFile == "ne_10m_rivers_lake_centerlines.geojson" }
        if !globalOnly.isEmpty {
            matched = globalOnly
        }
    }

    var lines: [[(Double, Double)]] = []
    for feat in matched {
        let clipped = splitAndClip(lines: feat.lines, keep: { pt in
            pt.0 >= spec.bbox.0 - 0.5 && pt.0 <= spec.bbox.2 + 0.5 &&
            pt.1 >= spec.bbox.1 - 0.5 && pt.1 <= spec.bbox.3 + 0.5 &&
            spec.clipLine(pt)
        })
        lines.append(contentsOf: clipped)
    }

    guard !lines.isEmpty else {
        fatalError("No geometry found for river '\(spec.id)' (candidates: \(spec.names))")
    }

    let sourcePt = spec.sourceHint.flatMap { closestEndpoint(in: lines, to: $0) }
    let assetName = "river_shape_\(spec.id)"
    let dir = outRoot.appendingPathComponent("\(assetName).imageset")
    try fm.createDirectory(at: dir, withIntermediateDirectories: true)

    guard let data2x = renderRiverCard(lines: lines, sourcePt: sourcePt, minSpanDeg: spec.minSpanDeg, countries: countries, pixelSize: 440),
          let data3x = renderRiverCard(lines: lines, sourcePt: sourcePt, minSpanDeg: spec.minSpanDeg, countries: countries, pixelSize: 660) else {
        fatalError("Failed to render river shape for \(spec.id)")
    }

    try data2x.write(to: dir.appendingPathComponent("\(assetName)@2x.png"))
    try data3x.write(to: dir.appendingPathComponent("\(assetName)@3x.png"))
    try riverImagesetContentsJSON(assetName: assetName).write(to: dir.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
    count += 1
}

print("Generated \(count) river shape imagesets in \(outRoot.path)")
