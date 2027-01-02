import Foundation

// MARK: - Track B Phase 2 (Variable Option Counts & Visual Option Tiles: Reverse Flags, True/False Blitz, Color Matching)

struct ColorChallengeItem {
    let key: String
    let hex: String
    let promptByLanguage: [String: String]
    let shortNames: [String: String]
    let level: GameLevel
}

extension QuestionGenerator {

    fileprivate func visualLTR(_ s: String) -> String {
        "\u{2066}\(s)\u{2069}"
    }

    // MARK: - 37. Reverse Flags (4 or 6 Flag Tiles)

    func reverseFlagRange(for level: GameLevel) -> Range<Int> {
        let totalCount = allCountries.count
        guard totalCount > 0 else { return 0..<0 }
        switch level {
        case .beginner: return 0..<min(25, totalCount)
        case .easy: return 0..<min(55, totalCount)
        case .medium: return min(25, totalCount - 1)..<min(80, totalCount)
        case .hard: return min(50, totalCount - 1)..<min(120, totalCount)
        case .ultimate: return min(80, totalCount - 1)..<min(160, totalCount)
        case .godlike: return min(100, totalCount - 1)..<totalCount
        }
    }

    func generateReverseFlags(level: GameLevel, maxTime: Double) -> Question {
        let range = reverseFlagRange(for: level)
        let idx = range.isEmpty ? 0 : Int.random(in: range)
        let targetCountry = allCountries[idx]
        return makeReverseFlagQuestion(targetCountry: targetCountry, level: level, maxTime: maxTime)
    }

    func generateReverseFlagsQuestions(level: GameLevel, playerID: String, count: Int, maxTime: Double) -> [Question] {
        let totalCount = allCountries.count
        guard totalCount > 0 else { return [] }

        let availableIndices = Array(reverseFlagRange(for: level))
        var priority1: [Int] = []
        var priority2: [Int] = []

        for idx in availableIndices {
            let country = allCountries[idx]
            let key = "country_\(country)"
            if ItemProgressTracker.shared.getStatus(for: key, playerID: playerID) == .correct {
                priority2.append(idx)
            } else {
                priority1.append(idx)
            }
        }

        priority1.shuffle()
        priority2.shuffle()

        var selectedIndices: [Int] = []
        selectedIndices.append(contentsOf: priority1.prefix(count))
        if selectedIndices.count < count {
            selectedIndices.append(contentsOf: priority2.prefix(count - selectedIndices.count))
        }
        if selectedIndices.count < count {
            let remaining = availableIndices.filter { !selectedIndices.contains($0) }.shuffled()
            selectedIndices.append(contentsOf: remaining.prefix(count - selectedIndices.count))
        }
        selectedIndices.shuffle()

        return selectedIndices.map { idx in
            makeReverseFlagQuestion(targetCountry: allCountries[idx], level: level, maxTime: maxTime)
        }
    }

    func makeReverseFlagQuestion(targetCountry: String, level: GameLevel, maxTime: Double) -> Question {
        let desiredCount = (level == .ultimate || level == .godlike) ? 6 : 4
        let rawOptions = pickReverseFlagCountries(targetCountry: targetCountry, level: level, optionCount: desiredCount)
        let localizedTarget = localizedCountryName(for: targetCountry)
        let localizedOptions = rawOptions.map { localizedCountryName(for: $0) }
        let visuals: [OptionVisual] = rawOptions.map {
            .image(name: $0.replacingOccurrences(of: " ", with: "_"), isTemplate: false)
        }
        let correctIdx = rawOptions.firstIndex(of: targetCountry) ?? 0

        return Question(
            itemKey: "country_\(targetCountry)",
            text: localizedTarget,
            subtext: NSLocalizedString("prompt_reverse_flag", comment: "Tap the flag of this country"),
            options: localizedOptions,
            correctIndex: correctIdx,
            maxTime: maxTime,
            optionVisuals: visuals
        )
    }

    private func pickReverseFlagCountries(targetCountry: String, level: GameLevel, optionCount: Int) -> [String] {
        var pool = Array(reverseFlagRange(for: level)).map { allCountries[$0] }
        if pool.count < optionCount {
            pool = allCountries
        }
        let distractors = Array(pool.filter { $0 != targetCountry }.shuffled().prefix(max(0, optionCount - 1)))
        var options = [targetCountry] + distractors
        if options.count < optionCount {
            let extra = allCountries.filter { !options.contains($0) }.shuffled().prefix(optionCount - options.count)
            options.append(contentsOf: extra)
        }
        return options.shuffled()
    }

    // MARK: - 38. True / False Speed Blitz (2 Options)

    func generateTrueFalseBlitz(level: GameLevel, maxTime: Double) -> Question {
        let blitzTime = max(6.5, maxTime * 0.45)
        let isTrue = Bool.random()
        let statement = makeTrueFalseStatement(level: level, isTrue: isTrue)

        let trueLabel = NSLocalizedString("answer_true", comment: "True")
        let falseLabel = NSLocalizedString("answer_false", comment: "False")
        let options = [trueLabel, falseLabel]

        return Question(
            text: statement,
            subtext: NSLocalizedString("prompt_true_false", comment: "True or False?"),
            options: options,
            correctIndex: isTrue ? 0 : 1,
            maxTime: blitzTime
        )
    }

