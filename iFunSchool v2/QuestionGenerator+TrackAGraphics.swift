import Foundation

// MARK: - Track A (Generated Graphics Games: A2 Analog Clock, A9 Music Notation, A11 Traffic Signs, A3 Country Silhouettes)

struct AnalogClockItem {
    let key: String
    let assetName: String
    let shownHour: Int
    let shownMinute: Int
    let offsetMinutes: Int
    let level: GameLevel

    var targetTime: (hour: Int, minute: Int) {
        let total = ((shownHour % 12) * 60 + shownMinute + offsetMinutes + 720) % 720
        let h = total / 60 == 0 ? 12 : total / 60
        let m = total % 60
        return (h, m)
    }

    var formattedShownTime: String {
        String(format: "%d:%02d", shownHour, shownMinute)
    }

    var formattedAnswer: String {
        let t = targetTime
        return String(format: "%d:%02d", t.hour, t.minute)
    }

    var caption: String? {
        guard offsetMinutes != 0 else { return nil }
        return offsetMinutes > 0 ? "+\(offsetMinutes) min" : "\(offsetMinutes) min"
    }
}

struct MusicNotationItem {
    let key: String
    let assetName: String
    let answers: [String: String]
    let group: String
    let level: GameLevel
}

struct TrafficSignItem {
    let key: String
    let assetName: String
    let answers: [String: String]
    let group: String
    let level: GameLevel
}

struct CountrySilhouetteItem {
    let key: String
    let countryName: String
    let assetName: String
    let level: GameLevel
}

extension QuestionGenerator {

    fileprivate func ltr(_ s: String) -> String {
        "\u{2066}\(s)\u{2069}"
    }

    // MARK: - 30. Analog Clock / Telling Time (A2)

    var allAnalogClockItems: [AnalogClockItem] {
        Self.analogClockStorage
    }

    private static let analogClockStorage: [AnalogClockItem] = {
        var items: [AnalogClockItem] = []

        // Beginner (18): Full hours & half hours on numbered dial
        let beginnerTimes: [(Int, Int)] = [
            (1,0), (2,0), (3,0), (4,0), (5,0), (6,0),
            (7,0), (8,0), (9,0), (10,0), (11,0), (12,0),
            (1,30), (3,30), (5,30), (7,30), (9,30), (11,30)
        ]
        for (h, m) in beginnerTimes {
            let id = String(format: "clock_n_%02d%02d", h, m)
            items.append(AnalogClockItem(key: id, assetName: id, shownHour: h, shownMinute: m, offsetMinutes: 0, level: .beginner))
        }

        // Easy (18): Quarter hours + 10-minute marks on numbered dial
        let easyTimes: [(Int, Int)] = [
            (1,15), (2,15), (4,15), (6,15), (8,15), (10,15),
            (3,45), (5,45), (7,45), (9,45), (11,45), (12,45),
            (1,10), (2,20), (4,40), (5,50), (8,20), (10,50)
        ]
        for (h, m) in easyTimes {
            let id = String(format: "clock_n_%02d%02d", h, m)
            items.append(AnalogClockItem(key: id, assetName: id, shownHour: h, shownMinute: m, offsetMinutes: 0, level: .easy))
        }

        // Medium (18): 5-minute intervals on numbered dial
        let mediumTimes: [(Int, Int)] = [
            (1,5), (2,25), (3,35), (4,55), (5,5), (6,25),
            (7,35), (8,55), (9,5), (10,25), (11,35), (12,55),
            (1,55), (3,5), (5,25), (7,55), (9,35), (11,5)
        ]
        for (h, m) in mediumTimes {
            let id = String(format: "clock_n_%02d%02d", h, m)
            items.append(AnalogClockItem(key: id, assetName: id, shownHour: h, shownMinute: m, offsetMinutes: 0, level: .medium))
        }

        // Hard (18): Exact 1-minute precision on numbered dial
        let hardTimes: [(Int, Int)] = [
            (1,7), (2,14), (3,22), (4,38), (5,47), (6,3),
            (7,19), (8,31), (9,44), (10,52), (11,13), (12,27),
            (1,41), (3,56), (5,18), (7,9), (9,28), (11,49)
        ]
        for (h, m) in hardTimes {
            let id = String(format: "clock_n_%02d%02d", h, m)
            items.append(AnalogClockItem(key: id, assetName: id, shownHour: h, shownMinute: m, offsetMinutes: 0, level: .hard))
        }

        // Ultimate (18): Minimalist (9) + Roman (9) dials
        let ultMinTimes: [(Int, Int)] = [
            (1,20), (2,45), (4,10), (5,55), (7,15), (8,40), (10,5), (11,30), (12,50)
        ]
        for (h, m) in ultMinTimes {
            let id = String(format: "clock_m_%02d%02d", h, m)
            items.append(AnalogClockItem(key: id, assetName: id, shownHour: h, shownMinute: m, offsetMinutes: 0, level: .ultimate))
        }
        let ultRomanTimes: [(Int, Int)] = [
            (1,35), (3,15), (4,50), (6,20), (7,45), (9,10), (10,40), (11,5), (12,25)
        ]
        for (h, m) in ultRomanTimes {
            let id = String(format: "clock_r_%02d%02d", h, m)
            items.append(AnalogClockItem(key: id, assetName: id, shownHour: h, shownMinute: m, offsetMinutes: 0, level: .ultimate))
        }

        // Godlike (18): Minimalist dials with +/- minute offsets
        let godlikeSpecs: [(Int, Int, Int)] = [
            (1,15, 25), (2,30, -15), (3,40, 35), (4,25, -40), (5,10, 50), (6,50, -25),
            (7,5, 45), (8,55, -20), (9,20, 30), (10,35, -45), (11,45, 25), (12,10, -35),
            (1,50, 20), (3,5, -15), (5,40, 40), (6,15, -30), (8,25, 55), (9,55, -10)
        ]
        for (idx, spec) in godlikeSpecs.enumerated() {
            let asset = String(format: "clock_m_%02d%02d", spec.0, spec.1)
            let key = String(format: "clock_g_%02d", idx + 1)
            items.append(AnalogClockItem(key: key, assetName: asset, shownHour: spec.0, shownMinute: spec.1, offsetMinutes: spec.2, level: .godlike))
        }

        return items
    }()

    func analogClockPool(for level: GameLevel) -> [AnalogClockItem] {
        Self.analogClockStorage.filter { $0.level == level }
    }

    func generateAnalogClock(level: GameLevel, maxTime: Double) -> Question {
        let pool = analogClockPool(for: level)
        let item = pool.randomElement() ?? Self.analogClockStorage[0]
        return makeAnalogClockQuestion(from: item, maxTime: maxTime)
    }

