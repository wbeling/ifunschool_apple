import Foundation

// MARK: - Game 80: Color Theory & Mixing (90 Items Using .colorSwatch Tiles)

enum ColorTheoryTopic: String, CaseIterable, Equatable {
    case rybMixing
    case rgbMixing
    case cmyMixing
    case complementary
    case harmony
    case temperature
    case valueTintShade
    case hexAndContrast

    var names: [String: String] {
        switch self {
        case .rybMixing:
            return ["en": "RYB Paint Mixing", "pl": "Mieszanie farb (RYB)", "de": "RYB-Farbmischung", "es": "Mezcla de pintura (RYB)", "fr": "Mélange peinture (RYB)", "he": "ערבוב צבעי ציור (RYB)"]
        case .rgbMixing:
            return ["en": "RGB Light Mixing", "pl": "Mieszanie światła (RGB)", "de": "RGB-Lichtmischung", "es": "Mezcla de luz (RGB)", "fr": "Mélange lumière (RGB)", "he": "ערבוב אור (RGB)"]
        case .cmyMixing:
            return ["en": "CMY Print Mixing", "pl": "Druk (CMY / CMYK)", "de": "CMY-Druckmischung", "es": "Mezcla de impresión (CMY)", "fr": "Mélange impression (CMY)", "he": "ערבוב דפוס (CMY)"]
        case .complementary:
            return ["en": "Complementary Colors", "pl": "Barwy dopełniające", "de": "Komplementärfarben", "es": "Colores complementarios", "fr": "Couleurs complémentaires", "he": "צבעים משלימים"]
        case .harmony:
            return ["en": "Color Harmonies", "pl": "Harmonie barw", "de": "Farbharmonien", "es": "Armonías de color", "fr": "Harmonies de couleurs", "he": "הרמוניות צבע"]
        case .temperature:
            return ["en": "Warm & Cool", "pl": "Ciepłe i zimne", "de": "Warm & Kalt", "es": "Cálidos y fríos", "fr": "Chauds et froids", "he": "חמים וקרים"]
        case .valueTintShade:
            return ["en": "Tints, Shades & Value", "pl": "Odcienie i jasność", "de": "Hell-/Dunkeltöne", "es": "Tintes, sombras y valor", "fr": "Teintes, ombres et valeur", "he": "גוונים, צללים ובהירות"]
        case .hexAndContrast:
            return ["en": "Hex RGB & Contrast", "pl": "Hex RGB i kontrast", "de": "Hex-RGB & Kontrast", "es": "Hex RGB y contraste", "fr": "Hex RVB et contraste", "he": "Hex RGB וניגודיות"]
        }
    }
}

struct ColorTheoryOptionSpec {
    let hex: String
    let names: [String: String]
}

enum ColorTheoryItemKind {
    case singleChoice(
        prompt: [String: String],
        subtextKey: String,
        subtextFallback: String,
        correct: ColorTheoryOptionSpec,
        distractors: [ColorTheoryOptionSpec],
        hideLabelOnHardPlus: Bool
    )
    case multiSelect(
        prompt: [String: String],
        options: [(spec: ColorTheoryOptionSpec, isMatch: Bool)],
        hideLabels: Bool
    )
    case tapToOrder(
        isSpectrum: Bool,
        orderedSpecs: [ColorTheoryOptionSpec]
    )
}

struct ColorTheoryItem {
    let key: String
    let topic: ColorTheoryTopic
    let title: [String: String]
    let answerSummary: [String: String]
    let swatchHex: String
    let levels: Set<GameLevel>
    let kind: ColorTheoryItemKind
}

private func ctLoc(_ en: String, pl: String? = nil, de: String? = nil, es: String? = nil, fr: String? = nil, he: String? = nil) -> [String: String] {
    ["en": en, "pl": pl ?? en, "de": de ?? en, "es": es ?? en, "fr": fr ?? en, "he": he ?? en]
}

private func ctSpec(_ hex: String, _ en: String, pl: String? = nil, de: String? = nil, es: String? = nil, fr: String? = nil, he: String? = nil) -> ColorTheoryOptionSpec {
    ColorTheoryOptionSpec(hex: hex, names: ctLoc(en, pl: pl, de: de, es: es, fr: fr, he: he))
}

// MARK: - Canonical Palette

private enum CTPalette {
    static let red = ctSpec("#E53935", "Red", pl: "Czerwony", de: "Rot", es: "Rojo", fr: "Rouge", he: "אדום")
    static let redOrange = ctSpec("#F4511E", "Red-Orange", pl: "Czerwonopomarańczowy", de: "Rotorange", es: "Rojo naranja", fr: "Rouge-orangé", he: "אדום-כתום")
    static let orange = ctSpec("#FB8C00", "Orange", pl: "Pomarańczowy", de: "Orange", es: "Naranja", fr: "Orange", he: "כתום")
    static let yellowOrange = ctSpec("#FFB300", "Yellow-Orange", pl: "Żółtopomarańczowy", de: "Gelborange", es: "Amarillo naranja", fr: "Jaune-orangé", he: "צהוב-כתום")
    static let yellow = ctSpec("#FDD835", "Yellow", pl: "Żółty", de: "Gelb", es: "Amarillo", fr: "Jaune", he: "צהוב")
    static let yellowGreen = ctSpec("#9CCC65", "Yellow-Green", pl: "Żółtozielony", de: "Gelbgrün", es: "Amarillo verdoso", fr: "Jaune-vert", he: "צהוב-ירוק")
    static let green = ctSpec("#2E7D32", "Green", pl: "Zielony", de: "Grün", es: "Verde", fr: "Vert", he: "ירוק")
    static let blueGreen = ctSpec("#00897B", "Blue-Green", pl: "Niebieskozielony", de: "Blaugrün", es: "Azul verdoso", fr: "Bleu-vert", he: "כחול-ירוק")
    static let teal = ctSpec("#008080", "Teal", pl: "Morski", de: "Türkisgrün", es: "Verde azulado", fr: "Sarcelle", he: "טורקיז כהה")
    static let blue = ctSpec("#1E88E5", "Blue", pl: "Niebieski", de: "Blau", es: "Azul", fr: "Bleu", he: "כחול")
    static let blueViolet = ctSpec("#3949AB", "Blue-Violet", pl: "Niebieskofioletowy", de: "Blauviolett", es: "Azul violeta", fr: "Bleu-violet", he: "כחול-סגול")
    static let violet = ctSpec("#7B1FA2", "Purple", pl: "Fioletowy", de: "Violett", es: "Morado", fr: "Violet", he: "סגול")
    static let redViolet = ctSpec("#C2185B", "Red-Violet", pl: "Czerwonofioletowy", de: "Rotviolett", es: "Rojo violeta", fr: "Rouge-violet", he: "אדום-סגול")

