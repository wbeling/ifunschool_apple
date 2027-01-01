import Foundation

// MARK: - Game 81: Rhythm & Meter (66 Audio + Light Theory Items)

enum RhythmTopic: String, CaseIterable, Equatable {
    case meter
    case tempo
    case subdivision
    case dictation
    case polyrhythm
    case theory

    var names: [String: String] {
        switch self {
        case .meter:
            return ["en": "Time Signature & Meter", "pl": "Metrum i takt", "de": "Taktart & Metrum", "es": "Compás y métrica", "fr": "Mesure et métrique", "he": "משקל ותיבה"]
        case .tempo:
            return ["en": "Tempo & BPM", "pl": "Tempo i BPM", "de": "Tempo & BPM", "es": "Tempo y BPM", "fr": "Tempo et BPM", "he": "טמפו ו-BPM"]
        case .subdivision:
            return ["en": "Subdivisions & Groove", "pl": "Podziały i groove", "de": "Unterteilungen & Groove", "es": "Subdivisiones y groove", "fr": "Subdivisions et groove", "he": "חלוקות קצב וגרוב"]
        case .dictation:
            return ["en": "Rhythm Dictation", "pl": "Dyktando rytmiczne", "de": "Rhythmusdiktat", "es": "Dictado rítmico", "fr": "Dictée rythmique", "he": "הכתבה קצבית"]
        case .polyrhythm:
            return ["en": "Polyrhythms", "pl": "Polirytmia", "de": "Polyrhythmen", "es": "Polirritmos", "fr": "Polyrythmies", "he": "פוליריתמוס"]
        case .theory:
            return ["en": "Meter Theory", "pl": "Teoria metrum", "de": "Taktlehre", "es": "Teoría métrica", "fr": "Théorie métrique", "he": "תיאוריית משקל"]
        }
    }
}

enum RhythmBeatUnit {
    case quarter
    case pairEighths
    case rest
}

enum RhythmItemKind {
    case audioChoice(
        promptKey: String,
        promptFallback: String,
        subtextKey: String,
        subtextFallback: String,
        events: [AudioToneEvent],
        revealCaption: String,
        correct: [String: String],
        distractors: [[String: String]]
    )
    case theoryMultiSelect(
        prompt: [String: String],
        options: [([String: String], Bool)]
    )
}

struct RhythmMeterItem {
    let key: String
    let topic: RhythmTopic
    let badge: String
    let summary: [String: String]
    let previewEvents: [AudioToneEvent]?
    let levels: Set<GameLevel>
    let kind: RhythmItemKind
}

private func rmLoc(_ en: String, pl: String? = nil, de: String? = nil, es: String? = nil, fr: String? = nil, he: String? = nil) -> [String: String] {
    ["en": en, "pl": pl ?? en, "de": de ?? en, "es": es ?? en, "fr": fr ?? en, "he": he ?? en]
}

private func rmClick(at time: Double, freq: Double, gain: Float = 0.78, dur: Double = 0.085) -> AudioToneEvent {
    AudioToneEvent(frequencies: [freq], startTime: time, duration: dur, waveform: .woodblock, gain: gain)
}

private func rmMeterEvents(accents: [Int], step: Double, bars: Int = 2) -> [AudioToneEvent] {
    var ev: [AudioToneEvent] = []
    var t = 0.03
    for _ in 0..<bars {
        for acc in accents {
            let freq: Double = acc == 2 ? 1320 : (acc == 1 ? 1020 : 780)
            let gain: Float = acc == 2 ? 0.90 : (acc == 1 ? 0.70 : 0.50)
            ev.append(rmClick(at: t, freq: freq, gain: gain))
            t += step
        }
    }
    return ev
}

private func rmTempoEvents(bpm: Double, beats: Int = 8) -> [AudioToneEvent] {
    let step = 60.0 / bpm
    var ev: [AudioToneEvent] = []
    var t = 0.03
    for i in 0..<beats {
        let isDown = (i % 4 == 0)
        ev.append(rmClick(at: t, freq: isDown ? 1300 : 820, gain: isDown ? 0.88 : 0.56))
        t += step
    }
    return ev
}

private func rmTempoChangeEvents(_ mode: String) -> [AudioToneEvent] {
    var ev: [AudioToneEvent] = []
    var t = 0.03
    switch mode {
    case "accel":
        for i in 0..<8 {
            ev.append(rmClick(at: t, freq: i == 0 ? 1280 : 840, gain: i == 0 ? 0.86 : 0.64))
            t += 0.48 - Double(i) * 0.038
        }
    case "rit":
        for i in 0..<8 {
            ev.append(rmClick(at: t, freq: i == 0 ? 1280 : 840, gain: i == 0 ? 0.86 : 0.64))
            t += 0.22 + Double(i) * 0.038
        }
    case "steady":
        for i in 0..<8 {
            ev.append(rmClick(at: t, freq: i % 4 == 0 ? 1280 : 840, gain: i % 4 == 0 ? 0.86 : 0.62))
            t += 0.34
        }
    case "double":
        for i in 0..<4 {
            ev.append(rmClick(at: t, freq: i == 0 ? 1280 : 820, gain: 0.72)); t += 0.46
        }
        for i in 0..<6 {
            ev.append(rmClick(at: t, freq: i == 0 ? 1280 : 860, gain: 0.76)); t += 0.23
        }
    case "half":
        for i in 0..<4 {
            ev.append(rmClick(at: t, freq: i == 0 ? 1280 : 860, gain: 0.76)); t += 0.24
        }
        for i in 0..<3 {
            ev.append(rmClick(at: t, freq: i == 0 ? 1280 : 820, gain: 0.72)); t += 0.48
        }
    default:
        for i in 0..<8 {
            ev.append(rmClick(at: t, freq: 840, gain: 0.65)); t += 0.34
        }
    }
    return ev
}

