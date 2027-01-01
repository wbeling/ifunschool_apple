import Foundation

// MARK: - Game 74: Musical Instruments & Families (100 Items)

enum InstrumentFamily: String, CaseIterable, Equatable {
    case strings
    case woodwinds
    case brass
    case percussion
    case keyboard

    var names: [String: String] {
        switch self {
        case .strings:
            return ["en": "Strings", "pl": "Strunowe", "de": "Saiteninstrumente", "es": "Cuerda", "fr": "Cordes", "he": "כלי מיתר"]
        case .woodwinds:
            return ["en": "Woodwinds", "pl": "Dęte drewniane", "de": "Holzblasinstrumente", "es": "Viento madera", "fr": "Bois", "he": "כלי נשיפה מעץ"]
        case .brass:
            return ["en": "Brass", "pl": "Dęte blaszane", "de": "Blechblasinstrumente", "es": "Viento metal", "fr": "Cuivres", "he": "כלי נשיפה ממתכת"]
        case .percussion:
            return ["en": "Percussion", "pl": "Perkusyjne", "de": "Schlaginstrumente", "es": "Percusión", "fr": "Percussions", "he": "כלי הקשה"]
        case .keyboard:
            return ["en": "Keyboard & Free-Reed", "pl": "Klawiszowe i stroikowe", "de": "Tasten & Handzuginstr.", "es": "Teclado y lengüeta libre", "fr": "Claviers et anches libres", "he": "מקלדת ועלעלים חופשיים"]
        }
    }
}

enum InstrumentMechanism: String, CaseIterable, Equatable {
    case bowedStrings
    case pluckedStrings
    case fluteAirJet
    case singleReed
    case doubleReed
    case lipVibrated
    case pitchedPercussion
    case unpitchedPercussion
    case struckKeyboard
    case pluckedKeyboard
    case pipeOrFreeReed
    case electronicKeyboard

    var names: [String: String] {
        switch self {
        case .bowedStrings:
            return ["en": "Bowed Strings", "pl": "Smyczkowe", "de": "Streichinstrument", "es": "Cuerda frotada", "fr": "Cordes frottées", "he": "כלי קשת"]
        case .pluckedStrings:
            return ["en": "Plucked Strings", "pl": "Szarpane", "de": "Zupfinstrument", "es": "Cuerda pulsada", "fr": "Cordes pincées", "he": "מיתרים פרוטים"]
        case .fluteAirJet:
            return ["en": "Air-Jet Flute", "pl": "Flet (krawędziowe)", "de": "Flöte (Anblaskante)", "es": "Flauta (bisel)", "fr": "Flûte (biseau)", "he": "חליל (סילון אוויר)"]
        case .singleReed:
            return ["en": "Single-Reed Woodwind", "pl": "Stroik pojedynczy", "de": "Einfachrohrblatt", "es": "Lengüeta simple", "fr": "Anche simple", "he": "לשונית בודדת"]
        case .doubleReed:
            return ["en": "Double-Reed Woodwind", "pl": "Stroik podwójny", "de": "Doppelrohrblatt", "es": "Doble lengüeta", "fr": "Anche double", "he": "לשונית כפולה"]
        case .lipVibrated:
            return ["en": "Lip-Vibrated Brass", "pl": "Ustnik kielichowy", "de": "Lippenvibrationsinstr.", "es": "Vibración de labios", "fr": "Embouchure (lèvres)", "he": "רטט שפתיים"]
        case .pitchedPercussion:
            return ["en": "Pitched Percussion", "pl": "Perkusja melodyczna", "de": "Bestimmte Tonhöhe", "es": "Percusión afinada", "fr": "Percussion mélodique", "he": "הקשה מלודית"]
        case .unpitchedPercussion:
            return ["en": "Unpitched Percussion", "pl": "Perkusja niemelodyczna", "de": "Unbestimmte Tonhöhe", "es": "Percusión no afinada", "fr": "Percussion non mélodique", "he": "הקשה ללא גובה צליל"]
        case .struckKeyboard:
            return ["en": "Struck-String Keyboard", "pl": "Klawiszowe młoteczkowe", "de": "Hammerklavier", "es": "Teclado de cuerda percutida", "fr": "Clavier à cordes frappées", "he": "מקלדת מיתרים מוכים"]
        case .pluckedKeyboard:
            return ["en": "Plucked-String Keyboard", "pl": "Klawiszowe szarpane", "de": "Zupftasteninstrument", "es": "Teclado de cuerda pulsada", "fr": "Clavier à cordes pincées", "he": "מקלדת מיתרים פרוטים"]
        case .pipeOrFreeReed:
            return ["en": "Pipe / Free-Reed", "pl": "Piszczałkowe / stroik wolny", "de": "Pfeife / Durchschlagzunge", "es": "Tubos / lengüeta libre", "fr": "Tuyaux / anche libre", "he": "עוגב / לשונית חופשית"]
        case .electronicKeyboard:
            return ["en": "Electronic Keyboard", "pl": "Klawiszowe elektroniczne", "de": "Elektronische Taste", "es": "Teclado electrónico", "fr": "Clavier électronique", "he": "מקלדת אלקטרונית"]
        }
    }
}

enum HornbostelSachsClass: String, CaseIterable, Equatable {
    case chordophone
    case aerophone
    case membranophone
    case idiophone
    case electrophone

    var names: [String: String] {
        switch self {
        case .chordophone:
            return ["en": "Chordophone", "pl": "Chordofon", "de": "Chordophon", "es": "Cordófono", "fr": "Cordophone", "he": "כורדופון"]
        case .aerophone:
            return ["en": "Aerophone", "pl": "Aerofon", "de": "Aerophon", "es": "Aerófono", "fr": "Aérophone", "he": "אארופון"]
        case .membranophone:
            return ["en": "Membranophone", "pl": "Membranofon", "de": "Membranophon", "es": "Membranófono", "fr": "Membranophone", "he": "ממברנופון"]
        case .idiophone:
            return ["en": "Idiophone", "pl": "Idiofon", "de": "Idiophon", "es": "Idiófono", "fr": "Idiophone", "he": "אידיופון"]
        case .electrophone:
            return ["en": "Electrophone", "pl": "Elektrofon", "de": "Elektrophon", "es": "Electrófono", "fr": "Électrophone", "he": "אלקטרופון"]
        }
    }
}

enum InstrumentOrigin: String, CaseIterable, Equatable {
    case europe
    case eastAsia
    case southAsia
    case middleEast
    case africa
    case americas
    case oceania
    case global

    var names: [String: String] {
        switch self {
        case .europe:
            return ["en": "Europe", "pl": "Europa", "de": "Europa", "es": "Europa", "fr": "Europe", "he": "אירופה"]
        case .eastAsia:
            return ["en": "East Asia", "pl": "Azja Wschodnia", "de": "Ostasien", "es": "Asia Oriental", "fr": "Asie de l’Est", "he": "מזרח אסיה"]
        case .southAsia:
            return ["en": "South Asia", "pl": "Azja Południowa", "de": "Südasien", "es": "Asia del Sur", "fr": "Asie du Sud", "he": "דרום אסיה"]
        case .middleEast:
            return ["en": "Middle East", "pl": "Bliski Wschód", "de": "Naher Osten", "es": "Oriente Medio", "fr": "Moyen-Orient", "he": "המזרח התיכון"]
        case .africa:
            return ["en": "Africa", "pl": "Afryka", "de": "Afrika", "es": "África", "fr": "Afrique", "he": "אפריקה"]
        case .americas:
            return ["en": "Americas", "pl": "Ameryki", "de": "Amerika", "es": "Américas", "fr": "Amériques", "he": "אמריקה"]
        case .oceania:
            return ["en": "Oceania", "pl": "Oceania", "de": "Ozeanien", "es": "Oceanía", "fr": "Océanie", "he": "אוקיאניה"]
        case .global:
            return ["en": "Ancient / Global", "pl": "Starożytne / świat", "de": "Antike / Weltweit", "es": "Antiguo / Global", "fr": "Antique / Mondial", "he": "עתיק / עולמי"]
        }
    }
}