    static let pureRed = ctSpec("#FF0000", "Pure Red", pl: "Czysta czerwień", de: "Reines Rot", es: "Rojo puro", fr: "Rouge pur", he: "אדום טהור")
    static let pureGreen = ctSpec("#00FF00", "Lime Green", pl: "Czysta zieleń", de: "Reines Grün", es: "Verde lima", fr: "Vert pur", he: "ירוק בהיר")
    static let pureBlue = ctSpec("#0000FF", "Pure Blue", pl: "Czysty niebieski", de: "Reines Blau", es: "Azul puro", fr: "Bleu pur", he: "כחול טהור")
    static let cyan = ctSpec("#00FFFF", "Cyan", pl: "Cyjan", de: "Cyan", es: "Cian", fr: "Cyan", he: "ציאן")
    static let magenta = ctSpec("#FF00FF", "Magenta", pl: "Magenta", de: "Magenta", es: "Magenta", fr: "Magenta", he: "מג׳נטה")
    static let pureYellow = ctSpec("#FFFF00", "Bright Yellow", pl: "Jaskrawy żółty", de: "Reines Gelb", es: "Amarillo puro", fr: "Jaune pur", he: "צהוב בוהק")

    static let white = ctSpec("#FFFFFF", "White", pl: "Biały", de: "Weiß", es: "Blanco", fr: "Blanc", he: "לבן")
    static let black = ctSpec("#111111", "Black", pl: "Czarny", de: "Schwarz", es: "Negro", fr: "Noir", he: "שחור")
    static let gray = ctSpec("#808080", "Gray", pl: "Szary", de: "Grau", es: "Gris", fr: "Gris", he: "אפור")
    static let silver = ctSpec("#C0C0C0", "Silver", pl: "Srebrny", de: "Silber", es: "Plata", fr: "Argent", he: "כסף")
    static let brown = ctSpec("#795548", "Brown", pl: "Brązowy", de: "Braun", es: "Marrón", fr: "Marron", he: "חום")
    static let pink = ctSpec("#F48FB1", "Pink", pl: "Różowy", de: "Rosa", es: "Rosa", fr: "Rose", he: "ורוד")
    static let skyBlue = ctSpec("#81D4FA", "Sky Blue", pl: "Błękitny", de: "Himmelblau", es: "Azul cielo", fr: "Bleu ciel", he: "תכלת")
    static let navy = ctSpec("#0F172A", "Navy", pl: "Granatowy", de: "Marineblau", es: "Azul marino", fr: "Bleu marine", he: "כחול כהה")
    static let maroon = ctSpec("#6D1B2B", "Maroon", pl: "Bordowy", de: "Bordeauxrot", es: "Granate", fr: "Bordeaux", he: "בורדו")
    static let olive = ctSpec("#808000", "Olive", pl: "Oliwkowy", de: "Olivgrün", es: "Oliva", fr: "Olive", he: "זית")
    static let indigo = ctSpec("#4B0082", "Indigo", pl: "Indygo", de: "Indigo", es: "Índigo", fr: "Indigo", he: "אינדיגו")
    static let gold = ctSpec("#FFD700", "Gold", pl: "Złoty", de: "Gold", es: "Dorado", fr: "Or", he: "זהב")
    static let mutedGreen = ctSpec("#6B8E78", "Muted Green", pl: "Stonowana zieleń", de: "Gedämpftes Grün", es: "Verde apagado", fr: "Vert atténué", he: "ירוק עמום")
    static let coral = ctSpec("#FF7F50", "Coral", pl: "Koralowy", de: "Koralle", es: "Coral", fr: "Corail", he: "אלמוג")
    static let paleYellow = ctSpec("#FEF08A", "Pale Yellow", pl: "Jasnożółty", de: "Hellgelb", es: "Amarillo pálido", fr: "Jaune pâle", he: "צהוב חיוור")
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func ctLangCode() -> String {
        let code = Locale.preferredLanguages.first?.lowercased() ?? "en"
        for lang in ["pl", "de", "es", "fr", "he", "en"] {
            if code.hasPrefix(lang) { return lang }
        }
        return "en"
    }

    private func ctLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    func localizedColorTheoryTitle(for item: ColorTheoryItem) -> String {
        let lang = ctLangCode()
        return item.title[lang] ?? item.title["en"] ?? item.key
    }

