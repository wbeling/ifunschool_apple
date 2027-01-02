import Foundation

// MARK: - Track B Phase 4 (B1 Native Audio Games: 43. Ear Training, 44. Audio Morse Code, 45. Spoken Mental Math)

struct EarTrainingItem {
    let key: String
    let expression: String
    let summaryAnswer: String
    let answers: [String: String]
    let events: [AudioToneEvent]
    let level: GameLevel
}

struct AudioMorseItem {
    let key: String
    let decoded: String
    let morseCode: String
    let unitDuration: Double
    let level: GameLevel
}

extension QuestionGenerator {

    fileprivate func audioLTR(_ s: String) -> String {
        "\u{2066}\(s)\u{2069}"
    }

    private static func midiFreq(_ midi: Int) -> Double {
        440.0 * pow(2.0, Double(midi - 69) / 12.0)
    }

    private static func audLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    // MARK: - 43. Musical Ear Training (96 Items: 16 per Level)

    var allEarTrainingItems: [EarTrainingItem] {
        Self.earTrainingStorage
    }

    func earTrainingPool(for level: GameLevel) -> [EarTrainingItem] {
        Self.earTrainingStorage.filter { $0.level == level }
    }

    func generateEarTraining(level: GameLevel, maxTime: Double) -> Question {
        let pool = earTrainingPool(for: level)
        let item = pool.randomElement() ?? Self.earTrainingStorage[0]
        return makeEarTrainingQuestion(from: item, maxTime: maxTime)
    }

    func localizedEarAnswer(for item: EarTrainingItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.answers[lang] ?? item.answers["en"] ?? item.summaryAnswer
    }

    func makeEarTrainingQuestion(from item: EarTrainingItem, maxTime: Double) -> Question {
        let correctAnswer = localizedEarAnswer(for: item)
        let levelPool = earTrainingPool(for: item.level).shuffled()
        let fallbackPool = Self.earTrainingStorage.shuffled()

        var options: [String] = [correctAnswer]
        for candidate in levelPool + fallbackPool {
            if options.count >= 4 { break }
            let ans = localizedEarAnswer(for: candidate)
            if !options.contains(ans) {
                options.append(ans)
            }
        }
        options.shuffle()
        let correctIdx = options.firstIndex(of: correctAnswer) ?? 0

        return Question(
            itemKey: item.key,
            text: NSLocalizedString("prompt_ear_training", comment: "Identify the sound"),
            subtext: nil,
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime * 1.15,
            audioPrompt: .toneSequence(events: item.events, visualHint: nil)
        )
    }

    private static func melodic(_ midis: [Int], step: Double = 0.52, dur: Double = 0.48) -> [AudioToneEvent] {
        midis.enumerated().map { idx, midi in
            AudioToneEvent(
                frequencies: [midiFreq(midi)],
                startTime: 0.04 + Double(idx) * step,
                duration: dur,
                waveform: .piano,
                gain: 0.68
            )
        }
    }

    private static func harmonic(_ midis: [Int], startTime: Double = 0.04, duration: Double = 1.25) -> [AudioToneEvent] {
        [AudioToneEvent(frequencies: midis.map { midiFreq($0) }, startTime: startTime, duration: duration, waveform: .piano, gain: 0.72)]
    }

    private static func arpAndChord(_ midis: [Int]) -> [AudioToneEvent] {
        var evs = melodic(midis, step: 0.24, dur: 0.36)
        let chordStart = 0.04 + Double(midis.count) * 0.24 + 0.12
        evs.append(AudioToneEvent(frequencies: midis.map { midiFreq($0) }, startTime: chordStart, duration: 0.95, waveform: .piano, gain: 0.72))
        return evs
    }

    private static func ear(_ id: String, _ level: GameLevel, _ expr: String, _ summary: String, _ answers: [String: String], _ events: [AudioToneEvent]) -> EarTrainingItem {
        EarTrainingItem(key: "ear_\(id)", expression: expr, summaryAnswer: summary, answers: answers, events: events, level: level)
    }