private func rmSubdivEvents(_ mode: String) -> [AudioToneEvent] {
    let beat = 0.52
    var ev: [AudioToneEvent] = []
    for b in 0..<4 {
        let t0 = 0.03 + Double(b) * beat
        // Base pulse
        ev.append(rmClick(at: t0, freq: b == 0 ? 540 : 450, gain: b == 0 ? 0.82 : 0.66))
        switch mode {
        case "quarter":
            ev.append(rmClick(at: t0, freq: 1180, gain: 0.56))
        case "eighth":
            ev.append(rmClick(at: t0, freq: 1180, gain: 0.58))
            ev.append(rmClick(at: t0 + beat * 0.5, freq: 1020, gain: 0.50))
        case "triplet":
            for k in 0..<3 {
                ev.append(rmClick(at: t0 + beat * Double(k) / 3.0, freq: k == 0 ? 1240 : 980, gain: k == 0 ? 0.56 : 0.46))
            }
        case "sixteenth":
            for k in 0..<4 {
                ev.append(rmClick(at: t0 + beat * Double(k) * 0.25, freq: k == 0 ? 1240 : 980, gain: k == 0 ? 0.56 : 0.42))
            }
        case "swing":
            ev.append(rmClick(at: t0, freq: 1200, gain: 0.60))
            ev.append(rmClick(at: t0 + beat * 0.667, freq: 1060, gain: 0.54))
        case "dotted":
            ev.append(rmClick(at: t0, freq: 1200, gain: 0.60))
            ev.append(rmClick(at: t0 + beat * 0.75, freq: 1080, gain: 0.54))
        case "backbeat":
            if b == 1 || b == 3 {
                ev.append(rmClick(at: t0, freq: 1380, gain: 0.88))
            }
        case "syncopated":
            ev.append(rmClick(at: t0 + beat * 0.5, freq: 1340, gain: 0.82))
        case "hemiola":
            let hit = (b * 2)
            if hit == 0 || hit == 3 || hit == 6 {
                ev.append(rmClick(at: t0, freq: 1340, gain: 0.82))
            }
            if hit == 2 {
                ev.append(rmClick(at: t0 + beat * 0.5, freq: 1340, gain: 0.82))
            }
        case "double_dotted":
            ev.append(rmClick(at: t0, freq: 1200, gain: 0.60))
            ev.append(rmClick(at: t0 + beat * 0.875, freq: 1120, gain: 0.56))
        default:
            break
        }
    }
    return ev
}

private func rmDictationEvents(_ pattern: [RhythmBeatUnit]) -> [AudioToneEvent] {
    let beat = 0.48
    var ev: [AudioToneEvent] = []
    var t = 0.04
    for (idx, unit) in pattern.enumerated() {
        let accent = (idx == 0)
        switch unit {
        case .quarter:
            ev.append(rmClick(at: t, freq: accent ? 1320 : 960, gain: accent ? 0.90 : 0.74))
        case .pairEighths:
            ev.append(rmClick(at: t, freq: accent ? 1320 : 980, gain: accent ? 0.90 : 0.74))
            ev.append(rmClick(at: t + beat * 0.5, freq: 840, gain: 0.60))
        case .rest:
            break
        }
        t += beat
    }
    // Repeat once for clarity
    let offset = beat * Double(pattern.count) + 0.36
    let firstPass = ev
    for e in firstPass {
        ev.append(AudioToneEvent(frequencies: e.frequencies, startTime: e.startTime + offset, duration: e.duration, waveform: e.waveform, gain: e.gain))
    }
    return ev
}