    func makeAnalogClockQuestion(from item: AnalogClockItem, maxTime: Double) -> Question {
        let correct = item.formattedAnswer
        let target = item.targetTime

        func fmt(_ hRaw: Int, _ mRaw: Int) -> String {
            let mNorm = ((mRaw % 60) + 60) % 60
            var hNorm = hRaw % 12
            if hNorm <= 0 { hNorm += 12 }
            return String(format: "%d:%02d", hNorm, mNorm)
        }

        var distractorPool: [String] = []
        // Swapped hands / minute-as-hour trap
        if target.minute % 5 == 0 {
            let swappedH = target.minute / 5 == 0 ? 12 : target.minute / 5
            let swappedM = (target.hour % 12) * 5
            distractorPool.append(fmt(swappedH, swappedM))
        }
        // Adjacent hours & minute shifts matching tier precision
        distractorPool.append(fmt(target.hour + 1, target.minute))
        distractorPool.append(fmt(target.hour - 1, target.minute))
        switch item.level {
        case .beginner:
            distractorPool.append(fmt(target.hour, (target.minute + 30) % 60))
            distractorPool.append(fmt(target.hour + 1, (target.minute + 30) % 60))
            distractorPool.append(fmt(target.hour - 1, (target.minute + 30) % 60))
        case .easy:
            distractorPool.append(fmt(target.hour, target.minute + 15))
            distractorPool.append(fmt(target.hour, target.minute - 15))
            distractorPool.append(fmt(target.hour, 60 - target.minute))
        case .medium, .ultimate:
            distractorPool.append(fmt(target.hour, target.minute + 5))
            distractorPool.append(fmt(target.hour, target.minute - 5))
            distractorPool.append(fmt(target.hour, 60 - target.minute))
        case .hard:
            distractorPool.append(fmt(target.hour, target.minute + 1))
            distractorPool.append(fmt(target.hour, target.minute - 1))
            distractorPool.append(fmt(target.hour, target.minute + 5))
            distractorPool.append(fmt(target.hour, target.minute - 5))
        case .godlike:
            // Also include un-offset shown time & wrong-sign offset as high-value traps!
            distractorPool.append(item.formattedShownTime)
            let reverseTotal = ((item.shownHour % 12) * 60 + item.shownMinute - item.offsetMinutes + 720) % 720
            distractorPool.append(fmt(reverseTotal / 60, reverseTotal % 60))
            distractorPool.append(fmt(target.hour, target.minute + 10))
            distractorPool.append(fmt(target.hour, target.minute - 10))
        }
        distractorPool.append(fmt(target.hour + 2, target.minute))
        distractorPool.append(fmt(target.hour, target.minute + 10))
        distractorPool.append(fmt(target.hour, target.minute + 20))

        let options = makeStringOptions(correct: correct, distractors: distractorPool)
        let correctIdx = options.firstIndex(of: correct) ?? 0
        let subtextKey = item.offsetMinutes != 0 ? "prompt_clock_offset" : "prompt_clock_time"

        return Question(
            itemKey: item.key,
            text: "",
            subtext: NSLocalizedString(subtextKey, comment: "What time is it?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            flagImageName: item.assetName,
            promptImageCaption: item.caption
        )
    }

    // MARK: - 31. Music Notation — Visual (A9)

    var allMusicNotationItems: [MusicNotationItem] {
        Self.musicNotationStorage
    }

    private static let musicNotationStorage: [MusicNotationItem] = [
        // MARK: Beginner (18) — Clefs, Accidentals, Notes, Rests, Symbols
        MusicNotationItem(key: "music_treble_clef", assetName: "music_treble_clef", answers: ["en": "Treble Clef (G)", "pl": "Klucz wiolinowy", "de": "Violinschlüssel", "es": "Clave de Sol", "fr": "Clé de Sol", "he": "מפתח סול"], group: "beg_symbol", level: .beginner),
        MusicNotationItem(key: "music_bass_clef", assetName: "music_bass_clef", answers: ["en": "Bass Clef (F)", "pl": "Klucz basowy", "de": "Bassschlüssel", "es": "Clave de Fa", "fr": "Clé de Fa", "he": "מפתח פה"], group: "beg_symbol", level: .beginner),
        MusicNotationItem(key: "music_alto_clef", assetName: "music_alto_clef", answers: ["en": "Alto Clef (C)", "pl": "Klucz altowy", "de": "Altschlüssel", "es": "Clave de Do", "fr": "Clé d'Ut", "he": "מפתח דו (אלט)"], group: "beg_symbol", level: .beginner),
        MusicNotationItem(key: "music_sharp", assetName: "music_sharp", answers: ["en": "Sharp (♯)", "pl": "Krzyżyk (♯)", "de": "Kreuz (♯)", "es": "Sostenido (♯)", "fr": "Dièse (♯)", "he": "דיאז (♯)"], group: "beg_symbol", level: .beginner),
        MusicNotationItem(key: "music_flat", assetName: "music_flat", answers: ["en": "Flat (♭)", "pl": "Bemol (♭)", "de": "Be (♭)", "es": "Bemol (♭)", "fr": "Bémol (♭)", "he": "במול (♭)"], group: "beg_symbol", level: .beginner),
        MusicNotationItem(key: "music_natural", assetName: "music_natural", answers: ["en": "Natural (♮)", "pl": "Kasownik (♮)", "de": "Auflösungszeichen (♮)", "es": "Becuadro (♮)", "fr": "Bécarre (♮)", "he": "בקאר (♮)"], group: "beg_symbol", level: .beginner),
        MusicNotationItem(key: "music_double_sharp", assetName: "music_double_sharp", answers: ["en": "Double Sharp", "pl": "Krzyżyk podwójny", "de": "Doppelkreuz", "es": "Doble sostenido", "fr": "Double dièse", "he": "דיאז כפול"], group: "beg_symbol", level: .beginner),
        MusicNotationItem(key: "music_whole_note", assetName: "music_whole_note", answers: ["en": "Whole Note (4 beats)", "pl": "Cała nuta", "de": "Ganze Note", "es": "Redonda", "fr": "Ronde", "he": "תו שלם"], group: "beg_note", level: .beginner),
        MusicNotationItem(key: "music_half_note", assetName: "music_half_note", answers: ["en": "Half Note (2 beats)", "pl": "Półnuta", "de": "Halbe Note", "es": "Blanca", "fr": "Blanche", "he": "חצי תו"], group: "beg_note", level: .beginner),
        MusicNotationItem(key: "music_quarter_note", assetName: "music_quarter_note", answers: ["en": "Quarter Note (1 beat)", "pl": "Ćwierćnuta", "de": "Viertelnote", "es": "Negra", "fr": "Noire", "he": "רבע תו"], group: "beg_note", level: .beginner),
        MusicNotationItem(key: "music_eighth_note", assetName: "music_eighth_note", answers: ["en": "Eighth Note (1/2 beat)", "pl": "Ósemka", "de": "Achtelnote", "es": "Corchea", "fr": "Croche", "he": "שמינית"], group: "beg_note", level: .beginner),
        MusicNotationItem(key: "music_sixteenth_note", assetName: "music_sixteenth_note", answers: ["en": "Sixteenth Note (1/4)", "pl": "Szesnastka", "de": "Sechzehntelnote", "es": "Semicorchea", "fr": "Double-croche", "he": "חלק שש-עשרה"], group: "beg_note", level: .beginner),
        MusicNotationItem(key: "music_whole_rest", assetName: "music_whole_rest", answers: ["en": "Whole Rest", "pl": "Pauza całonutowa", "de": "Ganze Pause", "es": "Silencio de redonda", "fr": "Pause", "he": "הפסקת שלם"], group: "beg_rest", level: .beginner),
        MusicNotationItem(key: "music_half_rest", assetName: "music_half_rest", answers: ["en": "Half Rest", "pl": "Pauza półnutowa", "de": "Halbe Pause", "es": "Silencio de blanca", "fr": "Demi-pause", "he": "הפסקת חצי"], group: "beg_rest", level: .beginner),
        MusicNotationItem(key: "music_quarter_rest", assetName: "music_quarter_rest", answers: ["en": "Quarter Rest", "pl": "Pauza ćwierćnutowa", "de": "Viertelpause", "es": "Silencio de negra", "fr": "Soupir", "he": "הפסקת רבע"], group: "beg_rest", level: .beginner),
        MusicNotationItem(key: "music_eighth_rest", assetName: "music_eighth_rest", answers: ["en": "Eighth Rest", "pl": "Pauza ósemkowa", "de": "Achtelpause", "es": "Silencio de corchea", "fr": "Demi-soupir", "he": "הפסקת שמינית"], group: "beg_rest", level: .beginner),
        MusicNotationItem(key: "music_repeat_sign", assetName: "music_repeat_sign", answers: ["en": "Repeat Sign", "pl": "Znak repetycji", "de": "Wiederholungszeichen", "es": "Barra de repetición", "fr": "Barre de reprise", "he": "סימן חזרה"], group: "beg_symbol", level: .beginner),
        MusicNotationItem(key: "music_fermata", assetName: "music_fermata", answers: ["en": "Fermata (Hold)", "pl": "Fermata", "de": "Fermate", "es": "Calderón", "fr": "Point d'orgue", "he": "פרמטה (השהיה)"], group: "beg_symbol", level: .beginner),

        // MARK: Easy (18) — Treble Clef Notes (Localized H vs B in pl/de, Solfege in es/fr)
        MusicNotationItem(key: "music_t_c4", assetName: "music_t_c4", answers: ["en": "C4 (Middle C)", "pl": "c¹ (C4)", "de": "c' (C4)", "es": "Do 4 (Central)", "fr": "Do 3 (Central)", "he": "דו (C4)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_d4", assetName: "music_t_d4", answers: ["en": "D4", "pl": "d¹ (D4)", "de": "d' (D4)", "es": "Re 4", "fr": "Ré 3 (D4)", "he": "רה (D4)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_e4", assetName: "music_t_e4", answers: ["en": "E4", "pl": "e¹ (E4)", "de": "e' (E4)", "es": "Mi 4", "fr": "Mi 3 (E4)", "he": "מי (E4)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_f4", assetName: "music_t_f4", answers: ["en": "F4", "pl": "f¹ (F4)", "de": "f' (F4)", "es": "Fa 4", "fr": "Fa 3 (F4)", "he": "פה (F4)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_g4", assetName: "music_t_g4", answers: ["en": "G4", "pl": "g¹ (G4)", "de": "g' (G4)", "es": "Sol 4", "fr": "Sol 3 (G4)", "he": "סול (G4)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_a4", assetName: "music_t_a4", answers: ["en": "A4", "pl": "a¹ (A4)", "de": "a' (A4)", "es": "La 4", "fr": "La 3 (A4)", "he": "לה (A4)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_b4", assetName: "music_t_b4", answers: ["en": "B4", "pl": "h¹ (H4)", "de": "h' (H4)", "es": "Si 4", "fr": "Si 3 (B4)", "he": "סי (B4)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_c5", assetName: "music_t_c5", answers: ["en": "C5", "pl": "c² (C5)", "de": "c'' (C5)", "es": "Do 5", "fr": "Do 4 (C5)", "he": "דו (C5)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_d5", assetName: "music_t_d5", answers: ["en": "D5", "pl": "d² (D5)", "de": "d'' (D5)", "es": "Re 5", "fr": "Ré 4 (D5)", "he": "רה (D5)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_e5", assetName: "music_t_e5", answers: ["en": "E5", "pl": "e² (E5)", "de": "e'' (E5)", "es": "Mi 5", "fr": "Mi 4 (E5)", "he": "מי (E5)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_f5", assetName: "music_t_f5", answers: ["en": "F5", "pl": "f² (F5)", "de": "f'' (F5)", "es": "Fa 5", "fr": "Fa 4 (F5)", "he": "פה (F5)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_g5", assetName: "music_t_g5", answers: ["en": "G5", "pl": "g² (G5)", "de": "g'' (G5)", "es": "Sol 5", "fr": "Sol 4 (G5)", "he": "סול (G5)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_a5", assetName: "music_t_a5", answers: ["en": "A5", "pl": "a² (A5)", "de": "a'' (A5)", "es": "La 5", "fr": "La 4 (A5)", "he": "לה (A5)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_fs4", assetName: "music_t_fs4", answers: ["en": "F♯4", "pl": "fis¹ (F♯4)", "de": "fis' (F♯4)", "es": "Fa♯ 4", "fr": "Fa♯ 3", "he": "פה דיאז (F♯4)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_bb4", assetName: "music_t_bb4", answers: ["en": "B♭4", "pl": "b¹ (B♭4)", "de": "b' (B♭4)", "es": "Si♭ 4", "fr": "Si♭ 3", "he": "סי במול (B♭4)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_cs5", assetName: "music_t_cs5", answers: ["en": "C♯5", "pl": "cis² (C♯5)", "de": "cis'' (C♯5)", "es": "Do♯ 5", "fr": "Do♯ 4", "he": "דו דיאז (C♯5)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_eb5", assetName: "music_t_eb5", answers: ["en": "E♭5", "pl": "es² (E♭5)", "de": "es'' (E♭5)", "es": "Mi♭ 5", "fr": "Mi♭ 4", "he": "מי במול (E♭5)"], group: "treble", level: .easy),
        MusicNotationItem(key: "music_t_fs5", assetName: "music_t_fs5", answers: ["en": "F♯5", "pl": "fis² (F♯5)", "de": "fis'' (F♯5)", "es": "Fa♯ 5", "fr": "Fa♯ 4", "he": "פה דיאז (F♯5)"], group: "treble", level: .easy),

        // MARK: Medium (18) — Bass Clef Notes + Time Signatures + Dynamics
        MusicNotationItem(key: "music_b_g2", assetName: "music_b_g2", answers: ["en": "G2", "pl": "G (G2)", "de": "G (G2)", "es": "Sol 2", "fr": "Sol 1 (G2)", "he": "סול (G2)"], group: "bass", level: .medium),
        MusicNotationItem(key: "music_b_a2", assetName: "music_b_a2", answers: ["en": "A2", "pl": "A (A2)", "de": "A (A2)", "es": "La 2", "fr": "La 1 (A2)", "he": "לה (A2)"], group: "bass", level: .medium),
        MusicNotationItem(key: "music_b_b2", assetName: "music_b_b2", answers: ["en": "B2", "pl": "H (H2)", "de": "H (H2)", "es": "Si 2", "fr": "Si 1 (B2)", "he": "סי (B2)"], group: "bass", level: .medium),
        MusicNotationItem(key: "music_b_c3", assetName: "music_b_c3", answers: ["en": "C3", "pl": "c (C3)", "de": "c (C3)", "es": "Do 3", "fr": "Do 2 (C3)", "he": "דו (C3)"], group: "bass", level: .medium),
        MusicNotationItem(key: "music_b_d3", assetName: "music_b_d3", answers: ["en": "D3", "pl": "d (D3)", "de": "d (D3)", "es": "Re 3", "fr": "Ré 2 (D3)", "he": "רה (D3)"], group: "bass", level: .medium),
        MusicNotationItem(key: "music_b_e3", assetName: "music_b_e3", answers: ["en": "E3", "pl": "e (E3)", "de": "e (E3)", "es": "Mi 3", "fr": "Mi 2 (E3)", "he": "מי (E3)"], group: "bass", level: .medium),
        MusicNotationItem(key: "music_b_f3", assetName: "music_b_f3", answers: ["en": "F3", "pl": "f (F3)", "de": "f (F3)", "es": "Fa 3", "fr": "Fa 2 (F3)", "he": "פה (F3)"], group: "bass", level: .medium),
        MusicNotationItem(key: "music_b_g3", assetName: "music_b_g3", answers: ["en": "G3", "pl": "g (G3)", "de": "g (G3)", "es": "Sol 3", "fr": "Sol 2 (G3)", "he": "סול (G3)"], group: "bass", level: .medium),
        MusicNotationItem(key: "music_b_a3", assetName: "music_b_a3", answers: ["en": "A3", "pl": "a (A3)", "de": "a (A3)", "es": "La 3", "fr": "La 2 (A3)", "he": "לה (A3)"], group: "bass", level: .medium),
        MusicNotationItem(key: "music_b_c4", assetName: "music_b_c4", answers: ["en": "C4 (Middle C)", "pl": "c¹ (C4)", "de": "c' (C4)", "es": "Do 4 (Central)", "fr": "Do 3 (Central)", "he": "דו (C4)"], group: "bass", level: .medium),
        MusicNotationItem(key: "music_ts_2_4", assetName: "music_ts_2_4", answers: ["en": "2 quarter beats / bar", "pl": "2 ćwierćnuty w takcie", "de": "2 Viertel pro Takt", "es": "2 negras por compás", "fr": "2 noires par mesure", "he": "2 רבעים בתיבה"], group: "timesig", level: .medium),
        MusicNotationItem(key: "music_ts_3_4", assetName: "music_ts_3_4", answers: ["en": "3 quarter beats (Waltz)", "pl": "3 ćwierćnuty (Walc)", "de": "3 Viertel (Walzer)", "es": "3 negras (Vals)", "fr": "3 noires (Valse)", "he": "3 רבעים (ואלס)"], group: "timesig", level: .medium),
        MusicNotationItem(key: "music_ts_4_4", assetName: "music_ts_4_4", answers: ["en": "4 quarter beats (Common)", "pl": "4 ćwierćnuty w takcie", "de": "4 Viertel pro Takt", "es": "4 negras por compás", "fr": "4 noires par mesure", "he": "4 רבעים בתיבה"], group: "timesig", level: .medium),
        MusicNotationItem(key: "music_ts_6_8", assetName: "music_ts_6_8", answers: ["en": "6 eighth beats / bar", "pl": "6 ósemek w takcie", "de": "6 Achtel pro Takt", "es": "6 corcheas por compás", "fr": "6 croches par mesure", "he": "6 שמיניות בתיבה"], group: "timesig", level: .medium),
        MusicNotationItem(key: "music_dyn_pp", assetName: "music_dyn_pp", answers: ["en": "Very soft (Pianissimo)", "pl": "Bardzo cicho", "de": "Sehr leise", "es": "Muy suave", "fr": "Très doux", "he": "חלש מאוד"], group: "dynamic", level: .medium),
        MusicNotationItem(key: "music_dyn_p", assetName: "music_dyn_p", answers: ["en": "Soft (Piano)", "pl": "Cicho", "de": "Leise", "es": "Suave", "fr": "Doux", "he": "חלש"], group: "dynamic", level: .medium),
        MusicNotationItem(key: "music_dyn_mf", assetName: "music_dyn_mf", answers: ["en": "Moderately loud", "pl": "Średnio głośno", "de": "Mäßig laut", "es": "Medio fuerte", "fr": "Assez fort", "he": "בינוני-חזק"], group: "dynamic", level: .medium),
        MusicNotationItem(key: "music_dyn_ff", assetName: "music_dyn_ff", answers: ["en": "Very loud (Fortissimo)", "pl": "Bardzo głośno", "de": "Sehr laut", "es": "Muy fuerte", "fr": "Très fort", "he": "חזק מאוד"], group: "dynamic", level: .medium),

        // MARK: Hard (18) — Key Signatures + High/Low Ledger Lines
        MusicNotationItem(key: "music_ks_0", assetName: "music_ks_0", answers: ["en": "C Major", "pl": "C-dur", "de": "C-Dur", "es": "Do Mayor", "fr": "Do Majeur", "he": "דו מז׳ור"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_1s", assetName: "music_ks_1s", answers: ["en": "G Major (1♯)", "pl": "G-dur (1♯)", "de": "G-Dur (1♯)", "es": "Sol Mayor (1♯)", "fr": "Sol Majeur (1♯)", "he": "סול מז׳ור (1♯)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_2s", assetName: "music_ks_2s", answers: ["en": "D Major (2♯)", "pl": "D-dur (2♯)", "de": "D-Dur (2♯)", "es": "Re Mayor (2♯)", "fr": "Ré Majeur (2♯)", "he": "רה מז׳ור (2♯)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_3s", assetName: "music_ks_3s", answers: ["en": "A Major (3♯)", "pl": "A-dur (3♯)", "de": "A-Dur (3♯)", "es": "La Mayor (3♯)", "fr": "La Majeur (3♯)", "he": "לה מז׳ור (3♯)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_4s", assetName: "music_ks_4s", answers: ["en": "E Major (4♯)", "pl": "E-dur (4♯)", "de": "E-Dur (4♯)", "es": "Mi Mayor (4♯)", "fr": "Mi Majeur (4♯)", "he": "מי מז׳ור (4♯)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_5s", assetName: "music_ks_5s", answers: ["en": "B Major (5♯)", "pl": "H-dur (5♯)", "de": "H-Dur (5♯)", "es": "Si Mayor (5♯)", "fr": "Si Majeur (5♯)", "he": "סי מז׳ור (5♯)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_6s", assetName: "music_ks_6s", answers: ["en": "F♯ Major (6♯)", "pl": "Fis-dur (6♯)", "de": "Fis-Dur (6♯)", "es": "Fa♯ Mayor (6♯)", "fr": "Fa♯ Majeur (6♯)", "he": "פה♯ מז׳ור (6♯)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_1f", assetName: "music_ks_1f", answers: ["en": "F Major (1♭)", "pl": "F-dur (1♭)", "de": "F-Dur (1♭)", "es": "Fa Mayor (1♭)", "fr": "Fa Majeur (1♭)", "he": "פה מז׳ור (1♭)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_2f", assetName: "music_ks_2f", answers: ["en": "B♭ Major (2♭)", "pl": "B-dur (2♭)", "de": "B-Dur (2♭)", "es": "Si♭ Mayor (2♭)", "fr": "Si♭ Majeur (2♭)", "he": "סי♭ מז׳ור (2♭)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_3f", assetName: "music_ks_3f", answers: ["en": "E♭ Major (3♭)", "pl": "Es-dur (3♭)", "de": "Es-Dur (3♭)", "es": "Mi♭ Mayor (3♭)", "fr": "Mi♭ Majeur (3♭)", "he": "מי♭ מז׳ור (3♭)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_4f", assetName: "music_ks_4f", answers: ["en": "A♭ Major (4♭)", "pl": "As-dur (4♭)", "de": "As-Dur (4♭)", "es": "La♭ Mayor (4♭)", "fr": "La♭ Majeur (4♭)", "he": "לה♭ מז׳ור (4♭)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_ks_5f", assetName: "music_ks_5f", answers: ["en": "D♭ Major (5♭)", "pl": "Des-dur (5♭)", "de": "Des-Dur (5♭)", "es": "Re♭ Mayor (5♭)", "fr": "Ré♭ Majeur (5♭)", "he": "רה♭ מז׳ור (5♭)"], group: "keysig", level: .hard),
        MusicNotationItem(key: "music_t_b5", assetName: "music_t_b5", answers: ["en": "B5", "pl": "h² (H5)", "de": "h'' (H5)", "es": "Si 5", "fr": "Si 4 (B5)", "he": "סי (B5)"], group: "ledger", level: .hard),
        MusicNotationItem(key: "music_t_c6", assetName: "music_t_c6", answers: ["en": "C6", "pl": "c³ (C6)", "de": "c''' (C6)", "es": "Do 6", "fr": "Do 5 (C6)", "he": "דו (C6)"], group: "ledger", level: .hard),
        MusicNotationItem(key: "music_t_a3", assetName: "music_t_a3", answers: ["en": "A3", "pl": "a (A3)", "de": "a (A3)", "es": "La 3", "fr": "La 2 (A3)", "he": "לה (A3)"], group: "ledger", level: .hard),
        MusicNotationItem(key: "music_b_e2", assetName: "music_b_e2", answers: ["en": "E2", "pl": "E (E2)", "de": "E (E2)", "es": "Mi 2", "fr": "Mi 1 (E2)", "he": "מי (E2)"], group: "ledger", level: .hard),
        MusicNotationItem(key: "music_b_f2", assetName: "music_b_f2", answers: ["en": "F2", "pl": "F (F2)", "de": "F (F2)", "es": "Fa 2", "fr": "Fa 1 (F2)", "he": "פה (F2)"], group: "ledger", level: .hard),
        MusicNotationItem(key: "music_b_d4", assetName: "music_b_d4", answers: ["en": "D4", "pl": "d¹ (D4)", "de": "d' (D4)", "es": "Re 4", "fr": "Ré 3 (D4)", "he": "רה (D4)"], group: "ledger", level: .hard),

        // MARK: Ultimate (18) — Intervals + Tempo/Articulation
        MusicNotationItem(key: "music_int_min2", assetName: "music_int_min2", answers: ["en": "Minor 2nd", "pl": "Sekunda mała", "de": "Kleine Sekunde", "es": "Segunda menor", "fr": "Seconde mineure", "he": "סקונדה קטנה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_maj2", assetName: "music_int_maj2", answers: ["en": "Major 2nd", "pl": "Sekunda wielka", "de": "Große Sekunde", "es": "Segunda mayor", "fr": "Seconde majeure", "he": "סקונדה גדולה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_min3", assetName: "music_int_min3", answers: ["en": "Minor 3rd", "pl": "Tercja mała", "de": "Kleine Terz", "es": "Tercera menor", "fr": "Tierce mineure", "he": "טרצה קטנה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_maj3", assetName: "music_int_maj3", answers: ["en": "Major 3rd", "pl": "Tercja wielka", "de": "Große Terz", "es": "Tercera mayor", "fr": "Tierce majeure", "he": "טרצה גדולה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_p4", assetName: "music_int_p4", answers: ["en": "Perfect 4th", "pl": "Kwarta czysta", "de": "Reine Quarte", "es": "Cuarta justa", "fr": "Quarte juste", "he": "קוורטה זכה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_tt", assetName: "music_int_tt", answers: ["en": "Tritone (Aug 4th)", "pl": "Tryton (Kwarta zw.)", "de": "Tritonus", "es": "Tritono", "fr": "Triton", "he": "טריטון"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_p5", assetName: "music_int_p5", answers: ["en": "Perfect 5th", "pl": "Kwinta czysta", "de": "Reine Quinte", "es": "Quinta justa", "fr": "Quinte juste", "he": "קווינטה זכה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_min6", assetName: "music_int_min6", answers: ["en": "Minor 6th", "pl": "Seksta mała", "de": "Kleine Sexte", "es": "Sexta menor", "fr": "Sixte mineure", "he": "סקסטה קטנה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_maj6", assetName: "music_int_maj6", answers: ["en": "Major 6th", "pl": "Seksta wielka", "de": "Große Sexte", "es": "Sexta mayor", "fr": "Sixte majeure", "he": "סקסטה גדולה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_min7", assetName: "music_int_min7", answers: ["en": "Minor 7th", "pl": "Septyma mała", "de": "Kleine Septime", "es": "Séptima menor", "fr": "Septième mineure", "he": "ספטימה קטנה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_maj7", assetName: "music_int_maj7", answers: ["en": "Major 7th", "pl": "Septyma wielka", "de": "Große Septime", "es": "Séptima mayor", "fr": "Septième majeure", "he": "ספטימה גדולה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_int_p8", assetName: "music_int_p8", answers: ["en": "Octave", "pl": "Oktawa", "de": "Oktave", "es": "Octava", "fr": "Octave", "he": "אוקטבה"], group: "interval", level: .ultimate),
        MusicNotationItem(key: "music_tempo_largo", assetName: "music_tempo_largo", answers: ["en": "Very slow & broad", "pl": "Bardzo wolno, szeroko", "de": "Sehr langsam, breit", "es": "Muy lento y amplio", "fr": "Très lent et large", "he": "איטי מאוד ורחב"], group: "tempo", level: .ultimate),
        MusicNotationItem(key: "music_tempo_adagio", assetName: "music_tempo_adagio", answers: ["en": "Slow & stately", "pl": "Wolno, spokojnie", "de": "Langsam, ruhig", "es": "Lento y reposado", "fr": "Lent et posé", "he": "איטי ושלו"], group: "tempo", level: .ultimate),
        MusicNotationItem(key: "music_tempo_andante", assetName: "music_tempo_andante", answers: ["en": "Walking pace", "pl": "W tempie chodu", "de": "Gehend (mäßig)", "es": "A paso moderado", "fr": "Allant (modéré)", "he": "קצב הליכה"], group: "tempo", level: .ultimate),
        MusicNotationItem(key: "music_tempo_allegro", assetName: "music_tempo_allegro", answers: ["en": "Fast & lively", "pl": "Szybko, wesoło", "de": "Schnell, fröhlich", "es": "Rápido y alegre", "fr": "Rapide et gai", "he": "מהיר ועליז"], group: "tempo", level: .ultimate),
        MusicNotationItem(key: "music_tempo_presto", assetName: "music_tempo_presto", answers: ["en": "Very fast", "pl": "Bardzo szybko", "de": "Sehr schnell", "es": "Muy rápido", "fr": "Très rapide", "he": "מהיר מאוד"], group: "tempo", level: .ultimate),
        MusicNotationItem(key: "music_art_staccato", assetName: "music_art_staccato", answers: ["en": "Staccato (Detached)", "pl": "Staccato (Krótko)", "de": "Staccato (Kurz)", "es": "Staccato (Corto)", "fr": "Staccato (Piqué)", "he": "סטקטו (קצר ומנותק)"], group: "tempo", level: .ultimate),

        // MARK: Godlike (18) — Triads & 7th Chords
        MusicNotationItem(key: "music_ch_cmaj", assetName: "music_ch_cmaj", answers: ["en": "C Major", "pl": "C-dur", "de": "C-Dur", "es": "Do Mayor", "fr": "Do Majeur", "he": "דו מז׳ור"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_cmin", assetName: "music_ch_cmin", answers: ["en": "C Minor", "pl": "c-moll", "de": "c-Moll", "es": "Do menor", "fr": "Do mineur", "he": "דו מינור"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_cdim", assetName: "music_ch_cdim", answers: ["en": "C Diminished", "pl": "C zmniejszony", "de": "C vermindert", "es": "Do disminuido", "fr": "Do diminué", "he": "דו מוקטן"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_caug", assetName: "music_ch_caug", answers: ["en": "C Augmented", "pl": "C zwiększony", "de": "C übermäßig", "es": "Do aumentado", "fr": "Do augmenté", "he": "דו מוגדל"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_gmaj", assetName: "music_ch_gmaj", answers: ["en": "G Major", "pl": "G-dur", "de": "G-Dur", "es": "Sol Mayor", "fr": "Sol Majeur", "he": "סול מז׳ור"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_gmin", assetName: "music_ch_gmin", answers: ["en": "G Minor", "pl": "g-moll", "de": "g-Moll", "es": "Sol menor", "fr": "Sol mineur", "he": "סול מינור"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_dmaj", assetName: "music_ch_dmaj", answers: ["en": "D Major", "pl": "D-dur", "de": "D-Dur", "es": "Re Mayor", "fr": "Ré Majeur", "he": "רה מז׳ור"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_dmin", assetName: "music_ch_dmin", answers: ["en": "D Minor", "pl": "d-moll", "de": "d-Moll", "es": "Re menor", "fr": "Ré mineur", "he": "רה מינור"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_fmaj", assetName: "music_ch_fmaj", answers: ["en": "F Major", "pl": "F-dur", "de": "F-Dur", "es": "Fa Mayor", "fr": "Fa Majeur", "he": "פה מז׳ור"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_fmin", assetName: "music_ch_fmin", answers: ["en": "F Minor", "pl": "f-moll", "de": "f-Moll", "es": "Fa menor", "fr": "Fa mineur", "he": "פה מינור"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_amaj", assetName: "music_ch_amaj", answers: ["en": "A Major", "pl": "A-dur", "de": "A-Dur", "es": "La Mayor", "fr": "La Majeur", "he": "לה מז׳ור"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_amin", assetName: "music_ch_amin", answers: ["en": "A Minor", "pl": "a-moll", "de": "a-Moll", "es": "La menor", "fr": "La mineur", "he": "לה מינור"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_cmaj7", assetName: "music_ch_cmaj7", answers: ["en": "C Major 7th", "pl": "Cmaj7", "de": "Cmaj7", "es": "Do Mayor 7", "fr": "Do Majeur 7", "he": "דו מז׳ור 7"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_c7", assetName: "music_ch_c7", answers: ["en": "C Dominant 7th (C7)", "pl": "C7 (Dominantowy)", "de": "C7 (Dominantsept)", "es": "Do7 (Dominante)", "fr": "Do7 (Dominante)", "he": "דו7 (דומיננט)"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_cmin7", assetName: "music_ch_cmin7", answers: ["en": "C Minor 7th (Cm7)", "pl": "Cm7", "de": "Cm7", "es": "Do menor 7", "fr": "Do mineur 7", "he": "דו מינור 7"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_g7", assetName: "music_ch_g7", answers: ["en": "G Dominant 7th (G7)", "pl": "G7 (Dominantowy)", "de": "G7 (Dominantsept)", "es": "Sol7 (Dominante)", "fr": "Sol7 (Dominante)", "he": "סול7 (דומיננט)"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_fsdim", assetName: "music_ch_fsdim", answers: ["en": "F♯ Diminished", "pl": "Fis zmniejszony", "de": "Fis vermindert", "es": "Fa♯ disminuido", "fr": "Fa♯ diminué", "he": "פה♯ מוקטן"], group: "chord", level: .godlike),
        MusicNotationItem(key: "music_ch_ebmaj", assetName: "music_ch_ebmaj", answers: ["en": "E♭ Major", "pl": "Es-dur", "de": "Es-Dur", "es": "Mi♭ Mayor", "fr": "Mi♭ Majeur", "he": "מי♭ מז׳ור"], group: "chord", level: .godlike)
    ]

    func localizedMusicAnswer(for item: MusicNotationItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.answers[lang] ?? item.answers["en"] ?? item.key
    }

    func musicNotationPool(for level: GameLevel) -> [MusicNotationItem] {
        Self.musicNotationStorage.filter { $0.level == level }
    }

    func generateMusicNotation(level: GameLevel, maxTime: Double) -> Question {
        let pool = musicNotationPool(for: level)
        let item = pool.randomElement() ?? Self.musicNotationStorage[0]
        return makeMusicNotationQuestion(from: item, maxTime: maxTime)
    }

    func makeMusicNotationQuestion(from item: MusicNotationItem, maxTime: Double) -> Question {
        let correct = localizedMusicAnswer(for: item)
        let sameGroup = Self.musicNotationStorage
            .filter { $0.group == item.group && $0.key != item.key }
            .map { localizedMusicAnswer(for: $0) }
            .shuffled()
        let sameLevel = Self.musicNotationStorage
            .filter { $0.level == item.level && $0.key != item.key }
            .map { localizedMusicAnswer(for: $0) }
            .shuffled()

        let options = makeStringOptions(correct: correct, distractors: sameGroup + sameLevel)
        let correctIdx = options.firstIndex(of: correct) ?? 0

        let subtextKey: String
        switch item.group {
        case "timesig": subtextKey = "prompt_music_time_sig"
        case "dynamic": subtextKey = "prompt_music_dynamic"
        case "keysig": subtextKey = "prompt_music_key_sig"
        case "interval": subtextKey = "prompt_music_interval"
        case "tempo": subtextKey = "prompt_music_tempo"
        case "chord": subtextKey = "prompt_music_chord"
        default: subtextKey = "prompt_music_identify"
        }

        return Question(
            itemKey: item.key,
            text: "",
            subtext: NSLocalizedString(subtextKey, comment: "Identify music notation"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            flagImageName: item.assetName
        )
    }

    // MARK: - 32. Road & Traffic Signs (A11)

    var allTrafficSignItems: [TrafficSignItem] {
        trafficSignItems(for: TrafficSignRegion.selectedRegion)
    }

    func trafficSignItems(for region: TrafficSignRegion) -> [TrafficSignItem] {
        switch region {
        case .european: return Self.europeanTrafficSignsStorage
        case .polish: return Self.polishTrafficSignsStorage
        case .us: return Self.usTrafficSignsStorage
        }
    }

    private static let europeanTrafficSignsStorage: [TrafficSignItem] = [
        // MARK: Beginner (16)
        TrafficSignItem(key: "sign_stop", assetName: "sign_stop", answers: ["en": "Stop", "pl": "Stop", "de": "Halt! Vorfahrt gewähren", "es": "Alto (Stop)", "fr": "Stop", "he": "עצור"], group: "priority", level: .beginner),
        TrafficSignItem(key: "sign_yield", assetName: "sign_yield", answers: ["en": "Give Way (Yield)", "pl": "Ustąp pierwszeństwa", "de": "Vorfahrt gewähren", "es": "Ceda el paso", "fr": "Cédez le passage", "he": "תן זכות קדימה"], group: "priority", level: .beginner),
        TrafficSignItem(key: "sign_no_entry", assetName: "sign_no_entry", answers: ["en": "No Entry", "pl": "Zakaz wjazdu", "de": "Einfahrt verboten", "es": "Entrada prohibida", "fr": "Sens interdit", "he": "אין כניסה"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_road_closed", assetName: "sign_road_closed", answers: ["en": "Road Closed (All Vehicles)", "pl": "Zakaz ruchu", "de": "Verbot für Fahrzeuge aller Art", "es": "Circulación prohibida", "fr": "Circulation interdite", "he": "אין כניסה לכל רכב"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_speed_30", assetName: "sign_speed_30", answers: ["en": "Speed Limit 30", "pl": "Ograniczenie prędkości 30", "de": "Höchstgeschwindigkeit 30", "es": "Velocidad máxima 30", "fr": "Limitation à 30", "he": "מהירות מרבית 30"], group: "speed", level: .beginner),
        TrafficSignItem(key: "sign_speed_50", assetName: "sign_speed_50", answers: ["en": "Speed Limit 50", "pl": "Ograniczenie prędkości 50", "de": "Höchstgeschwindigkeit 50", "es": "Velocidad máxima 50", "fr": "Limitation à 50", "he": "מהירות מרבית 50"], group: "speed", level: .beginner),
        TrafficSignItem(key: "sign_parking", assetName: "sign_parking", answers: ["en": "Parking", "pl": "Parking", "de": "Parkplatz", "es": "Estacionamiento", "fr": "Stationnement", "he": "חניה"], group: "info", level: .beginner),
        TrafficSignItem(key: "sign_pedestrian_crossing", assetName: "sign_pedestrian_crossing", answers: ["en": "Pedestrian Crossing", "pl": "Przejście dla pieszych", "de": "Fußgängerüberweg", "es": "Paso de peatones", "fr": "Passage piéton", "he": "מעבר חציה"], group: "info", level: .beginner),
        TrafficSignItem(key: "sign_one_way", assetName: "sign_one_way", answers: ["en": "One-Way Street", "pl": "Droga jednokierunkowa", "de": "Einbahnstraße", "es": "Calle de sentido único", "fr": "Sens unique", "he": "רחוב חד-סטרי"], group: "info", level: .beginner),
        TrafficSignItem(key: "sign_mandatory_straight", assetName: "sign_mandatory_straight", answers: ["en": "Ahead Only", "pl": "Nakaz jazdy prosto", "de": "Geradeaus", "es": "Sentido obligatorio recto", "fr": "Tout droit obligatoire", "he": "נסיעה ישר בלבד"], group: "mandatory", level: .beginner),
        TrafficSignItem(key: "sign_mandatory_right", assetName: "sign_mandatory_right", answers: ["en": "Turn Right Only", "pl": "Nakaz jazdy w prawo", "de": "Rechts abbiegen", "es": "Giro obligatorio derecha", "fr": "Tourner à droite", "he": "פנייה ימינה בלבד"], group: "mandatory", level: .beginner),
        TrafficSignItem(key: "sign_mandatory_left", assetName: "sign_mandatory_left", answers: ["en": "Turn Left Only", "pl": "Nakaz jazdy w lewo", "de": "Links abbiegen", "es": "Giro obligatorio izquierda", "fr": "Tourner à gauche", "he": "פנייה שמאלה בלבד"], group: "mandatory", level: .beginner),
        TrafficSignItem(key: "sign_general_danger", assetName: "sign_general_danger", answers: ["en": "General Danger", "pl": "Inne niebezpieczeństwo", "de": "Gefahrstelle", "es": "Peligro indeterminado", "fr": "Danger", "he": "סכנה כללית"], group: "warning", level: .beginner),
        TrafficSignItem(key: "sign_no_pedestrians", assetName: "sign_no_pedestrians", answers: ["en": "No Pedestrians", "pl": "Zakaz ruchu pieszych", "de": "Verbot für Fußgänger", "es": "Prohibido peatones", "fr": "Interdit aux piétons", "he": "אסורה כניסה להולכי רגל"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_no_bicycles", assetName: "sign_no_bicycles", answers: ["en": "No Bicycles", "pl": "Zakaz wjazdu rowerów", "de": "Verbot für Radfahrer", "es": "Prohibido bicicletas", "fr": "Interdit aux vélos", "he": "אסורה כניסה לאופניים"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_no_trucks", assetName: "sign_no_trucks", answers: ["en": "No Heavy Trucks", "pl": "Zakaz wjazdu ciężarówek", "de": "Verbot für LKW", "es": "Prohibido camiones", "fr": "Interdit aux camions", "he": "אסורה כניסה למשאיות"], group: "ban", level: .beginner),

        // MARK: Easy (16) — Warning Triangles
        TrafficSignItem(key: "sign_warn_curve_right", assetName: "sign_warn_curve_right", answers: ["en": "Sharp Curve Right", "pl": "Niebezpieczny zakręt w prawo", "de": "Rechtskurve", "es": "Curva peligrosa derecha", "fr": "Virage à droite", "he": "עיקול חד ימינה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_curve_left", assetName: "sign_warn_curve_left", answers: ["en": "Sharp Curve Left", "pl": "Niebezpieczny zakręt w lewo", "de": "Linkskurve", "es": "Curva peligrosa izquierda", "fr": "Virage à gauche", "he": "עיקול חד שמאלה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_double_curve", assetName: "sign_warn_double_curve", answers: ["en": "Winding Road (Double Curve)", "pl": "Niebezpieczne zakręty", "de": "Doppelkurve", "es": "Curvas peligrosas", "fr": "Succession de virages", "he": "דרך מתפתלת"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_slippery", assetName: "sign_warn_slippery", answers: ["en": "Slippery Road", "pl": "Śliska jezdnia", "de": "Schleudergefahr", "es": "Pavimento deslizante", "fr": "Chaussée glissante", "he": "סכנת החלקה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_children", assetName: "sign_warn_children", answers: ["en": "Children / School Zone", "pl": "Uwaga dzieci", "de": "Kinder", "es": "Niños", "fr": "Endroit fréquenté par les enfants", "he": "ילדים בדרך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_roadworks", assetName: "sign_warn_roadworks", answers: ["en": "Roadworks Ahead", "pl": "Roboty na drodze", "de": "Baustelle", "es": "Obras", "fr": "Travaux", "he": "עבודות בדרך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_traffic_lights", assetName: "sign_warn_traffic_lights", answers: ["en": "Traffic Signals Ahead", "pl": "Sygnały świetlne", "de": "Lichtzeichenanlage", "es": "Semáforos", "fr": "Feux tricolores", "he": "רמזור לפניך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_deer", assetName: "sign_warn_deer", answers: ["en": "Wild Animals Crossing", "pl": "Dzikie zwierzęta", "de": "Wildwechsel", "es": "Paso de animales silvestres", "fr": "Passage d'animaux sauvages", "he": "חיות בר בדרך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_cattle", assetName: "sign_warn_cattle", answers: ["en": "Domestic Animals", "pl": "Zwierzęta gospodarskie", "de": "Viehtrieb", "es": "Paso de ganado", "fr": "Passage d'animaux domestiques", "he": "בעלי חיים מבויתים"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_narrow", assetName: "sign_warn_narrow", answers: ["en": "Road Narrows", "pl": "Zwężenie jezdni", "de": "Verengte Fahrbahn", "es": "Estrechamiento de calzada", "fr": "Chaussée rétrécie", "he": "היצרות הכביש"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_bump", assetName: "sign_warn_bump", answers: ["en": "Speed Bump / Hump", "pl": "Próg zwalniający / Garb", "de": "Unebene Fahrbahn", "es": "Resalto en la calzada", "fr": "Cassis ou dos-d'âne", "he": "פס האטה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_steep_hill", assetName: "sign_warn_steep_hill", answers: ["en": "Steep Descent (10%)", "pl": "Niebezpieczny zjazd (10%)", "de": "Gefälle (10%)", "es": "Bajada peligrosa (10%)", "fr": "Descente dangereuse (10%)", "he": "ירידה תלולה (10%)"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_falling_rocks", assetName: "sign_warn_falling_rocks", answers: ["en": "Falling Rocks", "pl": "Spadające odłamki skalne", "de": "Steinschlag", "es": "Desprendimientos", "fr": "Chute de pierres", "he": "מפולת אבנים"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_crosswind", assetName: "sign_warn_crosswind", answers: ["en": "Side Winds", "pl": "Boczny wiatr", "de": "Seitenwind", "es": "Viento transversal", "fr": "Vent latéral", "he": "רוח צד חזקה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_two_way", assetName: "sign_warn_two_way", answers: ["en": "Two-Way Traffic Ahead", "pl": "Ruch dwukierunkowy", "de": "Gegenverkehr", "es": "Circulación en dos sentidos", "fr": "Circulation à double sens", "he": "תנועה דו-סטרית"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_warn_icy", assetName: "sign_warn_icy", answers: ["en": "Ice or Snow Risk", "pl": "Oszronienie / Śnieg", "de": "Schnee- oder Eisglätte", "es": "Hielo o nieve", "fr": "Risque de verglas", "he": "סכנת קרח או שלג"], group: "warning", level: .easy),

        // MARK: Medium (16) — Mandatory & Prohibitory
        TrafficSignItem(key: "sign_roundabout", assetName: "sign_roundabout", answers: ["en": "Roundabout", "pl": "Rondo (Ruch okrężny)", "de": "Kreisverkehr", "es": "Glorieta (Rotonda)", "fr": "Carrefour giratoire", "he": "כיכר (מעגל תנועה)"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_cycle_path", assetName: "sign_cycle_path", answers: ["en": "Cycle Path", "pl": "Droga dla rowerów", "de": "Radweg", "es": "Vía para ciclos", "fr": "Piste cyclable", "he": "שביל אופניים"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_pedestrian_path", assetName: "sign_pedestrian_path", answers: ["en": "Footpath (Pedestrians Only)", "pl": "Droga dla pieszych", "de": "Gehweg", "es": "Camino para peatones", "fr": "Chemin pour piétons", "he": "שביל להולכי רגל"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_shared_path", assetName: "sign_shared_path", answers: ["en": "Shared Pedestrian & Cycle Path", "pl": "Droga dla pieszych i rowerów", "de": "Gemeinsamer Geh- und Radweg", "es": "Vía compartida", "fr": "Voie piétons et vélos", "he": "שביל משותף להולכי רגל ואופניים"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_bus_lane", assetName: "sign_bus_lane", answers: ["en": "Bus Lane Only", "pl": "Pas dla autobusów", "de": "Busspur", "es": "Carril bus", "fr": "Voie réservée aux bus", "he": "נתיב תחבורה ציבורית"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_min_speed_30", assetName: "sign_min_speed_30", answers: ["en": "Minimum Speed 30", "pl": "Prędkość minimalna 30", "de": "Mindestgeschwindigkeit 30", "es": "Velocidad mínima 30", "fr": "Vitesse minimale 30", "he": "מהירות מזערית 30"], group: "speed", level: .medium),
        TrafficSignItem(key: "sign_keep_right", assetName: "sign_keep_right", answers: ["en": "Keep Right", "pl": "Nakaz jazdy z prawej", "de": "Rechts vorbeifahren", "es": "Paso obligatorio derecha", "fr": "Contournement par la droite", "he": "עבור מימין"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_no_overtaking", assetName: "sign_no_overtaking", answers: ["en": "No Overtaking", "pl": "Zakaz wyprzedzania", "de": "Überholverbot", "es": "Prohibido adelantar", "fr": "Interdiction de dépasser", "he": "איסור עקיפה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_no_truck_overtaking", assetName: "sign_no_truck_overtaking", answers: ["en": "No Overtaking by Trucks", "pl": "Zakaz wyprzedzania przez ciężarówki", "de": "Überholverbot für LKW", "es": "Prohibido adelantar camiones", "fr": "Dépassement interdit aux camions", "he": "איסור עקיפה למשאיות"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_no_u_turn", assetName: "sign_no_u_turn", answers: ["en": "No U-Turn", "pl": "Zakaz zawracania", "de": "Wendeverbot", "es": "Prohibido cambio de sentido", "fr": "Demi-tour interdit", "he": "איסור פניית פרסה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_no_left_turn", assetName: "sign_no_left_turn", answers: ["en": "No Left Turn", "pl": "Zakaz skrętu w lewo", "de": "Abbiegegebot / Linksverbot", "es": "Prohibido girar izquierda", "fr": "Interdit de tourner à gauche", "he": "איסור פנייה שמאלה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_no_right_turn", assetName: "sign_no_right_turn", answers: ["en": "No Right Turn", "pl": "Zakaz skrętu w prawo", "de": "Rechts abbiegen verboten", "es": "Prohibido girar derecha", "fr": "Interdit de tourner à droite", "he": "איסור פנייה ימינה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_no_horn", assetName: "sign_no_horn", answers: ["en": "No Horn / Audible Warning", "pl": "Zakaz używania sygnałów dźwiękowych", "de": "Hupverbot", "es": "Prohibido señales acústicas", "fr": "Klaxon interdit", "he": "איסור צפירה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_no_motorcycles", assetName: "sign_no_motorcycles", answers: ["en": "No Motorcycles", "pl": "Zakaz wjazdu motocykli", "de": "Verbot für Krafträder", "es": "Prohibido motocicletas", "fr": "Interdit aux motos", "he": "איסור כניסה לאופנועים"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_end_restrictions", assetName: "sign_end_restrictions", answers: ["en": "End of All Restrictions", "pl": "Koniec zakazów", "de": "Ende sämtlicher Verbote", "es": "Fin de prohibiciones", "fr": "Fin de toutes interdictions", "he": "סוף כל ההגבלות"], group: "end", level: .medium),
        TrafficSignItem(key: "sign_end_speed_50", assetName: "sign_end_speed_50", answers: ["en": "End of Speed Limit 50", "pl": "Koniec ograniczenia do 50", "de": "Ende der Höchstgeschw. 50", "es": "Fin limitación 50", "fr": "Fin de limitation à 50", "he": "סוף הגבלת מהירות 50"], group: "end", level: .medium),

        // MARK: Hard (16) — Priority, Road Class & Level Crossings
        TrafficSignItem(key: "sign_priority_road", assetName: "sign_priority_road", answers: ["en": "Priority Road", "pl": "Droga z pierwszeństwem", "de": "Vorfahrtstraße", "es": "Calzada con prioridad", "fr": "Route prioritaire", "he": "דרך ראשית (זכות קדימה)"], group: "priority", level: .hard),
        TrafficSignItem(key: "sign_end_priority_road", assetName: "sign_end_priority_road", answers: ["en": "End of Priority Road", "pl": "Koniec drogi z pierwszeństwem", "de": "Ende der Vorfahrtstraße", "es": "Fin de prioridad", "fr": "Fin de route prioritaire", "he": "קצה דרך ראשית"], group: "priority", level: .hard),
        TrafficSignItem(key: "sign_priority_crossroad", assetName: "sign_priority_crossroad", answers: ["en": "Priority at Next Intersection", "pl": "Skrzyżowanie z drogą podporządkowaną", "de": "Vorfahrt an nächster Kreuzung", "es": "Intersección con prioridad", "fr": "Intersection prioritaire", "he": "זכות קדימה בצומת הקרוב"], group: "priority", level: .hard),
        TrafficSignItem(key: "sign_equal_crossroad", assetName: "sign_equal_crossroad", answers: ["en": "Uncontrolled Intersection", "pl": "Skrzyżowanie dróg równorzędnych", "de": "Kreuzung rechts vor links", "es": "Intersección sin prioridad", "fr": "Priorité à droite", "he": "צומת דרכים שוות"], group: "priority", level: .hard),
        TrafficSignItem(key: "sign_merge_right", assetName: "sign_merge_right", answers: ["en": "Merging Traffic from Right", "pl": "Połączenie dróg z prawej", "de": "Einfädelungsstreifen rechts", "es": "Incorporación por la derecha", "fr": "Voie d'insertion à droite", "he": "התמזגות תנועה מימין"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_highway", assetName: "sign_highway", answers: ["en": "Motorway / Highway", "pl": "Autostrada", "de": "Autobahn", "es": "Autopista", "fr": "Autoroute", "he": "כביש מהיר"], group: "info", level: .hard),
        TrafficSignItem(key: "sign_end_highway", assetName: "sign_end_highway", answers: ["en": "End of Motorway", "pl": "Koniec autostrady", "de": "Ende der Autobahn", "es": "Fin de autopista", "fr": "Fin d'autoroute", "he": "קצה כביש מהיר"], group: "info", level: .hard),
        TrafficSignItem(key: "sign_expressway", assetName: "sign_expressway", answers: ["en": "Expressway (Motor Vehicles)", "pl": "Droga ekspresowa", "de": "Kraftfahrstraße", "es": "Vía para automóviles", "fr": "Route pour automobiles", "he": "דרך לרכב מנועי"], group: "info", level: .hard),
        TrafficSignItem(key: "sign_living_street", assetName: "sign_living_street", answers: ["en": "Residential / Living Street", "pl": "Strefa zamieszkania", "de": "Verkehrsberuhigter Bereich", "es": "Calle residencial", "fr": "Zone de rencontre", "he": "רחוב משולב"], group: "info", level: .hard),
        TrafficSignItem(key: "sign_dead_end", assetName: "sign_dead_end", answers: ["en": "Dead End (No Through Road)", "pl": "Droga bez przejazdu", "de": "Sackgasse", "es": "Calle sin salida", "fr": "Impasse", "he": "דרך ללא מוצא"], group: "info", level: .hard),
        TrafficSignItem(key: "sign_level_crossing_barrier", assetName: "sign_level_crossing_barrier", answers: ["en": "Level Crossing with Barriers", "pl": "Przejazd kolejowy z zaporami", "de": "Bahnübergang mit Schranken", "es": "Paso a nivel con barreras", "fr": "Passage à niveau avec barrières", "he": "מפגש מסילת ברזל עם מחסום"], group: "rail", level: .hard),
        TrafficSignItem(key: "sign_level_crossing_open", assetName: "sign_level_crossing_open", answers: ["en": "Level Crossing without Barriers", "pl": "Przejazd kolejowy bez zapór", "de": "Unbeschrankter Bahnübergang", "es": "Paso a nivel sin barreras", "fr": "Passage à niveau sans barrière", "he": "מפגש מסילת ברזל ללא מחסום"], group: "rail", level: .hard),
        TrafficSignItem(key: "sign_st_andrews_cross", assetName: "sign_st_andrews_cross", answers: ["en": "Railroad Crossbuck", "pl": "Krzyż św. Andrzeja", "de": "Andreaskreuz", "es": "Aspa de paso a nivel", "fr": "Croix de Saint-André", "he": "מפגש מסילה (צלב אנדריאס)"], group: "rail", level: .hard),
        TrafficSignItem(key: "sign_opening_bridge", assetName: "sign_opening_bridge", answers: ["en": "Opening / Drawbridge Ahead", "pl": "Most zwodzony", "de": "Bewegliche Brücke", "es": "Puente móvil", "fr": "Pont mobile", "he": "גשר נפתח לפניך"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_quayside", assetName: "sign_quayside", answers: ["en": "Quayside or Riverbank", "pl": "Nabrzeże lub brzeg rzeki", "de": "Ufer", "es": "Muelle o corriente de agua", "fr": "Débouché sur un quai", "he": "רציף או גדת נהר"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_tramway", assetName: "sign_tramway", answers: ["en": "Tramway Crossing", "pl": "Tramwaj", "de": "Straßenbahn", "es": "Tranvía", "fr": "Traversée de tramway", "he": "חציית רכבת קלה"], group: "rail", level: .hard),

        // MARK: Ultimate (16) — Lookalike Traps & Zones
        TrafficSignItem(key: "sign_no_parking", assetName: "sign_no_parking", answers: ["en": "No Parking", "pl": "Zakaz postoju", "de": "Eingeschränktes Halteverbot", "es": "Estacionamiento prohibido", "fr": "Stationnement interdit", "he": "איסור חניה"], group: "parking_trap", level: .ultimate),
        TrafficSignItem(key: "sign_no_stopping", assetName: "sign_no_stopping", answers: ["en": "No Stopping or Standing", "pl": "Zakaz zatrzymywania się", "de": "Absolutes Halteverbot", "es": "Parada y estac. prohibidos", "fr": "Arrêt et stationnement interdits", "he": "איסור עצירה וחניה"], group: "parking_trap", level: .ultimate),
        TrafficSignItem(key: "sign_priority_over_oncoming", assetName: "sign_priority_over_oncoming", answers: ["en": "Priority over Oncoming Traffic", "pl": "Pierwszeństwo na zwężeniu", "de": "Vorrang vor dem Gegenverkehr", "es": "Prioridad en sentido contrario", "fr": "Priorité par rapport au sens inverse", "he": "זכות קדימה לתנועה מנגד"], group: "oncoming_trap", level: .ultimate),
        TrafficSignItem(key: "sign_give_way_oncoming", assetName: "sign_give_way_oncoming", answers: ["en": "Give Way to Oncoming Traffic", "pl": "Pierwszeństwo dla nadjeżdżających", "de": "Vorrang des Gegenverkehrs", "es": "Prioridad al sentido contrario", "fr": "Céder le passage au sens inverse", "he": "מתן זכות קדימה לתנועה מנגד"], group: "oncoming_trap", level: .ultimate),
        TrafficSignItem(key: "sign_mandatory_straight_right", assetName: "sign_mandatory_straight_right", answers: ["en": "Ahead or Right Only", "pl": "Nakaz jazdy prosto lub w prawo", "de": "Geradeaus oder rechts", "es": "Recto o derecha obligatorio", "fr": "Tout droit ou à droite", "he": "נסיעה ישר או ימינה"], group: "mandatory", level: .ultimate),
        TrafficSignItem(key: "sign_mandatory_left_right", assetName: "sign_mandatory_left_right", answers: ["en": "Turn Left or Right Only", "pl": "Nakaz jazdy w prawo lub lewo", "de": "Rechts oder links abbiegen", "es": "Derecha o izquierda obligatoria", "fr": "À droite ou à gauche", "he": "פנייה ימינה או שמאלה"], group: "mandatory", level: .ultimate),
        TrafficSignItem(key: "sign_end_no_overtaking", assetName: "sign_end_no_overtaking", answers: ["en": "End of No Overtaking", "pl": "Koniec zakazu wyprzedzania", "de": "Ende Überholverbot", "es": "Fin prohibición adelantar", "fr": "Fin d'interdiction de dépasser", "he": "סוף איסור עקיפה"], group: "end", level: .ultimate),
        TrafficSignItem(key: "sign_end_min_speed", assetName: "sign_end_min_speed", answers: ["en": "End of Minimum Speed 30", "pl": "Koniec prędkości minimalnej", "de": "Ende Mindestgeschw. 30", "es": "Fin velocidad mínima 30", "fr": "Fin vitesse minimale 30", "he": "סוף מהירות מזערית 30"], group: "end", level: .ultimate),
        TrafficSignItem(key: "sign_customs", assetName: "sign_customs", answers: ["en": "Stop / Customs Control", "pl": "Stój — Kontrola celna", "de": "Zoll / Haltkontrolle", "es": "Aduana / Control", "fr": "Douane / Contrôle", "he": "עצור — ביקורת מכס"], group: "ban", level: .ultimate),
        TrafficSignItem(key: "sign_snow_chains", assetName: "sign_snow_chains", answers: ["en": "Snow Chains Compulsory", "pl": "Nakaz używania łańcuchów", "de": "Schneeketten vorgeschrieben", "es": "Cadenas obligatorias", "fr": "Chaînes à neige obligatoires", "he": "חובת שרשראות שלג"], group: "mandatory", level: .ultimate),
        TrafficSignItem(key: "sign_advisory_speed_60", assetName: "sign_advisory_speed_60", answers: ["en": "Recommended Speed 50", "pl": "Prędkość zalecana 50", "de": "Richtgeschwindigkeit 50", "es": "Velocidad aconsejada 50", "fr": "Vitesse conseillée 50", "he": "מהירות מומלצת 50"], group: "speed", level: .ultimate),
        TrafficSignItem(key: "sign_tunnel", assetName: "sign_tunnel", answers: ["en": "Tunnel Ahead", "pl": "Tunel", "de": "Tunnel", "es": "Túnel", "fr": "Tunnel", "he": "מנהרה לפניך"], group: "info", level: .ultimate),
        TrafficSignItem(key: "sign_zone_30", assetName: "sign_zone_30", answers: ["en": "30 km/h Speed Zone", "pl": "Strefa ograniczonej prędkości 30", "de": "Tempo-30-Zone", "es": "Zona de 30 km/h", "fr": "Zone 30", "he": "אזור מוגבל ל-30 קמ״ש"], group: "zone", level: .ultimate),
        TrafficSignItem(key: "sign_end_zone_30", assetName: "sign_end_zone_30", answers: ["en": "End of 30 km/h Zone", "pl": "Koniec strefy 30", "de": "Ende Tempo-30-Zone", "es": "Fin de zona 30", "fr": "Fin de zone 30", "he": "סוף אזור 30 קמ״ש"], group: "zone", level: .ultimate),
        TrafficSignItem(key: "sign_built_up_area", assetName: "sign_built_up_area", answers: ["en": "Built-up Area Entrance", "pl": "Obszar zabudowany", "de": "Geschlossene Ortschaft", "es": "Entrada a poblado", "fr": "Entrée d'agglomération", "he": "כניסה לשטח עירוני"], group: "zone", level: .ultimate),
        TrafficSignItem(key: "sign_end_built_up", assetName: "sign_end_built_up", answers: ["en": "End of Built-up Area", "pl": "Koniec obszaru zabudowanego", "de": "Ende geschlossene Ortschaft", "es": "Fin de poblado", "fr": "Sortie d'agglomération", "he": "סוף שטח עירוני"], group: "zone", level: .ultimate),

        // MARK: Godlike (16) — Dimensions, Weight & Hazmat
        TrafficSignItem(key: "sign_max_weight_3_5t", assetName: "sign_max_weight_3_5t", answers: ["en": "Max Total Weight 5.5t", "pl": "Zakaz powyżej 5,5 t masy całk.", "de": "Zul. Gesamtgewicht 5,5 t", "es": "Masa máxima 5,5 t", "fr": "Poids maximal 5,5 t", "he": "משקל כולל מרבי 5.5 טון"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_max_axle_2t", assetName: "sign_max_axle_2t", answers: ["en": "Max Axle Load 2t", "pl": "Max nacisk osi 2 t", "de": "Achslast höchstens 2 t", "es": "Masa por eje 2 t", "fr": "Charge à l'essieu 2 t", "he": "עומס מרבי לסרן 2 טון"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_max_height_3_8m", assetName: "sign_max_height_3_8m", answers: ["en": "Max Vehicle Height 3.8m", "pl": "Max wysokość pojazdu 3,8 m", "de": "Durchfahrtshöhe max. 3,8 m", "es": "Altura máxima 3,8 m", "fr": "Hauteur limitée à 3,8 m", "he": "גובה מרבי 3.8 מ׳"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_max_width_2_2m", assetName: "sign_max_width_2_2m", answers: ["en": "Max Vehicle Width 2m", "pl": "Max szerokość pojazdu 2 m", "de": "Fahrzeugbreite max. 2 m", "es": "Anchura máxima 2 m", "fr": "Largeur limitée à 2 m", "he": "רוחב מרבי 2 מ׳"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_max_length_10m", assetName: "sign_max_length_10m", answers: ["en": "Max Vehicle Length 10m", "pl": "Max długość pojazdu 10 m", "de": "Fahrzeuglänge max. 10 m", "es": "Longitud máxima 10 m", "fr": "Longueur limitée à 10 m", "he": "אורך מרבי 10 מ׳"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_min_distance_70m", assetName: "sign_min_distance_70m", answers: ["en": "Min Distance 70m", "pl": "Zakaz jazdy bliżej niż 70 m", "de": "Mindestabstand 70 m", "es": "Separación mínima 70 m", "fr": "Distance minimale 70 m", "he": "מרחק מזערי 70 מ׳"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_no_hazmat", assetName: "sign_no_hazmat", answers: ["en": "No Dangerous Goods", "pl": "Zakaz materiałów niebezpiecznych", "de": "Verbot für Gefahrgut", "es": "Prohibido mercancías peligrosas", "fr": "Interdit aux matières dangereuses", "he": "אסור לחומרים מסוכנים"], group: "hazmat", level: .godlike),
        TrafficSignItem(key: "sign_no_explosives", assetName: "sign_no_explosives", answers: ["en": "No Explosive / Flammable Cargo", "pl": "Zakaz materiałów wybuchowych/łatwopalnych", "de": "Keine explosionsgefährlichen Stoffe", "es": "Prohibido inflamables/explosivos", "fr": "Interdit aux matières explosives", "he": "אסור לחומרים דליקים ונפיצים"], group: "hazmat", level: .godlike),
        TrafficSignItem(key: "sign_no_water_pollutants", assetName: "sign_no_water_pollutants", answers: ["en": "No Water-Polluting Cargo", "pl": "Zakaz skażenia wód", "de": "Keine wassergefährdende Ladung", "es": "Prohibido contaminantes del agua", "fr": "Interdit aux polluants de l'eau", "he": "אסור למזהמי מים"], group: "hazmat", level: .godlike),
        TrafficSignItem(key: "sign_no_trailers", assetName: "sign_no_trailers", answers: ["en": "No Trailers", "pl": "Zakaz wjazdu z przyczepą", "de": "Verbot für Anhänger", "es": "Prohibido remolques", "fr": "Interdit aux remorques", "he": "אסורה כניסה לנגררים"], group: "ban", level: .godlike),
        TrafficSignItem(key: "sign_no_tractors", assetName: "sign_no_tractors", answers: ["en": "No Agricultural Tractors", "pl": "Zakaz wjazdu ciągników rolniczych", "de": "Verbot für Traktoren", "es": "Prohibido tractores", "fr": "Interdit aux tracteurs", "he": "אסורה כניסה לטרקטורים"], group: "ban", level: .godlike),
        TrafficSignItem(key: "sign_no_horse_carts", assetName: "sign_no_horse_carts", answers: ["en": "No Animal-Drawn Vehicles", "pl": "Zakaz wjazdu pojazdów zaprzęgowych", "de": "Verbot für Fuhrwerke", "es": "Prohibido tracción animal", "fr": "Interdit aux véhicules à traction animale", "he": "אסור לעגלות משא"], group: "ban", level: .godlike),
        TrafficSignItem(key: "sign_emergency_phone", assetName: "sign_emergency_phone", answers: ["en": "Emergency Telephone", "pl": "Telefon alarmowy", "de": "Notrufsäule", "es": "Teléfono de socorro", "fr": "Téléphone d'urgence", "he": "טלפון חירום"], group: "sos", level: .godlike),
        TrafficSignItem(key: "sign_first_aid", assetName: "sign_first_aid", answers: ["en": "First Aid Station", "pl": "Pierwsza pomoc", "de": "Erste Hilfe", "es": "Puesto de socorro", "fr": "Poste de secours", "he": "עזרה ראשונה"], group: "sos", level: .godlike),
        TrafficSignItem(key: "sign_breakdown_bay", assetName: "sign_breakdown_bay", answers: ["en": "Emergency Refuge Bay", "pl": "Zatoka awaryjna SOS", "de": "Nothaltebucht", "es": "Apartadero de emergencia", "fr": "Refuge d'urgence", "he": "מפרץ חירום"], group: "sos", level: .godlike),
        TrafficSignItem(key: "sign_low_aircraft", assetName: "sign_low_aircraft", answers: ["en": "Low-Flying Aircraft", "pl": "Nisko lecące samoloty", "de": "Flugbetrieb", "es": "Aviones a baja altura", "fr": "Survol d'avions à basse altitude", "he": "מטוסים טסים נמוך"], group: "warning", level: .godlike)
    ]

    private static let polishTrafficSignsStorage: [TrafficSignItem] = [
        // MARK: Beginner (16)
        TrafficSignItem(key: "sign_pl_stop", assetName: "sign_pl_stop", answers: ["en": "Stop", "pl": "Stop", "de": "Halt! Vorfahrt gewähren", "es": "Alto (Stop)", "fr": "Stop", "he": "עצור"], group: "priority", level: .beginner),
        TrafficSignItem(key: "sign_pl_yield", assetName: "sign_pl_yield", answers: ["en": "Give Way (Yield)", "pl": "Ustąp pierwszeństwa", "de": "Vorfahrt gewähren", "es": "Ceda el paso", "fr": "Cédez le passage", "he": "תן זכות קדימה"], group: "priority", level: .beginner),
        TrafficSignItem(key: "sign_pl_no_entry", assetName: "sign_pl_no_entry", answers: ["en": "No Entry", "pl": "Zakaz wjazdu", "de": "Einfahrt verboten", "es": "Entrada prohibida", "fr": "Sens interdit", "he": "אין כניסה"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_pl_road_closed", assetName: "sign_pl_road_closed", answers: ["en": "Road Closed (All Vehicles)", "pl": "Zakaz ruchu", "de": "Verbot für Fahrzeuge aller Art", "es": "Circulación prohibida", "fr": "Circulation interdite", "he": "אין כניסה לכל רכב"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_pl_speed_30", assetName: "sign_pl_speed_30", answers: ["en": "Speed Limit 30", "pl": "Ograniczenie prędkości 30", "de": "Höchstgeschwindigkeit 30", "es": "Velocidad máxima 30", "fr": "Limitation à 30", "he": "מהירות מרבית 30"], group: "speed", level: .beginner),
        TrafficSignItem(key: "sign_pl_speed_50", assetName: "sign_pl_speed_50", answers: ["en": "Speed Limit 50", "pl": "Ograniczenie prędkości 50", "de": "Höchstgeschwindigkeit 50", "es": "Velocidad máxima 50", "fr": "Limitation à 50", "he": "מהירות מרבית 50"], group: "speed", level: .beginner),
        TrafficSignItem(key: "sign_pl_parking", assetName: "sign_pl_parking", answers: ["en": "Parking", "pl": "Parking", "de": "Parkplatz", "es": "Estacionamiento", "fr": "Stationnement", "he": "חניה"], group: "info", level: .beginner),
        TrafficSignItem(key: "sign_pl_pedestrian_crossing", assetName: "sign_pl_pedestrian_crossing", answers: ["en": "Pedestrian Crossing", "pl": "Przejście dla pieszych", "de": "Fußgängerüberweg", "es": "Paso de peatones", "fr": "Passage piéton", "he": "מעבר חציה"], group: "info", level: .beginner),
        TrafficSignItem(key: "sign_pl_one_way", assetName: "sign_pl_one_way", answers: ["en": "One-Way Street", "pl": "Droga jednokierunkowa", "de": "Einbahnstraße", "es": "Calle de sentido único", "fr": "Sens unique", "he": "רחוב חד-סטרי"], group: "info", level: .beginner),
        TrafficSignItem(key: "sign_pl_mandatory_straight", assetName: "sign_pl_mandatory_straight", answers: ["en": "Ahead Only", "pl": "Nakaz jazdy prosto", "de": "Geradeaus", "es": "Sentido obligatorio recto", "fr": "Tout droit obligatoire", "he": "נסיעה ישר בלבד"], group: "mandatory", level: .beginner),
        TrafficSignItem(key: "sign_pl_mandatory_right", assetName: "sign_pl_mandatory_right", answers: ["en": "Turn Right Only", "pl": "Nakaz jazdy w prawo", "de": "Rechts abbiegen", "es": "Giro obligatorio derecha", "fr": "Tourner à droite", "he": "פנייה ימינה בלבד"], group: "mandatory", level: .beginner),
        TrafficSignItem(key: "sign_pl_mandatory_left", assetName: "sign_pl_mandatory_left", answers: ["en": "Turn Left Only", "pl": "Nakaz jazdy w lewo", "de": "Links abbiegen", "es": "Giro obligatorio izquierda", "fr": "Tourner à gauche", "he": "פנייה שמאלה בלבד"], group: "mandatory", level: .beginner),
        TrafficSignItem(key: "sign_pl_general_danger", assetName: "sign_pl_general_danger", answers: ["en": "General Danger", "pl": "Inne niebezpieczeństwo", "de": "Gefahrstelle", "es": "Peligro indeterminado", "fr": "Danger", "he": "סכנה כללית"], group: "warning", level: .beginner),
        TrafficSignItem(key: "sign_pl_no_pedestrians", assetName: "sign_pl_no_pedestrians", answers: ["en": "No Pedestrians", "pl": "Zakaz ruchu pieszych", "de": "Verbot für Fußgänger", "es": "Prohibido peatones", "fr": "Interdit aux piétons", "he": "אסורה כניסה להולכי רגל"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_pl_no_bicycles", assetName: "sign_pl_no_bicycles", answers: ["en": "No Bicycles", "pl": "Zakaz wjazdu rowerów", "de": "Verbot für Radfahrer", "es": "Prohibido bicicletas", "fr": "Interdit aux vélos", "he": "אסורה כניסה לאופניים"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_pl_no_trucks", assetName: "sign_pl_no_trucks", answers: ["en": "No Heavy Trucks", "pl": "Zakaz wjazdu ciężarówek", "de": "Verbot für LKW", "es": "Prohibido camiones", "fr": "Interdit aux camions", "he": "אסורה כניסה למשאיות"], group: "ban", level: .beginner),
        // MARK: Easy (16) — Warning Triangles
        TrafficSignItem(key: "sign_pl_warn_curve_right", assetName: "sign_pl_warn_curve_right", answers: ["en": "Sharp Curve Right", "pl": "Niebezpieczny zakręt w prawo", "de": "Rechtskurve", "es": "Curva peligrosa derecha", "fr": "Virage à droite", "he": "עיקול חד ימינה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_curve_left", assetName: "sign_pl_warn_curve_left", answers: ["en": "Sharp Curve Left", "pl": "Niebezpieczny zakręt w lewo", "de": "Linkskurve", "es": "Curva peligrosa izquierda", "fr": "Virage à gauche", "he": "עיקול חד שמאלה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_double_curve", assetName: "sign_pl_warn_double_curve", answers: ["en": "Winding Road (Double Curve)", "pl": "Niebezpieczne zakręty", "de": "Doppelkurve", "es": "Curvas peligrosas", "fr": "Succession de virages", "he": "דרך מתפתלת"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_slippery", assetName: "sign_pl_warn_slippery", answers: ["en": "Slippery Road", "pl": "Śliska jezdnia", "de": "Schleudergefahr", "es": "Pavimento deslizante", "fr": "Chaussée glissante", "he": "סכנת החלקה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_children", assetName: "sign_pl_warn_children", answers: ["en": "Children / School Zone", "pl": "Uwaga dzieci", "de": "Kinder", "es": "Niños", "fr": "Endroit fréquenté par les enfants", "he": "ילדים בדרך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_roadworks", assetName: "sign_pl_warn_roadworks", answers: ["en": "Roadworks Ahead", "pl": "Roboty na drodze", "de": "Baustelle", "es": "Obras", "fr": "Travaux", "he": "עבודות בדרך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_traffic_lights", assetName: "sign_pl_warn_traffic_lights", answers: ["en": "Traffic Signals Ahead", "pl": "Sygnały świetlne", "de": "Lichtzeichenanlage", "es": "Semáforos", "fr": "Feux tricolores", "he": "רמזור לפניך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_deer", assetName: "sign_pl_warn_deer", answers: ["en": "Wild Animals Crossing", "pl": "Dzikie zwierzęta", "de": "Wildwechsel", "es": "Paso de animales silvestres", "fr": "Passage d'animaux sauvages", "he": "חיות בר בדרך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_cattle", assetName: "sign_pl_warn_cattle", answers: ["en": "Domestic Animals", "pl": "Zwierzęta gospodarskie", "de": "Viehtrieb", "es": "Paso de ganado", "fr": "Passage d'animaux domestiques", "he": "בעלי חיים מבויתים"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_narrow", assetName: "sign_pl_warn_narrow", answers: ["en": "Road Narrows", "pl": "Zwężenie jezdni", "de": "Verengte Fahrbahn", "es": "Estrechamiento de calzada", "fr": "Chaussée rétrécie", "he": "היצרות הכביש"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_bump", assetName: "sign_pl_warn_bump", answers: ["en": "Speed Bump / Hump", "pl": "Próg zwalniający / Garb", "de": "Unebene Fahrbahn", "es": "Resalto en la calzada", "fr": "Cassis ou dos-d'âne", "he": "פס האטה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_steep_hill", assetName: "sign_pl_warn_steep_hill", answers: ["en": "Steep Descent", "pl": "Niebezpieczny zjazd", "de": "Gefälle", "es": "Bajada peligrosa", "fr": "Descente dangereuse", "he": "ירידה תלולה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_falling_rocks", assetName: "sign_pl_warn_falling_rocks", answers: ["en": "Falling Rocks", "pl": "Spadające odłamki skalne", "de": "Steinschlag", "es": "Desprendimientos", "fr": "Chute de pierres", "he": "מפולת אבנים"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_crosswind", assetName: "sign_pl_warn_crosswind", answers: ["en": "Side Winds", "pl": "Boczny wiatr", "de": "Seitenwind", "es": "Viento transversal", "fr": "Vent latéral", "he": "רוח צד חזקה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_two_way", assetName: "sign_pl_warn_two_way", answers: ["en": "Two-Way Traffic Ahead", "pl": "Ruch dwukierunkowy", "de": "Gegenverkehr", "es": "Circulación en dos sentidos", "fr": "Circulation à double sens", "he": "תנועה דו-סטרית"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_pl_warn_icy", assetName: "sign_pl_warn_icy", answers: ["en": "Ice or Snow Risk", "pl": "Oszronienie / Śnieg", "de": "Schnee- oder Eisglätte", "es": "Hielo o nieve", "fr": "Risque de verglas", "he": "סכנת קרח או שלג"], group: "warning", level: .easy),
        // MARK: Medium (16) — Mandatory & Prohibitory
        TrafficSignItem(key: "sign_pl_roundabout", assetName: "sign_pl_roundabout", answers: ["en": "Roundabout", "pl": "Rondo (Ruch okrężny)", "de": "Kreisverkehr", "es": "Glorieta (Rotonda)", "fr": "Carrefour giratoire", "he": "כיכר (מעגל תנועה)"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_pl_cycle_path", assetName: "sign_pl_cycle_path", answers: ["en": "Cycle Path", "pl": "Droga dla rowerów", "de": "Radweg", "es": "Vía para ciclos", "fr": "Piste cyclable", "he": "שביל אופניים"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_pl_pedestrian_path", assetName: "sign_pl_pedestrian_path", answers: ["en": "Footpath (Pedestrians Only)", "pl": "Droga dla pieszych", "de": "Gehweg", "es": "Camino para peatones", "fr": "Chemin pour piétons", "he": "שביל להולכי רגל"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_pl_shared_path", assetName: "sign_pl_shared_path", answers: ["en": "Shared Pedestrian & Cycle Path", "pl": "Droga dla pieszych i rowerów", "de": "Gemeinsamer Geh- und Radweg", "es": "Vía compartida", "fr": "Voie piétons et vélos", "he": "שביל משותף להולכי רגל ואופניים"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_pl_bus_lane", assetName: "sign_pl_bus_lane", answers: ["en": "Bus Lane Only", "pl": "Pas dla autobusów", "de": "Busspur", "es": "Carril bus", "fr": "Voie réservée aux bus", "he": "נתיב תחבורה ציבורית"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_pl_min_speed_30", assetName: "sign_pl_min_speed_30", answers: ["en": "Minimum Speed 30", "pl": "Prędkość minimalna 30", "de": "Mindestgeschwindigkeit 30", "es": "Velocidad mínima 30", "fr": "Vitesse minimale 30", "he": "מהירות מזערית 30"], group: "speed", level: .medium),
        TrafficSignItem(key: "sign_pl_keep_right", assetName: "sign_pl_keep_right", answers: ["en": "Keep Right", "pl": "Nakaz jazdy z prawej", "de": "Rechts vorbeifahren", "es": "Paso obligatorio derecha", "fr": "Contournement par la droite", "he": "עבור מימין"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_pl_no_overtaking", assetName: "sign_pl_no_overtaking", answers: ["en": "No Overtaking", "pl": "Zakaz wyprzedzania", "de": "Überholverbot", "es": "Prohibido adelantar", "fr": "Interdiction de dépasser", "he": "איסור עקיפה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_pl_no_truck_overtaking", assetName: "sign_pl_no_truck_overtaking", answers: ["en": "No Overtaking by Trucks", "pl": "Zakaz wyprzedzania przez ciężarówki", "de": "Überholverbot für LKW", "es": "Prohibido adelantar camiones", "fr": "Dépassement interdit aux camions", "he": "איסור עקיפה למשאיות"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_pl_no_u_turn", assetName: "sign_pl_no_u_turn", answers: ["en": "No U-Turn", "pl": "Zakaz zawracania", "de": "Wendeverbot", "es": "Prohibido cambio de sentido", "fr": "Demi-tour interdit", "he": "איסור פניית פרסה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_pl_no_left_turn", assetName: "sign_pl_no_left_turn", answers: ["en": "No Left Turn", "pl": "Zakaz skrętu w lewo", "de": "Abbiegegebot / Linksverbot", "es": "Prohibido girar izquierda", "fr": "Interdit de tourner à gauche", "he": "איסור פנייה שמאלה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_pl_no_right_turn", assetName: "sign_pl_no_right_turn", answers: ["en": "No Right Turn", "pl": "Zakaz skrętu w prawo", "de": "Rechts abbiegen verboten", "es": "Prohibido girar derecha", "fr": "Interdit de tourner à droite", "he": "איסור פנייה ימינה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_pl_no_horn", assetName: "sign_pl_no_horn", answers: ["en": "No Horn / Audible Warning", "pl": "Zakaz używania sygnałów dźwiękowych", "de": "Hupverbot", "es": "Prohibido señales acústicas", "fr": "Klaxon interdit", "he": "איסור צפירה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_pl_no_motorcycles", assetName: "sign_pl_no_motorcycles", answers: ["en": "No Motorcycles", "pl": "Zakaz wjazdu motocykli", "de": "Verbot für Krafträder", "es": "Prohibido motocicletas", "fr": "Interdit aux motos", "he": "איסור כניסה לאופנועים"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_pl_end_restrictions", assetName: "sign_pl_end_restrictions", answers: ["en": "End of All Restrictions", "pl": "Koniec zakazów", "de": "Ende sämtlicher Verbote", "es": "Fin de prohibiciones", "fr": "Fin de toutes interdictions", "he": "סוף כל ההגבלות"], group: "end", level: .medium),
        TrafficSignItem(key: "sign_pl_end_speed_50", assetName: "sign_pl_end_speed_50", answers: ["en": "End of Speed Limit 50", "pl": "Koniec ograniczenia do 50", "de": "Ende der Höchstgeschw. 50", "es": "Fin limitación 50", "fr": "Fin de limitation à 50", "he": "סוף הגבלת מהירות 50"], group: "end", level: .medium),
        // MARK: Hard (16) — Priority, Road Class & Level Crossings
        TrafficSignItem(key: "sign_pl_priority_road", assetName: "sign_pl_priority_road", answers: ["en": "Priority Road", "pl": "Droga z pierwszeństwem", "de": "Vorfahrtstraße", "es": "Calzada con prioridad", "fr": "Route prioritaire", "he": "דרך ראשית (זכות קדימה)"], group: "priority", level: .hard),
        TrafficSignItem(key: "sign_pl_end_priority_road", assetName: "sign_pl_end_priority_road", answers: ["en": "End of Priority Road", "pl": "Koniec drogi z pierwszeństwem", "de": "Ende der Vorfahrtstraße", "es": "Fin de prioridad", "fr": "Fin de route prioritaire", "he": "קצה דרך ראשית"], group: "priority", level: .hard),
        TrafficSignItem(key: "sign_pl_priority_crossroad", assetName: "sign_pl_priority_crossroad", answers: ["en": "Priority at Next Intersection", "pl": "Skrzyżowanie z drogą podporządkowaną", "de": "Vorfahrt an nächster Kreuzung", "es": "Intersección con prioridad", "fr": "Intersection prioritaire", "he": "זכות קדימה בצומת הקרוב"], group: "priority", level: .hard),
        TrafficSignItem(key: "sign_pl_equal_crossroad", assetName: "sign_pl_equal_crossroad", answers: ["en": "Uncontrolled Intersection", "pl": "Skrzyżowanie dróg równorzędnych", "de": "Kreuzung rechts vor links", "es": "Intersección sin prioridad", "fr": "Priorité à droite", "he": "צומת דרכים שוות"], group: "priority", level: .hard),
        TrafficSignItem(key: "sign_pl_merge_right", assetName: "sign_pl_merge_right", answers: ["en": "Merging Traffic from Right", "pl": "Połączenie dróg z prawej", "de": "Einfädelungsstreifen rechts", "es": "Incorporación por la derecha", "fr": "Voie d'insertion à droite", "he": "התמזגות תנועה מימין"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_pl_highway", assetName: "sign_pl_highway", answers: ["en": "Motorway / Highway", "pl": "Autostrada", "de": "Autobahn", "es": "Autopista", "fr": "Autoroute", "he": "כביש מהיר"], group: "info", level: .hard),
        TrafficSignItem(key: "sign_pl_end_highway", assetName: "sign_pl_end_highway", answers: ["en": "End of Motorway", "pl": "Koniec autostrady", "de": "Ende der Autobahn", "es": "Fin de autopista", "fr": "Fin d'autoroute", "he": "קצה כביש מהיר"], group: "info", level: .hard),
        TrafficSignItem(key: "sign_pl_expressway", assetName: "sign_pl_expressway", answers: ["en": "Expressway", "pl": "Droga ekspresowa", "de": "Schnellstraße", "es": "Vía rápida", "fr": "Voie rapide", "he": "דרך מהירה"], group: "info", level: .hard),
        TrafficSignItem(key: "sign_pl_living_street", assetName: "sign_pl_living_street", answers: ["en": "Residential / Living Street", "pl": "Strefa zamieszkania", "de": "Verkehrsberuhigter Bereich", "es": "Calle residencial", "fr": "Zone de rencontre", "he": "רחוב משולב"], group: "info", level: .hard),
        TrafficSignItem(key: "sign_pl_dead_end", assetName: "sign_pl_dead_end", answers: ["en": "Dead End (No Through Road)", "pl": "Droga bez przejazdu", "de": "Sackgasse", "es": "Calle sin salida", "fr": "Impasse", "he": "דרך ללא מוצא"], group: "info", level: .hard),
        TrafficSignItem(key: "sign_pl_level_crossing_barrier", assetName: "sign_pl_level_crossing_barrier", answers: ["en": "Level Crossing with Barriers", "pl": "Przejazd kolejowy z zaporami", "de": "Bahnübergang mit Schranken", "es": "Paso a nivel con barreras", "fr": "Passage à niveau avec barrières", "he": "מפגש מסילת ברזל עם מחסום"], group: "rail", level: .hard),
        TrafficSignItem(key: "sign_pl_level_crossing_open", assetName: "sign_pl_level_crossing_open", answers: ["en": "Level Crossing without Barriers", "pl": "Przejazd kolejowy bez zapór", "de": "Unbeschrankter Bahnübergang", "es": "Paso a nivel sin barreras", "fr": "Passage à niveau sans barrière", "he": "מפגש מסילת ברזל ללא מחסום"], group: "rail", level: .hard),
        TrafficSignItem(key: "sign_pl_st_andrews_cross", assetName: "sign_pl_st_andrews_cross", answers: ["en": "Railroad Crossbuck", "pl": "Krzyż św. Andrzeja", "de": "Andreaskreuz", "es": "Aspa de paso a nivel", "fr": "Croix de Saint-André", "he": "מפגש מסילה (צלב אנדריאס)"], group: "rail", level: .hard),
        TrafficSignItem(key: "sign_pl_opening_bridge", assetName: "sign_pl_opening_bridge", answers: ["en": "Opening / Drawbridge Ahead", "pl": "Most zwodzony", "de": "Bewegliche Brücke", "es": "Puente móvil", "fr": "Pont mobile", "he": "גשר נפתח לפניך"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_pl_quayside", assetName: "sign_pl_quayside", answers: ["en": "Quayside or Riverbank", "pl": "Nabrzeże lub brzeg rzeki", "de": "Ufer", "es": "Muelle o corriente de agua", "fr": "Débouché sur un quai", "he": "רציף או גדת נהר"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_pl_tramway", assetName: "sign_pl_tramway", answers: ["en": "Tramway Crossing", "pl": "Tramwaj", "de": "Straßenbahn", "es": "Tranvía", "fr": "Traversée de tramway", "he": "חציית רכבת קלה"], group: "rail", level: .hard),
        // MARK: Ultimate (16) — Lookalike Traps & Zones
        TrafficSignItem(key: "sign_pl_no_parking", assetName: "sign_pl_no_parking", answers: ["en": "No Parking", "pl": "Zakaz postoju", "de": "Eingeschränktes Halteverbot", "es": "Estacionamiento prohibido", "fr": "Stationnement interdit", "he": "איסור חניה"], group: "parking_trap", level: .ultimate),
        TrafficSignItem(key: "sign_pl_no_stopping", assetName: "sign_pl_no_stopping", answers: ["en": "No Stopping or Standing", "pl": "Zakaz zatrzymywania się", "de": "Absolutes Halteverbot", "es": "Parada y estac. prohibidos", "fr": "Arrêt et stationnement interdits", "he": "איסור עצירה וחניה"], group: "parking_trap", level: .ultimate),
        TrafficSignItem(key: "sign_pl_priority_over_oncoming", assetName: "sign_pl_priority_over_oncoming", answers: ["en": "Priority over Oncoming Traffic", "pl": "Pierwszeństwo na zwężeniu", "de": "Vorrang vor dem Gegenverkehr", "es": "Prioridad en sentido contrario", "fr": "Priorité par rapport au sens inverse", "he": "זכות קדימה לתנועה מנגד"], group: "oncoming_trap", level: .ultimate),
        TrafficSignItem(key: "sign_pl_give_way_oncoming", assetName: "sign_pl_give_way_oncoming", answers: ["en": "Give Way to Oncoming Traffic", "pl": "Pierwszeństwo dla nadjeżdżających", "de": "Vorrang des Gegenverkehrs", "es": "Prioridad al sentido contrario", "fr": "Céder le passage au sens inverse", "he": "מתן זכות קדימה לתנועה מנגד"], group: "oncoming_trap", level: .ultimate),
        TrafficSignItem(key: "sign_pl_mandatory_straight_right", assetName: "sign_pl_mandatory_straight_right", answers: ["en": "Ahead or Right Only", "pl": "Nakaz jazdy prosto lub w prawo", "de": "Geradeaus oder rechts", "es": "Recto o derecha obligatorio", "fr": "Tout droit ou à droite", "he": "נסיעה ישר או ימינה"], group: "mandatory", level: .ultimate),
        TrafficSignItem(key: "sign_pl_mandatory_left_right", assetName: "sign_pl_mandatory_left_right", answers: ["en": "Turn Left or Right Only", "pl": "Nakaz jazdy w prawo lub lewo", "de": "Rechts oder links abbiegen", "es": "Derecha o izquierda obligatoria", "fr": "À droite ou à gauche", "he": "פנייה ימינה או שמאלה"], group: "mandatory", level: .ultimate),
        TrafficSignItem(key: "sign_pl_end_no_overtaking", assetName: "sign_pl_end_no_overtaking", answers: ["en": "End of No Overtaking", "pl": "Koniec zakazu wyprzedzania", "de": "Ende Überholverbot", "es": "Fin prohibición adelantar", "fr": "Fin d'interdiction de dépasser", "he": "סוף איסור עקיפה"], group: "end", level: .ultimate),
        TrafficSignItem(key: "sign_pl_end_min_speed", assetName: "sign_pl_end_min_speed", answers: ["en": "End of Minimum Speed 30", "pl": "Koniec prędkości minimalnej", "de": "Ende Mindestgeschw. 30", "es": "Fin velocidad mínima 30", "fr": "Fin vitesse minimale 30", "he": "סוף מהירות מזערית 30"], group: "end", level: .ultimate),
        TrafficSignItem(key: "sign_pl_customs", assetName: "sign_pl_customs", answers: ["en": "Stop / Customs Control", "pl": "Stój — Kontrola celna", "de": "Zoll / Haltkontrolle", "es": "Aduana / Control", "fr": "Douane / Contrôle", "he": "עצור — ביקורת מכס"], group: "ban", level: .ultimate),
        TrafficSignItem(key: "sign_pl_snow_chains", assetName: "sign_pl_snow_chains", answers: ["en": "Snow Chains Compulsory", "pl": "Nakaz używania łańcuchów", "de": "Schneeketten vorgeschrieben", "es": "Cadenas obligatorias", "fr": "Chaînes à neige obligatoires", "he": "חובת שרשראות שלג"], group: "mandatory", level: .ultimate),
        TrafficSignItem(key: "sign_pl_advisory_speed_60", assetName: "sign_pl_advisory_speed_60", answers: ["en": "Recommended Speed 50", "pl": "Prędkość zalecana 50", "de": "Richtgeschwindigkeit 50", "es": "Velocidad aconsejada 50", "fr": "Vitesse conseillée 50", "he": "מהירות מומלצת 50"], group: "speed", level: .ultimate),
        TrafficSignItem(key: "sign_pl_tunnel", assetName: "sign_pl_tunnel", answers: ["en": "Tunnel Ahead", "pl": "Tunel", "de": "Tunnel", "es": "Túnel", "fr": "Tunnel", "he": "מנהרה לפניך"], group: "info", level: .ultimate),
        TrafficSignItem(key: "sign_pl_zone_30", assetName: "sign_pl_zone_30", answers: ["en": "30 km/h Speed Zone", "pl": "Strefa ograniczonej prędkości 30", "de": "Tempo-30-Zone", "es": "Zona de 30 km/h", "fr": "Zone 30", "he": "אזור מוגבל ל-30 קמ״ש"], group: "zone", level: .ultimate),
        TrafficSignItem(key: "sign_pl_end_zone_30", assetName: "sign_pl_end_zone_30", answers: ["en": "End of 30 km/h Zone", "pl": "Koniec strefy 30", "de": "Ende Tempo-30-Zone", "es": "Fin de zona 30", "fr": "Fin de zone 30", "he": "סוף אזור 30 קמ״ש"], group: "zone", level: .ultimate),
        TrafficSignItem(key: "sign_pl_built_up_area", assetName: "sign_pl_built_up_area", answers: ["en": "Built-up Area Entrance", "pl": "Obszar zabudowany", "de": "Geschlossene Ortschaft", "es": "Entrada a poblado", "fr": "Entrée d'agglomération", "he": "כניסה לשטח עירוני"], group: "zone", level: .ultimate),
        TrafficSignItem(key: "sign_pl_end_built_up", assetName: "sign_pl_end_built_up", answers: ["en": "End of Built-up Area", "pl": "Koniec obszaru zabudowanego", "de": "Ende geschlossene Ortschaft", "es": "Fin de poblado", "fr": "Sortie d'agglomération", "he": "סוף שטח עירוני"], group: "zone", level: .ultimate),
        // MARK: Godlike (16) — Dimensions, Weight & Hazmat
        TrafficSignItem(key: "sign_pl_max_weight_3_5t", assetName: "sign_pl_max_weight_3_5t", answers: ["en": "Max Total Weight 3.5t", "pl": "Zakaz powyżej 3,5 t masy całk.", "de": "Zul. Gesamtgewicht 3,5 t", "es": "Masa máxima 3,5 t", "fr": "Poids maximal 3,5 t", "he": "משקל כולל מרבי 3.5 טון"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_pl_max_axle_2t", assetName: "sign_pl_max_axle_2t", answers: ["en": "Max Axle Load 10t", "pl": "Max nacisk osi 10 t", "de": "Achslast höchstens 10 t", "es": "Masa por eje 10 t", "fr": "Charge à l'essieu 10 t", "he": "עומס מרבי לסרן 10 טון"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_pl_max_height_3_8m", assetName: "sign_pl_max_height_3_8m", answers: ["en": "Max Vehicle Height 3.5m", "pl": "Max wysokość pojazdu 3,5 m", "de": "Durchfahrtshöhe max. 3,5 m", "es": "Altura máxima 3,5 m", "fr": "Hauteur limitée à 3,5 m", "he": "גובה מרבי 3.5 מ׳"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_pl_max_width_2_2m", assetName: "sign_pl_max_width_2_2m", answers: ["en": "Max Vehicle Width 2m", "pl": "Max szerokość pojazdu 2 m", "de": "Fahrzeugbreite max. 2 m", "es": "Anchura máxima 2 m", "fr": "Largeur limitée à 2 m", "he": "רוחב מרבי 2 מ׳"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_pl_max_length_10m", assetName: "sign_pl_max_length_10m", answers: ["en": "Max Vehicle Length 6m", "pl": "Max długość pojazdu 6 m", "de": "Fahrzeuglänge max. 6 m", "es": "Longitud máxima 6 m", "fr": "Longueur limitée à 6 m", "he": "אורך מרבי 6 מ׳"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_pl_min_distance_70m", assetName: "sign_pl_min_distance_70m", answers: ["en": "Min Distance 70m", "pl": "Zakaz jazdy bliżej niż 70 m", "de": "Mindestabstand 70 m", "es": "Separación mínima 70 m", "fr": "Distance minimale 70 m", "he": "מרחק מזערי 70 מ׳"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_pl_no_hazmat", assetName: "sign_pl_no_hazmat", answers: ["en": "No Dangerous Goods", "pl": "Zakaz materiałów niebezpiecznych", "de": "Verbot für Gefahrgut", "es": "Prohibido mercancías peligrosas", "fr": "Interdit aux matières dangereuses", "he": "אסור לחומרים מסוכנים"], group: "hazmat", level: .godlike),
        TrafficSignItem(key: "sign_pl_no_explosives", assetName: "sign_pl_no_explosives", answers: ["en": "No Explosive / Flammable Cargo", "pl": "Zakaz materiałów wybuchowych/łatwopalnych", "de": "Keine explosionsgefährlichen Stoffe", "es": "Prohibido inflamables/explosivos", "fr": "Interdit aux matières explosives", "he": "אסור לחומרים דליקים ונפיצים"], group: "hazmat", level: .godlike),
        TrafficSignItem(key: "sign_pl_no_water_pollutants", assetName: "sign_pl_no_water_pollutants", answers: ["en": "No Water-Polluting Cargo", "pl": "Zakaz skażenia wód", "de": "Keine wassergefährdende Ladung", "es": "Prohibido contaminantes del agua", "fr": "Interdit aux polluants de l'eau", "he": "אסור למזהמי מים"], group: "hazmat", level: .godlike),
        TrafficSignItem(key: "sign_pl_no_trailers", assetName: "sign_pl_no_trailers", answers: ["en": "No Trailers", "pl": "Zakaz wjazdu z przyczepą", "de": "Verbot für Anhänger", "es": "Prohibido remolques", "fr": "Interdit aux remorques", "he": "אסורה כניסה לנגררים"], group: "ban", level: .godlike),
        TrafficSignItem(key: "sign_pl_no_tractors", assetName: "sign_pl_no_tractors", answers: ["en": "No Agricultural Tractors", "pl": "Zakaz wjazdu ciągników rolniczych", "de": "Verbot für Traktoren", "es": "Prohibido tractores", "fr": "Interdit aux tracteurs", "he": "אסורה כניסה לטרקטורים"], group: "ban", level: .godlike),
        TrafficSignItem(key: "sign_pl_no_horse_carts", assetName: "sign_pl_no_horse_carts", answers: ["en": "No Animal-Drawn Vehicles", "pl": "Zakaz wjazdu pojazdów zaprzęgowych", "de": "Verbot für Fuhrwerke", "es": "Prohibido tracción animal", "fr": "Interdit aux véhicules à traction animale", "he": "אסור לעגלות משא"], group: "ban", level: .godlike),
        TrafficSignItem(key: "sign_pl_emergency_phone", assetName: "sign_pl_emergency_phone", answers: ["en": "Telephone", "pl": "Telefon", "de": "Telefon", "es": "Teléfono", "fr": "Téléphone", "he": "טלפון"], group: "sos", level: .godlike),
        TrafficSignItem(key: "sign_pl_first_aid", assetName: "sign_pl_first_aid", answers: ["en": "First Aid Station", "pl": "Pierwsza pomoc", "de": "Erste Hilfe", "es": "Puesto de socorro", "fr": "Poste de secours", "he": "עזרה ראשונה"], group: "sos", level: .godlike),
        TrafficSignItem(key: "sign_pl_breakdown_bay", assetName: "sign_pl_breakdown_bay", answers: ["en": "Emergency Refuge Bay", "pl": "Zatoka", "de": "Nothaltebucht", "es": "Apartadero de emergencia", "fr": "Refuge d'urgence", "he": "מפרץ חירום"], group: "sos", level: .godlike),
        TrafficSignItem(key: "sign_pl_low_aircraft", assetName: "sign_pl_low_aircraft", answers: ["en": "Low-Flying Aircraft", "pl": "Nisko lecące samoloty", "de": "Flugbetrieb", "es": "Aviones a baja altura", "fr": "Survol d'avions à basse altitude", "he": "מטוסים טסים נמוך"], group: "warning", level: .godlike)
    ]

    private static let usTrafficSignsStorage: [TrafficSignItem] = [
        // MARK: Beginner (16)
        TrafficSignItem(key: "sign_us_stop", assetName: "sign_us_stop", answers: ["en": "Stop", "pl": "Stop", "de": "Stopp", "es": "Alto (Stop)", "fr": "Stop", "he": "עצור"], group: "priority", level: .beginner),
        TrafficSignItem(key: "sign_us_yield", assetName: "sign_us_yield", answers: ["en": "Yield", "pl": "Ustąp pierwszeństwa", "de": "Vorfahrt gewähren", "es": "Ceda el paso", "fr": "Cédez le passage", "he": "תן זכות קדימה"], group: "priority", level: .beginner),
        TrafficSignItem(key: "sign_us_do_not_enter", assetName: "sign_us_do_not_enter", answers: ["en": "Do Not Enter", "pl": "Zakaz wjazdu", "de": "Einfahrt verboten", "es": "No entrar", "fr": "Sens interdit", "he": "אין כניסה"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_us_wrong_way", assetName: "sign_us_wrong_way", answers: ["en": "Wrong Way", "pl": "Jazda pod prąd", "de": "Falsche Richtung", "es": "Sentido contrario", "fr": "Sens contraire", "he": "כיוון שגוי"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_us_speed_limit", assetName: "sign_us_speed_limit", answers: ["en": "Speed Limit 50 (mph)", "pl": "Limit prędkości 50 (mph)", "de": "Tempolimit 50 (mph)", "es": "Velocidad máxima 50 (mph)", "fr": "Limite de vitesse 50 (mph)", "he": "מהירות מרבית 50 (מייל/ש׳)"], group: "speed", level: .beginner),
        TrafficSignItem(key: "sign_us_parking", assetName: "sign_us_parking", answers: ["en": "Parking Area", "pl": "Parking", "de": "Parkplatz", "es": "Estacionamiento", "fr": "Stationnement", "he": "חניה"], group: "info", level: .beginner),
        TrafficSignItem(key: "sign_us_pedestrian_crossing", assetName: "sign_us_pedestrian_crossing", answers: ["en": "Pedestrian Crossing", "pl": "Przejście dla pieszych", "de": "Fußgängerüberweg", "es": "Paso de peatones", "fr": "Passage piéton", "he": "מעבר חציה"], group: "warning", level: .beginner),
        TrafficSignItem(key: "sign_us_one_way", assetName: "sign_us_one_way", answers: ["en": "One Way", "pl": "Droga jednokierunkowa", "de": "Einbahnstraße", "es": "Un solo sentido", "fr": "Sens unique", "he": "רחוב חד-סטרי"], group: "info", level: .beginner),
        TrafficSignItem(key: "sign_us_straight_only", assetName: "sign_us_straight_only", answers: ["en": "Straight Only", "pl": "Tylko prosto", "de": "Nur geradeaus", "es": "Solo recto", "fr": "Tout droit seulement", "he": "ישר בלבד"], group: "mandatory", level: .beginner),
        TrafficSignItem(key: "sign_us_right_turn_only", assetName: "sign_us_right_turn_only", answers: ["en": "Right Turn Only", "pl": "Tylko w prawo", "de": "Nur rechts abbiegen", "es": "Solo girar a la derecha", "fr": "Tourner à droite seulement", "he": "פנייה ימינה בלבד"], group: "mandatory", level: .beginner),
        TrafficSignItem(key: "sign_us_left_turn_only", assetName: "sign_us_left_turn_only", answers: ["en": "Left Turn Only", "pl": "Tylko w lewo", "de": "Nur links abbiegen", "es": "Solo girar a la izquierda", "fr": "Tourner à gauche seulement", "he": "פנייה שמאלה בלבד"], group: "mandatory", level: .beginner),
        TrafficSignItem(key: "sign_us_no_pedestrians", assetName: "sign_us_no_pedestrians", answers: ["en": "No Pedestrians", "pl": "Zakaz ruchu pieszych", "de": "Verbot für Fußgänger", "es": "Prohibido peatones", "fr": "Interdit aux piétons", "he": "אסורה כניסה להולכי רגל"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_us_no_bicycles", assetName: "sign_us_no_bicycles", answers: ["en": "No Bicycles", "pl": "Zakaz wjazdu rowerów", "de": "Verbot für Radfahrer", "es": "Prohibido bicicletas", "fr": "Interdit aux vélos", "he": "אסורה כניסה לאופניים"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_us_no_trucks", assetName: "sign_us_no_trucks", answers: ["en": "No Trucks", "pl": "Zakaz wjazdu ciężarówek", "de": "Verbot für LKW", "es": "Prohibido camiones", "fr": "Interdit aux camions", "he": "אסורה כניסה למשאיות"], group: "ban", level: .beginner),
        TrafficSignItem(key: "sign_us_school_zone", assetName: "sign_us_school_zone", answers: ["en": "School Zone", "pl": "Strefa szkolna", "de": "Schulzone", "es": "Zona escolar", "fr": "Zone scolaire", "he": "אזור בית ספר"], group: "warning", level: .beginner),
        TrafficSignItem(key: "sign_us_road_closed", assetName: "sign_us_road_closed", answers: ["en": "Road Closed", "pl": "Droga zamknięta", "de": "Straße gesperrt", "es": "Carretera cerrada", "fr": "Route barrée", "he": "כביש סגור"], group: "ban", level: .beginner),
        // MARK: Easy (16)
        TrafficSignItem(key: "sign_us_curve_right", assetName: "sign_us_curve_right", answers: ["en": "Curve Right", "pl": "Zakręt w prawo", "de": "Rechtskurve", "es": "Curva a la derecha", "fr": "Virage à droite", "he": "עיקול ימינה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_curve_left", assetName: "sign_us_curve_left", answers: ["en": "Curve Left", "pl": "Zakręt w lewo", "de": "Linkskurve", "es": "Curva a la izquierda", "fr": "Virage à gauche", "he": "עיקול שמאלה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_winding_road", assetName: "sign_us_winding_road", answers: ["en": "Winding Road", "pl": "Kręta droga", "de": "Kurvenreiche Strecke", "es": "Camino sinuoso", "fr": "Route sinueuse", "he": "דרך מתפתלת"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_slippery", assetName: "sign_us_slippery", answers: ["en": "Slippery When Wet", "pl": "Ślisko podczas deszczu", "de": "Rutschig bei Nässe", "es": "Resbaladizo si está mojado", "fr": "Glissant par temps humide", "he": "מחליק כשרטוב"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_workers", assetName: "sign_us_workers", answers: ["en": "Workers Ahead", "pl": "Roboty drogowe", "de": "Bauarbeiter voraus", "es": "Trabajadores adelante", "fr": "Travaux devant", "he": "עובדים בדרך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_flagger", assetName: "sign_us_flagger", answers: ["en": "Flagger Ahead", "pl": "Osoba kierująca ruchem", "de": "Verkehrslotsen voraus", "es": "Banderillero adelante", "fr": "Signaleur devant", "he": "פקח תנועה לפניך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_signal_ahead", assetName: "sign_us_signal_ahead", answers: ["en": "Traffic Signal Ahead", "pl": "Sygnalizacja świetlna", "de": "Ampel voraus", "es": "Semáforo adelante", "fr": "Feux tricolores devant", "he": "רמזור לפניך"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_deer", assetName: "sign_us_deer", answers: ["en": "Deer Crossing", "pl": "Przejście dla jeleni", "de": "Wildwechsel (Hirsch)", "es": "Cruce de ciervos", "fr": "Passage de cerfs", "he": "חציית צבאים"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_cattle", assetName: "sign_us_cattle", answers: ["en": "Cattle Crossing", "pl": "Zwierzęta gospodarskie", "de": "Viehwechsel", "es": "Cruce de ganado", "fr": "Passage de bétail", "he": "חציית בקר"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_road_narrows", assetName: "sign_us_road_narrows", answers: ["en": "Road Narrows", "pl": "Zwężenie jezdni", "de": "Fahrbahnverengung", "es": "Carretera se estrecha", "fr": "Chaussée rétrécie", "he": "היצרות הכביש"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_bump", assetName: "sign_us_bump", answers: ["en": "Bump", "pl": "Wybój / Garb", "de": "Bodenwelle", "es": "Bache / Resalto", "fr": "Bosse", "he": "מהמורה"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_hill", assetName: "sign_us_hill", answers: ["en": "Steep Grade / Hill", "pl": "Strome wzniesienie / zjazd", "de": "Steiles Gefälle", "es": "Pendiente pronunciada", "fr": "Pente raide", "he": "מדרון תלול"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_two_way", assetName: "sign_us_two_way", answers: ["en": "Two-Way Traffic", "pl": "Ruch dwukierunkowy", "de": "Gegenverkehr", "es": "Tráfico en dos sentidos", "fr": "Circulation à double sens", "he": "תנועה דו-סטרית"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_divided_begins", assetName: "sign_us_divided_begins", answers: ["en": "Divided Highway Begins", "pl": "Początek drogi dwujezdniowej", "de": "Getrennte Fahrbahnen beginnen", "es": "Inicia carretera dividida", "fr": "Début de chaussées séparées", "he": "תחילת כביש מחולק"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_divided_ends", assetName: "sign_us_divided_ends", answers: ["en": "Divided Highway Ends", "pl": "Koniec drogi dwujezdniowej", "de": "Getrennte Fahrbahnen enden", "es": "Termina carretera dividida", "fr": "Fin de chaussées séparées", "he": "סוף כביש מחולק"], group: "warning", level: .easy),
        TrafficSignItem(key: "sign_us_crossroad", assetName: "sign_us_crossroad", answers: ["en": "Crossroad", "pl": "Skrzyżowanie", "de": "Kreuzung", "es": "Cruce de caminos", "fr": "Carrefour", "he": "צומת דרכים"], group: "warning", level: .easy),
        // MARK: Medium (16)
        TrafficSignItem(key: "sign_us_roundabout", assetName: "sign_us_roundabout", answers: ["en": "Roundabout", "pl": "Rondo", "de": "Kreisverkehr", "es": "Glorieta (Rotonda)", "fr": "Rond-point", "he": "כיכר"], group: "warning", level: .medium),
        TrafficSignItem(key: "sign_us_bicycle_crossing", assetName: "sign_us_bicycle_crossing", answers: ["en": "Bicycle Crossing", "pl": "Przejazd dla rowerów", "de": "Radwegkreuzung", "es": "Cruce de bicicletas", "fr": "Passage cycliste", "he": "חציית אופניים"], group: "warning", level: .medium),
        TrafficSignItem(key: "sign_us_shared_path", assetName: "sign_us_shared_path", answers: ["en": "Shared Bike & Pedestrian", "pl": "Rowerzyści i piesi", "de": "Rad- und Fußverkehr", "es": "Bicicletas y peatones", "fr": "Vélos et piétons", "he": "אופניים והולכי רגל"], group: "warning", level: .medium),
        TrafficSignItem(key: "sign_us_keep_right", assetName: "sign_us_keep_right", answers: ["en": "Keep Right", "pl": "Trzymaj się prawej", "de": "Rechts halten", "es": "Manténgase a la derecha", "fr": "Serrez à droite", "he": "שמור על הימין"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_us_keep_left", assetName: "sign_us_keep_left", answers: ["en": "Keep Left", "pl": "Trzymaj się lewej", "de": "Links halten", "es": "Manténgase a la izquierda", "fr": "Serrez à gauche", "he": "שמור על השמאל"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_us_do_not_pass", assetName: "sign_us_do_not_pass", answers: ["en": "Do Not Pass", "pl": "Zakaz wyprzedzania", "de": "Überholen verboten", "es": "No rebasar", "fr": "Interdiction de dépasser", "he": "איסור עקיפה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_us_pass_with_care", assetName: "sign_us_pass_with_care", answers: ["en": "Pass With Care", "pl": "Wyprzedzaj ostrożnie", "de": "Vorsichtig überholen", "es": "Rebase con cuidado", "fr": "Dépasser avec prudence", "he": "עקוף בזהירות"], group: "info", level: .medium),
        TrafficSignItem(key: "sign_us_no_u_turn", assetName: "sign_us_no_u_turn", answers: ["en": "No U-Turn", "pl": "Zakaz zawracania", "de": "Wendeverbot", "es": "Prohibido vuelta en U", "fr": "Demi-tour interdit", "he": "איסור פרסה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_us_no_left_turn", assetName: "sign_us_no_left_turn", answers: ["en": "No Left Turn", "pl": "Zakaz skrętu w lewo", "de": "Links abbiegen verboten", "es": "Prohibido girar a la izquierda", "fr": "Interdit de tourner à gauche", "he": "איסור פנייה שמאלה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_us_no_right_turn", assetName: "sign_us_no_right_turn", answers: ["en": "No Right Turn", "pl": "Zakaz skrętu w prawo", "de": "Rechts abbiegen verboten", "es": "Prohibido girar a la derecha", "fr": "Interdit de tourner à droite", "he": "איסור פנייה ימינה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_us_straight_or_left", assetName: "sign_us_straight_or_left", answers: ["en": "Ahead or Left Only", "pl": "Prosto lub w lewo", "de": "Geradeaus oder links", "es": "Solo recto o izquierda", "fr": "Tout droit ou à gauche", "he": "ישר או שמאלה"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_us_straight_or_right", assetName: "sign_us_straight_or_right", answers: ["en": "Ahead or Right Only", "pl": "Prosto lub w prawo", "de": "Geradeaus oder rechts", "es": "Solo recto o derecha", "fr": "Tout droit ou à droite", "he": "ישר או ימינה"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_us_left_or_right", assetName: "sign_us_left_or_right", answers: ["en": "Left or Right Turn Only", "pl": "Skręt w lewo lub w prawo", "de": "Links oder rechts abbiegen", "es": "Solo giro izquierda o derecha", "fr": "À gauche ou à droite", "he": "שמאלה או ימינה"], group: "mandatory", level: .medium),
        TrafficSignItem(key: "sign_us_no_parking", assetName: "sign_us_no_parking", answers: ["en": "No Parking", "pl": "Zakaz parkowania", "de": "Parkverbot", "es": "No estacionar", "fr": "Stationnement interdit", "he": "אין חניה"], group: "ban", level: .medium),
        TrafficSignItem(key: "sign_us_dead_end", assetName: "sign_us_dead_end", answers: ["en": "Dead End", "pl": "Ślepa ulica", "de": "Sackgasse", "es": "Calle sin salida", "fr": "Impasse", "he": "ללא מוצא"], group: "warning", level: .medium),
        TrafficSignItem(key: "sign_us_no_outlet", assetName: "sign_us_no_outlet", answers: ["en": "No Outlet", "pl": "Brak przejazdu", "de": "Keine Durchfahrt", "es": "Sin salida", "fr": "Voie sans issue", "he": "אין יציאה"], group: "warning", level: .medium),
        // MARK: Hard (16)
        TrafficSignItem(key: "sign_us_merge_right", assetName: "sign_us_merge_right", answers: ["en": "Merge from Right", "pl": "Włączenie się z prawej", "de": "Einfädeln von rechts", "es": "Incorporación por la derecha", "fr": "Insertion par la droite", "he": "התמזגות מימין"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_us_added_lane", assetName: "sign_us_added_lane", answers: ["en": "Added Lane", "pl": "Nowy pas ruchu", "de": "Zusätzlicher Fahrstreifen", "es": "Carril añadido", "fr": "Voie ajoutée", "he": "נתיב נוסף"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_us_lane_ends", assetName: "sign_us_lane_ends", answers: ["en": "Right Lane Ends", "pl": "Koniec prawego pasa", "de": "Rechter Fahrstreifen endet", "es": "Termina el carril derecho", "fr": "Fin de la voie droite", "he": "הנתיב הימני מסתיים"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_us_side_road_right", assetName: "sign_us_side_road_right", answers: ["en": "Side Road Right", "pl": "Boczna droga z prawej", "de": "Seitenstraße rechts", "es": "Camino lateral derecho", "fr": "Route latérale à droite", "he": "דרך צדדית מימין"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_us_t_intersection", assetName: "sign_us_t_intersection", answers: ["en": "T-Intersection", "pl": "Skrzyżowanie typu T", "de": "T-Kreuzung", "es": "Intersección en T", "fr": "Intersection en T", "he": "צומת T"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_us_y_intersection", assetName: "sign_us_y_intersection", answers: ["en": "Y-Intersection", "pl": "Skrzyżowanie typu Y", "de": "Y-Kreuzung", "es": "Intersección en Y", "fr": "Intersection en Y", "he": "צומת Y"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_us_stop_ahead", assetName: "sign_us_stop_ahead", answers: ["en": "Stop Ahead", "pl": "Znak Stop przed tobą", "de": "Stoppschild voraus", "es": "Alto adelante", "fr": "Stop devant", "he": "תמרור עצור לפניך"], group: "priority", level: .hard),
        TrafficSignItem(key: "sign_us_yield_ahead", assetName: "sign_us_yield_ahead", answers: ["en": "Yield Ahead", "pl": "Ustąp pierwszeństwa przed tobą", "de": "Vorfahrt gewähren voraus", "es": "Ceda el paso adelante", "fr": "Cédez le passage devant", "he": "זכות קדימה לפניך"], group: "priority", level: .hard),
        TrafficSignItem(key: "sign_us_railroad_advance", assetName: "sign_us_railroad_advance", answers: ["en": "Railroad Crossing Ahead", "pl": "Przejazd kolejowy przed tobą", "de": "Bahnübergang voraus", "es": "Cruce ferroviario adelante", "fr": "Passage à niveau devant", "he": "מפגש מסילה לפניך"], group: "rail", level: .hard),
        TrafficSignItem(key: "sign_us_railroad_crossbuck", assetName: "sign_us_railroad_crossbuck", answers: ["en": "Railroad Crossbuck", "pl": "Krzyż św. Andrzeja (USA)", "de": "Bahnübergangskreuz", "es": "Cruce de ferrocarril", "fr": "Croix de Saint-André", "he": "צלב מסילת ברזל"], group: "rail", level: .hard),
        TrafficSignItem(key: "sign_us_light_rail", assetName: "sign_us_light_rail", answers: ["en": "High-Speed Train Crossing", "pl": "Szybka kolej (powyżej 80 mph)", "de": "Schnellzug-Übergang", "es": "Tren de alta velocidad", "fr": "Train à grande vitesse", "he": "חציית רכבת מהירה"], group: "rail", level: .hard),
        TrafficSignItem(key: "sign_us_reverse_curve", assetName: "sign_us_reverse_curve", answers: ["en": "Reverse Curve Right", "pl": "Podwójny zakręt (najpierw w prawo)", "de": "Doppelkurve (rechts)", "es": "Curva inversa derecha", "fr": "Double virage à droite", "he": "עיקול כפול ימינה"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_us_hairpin_curve", assetName: "sign_us_hairpin_curve", answers: ["en": "Hairpin Curve Right", "pl": "Ostry nawrót w prawo", "de": "Haarnadelkurve rechts", "es": "Curva cerrada derecha", "fr": "Virage en épingle droite", "he": "סיבוב פרסה חד ימינה"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_us_sharp_turn_right", assetName: "sign_us_sharp_turn_right", answers: ["en": "Sharp Turn Right", "pl": "Ostry skręt w prawo", "de": "Scharfe Kurve rechts", "es": "Giro cerrado derecha", "fr": "Virage serré à droite", "he": "פנייה חדה ימינה"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_us_narrow_bridge", assetName: "sign_us_narrow_bridge", answers: ["en": "Narrow Bridge", "pl": "Wąski most", "de": "Schmale Brücke", "es": "Puente angosto", "fr": "Pont étroit", "he": "גשר צר"], group: "warning", level: .hard),
        TrafficSignItem(key: "sign_us_one_lane_bridge", assetName: "sign_us_one_lane_bridge", answers: ["en": "One Lane Bridge", "pl": "Most jednopasmowy", "de": "Einspurige Brücke", "es": "Puente de un carril", "fr": "Pont à une voie", "he": "גשר חד-נתיבי"], group: "warning", level: .hard),
        // MARK: Ultimate (16)
        TrafficSignItem(key: "sign_us_slower_keep_right", assetName: "sign_us_slower_keep_right", answers: ["en": "Slower Traffic Keep Right", "pl": "Wolniejsi trzymają się prawej", "de": "Langsamere rechts fahren", "es": "Tráfico lento a la derecha", "fr": "Véhicules lents à droite", "he": "תנועה איטית בימין"], group: "info", level: .ultimate),
        TrafficSignItem(key: "sign_us_no_turn_on_red", assetName: "sign_us_no_turn_on_red", answers: ["en": "No Turn on Red", "pl": "Zakaz skrętu na czerwonym", "de": "Kein Abbiegen bei Rot", "es": "No girar en luz roja", "fr": "Défense de tourner au feu rouge", "he": "אין פנייה באדום"], group: "ban", level: .ultimate),
        TrafficSignItem(key: "sign_us_left_turn_yield", assetName: "sign_us_left_turn_yield", answers: ["en": "Left Turn Yield on Green", "pl": "Skręt w lewo ustępuje na zielonym", "de": "Linksabbieger Vorfahrt achten", "es": "Vuelta izquierda cede en verde", "fr": "Tourner à gauche céder au vert", "he": "פנייה שמאלה תן זכות בירוק"], group: "priority", level: .ultimate),
        TrafficSignItem(key: "sign_us_bike_lane", assetName: "sign_us_bike_lane", answers: ["en": "Bike Lane", "pl": "Pas dla rowerów", "de": "Fahrradstreifen", "es": "Carril para bicicletas", "fr": "Piste cyclable", "he": "נתיב אופניים"], group: "info", level: .ultimate),
        TrafficSignItem(key: "sign_us_school_bus_stop", assetName: "sign_us_school_bus_stop", answers: ["en": "School Bus Stop Ahead", "pl": "Przystanek autobusu szkolnego", "de": "Schulbushaltestelle voraus", "es": "Parada de autobús escolar", "fr": "Arrêt de bus scolaire", "he": "תחנת הסעה לפניך"], group: "warning", level: .ultimate),
        TrafficSignItem(key: "sign_us_playground", assetName: "sign_us_playground", answers: ["en": "Playground", "pl": "Plac zabaw", "de": "Spielplatz", "es": "Área de juegos", "fr": "Aire de jeux", "he": "גן שעשועים"], group: "warning", level: .ultimate),
        TrafficSignItem(key: "sign_us_dip", assetName: "sign_us_dip", answers: ["en": "Dip", "pl": "Zagłębienie jezdni", "de": "Senke", "es": "Vado / Depresión", "fr": "Cassis", "he": "שקע בכביש"], group: "warning", level: .ultimate),
        TrafficSignItem(key: "sign_us_loose_gravel", assetName: "sign_us_loose_gravel", answers: ["en": "Loose Gravel", "pl": "Luźny żwir", "de": "Rollsplitt", "es": "Grava suelta", "fr": "Gravillons", "he": "חצץ רופף"], group: "warning", level: .ultimate),
        TrafficSignItem(key: "sign_us_shoulder_drop", assetName: "sign_us_shoulder_drop", answers: ["en": "Shoulder Drop-Off", "pl": "Obniżone pobocze", "de": "Tiefer Bankettabsatz", "es": "Desnivel en el acotamiento", "fr": "Accotement en contrebas", "he": "שוליים שקועים"], group: "warning", level: .ultimate),
        TrafficSignItem(key: "sign_us_uneven_lanes", assetName: "sign_us_uneven_lanes", answers: ["en": "Uneven Lanes", "pl": "Nierówne pasy ruchu", "de": "Unebene Fahrstreifen", "es": "Carriles desnivelados", "fr": "Voies dénivelées", "he": "נתיבים לא אחידים"], group: "warning", level: .ultimate),
        TrafficSignItem(key: "sign_us_low_clearance", assetName: "sign_us_low_clearance", answers: ["en": "Low Clearance (12′ 6″)", "pl": "Niski przejazd (12′ 6″)", "de": "Niedrige Durchfahrt (12′ 6″)", "es": "Altura libre baja (12′ 6″)", "fr": "Hauteur limitée (12′ 6″)", "he": "גובה מוגבל (12′ 6″)"], group: "warning", level: .ultimate),
        TrafficSignItem(key: "sign_us_double_arrow", assetName: "sign_us_double_arrow", answers: ["en": "Double Arrow", "pl": "Objazd z obu stron", "de": "Beidseitig vorbeifahren", "es": "Doble flecha", "fr": "Double flèche", "he": "חץ כפול"], group: "warning", level: .ultimate),
        TrafficSignItem(key: "sign_us_chevron", assetName: "sign_us_chevron", answers: ["en": "Chevron Alignment", "pl": "Tablica prowadząca (zakręt)", "de": "Richtungstafel Kurve", "es": "Señal de alineación", "fr": "Balise de virage", "he": "תמרור כיוון לעיקול"], group: "warning", level: .ultimate),
        TrafficSignItem(key: "sign_us_no_passing_pennant", assetName: "sign_us_no_passing_pennant", answers: ["en": "No Passing Zone", "pl": "Strefa zakazu wyprzedzania", "de": "Überholverbot-Zone", "es": "Zona de no rebasar", "fr": "Zone sans dépassement", "he": "אזור איסור עקיפה"], group: "ban", level: .ultimate),
        TrafficSignItem(key: "sign_us_emergency_stopping", assetName: "sign_us_emergency_stopping", answers: ["en": "Emergency Stopping Only", "pl": "Tylko postój awaryjny", "de": "Nur Nothalt", "es": "Solo paradas de emergencia", "fr": "Arrêt d'urgence seulement", "he": "עצירת חירום בלבד"], group: "info", level: .ultimate),
        TrafficSignItem(key: "sign_us_speed_hump", assetName: "sign_us_speed_hump", answers: ["en": "Speed Hump", "pl": "Próg zwalniający", "de": "Bremsschwelle", "es": "Tope / Reductor", "fr": "Ralentisseur", "he": "פס האטה"], group: "warning", level: .ultimate),
        // MARK: Godlike (16)
        TrafficSignItem(key: "sign_us_weight_limit", assetName: "sign_us_weight_limit", answers: ["en": "Weight Limit 10 Tons", "pl": "Limit masy 10 ton", "de": "Gewichtslimit 10 Tonnen", "es": "Límite de peso 10 t", "fr": "Poids limité à 10 t", "he": "הגבלת משקל 10 טון"], group: "dimension", level: .godlike),
        TrafficSignItem(key: "sign_us_truck_rollover", assetName: "sign_us_truck_rollover", answers: ["en": "Truck Rollover", "pl": "Ryzyko wywrócenia ciężarówki", "de": "Kippgefahr für LKW", "es": "Vuelco de camiones", "fr": "Risque de renversement", "he": "סכנת התהפכות משאית"], group: "warning", level: .godlike),
        TrafficSignItem(key: "sign_us_runaway_truck", assetName: "sign_us_runaway_truck", answers: ["en": "Runaway Truck Ramp", "pl": "Zjazd awaryjny dla ciężarówek", "de": "Notfallspur für LKW", "es": "Rampa de frenado", "fr": "Voie de détresse", "he": "רמפת בלימה למשאיות"], group: "info", level: .godlike),
        TrafficSignItem(key: "sign_us_hazmat_prohibited", assetName: "sign_us_hazmat_prohibited", answers: ["en": "Hazardous Materials Prohibited", "pl": "Zakaz materiałów niebezpiecznych", "de": "Gefahrgut verboten", "es": "Materiales peligrosos prohibidos", "fr": "Matières dangereuses interdites", "he": "אסור לחומרים מסוכנים"], group: "hazmat", level: .godlike),
        TrafficSignItem(key: "sign_us_hazmat_route", assetName: "sign_us_hazmat_route", answers: ["en": "Hazardous Materials Route", "pl": "Trasa dla materiałów niebezpiecznych", "de": "Gefahrgutroute", "es": "Ruta de materiales peligrosos", "fr": "Itinéraire matières dangereuses", "he": "מסלול לחומרים מסוכנים"], group: "hazmat", level: .godlike),
        TrafficSignItem(key: "sign_us_farm_machinery", assetName: "sign_us_farm_machinery", answers: ["en": "Farm Machinery", "pl": "Maszyny rolnicze", "de": "Landwirtschaftliche Fahrzeuge", "es": "Maquinaria agrícola", "fr": "Engins agricoles", "he": "כלים חקלאיים"], group: "warning", level: .godlike),
        TrafficSignItem(key: "sign_us_horse_drawn", assetName: "sign_us_horse_drawn", answers: ["en": "Horse-Drawn Vehicle", "pl": "Pojazdy zaprzęgowe", "de": "Pferdefuhrwerke", "es": "Vehículos de tracción animal", "fr": "Véhicules hippomobiles", "he": "עגלה רתומה לסוס"], group: "warning", level: .godlike),
        TrafficSignItem(key: "sign_us_equestrian", assetName: "sign_us_equestrian", answers: ["en": "Equestrian Crossing", "pl": "Przejście dla jeźdźców", "de": "Reiterkreuzung", "es": "Cruce ecuestre", "fr": "Passage cavaliers", "he": "חציית סוסים"], group: "warning", level: .godlike),
        TrafficSignItem(key: "sign_us_snowmobile", assetName: "sign_us_snowmobile", answers: ["en": "Snowmobile Crossing", "pl": "Przejazd skuterów śnieżnych", "de": "Schneemobil-Übergang", "es": "Cruce de motos de nieve", "fr": "Passage motoneige", "he": "חציית אופנועי שלג"], group: "warning", level: .godlike),
        TrafficSignItem(key: "sign_us_fire_station", assetName: "sign_us_fire_station", answers: ["en": "Fire Station", "pl": "Straż pożarna", "de": "Feuerwehr", "es": "Estación de bomberos", "fr": "Caserne de pompiers", "he": "תחנת כיבוי אש"], group: "sos", level: .godlike),
        TrafficSignItem(key: "sign_us_hospital", assetName: "sign_us_hospital", answers: ["en": "Hospital", "pl": "Szpital", "de": "Krankenhaus", "es": "Hospital", "fr": "Hôpital", "he": "בית חולים"], group: "sos", level: .godlike),
        TrafficSignItem(key: "sign_us_telephone", assetName: "sign_us_telephone", answers: ["en": "Telephone", "pl": "Telefon", "de": "Telefon", "es": "Teléfono", "fr": "Téléphone", "he": "טלפון"], group: "sos", level: .godlike),
        TrafficSignItem(key: "sign_us_gas", assetName: "sign_us_gas", answers: ["en": "Gas / Fuel", "pl": "Stacja paliw", "de": "Tankstelle", "es": "Gasolinera", "fr": "Station-service", "he": "תחנת דלק"], group: "info", level: .godlike),
        TrafficSignItem(key: "sign_us_camping", assetName: "sign_us_camping", answers: ["en": "Camping", "pl": "Kemping", "de": "Campingplatz", "es": "Campamento", "fr": "Camping", "he": "מחנאות"], group: "info", level: .godlike),
        TrafficSignItem(key: "sign_us_ems", assetName: "sign_us_ems", answers: ["en": "Emergency Medical Services", "pl": "Ratownictwo medyczne", "de": "Rettungsdienst", "es": "Servicios médicos de emergencia", "fr": "Services médicaux d'urgence", "he": "שירותי חירום רפואיים"], group: "sos", level: .godlike),
        TrafficSignItem(key: "sign_us_falling_rocks", assetName: "sign_us_falling_rocks", answers: ["en": "Falling Rocks", "pl": "Spadające skały", "de": "Steinschlag", "es": "Caída de rocas", "fr": "Chute de pierres", "he": "מפולת אבנים"], group: "warning", level: .godlike)
    ]

    func localizedTrafficSignAnswer(for item: TrafficSignItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.answers[lang] ?? item.answers["en"] ?? item.key
    }

    func trafficSignPool(for level: GameLevel, region: TrafficSignRegion = TrafficSignRegion.selectedRegion) -> [TrafficSignItem] {
        trafficSignItems(for: region).filter { $0.level == level }
    }

    func generateTrafficSigns(level: GameLevel, maxTime: Double, region: TrafficSignRegion = TrafficSignRegion.selectedRegion) -> Question {
        let pool = trafficSignPool(for: level, region: region)
        let allForRegion = trafficSignItems(for: region)
        let item = pool.randomElement() ?? allForRegion[0]
        return makeTrafficSignQuestion(from: item, maxTime: maxTime, region: region)
    }

    func makeTrafficSignQuestion(from item: TrafficSignItem, maxTime: Double, region: TrafficSignRegion = TrafficSignRegion.selectedRegion) -> Question {
        let correct = localizedTrafficSignAnswer(for: item)
        let allForRegion = trafficSignItems(for: region)
        let sameGroup = allForRegion
            .filter { $0.group == item.group && $0.key != item.key }
            .map { localizedTrafficSignAnswer(for: $0) }
            .shuffled()
        let sameLevel = allForRegion
            .filter { $0.level == item.level && $0.key != item.key }
            .map { localizedTrafficSignAnswer(for: $0) }
            .shuffled()

        let options = makeStringOptions(correct: correct, distractors: sameGroup + sameLevel)
        let correctIdx = options.firstIndex(of: correct) ?? 0

        return Question(
            itemKey: item.key,
            text: "",
            subtext: NSLocalizedString("prompt_traffic_sign", comment: "What does this traffic sign mean?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            flagImageName: item.assetName
        )
    }

    // MARK: - 33. Country Silhouettes (A3)

    private static let silhouetteBeginnerCountries: [String] = [
        "Italy", "Japan", "Australia", "United States", "Brazil",
        "United Kingdom", "France", "India", "Chile", "Poland",
        "Greece", "Spain", "Germany", "Mexico", "Egypt",
        "Canada", "Russia", "People's Republic of China", "South Africa", "Argentina",
        "Norway", "Sweden", "Finland", "Iceland", "New Zealand"
    ]

    private static let silhouetteEasyCountries: [String] = [
        "Portugal", "Ireland", "Switzerland", "Austria", "Belgium",
        "Netherlands", "Denmark", "Czech Republic", "Slovakia", "Hungary",
        "Romania", "Ukraine", "Turkey", "South Korea", "Thailand",
        "Vietnam", "Indonesia", "Philippines", "Cuba", "Colombia",
        "Peru", "Venezuela", "Morocco", "Algeria", "Nigeria",
        "Kenya", "Ethiopia", "Madagascar", "Saudi Arabia", "Iran",
        "Iraq", "Israel", "Sri Lanka", "Pakistan", "Bangladesh"
    ]

    private static let silhouetteMediumCountries: [String] = [
        "Albania", "Belarus", "Bosnia and Herzegovina", "Bulgaria", "Croatia",
        "Estonia", "Latvia", "Lithuania", "Moldova", "Montenegro",
        "Macedonia", "Serbia", "Slovenia", "Georgia", "Armenia",
        "Azerbaijan", "Belize", "Bolivia", "Costa Rica", "Dominican Republic",
        "Ecuador", "El Salvador", "Guatemala", "Guyana", "Haiti",
        "Honduras", "Nicaragua", "Panama", "Paraguay", "Suriname",
        "Uruguay"
    ]

    private static let silhouetteHardCountries: [String] = [
        "Afghanistan", "Bahrain", "Bhutan", "Brunei", "Cambodia",
        "East Timor", "Jordan", "Kazakhstan", "Kuwait", "Kyrgyzstan",
        "Laos", "Lebanon", "Malaysia", "Mongolia", "Myanmar",
        "Nepal", "North Korea", "Oman", "Palestine", "Qatar",
        "Republic of China", "Syria", "Tajikistan", "Turkmenistan", "United Arab Emirates",
        "Uzbekistan", "Yemen"
    ]

    private static let silhouetteUltimateCountries: [String] = [
        "Angola", "Benin", "Botswana", "Burkina Faso", "Burundi",
        "Cameroon", "Central African Republic", "Chad", "Cote d'Ivoire", "Democratic Republic of the Congo",
        "Djibouti", "Equatorial Guinea", "Eritrea", "Gabon", "Gambia",
        "Ghana", "Guinea", "Guinea-Bissau", "Lesotho", "Liberia",
        "Libya", "Malawi", "Mali", "Mauritania", "Mozambique",
        "Namibia", "Niger", "Republic of the Congo", "Rwanda", "Senegal",
        "Sierra Leone", "Somalia", "Sudan", "Swaziland", "Tanzania",
        "Togo", "Tunisia", "Uganda", "Western Sahara", "Zambia",
        "Zimbabwe"
    ]

    private static let silhouetteShapeClusters: [[String]] = [
        ["Italy", "Thailand", "Tunisia", "Chile", "Norway", "Vietnam"],
        ["Austria", "Hungary", "Slovakia", "Czech Republic", "Switzerland"],
        ["Vietnam", "Laos", "Norway", "Sweden", "Chile", "Malawi"],
        ["Togo", "Benin", "Ghana", "Malawi", "Gambia"],
        ["Poland", "Lithuania", "Belarus", "Romania", "France", "Spain"],
        ["Equatorial Guinea", "Central African Republic", "Suriname", "Guyana", "Uruguay"],
        ["Iraq", "Syria", "Jordan", "Yemen", "Oman"],
        ["Taiwan", "Republic of China", "Sri Lanka", "Madagascar", "Cyprus"],
        ["Monaco", "Vatican City", "San Marino", "Liechtenstein", "Andorra", "Luxembourg"],
        ["Nauru", "Tuvalu", "Palau", "Malta", "Bahrain", "Barbados"]
    ]

    var allCountrySilhouetteItems: [CountrySilhouetteItem] {
        var assigned = Set<String>()
        var result: [CountrySilhouetteItem] = []

        let levelLists: [(GameLevel, [String])] = [
            (.beginner, Self.silhouetteBeginnerCountries),
            (.easy, Self.silhouetteEasyCountries),
            (.medium, Self.silhouetteMediumCountries),
            (.hard, Self.silhouetteHardCountries),
            (.ultimate, Self.silhouetteUltimateCountries)
        ]

        let allSet = Set(allCountries)
        for (lvl, names) in levelLists {
            for country in names where allSet.contains(country) && !assigned.contains(country) {
                assigned.insert(country)
                let asset = "silhouette_\(country.replacingOccurrences(of: " ", with: "_"))"
                result.append(CountrySilhouetteItem(key: "sil_\(country)", countryName: country, assetName: asset, level: lvl))
            }
        }

        // Godlike: all remaining countries (islands, microstates, territories, lookalikes) so union = all 203 countries
        for country in allCountries where !assigned.contains(country) {
            assigned.insert(country)
            let asset = "silhouette_\(country.replacingOccurrences(of: " ", with: "_"))"
            result.append(CountrySilhouetteItem(key: "sil_\(country)", countryName: country, assetName: asset, level: .godlike))
        }
        return result
    }

    func countrySilhouettePool(for level: GameLevel) -> [CountrySilhouetteItem] {
        allCountrySilhouetteItems.filter { $0.level == level }
    }

    func generateCountrySilhouettes(level: GameLevel, maxTime: Double) -> Question {
        let pool = countrySilhouettePool(for: level)
        let item = pool.randomElement() ?? allCountrySilhouetteItems[0]
        return makeCountrySilhouetteQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeCountrySilhouetteQuestion(from item: CountrySilhouetteItem, level: GameLevel, maxTime: Double) -> Question {
        var clusterDistractors: [String] = []
        for cluster in Self.silhouetteShapeClusters where cluster.contains(item.countryName) {
            for candidate in cluster where candidate != item.countryName && allCountries.contains(candidate) {
                clusterDistractors.append(localizedCountryName(for: candidate))
            }
        }

        let correctLocalized = localizedCountryName(for: item.countryName)
        let regionalRaw = pickCountryDistractors(targetCountry: item.countryName, level: level)
            .filter { $0 != item.countryName }
            .map { localizedCountryName(for: $0) }

        let options = makeStringOptions(correct: correctLocalized, distractors: clusterDistractors.shuffled() + regionalRaw)
        let correctIdx = options.firstIndex(of: correctLocalized) ?? 0

        return Question(
            itemKey: item.key,
            text: "",
            subtext: NSLocalizedString("prompt_country_silhouette", comment: "Which country has this shape?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            flagImageName: item.assetName,
            promptImageIsTemplate: true
        )
    }
}