    func localizedColorTheoryAnswer(for item: ColorTheoryItem) -> String {
        let lang = ctLangCode()
        return item.answerSummary[lang] ?? item.answerSummary["en"] ?? item.swatchHex
    }

    func localizedColorTheoryTopic(_ topic: ColorTheoryTopic) -> String {
        let lang = ctLangCode()
        return topic.names[lang] ?? topic.names["en"] ?? topic.rawValue
    }

    func localizedColorTheoryDetails(for item: ColorTheoryItem) -> [String] {
        [
            localizedColorTheoryTopic(item.topic),
            localizedColorTheoryAnswer(for: item),
            item.swatchHex
        ]
    }

    private func ctSpecName(_ spec: ColorTheoryOptionSpec) -> String {
        let lang = ctLangCode()
        return spec.names[lang] ?? spec.names["en"] ?? spec.hex
    }

    // MARK: - Curated Catalog (90 Tracked Items Across 8 Topics)

    private static let colorTheoryCatalog: [ColorTheoryItem] = {
        typealias P = CTPalette
        func mix(_ key: String, _ topic: ColorTheoryTopic, _ exprEn: String, _ subKey: String, _ subFallback: String, _ ans: ColorTheoryOptionSpec, _ dist: [ColorTheoryOptionSpec], _ lvls: Set<GameLevel>, hideHard: Bool = true, exprPl: String? = nil, exprDe: String? = nil, exprEs: String? = nil, exprFr: String? = nil, exprHe: String? = nil) -> ColorTheoryItem {
            let p = ctLoc(exprEn, pl: exprPl, de: exprDe, es: exprEs, fr: exprFr, he: exprHe)
            return ColorTheoryItem(key: key, topic: topic, title: p, answerSummary: ans.names, swatchHex: ans.hex, levels: lvls, kind: .singleChoice(prompt: p, subtextKey: subKey, subtextFallback: subFallback, correct: ans, distractors: dist, hideLabelOnHardPlus: hideHard))
        }
        func multi(_ key: String, _ topic: ColorTheoryTopic, _ en: String, _ swatch: String, _ opts: [(ColorTheoryOptionSpec, Bool)], _ lvls: Set<GameLevel>, hideLabels: Bool = false, pl: String? = nil, de: String? = nil, es: String? = nil, fr: String? = nil, he: String? = nil) -> ColorTheoryItem {
            let p = ctLoc(en, pl: pl, de: de, es: es, fr: fr, he: he)
            let ansNames = opts.filter { $0.1 }.map { $0.0.names["en"] ?? "" }.joined(separator: ", ")
            return ColorTheoryItem(key: key, topic: topic, title: p, answerSummary: ctLoc(ansNames), swatchHex: swatch, levels: lvls, kind: .multiSelect(prompt: p, options: opts, hideLabels: hideLabels))
        }
        func order(_ key: String, _ topic: ColorTheoryTopic, _ en: String, _ isSpec: Bool, _ specs: [ColorTheoryOptionSpec], _ lvls: Set<GameLevel>, pl: String? = nil, de: String? = nil, es: String? = nil, fr: String? = nil, he: String? = nil) -> ColorTheoryItem {
            let t = ctLoc(en, pl: pl, de: de, es: es, fr: fr, he: he)
            let ans = specs.map { $0.names["en"] ?? $0.hex }.joined(separator: " → ")
            return ColorTheoryItem(key: key, topic: topic, title: t, answerSummary: ctLoc(ans), swatchHex: specs[specs.count / 2].hex, levels: lvls, kind: .tapToOrder(isSpectrum: isSpec, orderedSpecs: specs))
        }

        return [
            // ── 1. RYB Paint Mixing (16) ──
            mix("cth_ryb_ry", .rybMixing, "Red + Yellow (RYB)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.orange, [P.green, P.violet, P.brown], [.beginner, .easy], exprPl: "Czerwony + Żółty (RYB)", exprDe: "Rot + Gelb (RYB)", exprEs: "Rojo + Amarillo (RYB)", exprFr: "Rouge + Jaune (RYB)", exprHe: "אדום + צהוב (RYB)"),
            mix("cth_ryb_by", .rybMixing, "Blue + Yellow (RYB)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.green, [P.orange, P.violet, P.brown], [.beginner, .easy], exprPl: "Niebieski + Żółty (RYB)", exprDe: "Blau + Gelb (RYB)", exprEs: "Azul + Amarillo (RYB)", exprFr: "Bleu + Jaune (RYB)", exprHe: "כחול + צהוב (RYB)"),
            mix("cth_ryb_rb", .rybMixing, "Red + Blue (RYB)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.violet, [P.green, P.orange, P.gray], [.beginner, .easy], exprPl: "Czerwony + Niebieski (RYB)", exprDe: "Rot + Blau (RYB)", exprEs: "Rojo + Azul (RYB)", exprFr: "Rouge + Bleu (RYB)", exprHe: "אדום + כחול (RYB)"),
            mix("cth_ryb_rg", .rybMixing, "Red + Green (RYB Paint)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.brown, [P.yellow, P.magenta, P.cyan], [.beginner, .easy, .medium, .godlike], exprPl: "Czerwony + Zielony (farba)", exprDe: "Rot + Grün (Farbe)", exprEs: "Rojo + Verde (pintura)", exprFr: "Rouge + Vert (peinture)", exprHe: "אדום + ירוק (צבע)"),
            mix("cth_ryb_bo", .rybMixing, "Blue + Orange (RYB Paint)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.brown, [P.green, P.violet, P.pink], [.easy, .medium], exprPl: "Niebieski + Pomarańczowy (farba)"),
            mix("cth_ryb_yp", .rybMixing, "Yellow + Purple (RYB Paint)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.brown, [P.orange, P.teal, P.skyBlue], [.easy, .medium], exprPl: "Żółty + Fioletowy (farba)"),
            mix("cth_ryb_ro", .rybMixing, "Red + Orange (RYB)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.redOrange, [P.yellowOrange, P.redViolet, P.violet], [.easy, .medium], exprPl: "Czerwony + Pomarańczowy"),
            mix("cth_ryb_yo", .rybMixing, "Yellow + Orange (RYB)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.yellowOrange, [P.redOrange, P.yellowGreen, P.brown], [.medium, .hard], exprPl: "Żółty + Pomarańczowy"),
            mix("cth_ryb_yg", .rybMixing, "Yellow + Green (RYB)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.yellowGreen, [P.blueGreen, P.yellowOrange, P.violet], [.medium, .hard], exprPl: "Żółty + Zielony"),
            mix("cth_ryb_bg", .rybMixing, "Blue + Green (RYB)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.blueGreen, [P.yellowGreen, P.blueViolet, P.orange], [.beginner, .easy, .medium], exprPl: "Niebieski + Zielony"),
            mix("cth_ryb_bp", .rybMixing, "Blue + Purple (RYB)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.blueViolet, [P.redViolet, P.blueGreen, P.orange], [.medium, .hard], exprPl: "Niebieski + Fioletowy"),
            mix("cth_ryb_rp", .rybMixing, "Red + Purple (RYB)", "cth_subtext_mix_ryb", "Mix paint colors (RYB)", P.redViolet, [P.blueViolet, P.redOrange, P.green], [.medium, .hard], exprPl: "Czerwony + Fioletowy"),
            mix("cth_tint_red", .rybMixing, "Red + White (Tint)", "cth_subtext_value", "Identify the tint, shade, or tone", P.pink, [P.maroon, P.orange, P.gray], [.beginner, .easy], exprPl: "Czerwony + Biały (rozjaśnienie)"),
            mix("cth_tint_blue", .rybMixing, "Blue + White (Tint)", "cth_subtext_value", "Identify the tint, shade, or tone", P.skyBlue, [P.navy, P.violet, P.teal], [.beginner, .easy], exprPl: "Niebieski + Biały (rozjaśnienie)"),
            mix("cth_shade_red", .rybMixing, "Red + Black (Shade)", "cth_subtext_value", "Identify the tint, shade, or tone", P.maroon, [P.pink, P.orange, P.gray], [.beginner, .easy], exprPl: "Czerwony + Czarny (przyciemnienie)"),
            mix("cth_tone_green", .rybMixing, "Green + Gray (Tone)", "cth_subtext_value", "Identify the tint, shade, or tone", P.mutedGreen, [P.pureGreen, P.yellowGreen, P.navy], [.hard, .ultimate], exprPl: "Zielony + Szary (ton)"),

            // ── 2. RGB Additive Light Mixing (10) ──
            mix("cth_rgb_rg", .rgbMixing, "Red + Green (RGB Light)", "cth_subtext_mix_rgb", "Mix light colors (RGB)", P.pureYellow, [P.brown, P.magenta, P.cyan], [.medium, .hard, .godlike], exprPl: "Czerwony + Zielony (światło RGB)"),
            mix("cth_rgb_rb", .rgbMixing, "Red + Blue (RGB Light)", "cth_subtext_mix_rgb", "Mix light colors (RGB)", P.magenta, [P.cyan, P.pureYellow, P.brown], [.medium, .hard, .godlike], exprPl: "Czerwony + Niebieski (światło RGB)"),
            mix("cth_rgb_gb", .rgbMixing, "Green + Blue (RGB Light)", "cth_subtext_mix_rgb", "Mix light colors (RGB)", P.cyan, [P.magenta, P.pureYellow, P.orange], [.medium, .hard, .godlike], exprPl: "Zielony + Niebieski (światło RGB)"),
            mix("cth_rgb_all", .rgbMixing, "Red + Green + Blue (RGB)", "cth_subtext_mix_rgb", "Mix light colors (RGB)", P.white, [P.black, P.brown, P.gray], [.easy, .medium, .godlike], exprPl: "Czerwony + Zielony + Niebieski (RGB)"),
            mix("cth_rgb_zero", .rgbMixing, "RGB (0, 0, 0)", "cth_subtext_mix_rgb", "Mix light colors (RGB)", P.black, [P.white, P.gray, P.navy], [.beginner, .easy], exprPl: "RGB (0, 0, 0)"),
            mix("cth_rgb_orange", .rgbMixing, "RGB (255, 165, 0)", "cth_subtext_mix_rgb", "Mix light colors (RGB)", P.orange, [P.violet, P.teal, P.magenta], [.hard, .ultimate]),
            mix("cth_rgb_purple", .rgbMixing, "RGB (128, 0, 128)", "cth_subtext_mix_rgb", "Mix light colors (RGB)", P.violet, [P.olive, P.teal, P.orange], [.hard, .ultimate, .godlike]),
            mix("cth_rgb_gray", .rgbMixing, "RGB (128, 128, 128)", "cth_subtext_mix_rgb", "Mix light colors (RGB)", P.gray, [P.white, P.black, P.teal], [.medium, .hard]),
            mix("cth_rgb_teal", .rgbMixing, "RGB (0, 128, 128)", "cth_subtext_mix_rgb", "Mix light colors (RGB)", P.teal, [P.olive, P.violet, P.maroon], [.ultimate, .godlike]),
            mix("cth_rgb_olive", .rgbMixing, "RGB (128, 128, 0)", "cth_subtext_mix_rgb", "Mix light colors (RGB)", P.olive, [P.teal, P.violet, P.cyan], [.ultimate, .godlike]),

            // ── 3. CMY Print Subtractive Mixing (8) ──
            mix("cth_cmy_cy", .cmyMixing, "Cyan + Yellow (CMY Ink)", "cth_subtext_mix_cmy", "Mix print inks (CMY)", P.green, [P.orange, P.violet, P.red], [.hard, .ultimate, .godlike], exprPl: "Cyjan + Żółty (tusz CMY)"),
            mix("cth_cmy_cm", .cmyMixing, "Cyan + Magenta (CMY Ink)", "cth_subtext_mix_cmy", "Mix print inks (CMY)", P.blue, [P.green, P.orange, P.yellow], [.hard, .ultimate, .godlike], exprPl: "Cyjan + Magenta (tusz CMY)"),
            mix("cth_cmy_my", .cmyMixing, "Magenta + Yellow (CMY Ink)", "cth_subtext_mix_cmy", "Mix print inks (CMY)", P.red, [P.blue, P.green, P.teal], [.hard, .ultimate, .godlike], exprPl: "Magenta + Żółty (tusz CMY)"),
            mix("cth_cmy_all", .cmyMixing, "Cyan + Magenta + Yellow (CMY)", "cth_subtext_mix_cmy", "Mix print inks (CMY)", P.black, [P.white, P.yellow, P.cyan], [.medium, .hard, .godlike], exprPl: "Cyjan + Magenta + Żółty (CMY)"),
            mix("cth_cmy_need_y", .cmyMixing, "Cyan + ? = Green (CMY)", "cth_subtext_mix_cmy", "Mix print inks (CMY)", P.pureYellow, [P.magenta, P.black, P.red], [.hard, .ultimate], exprPl: "Cyjan + ? = Zielony (CMY)"),
            mix("cth_cmy_need_m", .cmyMixing, "Yellow + ? = Red (CMY)", "cth_subtext_mix_cmy", "Mix print inks (CMY)", P.magenta, [P.cyan, P.blue, P.green], [.hard, .ultimate], exprPl: "Żółty + ? = Czerwony (CMY)"),
            mix("cth_cmy_need_c", .cmyMixing, "Magenta + ? = Blue (CMY)", "cth_subtext_mix_cmy", "Mix print inks (CMY)", P.cyan, [P.pureYellow, P.orange, P.red], [.ultimate, .godlike], exprPl: "Magenta + ? = Niebieski (CMY)"),
            mix("cth_cmyk_k", .cmyMixing, "CMYK “K” (Key Ink)", "cth_subtext_mix_cmy", "Mix print inks (CMY)", P.black, [P.white, P.cyan, P.magenta], [.easy, .medium, .godlike], exprPl: "CMYK „K” (kluczowy tusz)"),

            // ── 4. Complementary Pairs (14) ──
            mix("cth_comp_r", .complementary, "Complement of Red (RYB)", "cth_subtext_complement", "Choose the complementary color", P.green, [P.orange, P.violet, P.yellow], [.beginner, .easy], exprPl: "Dopełniający do czerwonego (RYB)"),
            mix("cth_comp_g", .complementary, "Complement of Green (RYB)", "cth_subtext_complement", "Choose the complementary color", P.red, [P.blue, P.yellow, P.orange], [.beginner, .easy], exprPl: "Dopełniający do zielonego (RYB)"),
            mix("cth_comp_b", .complementary, "Complement of Blue (RYB)", "cth_subtext_complement", "Choose the complementary color", P.orange, [P.yellow, P.green, P.violet], [.beginner, .easy], exprPl: "Dopełniający do niebieskiego (RYB)"),
            mix("cth_comp_o", .complementary, "Complement of Orange (RYB)", "cth_subtext_complement", "Choose the complementary color", P.blue, [P.red, P.green, P.yellow], [.easy, .medium], exprPl: "Dopełniający do pomarańczowego (RYB)"),
            mix("cth_comp_y", .complementary, "Complement of Yellow (RYB)", "cth_subtext_complement", "Choose the complementary color", P.violet, [P.blue, P.green, P.red], [.easy, .medium], exprPl: "Dopełniający do żółtego (RYB)"),
            mix("cth_comp_p", .complementary, "Complement of Purple (RYB)", "cth_subtext_complement", "Choose the complementary color", P.yellow, [P.orange, P.red, P.blue], [.easy, .medium], exprPl: "Dopełniający do fioletowego (RYB)"),
            mix("cth_comp_ro", .complementary, "Complement of Red-Orange", "cth_subtext_complement", "Choose the complementary color", P.blueGreen, [P.redViolet, P.yellowOrange, P.violet], [.hard, .ultimate, .godlike], exprPl: "Dopełniający do czerwonopomarańcz."),
            mix("cth_comp_bg", .complementary, "Complement of Blue-Green", "cth_subtext_complement", "Choose the complementary color", P.redOrange, [P.yellowGreen, P.blueViolet, P.yellow], [.hard, .ultimate, .godlike], exprPl: "Dopełniający do niebieskozielonego"),
            mix("cth_comp_yg", .complementary, "Complement of Yellow-Green", "cth_subtext_complement", "Choose the complementary color", P.redViolet, [P.blueGreen, P.orange, P.blue], [.ultimate, .godlike], exprPl: "Dopełniający do żółtozielonego"),
            mix("cth_comp_yo", .complementary, "Complement of Yellow-Orange", "cth_subtext_complement", "Choose the complementary color", P.blueViolet, [P.redOrange, P.green, P.yellow], [.ultimate, .godlike], exprPl: "Dopełniający do żółtopomarańcz."),
            mix("cth_comp_rgb_r", .complementary, "Complement of Red (RGB)", "cth_subtext_complement", "Choose the complementary color", P.cyan, [P.green, P.magenta, P.pureYellow], [.hard, .ultimate, .godlike], exprPl: "Dopełniający do czerwonego (RGB)"),
            mix("cth_comp_rgb_g", .complementary, "Complement of Green (RGB)", "cth_subtext_complement", "Choose the complementary color", P.magenta, [P.red, P.cyan, P.pureYellow], [.hard, .ultimate, .godlike], exprPl: "Dopełniający do zielonego (RGB)"),
            mix("cth_comp_rgb_b", .complementary, "Complement of Blue (RGB)", "cth_subtext_complement", "Choose the complementary color", P.pureYellow, [P.orange, P.cyan, P.magenta], [.hard, .ultimate, .godlike], exprPl: "Dopełniający do niebieskiego (RGB)"),
            mix("cth_comp_rgb_c", .complementary, "Complement of Cyan (RGB)", "cth_subtext_complement", "Choose the complementary color", P.pureRed, [P.magenta, P.pureYellow, P.pureBlue], [.ultimate, .godlike], exprPl: "Dopełniający do cyjanu (RGB)"),

            // ── 5. Harmonies & Classifications .multiSelect (16) ──
            multi("cth_ms_warm1", .temperature, "Warm colors", P.orange.hex, [(P.red, true), (P.orange, true), (P.blue, false), (P.green, false)], [.beginner, .easy], pl: "Barwy ciepłe"),
            multi("cth_ms_warm2", .temperature, "Warm colors (Wheel)", P.yellow.hex, [(P.yellow, true), (P.redOrange, true), (P.coral, true), (P.teal, false)], [.beginner, .easy], pl: "Barwy ciepłe (koło)"),
            multi("cth_ms_cool1", .temperature, "Cool colors", P.blue.hex, [(P.blue, true), (P.green, true), (P.red, false), (P.yellow, false)], [.beginner, .easy], pl: "Barwy zimne"),
            multi("cth_ms_cool2", .temperature, "Cool colors (Wheel)", P.teal.hex, [(P.teal, true), (P.blueViolet, true), (P.skyBlue, true), (P.orange, false)], [.beginner, .easy], pl: "Barwy zimne (koło)"),
            multi("cth_ms_ryb_pri", .harmony, "RYB Primary colors", P.red.hex, [(P.red, true), (P.yellow, true), (P.blue, true), (P.green, false)], [.beginner, .easy], pl: "Barwy podstawowe RYB"),
            multi("cth_ms_ryb_sec", .harmony, "RYB Secondary colors", P.orange.hex, [(P.orange, true), (P.green, true), (P.violet, true), (P.yellow, false)], [.easy, .medium], pl: "Barwy pochodne RYB"),
            multi("cth_ms_rgb_pri", .harmony, "RGB Light Primaries", P.pureGreen.hex, [(P.pureRed, true), (P.pureGreen, true), (P.pureBlue, true), (P.pureYellow, false)], [.medium, .hard, .godlike], pl: "Barwy podstawowe RGB"),
            multi("cth_ms_cmyk_pri", .harmony, "CMY Print Primaries", P.cyan.hex, [(P.cyan, true), (P.magenta, true), (P.pureYellow, true), (P.pureGreen, false)], [.medium, .hard, .godlike], pl: "Barwy podstawowe CMY"),
            multi("cth_ms_neutral", .temperature, "Neutral / Achromatic", P.gray.hex, [(P.white, true), (P.black, true), (P.gray, true), (P.blue, false)], [.beginner, .easy], pl: "Barwy neutralne / achromatyczne"),
            multi("cth_ms_analog_r", .harmony, "Analogous to Red", P.red.hex, [(P.redOrange, true), (P.redViolet, true), (P.green, false), (P.blue, false)], [.medium, .hard], pl: "Analogiczne do czerwonego"),
            multi("cth_ms_analog_g", .harmony, "Analogous to Green", P.green.hex, [(P.yellowGreen, true), (P.blueGreen, true), (P.red, false), (P.violet, false)], [.medium, .hard], pl: "Analogiczne do zielonego"),
            multi("cth_ms_analog_b", .harmony, "Analogous to Blue", P.blue.hex, [(P.blueGreen, true), (P.blueViolet, true), (P.orange, false), (P.yellow, false)], [.medium, .hard], pl: "Analogiczne do niebieskiego"),
            multi("cth_ms_analog_y", .harmony, "Analogous to Yellow", P.yellow.hex, [(P.yellowOrange, true), (P.yellowGreen, true), (P.violet, false), (P.blue, false)], [.medium, .hard], pl: "Analogiczne do żółtego"),
            multi("cth_ms_split_r", .harmony, "Split-complements of Red", P.red.hex, [(P.yellowGreen, true), (P.blueGreen, true), (P.orange, false), (P.violet, false)], [.ultimate, .godlike], pl: "Rozdzielone dopełnienie: czerwień"),
            multi("cth_ms_split_b", .harmony, "Split-complements of Blue", P.blue.hex, [(P.redOrange, true), (P.yellowOrange, true), (P.blueGreen, false), (P.violet, false)], [.ultimate, .godlike], pl: "Rozdzielone dopełnienie: niebieski"),
            multi("cth_ms_triad_r", .harmony, "RYB Triadic with Red", P.red.hex, [(P.yellow, true), (P.blue, true), (P.green, false), (P.orange, false)], [.ultimate, .godlike], pl: "Triada RYB z czerwonym"),

            // ── 6. Value Gradients & Spectrum Ordering .tapToOrder (10) ──
            order("cth_ord_blue", .valueTintShade, "Blue Value Gradient", false, [ctSpec("#DBEAFE", "Ice Blue"), ctSpec("#93C5FD", "Light Blue"), ctSpec("#2563EB", "Royal Blue"), ctSpec("#1E3A8A", "Deep Blue")], [.easy, .medium, .godlike], pl: "Gradient jasności: niebieski"),
            order("cth_ord_red", .valueTintShade, "Red Value Gradient", false, [ctSpec("#FEE2E2", "Blush"), ctSpec("#FCA5A5", "Light Red"), ctSpec("#DC2626", "Crimson"), ctSpec("#7F1D1D", "Dark Red")], [.easy, .medium, .godlike], pl: "Gradient jasności: czerwony"),
            order("cth_ord_green", .valueTintShade, "Green Value Gradient", false, [ctSpec("#DCFCE7", "Pale Mint"), ctSpec("#86EFAC", "Light Green"), ctSpec("#16A34A", "Emerald"), ctSpec("#14532D", "Forest")], [.medium, .hard, .godlike], pl: "Gradient jasności: zielony"),
            order("cth_ord_purple", .valueTintShade, "Purple Value Gradient", false, [ctSpec("#F3E8FF", "Lavender"), ctSpec("#D8B4FE", "Lilac"), ctSpec("#9333EA", "Purple"), ctSpec("#4C1D95", "Deep Violet")], [.hard, .ultimate, .godlike], pl: "Gradient jasności: fiolet"),
            order("cth_ord_gray", .valueTintShade, "Neutral Value Gradient", false, [ctSpec("#F3F4F6", "Off-White"), ctSpec("#9CA3AF", "Light Gray"), ctSpec("#4B5563", "Slate Gray"), ctSpec("#111827", "Charcoal")], [.beginner, .easy, .medium], pl: "Gradient jasności: szarości"),
            order("cth_spec_royg", .valueTintShade, "Spectrum: Red → Green", true, [P.red, P.orange, P.yellow, P.green], [.beginner, .easy, .medium], pl: "Widmo: czerwony → zielony"),
            order("cth_spec_ygbv", .valueTintShade, "Spectrum: Yellow → Violet", true, [P.yellow, P.green, P.blue, P.violet], [.easy, .medium, .hard], pl: "Widmo: żółty → fiolet"),
            order("cth_spec_oygb", .valueTintShade, "Spectrum: Orange → Blue", true, [P.orange, P.yellow, P.green, P.blue], [.medium, .hard], pl: "Widmo: pomarańczowy → niebieski"),
            mix("cth_val_tint_def", .valueTintShade, "Red + White = ?", "cth_subtext_value", "Identify the tint, shade, or tone", P.pink, [P.maroon, P.brown, P.black], [.beginner, .easy], exprPl: "Czerwony + Biały = ?"),
            mix("cth_val_black_gray", .valueTintShade, "White + Black = ?", "cth_subtext_value", "Identify the tint, shade, or tone", P.gray, [P.brown, P.navy, P.silver], [.beginner, .easy], exprPl: "Biały + Czarny = ?"),

            // ── 7. Hex RGB Decoding & Contrast (16) ──
            mix("cth_hex_ff0000", .hexAndContrast, "\u{2066}#FF0000\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.pureRed, [P.pureGreen, P.pureBlue, P.pureYellow], [.medium, .hard, .godlike]),
            mix("cth_hex_00ff00", .hexAndContrast, "\u{2066}#00FF00\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.pureGreen, [P.pureRed, P.pureBlue, P.cyan], [.medium, .hard, .godlike]),
            mix("cth_hex_0000ff", .hexAndContrast, "\u{2066}#0000FF\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.pureBlue, [P.pureRed, P.pureGreen, P.magenta], [.medium, .hard, .godlike]),
            mix("cth_hex_00ffff", .hexAndContrast, "\u{2066}#00FFFF\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.cyan, [P.magenta, P.pureYellow, P.pureGreen], [.hard, .ultimate, .godlike]),
            mix("cth_hex_ff00ff", .hexAndContrast, "\u{2066}#FF00FF\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.magenta, [P.cyan, P.pureYellow, P.orange], [.hard, .ultimate, .godlike]),
            mix("cth_hex_ffff00", .hexAndContrast, "\u{2066}#FFFF00\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.pureYellow, [P.cyan, P.magenta, P.pureGreen], [.hard, .ultimate, .godlike]),
            mix("cth_hex_ffffff", .hexAndContrast, "\u{2066}#FFFFFF\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.white, [P.black, P.gray, P.silver], [.beginner, .easy, .medium]),
            mix("cth_hex_000000", .hexAndContrast, "\u{2066}#000000\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.black, [P.white, P.gray, P.silver], [.beginner, .easy, .medium]),
            mix("cth_hex_ffa500", .hexAndContrast, "\u{2066}#FFA500\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.orange, [P.magenta, P.teal, P.violet], [.ultimate, .godlike]),
            mix("cth_hex_800080", .hexAndContrast, "\u{2066}#800080\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.violet, [P.olive, P.teal, P.orange], [.ultimate, .godlike]),
            mix("cth_hex_808080", .hexAndContrast, "\u{2066}#808080\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.gray, [P.white, P.black, P.navy], [.medium, .hard, .ultimate]),
            mix("cth_hex_008080", .hexAndContrast, "\u{2066}#008080\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.teal, [P.olive, P.maroon, P.violet], [.ultimate, .godlike]),
            mix("cth_hex_808000", .hexAndContrast, "\u{2066}#808000\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.olive, [P.teal, P.indigo, P.pink], [.ultimate, .godlike]),
            mix("cth_hex_ffd700", .hexAndContrast, "\u{2066}#FFD700\u{2069}", "cth_subtext_hex", "Match the Hex RGB color", P.gold, [P.silver, P.indigo, P.teal], [.ultimate, .godlike]),
            mix("cth_contrast_white", .hexAndContrast, "Best background for White text", "cth_subtext_contrast", "Choose the best contrast color", P.navy, [P.paleYellow, P.skyBlue, P.silver], [.beginner, .easy, .ultimate], hideHard: false, exprPl: "Najlepsze tło dla białego tekstu"),
            mix("cth_contrast_black", .hexAndContrast, "Best background for Black text", "cth_subtext_contrast", "Choose the best contrast color", P.paleYellow, [P.navy, P.indigo, P.maroon], [.beginner, .easy, .ultimate], hideHard: false, exprPl: "Najlepsze tło dla czarnego tekstu")
        ]
    }()

    // MARK: - Pools & Generators

    var allColorTheoryItems: [ColorTheoryItem] { Self.colorTheoryCatalog }

    func colorTheoryPool(for level: GameLevel) -> [ColorTheoryItem] {
        Self.colorTheoryCatalog.filter { $0.levels.contains(level) }
    }

    private func ctMaxTime(for level: GameLevel, complex: Bool) -> Double {
        let base: Double
        switch level {
        case .beginner: base = 13
        case .easy: base = 14
        case .medium: base = 15
        case .hard: base = 16
        case .ultimate: base = 17
        case .godlike: base = 18
        }
        return complex ? base + 4 : base
    }

    func generateColorTheory(level: GameLevel, maxTime: Double) -> Question {
        let pool = colorTheoryPool(for: level)
        let item = pool.randomElement() ?? Self.colorTheoryCatalog[0]
        return makeColorTheoryQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeColorTheoryQuestion(from item: ColorTheoryItem, level: GameLevel, maxTime: Double) -> Question {
        let lang = ctLangCode()
        let isHardPlus = level.rawValue >= GameLevel.hard.rawValue

        switch item.kind {
        case .singleChoice(let prompt, let subKey, let subFallback, let correct, let distractors, let hideHard):
            var specs = [correct] + distractors
            specs.shuffle()
            let hideLabel = hideHard && isHardPlus
            let options = specs.map { ctSpecName($0) }
            let visuals: [OptionVisual] = specs.map { .colorSwatch(hex: $0.hex, label: hideLabel ? nil : ctSpecName($0)) }
            let correctIdx = specs.firstIndex(where: { $0.hex == correct.hex }) ?? 0
            return Question(
                itemKey: item.key,
                text: prompt[lang] ?? prompt["en"] ?? item.key,
                subtext: ctLocalized(subKey, fallback: subFallback),
                options: options,
                correctIndex: correctIdx,
                maxTime: ctMaxTime(for: level, complex: false),
                optionVisuals: visuals
            )

        case .multiSelect(let prompt, let rawOptions, let hideLabels):
            let shuffled = rawOptions.shuffled()
            let hide = hideLabels || isHardPlus
            let options = shuffled.map { ctSpecName($0.spec) }
            let visuals: [OptionVisual] = shuffled.map { .colorSwatch(hex: $0.spec.hex, label: hide ? nil : ctSpecName($0.spec)) }
            var correctIndices = Set<Int>()
            for (idx, entry) in shuffled.enumerated() where entry.isMatch {
                correctIndices.insert(idx)
            }
            return Question(
                itemKey: item.key,
                text: prompt[lang] ?? prompt["en"] ?? item.key,
                subtext: ctLocalized("cth_subtext_multiselect", fallback: "Select all matching colors"),
                options: options,
                correctIndex: correctIndices.min() ?? 0,
                maxTime: ctMaxTime(for: level, complex: true),
                interactionMode: .multiSelect(correctIndices: correctIndices),
                optionVisuals: visuals
            )

        case .tapToOrder(let isSpectrum, let orderedSpecs):
            let ascending = Bool.random()
            let indexed = orderedSpecs.enumerated().shuffled()
            let correctOrder = indexed.indices.sorted { i, j in
                ascending ? (indexed[i].offset < indexed[j].offset) : (indexed[i].offset > indexed[j].offset)
            }
            let prompt: String
            if isSpectrum {
                prompt = ascending
                    ? ctLocalized("cth_order_spectrum_fwd", fallback: "Order along the rainbow spectrum")
                    : ctLocalized("cth_order_spectrum_rev", fallback: "Order in reverse rainbow spectrum")
            } else {
                prompt = ascending
                    ? ctLocalized("cth_order_light_dark", fallback: "Order: Lightest → Darkest")
                    : ctLocalized("cth_order_dark_light", fallback: "Order: Darkest → Lightest")
            }
            let options = indexed.map { ctSpecName($0.element) }
            let visuals: [OptionVisual] = indexed.map { .colorSwatch(hex: $0.element.hex, label: isSpectrum && !isHardPlus ? ctSpecName($0.element) : nil) }
            return Question(
                itemKey: item.key,
                text: prompt,
                subtext: prompt,
                options: options,
                correctIndex: correctOrder.first ?? 0,
                maxTime: ctMaxTime(for: level, complex: true),
                interactionMode: .tapToOrder(correctOrder: correctOrder),
                optionVisuals: visuals
            )
        }
    }
}