    static let earTrainingStorage: [EarTrainingItem] = {
        // Common interval/chord label dictionaries
        let unison = audLoc("Unison (Same)", "Pryma (ten sam)", "Prime (gleich)", "Unísono", "Unisson", "אוניסון")
        let octUp = audLoc("Octave Up", "Oktawa w górę", "Oktave hoch", "Octava arriba", "Octave montante", "אוקטבה מעלה")
        let higher = audLoc("Step Higher", "Wyżej (krok)", "Höher (Schritt)", "Más agudo", "Plus aigu", "גבוה יותר")
        let lower = audLoc("Step Lower", "Niżej (krok)", "Tiefer (Schritt)", "Más grave", "Plus grave", "נמוך יותר")
        let asc3 = audLoc("Ascending (Up)", "Wznosząco (w górę)", "Aufsteigend", "Ascendente", "Ascendant", "עולה")
        let desc3 = audLoc("Descending (Down)", "Opadająco (w dół)", "Absteigend", "Descendente", "Descendant", "יורד")
        let peak3 = audLoc("Up then Down", "W górę i w dół", "Hoch und runter", "Sube y baja", "Monte puis descend", "עולה ואז יורד")
        let valley3 = audLoc("Down then Up", "W dół i w górę", "Runter und hoch", "Baja y sube", "Descend puis monte", "יורד ואז עולה")

        let m2 = audLoc("Minor 2nd", "Sekunda mała", "Kleine Sekunde", "2.ª menor", "Seconde mineure", "סקונדה קטנה")
        let M2 = audLoc("Major 2nd", "Sekunda wielka", "Große Sekunde", "2.ª mayor", "Seconde majeure", "סקונדה גדולה")
        let m3 = audLoc("Minor 3rd", "Tercja mała", "Kleine Terz", "3.ª menor", "Tierce mineure", "טרצה קטנה")
        let M3 = audLoc("Major 3rd", "Tercja wielka", "Große Terz", "3.ª mayor", "Tierce majeure", "טרצה גדולה")
        let p4 = audLoc("Perfect 4th", "Kwarta czysta", "Reine Quarte", "4.ª justa", "Quarte juste", "קוורטה זכה")
        let tt = audLoc("Tritone (Aug 4)", "Tryton", "Tritonus", "Tritono", "Triton", "טריטון")
        let p5 = audLoc("Perfect 5th", "Kwinta czysta", "Reine Quinte", "5.ª justa", "Quinte juste", "קווינטה זכה")
        let m6 = audLoc("Minor 6th", "Seksta mała", "Kleine Sexte", "6.ª menor", "Sixte mineure", "סקסטה קטנה")
        let M6 = audLoc("Major 6th", "Seksta wielka", "Große Sexte", "6.ª mayor", "Sixte majeure", "סקסטה גדולה")
        let m7 = audLoc("Minor 7th", "Septyma mała", "Kleine Septime", "7.ª menor", "Septième mineure", "ספטימה קטנה")
        let M7 = audLoc("Major 7th", "Septyma wielka", "Große Septime", "7.ª mayor", "Septième majeure", "ספטימה גדולה")

        let chMaj = audLoc("Major Triad", "Trójdźwięk durowy", "Dur-Dreiklang", "Tríada mayor", "Accord majeur", "אקורד מז'ור")
        let chMin = audLoc("Minor Triad", "Trójdźwięk molowy", "Moll-Dreiklang", "Tríada menor", "Accord mineur", "אקורד מינור")
        let chDim = audLoc("Diminished Triad", "Zmniejszony", "Vermindert", "Disminuido", "Diminué", "מוקטן")
        let chAug = audLoc("Augmented Triad", "Zwiększony", "Übermäßig", "Aumentado", "Augmenté", "מוגדל")
        let chMaj7 = audLoc("Major 7th", "Durowy 7+ (Maj7)", "Maj7-Akkord", "Séptima mayor", "Majeur 7", "מז'ור 7")
        let chMin7 = audLoc("Minor 7th", "Molowy 7 (m7)", "Moll7-Akkord", "Séptima menor", "Mineur 7", "מינור 7")
        let chDom7 = audLoc("Dominant 7th", "Dominantowy 7", "Dominantseptakkord", "Séptima dominante", "Dominante 7", "דומיננט 7")
        let chSus2 = audLoc("Sus2 Chord", "Akord Sus2", "Sus2-Akkord", "Acorde Sus2", "Accord Sus2", "אקורד Sus2")
        let chSus4 = audLoc("Sus4 Chord", "Akord Sus4", "Sus4-Akkord", "Acorde Sus4", "Accord Sus4", "אקורד Sus4")
        let chDim7 = audLoc("Diminished 7th", "Zmniejszony 7", "Verminderter 7er", "7.ª disminuida", "Diminué 7", "מוקטן 7")

        let scMaj = audLoc("Major Scale", "Skala durowa", "Dur-Tonleiter", "Escala mayor", "Gamme majeure", "סולם מז'ורי")
        let scMin = audLoc("Natural Minor", "Molowa naturalna", "Natürliches Moll", "Menor natural", "Mineure naturelle", "מינור טבעי")
        let scHarm = audLoc("Harmonic Minor", "Molowa harmoniczna", "Harmonisches Moll", "Menor armónica", "Mineure harmonique", "מינור הרמוני")
        let scDor = audLoc("Dorian Mode", "Skala dorycka", "Dorisch", "Modo dórico", "Mode dorien", "מודוס דורי")
        let scPhr = audLoc("Phrygian Mode", "Skala frygijska", "Phrygisch", "Modo frigio", "Mode phrygien", "מודוס פריגי")
        let scLyd = audLoc("Lydian Mode", "Skala lidyjska", "Lydisch", "Modo lidio", "Mode lydien", "מודוס לידי")
        let scMix = audLoc("Mixolydian Mode", "Skala miksolidyjska", "Mixolydisch", "Modo mixolidio", "Mode mixolydien", "מודוס מיקסולידי")
        let scPent = audLoc("Major Pentatonic", "Pentatonika durowa", "Dur-Pentatonik", "Pentatónica mayor", "Pentatonique majeure", "פנטטוני מז'ור")
        let scBlues = audLoc("Blues Scale", "Skala bluesowa", "Bluestonleiter", "Escala de blues", "Gamme blues", "סולם בלוז")
        let scWhole = audLoc("Whole-Tone Scale", "Całotonowa", "Ganztonleiter", "Tonos enteros", "Gamme par tons", "סולם טונים שלמים")

        return [
            // Beginner (16: note direction & broad intervals on clear registers)
            ear("b_01", .beginner, "C4=C4", "Unison", unison, melodic([60, 60])),
            ear("b_02", .beginner, "C4→C5", "Octave", octUp, melodic([60, 72])),
            ear("b_03", .beginner, "C4→E4", "Higher", higher, melodic([60, 64])),
            ear("b_04", .beginner, "G4→D4", "Lower", lower, melodic([67, 62])),
            ear("b_05", .beginner, "C–E–G", "Up", asc3, melodic([60, 64, 67], step: 0.40, dur: 0.36)),
            ear("b_06", .beginner, "G–E–C", "Down", desc3, melodic([67, 64, 60], step: 0.40, dur: 0.36)),
            ear("b_07", .beginner, "C–G–C", "Peak", peak3, melodic([60, 67, 60], step: 0.40, dur: 0.36)),
            ear("b_08", .beginner, "G–C–G", "Valley", valley3, melodic([67, 60, 67], step: 0.40, dur: 0.36)),
            ear("b_09", .beginner, "D4=D4", "Unison", unison, melodic([62, 62])),
            ear("b_10", .beginner, "D4→D5", "Octave", octUp, melodic([62, 74])),
            ear("b_11", .beginner, "F4→A4", "Higher", higher, melodic([65, 69])),
            ear("b_12", .beginner, "A4→E4", "Lower", lower, melodic([69, 64])),
            ear("b_13", .beginner, "F–A–C", "Up", asc3, melodic([65, 69, 72], step: 0.40, dur: 0.36)),
            ear("b_14", .beginner, "C5–A4–F4", "Down", desc3, melodic([72, 69, 65], step: 0.40, dur: 0.36)),
            ear("b_15", .beginner, "D–A–D", "Peak", peak3, melodic([62, 69, 62], step: 0.40, dur: 0.36)),
            ear("b_16", .beginner, "E–G–B", "Up", asc3, melodic([64, 67, 71], step: 0.40, dur: 0.36)),

            // Easy (16: core intervals M3, m3, P4, P5, Oct, Unison)
            ear("e_01", .easy, "C→E", "M3", M3, melodic([60, 64])),
            ear("e_02", .easy, "C→Eb", "m3", m3, melodic([60, 63])),
            ear("e_03", .easy, "C→F", "P4", p4, melodic([60, 65])),
            ear("e_04", .easy, "C→G", "P5", p5, melodic([60, 67])),
            ear("e_05", .easy, "C→C5", "Oct", octUp, melodic([60, 72])),
            ear("e_06", .easy, "D→F#", "M3", M3, melodic([62, 66])),
            ear("e_07", .easy, "D→F", "m3", m3, melodic([62, 65])),
            ear("e_08", .easy, "D→G", "P4", p4, melodic([62, 67])),
            ear("e_09", .easy, "D→A", "P5", p5, melodic([62, 69])),
            ear("e_10", .easy, "E→G#", "M3", M3, melodic([64, 68])),
            ear("e_11", .easy, "E→G", "m3", m3, melodic([64, 67])),
            ear("e_12", .easy, "F→Bb", "P4", p4, melodic([65, 70])),
            ear("e_13", .easy, "F→C5", "P5", p5, melodic([65, 72])),
            ear("e_14", .easy, "G→B", "M3", M3, melodic([67, 71])),
            ear("e_15", .easy, "A→C5", "m3", m3, melodic([69, 72])),
            ear("e_16", .easy, "G4=G4", "Unison", unison, melodic([67, 67])),

            // Medium (16: all 12 melodic intervals)
            ear("m_01", .medium, "C→Db", "m2", m2, melodic([60, 61])),
            ear("m_02", .medium, "C→D", "M2", M2, melodic([60, 62])),
            ear("m_03", .medium, "C→Eb", "m3", m3, melodic([60, 63])),
            ear("m_04", .medium, "C→E", "M3", M3, melodic([60, 64])),
            ear("m_05", .medium, "C→F", "P4", p4, melodic([60, 65])),
            ear("m_06", .medium, "C→F#", "TT", tt, melodic([60, 66])),
            ear("m_07", .medium, "C→G", "P5", p5, melodic([60, 67])),
            ear("m_08", .medium, "C→Ab", "m6", m6, melodic([60, 68])),
            ear("m_09", .medium, "C→A", "M6", M6, melodic([60, 69])),
            ear("m_10", .medium, "C→Bb", "m7", m7, melodic([60, 70])),
            ear("m_11", .medium, "C→B", "M7", M7, melodic([60, 71])),
            ear("m_12", .medium, "G→Ab", "m2", m2, melodic([67, 68])),
            ear("m_13", .medium, "F→B", "TT", tt, melodic([65, 71])),
            ear("m_14", .medium, "D→Bb", "m6", m6, melodic([62, 70])),
            ear("m_15", .medium, "G→E5", "M6", M6, melodic([67, 76])),
            ear("m_16", .medium, "E→D5", "m7", m7, melodic([64, 74])),

            // Hard (16: arpeggiated + blocked triads)
            ear("h_01", .hard, "C Maj", "Major", chMaj, arpAndChord([60, 64, 67])),
            ear("h_02", .hard, "C Min", "Minor", chMin, arpAndChord([60, 63, 67])),
            ear("h_03", .hard, "C Dim", "Dim", chDim, arpAndChord([60, 63, 66])),
            ear("h_04", .hard, "C Aug", "Aug", chAug, arpAndChord([60, 64, 68])),
            ear("h_05", .hard, "D Maj", "Major", chMaj, arpAndChord([62, 66, 69])),
            ear("h_06", .hard, "D Min", "Minor", chMin, arpAndChord([62, 65, 69])),
            ear("h_07", .hard, "F# Dim", "Dim", chDim, arpAndChord([66, 69, 72])),
            ear("h_08", .hard, "F Aug", "Aug", chAug, arpAndChord([65, 69, 73])),
            ear("h_09", .hard, "G Maj", "Major", chMaj, arpAndChord([67, 71, 74])),
            ear("h_10", .hard, "A Min", "Minor", chMin, arpAndChord([69, 72, 76])),
            ear("h_11", .hard, "B Dim", "Dim", chDim, arpAndChord([59, 62, 65])),
            ear("h_12", .hard, "G Aug", "Aug", chAug, arpAndChord([67, 71, 75])),
            ear("h_13", .hard, "E Maj", "Major", chMaj, arpAndChord([64, 68, 71])),
            ear("h_14", .hard, "E Min", "Minor", chMin, arpAndChord([64, 67, 71])),
            ear("h_15", .hard, "E Dim", "Dim", chDim, arpAndChord([64, 67, 70])),
            ear("h_16", .hard, "D Aug", "Aug", chAug, arpAndChord([62, 66, 70])),

            // Ultimate (16: simultaneous 7th & suspended chords)
            ear("u_01", .ultimate, "Cmaj7", "Maj7", chMaj7, harmonic([60, 64, 67, 71])),
            ear("u_02", .ultimate, "Cm7", "m7", chMin7, harmonic([60, 63, 67, 70])),
            ear("u_03", .ultimate, "C7", "Dom7", chDom7, harmonic([60, 64, 67, 70])),
            ear("u_04", .ultimate, "Cdim7", "Dim7", chDim7, harmonic([60, 63, 66, 69])),
            ear("u_05", .ultimate, "Csus2", "Sus2", chSus2, harmonic([60, 62, 67])),
            ear("u_06", .ultimate, "Csus4", "Sus4", chSus4, harmonic([60, 65, 67])),
            ear("u_07", .ultimate, "Fmaj7", "Maj7", chMaj7, harmonic([65, 69, 72, 76])),
            ear("u_08", .ultimate, "Dm7", "m7", chMin7, harmonic([62, 65, 69, 72])),
            ear("u_09", .ultimate, "G7", "Dom7", chDom7, harmonic([67, 71, 74, 77])),
            ear("u_10", .ultimate, "Bdim7", "Dim7", chDim7, harmonic([59, 62, 65, 68])),
            ear("u_11", .ultimate, "Dsus2", "Sus2", chSus2, harmonic([62, 64, 69])),
            ear("u_12", .ultimate, "Gsus4", "Sus4", chSus4, harmonic([67, 72, 74])),
            ear("u_13", .ultimate, "Gmaj7", "Maj7", chMaj7, harmonic([67, 71, 74, 78])),
            ear("u_14", .ultimate, "Am7", "m7", chMin7, harmonic([69, 72, 76, 79])),
            ear("u_15", .ultimate, "D7", "Dom7", chDom7, harmonic([62, 66, 69, 72])),
            ear("u_16", .ultimate, "Edim7", "Dim7", chDim7, harmonic([64, 67, 70, 73])),

            // Godlike (16: scales, church modes & exotic scales)
            ear("g_01", .godlike, "C Major", "Major", scMaj, melodic([60, 62, 64, 65, 67, 69, 71, 72], step: 0.25, dur: 0.24)),
            ear("g_02", .godlike, "A NatMin", "NatMin", scMin, melodic([69, 71, 72, 74, 76, 77, 79, 81], step: 0.25, dur: 0.24)),
            ear("g_03", .godlike, "A HarmMin", "HarmMin", scHarm, melodic([69, 71, 72, 74, 76, 77, 80, 81], step: 0.25, dur: 0.24)),
            ear("g_04", .godlike, "D Dorian", "Dorian", scDor, melodic([62, 64, 65, 67, 69, 71, 72, 74], step: 0.25, dur: 0.24)),
            ear("g_05", .godlike, "E Phrygian", "Phrygian", scPhr, melodic([64, 65, 67, 69, 71, 72, 74, 76], step: 0.25, dur: 0.24)),
            ear("g_06", .godlike, "F Lydian", "Lydian", scLyd, melodic([65, 67, 69, 71, 72, 74, 76, 77], step: 0.25, dur: 0.24)),
            ear("g_07", .godlike, "G Mixolyd.", "Mixolyd.", scMix, melodic([67, 69, 71, 72, 74, 76, 77, 79], step: 0.25, dur: 0.24)),
            ear("g_08", .godlike, "C Pent", "Pentatonic", scPent, melodic([60, 62, 64, 67, 69, 72], step: 0.28, dur: 0.26)),
            ear("g_09", .godlike, "C Blues", "Blues", scBlues, melodic([60, 63, 65, 66, 67, 70, 72], step: 0.26, dur: 0.24)),
            ear("g_10", .godlike, "C Whole", "WholeTone", scWhole, melodic([60, 62, 64, 66, 68, 70, 72], step: 0.26, dur: 0.24)),
            ear("g_11", .godlike, "C Dorian", "Dorian", scDor, melodic([60, 62, 63, 65, 67, 69, 70, 72], step: 0.25, dur: 0.24)),
            ear("g_12", .godlike, "C Phrygian", "Phrygian", scPhr, melodic([60, 61, 63, 65, 67, 68, 70, 72], step: 0.25, dur: 0.24)),
            ear("g_13", .godlike, "C Lydian", "Lydian", scLyd, melodic([60, 62, 64, 66, 67, 69, 71, 72], step: 0.25, dur: 0.24)),
            ear("g_14", .godlike, "C Mixolyd.", "Mixolyd.", scMix, melodic([60, 62, 64, 65, 67, 69, 70, 72], step: 0.25, dur: 0.24)),
            ear("g_15", .godlike, "C HarmMin", "HarmMin", scHarm, melodic([60, 62, 63, 65, 67, 68, 71, 72], step: 0.25, dur: 0.24)),
            ear("g_16", .godlike, "G Blues", "Blues", scBlues, melodic([67, 70, 72, 73, 74, 77, 79], step: 0.26, dur: 0.24))
        ]
    }()