    private func makeTrueFalseStatement(level: GameLevel, isTrue: Bool) -> String {
        let bucket = Int.random(in: 0..<5)
        switch bucket {
        case 0:
            return makeTrueFalseArithmeticStatement(level: level, isTrue: isTrue)
        case 1:
            return makeTrueFalsePrimeOrPowerStatement(level: level, isTrue: isTrue)
        case 2:
            return makeTrueFalseGeographyStatement(level: level, isTrue: isTrue)
        case 3:
            return makeTrueFalseChemistryStatement(level: level, isTrue: isTrue)
        default:
            return makeTrueFalseEncodingOrUnitStatement(level: level, isTrue: isTrue)
        }
    }

    private func makeTrueFalseArithmeticStatement(level: GameLevel, isTrue: Bool) -> String {
        switch level {
        case .beginner:
            let a = Int.random(in: 2...19)
            let b = Int.random(in: 2...19)
            let sum = a + b
            let shown = isTrue ? sum : sum + [1, -1, 2, -2].filter { sum + $0 > 0 }.randomElement()!
            return visualLTR("\(a) + \(b) = \(shown)")
        case .easy:
            let a = Int.random(in: 3...12)
            let b = Int.random(in: 3...12)
            let prod = a * b
            let offset = [2, -2, 4, -4, a, -a].filter { prod + $0 > 0 }.randomElement()!
            return visualLTR("\(a) × \(b) = \(isTrue ? prod : prod + offset)")
        case .medium:
            let a = Int.random(in: 12...28)
            let b = Int.random(in: 4...12)
            let prod = a * b
            let offset = [4, -4, 6, -6, 10, -10].randomElement()!
            return visualLTR("\(a) × \(b) = \(isTrue ? prod : prod + offset)")
        case .hard:
            let a = Int.random(in: 14...35)
            let b = Int.random(in: 6...18)
            let c = Int.random(in: 5...30)
            let result = a * b - c
            let offset = [4, -4, 8, -8, 12].randomElement()!
            return visualLTR("\(a) × \(b) - \(c) = \(isTrue ? result : result + offset)")
        case .ultimate:
            let a = Int.random(in: 15...45)
            let b = Int.random(in: 11...25)
            let result = a * b
            let offset = [6, -6, 10, -10, 12, -12].randomElement()!
            return visualLTR("\(a) × \(b) = \(isTrue ? result : result + offset)")
        case .godlike:
            let a = Int.random(in: 23...67)
            let b = Int.random(in: 17...49)
            let result = a * b
            let offset = [4, -4, 8, -8, 10, -10].randomElement()!
            return visualLTR("\(a) × \(b) = \(isTrue ? result : result + offset)")
        }
    }