private func rmPolyrhythmEvents(top: Int, bottom: Int, cycleSec: Double = 1.5, cycles: Int = 2) -> [AudioToneEvent] {
    var ev: [AudioToneEvent] = []
    for c in 0..<cycles {
        let base = 0.04 + Double(c) * cycleSec
        for b in 0..<bottom {
            ev.append(rmClick(at: base + cycleSec * Double(b) / Double(bottom), freq: b == 0 ? 520 : 440, gain: b == 0 ? 0.86 : 0.70))
        }
        for k in 0..<top {
            ev.append(rmClick(at: base + cycleSec * Double(k) / Double(top), freq: k == 0 ? 1340 : 1140, gain: k == 0 ? 0.82 : 0.64))
        }
    }
    return ev
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func rmLangCode() -> String {
        let code = Locale.preferredLanguages.first?.lowercased() ?? "en"
        for lang in ["pl", "de", "es", "fr", "he", "en"] {
            if code.hasPrefix(lang) { return lang }
        }
        return "en"
    }

    private func rmLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    func localizedRhythmTopic(_ topic: RhythmTopic) -> String {
        let lang = rmLangCode()
        return topic.names[lang] ?? topic.names["en"] ?? topic.rawValue
    }

    func localizedRhythmSummary(for item: RhythmMeterItem) -> String {
        let lang = rmLangCode()
        return item.summary[lang] ?? item.summary["en"] ?? item.badge
    }

    func localizedRhythmDetails(for item: RhythmMeterItem) -> [String] {
        [
            localizedRhythmTopic(item.topic),
            localizedRhythmSummary(for: item)
        ]
    }

    // MARK: - Curated Catalog (66 Unique Items)

    private static let rhythmMeterCatalog: [RhythmMeterItem] = {
        func m(_ key: String, _ badge: String, _ sum: [String: String], _ accents: [Int], _ step: Double, _ bars: Int, _ dots: String, _ correct: [String: String], _ dists: [[String: String]], _ lvls: Set<GameLevel>, pKey: String = "rhym_prompt_meter", pFb: String = "Which time signature is playing?", sKey: String = "rhym_subtext_meter", sFb: String = "Count the accented beats per bar") -> RhythmMeterItem {
            let ev = rmMeterEvents(accents: accents, step: step, bars: bars)
            return RhythmMeterItem(key: key, topic: .meter, badge: badge, summary: sum, previewEvents: ev, levels: lvls, kind: .audioChoice(promptKey: pKey, promptFallback: pFb, subtextKey: sKey, subtextFallback: sFb, events: ev, revealCaption: "\u{2066}\(badge) • \(dots)\u{2069}", correct: correct, distractors: dists))
        }
        func tmp(_ key: String, _ badge: String, _ sum: [String: String], _ ev: [AudioToneEvent], _ reveal: String, _ correct: [String: String], _ dists: [[String: String]], _ lvls: Set<GameLevel>, change: Bool = false) -> RhythmMeterItem {
            RhythmMeterItem(key: key, topic: .tempo, badge: badge, summary: sum, previewEvents: ev, levels: lvls, kind: .audioChoice(
                promptKey: change ? "rhym_prompt_tempo_change" : "rhym_prompt_tempo",
                promptFallback: change ? "What happens to the tempo?" : "Identify the tempo",
                subtextKey: change ? "rhym_subtext_tempo_change" : "rhym_subtext_tempo",
                subtextFallback: change ? "Listen for speed changes" : "Listen to the pulse speed",
                events: ev, revealCaption: reveal, correct: correct, distractors: dists
            ))
        }
        func sub(_ key: String, _ badge: String, _ sum: [String: String], _ mode: String, _ reveal: String, _ correct: [String: String], _ dists: [[String: String]], _ lvls: Set<GameLevel>) -> RhythmMeterItem {
            let ev = rmSubdivEvents(mode)
            return RhythmMeterItem(key: key, topic: .subdivision, badge: badge, summary: sum, previewEvents: ev, levels: lvls, kind: .audioChoice(
                promptKey: "rhym_prompt_subdivision", promptFallback: "Which rhythm feel or subdivision?",
                subtextKey: "rhym_subtext_subdivision", subtextFallback: "Listen to the upper click pattern",
                events: ev, revealCaption: reveal, correct: correct, distractors: dists
            ))
        }
        func dict(_ key: String, _ pat: [RhythmBeatUnit], _ label: String, _ dists: [String], _ lvls: Set<GameLevel>) -> RhythmMeterItem {
            let ev = rmDictationEvents(pat)
            let iso = "\u{2066}\(label)\u{2069}"
            return RhythmMeterItem(key: key, topic: .dictation, badge: label, summary: rmLoc("4-beat dictation", pl: "Dyktando 4-miarowe", de: "4-Schlag-Diktat", es: "Dictado de 4 tiempos", fr: "Dictée 4 temps", he: "הכתבת 4 פעימות"), previewEvents: ev, levels: lvls, kind: .audioChoice(
                promptKey: "rhym_prompt_dictation", promptFallback: "Match the rhythm pattern",
                subtextKey: "rhym_subtext_dictation", subtextFallback: "♩ = beat, ♫ = two eighths, — = rest",
                events: ev, revealCaption: iso, correct: rmLoc(iso), distractors: dists.map { rmLoc("\u{2066}\($0)\u{2069}") }
            ))
        }
        func poly(_ key: String, _ top: Int, _ bot: Int, _ name: [String: String], _ lvls: Set<GameLevel>) -> RhythmMeterItem {
            let ev = rmPolyrhythmEvents(top: top, bottom: bot)
            let ratio = "\(top):\(bot)"
            let all = ["3:2", "4:3", "5:4", "5:3", "3:4"]
            let dists = all.filter { $0 != ratio }.prefix(3).map { rmLoc("\u{2066}\($0)\u{2069}") }
            return RhythmMeterItem(key: key, topic: .polyrhythm, badge: ratio, summary: name, previewEvents: ev, levels: lvls, kind: .audioChoice(
                promptKey: "rhym_prompt_polyrhythm", promptFallback: "Which polyrhythm is playing?",
                subtextKey: "rhym_subtext_polyrhythm", subtextFallback: "Compare the high and low pulse layers",
                events: ev, revealCaption: "\u{2066}\(ratio)\u{2069}", correct: rmLoc("\u{2066}\(ratio)\u{2069}"), distractors: dists
            ))
        }

        let s24 = rmLoc("\u{2066}2/4\u{2069}"), s34 = rmLoc("\u{2066}3/4\u{2069}"), s44 = rmLoc("\u{2066}4/4\u{2069}")
        let s68 = rmLoc("\u{2066}6/8\u{2069}"), s54 = rmLoc("\u{2066}5/4\u{2069}"), s58 = rmLoc("\u{2066}5/8\u{2069}")
        let s78 = rmLoc("\u{2066}7/8\u{2069}"), s98 = rmLoc("\u{2066}9/8\u{2069}"), s128 = rmLoc("\u{2066}12/8\u{2069}"), s74 = rmLoc("\u{2066}7/4\u{2069}")

        return [
            // ── 1. Time Signatures & Meters (18) ──
            m("rhym_m_24_a", "2/4", rmLoc("Simple duple (March)", pl: "Parzyste (marsz)"), [2, 0], 0.48, 3, "● ○", s24, [s34, s44, s68], [.beginner, .easy]),
            m("rhym_m_24_b", "2/4", rmLoc("March tempo (fast)", pl: "Szybki marsz"), [2, 0], 0.36, 4, "● ○", s24, [s34, s44, s54], [.beginner, .easy]),
            m("rhym_m_34_a", "3/4", rmLoc("Simple triple (Waltz)", pl: "Trójdzielne (walc)"), [2, 0, 0], 0.46, 2, "● ○ ○", s34, [s24, s44, s68], [.beginner, .easy]),
            m("rhym_m_34_b", "3/4", rmLoc("Quick waltz", pl: "Szybki walc"), [2, 0, 0], 0.34, 3, "● ○ ○", s34, [s24, s44, s54], [.beginner, .easy]),
            m("rhym_m_44_a", "4/4", rmLoc("Common time", pl: "Metrum pospolite"), [2, 0, 1, 0], 0.44, 2, "● ○ ◐ ○", s44, [s24, s34, s68], [.beginner, .easy]),
            m("rhym_m_44_b", "4/4", rmLoc("Upbeat common time", pl: "Żywe 4/4"), [2, 0, 1, 0], 0.33, 2, "● ○ ◐ ○", s44, [s34, s54, s78], [.beginner, .easy]),
            m("rhym_m_68_a", "6/8", rmLoc("Compound duple (2×3)", pl: "Dwudzielne złożone (2×3)"), [2, 0, 0, 1, 0, 0], 0.28, 2, "● ○ ○ ◐ ○ ○", s68, [s34, s44, s98], [.easy, .medium, .hard]),
            m("rhym_m_68_trap", "6/8", rmLoc("6/8 vs 3/4 contrast", pl: "Kontrast 6/8 i 3/4"), [2, 0, 0, 1, 0, 0], 0.24, 2, "● ○ ○ ◐ ○ ○", s68, [s34, s24, s128], [.hard, .ultimate, .godlike]),
            m("rhym_m_34_trap", "3/4", rmLoc("3/4 eighth feel vs 6/8", pl: "3/4 vs 6/8"), [2, 0, 1, 0, 1, 0], 0.24, 2, "● ○ ◐ ○ ◐ ○", s34, [s68, s44, s98], [.hard, .ultimate, .godlike]),
            m("rhym_m_54_32", "5/4 (3+2)", rmLoc("Take Five feel (3+2)", pl: "Metrum 5/4 (3+2)"), [2, 0, 0, 1, 0], 0.34, 2, "● ○ ○ ◐ ○", s54, [s44, s68, s78], [.medium, .hard, .ultimate]),
            m("rhym_m_54_23", "5/4 (2+3)", rmLoc("Asymmetric 5/4 (2+3)", pl: "Asymetryczne 5/4 (2+3)"), [2, 0, 1, 0, 0], 0.32, 2, "● ○ ◐ ○ ○", s54, [s44, s68, s74], [.ultimate, .godlike]),
            m("rhym_m_78_223", "7/8 (2+2+3)", rmLoc("Balkan 7/8 (2+2+3)", pl: "Bałkańskie 7/8 (2+2+3)"), [2, 0, 1, 0, 1, 0, 0], 0.24, 2, "● ○ ◐ ○ ◐ ○ ○", s78, [s68, s54, s98], [.hard, .ultimate, .godlike]),
            m("rhym_m_78_322", "7/8 (3+2+2)", rmLoc("Reverse 7/8 (3+2+2)", pl: "7/8 (3+2+2)"), [2, 0, 0, 1, 0, 1, 0], 0.24, 2, "● ○ ○ ◐ ○ ◐ ○", s78, [s54, s58, s98], [.ultimate, .godlike]),
            m("rhym_m_98", "9/8", rmLoc("Compound triple (3×3)", pl: "Trójdzielne złożone (3×3)"), [2, 0, 0, 1, 0, 0, 1, 0, 0], 0.20, 2, "●○○ ◐○○ ◐○○", s98, [s68, s128, s34], [.hard, .ultimate, .godlike]),
            m("rhym_m_128", "12/8", rmLoc("Compound quadruple (4×3)", pl: "Złożone 12/8 (4×3)"), [2, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0], 0.22, 1, "4 × 3", s128, [s98, s68, s44], [.ultimate, .godlike]),
            m("rhym_m_58", "5/8", rmLoc("Fast asymmetric 5/8", pl: "Szybkie 5/8"), [2, 0, 0, 1, 0], 0.24, 2, "● ○ ○ ◐ ○", s58, [s78, s68, s98], [.godlike]),
            m("rhym_m_74", "7/4", rmLoc("Broad 7/4 groove", pl: "Metrum 7/4"), [2, 0, 0, 0, 1, 0, 0], 0.34, 1, "● ○ ○ ○ ◐ ○ ○", s74, [s54, s44, s78], [.godlike]),
            m("rhym_b_3", "3 beats", rmLoc("Count 3 beats per bar", pl: "3 uderzenia w takcie"), [2, 0, 0], 0.45, 2, "● ○ ○", rmLoc("3 beats", pl: "3 uderzenia", de: "3 Schläge", es: "3 tiempos", fr: "3 temps", he: "3 פעימות"), [rmLoc("2 beats", pl: "2 uderzenia", de: "2 Schläge", es: "2 tiempos", fr: "2 temps", he: "2 פעימות"), rmLoc("4 beats", pl: "4 uderzenia", de: "4 Schläge", es: "4 tiempos", fr: "4 temps", he: "4 פעימות"), rmLoc("5 beats", pl: "5 uderzeń", de: "5 Schläge", es: "5 tiempos", fr: "5 temps", he: "5 פעימות")], [.beginner], pKey: "rhym_prompt_beats", pFb: "How many beats per bar?", sKey: "rhym_subtext_beats", sFb: "Listen for the strong downbeat"),

            // ── 2. Tempo, Changes & BPM (14) ──
            tmp("rhym_tc_accel", "Accelerando", rmLoc("Gradually speeding up", pl: "Stopniowe przyspieszanie"), rmTempoChangeEvents("accel"), "Accelerando ↗", rmLoc("Accelerando (faster)", pl: "Accelerando (szybciej)", de: "Accelerando (schneller)", es: "Accelerando (más rápido)", fr: "Accelerando (plus vite)", he: "מואץ (Accelerando)"), [rmLoc("Ritardando (slower)", pl: "Ritardando (wolniej)", de: "Ritardando (langsamer)", es: "Ritardando (más lento)", fr: "Ritardando (plus lent)", he: "מאט (Ritardando)"), rmLoc("Steady tempo", pl: "Stałe tempo", de: "Gleichmäßiges Tempo", es: "Tempo constante", fr: "Tempo régulier", he: "קצב קבוע"), rmLoc("Double-time", pl: "Podwójne tempo", de: "Doppeltes Tempo", es: "Doble tiempo", fr: "Double temps", he: "קצב כפול")], [.beginner, .easy], change: true),
            tmp("rhym_tc_rit", "Ritardando", rmLoc("Gradually slowing down", pl: "Stopniowe zwalnianie"), rmTempoChangeEvents("rit"), "Ritardando ↘", rmLoc("Ritardando (slower)", pl: "Ritardando (wolniej)", de: "Ritardando (langsamer)", es: "Ritardando (más lento)", fr: "Ritardando (plus lent)", he: "מאט (Ritardando)"), [rmLoc("Accelerando (faster)", pl: "Accelerando (szybciej)", de: "Accelerando (schneller)", es: "Accelerando (más rápido)", fr: "Accelerando (plus vite)", he: "מואץ (Accelerando)"), rmLoc("Steady tempo", pl: "Stałe tempo", de: "Gleichmäßiges Tempo", es: "Tempo constante", fr: "Tempo régulier", he: "קצב קבוע"), rmLoc("Half-time", pl: "Połowa tempa", de: "Halbes Tempo", es: "Medio tiempo", fr: "Demi-temps", he: "חצי קצב")], [.beginner, .easy], change: true),
            tmp("rhym_tc_steady", "A tempo", rmLoc("Constant steady pulse", pl: "Stałe równe tempo"), rmTempoChangeEvents("steady"), "A tempo →", rmLoc("Steady tempo", pl: "Stałe tempo", de: "Gleichmäßiges Tempo", es: "Tempo constante", fr: "Tempo régulier", he: "קצב קבוע"), [rmLoc("Accelerando (faster)", pl: "Accelerando (szybciej)", de: "Accelerando (schneller)", es: "Accelerando (más rápido)", fr: "Accelerando (plus vite)", he: "מואץ (Accelerando)"), rmLoc("Ritardando (slower)", pl: "Ritardando (wolniej)", de: "Ritardando (langsamer)", es: "Ritardando (más lento)", fr: "Ritardando (plus lent)", he: "מאט (Ritardando)"), rmLoc("Double-time", pl: "Podwójne tempo", de: "Doppeltes Tempo", es: "Doble tiempo", fr: "Double temps", he: "קצב כפול")], [.beginner, .easy], change: true),
            tmp("rhym_tc_double", "Double-Time", rmLoc("Suddenly twice as fast", pl: "Nagłe przyspieszenie ×2"), rmTempoChangeEvents("double"), "Double-Time ×2", rmLoc("Double-time", pl: "Podwójne tempo", de: "Doppeltes Tempo", es: "Doble tiempo", fr: "Double temps", he: "קצב כפול"), [rmLoc("Half-time", pl: "Połowa tempa", de: "Halbes Tempo", es: "Medio tiempo", fr: "Demi-temps", he: "חצי קצב"), rmLoc("Accelerando (faster)", pl: "Accelerando (szybciej)", de: "Accelerando (schneller)", es: "Accelerando (más rápido)", fr: "Accelerando (plus vite)", he: "מואץ (Accelerando)"), rmLoc("Steady tempo", pl: "Stałe tempo", de: "Gleichmäßiges Tempo", es: "Tempo constante", fr: "Tempo régulier", he: "קצב קבוע")], [.medium, .hard], change: true),
            tmp("rhym_tc_half", "Half-Time", rmLoc("Suddenly half as fast", pl: "Nagłe zwolnienie ÷2"), rmTempoChangeEvents("half"), "Half-Time ÷2", rmLoc("Half-time", pl: "Połowa tempa", de: "Halbes Tempo", es: "Medio tiempo", fr: "Demi-temps", he: "חצי קצב"), [rmLoc("Double-time", pl: "Podwójne tempo", de: "Doppeltes Tempo", es: "Doble tiempo", fr: "Double temps", he: "קצב כפול"), rmLoc("Ritardando (slower)", pl: "Ritardando (wolniej)", de: "Ritardando (langsamer)", es: "Ritardando (más lento)", fr: "Ritardando (plus lent)", he: "מאט (Ritardando)"), rmLoc("Steady tempo", pl: "Stałe tempo", de: "Gleichmäßiges Tempo", es: "Tempo constante", fr: "Tempo régulier", he: "קצב קבוע")], [.medium, .hard], change: true),
            tmp("rhym_t_largo", "Largo", rmLoc("Very slow (~52 BPM)", pl: "Bardzo wolno (~52 BPM)"), rmTempoEvents(bpm: 52, beats: 4), "Largo (~52 BPM)", rmLoc("Largo"), [rmLoc("Andante"), rmLoc("Allegro"), rmLoc("Presto")], [.beginner, .easy, .hard]),
            tmp("rhym_t_adagio", "Adagio", rmLoc("Slow & stately (~68 BPM)", pl: "Wolno (~68 BPM)"), rmTempoEvents(bpm: 68, beats: 5), "Adagio (~68 BPM)", rmLoc("Adagio"), [rmLoc("Moderato"), rmLoc("Allegro"), rmLoc("Presto")], [.easy, .hard]),
            tmp("rhym_t_andante", "Andante", rmLoc("Walking pace (~88 BPM)", pl: "Krokiem (~88 BPM)"), rmTempoEvents(bpm: 88, beats: 6), "Andante (~88 BPM)", rmLoc("Andante"), [rmLoc("Largo"), rmLoc("Allegro"), rmLoc("Presto")], [.beginner, .easy, .medium]),
            tmp("rhym_t_moderato", "Moderato", rmLoc("Moderate (~108 BPM)", pl: "Umiarkowanie (~108 BPM)"), rmTempoEvents(bpm: 108, beats: 7), "Moderato (~108 BPM)", rmLoc("Moderato"), [rmLoc("Largo"), rmLoc("Adagio"), rmLoc("Presto")], [.easy, .medium, .hard]),
            tmp("rhym_t_allegro", "Allegro", rmLoc("Fast & bright (~136 BPM)", pl: "Szybko (~136 BPM)"), rmTempoEvents(bpm: 136, beats: 8), "Allegro (~136 BPM)", rmLoc("Allegro"), [rmLoc("Largo"), rmLoc("Adagio"), rmLoc("Andante")], [.beginner, .easy, .medium]),
            tmp("rhym_t_presto", "Presto", rmLoc("Very fast (~176 BPM)", pl: "Bardzo szybko (~176 BPM)"), rmTempoEvents(bpm: 176, beats: 10), "Presto (~176 BPM)", rmLoc("Presto"), [rmLoc("Largo"), rmLoc("Andante"), rmLoc("Moderato")], [.beginner, .easy, .hard]),
            tmp("rhym_bpm_60", "60 BPM", rmLoc("1 beat per second", pl: "1 uderzenie na sekundę"), rmTempoEvents(bpm: 60, beats: 4), "60 BPM", rmLoc("60 BPM"), [rmLoc("90 BPM"), rmLoc("120 BPM"), rmLoc("150 BPM")], [.ultimate, .godlike]),
            tmp("rhym_bpm_120", "120 BPM", rmLoc("2 beats per second", pl: "2 uderzenia na sekundę"), rmTempoEvents(bpm: 120, beats: 8), "120 BPM", rmLoc("120 BPM"), [rmLoc("60 BPM"), rmLoc("90 BPM"), rmLoc("150 BPM")], [.ultimate, .godlike]),
            tmp("rhym_bpm_150", "150 BPM", rmLoc("Upbeat dance pulse", pl: "Żywe tempo taneczne"), rmTempoEvents(bpm: 150, beats: 8), "150 BPM", rmLoc("150 BPM"), [rmLoc("60 BPM"), rmLoc("90 BPM"), rmLoc("120 BPM")], [.ultimate, .godlike]),

            // ── 3. Subdivisions & Groove Feel (10) ──
            sub("rhym_sub_q", "Quarters", rmLoc("1 click per beat", pl: "Ćwierćnuty"), "quarter", "♩ ♩ ♩ ♩", rmLoc("Quarter notes", pl: "Ćwierćnuty", de: "Viertelnoten", es: "Negras", fr: "Noires", he: "רבעים"), [rmLoc("Triplets", pl: "Triole", de: "Triolen", es: "Tresillos", fr: "Triolets", he: "טריולות"), rmLoc("Sixteenths", pl: "Szesnastki", de: "Sechzehntel", es: "Semicorcheas", fr: "Doubles croches", he: "חלקי 16"), rmLoc("Swing / Shuffle", pl: "Swing / shuffle")], [.beginner, .easy]),
            sub("rhym_sub_8", "Eighths", rmLoc("2 equal clicks per beat", pl: "Ósemki"), "eighth", "♫ ♫ ♫ ♫", rmLoc("Straight eighths", pl: "Równe ósemki", de: "Gerade Achtel", es: "Corcheas rectas", fr: "Croches droites", he: "שמיניות ישרות"), [rmLoc("Triplets", pl: "Triole", de: "Triolen", es: "Tresillos", fr: "Triolets", he: "טריולות"), rmLoc("Swing / Shuffle", pl: "Swing / shuffle"), rmLoc("Quarter notes", pl: "Ćwierćnuty", de: "Viertelnoten", es: "Negras", fr: "Noires", he: "רבעים")], [.beginner, .easy, .medium]),
            sub("rhym_sub_3", "Triplets", rmLoc("3 equal clicks per beat", pl: "Triole"), "triplet", "3 per beat", rmLoc("Triplets", pl: "Triole", de: "Triolen", es: "Tresillos", fr: "Triolets", he: "טריולות"), [rmLoc("Straight eighths", pl: "Równe ósemki", de: "Gerade Achtel", es: "Corcheas rectas", fr: "Croches droites", he: "שמיניות ישרות"), rmLoc("Sixteenths", pl: "Szesnastki", de: "Sechzehntel", es: "Semicorcheas", fr: "Doubles croches", he: "חלקי 16"), rmLoc("Dotted / Gallop", pl: "Rytm punktowany")], [.easy, .medium, .hard]),
            sub("rhym_sub_16", "Sixteenths", rmLoc("4 rapid clicks per beat", pl: "Szesnastki"), "sixteenth", "4 per beat", rmLoc("Sixteenths", pl: "Szesnastki", de: "Sechzehntel", es: "Semicorcheas", fr: "Doubles croches", he: "חלקי 16"), [rmLoc("Triplets", pl: "Triole", de: "Triolen", es: "Tresillos", fr: "Triolets", he: "טריולות"), rmLoc("Straight eighths", pl: "Równe ósemki", de: "Gerade Achtel", es: "Corcheas rectas", fr: "Croches droites", he: "שמיניות ישרות"), rmLoc("Swing / Shuffle", pl: "Swing / shuffle")], [.medium, .hard]),
            sub("rhym_sub_swing", "Swing", rmLoc("Long–short 2:1 feel", pl: "Feel swingowy 2:1"), "swing", "Swing (2:1)", rmLoc("Swing / Shuffle", pl: "Swing / shuffle"), [rmLoc("Straight eighths", pl: "Równe ósemki", de: "Gerade Achtel", es: "Corcheas rectas", fr: "Croches droites", he: "שמיניות ישרות"), rmLoc("Sixteenths", pl: "Szesnastki", de: "Sechzehntel", es: "Semicorcheas", fr: "Doubles croches", he: "חלקי 16"), rmLoc("Backbeat (2 & 4)", pl: "Akcent na 2 i 4")], [.medium, .hard, .ultimate]),
            sub("rhym_sub_dot", "Dotted", rmLoc("Long–short 3:1 gallop", pl: "Rytm punktowany 3:1"), "dotted", "Dotted (3:1)", rmLoc("Dotted / Gallop", pl: "Rytm punktowany"), [rmLoc("Straight eighths", pl: "Równe ósemki", de: "Gerade Achtel", es: "Corcheas rectas", fr: "Croches droites", he: "שמיניות ישרות"), rmLoc("Triplets", pl: "Triole", de: "Triolen", es: "Tresillos", fr: "Triolets", he: "טריולות"), rmLoc("Quarter notes", pl: "Ćwierćnuty", de: "Viertelnoten", es: "Negras", fr: "Noires", he: "רבעים")], [.medium, .hard]),
            sub("rhym_sub_back", "Backbeat", rmLoc("Accents on beats 2 & 4", pl: "Akcent na 2 i 4"), "backbeat", "1 [2] 3 [4]", rmLoc("Backbeat (2 & 4)", pl: "Akcent na 2 i 4"), [rmLoc("Off-beat syncopation", pl: "Synkopa"), rmLoc("Triplets", pl: "Triole", de: "Triolen", es: "Tresillos", fr: "Triolets", he: "טריולות"), rmLoc("Swing / Shuffle", pl: "Swing / shuffle")], [.easy, .medium]),
            sub("rhym_sub_sync", "Syncopation", rmLoc("Accents between beats", pl: "Synkopa"), "syncopated", "· [+] · [+] · [+]", rmLoc("Off-beat syncopation", pl: "Synkopa"), [rmLoc("Quarter notes", pl: "Ćwierćnuty", de: "Viertelnoten", es: "Negras", fr: "Noires", he: "רבעים"), rmLoc("Backbeat (2 & 4)", pl: "Akcent na 2 i 4"), rmLoc("Triplets", pl: "Triole", de: "Triolen", es: "Tresillos", fr: "Triolets", he: "טריולות")], [.hard, .ultimate, .godlike]),
            sub("rhym_sub_hem", "Hemiola", rmLoc("3-against-2 accent shift", pl: "Hemiola"), "hemiola", "Hemiola", rmLoc("Hemiola", pl: "Hemiola"), [rmLoc("Backbeat (2 & 4)", pl: "Akcent na 2 i 4"), rmLoc("Sixteenths", pl: "Szesnastki", de: "Sechzehntel", es: "Semicorcheas", fr: "Doubles croches", he: "חלקי 16"), rmLoc("Straight eighths", pl: "Równe ósemki", de: "Gerade Achtel", es: "Corcheas rectas", fr: "Croches droites", he: "שמיניות ישרות")], [.ultimate, .godlike]),
            sub("rhym_sub_dd", "Double-Dotted", rmLoc("Sharp 7:1 snap", pl: "Podwójna kropka 7:1"), "double_dotted", "Double-Dotted (7:1)", rmLoc("Double-dotted feel", pl: "Podwójna kropka"), [rmLoc("Swing / Shuffle", pl: "Swing / shuffle"), rmLoc("Triplets", pl: "Triole", de: "Triolen", es: "Tresillos", fr: "Triolets", he: "טריולות"), rmLoc("Quarter notes", pl: "Ćwierćnuty", de: "Viertelnoten", es: "Negras", fr: "Noires", he: "רבעים")], [.godlike]),

            // ── 4. 1-Bar Rhythm Dictation (10) ──
            dict("rhym_d1", [.quarter, .quarter, .pairEighths, .quarter], "♩  ♩  ♫  ♩", ["♫  ♩  ♩  ♩", "♩  —  ♩  ♩", "♩  ♫  ♫  ♩"], [.easy, .medium]),
            dict("rhym_d2", [.pairEighths, .quarter, .quarter, .quarter], "♫  ♩  ♩  ♩", ["♩  ♩  ♫  ♩", "♩  ♩  ♩  ♫", "♫  ♫  ♩  ♩"], [.easy, .medium]),
            dict("rhym_d3", [.quarter, .rest, .quarter, .quarter], "♩  —  ♩  ♩", ["♩  ♩  —  ♩", "♩  ♩  ♩  —", "—  ♩  ♩  ♩"], [.easy, .medium]),
            dict("rhym_d4", [.quarter, .pairEighths, .pairEighths, .quarter], "♩  ♫  ♫  ♩", ["♫  ♩  ♩  ♫", "♩  ♩  ♫  ♫", "♫  ♫  ♩  ♩"], [.medium, .hard]),
            dict("rhym_d5", [.pairEighths, .pairEighths, .quarter, .rest], "♫  ♫  ♩  —", ["♩  ♫  ♫  —", "♫  ♩  ♫  —", "♫  ♫  —  ♩"], [.medium, .hard]),
            dict("rhym_d6", [.quarter, .rest, .pairEighths, .quarter], "♩  —  ♫  ♩", ["♩  ♫  —  ♩", "—  ♩  ♫  ♩", "♩  —  ♩  ♫"], [.hard, .ultimate]),
            dict("rhym_d7", [.pairEighths, .rest, .quarter, .pairEighths], "♫  —  ♩  ♫", ["♩  —  ♫  ♫", "♫  ♩  —  ♫", "♫  —  ♫  ♩"], [.hard, .ultimate]),
            dict("rhym_d8", [.quarter, .quarter, .rest, .pairEighths], "♩  ♩  —  ♫", ["♩  —  ♩  ♫", "♫  —  ♩  ♩", "♩  ♩  ♫  —"], [.hard, .ultimate]),
            dict("rhym_d9", [.pairEighths, .quarter, .pairEighths, .quarter], "♫  ♩  ♫  ♩", ["♩  ♫  ♩  ♫", "♫  ♫  ♩  ♩", "♩  ♩  ♫  ♫"], [.medium, .hard, .godlike]),
            dict("rhym_d10", [.rest, .quarter, .pairEighths, .quarter], "—  ♩  ♫  ♩", ["♩  —  ♫  ♩", "—  ♫  ♩  ♩", "♩  ♩  ♫  —"], [.ultimate, .godlike]),

            // ── 5. Polyrhythms (4) ──
            poly("rhym_poly_32", 3, 2, rmLoc("Hemiola: 3 against 2", pl: "3 na 2 (hemiola)"), [.ultimate, .godlike]),
            poly("rhym_poly_43", 4, 3, rmLoc("4 against 3", pl: "4 na 3"), [.ultimate, .godlike]),
            poly("rhym_poly_54", 5, 4, rmLoc("5 against 4", pl: "5 na 4"), [.godlike]),
            poly("rhym_poly_53", 5, 3, rmLoc("5 against 3", pl: "5 na 3"), [.godlike]),

            // ── 6. Light Theory & .multiSelect (10) ──
            RhythmMeterItem(key: "rhym_th_simple", topic: .theory, badge: "Simple", summary: rmLoc("Select simple meters", pl: "Metrum proste"), previewEvents: nil, levels: [.medium, .hard], kind: .theoryMultiSelect(prompt: rmLoc("Simple Meters", pl: "Metrum proste", de: "Einfache Taktarten", es: "Compases simples", fr: "Mesures simples", he: "משקלים פשוטים"), options: [(s24, true), (s34, true), (s44, true), (s68, false)])),
            RhythmMeterItem(key: "rhym_th_compound", topic: .theory, badge: "Compound", summary: rmLoc("Select compound meters", pl: "Metrum złożone"), previewEvents: nil, levels: [.medium, .hard, .ultimate], kind: .theoryMultiSelect(prompt: rmLoc("Compound Meters", pl: "Metrum złożone", de: "Zusammengesetzte Takte", es: "Compases compuestos", fr: "Mesures composées", he: "משקלים מורכבים"), options: [(s68, true), (s98, true), (s128, true), (s34, false)])),
            RhythmMeterItem(key: "rhym_th_odd", topic: .theory, badge: "Odd/Asym", summary: rmLoc("Select odd meters", pl: "Metrum asymetryczne"), previewEvents: nil, levels: [.hard, .ultimate, .godlike], kind: .theoryMultiSelect(prompt: rmLoc("Asymmetric / Odd Meters", pl: "Metrum nieparzyste / asym.", de: "Ungerade Taktarten", es: "Compases irregulares", fr: "Mesures asymétriques", he: "משקלים א-סימטריים"), options: [(s54, true), (s78, true), (s58, true), (s44, false)])),
            RhythmMeterItem(key: "rhym_th_fast", topic: .theory, badge: "Fast", summary: rmLoc("Fast Italian markings", pl: "Szybkie określenia tempa"), previewEvents: nil, levels: [.beginner, .easy, .medium], kind: .theoryMultiSelect(prompt: rmLoc("Fast Tempo Markings", pl: "Szybkie tempa", de: "Schnelle Tempi", es: "Tempos rápidos", fr: "Tempos rapides", he: "טמפו מהיר"), options: [(rmLoc("Allegro"), true), (rmLoc("Vivace"), true), (rmLoc("Presto"), true), (rmLoc("Largo"), false)])),
            RhythmMeterItem(key: "rhym_th_slow", topic: .theory, badge: "Slow", summary: rmLoc("Slow Italian markings", pl: "Wolne określenia tempa"), previewEvents: nil, levels: [.beginner, .easy, .medium], kind: .theoryMultiSelect(prompt: rmLoc("Slow Tempo Markings", pl: "Wolne tempa", de: "Langsame Tempi", es: "Tempos lentos", fr: "Tempos lents", he: "טמפו איטי"), options: [(rmLoc("Largo"), true), (rmLoc("Adagio"), true), (rmLoc("Lento"), true), (rmLoc("Presto"), false)])),
            RhythmMeterItem(key: "rhym_th_duple", topic: .theory, badge: "Duple", summary: rmLoc("2-pulse meters", pl: "Metra dwudzielne"), previewEvents: nil, levels: [.ultimate, .godlike], kind: .theoryMultiSelect(prompt: rmLoc("Duple (2-Pulse) Meters", pl: "Metra dwudzielne", de: "Zweiteilige Takte", es: "Compases binarios", fr: "Mesures binaires (2)", he: "משקלים זוגיים"), options: [(s24, true), (s68, true), (s34, false), (s98, false)])),
            m("rhym_th_waltz", "Waltz", rmLoc("Waltz dance → 3/4", pl: "Walc → 3/4"), [2, 0, 0], 0.38, 2, "Waltz", s34, [s24, s44, s68], [.beginner, .easy]),
            m("rhym_th_march", "March", rmLoc("March → 2/4", pl: "Marsz → 2/4"), [2, 0], 0.44, 3, "March", s24, [s34, s68, s54], [.beginner, .easy]),
            m("rhym_th_jig", "Irish Jig", rmLoc("Irish Jig → 6/8", pl: "Jig irlandzki → 6/8"), [2, 0, 0, 1, 0, 0], 0.25, 2, "Jig", s68, [s34, s44, s54], [.medium, .hard]),
            m("rhym_th_take5", "Take Five", rmLoc("Jazz classic → 5/4", pl: "Klasyk jazzu → 5/4"), [2, 0, 0, 1, 0], 0.33, 2, "Take Five", s54, [s44, s68, s78], [.hard, .ultimate, .godlike])
        ]
    }()

    // MARK: - Pools & Generators

    var allRhythmMeterItems: [RhythmMeterItem] { Self.rhythmMeterCatalog }

    func rhythmMeterPool(for level: GameLevel) -> [RhythmMeterItem] {
        Self.rhythmMeterCatalog.filter { $0.levels.contains(level) }
    }

    private func rmMaxTime(for level: GameLevel, isMulti: Bool) -> Double {
        let base: Double
        switch level {
        case .beginner: base = 14
        case .easy: base = 15
        case .medium: base = 16
        case .hard: base = 16
        case .ultimate: base = 17
        case .godlike: base = 18
        }
        return isMulti ? base + 3 : base
    }

    func generateRhythmMeter(level: GameLevel, maxTime: Double) -> Question {
        let pool = rhythmMeterPool(for: level)
        let item = pool.randomElement() ?? Self.rhythmMeterCatalog[0]
        return makeRhythmMeterQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeRhythmMeterQuestion(from item: RhythmMeterItem, level: GameLevel, maxTime: Double) -> Question {
        let lang = rmLangCode()
        switch item.kind {
        case .audioChoice(let pKey, let pFb, let sKey, let sFb, let events, let reveal, let correct, let dists):
            var entries: [([String: String], Bool)] = [(correct, true)] + dists.map { ($0, false) }
            entries.shuffle()
            let opts = entries.map { $0.0[lang] ?? $0.0["en"] ?? "" }
            let correctIdx = entries.firstIndex(where: { $0.1 }) ?? 0
            return Question(
                itemKey: item.key,
                text: rmLocalized(pKey, fallback: pFb),
                subtext: rmLocalized(sKey, fallback: sFb),
                options: opts,
                correctIndex: correctIdx,
                maxTime: rmMaxTime(for: level, isMulti: false),
                promptImageCaption: reveal,
                audioPrompt: .toneSequence(events: events, visualHint: item.badge),
                autoPlayAudioPrompt: true
            )

        case .theoryMultiSelect(let prompt, let rawOptions):
            let shuffled = rawOptions.shuffled()
            let opts = shuffled.map { $0.0[lang] ?? $0.0["en"] ?? "" }
            var correctIndices = Set<Int>()
            for (idx, entry) in shuffled.enumerated() where entry.1 {
                correctIndices.insert(idx)
            }
            return Question(
                itemKey: item.key,
                text: prompt[lang] ?? prompt["en"] ?? item.badge,
                subtext: rmLocalized("rhym_subtext_multiselect", fallback: "Select all matching meters or terms"),
                options: opts,
                correctIndex: correctIndices.min() ?? 0,
                maxTime: rmMaxTime(for: level, isMulti: true),
                interactionMode: .multiSelect(correctIndices: correctIndices)
            )
        }
    }
}