    // MARK: - 44. Audio Morse Code (96 Items: 16 per Level)

    var allAudioMorseItems: [AudioMorseItem] {
        Self.audioMorseStorage
    }

    func audioMorsePool(for level: GameLevel) -> [AudioMorseItem] {
        Self.audioMorseStorage.filter { $0.level == level }
    }

    func generateAudioMorse(level: GameLevel, maxTime: Double) -> Question {
        let pool = audioMorsePool(for: level)
        let item = pool.randomElement() ?? Self.audioMorseStorage[0]
        return makeAudioMorseQuestion(from: item, maxTime: maxTime)
    }

    func makeAudioMorseQuestion(from item: AudioMorseItem, maxTime: Double) -> Question {
        let levelPeers = audioMorsePool(for: item.level).filter { $0.decoded != item.decoded }.shuffled()
        let fallbackPeers = Self.audioMorseStorage.filter { $0.decoded != item.decoded }.shuffled()

        var options: [String] = [item.decoded]
        for candidate in levelPeers + fallbackPeers {
            if options.count >= 4 { break }
            if !options.contains(candidate.decoded) {
                options.append(candidate.decoded)
            }
        }
        options.shuffle()
        let correctIdx = options.firstIndex(of: item.decoded) ?? 0

        return Question(
            itemKey: item.key,
            text: NSLocalizedString("prompt_audio_morse", comment: "Decode the Morse transmission"),
            subtext: nil,
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime * 1.25,
            promptImageCaption: audioLTR(item.morseCode),
            audioPrompt: .morse(code: item.morseCode, unitDuration: item.unitDuration, frequency: 700.0)
        )
    }