struct MusicalInstrumentItem {
    let key: String
    let names: [String: String]
    let family: InstrumentFamily
    let mechanism: InstrumentMechanism
    let hsClass: HornbostelSachsClass
    let origin: InstrumentOrigin
    let levels: Set<GameLevel>
    let isTrapDecoyFor: Set<InstrumentFamily>
}

private func instName(
    _ en: String,
    pl: String? = nil,
    de: String? = nil,
    es: String? = nil,
    fr: String? = nil,
    he: String? = nil
) -> [String: String] {
    [
        "en": en,
        "pl": pl ?? en,
        "de": de ?? en,
        "es": es ?? en,
        "fr": fr ?? en,
        "he": he ?? en
    ]
}

private func instItem(
    _ key: String,
    _ en: String,
    _ family: InstrumentFamily,
    _ mechanism: InstrumentMechanism,
    _ hs: HornbostelSachsClass,
    _ origin: InstrumentOrigin,
    _ levels: Set<GameLevel>,
    traps: Set<InstrumentFamily> = [],
    pl: String? = nil,
    de: String? = nil,
    es: String? = nil,
    fr: String? = nil,
    he: String? = nil
) -> MusicalInstrumentItem {
    MusicalInstrumentItem(
        key: key,
        names: instName(en, pl: pl, de: de, es: es, fr: fr, he: he),
        family: family,
        mechanism: mechanism,
        hsClass: hs,
        origin: origin,
        levels: levels,
        isTrapDecoyFor: traps
    )
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func instLangCode() -> String {
        let code = Locale.preferredLanguages.first?.lowercased() ?? "en"
        for lang in ["pl", "de", "es", "fr", "he", "en"] {
            if code.hasPrefix(lang) { return lang }
        }
        return "en"
    }

    private func instLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    private func instFormat(_ key: String, fallback: String, _ args: CVarArg...) -> String {
        let template = instLocalized(key, fallback: fallback)
        return String(format: template, arguments: args)
    }

    func localizedInstrumentName(for item: MusicalInstrumentItem) -> String {
        let lang = instLangCode()
        return item.names[lang] ?? item.names["en"] ?? item.key
    }

    func localizedInstrumentFamily(_ family: InstrumentFamily) -> String {
        let lang = instLangCode()
        return family.names[lang] ?? family.names["en"] ?? family.rawValue
    }

    func localizedInstrumentFamily(for item: MusicalInstrumentItem) -> String {
        localizedInstrumentFamily(item.family)
    }

    func localizedInstrumentMechanism(_ mechanism: InstrumentMechanism) -> String {
        let lang = instLangCode()
        return mechanism.names[lang] ?? mechanism.names["en"] ?? mechanism.rawValue
    }

    func localizedHornbostelSachs(_ hs: HornbostelSachsClass) -> String {
        let lang = instLangCode()
        return hs.names[lang] ?? hs.names["en"] ?? hs.rawValue
    }

    func localizedInstrumentOrigin(_ origin: InstrumentOrigin) -> String {
        let lang = instLangCode()
        return origin.names[lang] ?? origin.names["en"] ?? origin.rawValue
    }

    func localizedInstrumentDetails(for item: MusicalInstrumentItem) -> [String] {
        [
            localizedInstrumentMechanism(item.mechanism),
            localizedHornbostelSachs(item.hsClass),
            localizedInstrumentOrigin(item.origin)
        ]
    }

    // MARK: - Curated Catalog (100 Instruments: 28 Strings, 22 Woodwinds, 14 Brass, 24 Percussion, 12 Keyboard & Free-Reed)

    private static let musicalInstrumentsCatalog: [MusicalInstrumentItem] = [
        // ── Strings (28) ───────────────────────────────────────────────────────
        instItem("inst_violin", "Violin", .strings, .bowedStrings, .chordophone, .europe, [.beginner, .easy],
                 pl: "Skrzypce", de: "Violine", es: "Violín", fr: "Violon", he: "כינור"),
        instItem("inst_viola", "Viola", .strings, .bowedStrings, .chordophone, .europe, [.easy, .medium],
                 pl: "Altówka", de: "Bratsche", es: "Viola", fr: "Alto", he: "ויולה"),
        instItem("inst_cello", "Cello", .strings, .bowedStrings, .chordophone, .europe, [.beginner, .easy],
                 pl: "Wiolonczela", de: "Violoncello", es: "Violonchelo", fr: "Violoncelle", he: "צ׳לו"),
        instItem("inst_double_bass", "Double Bass", .strings, .bowedStrings, .chordophone, .europe, [.easy, .medium],
                 pl: "Kontrabas", de: "Kontrabass", es: "Contrabajo", fr: "Contrebasse", he: "קונטרבס"),
        instItem("inst_harp", "Harp", .strings, .pluckedStrings, .chordophone, .global, [.beginner, .easy],
                 pl: "Harfa", de: "Harfe", es: "Arpa", fr: "Harpe", he: "נבל"),
        instItem("inst_classical_guitar", "Classical Guitar", .strings, .pluckedStrings, .chordophone, .europe, [.beginner, .easy],
                 pl: "Gitara klasyczna", de: "Konzertgitarre", es: "Guitarra clásica", fr: "Guitare classique", he: "גיטרה קלאסית"),
        instItem("inst_electric_guitar", "Electric Guitar", .strings, .pluckedStrings, .electrophone, .americas, [.beginner, .easy],
                 pl: "Gitara elektryczna", de: "E-Gitarre", es: "Guitarra eléctrica", fr: "Guitare électrique", he: "גיטרה חשמלית"),
        instItem("inst_bass_guitar", "Bass Guitar", .strings, .pluckedStrings, .electrophone, .americas, [.easy, .medium],
                 pl: "Gitara basowa", de: "E-Bass", es: "Bajo eléctrico", fr: "Guitare basse", he: "גיטרה בס"),
        instItem("inst_ukulele", "Ukulele", .strings, .pluckedStrings, .chordophone, .oceania, [.beginner, .easy],
                 pl: "Ukulele", de: "Ukulele", es: "Ukelele", fr: "Ukulélé", he: "יוקולילי"),
        instItem("inst_banjo", "Banjo", .strings, .pluckedStrings, .chordophone, .americas, [.beginner, .easy],
                 pl: "Banjo", de: "Banjo", es: "Banjo", fr: "Banjo", he: "בנג׳ו"),
        instItem("inst_mandolin", "Mandolin", .strings, .pluckedStrings, .chordophone, .europe, [.easy, .medium],
                 pl: "Mandolina", de: "Mandoline", es: "Mandolina", fr: "Mandoline", he: "מנדולינה"),
        instItem("inst_lute", "Lute", .strings, .pluckedStrings, .chordophone, .europe, [.medium, .hard],
                 pl: "Lutnia", de: "Laute", es: "Laúd", fr: "Luth", he: "לאוטה"),
        instItem("inst_sitar", "Sitar", .strings, .pluckedStrings, .chordophone, .southAsia, [.medium, .hard],
                 pl: "Sitar", de: "Sitar", es: "Sitar", fr: "Sitar", he: "סיטאר"),
        instItem("inst_balalaika", "Balalaika", .strings, .pluckedStrings, .chordophone, .europe, [.medium, .hard],
                 pl: "Bałałajka", de: "Balalaika", es: "Balalaika", fr: "Balalaïka", he: "בללייקה"),
        instItem("inst_koto", "Koto", .strings, .pluckedStrings, .chordophone, .eastAsia, [.hard, .ultimate],
                 pl: "Koto", de: "Koto", es: "Koto", fr: "Koto", he: "קוטו"),
        instItem("inst_erhu", "Erhu", .strings, .bowedStrings, .chordophone, .eastAsia, [.hard, .ultimate],
                 pl: "Erhu", de: "Erhu", es: "Erhu", fr: "Erhu", he: "ארהו"),
        instItem("inst_oud", "Oud", .strings, .pluckedStrings, .chordophone, .middleEast, [.hard, .ultimate],
                 pl: "Ud", de: "Oud", es: "Laúd árabe", fr: "Oud", he: "עוד"),
        instItem("inst_shamisen", "Shamisen", .strings, .pluckedStrings, .chordophone, .eastAsia, [.hard, .ultimate],
                 pl: "Shamisen", de: "Shamisen", es: "Shamisen", fr: "Shamisen", he: "שמיסן"),
        instItem("inst_guzheng", "Guzheng", .strings, .pluckedStrings, .chordophone, .eastAsia, [.hard, .ultimate, .godlike],
                 pl: "Guzheng", de: "Guzheng", es: "Guzheng", fr: "Guzheng", he: "גוז׳נג"),
        instItem("inst_bouzouki", "Bouzouki", .strings, .pluckedStrings, .chordophone, .europe, [.hard, .ultimate],
                 pl: "Buzuki", de: "Bouzouki", es: "Buzuki", fr: "Bouzouki", he: "בוזוקי"),
        instItem("inst_zither", "Zither", .strings, .pluckedStrings, .chordophone, .europe, [.hard, .godlike],
                 pl: "Cytra", de: "Zither", es: "Cítara", fr: "Cithare", he: "ציתר"),
        instItem("inst_dulcimer", "Dulcimer", .strings, .pluckedStrings, .chordophone, .americas, [.ultimate, .godlike],
                 pl: "Cymbały", de: "Hackbrett", es: "Dulcémele", fr: "Tympanon", he: "דולצימר"),
        instItem("inst_lyre", "Lyre", .strings, .pluckedStrings, .chordophone, .global, [.medium, .godlike],
                 pl: "Lira", de: "Leier", es: "Lira", fr: "Lyre", he: "לירה"),
        instItem("inst_hurdy_gurdy", "Hurdy-Gurdy", .strings, .bowedStrings, .chordophone, .europe, [.hard, .ultimate, .godlike],
                 pl: "Lira korbowa", de: "Drehleier", es: "Zanfona", fr: "Vielle à roue", he: "הרדי-גרדי"),
        instItem("inst_charango", "Charango", .strings, .pluckedStrings, .chordophone, .americas, [.ultimate, .godlike],
                 pl: "Charango", de: "Charango", es: "Charango", fr: "Charango", he: "צ׳ראנגו"),
        instItem("inst_baglama", "Bağlama (Saz)", .strings, .pluckedStrings, .chordophone, .middleEast, [.ultimate, .godlike],
                 pl: "Baglama (Saz)", de: "Bağlama (Saz)", es: "Bağlama (Saz)", fr: "Bağlama (Saz)", he: "בגלמה (סאז)"),
        instItem("inst_sarangi", "Sarangi", .strings, .bowedStrings, .chordophone, .southAsia, [.godlike],
                 pl: "Sarangi", de: "Sarangi", es: "Sarangi", fr: "Sarangi", he: "סרנגי"),
        instItem("inst_veena", "Veena", .strings, .pluckedStrings, .chordophone, .southAsia, [.godlike],
                 pl: "Wina", de: "Vina", es: "Vina", fr: "Vînâ", he: "וינה"),

        // ── Woodwinds (22) ─────────────────────────────────────────────────────
        instItem("inst_flute", "Flute", .woodwinds, .fluteAirJet, .aerophone, .global, [.beginner, .easy, .godlike],
                 traps: [.brass],
                 pl: "Flet poprzeczny", de: "Querflöte", es: "Flauta travesera", fr: "Flûte traversière", he: "חליל צד"),
        instItem("inst_piccolo", "Piccolo", .woodwinds, .fluteAirJet, .aerophone, .europe, [.easy, .medium],
                 traps: [.brass],
                 pl: "Flet piccolo", de: "Pikkoloflöte", es: "Flautín", fr: "Piccolo", he: "פיקולו"),
        instItem("inst_recorder", "Recorder", .woodwinds, .fluteAirJet, .aerophone, .europe, [.beginner, .easy],
                 pl: "Flet prosty", de: "Blockflöte", es: "Flauta dulce", fr: "Flûte à bec", he: "חלילית"),
        instItem("inst_clarinet", "Clarinet", .woodwinds, .singleReed, .aerophone, .europe, [.beginner, .easy],
                 pl: "Klarnet", de: "Klarinette", es: "Clarinete", fr: "Clarinette", he: "קלרינט"),
        instItem("inst_bass_clarinet", "Bass Clarinet", .woodwinds, .singleReed, .aerophone, .europe, [.hard, .ultimate],
                 pl: "Klarnet basowy", de: "Bassklarinette", es: "Clarinete bajo", fr: "Clarinette basse", he: "קלרינט בס"),
        instItem("inst_oboe", "Oboe", .woodwinds, .doubleReed, .aerophone, .europe, [.easy, .medium],
                 pl: "Obój", de: "Oboe", es: "Oboe", fr: "Hautbois", he: "אבוב"),
        instItem("inst_english_horn", "English Horn", .woodwinds, .doubleReed, .aerophone, .europe, [.medium, .hard, .godlike],
                 traps: [.brass],
                 pl: "Rożek angielski", de: "Englischhorn", es: "Corno inglés", fr: "Cor anglais", he: "קרן אנגלית"),
        instItem("inst_bassoon", "Bassoon", .woodwinds, .doubleReed, .aerophone, .europe, [.easy, .medium],
                 pl: "Fagot", de: "Fagott", es: "Fagot", fr: "Basson", he: "בסון"),
        instItem("inst_contrabassoon", "Contrabassoon", .woodwinds, .doubleReed, .aerophone, .europe, [.hard, .ultimate, .godlike],
                 pl: "Kontrafagot", de: "Kontrafagott", es: "Contrafagot", fr: "Contrebasson", he: "קונטרבסון"),
        instItem("inst_soprano_sax", "Soprano Saxophone", .woodwinds, .singleReed, .aerophone, .europe, [.medium, .hard],
                 traps: [.brass],
                 pl: "Saksofon sopranowy", de: "Sopransaxophon", es: "Saxofón soprano", fr: "Saxophone soprano", he: "סקסופון סופרן"),
        instItem("inst_alto_sax", "Alto Saxophone", .woodwinds, .singleReed, .aerophone, .europe, [.easy, .medium, .godlike],
                 traps: [.brass],
                 pl: "Saksofon altowy", de: "Altsaxophon", es: "Saxofón alto", fr: "Saxophone alto", he: "סקסופון אלט"),
        instItem("inst_tenor_sax", "Tenor Saxophone", .woodwinds, .singleReed, .aerophone, .europe, [.medium, .hard],
                 traps: [.brass],
                 pl: "Saksofon tenorowy", de: "Tenorsaxophon", es: "Saxofón tenor", fr: "Saxophone ténor", he: "סקסופון טנור"),
        instItem("inst_baritone_sax", "Baritone Saxophone", .woodwinds, .singleReed, .aerophone, .europe, [.medium, .ultimate, .godlike],
                 traps: [.brass],
                 pl: "Saksofon barytonowy", de: "Baritonsaxophon", es: "Saxofón barítono", fr: "Saxophone baryton", he: "סקסופון בריטון"),
        instItem("inst_pan_flute", "Pan Flute", .woodwinds, .fluteAirJet, .aerophone, .global, [.medium, .hard],
                 pl: "Fletnia Pana", de: "Panflöte", es: "Zampoña", fr: "Flûte de Pan", he: "חליל פאן"),
        instItem("inst_ocarina", "Ocarina", .woodwinds, .fluteAirJet, .aerophone, .global, [.medium, .ultimate],
                 pl: "Okaryna", de: "Okarina", es: "Ocarina", fr: "Ocarina", he: "אוקרינה"),
        instItem("inst_bagpipes", "Bagpipes", .woodwinds, .doubleReed, .aerophone, .europe, [.easy, .medium],
                 pl: "Dudy", de: "Dudelsack", es: "Gaita", fr: "Cornemuse", he: "חמת חלילים"),
        instItem("inst_shakuhachi", "Shakuhachi", .woodwinds, .fluteAirJet, .aerophone, .eastAsia, [.hard, .ultimate],
                 pl: "Shakuhachi", de: "Shakuhachi", es: "Shakuhachi", fr: "Shakuhachi", he: "שאקוהאצ׳י"),
        instItem("inst_didgeridoo", "Didgeridoo", .woodwinds, .lipVibrated, .aerophone, .oceania, [.hard, .ultimate, .godlike],
                 traps: [.brass],
                 pl: "Didgeridoo", de: "Didgeridoo", es: "Didgeridoo", fr: "Didgeridoo", he: "דיג׳רידו"),
        instItem("inst_bansuri", "Bansuri", .woodwinds, .fluteAirJet, .aerophone, .southAsia, [.ultimate, .godlike],
                 pl: "Bansuri", de: "Bansuri", es: "Bansuri", fr: "Bansuri", he: "בנסורי"),
        instItem("inst_tin_whistle", "Tin Whistle", .woodwinds, .fluteAirJet, .aerophone, .europe, [.ultimate, .godlike],
                 pl: "Flet blaszany", de: "Tin Whistle", es: "Flauta irlandesa", fr: "Flûte irlandaise", he: "חליל אירי"),
        instItem("inst_shawm", "Shawm", .woodwinds, .doubleReed, .aerophone, .europe, [.godlike],
                 pl: "Szałamaja", de: "Schalmei", es: "Chirimía", fr: "Chalemie", he: "שאוום"),
        instItem("inst_ney", "Ney", .woodwinds, .fluteAirJet, .aerophone, .middleEast, [.ultimate, .godlike],
                 pl: "Nej", de: "Ney", es: "Ney", fr: "Ney", he: "ניי"),

        // ── Brass (14) ─────────────────────────────────────────────────────────
        instItem("inst_trumpet", "Trumpet", .brass, .lipVibrated, .aerophone, .europe, [.beginner, .easy],
                 pl: "Trąbka", de: "Trompete", es: "Trompeta", fr: "Trompette", he: "חצוצרה"),
        instItem("inst_cornet", "Cornet", .brass, .lipVibrated, .aerophone, .europe, [.medium, .hard],
                 pl: "Kornet", de: "Kornett", es: "Corneta", fr: "Cornet à pistons", he: "קורנט"),
        instItem("inst_flugelhorn", "Flugelhorn", .brass, .lipVibrated, .aerophone, .europe, [.hard, .ultimate],
                 pl: "Flugelhorn", de: "Flügelhorn", es: "Fliscorno", fr: "Bugle", he: "פלוגלהורן"),
        instItem("inst_french_horn", "French Horn", .brass, .lipVibrated, .aerophone, .europe, [.easy, .medium, .godlike],
                 traps: [.woodwinds],
                 pl: "Waltornia", de: "Waldhorn", es: "Trompa", fr: "Cor d’harmonie", he: "קרן יער"),
        instItem("inst_trombone", "Trombone", .brass, .lipVibrated, .aerophone, .europe, [.beginner, .easy],
                 pl: "Puzon", de: "Posaune", es: "Trombón", fr: "Trombone", he: "טרומבון"),
        instItem("inst_bass_trombone", "Bass Trombone", .brass, .lipVibrated, .aerophone, .europe, [.ultimate, .godlike],
                 pl: "Puzon basowy", de: "Bassposaune", es: "Trombón bajo", fr: "Trombone basse", he: "טרומבון בס"),
        instItem("inst_tuba", "Tuba", .brass, .lipVibrated, .aerophone, .europe, [.beginner, .easy],
                 pl: "Tuba", de: "Tuba", es: "Tuba", fr: "Tuba", he: "טובה"),
        instItem("inst_euphonium", "Euphonium", .brass, .lipVibrated, .aerophone, .europe, [.medium, .hard],
                 pl: "Eufonium", de: "Euphonium", es: "Bombardino", fr: "Euphonium", he: "יופוניום"),
        instItem("inst_sousaphone", "Sousaphone", .brass, .lipVibrated, .aerophone, .americas, [.hard, .ultimate],
                 pl: "Suzafon", de: "Sousaphon", es: "Sousafón", fr: "Sousaphone", he: "סוזאפון"),
        instItem("inst_bugle", "Bugle", .brass, .lipVibrated, .aerophone, .europe, [.medium, .ultimate],
                 pl: "Sygnałówka", de: "Signalhorn", es: "Clarín", fr: "Clairon", he: "חצוצרת תרועה"),
        instItem("inst_alphorn", "Alphorn", .brass, .lipVibrated, .aerophone, .europe, [.hard, .ultimate, .godlike],
                 traps: [.woodwinds],
                 pl: "Róg alpejski", de: "Alphorn", es: "Trompa alpina", fr: "Cor des Alpes", he: "קרן האלפים"),
        instItem("inst_wagner_tuba", "Wagner Tuba", .brass, .lipVibrated, .aerophone, .europe, [.godlike],
                 pl: "Tuba wagnerowska", de: "Wagnertuba", es: "Tuba wagneriana", fr: "Tuba wagnérien", he: "טובת וגנר"),
        instItem("inst_mellophone", "Mellophone", .brass, .lipVibrated, .aerophone, .americas, [.godlike],
                 pl: "Melofon", de: "Mellophon", es: "Melófono", fr: "Mellophone", he: "מלופון"),
        instItem("inst_shofar", "Shofar", .brass, .lipVibrated, .aerophone, .middleEast, [.ultimate, .godlike],
                 pl: "Szofar", de: "Schofar", es: "Shofar", fr: "Chofar", he: "שופר"),

        // ── Percussion (24) ────────────────────────────────────────────────────
        instItem("inst_snare_drum", "Snare Drum", .percussion, .unpitchedPercussion, .membranophone, .europe, [.beginner, .easy],
                 pl: "Werbel", de: "Kleine Trommel", es: "Caja", fr: "Caisse claire", he: "תוף סנר"),
        instItem("inst_bass_drum", "Bass Drum", .percussion, .unpitchedPercussion, .membranophone, .global, [.beginner, .easy],
                 pl: "Bęben wielki", de: "Große Trommel", es: "Bombo", fr: "Grosse caisse", he: "תוף בס"),
        instItem("inst_timpani", "Timpani", .percussion, .pitchedPercussion, .membranophone, .europe, [.easy, .medium],
                 pl: "Kotły", de: "Pauken", es: "Timbales", fr: "Timbales", he: "טימפני"),
        instItem("inst_cymbals", "Cymbals", .percussion, .unpitchedPercussion, .idiophone, .global, [.beginner, .easy],
                 pl: "Talerze", de: "Becken", es: "Platillos", fr: "Cymbales", he: "מצלתיים"),
        instItem("inst_triangle", "Triangle", .percussion, .unpitchedPercussion, .idiophone, .europe, [.beginner, .easy],
                 pl: "Trójkąt", de: "Triangel", es: "Triángulo", fr: "Triangle", he: "משולש"),
        instItem("inst_tambourine", "Tambourine", .percussion, .unpitchedPercussion, .membranophone, .global, [.beginner, .easy],
                 pl: "Tamburyn", de: "Tamburin", es: "Pandereta", fr: "Tambourin", he: "תוף מרים"),
        instItem("inst_xylophone", "Xylophone", .percussion, .pitchedPercussion, .idiophone, .global, [.beginner, .easy],
                 pl: "Ksylofon", de: "Xylophon", es: "Xilófono", fr: "Xylophone", he: "קסילופון"),
        instItem("inst_marimba", "Marimba", .percussion, .pitchedPercussion, .idiophone, .africa, [.easy, .medium],
                 pl: "Marimba", de: "Marimba", es: "Marimba", fr: "Marimba", he: "מרימבה"),
        instItem("inst_vibraphone", "Vibraphone", .percussion, .pitchedPercussion, .idiophone, .americas, [.medium, .hard],
                 pl: "Wibrafon", de: "Vibraphon", es: "Vibráfono", fr: "Vibraphone", he: "ויברפון"),
        instItem("inst_glockenspiel", "Glockenspiel", .percussion, .pitchedPercussion, .idiophone, .europe, [.easy, .medium],
                 pl: "Dzwonki (Glockenspiel)", de: "Glockenspiel", es: "Lira de láminas", fr: "Glockenspiel", he: "גלוקנשפיל"),
        instItem("inst_tubular_bells", "Tubular Bells", .percussion, .pitchedPercussion, .idiophone, .europe, [.medium, .hard],
                 pl: "Dzwony rurowe", de: "Röhrenglocken", es: "Campanas tubulares", fr: "Cloches tubulaires", he: "פעמונים צינוריים"),
        instItem("inst_celesta", "Celesta", .percussion, .pitchedPercussion, .idiophone, .europe, [.medium, .ultimate, .godlike],
                 traps: [.keyboard],
                 pl: "Czelesta", de: "Celesta", es: "Celesta", fr: "Célesta", he: "צ׳לסטה"),
        instItem("inst_gong", "Gong (Tam-tam)", .percussion, .unpitchedPercussion, .idiophone, .eastAsia, [.medium, .hard],
                 pl: "Gong (Tam-tam)", de: "Gong (Tamtam)", es: "Gong (Tam-tam)", fr: "Gong (Tam-tam)", he: "גונג (טאם-טאם)"),
        instItem("inst_bongos", "Bongos", .percussion, .unpitchedPercussion, .membranophone, .americas, [.beginner, .easy],
                 pl: "Bongosy", de: "Bongos", es: "Bongó", fr: "Bongos", he: "בונגו"),
        instItem("inst_congas", "Congas", .percussion, .unpitchedPercussion, .membranophone, .americas, [.easy, .medium],
                 pl: "Konga", de: "Congas", es: "Congas", fr: "Congas", he: "קונגה"),
        instItem("inst_djembe", "Djembe", .percussion, .unpitchedPercussion, .membranophone, .africa, [.medium, .hard],
                 pl: "Djembe", de: "Djembé", es: "Yembé", fr: "Djembé", he: "ג׳מבה"),
        instItem("inst_cajon", "Cajón", .percussion, .unpitchedPercussion, .idiophone, .americas, [.medium, .hard],
                 pl: "Cajón", de: "Cajón", es: "Cajón", fr: "Cajón", he: "קחון"),
        instItem("inst_steelpan", "Steelpan", .percussion, .pitchedPercussion, .idiophone, .americas, [.medium, .ultimate],
                 pl: "Steelpan", de: "Steelpan", es: "Tambor metálico", fr: "Steel drum", he: "סטילפאן"),
        instItem("inst_tabla", "Tabla", .percussion, .pitchedPercussion, .membranophone, .southAsia, [.hard, .ultimate],
                 pl: "Tabla", de: "Tabla", es: "Tabla", fr: "Tabla", he: "טאבלה"),
        instItem("inst_castanets", "Castanets", .percussion, .unpitchedPercussion, .idiophone, .europe, [.easy, .medium],
                 pl: "Kastaniety", de: "Kastagnetten", es: "Castañuelas", fr: "Castagnettes", he: "קסטנייטות"),
        instItem("inst_maracas", "Maracas", .percussion, .unpitchedPercussion, .idiophone, .americas, [.easy, .medium],
                 pl: "Marakasy", de: "Maracas", es: "Maracas", fr: "Maracas", he: "מרקס"),
        instItem("inst_cowbell", "Cowbell", .percussion, .unpitchedPercussion, .idiophone, .global, [.ultimate, .godlike],
                 pl: "Krowi dzwonek", de: "Kuhglocke", es: "Cencerro", fr: "Cloche à vache", he: "פעמון פרה"),
        instItem("inst_woodblock", "Woodblock", .percussion, .unpitchedPercussion, .idiophone, .eastAsia, [.ultimate, .godlike],
                 pl: "Blok drewniany", de: "Holzblock", es: "Caja china", fr: "Wood-block", he: "קוביות עץ"),
        instItem("inst_taiko", "Taiko", .percussion, .unpitchedPercussion, .membranophone, .eastAsia, [.hard, .ultimate, .godlike],
                 pl: "Taiko", de: "Taiko", es: "Taiko", fr: "Taiko", he: "טאיקו"),

        // ── Keyboard & Free-Reed (12) ──────────────────────────────────────────
        instItem("inst_piano", "Upright Piano", .keyboard, .struckKeyboard, .chordophone, .europe, [.beginner, .easy, .godlike],
                 traps: [.strings, .percussion],
                 pl: "Pianino", de: "Klavier", es: "Piano vertical", fr: "Piano droit", he: "פסנתר זקוף"),
        instItem("inst_grand_piano", "Grand Piano", .keyboard, .struckKeyboard, .chordophone, .europe, [.beginner, .easy],
                 traps: [.strings, .percussion],
                 pl: "Fortepian", de: "Konzertflügel", es: "Piano de cola", fr: "Piano à queue", he: "פסנתר כנף"),
        instItem("inst_harpsichord", "Harpsichord", .keyboard, .pluckedKeyboard, .chordophone, .europe, [.easy, .medium, .godlike],
                 traps: [.strings],
                 pl: "Klawesyn", de: "Cembalo", es: "Clavecín", fr: "Clavecin", he: "צ׳מבלו"),
        instItem("inst_pipe_organ", "Pipe Organ", .keyboard, .pipeOrFreeReed, .aerophone, .europe, [.beginner, .easy],
                 traps: [.woodwinds],
                 pl: "Organy piszczałkowe", de: "Pfeifenorgel", es: "Órgano de tubos", fr: "Orgue à tuyaux", he: "עוגב צינורות"),
        instItem("inst_accordion", "Accordion", .keyboard, .pipeOrFreeReed, .aerophone, .europe, [.beginner, .easy],
                 pl: "Akordeon", de: "Akkordeon", es: "Acordeón", fr: "Accordéon", he: "אקורדיון"),
        instItem("inst_bandoneon", "Bandoneon", .keyboard, .pipeOrFreeReed, .aerophone, .americas, [.hard, .ultimate],
                 pl: "Bandoneon", de: "Bandoneon", es: "Bandoneón", fr: "Bandonéon", he: "בנדונאון"),
        instItem("inst_harmonica", "Harmonica", .keyboard, .pipeOrFreeReed, .aerophone, .europe, [.beginner, .easy],
                 traps: [.woodwinds],
                 pl: "Harmonijka ustna", de: "Mundharmonika", es: "Armónica", fr: "Harmonica", he: "מפוחית פה"),
        instItem("inst_synthesizer", "Synthesizer", .keyboard, .electronicKeyboard, .electrophone, .americas, [.easy, .medium],
                 pl: "Syntezator", de: "Synthesizer", es: "Sintetizador", fr: "Synthétiseur", he: "סינתיסייזר"),
        instItem("inst_clavichord", "Clavichord", .keyboard, .struckKeyboard, .chordophone, .europe, [.godlike],
                 traps: [.strings],
                 pl: "Klawikord", de: "Clavichord", es: "Clavicordio", fr: "Clavicorde", he: "קלאוויקורד"),
        instItem("inst_melodica", "Melodica", .keyboard, .pipeOrFreeReed, .aerophone, .europe, [.ultimate, .godlike],
                 pl: "Melodyka", de: "Melodica", es: "Melódica", fr: "Mélodica", he: "מלודיקה"),
        instItem("inst_harmonium", "Harmonium", .keyboard, .pipeOrFreeReed, .aerophone, .southAsia, [.ultimate, .godlike],
                 pl: "Fisharmonia", de: "Harmonium", es: "Armonio", fr: "Harmonium", he: "הרמוניום"),
        instItem("inst_carillon", "Carillon", .keyboard, .pitchedPercussion, .idiophone, .europe, [.godlike],
                 traps: [.percussion],
                 pl: "Karylion", de: "Carillon", es: "Carillón", fr: "Carillon", he: "קריליון")
    ]

    // Verified pitch-order chains (highest → lowest)
    private static let pitchOrderChains: [[String]] = [
        ["inst_violin", "inst_viola", "inst_cello", "inst_double_bass"],
        ["inst_soprano_sax", "inst_alto_sax", "inst_tenor_sax", "inst_baritone_sax"],
        ["inst_piccolo", "inst_flute", "inst_clarinet", "inst_bassoon"],
        ["inst_piccolo", "inst_oboe", "inst_english_horn", "inst_contrabassoon"],
        ["inst_trumpet", "inst_french_horn", "inst_trombone", "inst_tuba"],
        ["inst_cornet", "inst_flugelhorn", "inst_euphonium", "inst_sousaphone"],
        ["inst_glockenspiel", "inst_xylophone", "inst_marimba", "inst_timpani"],
        ["inst_ukulele", "inst_mandolin", "inst_classical_guitar", "inst_bass_guitar"]
    ]

    // MARK: - Pools & Generators

    var allMusicalInstrumentItems: [MusicalInstrumentItem] { Self.musicalInstrumentsCatalog }

    func musicalInstrumentsPool(for level: GameLevel) -> [MusicalInstrumentItem] {
        Self.musicalInstrumentsCatalog.filter { $0.levels.contains(level) }
    }

    private func instMaxTime(for level: GameLevel, isComplex: Bool) -> Double {
        let base: Double
        switch level {
        case .beginner: base = 12
        case .easy: base = 13
        case .medium: base = 14
        case .hard: base = 15
        case .ultimate: base = 16
        case .godlike: base = 17
        }
        return isComplex ? max(12.0, base * 1.25) : max(8.0, base)
    }

    func generateMusicalInstruments(level: GameLevel, maxTime: Double) -> Question {
        let pool = musicalInstrumentsPool(for: level)
        guard let item = pool.randomElement() ?? Self.musicalInstrumentsCatalog.first else {
            return Question(
                text: "Violin",
                options: ["Strings", "Woodwinds", "Brass", "Percussion"],
                correctIndex: 0,
                maxTime: maxTime
            )
        }
        return makeMusicalInstrumentQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeMusicalInstrumentQuestion(from item: MusicalInstrumentItem, level: GameLevel, maxTime: Double) -> Question {
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            if roll < 60 {
                return makeInstrumentMultiSelectQuestion(seed: item, level: level, maxTime: instMaxTime(for: level, isComplex: true))
            }
            return makeInstrumentFamilyQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))

        case .easy:
            if roll < 60 {
                return makeInstrumentMultiSelectQuestion(seed: item, level: level, maxTime: instMaxTime(for: level, isComplex: true))
            } else if roll < 85 {
                return makeInstrumentFamilyQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
            }
            return makeInstrumentMechanismQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))

        case .medium:
            if roll < 55 {
                return makeInstrumentMultiSelectQuestion(seed: item, level: level, maxTime: instMaxTime(for: level, isComplex: true))
            } else if roll < 75 {
                return Bool.random()
                    ? makeInstrumentFamilyQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
                    : makeInstrumentMechanismQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
            } else if roll < 90 {
                return makeReverseMechanismQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
            }
            return makeInstrumentPitchOrderQuestion(seed: item, maxTime: instMaxTime(for: level, isComplex: true))

        case .hard:
            if roll < 60 {
                return makeInstrumentMultiSelectQuestion(seed: item, level: level, maxTime: instMaxTime(for: level, isComplex: true))
            } else if roll < 80 {
                return (item.origin != .global && Bool.random())
                    ? makeInstrumentOriginQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
                    : makeInstrumentMechanismQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
            } else if roll < 90 {
                return makeReverseMechanismQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
            }
            return makeInstrumentPitchOrderQuestion(seed: item, maxTime: instMaxTime(for: level, isComplex: true))

        case .ultimate:
            if roll < 60 {
                return makeInstrumentMultiSelectQuestion(seed: item, level: level, maxTime: instMaxTime(for: level, isComplex: true))
            } else if roll < 85 {
                let sub = Int.random(in: 0..<3)
                if sub == 0 && item.origin != .global {
                    return makeInstrumentOriginQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
                } else if sub == 1 {
                    return makeInstrumentHSClassQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
                }
                return makeInstrumentMechanismQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
            }
            return makeInstrumentPitchOrderQuestion(seed: item, maxTime: instMaxTime(for: level, isComplex: true))

        case .godlike:
            if roll < 70 {
                return makeInstrumentMultiSelectQuestion(seed: item, level: level, maxTime: instMaxTime(for: level, isComplex: true))
            } else if roll < 90 {
                return Bool.random()
                    ? makeInstrumentHSClassQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
                    : makeInstrumentMechanismQuestion(item: item, maxTime: instMaxTime(for: level, isComplex: false))
            }
            return makeInstrumentPitchOrderQuestion(seed: item, maxTime: instMaxTime(for: level, isComplex: true))
        }
    }

    // MARK: - Single-Choice Question Builders

    private func makeInstrumentFamilyQuestion(item: MusicalInstrumentItem, maxTime: Double) -> Question {
        let correct = localizedInstrumentFamily(item.family)
        let others = InstrumentFamily.allCases.filter { $0 != item.family }.shuffled().prefix(3).map { localizedInstrumentFamily($0) }
        var opts = [correct] + Array(others)
        opts.shuffle()
        return Question(
            itemKey: item.key,
            text: localizedInstrumentName(for: item),
            subtext: instLocalized("inst_subtext_family", fallback: "Which instrument family does it belong to?"),
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makeInstrumentMechanismQuestion(item: MusicalInstrumentItem, maxTime: Double) -> Question {
        let correct = localizedInstrumentMechanism(item.mechanism)
        let others = InstrumentMechanism.allCases.filter { $0 != item.mechanism }.shuffled().prefix(3).map { localizedInstrumentMechanism($0) }
        var opts = [correct] + Array(others)
        opts.shuffle()
        return Question(
            itemKey: item.key,
            text: localizedInstrumentName(for: item),
            subtext: instLocalized("inst_subtext_mechanism", fallback: "How does this instrument produce sound?"),
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makeReverseMechanismQuestion(item: MusicalInstrumentItem, maxTime: Double) -> Question {
        let correctName = localizedInstrumentName(for: item)
        var used: Set<String> = [correctName]
        var opts: [String] = [correctName]
        let distractors = Self.musicalInstrumentsCatalog.filter { $0.mechanism != item.mechanism }.shuffled()
        for other in distractors {
            let nm = localizedInstrumentName(for: other)
            if !used.contains(nm) {
                used.insert(nm)
                opts.append(nm)
                if opts.count == 4 { break }
            }
        }
        opts.shuffle()
        return Question(
            itemKey: item.key,
            text: localizedInstrumentMechanism(item.mechanism),
            subtext: instLocalized("inst_subtext_pick_instrument", fallback: "Which instrument matches this description?"),
            options: opts,
            correctIndex: opts.firstIndex(of: correctName) ?? 0,
            maxTime: maxTime
        )
    }

    private func makeInstrumentOriginQuestion(item: MusicalInstrumentItem, maxTime: Double) -> Question {
        let correct = localizedInstrumentOrigin(item.origin)
        let pool = InstrumentOrigin.allCases.filter { $0 != item.origin && $0 != .global }.shuffled().prefix(3)
        var opts = [correct] + pool.map { localizedInstrumentOrigin($0) }
        opts.shuffle()
        return Question(
            itemKey: item.key,
            text: localizedInstrumentName(for: item),
            subtext: instLocalized("inst_subtext_origin", fallback: "Where does this instrument originate?"),
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makeInstrumentHSClassQuestion(item: MusicalInstrumentItem, maxTime: Double) -> Question {
        let correct = localizedHornbostelSachs(item.hsClass)
        let others = HornbostelSachsClass.allCases.filter { $0 != item.hsClass }.shuffled().prefix(3).map { localizedHornbostelSachs($0) }
        var opts = [correct] + Array(others)
        opts.shuffle()
        return Question(
            itemKey: item.key,
            text: localizedInstrumentName(for: item),
            subtext: instLocalized("inst_subtext_hs_class", fallback: "Which Hornbostel–Sachs class is it?"),
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    // MARK: - Tap-to-Order by Pitch Range

    private func makeInstrumentPitchOrderQuestion(seed: MusicalInstrumentItem, maxTime: Double) -> Question {
        let byKey = Dictionary(uniqueKeysWithValues: Self.musicalInstrumentsCatalog.map { ($0.key, $0) })
        let chainKeys = Self.pitchOrderChains.randomElement() ?? Self.pitchOrderChains[0]
        let ordered = chainKeys.compactMap { byKey[$0] }
        guard ordered.count == 4 else {
            return makeInstrumentFamilyQuestion(item: seed, maxTime: maxTime)
        }

        let indexed = ordered.enumerated().shuffled() // offset 0 = highest pitch, 3 = lowest pitch
        let highestToLowest = Bool.random()
        let correctOrder = indexed.indices.sorted { i, j in
            highestToLowest
                ? (indexed[i].offset < indexed[j].offset)
                : (indexed[i].offset > indexed[j].offset)
        }

        let prompt = highestToLowest
            ? instLocalized("inst_subtext_order_high_low", fallback: "Order by pitch: Highest → Lowest")
            : instLocalized("inst_subtext_order_low_high", fallback: "Order by pitch: Lowest → Highest")

        return Question(
            itemKey: seed.key,
            text: prompt,
            subtext: prompt,
            options: indexed.map { localizedInstrumentName(for: $0.element) },
            correctIndex: correctOrder.first ?? 0,
            maxTime: maxTime,
            interactionMode: .tapToOrder(correctOrder: correctOrder)
        )
    }

    // MARK: - Multi-Select Question Builder (Always includes seed item, trap-aware, 1...3 correct)

    private struct InstMultiSelectGroup {
        let labels: [String: String]
        let trapFamily: InstrumentFamily?
        let predicate: (MusicalInstrumentItem) -> Bool
    }

    private func multiSelectGroups(for level: GameLevel) -> [InstMultiSelectGroup] {
        let familyGroups: [InstMultiSelectGroup] = [
            InstMultiSelectGroup(
                labels: InstrumentFamily.strings.names,
                trapFamily: .strings,
                predicate: { $0.family == .strings }
            ),
            InstMultiSelectGroup(
                labels: InstrumentFamily.woodwinds.names,
                trapFamily: .woodwinds,
                predicate: { $0.family == .woodwinds }
            ),
            InstMultiSelectGroup(
                labels: InstrumentFamily.brass.names,
                trapFamily: .brass,
                predicate: { $0.family == .brass }
            ),
            InstMultiSelectGroup(
                labels: InstrumentFamily.percussion.names,
                trapFamily: .percussion,
                predicate: { $0.family == .percussion }
            ),
            InstMultiSelectGroup(
                labels: InstrumentFamily.keyboard.names,
                trapFamily: .keyboard,
                predicate: { $0.family == .keyboard }
            )
        ]

        let subFamilyGroups: [InstMultiSelectGroup] = [
            InstMultiSelectGroup(labels: InstrumentMechanism.bowedStrings.names, trapFamily: .strings, predicate: { $0.mechanism == .bowedStrings }),
            InstMultiSelectGroup(labels: InstrumentMechanism.pluckedStrings.names, trapFamily: .strings, predicate: { $0.mechanism == .pluckedStrings }),
            InstMultiSelectGroup(labels: InstrumentMechanism.fluteAirJet.names, trapFamily: .woodwinds, predicate: { $0.mechanism == .fluteAirJet }),
            InstMultiSelectGroup(labels: InstrumentMechanism.singleReed.names, trapFamily: .brass, predicate: { $0.mechanism == .singleReed }),
            InstMultiSelectGroup(labels: InstrumentMechanism.doubleReed.names, trapFamily: .brass, predicate: { $0.mechanism == .doubleReed }),
            InstMultiSelectGroup(labels: InstrumentMechanism.lipVibrated.names, trapFamily: .woodwinds, predicate: { $0.mechanism == .lipVibrated }),
            InstMultiSelectGroup(labels: InstrumentMechanism.pitchedPercussion.names, trapFamily: .percussion, predicate: { $0.mechanism == .pitchedPercussion }),
            InstMultiSelectGroup(labels: InstrumentMechanism.unpitchedPercussion.names, trapFamily: .percussion, predicate: { $0.mechanism == .unpitchedPercussion })
        ]

        let originGroups: [InstMultiSelectGroup] = [
            InstMultiSelectGroup(labels: ["en": "East Asian Instruments", "pl": "Instrumenty Azji Wsch.", "de": "Ostasiatische Instrumente", "es": "Instrumentos de Asia Or.", "fr": "Instruments d’Asie de l’Est", "he": "כלים ממזרח אסיה"], trapFamily: nil, predicate: { $0.origin == .eastAsia }),
            InstMultiSelectGroup(labels: ["en": "South Asian Instruments", "pl": "Instrumenty Azji Płd.", "de": "Südasiatische Instrumente", "es": "Instrumentos de Asia del Sur", "fr": "Instruments d’Asie du Sud", "he": "כלים מדרום אסיה"], trapFamily: nil, predicate: { $0.origin == .southAsia }),
            InstMultiSelectGroup(labels: ["en": "Middle Eastern Instruments", "pl": "Instrumenty Bliskiego Wsch.", "de": "Nahöstliche Instrumente", "es": "Instrumentos de Oriente Medio", "fr": "Instruments du Moyen-Orient", "he": "כלים מהמזרח התיכון"], trapFamily: nil, predicate: { $0.origin == .middleEast }),
            InstMultiSelectGroup(labels: ["en": "Instruments from the Americas", "pl": "Instrumenty z Ameryk", "de": "Instrumente aus Amerika", "es": "Instrumentos de las Américas", "fr": "Instruments des Amériques", "he": "כלים מאמריקה"], trapFamily: nil, predicate: { $0.origin == .americas })
        ]

        let hsGroups: [InstMultiSelectGroup] = [
            InstMultiSelectGroup(labels: ["en": "Chordophones (Vibrating Strings)", "pl": "Chordofony (struny)", "de": "Chordophone (Saiten)", "es": "Cordófonos (cuerdas)", "fr": "Cordophones (cordes)", "he": "כורדופונים (מיתרים)"], trapFamily: nil, predicate: { $0.hsClass == .chordophone }),
            InstMultiSelectGroup(labels: ["en": "Aerophones (Vibrating Air)", "pl": "Aerofony (powietrze)", "de": "Aerophone (Luft)", "es": "Aerófonos (aire)", "fr": "Aérophones (air)", "he": "אארופונים (אוויר)"], trapFamily: nil, predicate: { $0.hsClass == .aerophone }),
            InstMultiSelectGroup(labels: ["en": "Membranophones (Skins / Heads)", "pl": "Membranofony (membrany)", "de": "Membranophone (Fell)", "es": "Membranófonos (membranas)", "fr": "Membranophones (peaux)", "he": "ממברנופונים (עור מתוח)"], trapFamily: nil, predicate: { $0.hsClass == .membranophone }),
            InstMultiSelectGroup(labels: ["en": "Idiophones (Self-Sounding)", "pl": "Idiofony (samobrzmiące)", "de": "Idiophone (Selbstklinger)", "es": "Idiófonos (autocuerpos)", "fr": "Idiophones (corps vibrant)", "he": "אידיופונים (גוף מהדהד)"], trapFamily: nil, predicate: { $0.hsClass == .idiophone })
        ]

        switch level {
        case .beginner, .easy:
            return familyGroups
        case .medium:
            return familyGroups + subFamilyGroups
        case .hard:
            return familyGroups + subFamilyGroups + originGroups
        case .ultimate:
            return subFamilyGroups + originGroups + familyGroups
        case .godlike:
            return hsGroups + subFamilyGroups + familyGroups
        }
    }

    private func makeInstrumentMultiSelectQuestion(seed: MusicalInstrumentItem, level: GameLevel, maxTime: Double) -> Question {
        // On Beginner/Easy draw primarily from the level's approachable pool (falling back to full catalog if sparse).
        // On Medium–Godlike allow full catalog so trap decoys & cross-family mastery shine.
        let sourcePool: [MusicalInstrumentItem] = (level == .beginner || level == .easy)
            ? musicalInstrumentsPool(for: level)
            : Self.musicalInstrumentsCatalog

        let allGroups = multiSelectGroups(for: level)
        // Prefer a group that matches the seed item so it feels directly tied to the prioritized item
        let matchingGroups = allGroups.filter { $0.predicate(seed) }
        let groupPool = matchingGroups.isEmpty ? allGroups : (Int.random(in: 0..<100) < 80 ? matchingGroups : allGroups)
        let group = groupPool.randomElement() ?? allGroups[0]

        let allMatches = sourcePool.filter(group.predicate)
        let allNonMatches = sourcePool.filter { !group.predicate($0) }

        // Prioritize traps for the decoy pool on Easy+
        let preferredTraps: [MusicalInstrumentItem]
        let regularNonMatches: [MusicalInstrumentItem]
        if let trapFam = group.trapFamily, level != .beginner {
            preferredTraps = allNonMatches.filter { $0.isTrapDecoyFor.contains(trapFam) }.shuffled()
            regularNonMatches = allNonMatches.filter { !$0.isTrapDecoyFor.contains(trapFam) }.shuffled()
        } else {
            preferredTraps = []
            regularNonMatches = allNonMatches.shuffled()
        }

        let decoyPool = preferredTraps + regularNonMatches
        let matchPool = allMatches.shuffled()

        let seedMatches = group.predicate(seed)
        let targetCorrect = min(max(1, Int.random(in: 1...3)), max(1, matchPool.count))

        var chosen: [MusicalInstrumentItem] = [seed]
        var usedKeys: Set<String> = [seed.key]
        var usedNames: Set<String> = [localizedInstrumentName(for: seed)]

        let neededMatches = seedMatches ? (targetCorrect - 1) : targetCorrect
        for candidate in matchPool where neededMatches > 0 {
            let nm = localizedInstrumentName(for: candidate)
            guard !usedKeys.contains(candidate.key), !usedNames.contains(nm) else { continue }
            chosen.append(candidate)
            usedKeys.insert(candidate.key)
            usedNames.insert(nm)
            if chosen.filter(group.predicate).count >= targetCorrect { break }
        }

        for candidate in decoyPool where chosen.count < 4 {
            let nm = localizedInstrumentName(for: candidate)
            guard !usedKeys.contains(candidate.key), !usedNames.contains(nm) else { continue }
            chosen.append(candidate)
            usedKeys.insert(candidate.key)
            usedNames.insert(nm)
        }

        // Backstop from full catalog if level pool lacked enough unique matches/decoys
        if chosen.count < 4 {
            for candidate in Self.musicalInstrumentsCatalog.shuffled() where chosen.count < 4 {
                let nm = localizedInstrumentName(for: candidate)
                guard !usedKeys.contains(candidate.key), !usedNames.contains(nm) else { continue }
                // Avoid turning a 3-correct set into 4-correct or keeping 0-correct
                let currentMatches = chosen.filter(group.predicate).count
                let candMatch = group.predicate(candidate)
                if candMatch && currentMatches >= 3 { continue }
                if !candMatch && currentMatches == 0 && chosen.count == 3 { continue }
                chosen.append(candidate)
                usedKeys.insert(candidate.key)
                usedNames.insert(nm)
            }
        }

        chosen.shuffle()
        var correctIndices = Set<Int>()
        for (idx, it) in chosen.enumerated() where group.predicate(it) {
            correctIndices.insert(idx)
        }

        // Final guarantee: 1...3 correct indices
        if correctIndices.isEmpty || correctIndices.count == chosen.count {
            return makeInstrumentFamilyQuestion(item: seed, maxTime: maxTime)
        }

        let lang = instLangCode()
        let label = group.labels[lang] ?? group.labels["en"] ?? ""
        return Question(
            itemKey: seed.key,
            text: label,
            subtext: instFormat("inst_subtext_multiselect_format", fallback: "Select all: %@", label),
            options: chosen.map { localizedInstrumentName(for: $0) },
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