    private func makeTrueFalsePrimeOrPowerStatement(level: GameLevel, isTrue: Bool) -> String {
        let lang = currentPreferredLanguageCode()
        let primeWord: String = {
            switch lang {
            case "pl": return "Liczba pierwsza"
            case "de": return "Primzahl"
            case "es": return "Número primo"
            case "fr": return "Nombre premier"
            case "he": return "מספר ראשוני"
            default: return "Prime"
            }
        }()

        if Bool.random() {
            let truePrimes: [Int]
            let falseComposites: [Int]
            switch level {
            case .beginner:
                truePrimes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]
                falseComposites = [4, 6, 9, 12, 15, 18, 21, 25, 27, 28]
            case .easy:
                truePrimes = [31, 37, 41, 43, 47, 53, 59, 61, 67]
                falseComposites = [21, 27, 33, 39, 45, 49, 51, 57, 63]
            case .medium:
                truePrimes = [71, 73, 79, 83, 89, 97, 101, 103]
                falseComposites = [51, 57, 69, 77, 81, 87, 91, 93, 99]
            case .hard, .ultimate:
                truePrimes = [107, 109, 113, 127, 131, 137, 139, 149, 151, 157]
                falseComposites = [91, 105, 111, 117, 119, 121, 123, 133, 141, 143, 147]
            case .godlike:
                truePrimes = [163, 167, 173, 179, 181, 191, 193, 197, 199, 211]
                falseComposites = [143, 153, 161, 169, 171, 187, 189, 203, 209, 217, 221]
            }
            let num = isTrue ? truePrimes.randomElement()! : falseComposites.randomElement()!
            return "\(primeWord): \(visualLTR(String(num)))"
        } else {
            let base: Int
            switch level {
            case .beginner: base = Int.random(in: 2...10)
            case .easy: base = Int.random(in: 5...15)
            case .medium: base = Int.random(in: 11...20)
            case .hard: base = Int.random(in: 12...25)
            case .ultimate: base = Int.random(in: 15...30)
            case .godlike: base = Int.random(in: 18...35)
            }
            let sq = base * base
            if Bool.random() {
                let shown = isTrue ? base : base + [1, -1, 2].filter { base + $0 > 1 }.randomElement()!
                return visualLTR("√\(sq) = \(shown)")
            } else {
                let offset = [2, -2, 4, -4, 10].randomElement()!
                return visualLTR("\(base)² = \(isTrue ? sq : sq + offset)")
            }
        }
    }

    private func makeTrueFalseGeographyStatement(level: GameLevel, isTrue: Bool) -> String {
        let pool = capitalsPool(for: level)
        guard pool.count >= 2 else {
            return visualLTR("7 + 8 = \(isTrue ? 15 : 16)")
        }
        let targetCountry = pool.randomElement()!
        let decoyCountry = pool.filter { $0 != targetCountry }.randomElement() ?? targetCountry
        let countryName = localizedCountryName(for: targetCountry)
        let cityName = isTrue ? localizedCityName(for: capitalCity(for: targetCountry)) : localizedCityName(for: capitalCity(for: decoyCountry))
        return "\(countryName) → \(cityName)"
    }

    private func makeTrueFalseChemistryStatement(level: GameLevel, isTrue: Bool) -> String {
        let safeLimit = min(112, allElements.count)
        let poolSlice: Range<Int>
        switch level {
        case .beginner: poolSlice = 0..<min(20, safeLimit)
        case .easy: poolSlice = 0..<min(36, safeLimit)
        case .medium: poolSlice = 10..<min(54, safeLimit)
        case .hard: poolSlice = 20..<min(80, safeLimit)
        case .ultimate: poolSlice = 30..<min(100, safeLimit)
        case .godlike: poolSlice = 40..<safeLimit
        }
        let idx = Int.random(in: poolSlice)
        let element = allElements[idx]
        var otherIdx = Int.random(in: poolSlice)
        if otherIdx == idx {
            otherIdx = (idx + 1) % safeLimit
        }
        let displayedName = isTrue ? localizedElementName(for: element.name) : localizedElementName(for: allElements[otherIdx].name)
        return "\(visualLTR(element.symbol)) — \(displayedName)"
    }

    private func makeTrueFalseEncodingOrUnitStatement(level: GameLevel, isTrue: Bool) -> String {
        let pairs: [(lhs: String, rhsTrue: String, rhsFalse: String)]
        switch level {
        case .beginner:
            pairs = [
                ("1 km", "1000 m", "100 m"),
                ("1 kg", "1000 g", "100 g"),
                ("1 h", "60 min", "100 min"),
                ("1 min", "60 s", "90 s"),
                ("V", "5", "4"),
                ("X", "10", "12"),
                ("IX", "9", "11"),
                ("100 cm", "1 m", "10 m")
            ]
        case .easy:
            pairs = [
                ("XII", "12", "13"),
                ("XL", "40", "60"),
                ("XC", "90", "110"),
                ("1 L", "1000 mL", "100 mL"),
                ("1010₂", "10", "12"),
                ("1111₂", "15", "16"),
                ("2⁴", "16", "8"),
                ("1 t", "1000 kg", "500 kg")
            ]
        case .medium:
            pairs = [
                ("CD", "400", "600"),
                ("CM", "900", "1100"),
                ("11001₂", "25", "27"),
                ("0x1F", "31", "33"),
                ("0°C", "32°F", "0°F"),
                ("100°C", "212°F", "180°F"),
                ("2⁶", "64", "32"),
                ("1 GB", "1000 MB", "100 MB")
            ]
        case .hard:
            pairs = [
                ("0x2A", "42", "44"),
                ("0xFF", "255", "256"),
                ("MCM", "1900", "2100"),
                ("2⁸", "256", "512"),
                ("10110₂", "22", "24"),
                ("1 m²", "10000 cm²", "1000 cm²"),
                ("180°", "π rad", "2π rad"),
                ("1 N", "1 kg·m/s²", "1 kg·m/s")
            ]
        case .ultimate:
            pairs = [
                ("2¹⁰", "1024", "1000"),
                ("0x7B", "123", "125"),
                ("0xA4", "164", "160"),
                ("MMXXIV", "2024", "2026"),
                ("111111₂", "63", "64"),
                ("273.15 K", "0°C", "100°C"),
                ("3⁶⁰ / 3⁵⁸", "9", "27"),
                ("log₂(64)", "6", "8")
            ]
        case .godlike:
            pairs = [
                ("0xC8", "200", "208"),
                ("0x100", "256", "100"),
                ("110101₂", "53", "55"),
                ("2¹²", "4096", "4092"),
                ("log₁₀(10000)", "4", "5"),
                ("5!", "120", "60"),
                ("6!", "720", "620"),
                ("d = 10 ⇒ C", "10π", "20π")
            ]
        }
        let item = pairs.randomElement()!
        return visualLTR("\(item.lhs) = \(isTrue ? item.rhsTrue : item.rhsFalse)")
    }

    // MARK: - 39. Color & Palette Matching (96 Items: 16 per Level; 4 or 6 Swatch Tiles)

    var allColorMatchingItems: [ColorChallengeItem] {
        Self.colorMatchingStorage
    }

    func colorMatchingPool(for level: GameLevel) -> [ColorChallengeItem] {
        Self.colorMatchingStorage.filter { $0.level == level }
    }

    func generateColorMatching(level: GameLevel, maxTime: Double) -> Question {
        let pool = colorMatchingPool(for: level)
        let target = pool.randomElement() ?? Self.colorMatchingStorage[0]
        return makeColorMatchingQuestion(from: target, level: level, maxTime: maxTime)
    }

    func localizedColorShortName(for item: ColorChallengeItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.shortNames[lang] ?? item.shortNames["en"] ?? item.hex
    }

    func localizedColorPrompt(for item: ColorChallengeItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.promptByLanguage[lang] ?? item.promptByLanguage["en"] ?? item.hex
    }

    func makeColorMatchingQuestion(from target: ColorChallengeItem, level: GameLevel, maxTime: Double) -> Question {
        let desiredCount = (level == .ultimate || level == .godlike) ? 6 : 4
        let levelPeers = colorMatchingPool(for: level).filter { $0.hex.caseInsensitiveCompare(target.hex) != .orderedSame }
        let fallbackPeers = Self.colorMatchingStorage.filter { $0.hex.caseInsensitiveCompare(target.hex) != .orderedSame }

        var chosenDistractors: [ColorChallengeItem] = []
        var usedHexes: Set<String> = [target.hex.uppercased()]

        for candidate in levelPeers.shuffled() + fallbackPeers.shuffled() {
            if chosenDistractors.count >= desiredCount - 1 { break }
            let upperHex = candidate.hex.uppercased()
            if !usedHexes.contains(upperHex) {
                usedHexes.insert(upperHex)
                chosenDistractors.append(candidate)
            }
        }

        var combined = [target] + chosenDistractors
        combined.shuffle()

        let options = combined.map { "\(visualLTR($0.hex)) · \(localizedColorShortName(for: $0))" }
        let visuals: [OptionVisual] = combined.map { .colorSwatch(hex: $0.hex, label: nil) }
        let correctIdx = combined.firstIndex(where: { $0.key == target.key }) ?? 0

        let subtextKey: String
        switch level {
        case .beginner, .easy:
            subtextKey = "prompt_color_name"
        case .medium, .hard:
            subtextKey = "prompt_color_mix_rgb"
        case .ultimate, .godlike:
            subtextKey = "prompt_color_hex"
        }

        return Question(
            itemKey: target.key,
            text: localizedColorPrompt(for: target),
            subtext: NSLocalizedString(subtextKey, comment: "Tap the matching color swatch"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            optionVisuals: visuals
        )
    }

    private static func clr(
        _ id: String,
        _ hex: String,
        _ level: GameLevel,
        _ en: String,
        _ pl: String,
        _ de: String,
        _ es: String,
        _ fr: String,
        _ he: String,
        promptEN: String? = nil,
        promptPL: String? = nil,
        promptDE: String? = nil,
        promptES: String? = nil,
        promptFR: String? = nil,
        promptHE: String? = nil
    ) -> ColorChallengeItem {
        let names = ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
        let prompts: [String: String] = [
            "en": promptEN ?? en,
            "pl": promptPL ?? pl,
            "de": promptDE ?? de,
            "es": promptES ?? es,
            "fr": promptFR ?? fr,
            "he": promptHE ?? he
        ]
        return ColorChallengeItem(
            key: "color_\(id)",
            hex: hex,
            promptByLanguage: prompts,
            shortNames: names,
            level: level
        )
    }

    private static func clrCode(_ id: String, _ hex: String, _ level: GameLevel, _ codePrompt: String, _ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> ColorChallengeItem {
        let iso = "\u{2066}\(codePrompt)\u{2069}"
        return clr(
            id, hex, level, en, pl, de, es, fr, he,
            promptEN: iso, promptPL: iso, promptDE: iso, promptES: iso, promptFR: iso, promptHE: iso
        )
    }

    static let colorMatchingStorage: [ColorChallengeItem] = {
        [
            // Beginner (16 classic colors)
            clr("b_red", "#EF233C", .beginner, "Red", "Czerwony", "Rot", "Rojo", "Rouge", "אדום"),
            clr("b_blue", "#1D4ED8", .beginner, "Blue", "Niebieski", "Blau", "Azul", "Bleu", "כחול"),
            clr("b_green", "#16A34A", .beginner, "Green", "Zielony", "Grün", "Verde", "Vert", "ירוק"),
            clr("b_yellow", "#FACC15", .beginner, "Yellow", "Żółty", "Gelb", "Amarillo", "Jaune", "צהוב"),
            clr("b_orange", "#F97316", .beginner, "Orange", "Pomarańczowy", "Orange", "Naranja", "Orange", "כתום"),
            clr("b_purple", "#7E22CE", .beginner, "Purple", "Fioletowy", "Lila", "Morado", "Violet", "סגול"),
            clr("b_pink", "#EC4899", .beginner, "Pink", "Różowy", "Rosa", "Rosa", "Rose", "ורוד"),
            clr("b_brown", "#78350F", .beginner, "Brown", "Brązowy", "Braun", "Marrón", "Marron", "חום"),
            clr("b_black", "#111827", .beginner, "Black", "Czarny", "Schwarz", "Negro", "Noir", "שחור"),
            clr("b_white", "#F8FAFC", .beginner, "White", "Biały", "Weiß", "Blanco", "Blanc", "לבן"),
            clr("b_gray", "#6B7280", .beginner, "Gray", "Szary", "Grau", "Gris", "Gris", "אפור"),
            clr("b_cyan", "#06B6D4", .beginner, "Cyan", "Cyjan", "Cyan", "Cian", "Cyan", "ציאן"),
            clr("b_magenta", "#D946EF", .beginner, "Magenta", "Magenta", "Magenta", "Magenta", "Magenta", "מג׳נטה"),
            clr("b_gold", "#D97706", .beginner, "Gold", "Złoty", "Gold", "Dorado", "Or", "זהב"),
            clr("b_silver", "#CBD5E1", .beginner, "Silver", "Srebrny", "Silber", "Plateado", "Argent", "כסף"),
            clr("b_turquoise", "#14B8A6", .beginner, "Turquoise", "Turkusowy", "Türkis", "Turquesa", "Turquoise", "טורקיז"),

            // Easy (16 natural & rich named shades)
            clr("e_crimson", "#DC143C", .easy, "Crimson", "Karmazynowy", "Karmesinrot", "Carmesí", "Cramoisi", "ארגמן"),
            clr("e_navy", "#001F54", .easy, "Navy Blue", "Granatowy", "Marineblau", "Azul marino", "Bleu marine", "כחול כהה"),
            clr("e_emerald", "#10B981", .easy, "Emerald", "Szmaragdowy", "Smaragdgrün", "Esmeralda", "Émeraude", "אזמרגד"),
            clr("e_olive", "#65A30D", .easy, "Olive", "Oliwkowy", "Olivgrün", "Oliva", "Olive", "זית"),
            clr("e_maroon", "#7F1D1D", .easy, "Maroon", "Bordowy", "Weinrot", "Granate", "Bordeaux", "בורדו"),
            clr("e_coral", "#FF6B5B", .easy, "Coral", "Koralowy", "Koralle", "Coral", "Corail", "אלמוג"),
            clr("e_teal", "#0F766E", .easy, "Teal", "Morski", "Petrol", "Verde azulado", "Sarcelle", "טורקיז כהה"),
            clr("e_indigo", "#4338CA", .easy, "Indigo", "Indygo", "Indigo", "Índigo", "Indigo", "אינדיגו"),
            clr("e_lavender", "#C4B5FD", .easy, "Lavender", "Lawendowy", "Lavendel", "Lavanda", "Lavande", "לבנדר"),
            clr("e_mint", "#6EE7B7", .easy, "Mint", "Miętowy", "Minze", "Menta", "Menthe", "מנטה"),
            clr("e_peach", "#FDBA74", .easy, "Peach", "Brzoskwiniowy", "Pfirsich", "Melocotón", "Pêche", "אפרסק"),
            clr("e_beige", "#D6C5A9", .easy, "Beige", "Beżowy", "Beige", "Beige", "Beige", "בז׳"),
            clr("e_amber", "#F59E0B", .easy, "Amber", "Bursztynowy", "Bernstein", "Ámbar", "Ambre", "ענבר"),
            clr("e_plum", "#6B21A8", .easy, "Plum", "Śliwkowy", "Pflaume", "Ciruela", "Prune", "שזיף"),
            clr("e_sky", "#38BDF8", .easy, "Sky Blue", "Błękitny", "Himmelblau", "Celeste", "Bleu ciel", "תכלת"),
            clr("e_charcoal", "#334155", .easy, "Charcoal", "Grafitowy", "Anthrazit", "Carbón", "Anthracite", "פחם"),

            // Medium (16 pigment & RGB additive mixing)
            clr("m_ry_orange", "#FF7F00", .medium, "Orange", "Pomarańczowy", "Orange", "Naranja", "Orange", "כתום",
                promptEN: "Red + Yellow → ?", promptPL: "Czerwony + Żółty → ?", promptDE: "Rot + Gelb → ?", promptES: "Rojo + Amarillo → ?", promptFR: "Rouge + Jaune → ?", promptHE: "אדום + צהוב → ?"),
            clr("m_by_green", "#22C55E", .medium, "Green", "Zielony", "Grün", "Verde", "Vert", "ירוק",
                promptEN: "Blue + Yellow → ?", promptPL: "Niebieski + Żółty → ?", promptDE: "Blau + Gelb → ?", promptES: "Azul + Amarillo → ?", promptFR: "Bleu + Jaune → ?", promptHE: "כחול + צהוב → ?"),
            clr("m_rb_purple", "#8B5CF6", .medium, "Purple", "Fioletowy", "Violett", "Morado", "Violet", "סגול",
                promptEN: "Red + Blue → ?", promptPL: "Czerwony + Niebieski → ?", promptDE: "Rot + Blau → ?", promptES: "Rojo + Azul → ?", promptFR: "Rouge + Bleu → ?", promptHE: "אדום + כחול → ?"),
            clr("m_rw_pink", "#FB7185", .medium, "Pink", "Różowy", "Rosa", "Rosa", "Rose", "ורוד",
                promptEN: "Red + White → ?", promptPL: "Czerwony + Biały → ?", promptDE: "Rot + Weiß → ?", promptES: "Rojo + Blanco → ?", promptFR: "Rouge + Blanc → ?", promptHE: "אדום + לבן → ?"),
            clr("m_bw_gray", "#94A3B8", .medium, "Gray", "Szary", "Grau", "Gris", "Gris", "אפור",
                promptEN: "Black + White → ?", promptPL: "Czarny + Biały → ?", promptDE: "Schwarz + Weiß → ?", promptES: "Negro + Blanco → ?", promptFR: "Noir + Blanc → ?", promptHE: "שחור + לבן → ?"),
            clr("m_rgb_rg", "#FFFF00", .medium, "RGB Yellow", "RGB Żółty", "RGB Gelb", "RGB Amarillo", "RGB Jaune", "RGB צהוב",
                promptEN: "RGB(255, 255, 0)", promptPL: "RGB(255, 255, 0)", promptDE: "RGB(255, 255, 0)", promptES: "RGB(255, 255, 0)", promptFR: "RGB(255, 255, 0)", promptHE: "RGB(255, 255, 0)"),
            clr("m_rgb_gb", "#00FFFF", .medium, "RGB Cyan", "RGB Cyjan", "RGB Cyan", "RGB Cian", "RGB Cyan", "RGB ציאן",
                promptEN: "RGB(0, 255, 255)", promptPL: "RGB(0, 255, 255)", promptDE: "RGB(0, 255, 255)", promptES: "RGB(0, 255, 255)", promptFR: "RGB(0, 255, 255)", promptHE: "RGB(0, 255, 255)"),
            clr("m_rgb_rb", "#FF00FF", .medium, "RGB Magenta", "RGB Magenta", "RGB Magenta", "RGB Magenta", "RGB Magenta", "RGB מג׳נטה",
                promptEN: "RGB(255, 0, 255)", promptPL: "RGB(255, 0, 255)", promptDE: "RGB(255, 0, 255)", promptES: "RGB(255, 0, 255)", promptFR: "RGB(255, 0, 255)", promptHE: "RGB(255, 0, 255)"),
            clr("m_rgb_r", "#FF0000", .medium, "Pure Red", "Czysty czerwony", "Reines Rot", "Rojo puro", "Rouge pur", "אדום טהור",
                promptEN: "RGB(255, 0, 0)", promptPL: "RGB(255, 0, 0)", promptDE: "RGB(255, 0, 0)", promptES: "RGB(255, 0, 0)", promptFR: "RGB(255, 0, 0)", promptHE: "RGB(255, 0, 0)"),
            clr("m_rgb_g", "#00FF00", .medium, "Pure Green", "Czysty zielony", "Reines Grün", "Verde puro", "Vert pur", "ירוק טהור",
                promptEN: "RGB(0, 255, 0)", promptPL: "RGB(0, 255, 0)", promptDE: "RGB(0, 255, 0)", promptES: "RGB(0, 255, 0)", promptFR: "RGB(0, 255, 0)", promptHE: "RGB(0, 255, 0)"),
            clr("m_rgb_b", "#0000FF", .medium, "Pure Blue", "Czysty niebieski", "Reines Blau", "Azul puro", "Bleu pur", "כחול טהור",
                promptEN: "RGB(0, 0, 255)", promptPL: "RGB(0, 0, 255)", promptDE: "RGB(0, 0, 255)", promptES: "RGB(0, 0, 255)", promptFR: "RGB(0, 0, 255)", promptHE: "RGB(0, 0, 255)"),
            clr("m_yr_lime", "#A3E635", .medium, "Lime", "Limonkowy", "Limette", "Lima", "Citron vert", "ליים",
                promptEN: "Green + Yellow → ?", promptPL: "Zielony + Żółty → ?", promptDE: "Grün + Gelb → ?", promptES: "Verde + Amarillo → ?", promptFR: "Vert + Jaune → ?", promptHE: "ירוק + צהוב → ?"),
            clr("m_comp_red", "#06D6A0", .medium, "Green-Teal", "Morski zielony", "Türkisgrün", "Verde mar", "Vert d'eau", "ירוק-ים",
                promptEN: "White − Red → ?", promptPL: "Biały − Czerwony → ?", promptDE: "Weiß − Rot → ?", promptES: "Blanco − Rojo → ?", promptFR: "Blanc − Rouge → ?", promptHE: "לבן − אדום → ?"),
            clr("m_rgb_orange", "#FFA500", .medium, "RGB Orange", "RGB Pomarańcz.", "RGB Orange", "RGB Naranja", "RGB Orange", "RGB כתום",
                promptEN: "RGB(255, 165, 0)", promptPL: "RGB(255, 165, 0)", promptDE: "RGB(255, 165, 0)", promptES: "RGB(255, 165, 0)", promptFR: "RGB(255, 165, 0)", promptHE: "RGB(255, 165, 0)"),
            clr("m_rgb_midgray", "#808080", .medium, "50% Gray", "Szary 50%", "50% Grau", "Gris 50%", "Gris 50%", "אפור 50%",
                promptEN: "RGB(128, 128, 128)", promptPL: "RGB(128, 128, 128)", promptDE: "RGB(128, 128, 128)", promptES: "RGB(128, 128, 128)", promptFR: "RGB(128, 128, 128)", promptHE: "RGB(128, 128, 128)"),
            clr("m_dark_brown", "#5C3A21", .medium, "Chestnut", "Kasztanowy", "Kastanie", "Castaño", "Châtain", "ערמוני",
                promptEN: "Red + Green (Paint) → ?", promptPL: "Czerwony + Zielony (Farby) → ?", promptDE: "Rot + Grün (Farbe) → ?", promptES: "Rojo + Verde (Pintura) → ?", promptFR: "Rouge + Vert (Peinture) → ?", promptHE: "אדום + ירוק (צבע) → ?"),

            // Hard (16 nuanced RGB triplets & named pigments)
            clrCode("h_purple", "#800080", .hard, "RGB(128, 0, 128)", "Deep Purple", "Głęboki fiolet", "Dunkelviolett", "Púrpura", "Pourpre", "סגול עמוק"),
            clrCode("h_teal", "#008080", .hard, "RGB(0, 128, 128)", "Deep Teal", "Ciemnomorski", "Dunkelpetrol", "Verde cerceta", "Sarcelle foncé", "טורקיז כהה"),
            clrCode("h_olive", "#808000", .hard, "RGB(128, 128, 0)", "Classic Olive", "Oliwkowy", "Oliv", "Oliva", "Olive", "זית"),
            clrCode("h_maroon", "#800000", .hard, "RGB(128, 0, 0)", "Classic Maroon", "Kasztanowy ciemny", "Kastanienbraun", "Granate", "Bordeaux", "חום-אדום"),
            clrCode("h_forest", "#228B22", .hard, "RGB(34, 139, 34)", "Forest Green", "Zieleń leśna", "Waldgrün", "Verde bosque", "Vert forêt", "ירוק יער"),
            clrCode("h_royal", "#4169E1", .hard, "RGB(65, 105, 225)", "Royal Blue", "Królewski błękit", "Königsblau", "Azul real", "Bleu roi", "כחול מלכותי"),
            clrCode("h_tomato", "#FF6347", .hard, "RGB(255, 99, 71)", "Tomato", "Pomidorowy", "Tomatenrot", "Tomate", "Tomate", "עגבנייה"),
            clrCode("h_gold", "#FFD700", .hard, "RGB(255, 215, 0)", "Pure Gold", "Złoto", "Goldgelb", "Oro", "Or pur", "זהב טהור"),
            clrCode("h_violet", "#8A2BE2", .hard, "RGB(138, 43, 226)", "Blue Violet", "Niebieskofioletowy", "Blauviolett", "Azul violeta", "Bleu-violet", "סגול-כחול"),
            clrCode("h_salmon", "#FA8072", .hard, "RGB(250, 128, 114)", "Salmon", "Łososiowy", "Lachs", "Salmón", "Saumon", "סלמון"),
            clrCode("h_turq", "#40E0D0", .hard, "RGB(64, 224, 208)", "Bright Turquoise", "Jasnoturkusowy", "Helltürkis", "Turquesa claro", "Turquoise vif", "טורקיז בהיר"),
            clrCode("h_ochre", "#CC7722", .hard, "RGB(204, 119, 34)", "Ochre", "Ochra", "Ocker", "Ocre", "Ocre", "אוכרה"),
            clrCode("h_cobalt", "#0047AB", .hard, "RGB(0, 71, 171)", "Cobalt Blue", "Kobaltowy", "Kobaltblau", "Cobalto", "Bleu cobalt", "כחול קובלט"),
            clrCode("h_vermilion", "#E34234", .hard, "RGB(227, 66, 52)", "Vermilion", "Cynober", "Zinnoberrot", "Bermellón", "Vermillon", "שני"),
            clrCode("h_sienna", "#A0522D", .hard, "RGB(160, 82, 45)", "Sienna", "Siena palona", "Siena", "Siena", "Terre de Sienne", "סיינה"),
            clrCode("h_slate", "#708090", .hard, "RGB(112, 128, 144)", "Slate Gray", "Łupkowy", "Schiefergrau", "Pizarra", "Gris ardoise", "אפור צפחה"),

            // Ultimate (16 Web Hex Codes, 6 swatch tiles)
            clrCode("u_orangered", "#FF4500", .ultimate, "#FF4500", "OrangeRed", "Pomarańczowoczerw.", "Orangerot", "Rojo naranja", "Rouge orangé", "אדום-כתום"),
            clrCode("u_dodgerblue", "#1E90FF", .ultimate, "#1E90FF", "DodgerBlue", "Błękit Dodger", "Dodger-Blau", "Azul Dodger", "Bleu Dodger", "כחול בוהק"),
            clrCode("u_seagreen", "#2E8B57", .ultimate, "#2E8B57", "SeaGreen", "Morska zieleń", "Seegrün", "Verde mar", "Vert mer", "ירוק ים"),
            clrCode("u_crimson", "#DC143C", .ultimate, "#DC143C", "Crimson", "Karmazyn", "Karmesin", "Carmesí", "Cramoisi", "ארגמן"),
            clrCode("u_darkturq", "#00CED1", .ultimate, "#00CED1", "DarkTurquoise", "Ciemnoturkusowy", "Dunkeltürkis", "Turquesa osc.", "Turquoise foncé", "טורקיז"),
            clrCode("u_hotpink", "#FF69B4", .ultimate, "#FF69B4", "HotPink", "Gorący róż", "Knallpink", "Rosa intenso", "Rose vif", "ורוד בוהק"),
            clrCode("u_saddlebrown", "#8B4513", .ultimate, "#8B4513", "SaddleBrown", "Ciemnobrązowy", "Sattelbraun", "Marrón silla", "Marron cuir", "חום כהה"),
            clrCode("u_indigo", "#4B0082", .ultimate, "#4B0082", "Deep Indigo", "Głębokie indygo", "Tiefindigo", "Índigo profundo", "Indigo foncé", "אינדיגו"),
            clrCode("u_chartreuse", "#7FFF00", .ultimate, "#7FFF00", "Chartreuse", "Jasnolimonkowy", "Chartreuse", "Cartujo", "Chartreuse", "ירוק זרחני"),
            clrCode("u_chocolate", "#D2691E", .ultimate, "#D2691E", "Chocolate", "Czekoladowy", "Schokolade", "Chocolate", "Chocolat", "שוקולד"),
            clrCode("u_steelblue", "#4682B4", .ultimate, "#4682B4", "SteelBlue", "Stalowoniebieski", "Stahlblau", "Azul acero", "Bleu acier", "כחול פלדה"),
            clrCode("u_coral", "#FF7F50", .ultimate, "#FF7F50", "Coral", "Koral", "Koralle", "Coral", "Corail", "אלמוג"),
            clrCode("u_yellowgreen", "#9ACD32", .ultimate, "#9ACD32", "YellowGreen", "Żółtozielony", "Gelbgrün", "Verde amarillo", "Jaune-vert", "ירוק-צהוב"),
            clrCode("u_mediumorchid", "#BA55D3", .ultimate, "#BA55D3", "MediumOrchid", "Orchidea", "Orchidee", "Orquídea", "Orchidée", "סחלב"),
            clrCode("u_darkgoldenrod", "#B8860B", .ultimate, "#B8860B", "DarkGoldenrod", "Ciemnozłoty", "Dunkelgold", "Dorado osc.", "Or foncé", "זהב עתיק"),
            clrCode("u_midnightblue", "#191970", .ultimate, "#191970", "MidnightBlue", "Nocny błękit", "Mitternachtsblau", "Azul medianoche", "Bleu nuit", "כחול חצות"),

            // Godlike (16 Precision Hex Codes, 6 swatch tiles)
            clrCode("g_e63946", "#E63946", .godlike, "#E63946", "Imperial Red", "Cesarska czerwień", "Kaiserrot", "Rojo imperial", "Rouge impérial", "אדום קיסרי"),
            clrCode("g_457b9d", "#457B9D", .godlike, "#457B9D", "Cerulean", "Modry", "Himmelblau", "Cerúleo", "Céruléen", "כחול צפחה"),
            clrCode("g_2a9d8f", "#2A9D8F", .godlike, "#2A9D8F", "Persian Green", "Zieleń perska", "Persischgrün", "Verde persa", "Vert persan", "ירוק פרסי"),
            clrCode("g_e9c46a", "#E9C46A", .godlike, "#E9C46A", "Saffron", "Szafranowy", "Safran", "Azafrán", "Safran", "זעפרן"),
            clrCode("g_f4a261", "#F4A261", .godlike, "#F4A261", "Sandy Brown", "Piaskowy", "Sandbraun", "Arena", "Sable", "חולי"),
            clrCode("g_264653", "#264653", .godlike, "#264653", "Charcoal Teal", "Ciemny morski", "Dunkelpetrol", "Pizarra azul", "Bleu pétrole", "כחול-ירוק כהה"),
            clrCode("g_6a0dad", "#6A0DAD", .godlike, "#6A0DAD", "Royal Violet", "Królewski fiolet", "Königsviolett", "Violeta real", "Violet royal", "סגול מלכותי"),
            clrCode("g_00a86b", "#00A86B", .godlike, "#00A86B", "Jade", "Jadeitowy", "Jadegrün", "Jade", "Jade", "ירקן"),
            clrCode("g_ff6b6b", "#FF6B6B", .godlike, "#FF6B6B", "Pastel Red", "Koralowy róż", "Korallenrot", "Rojo pastel", "Corail vif", "אדום פסטל"),
            clrCode("g_4ecdc4", "#4ECDC4", .godlike, "#4ECDC4", "Robin Egg", "Miętowy turkus", "Türkisblau", "Turquesa claro", "Turquoise clair", "טורקיז רך"),
            clrCode("g_c71585", "#C71585", .godlike, "#C71585", "MediumVioletRed", "Fuksja ciemna", "Fuchsienrot", "Magenta osc.", "Fuchsia foncé", "פוקסיה"),
            clrCode("g_556b2f", "#556B2F", .godlike, "#556B2F", "DarkOlive", "Ciemnooliwkowy", "Dunkeloliv", "Oliva oscuro", "Olive foncé", "זית כהה"),
            clrCode("g_cd5c5c", "#CD5C5C", .godlike, "#CD5C5C", "IndianRed", "Ceglasty", "Ziegelrot", "Rojo indio", "Rouge brique", "אדום לבנים"),
            clrCode("g_20b2aa", "#20B2AA", .godlike, "#20B2AA", "LightSeaGreen", "Jasnomorski", "Hellseegrün", "Verde mar cl.", "Vert d'eau", "ירוק ים בהיר"),
            clrCode("g_8b008b", "#8B008B", .godlike, "#8B008B", "DarkMagenta", "Ciemna magenta", "Dunkelmagenta", "Magenta osc.", "Magenta foncé", "מג׳נטה כהה"),
            clrCode("g_d2b48c", "#D2B48C", .godlike, "#D2B48C", "Tan", "Płowy", "Hellbraun", "Bronceado", "Havane clair", "חום בהיר")
        ]
    }()
}