    private static let morseLookup: [Character: String] = [
        "A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".", "F": "..-.",
        "G": "--.", "H": "....", "I": "..", "J": ".---", "K": "-.-", "L": ".-..",
        "M": "--", "N": "-.", "O": "---", "P": ".--.", "Q": "--.-", "R": ".-.",
        "S": "...", "T": "-", "U": "..-", "V": "...-", "W": ".--", "X": "-..-",
        "Y": "-.--", "Z": "--..",
        "0": "-----", "1": ".----", "2": "..---", "3": "...--", "4": "....-",
        "5": ".....", "6": "-....", "7": "--...", "8": "---..", "9": "----."
    ]

    private static func morse(_ id: String, _ decoded: String, _ level: GameLevel, unit: Double) -> AudioMorseItem {
        let code = decoded.uppercased().compactMap { morseLookup[$0] }.joined(separator: " ")
        return AudioMorseItem(key: "morse_\(id)", decoded: decoded, morseCode: code, unitDuration: unit, level: level)
    }

    static let audioMorseStorage: [AudioMorseItem] = [
        // Beginner (16 common 1-3 element letters, slow)
        morse("b_E", "E", .beginner, unit: 0.14),
        morse("b_T", "T", .beginner, unit: 0.14),
        morse("b_A", "A", .beginner, unit: 0.14),
        morse("b_I", "I", .beginner, unit: 0.14),
        morse("b_N", "N", .beginner, unit: 0.14),
        morse("b_M", "M", .beginner, unit: 0.14),
        morse("b_S", "S", .beginner, unit: 0.14),
        morse("b_O", "O", .beginner, unit: 0.14),
        morse("b_R", "R", .beginner, unit: 0.14),
        morse("b_K", "K", .beginner, unit: 0.14),
        morse("b_D", "D", .beginner, unit: 0.14),
        morse("b_U", "U", .beginner, unit: 0.14),
        morse("b_G", "G", .beginner, unit: 0.14),
        morse("b_W", "W", .beginner, unit: 0.14),
        morse("b_H", "H", .beginner, unit: 0.14),
        morse("b_L", "L", .beginner, unit: 0.14),

        // Easy (16 remaining letters + digits 0, 1, 2, 3, 5, 9)
        morse("e_B", "B", .easy, unit: 0.125),
        morse("e_C", "C", .easy, unit: 0.125),
        morse("e_F", "F", .easy, unit: 0.125),
        morse("e_J", "J", .easy, unit: 0.125),
        morse("e_P", "P", .easy, unit: 0.125),
        morse("e_Q", "Q", .easy, unit: 0.125),
        morse("e_V", "V", .easy, unit: 0.125),
        morse("e_X", "X", .easy, unit: 0.125),
        morse("e_Y", "Y", .easy, unit: 0.125),
        morse("e_Z", "Z", .easy, unit: 0.125),
        morse("e_0", "0", .easy, unit: 0.125),
        morse("e_1", "1", .easy, unit: 0.125),
        morse("e_2", "2", .easy, unit: 0.125),
        morse("e_3", "3", .easy, unit: 0.125),
        morse("e_5", "5", .easy, unit: 0.125),
        morse("e_9", "9", .easy, unit: 0.125),

        // Medium (16 digits 4,6,7,8 + 2-char codes)
        morse("m_4", "4", .medium, unit: 0.115),
        morse("m_6", "6", .medium, unit: 0.115),
        morse("m_7", "7", .medium, unit: 0.115),
        morse("m_8", "8", .medium, unit: 0.115),
        morse("m_OK", "OK", .medium, unit: 0.115),
        morse("m_HI", "HI", .medium, unit: 0.115),
        morse("m_GO", "GO", .medium, unit: 0.115),
        morse("m_NO", "NO", .medium, unit: 0.115),
        morse("m_UP", "UP", .medium, unit: 0.115),
        morse("m_IN", "IN", .medium, unit: 0.115),
        morse("m_ON", "ON", .medium, unit: 0.115),
        morse("m_CQ", "CQ", .medium, unit: 0.115),
        morse("m_BY", "BY", .medium, unit: 0.115),
        morse("m_TO", "TO", .medium, unit: 0.115),
        morse("m_WE", "WE", .medium, unit: 0.115),
        morse("m_AM", "AM", .medium, unit: 0.115),

        // Hard (16 3-letter words/prosigns)
        morse("h_SOS", "SOS", .hard, unit: 0.105),
        morse("h_SUN", "SUN", .hard, unit: 0.105),
        morse("h_SKY", "SKY", .hard, unit: 0.105),
        morse("h_CAT", "CAT", .hard, unit: 0.105),
        morse("h_DOG", "DOG", .hard, unit: 0.105),
        morse("h_FOX", "FOX", .hard, unit: 0.105),
        morse("h_DAY", "DAY", .hard, unit: 0.105),
        morse("h_RUN", "RUN", .hard, unit: 0.105),
        morse("h_SEA", "SEA", .hard, unit: 0.105),
        morse("h_AIR", "AIR", .hard, unit: 0.105),
        morse("h_MAP", "MAP", .hard, unit: 0.105),
        morse("h_KEY", "KEY", .hard, unit: 0.105),
        morse("h_ART", "ART", .hard, unit: 0.105),
        morse("h_BOX", "BOX", .hard, unit: 0.105),
        morse("h_QTH", "QTH", .hard, unit: 0.105),
        morse("h_WAY", "WAY", .hard, unit: 0.105),

        // Ultimate (16 4-letter words)
        morse("u_STAR", "STAR", .ultimate, unit: 0.09),
        morse("u_MOON", "MOON", .ultimate, unit: 0.09),
        morse("u_WAVE", "WAVE", .ultimate, unit: 0.09),
        morse("u_CODE", "CODE", .ultimate, unit: 0.09),
        morse("u_FAST", "FAST", .ultimate, unit: 0.09),
        morse("u_PLAY", "PLAY", .ultimate, unit: 0.09),
        morse("u_BLUE", "BLUE", .ultimate, unit: 0.09),
        morse("u_WIND", "WIND", .ultimate, unit: 0.09),
        morse("u_FIRE", "FIRE", .ultimate, unit: 0.09),
        morse("u_TIME", "TIME", .ultimate, unit: 0.09),
        morse("u_GOLD", "GOLD", .ultimate, unit: 0.09),
        morse("u_SHIP", "SHIP", .ultimate, unit: 0.09),
        morse("u_BEAM", "BEAM", .ultimate, unit: 0.09),
        morse("u_HOME", "HOME", .ultimate, unit: 0.09),
        morse("u_LIFE", "LIFE", .ultimate, unit: 0.09),
        morse("u_SONG", "SONG", .ultimate, unit: 0.09),

        // Godlike (16 fast 4-5 char words & alphanumeric codes)
        morse("g_MORSE", "MORSE", .godlike, unit: 0.075),
        morse("g_RADIO", "RADIO", .godlike, unit: 0.075),
        morse("g_MUSIC", "MUSIC", .godlike, unit: 0.075),
        morse("g_AUDIO", "AUDIO", .godlike, unit: 0.075),
        morse("g_SPACE", "SPACE", .godlike, unit: 0.075),
        morse("g_LIGHT", "LIGHT", .godlike, unit: 0.075),
        morse("g_FLASH", "FLASH", .godlike, unit: 0.075),
        morse("g_ALPHA", "ALPHA", .godlike, unit: 0.075),
        morse("g_BRAVO", "BRAVO", .godlike, unit: 0.075),
        morse("g_DELTA", "DELTA", .godlike, unit: 0.075),
        morse("g_ECHO", "ECHO", .godlike, unit: 0.075),
        morse("g_ZULU", "ZULU", .godlike, unit: 0.075),
        morse("g_KILO", "KILO", .godlike, unit: 0.075),
        morse("g_CQ73", "CQ73", .godlike, unit: 0.075),
        morse("g_A1B2", "A1B2", .godlike, unit: 0.075),
        morse("g_QSL", "QSL", .godlike, unit: 0.075)
    ]

