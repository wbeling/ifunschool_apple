import Foundation

// MARK: - Game 75: English Spelling Gaps (120 Words, 20 per Level)

enum SpellingPattern: String, CaseIterable, Equatable {
    case doubleConsonant
    case digraph
    case vowelTeam
    case silentLetter
    case ieEiRule
    case trickyEnding
    case loanword

    var names: [String: String] {
        switch self {
        case .doubleConsonant:
            return ["en": "Double Consonant", "pl": "Podwójna spółgłoska", "de": "Doppelkonsonant", "es": "Consonante doble", "fr": "Consonne double", "he": "עיצור כפול"]
        case .digraph:
            return ["en": "Digraph / Letter Pair", "pl": "Dwuznak", "de": "Digraph / Buchstabenpaar", "es": "Dígrafo", "fr": "Digramme", "he": "צירוף אותיות"]
        case .vowelTeam:
            return ["en": "Vowel Team", "pl": "Grupa samogłoskowa", "de": "Vokalverbindung", "es": "Diptongo / vocales", "fr": "Groupe vocalique", "he": "צירוף תנועות"]
        case .silentLetter:
            return ["en": "Silent Letter", "pl": "Niema litera", "de": "Stummer Buchstabe", "es": "Letra muda", "fr": "Lettre muette", "he": "אות אילמת"]
        case .ieEiRule:
            return ["en": "ie / ei Rule", "pl": "Zasada ie / ei", "de": "ie / ei-Regel", "es": "Regla ie / ei", "fr": "Règle ie / ei", "he": "כלל ie / ei"]
        case .trickyEnding:
            return ["en": "Tricky Spelling / Suffix", "pl": "Trudna pisownia", "de": "Knifflige Schreibung", "es": "Ortografía difícil", "fr": "Orthographe délicate", "he": "כתיב מאתגר"]
        case .loanword:
            return ["en": "Loanword / Spelling Bee", "pl": "Zapożyczenie / mistrzostwa", "de": "Fremdwort / Profi", "es": "Préstamo / concurso", "fr": "Mot savant / emprunt", "he": "מילה שאולה / מתקדם"]
        }
    }
}

struct EnglishSpellingItem {
    let key: String
    let prefix: String
    let missing: String
    let suffix: String
    let distractors: [String]
    let pattern: SpellingPattern
    let level: GameLevel
    let hints: [String: String]?

    var fullWord: String { prefix + missing + suffix }
    var gappedWord: String { "\(prefix)___\(suffix)" }
}

private func spHint(
    _ en: String,
    pl: String,
    de: String,
    es: String,
    fr: String,
    he: String
) -> [String: String] {
    [
        "en": en,
        "pl": pl,
        "de": de,
        "es": es,
        "fr": fr,
        "he": he
    ]
}