    // MARK: - 45. Spoken Mental Math (AVSpeechSynthesizer Procedural Audio)

    func generateSpokenMath(level: GameLevel, maxTime: Double) -> Question {
        let lang = currentPreferredLanguageCode()
        let bcp47: String
        let plusWord: String
        let minusWord: String
        let timesWord: String
        let divWord: String

        switch lang {
        case "pl":
            bcp47 = "pl-PL"
            plusWord = "plus"
            minusWord = "minus"
            timesWord = "razy"
            divWord = "podzielić przez"
        case "de":
            bcp47 = "de-DE"
            plusWord = "plus"
            minusWord = "minus"
            timesWord = "mal"
            divWord = "geteilt durch"
        case "es":
            bcp47 = "es-ES"
            plusWord = "más"
            minusWord = "menos"
            timesWord = "por"
            divWord = "dividido entre"
        case "fr":
            bcp47 = "fr-FR"
            plusWord = "plus"
            minusWord = "moins"
            timesWord = "fois"
            divWord = "divisé par"
        case "he":
            bcp47 = "he-IL"
            plusWord = "ועוד"
            minusWord = "פחות"
            timesWord = "כפול"
            divWord = "חלקי"
        default:
            bcp47 = "en-US"
            plusWord = "plus"
            minusWord = "minus"
            timesWord = "times"
            divWord = "divided by"
        }

        let spokenText: String
        let displayEq: String
        let answer: Int
        let speechRate: Float

        switch level {
        case .beginner:
            speechRate = 0.46
            if Bool.random() {
                let a = Int.random(in: 3...25)
                let b = Int.random(in: 3...25)
                answer = a + b
                spokenText = "\(a) \(plusWord) \(b)"
                displayEq = "\(a) + \(b)"
            } else {
                let b = Int.random(in: 2...18)
                let ans = Int.random(in: 3...25)
                let a = b + ans
                answer = ans
                spokenText = "\(a) \(minusWord) \(b)"
                displayEq = "\(a) - \(b)"
            }
        case .easy:
            speechRate = 0.47
            if Bool.random() {
                let a = Int.random(in: 3...12)
                let b = Int.random(in: 3...12)
                answer = a * b
                spokenText = "\(a) \(timesWord) \(b)"
                displayEq = "\(a) × \(b)"
            } else {
                let a = Int.random(in: 18...65)
                let b = Int.random(in: 12...45)
                answer = a + b
                spokenText = "\(a) \(plusWord) \(b)"
                displayEq = "\(a) + \(b)"
            }
        case .medium:
            speechRate = 0.49
            let mode = Int.random(in: 0..<3)
            if mode == 0 {
                let a = Int.random(in: 4...12)
                let b = Int.random(in: 3...9)
                let c = Int.random(in: 2...15)
                answer = a * b + c
                spokenText = "\(a) \(timesWord) \(b) \(plusWord) \(c)"
                displayEq = "\(a) × \(b) + \(c)"
            } else if mode == 1 {
                let b = Int.random(in: 3...12)
                let ans = Int.random(in: 5...18)
                let a = b * ans
                answer = ans
                spokenText = "\(a) \(divWord) \(b)"
                displayEq = "\(a) ÷ \(b)"
            } else {
                let a = Int.random(in: 12...24)
                let b = Int.random(in: 4...9)
                answer = a * b
                spokenText = "\(a) \(timesWord) \(b)"
                displayEq = "\(a) × \(b)"
            }
        case .hard:
            speechRate = 0.50
            if Bool.random() {
                let a = Int.random(in: 6...15)
                let b = Int.random(in: 5...12)
                let c = Int.random(in: 3...20)
                answer = a * b - c
                spokenText = "\(a) \(timesWord) \(b) \(minusWord) \(c)"
                displayEq = "\(a) × \(b) - \(c)"
            } else {
                let a = Int.random(in: 14...29)
                let b = Int.random(in: 6...14)
                answer = a * b
                spokenText = "\(a) \(timesWord) \(b)"
                displayEq = "\(a) × \(b)"
            }
        case .ultimate:
            speechRate = 0.52
            if Bool.random() {
                let a = Int.random(in: 12...25)
                let b = Int.random(in: 7...16)
                let c = Int.random(in: 5...35)
                answer = a * b + c
                spokenText = "\(a) \(timesWord) \(b) \(plusWord) \(c)"
                displayEq = "\(a) × \(b) + \(c)"
            } else {
                let b = Int.random(in: 7...18)
                let ans = Int.random(in: 12...35)
                let a = b * ans
                answer = ans
                spokenText = "\(a) \(divWord) \(b)"
                displayEq = "\(a) ÷ \(b)"
            }
        case .godlike:
            speechRate = 0.54
            if Bool.random() {
                let a = Int.random(in: 16...34)
                let b = Int.random(in: 12...24)
                let c = Int.random(in: 8...45)
                answer = a * b - c
                spokenText = "\(a) \(timesWord) \(b) \(minusWord) \(c)"
                displayEq = "\(a) × \(b) - \(c)"
            } else {
                let a = Int.random(in: 22...55)
                let b = Int.random(in: 14...32)
                let c = Int.random(in: 11...49)
                answer = a * b + c
                spokenText = "\(a) \(timesWord) \(b) \(plusWord) \(c)"
                displayEq = "\(a) × \(b) + \(c)"
            }
        }

        let distractors = generateNumericDistractors(for: answer, count: 3, positiveOnly: true)
        var options = ([answer] + distractors).map { String($0) }
        options.shuffle()
        let correctIdx = options.firstIndex(of: String(answer)) ?? 0

        return Question(
            text: NSLocalizedString("prompt_spoken_math", comment: "Listen and solve"),
            subtext: nil,
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime * 1.25,
            promptImageCaption: audioLTR("\(displayEq) = \(answer)"),
            audioPrompt: .speech(text: spokenText, languageCode: bcp47, rate: speechRate)
        )
    }

    private func generateNumericDistractors(for target: Int, count: Int, positiveOnly: Bool) -> [Int] {
        var result: [Int] = []
        let candidateOffsets = [-10, 10, -2, 2, -4, 4, -1, 1, -6, 6, -8, 8, 12, -12, 20, -20]
        for offset in candidateOffsets.shuffled() {
            if result.count >= count { break }
            let val = target + offset
            if val != target && (!positiveOnly || val > 0) && !result.contains(val) {
                result.append(val)
            }
        }
        var fallbackOffset = 3
        while result.count < count {
            let val = target + fallbackOffset
            if val != target && !result.contains(val) {
                result.append(val)
            }
            fallbackOffset += 1
        }
        return result
    }
}