private func spItem(
    _ key: String,
    _ prefix: String,
    _ missing: String,
    _ suffix: String,
    _ distractors: [String],
    _ pattern: SpellingPattern,
    _ level: GameLevel,
    hints: [String: String]? = nil
) -> EnglishSpellingItem {
    EnglishSpellingItem(
        key: key,
        prefix: prefix,
        missing: missing,
        suffix: suffix,
        distractors: distractors,
        pattern: pattern,
        level: level,
        hints: hints
    )
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func spellLangCode() -> String {
        let code = Locale.preferredLanguages.first?.lowercased() ?? "en"
        for lang in ["pl", "de", "es", "fr", "he", "en"] {
            if code.hasPrefix(lang) { return lang }
        }
        return "en"
    }

    private func spellLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    func localizedSpellingPattern(_ pattern: SpellingPattern) -> String {
        let lang = spellLangCode()
        return pattern.names[lang] ?? pattern.names["en"] ?? pattern.rawValue
    }

    func localizedSpellingHint(for item: EnglishSpellingItem) -> String? {
        guard let hints = item.hints else { return nil }
        let lang = spellLangCode()
        return hints[lang] ?? hints["en"]
    }

    func localizedSpellingDetails(for item: EnglishSpellingItem) -> [String] {
        var details = [
            "\(item.gappedWord) → \(item.missing)",
            localizedSpellingPattern(item.pattern)
        ]
        if let hint = localizedSpellingHint(for: item) {
            details.append(hint)
        }
        return details
    }

    // MARK: - Curated Catalog (120 Words: 20 per Level)

    private static let englishSpellingCatalog: [EnglishSpellingItem] = [
        // ── Beginner (20 words — everyday double consonants, with 6-language hints) ──
        spItem("spell_apple", "a", "pp", "le", ["p", "pb", "bp"], .doubleConsonant, .beginner,
               hints: spHint("Sweet orchard fruit", pl: "Jabłko", de: "Apfel", es: "Manzana", fr: "Pomme", he: "תפוח")),
        spItem("spell_happy", "ha", "pp", "y", ["p", "bb", "b"], .doubleConsonant, .beginner,
               hints: spHint("Feeling joyful", pl: "Szczęśliwy", de: "Glücklich", es: "Feliz", fr: "Heureux", he: "שמח")),
        spItem("spell_summer", "su", "mm", "er", ["m", "nn", "n"], .doubleConsonant, .beginner,
               hints: spHint("Warmest season", pl: "Lato", de: "Sommer", es: "Verano", fr: "Été", he: "קיץ")),
        spItem("spell_kitten", "ki", "tt", "en", ["t", "dd", "d"], .doubleConsonant, .beginner,
               hints: spHint("Young cat", pl: "Kotek", de: "Kätzchen", es: "Gatito", fr: "Chaton", he: "חתלתול")),
        spItem("spell_rabbit", "ra", "bb", "it", ["b", "pp", "p"], .doubleConsonant, .beginner,
               hints: spHint("Long-eared animal", pl: "Królik", de: "Kaninchen", es: "Conejo", fr: "Lapin", he: "ארנב")),
        spItem("spell_butter", "bu", "tt", "er", ["t", "dt", "td"], .doubleConsonant, .beginner,
               hints: spHint("Creamy yellow spread", pl: "Masło", de: "Butter", es: "Mantequilla", fr: "Beurre", he: "חמאה")),
        spItem("spell_yellow", "ye", "ll", "ow", ["l", "rr", "r"], .doubleConsonant, .beginner,
               hints: spHint("Color of the sun", pl: "Żółty", de: "Gelb", es: "Amarillo", fr: "Jaune", he: "צהוב")),
        spItem("spell_hammer", "ha", "mm", "er", ["m", "nn", "n"], .doubleConsonant, .beginner,
               hints: spHint("Tool for hitting nails", pl: "Młotek", de: "Hammer", es: "Martillo", fr: "Marteau", he: "פטיש")),
        spItem("spell_tunnel", "tu", "nn", "el", ["n", "nm", "mn"], .doubleConsonant, .beginner,
               hints: spHint("Passage under a hill", pl: "Tunel", de: "Tunnel", es: "Túnel", fr: "Tunnel", he: "מנהרה")),
        spItem("spell_letter", "le", "tt", "er", ["t", "dd", "d"], .doubleConsonant, .beginner,
               hints: spHint("Written message or ABC", pl: "List / litera", de: "Brief / Buchstabe", es: "Carta / letra", fr: "Lettre", he: "מכתב / אות")),
        spItem("spell_coffee", "co", "ff", "ee", ["f", "vv", "ph"], .doubleConsonant, .beginner,
               hints: spHint("Morning hot drink", pl: "Kawa", de: "Kaffee", es: "Café", fr: "Café", he: "קפה")),
        spItem("spell_pillow", "pi", "ll", "ow", ["l", "rr", "w"], .doubleConsonant, .beginner,
               hints: spHint("Soft cushion for sleeping", pl: "Poduszka", de: "Kissen", es: "Almohada", fr: "Oreiller", he: "כרית")),
        spItem("spell_puppy", "pu", "pp", "y", ["p", "bb", "b"], .doubleConsonant, .beginner,
               hints: spHint("Young dog", pl: "Szczeniak", de: "Welpe", es: "Cachorro", fr: "Chiot", he: "גור כלבים")),
        spItem("spell_soccer", "so", "cc", "er", ["c", "kc", "kk"], .doubleConsonant, .beginner,
               hints: spHint("Football sport", pl: "Piłka nożna", de: "Fußball", es: "Fútbol", fr: "Football", he: "כדורגל")),
        spItem("spell_carrot", "ca", "rr", "ot", ["r", "ll", "tt"], .doubleConsonant, .beginner,
               hints: spHint("Orange root vegetable", pl: "Marchewka", de: "Karotte", es: "Zanahoria", fr: "Carotte", he: "גזר")),
        spItem("spell_bubble", "bu", "bb", "le", ["b", "pp", "p"], .doubleConsonant, .beginner,
               hints: spHint("Floating soap sphere", pl: "Bańka", de: "Seifenblase", es: "Burbuja", fr: "Bulle", he: "בועה")),
        spItem("spell_lesson", "le", "ss", "on", ["s", "zz", "c"], .doubleConsonant, .beginner,
               hints: spHint("Class session at school", pl: "Lekcja", de: "Unterricht", es: "Lección", fr: "Leçon", he: "שיעור")),
        spItem("spell_ribbon", "ri", "bb", "on", ["b", "bp", "pb"], .doubleConsonant, .beginner,
               hints: spHint("Decorative cloth strip", pl: "Wstążka", de: "Band / Schleife", es: "Cinta", fr: "Ruban", he: "סרט")),
        spItem("spell_cotton", "co", "tt", "on", ["t", "dt", "td"], .doubleConsonant, .beginner,
               hints: spHint("Soft white fabric fiber", pl: "Bawełna", de: "Baumwolle", es: "Algodón", fr: "Coton", he: "כותנה")),
        spItem("spell_pepper", "pe", "pp", "er", ["p", "bb", "b"], .doubleConsonant, .beginner,
               hints: spHint("Spicy seasoning", pl: "Pieprz / papryka", de: "Pfeffer", es: "Pimienta", fr: "Poivre", he: "פלפל")),

        // ── Easy (20 words — digraphs, vowel teams & -ck/-ph/-tch, with 6-language hints) ──
        spItem("spell_school", "s", "ch", "ool", ["k", "sh", "sk"], .digraph, .easy,
               hints: spHint("Place to learn", pl: "Szkoła", de: "Schule", es: "Escuela", fr: "École", he: "בית ספר")),
        spItem("spell_friend", "fr", "ie", "nd", ["ei", "ee", "ea"], .vowelTeam, .easy,
               hints: spHint("Someone you like and trust", pl: "Przyjaciel", de: "Freund", es: "Amigo", fr: "Ami", he: "חבר")),
        spItem("spell_bread", "br", "ea", "d", ["ae", "ia", "ei"], .vowelTeam, .easy,
               hints: spHint("Baked food for sandwiches", pl: "Chleb", de: "Brot", es: "Pan", fr: "Pain", he: "לחם")),
        spItem("spell_clock", "clo", "ck", "", ["kk", "kc", "cc"], .digraph, .easy,
               hints: spHint("Shows the time on a wall", pl: "Zegar", de: "Uhr", es: "Reloj", fr: "Horloge", he: "שעון")),
        spItem("spell_kitchen", "ki", "tch", "en", ["ch", "cht", "ts"], .digraph, .easy,
               hints: spHint("Room where food is cooked", pl: "Kuchnia", de: "Küche", es: "Cocina", fr: "Cuisine", he: "מטבח")),
        spItem("spell_weather", "w", "ea", "ther", ["ae", "ee", "ie"], .vowelTeam, .easy,
               hints: spHint("Rain, sun, or wind outside", pl: "Pogoda", de: "Wetter", es: "Tiempo / clima", fr: "Météo", he: "מזג אוויר")),
        spItem("spell_teacher", "t", "ea", "cher", ["ae", "ee", "ie"], .vowelTeam, .easy,
               hints: spHint("Person who teaches class", pl: "Nauczyciel", de: "Lehrer", es: "Profesor", fr: "Professeur", he: "מורה")),
        spItem("spell_dolphin", "dol", "ph", "in", ["f", "ff", "gh"], .digraph, .easy,
               hints: spHint("Smart sea mammal", pl: "Delfin", de: "Delfin", es: "Delfín", fr: "Dauphin", he: "דולפין")),
        spItem("spell_elephant", "ele", "ph", "ant", ["f", "ff", "gh"], .digraph, .easy,
               hints: spHint("Huge animal with a trunk", pl: "Słoń", de: "Elefant", es: "Elefante", fr: "Éléphant", he: "פיל")),
        spItem("spell_breakfast", "br", "ea", "kfast", ["ee", "ae", "ei"], .vowelTeam, .easy,
               hints: spHint("First meal of the day", pl: "Śniadanie", de: "Frühstück", es: "Desayuno", fr: "Petit-déjeuner", he: "ארוחת בוקר")),
        spItem("spell_picture", "pi", "ct", "ure", ["kt", "cc", "tk"], .digraph, .easy,
               hints: spHint("Photo or drawing", pl: "Obraz / zdjęcie", de: "Bild", es: "Imagen / foto", fr: "Image", he: "תמונה")),
        spItem("spell_window", "wind", "ow", "", ["ou", "oe", "aw"], .vowelTeam, .easy,
               hints: spHint("Glass opening in a wall", pl: "Okno", de: "Fenster", es: "Ventana", fr: "Fenêtre", he: "חלון")),
        spItem("spell_garden", "g", "ar", "den", ["er", "or", "ur"], .vowelTeam, .easy,
               hints: spHint("Place with flowers and plants", pl: "Ogród", de: "Garten", es: "Jardín", fr: "Jardin", he: "גינה")),
        spItem("spell_mirror", "mi", "rr", "or", ["r", "ll", "nn"], .doubleConsonant, .easy,
               hints: spHint("Glass that reflects your face", pl: "Lustro", de: "Spiegel", es: "Espejo", fr: "Miroir", he: "מראה")),
        spItem("spell_bottle", "bo", "tt", "le", ["t", "dt", "td"], .doubleConsonant, .easy,
               hints: spHint("Container for water or juice", pl: "Butelka", de: "Flasche", es: "Botella", fr: "Bouteille", he: "בקבוק")),
        spItem("spell_turtle", "t", "ur", "tle", ["er", "ir", "or"], .vowelTeam, .easy,
               hints: spHint("Reptile with a hard shell", pl: "Żółw", de: "Schildkröte", es: "Tortuga", fr: "Tortue", he: "צב")),
        spItem("spell_purple", "p", "ur", "ple", ["er", "ir", "or"], .vowelTeam, .easy,
               hints: spHint("Color mixing red and blue", pl: "Fioletowy", de: "Lila", es: "Morado", fr: "Violet", he: "סגול")),
        spItem("spell_orange", "oran", "ge", "", ["je", "dge", "j"], .digraph, .easy,
               hints: spHint("Citrus fruit and bright color", pl: "Pomarańcza", de: "Orange", es: "Naranja", fr: "Orange", he: "תפוז / כתום")),
        spItem("spell_pencil", "pen", "ci", "l", ["si", "cy", "sy"], .digraph, .easy,
               hints: spHint("Tool for writing with graphite", pl: "Ołówek", de: "Bleistift", es: "Lápiz", fr: "Crayon", he: "עיפרון")),
        spItem("spell_pocket", "po", "ck", "et", ["kk", "cc", "kc"], .digraph, .easy,
               hints: spHint("Small pouch inside clothes", pl: "Kieszeń", de: "Tasche", es: "Bolsillo", fr: "Poche", he: "כיס")),

        // ── Medium (20 words — silent letters, NO hints) ──
        spItem("spell_knife", "", "kn", "ife", ["gn", "pn", "cn"], .silentLetter, .medium),
        spItem("spell_island", "i", "sl", "and", ["l", "ll", "zl"], .silentLetter, .medium),
        spItem("spell_castle", "ca", "st", "le", ["s", "ss", "sc"], .silentLetter, .medium),
        spItem("spell_listen", "li", "st", "en", ["s", "ss", "sc"], .silentLetter, .medium),
        spItem("spell_honest", "", "h", "onest", ["wh", "gh", "ph"], .silentLetter, .medium),
        spItem("spell_autumn", "autu", "mn", "", ["m", "mm", "nm"], .silentLetter, .medium),
        spItem("spell_climb", "cli", "mb", "", ["m", "mm", "bm"], .silentLetter, .medium),
        spItem("spell_thumb", "thu", "mb", "", ["m", "mm", "bm"], .silentLetter, .medium),
        spItem("spell_write", "", "wr", "ite", ["vr", "rw", "vw"], .silentLetter, .medium),
        spItem("spell_wrong", "", "wr", "ong", ["rw", "vr", "vw"], .silentLetter, .medium),
        spItem("spell_bridge", "bri", "dg", "e", ["g", "j", "gg"], .silentLetter, .medium),
        spItem("spell_fridge", "fri", "dg", "e", ["g", "j", "gg"], .silentLetter, .medium),
        spItem("spell_caught", "cau", "gh", "t", ["g", "f", "ph"], .silentLetter, .medium),
        spItem("spell_daughter", "dau", "gh", "ter", ["f", "ff", "ch"], .silentLetter, .medium),
        spItem("spell_knuckle", "", "kn", "uckle", ["n", "gn", "pn"], .silentLetter, .medium),
        spItem("spell_whistle", "whi", "st", "le", ["s", "sc", "zc"], .silentLetter, .medium),
        spItem("spell_answer", "an", "sw", "er", ["zw", "ws", "sz"], .silentLetter, .medium),
        spItem("spell_column", "colu", "mn", "", ["m", "mm", "nm"], .silentLetter, .medium),
        spItem("spell_scissors", "", "sc", "issors", ["s", "sk", "cs"], .silentLetter, .medium),
        spItem("spell_muscle", "mu", "sc", "le", ["s", "ss", "cs"], .silentLetter, .medium),

        // ── Hard (20 words — ie/ei rules, -eau-, dropped syllables, NO hints) ──
        spItem("spell_receive", "rec", "ei", "ve", ["ie", "ee", "ea"], .ieEiRule, .hard),
        spItem("spell_believe", "bel", "ie", "ve", ["ei", "ee", "ae"], .ieEiRule, .hard),
        spItem("spell_achieve", "ach", "ie", "ve", ["ei", "ee", "ea"], .ieEiRule, .hard),
        spItem("spell_ceiling", "c", "ei", "ling", ["ie", "ee", "ea"], .ieEiRule, .hard),
        spItem("spell_foreign", "for", "ei", "gn", ["ie", "ee", "ai"], .ieEiRule, .hard),
        spItem("spell_height", "h", "ei", "ght", ["ie", "ai", "ee"], .ieEiRule, .hard),
        spItem("spell_neighbor", "n", "ei", "ghbor", ["ie", "ai", "ey"], .ieEiRule, .hard),
        spItem("spell_beautiful", "b", "eau", "tiful", ["eu", "ua", "ue"], .vowelTeam, .hard),
        spItem("spell_language", "lang", "ua", "ge", ["au", "a", "ue"], .trickyEnding, .hard),
        spItem("spell_february", "Feb", "ru", "ary", ["u", "ur", "er"], .trickyEnding, .hard),
        spItem("spell_library", "lib", "ra", "ry", ["a", "er", "ar"], .trickyEnding, .hard),
        spItem("spell_separate", "sep", "ar", "ate", ["er", "or", "ur"], .trickyEnding, .hard),
        spItem("spell_calendar", "cal", "en", "dar", ["an", "in", "on"], .trickyEnding, .hard),
        spItem("spell_tomorrow", "tomo", "rr", "ow", ["r", "ll", "nn"], .doubleConsonant, .hard),
        spItem("spell_surprise", "su", "rp", "rise", ["p", "pr", "rr"], .trickyEnding, .hard),
        spItem("spell_business", "b", "us", "iness", ["iz", "uz", "ys"], .trickyEnding, .hard),
        spItem("spell_stomach", "stoma", "ch", "", ["k", "ck", "kh"], .digraph, .hard),
        spItem("spell_schedule", "", "sch", "edule", ["sk", "sh", "sc"], .digraph, .hard),
        spItem("spell_bicycle", "bi", "cy", "cle", ["si", "sy", "ci"], .trickyEnding, .hard),
        spItem("spell_journey", "j", "our", "ney", ["er", "ur", "or"], .vowelTeam, .hard),

        // ── Ultimate (20 words — classic adult traps, NO hints) ──
        spItem("spell_necessary", "nece", "ss", "ary", ["s", "cc", "zz"], .doubleConsonant, .ultimate),
        spItem("spell_definitely", "def", "in", "itely", ["an", "en", "un"], .trickyEnding, .ultimate),
        spItem("spell_accommodate", "a", "cc", "ommodate", ["c", "ck", "kk"], .doubleConsonant, .ultimate),
        spItem("spell_embarrass", "emba", "rr", "ass", ["r", "ll", "nn"], .doubleConsonant, .ultimate),
        spItem("spell_recommend", "reco", "mm", "end", ["m", "nn", "nm"], .doubleConsonant, .ultimate),
        spItem("spell_committee", "co", "mm", "ittee", ["m", "nn", "nm"], .doubleConsonant, .ultimate),
        spItem("spell_millennium", "mille", "nn", "ium", ["n", "mm", "nm"], .doubleConsonant, .ultimate),
        spItem("spell_occurrence", "occu", "rr", "ence", ["r", "ll", "nn"], .doubleConsonant, .ultimate),
        spItem("spell_privilege", "priv", "il", "ege", ["el", "al", "yl"], .trickyEnding, .ultimate),
        spItem("spell_rhythm", "r", "hy", "thm", ["yh", "y", "i"], .silentLetter, .ultimate),
        spItem("spell_vacuum", "vac", "uu", "m", ["u", "cc", "oo"], .vowelTeam, .ultimate),
        spItem("spell_broccoli", "bro", "cc", "oli", ["c", "ck", "kk"], .doubleConsonant, .ultimate),
        spItem("spell_cinnamon", "ci", "nn", "amon", ["n", "mm", "nm"], .doubleConsonant, .ultimate),
        spItem("spell_parallel", "para", "ll", "el", ["l", "rr", "rl"], .doubleConsonant, .ultimate),
        spItem("spell_guarantee", "g", "ua", "rantee", ["au", "a", "ue"], .vowelTeam, .ultimate),
        spItem("spell_maintenance", "main", "te", "nance", ["ta", "ti", "to"], .trickyEnding, .ultimate),
        spItem("spell_restaurant", "rest", "au", "rant", ["ua", "o", "aw"], .vowelTeam, .ultimate),
        spItem("spell_questionnaire", "questio", "nn", "aire", ["n", "mm", "nm"], .doubleConsonant, .ultimate),
        spItem("spell_independent", "independ", "ent", "", ["ant", "int", "unt"], .trickyEnding, .ultimate),
        spItem("spell_disappear", "disa", "pp", "ear", ["p", "bb", "dp"], .doubleConsonant, .ultimate),

        // ── Godlike (20 words — spelling-bee & loanwords, NO hints) ──
        spItem("spell_entrepreneur", "entrepren", "eu", "r", ["ue", "oo", "ui"], .loanword, .godlike),
        spItem("spell_liaison", "l", "ia", "ison", ["ai", "ea", "ie"], .loanword, .godlike),
        spItem("spell_pharaoh", "phar", "ao", "h", ["oa", "ae", "ea"], .loanword, .godlike),
        spItem("spell_bureaucracy", "bur", "eau", "cracy", ["eu", "ua", "ue"], .loanword, .godlike),
        spItem("spell_conscientious", "con", "sci", "entious", ["si", "ci", "shi"], .loanword, .godlike),
        spItem("spell_surveillance", "survei", "ll", "ance", ["l", "rl", "rr"], .loanword, .godlike),
        spItem("spell_chauffeur", "ch", "au", "ffeur", ["o", "ou", "ua"], .loanword, .godlike),
        spItem("spell_silhouette", "sil", "hou", "ette", ["ou", "u", "eu"], .loanword, .godlike),
        spItem("spell_pneumonia", "", "pn", "eumonia", ["n", "gn", "kn"], .loanword, .godlike),
        spItem("spell_fluorescent", "fl", "uo", "rescent", ["ou", "u", "eu"], .loanword, .godlike),
        spItem("spell_idiosyncrasy", "idiosyn", "cr", "asy", ["kr", "gr", "sc"], .loanword, .godlike),
        spItem("spell_mischievous", "misch", "ie", "vous", ["ei", "i", "ea"], .ieEiRule, .godlike),
        spItem("spell_sacrilegious", "sacri", "leg", "ious", ["lig", "ligj", "lej"], .loanword, .godlike),
        spItem("spell_supersede", "super", "s", "ede", ["c", "sc", "z"], .loanword, .godlike),
        spItem("spell_acquiesce", "ac", "qu", "iesce", ["kw", "cu", "q"], .loanword, .godlike),
        spItem("spell_camaraderie", "camar", "ad", "erie", ["ed", "at", "id"], .loanword, .godlike),
        spItem("spell_maneuver", "man", "eu", "ver", ["ue", "oo", "ui"], .loanword, .godlike),
        spItem("spell_renaissance", "renai", "ss", "ance", ["s", "cc", "zz"], .loanword, .godlike),
        spItem("spell_hemorrhage", "hemo", "rr", "hage", ["r", "ll", "rh"], .loanword, .godlike),
        spItem("spell_onomatopoeia", "onomatop", "oei", "a", ["eoi", "oie", "ei"], .loanword, .godlike)
    ]

    // MARK: - Pools & Generators

    var allEnglishSpellingItems: [EnglishSpellingItem] { Self.englishSpellingCatalog }

    func englishSpellingPool(for level: GameLevel) -> [EnglishSpellingItem] {
        Self.englishSpellingCatalog.filter { $0.level == level }
    }

    private func spellingMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 14
        case .easy: return 14
        case .medium: return 15
        case .hard: return 15
        case .ultimate: return 16
        case .godlike: return 18
        }
    }

    func generateEnglishSpelling(level: GameLevel, maxTime: Double) -> Question {
        let pool = englishSpellingPool(for: level)
        guard let item = pool.randomElement() ?? Self.englishSpellingCatalog.first else {
            return Question(
                text: "\u{2066}a___le\u{2069}",
                subtext: "Choose the missing letters",
                options: ["pp", "p", "b", "bb"],
                correctIndex: 0,
                maxTime: maxTime
            )
        }
        return makeEnglishSpellingQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeEnglishSpellingQuestion(from item: EnglishSpellingItem, level: GameLevel, maxTime: Double) -> Question {
        var opts = [item.missing] + item.distractors
        opts.shuffle()

        let subtext: String
        if (level == .beginner || level == .easy), let hint = localizedSpellingHint(for: item) {
            subtext = hint
        } else {
            subtext = spellLocalized("spelling_subtext_choose", fallback: "Choose the missing letters")
        }

        return Question(
            itemKey: item.key,
            text: "\u{2066}\(item.gappedWord)\u{2069}",
            subtext: subtext,
            options: opts,
            correctIndex: opts.firstIndex(of: item.missing) ?? 0,
            maxTime: spellingMaxTime(for: level),
            promptImageCaption: item.fullWord,
            audioPrompt: .speech(text: item.fullWord, languageCode: "en-US", rate: 0.44),
            autoPlayAudioPrompt: false
        )
    }
}
