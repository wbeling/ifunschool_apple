import Foundation

// MARK: - Languages & History: World Mythology (61)

enum MythPantheon: String, CaseIterable {
    case greek
    case roman
    case norse
    case egyptian

    var names: [String: String] {
        switch self {
        case .greek: return ["en": "Greek", "pl": "Grecka", "de": "Griechisch", "es": "Griega", "fr": "Grecque", "he": "יוונית"]
        case .roman: return ["en": "Roman", "pl": "Rzymska", "de": "Römisch", "es": "Romana", "fr": "Romaine", "he": "רומית"]
        case .norse: return ["en": "Norse", "pl": "Nordycka", "de": "Nordisch", "es": "Nórdica", "fr": "Nordique", "he": "נורדית"]
        case .egyptian: return ["en": "Egyptian", "pl": "Egipska", "de": "Ägyptisch", "es": "Egipcia", "fr": "Égyptienne", "he": "מצרית"]
        }
    }
}

enum MythArchetype: String, CaseIterable {
    case skyStorm
    case underworldDeath
    case warHunt
    case wisdomCraft
    case sunLove
    case seaNature
    case creatures

    var names: [String: String] {
        switch self {
        case .skyStorm: return ["en": "Sky & Storm", "pl": "Niebo i burza", "de": "Himmel & Sturm", "es": "Cielo y tormenta", "fr": "Ciel & tempête", "he": "שמיים וסערה"]
        case .underworldDeath: return ["en": "Underworld & Death", "pl": "Podziemia i śmierć", "de": "Unterwelt & Tod", "es": "Inframundo y muerte", "fr": "Enfers & mort", "he": "שאול ומוות"]
        case .warHunt: return ["en": "War & Hunting", "pl": "Wojna i łowy", "de": "Krieg & Jagd", "es": "Guerra y caza", "fr": "Guerre & chasse", "he": "מלחמה וציד"]
        case .wisdomCraft: return ["en": "Wisdom, Magic & Craft", "pl": "Mądrość, magia i rzemiosło", "de": "Weisheit, Magie & Handwerk", "es": "Sabiduría, magia y oficio", "fr": "Sagesse, magie & artisanat", "he": "חוכמה, קסם ואומנות"]
        case .sunLove: return ["en": "Sun, Love & Hearth", "pl": "Słońce, miłość i ognisko", "de": "Sonne, Liebe & Herd", "es": "Sol, amor y hogar", "fr": "Soleil, amour & foyer", "he": "שמש, אהבה ואח"]
        case .seaNature: return ["en": "Sea, Earth & Harvest", "pl": "Morze, ziemia i plony", "de": "Meer, Erde & Ernte", "es": "Mar, tierra y cosecha", "fr": "Mer, terre & moisson", "he": "ים, אדמה וקציר"]
        case .creatures: return ["en": "Mythical Creatures", "pl": "Mityczne stworzenia", "de": "Fabelwesen", "es": "Criaturas míticas", "fr": "Créatures mythiques", "he": "יצורים מיתולוגיים"]
        }
    }
}

enum MythChallenge: Equatable {
    case byPantheon(MythPantheon)
    case byArchetype(MythArchetype)
    case twelveOlympians

    static let twelveOlympiansTitles: [String: String] = [
        "en": "Twelve Olympians",
        "pl": "Dwunastu bogów olimpijskich",
        "de": "Zwölf Olympier",
        "es": "Doce Olímpicos",
        "fr": "Douze Olympiens",
        "he": "שנים-עשר האולימפיים"
    ]

    var titles: [String: String] {
        switch self {
        case .byPantheon(let pantheon): return pantheon.names
        case .byArchetype(let archetype): return archetype.names
        case .twelveOlympians: return Self.twelveOlympiansTitles
        }
    }

    func matches(_ item: MythItem) -> Bool? {
        switch self {
        case .byPantheon(let pantheon):
            if item.pantheonAmbiguous { return nil }
            return item.pantheon == pantheon
        case .byArchetype(let archetype):
            return item.archetype == archetype
        case .twelveOlympians:
            return item.isOlympian
        }
    }
}

struct MythItem {
    let key: String
    let names: [String: String]
    let pantheon: MythPantheon
    let pantheonAmbiguous: Bool
    let archetype: MythArchetype
    let isOlympian: Bool?
    let counterpartKey: String?
    let domain: [String: String]
    let symbol: [String: String]
    let levels: Set<GameLevel>
}

extension QuestionGenerator {

    var allMythItems: [MythItem] {
        Self.mythStorage
    }

    func mythByKey(_ key: String) -> MythItem? {
        Self.mythStorage.first { $0.key == key }
    }

    func mythsPool(for level: GameLevel) -> [MythItem] {
        Self.mythStorage.filter { $0.levels.contains(level) }
    }

    func localizedMythName(for item: MythItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.names[lang] ?? item.names["en"] ?? item.key
    }

    func localizedMythPantheon(for pantheon: MythPantheon) -> String {
        let lang = currentPreferredLanguageCode()
        return pantheon.names[lang] ?? pantheon.names["en"] ?? pantheon.rawValue.capitalized
    }

    func localizedMythArchetype(for archetype: MythArchetype) -> String {
        let lang = currentPreferredLanguageCode()
        return archetype.names[lang] ?? archetype.names["en"] ?? archetype.rawValue.capitalized
    }

    func localizedMythDomain(for item: MythItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.domain[lang] ?? item.domain["en"] ?? ""
    }

    func localizedMythSymbol(for item: MythItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.symbol[lang] ?? item.symbol["en"] ?? ""
    }

    func localizedMythChallenge(for challenge: MythChallenge) -> String {
        let lang = currentPreferredLanguageCode()
        return challenge.titles[lang] ?? challenge.titles["en"] ?? ""
    }

    func mythChallenge(matchingLocalizedTitle title: String) -> MythChallenge? {
        let all: [MythChallenge] =
            MythPantheon.allCases.map { .byPantheon($0) } +
            MythArchetype.allCases.map { .byArchetype($0) } +
            [.twelveOlympians]
        let lower = title.lowercased()
        return all.first { localizedMythChallenge(for: $0).lowercased() == lower }
    }

    func localizedMythDetails(for item: MythItem) -> [String] {
        let pantheonFmt = NSLocalizedString("myth_detail_pantheon", comment: "Mythology: %@")
        let domainFmt = NSLocalizedString("myth_detail_domain", comment: "Domain: %@")
        let symbolFmt = NSLocalizedString("myth_detail_symbol", comment: "Symbol: %@")
        var details = [
            String(format: pantheonFmt, localizedMythPantheon(for: item.pantheon)),
            String(format: domainFmt, localizedMythDomain(for: item)),
            String(format: symbolFmt, localizedMythSymbol(for: item))
        ]
        if let pairKey = item.counterpartKey, let pair = mythByKey(pairKey) {
            let pairFmt = NSLocalizedString("myth_detail_pair", comment: "Counterpart: %@")
            let pairLabel = "\(localizedMythName(for: pair)) (\(localizedMythPantheon(for: pair.pantheon)))"
            details.append(String(format: pairFmt, pairLabel))
        }
        return details
    }

    private static func mLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func mAll(_ value: String) -> [String: String] {
        ["en": value, "pl": value, "de": value, "es": value, "fr": value, "he": value]
    }

    private static func myth(
        _ slug: String,
        _ levels: Set<GameLevel>,
        _ pantheon: MythPantheon,
        _ archetype: MythArchetype,
        ambiguous: Bool = false,
        olympian: Bool? = false,
        pair: String? = nil,
        names: [String: String],
        domain: [String: String],
        symbol: [String: String]
    ) -> MythItem {
        MythItem(
            key: "myth_\(slug)",
            names: names,
            pantheon: pantheon,
            pantheonAmbiguous: ambiguous,
            archetype: archetype,
            isOlympian: olympian,
            counterpartKey: pair.map { "myth_\($0)" },
            domain: domain,
            symbol: symbol,
            levels: levels
        )
    }

    static let mythStorage: [MythItem] = [
        // MARK: - Beginner (20 new; b17..b20 overlap +Easy)
        myth("zeus", [.beginner], .greek, .skyStorm, olympian: true, pair: "jupiter",
             names: mLoc("Zeus", "Zeus", "Zeus", "Zeus", "Zeus", "זאוס"),
             domain: mLoc("King of the gods & sky", "Król bogów i nieba", "König der Götter & des Himmels", "Rey de los dioses y el cielo", "Roi des dieux et du ciel", "מלך האלים והשמיים"),
             symbol: mLoc("Thunderbolt & eagle", "Piorun i orzeł", "Blitzbündel & Adler", "Rayo y águila", "Foudre et aigle", "ברק ונשר")),
        myth("poseidon", [.beginner], .greek, .seaNature, olympian: true, pair: "neptune",
             names: mLoc("Poseidon", "Posejdon", "Poseidon", "Poseidón", "Poséidon", "פוסידון"),
             domain: mLoc("Sea & earthquakes", "Morze i trzęsienia ziemi", "Meer & Erdbeben", "Mar y terremotos", "Mer et tremblements de terre", "ים ורעידות אדמה"),
             symbol: mLoc("Trident & horse", "Trójząb i koń", "Dreizack & Pferd", "Tridente y caballo", "Trident et cheval", "קלשון וסוס")),
        myth("hades", [.beginner], .greek, .underworldDeath, olympian: nil, pair: "pluto",
             names: mLoc("Hades", "Hades", "Hades", "Hades", "Hadès", "האדס"),
             domain: mLoc("Underworld & the dead", "Podziemia i zmarli", "Unterwelt & Tote", "Inframundo y muertos", "Enfers et morts", "שאול ומתים"),
             symbol: mLoc("Bident & Cerberus", "Dwuząb i Cerber", "Zweizack & Kerberos", "Horquilla y Cerbero", "Bident et Cerbère", "קלשון כפול וקרברוס")),
        myth("athena", [.beginner], .greek, .wisdomCraft, olympian: true, pair: "minerva",
             names: mLoc("Athena", "Atena", "Athene", "Atenea", "Athéna", "אתנה"),
             domain: mLoc("Wisdom & strategic war", "Mądrość i strategia wojenna", "Weisheit & Kriegskunst", "Sabiduría y guerra justa", "Sagesse et stratégie", "חוכמה ואסטרטגיה"),
             symbol: mLoc("Owl & olive tree", "Sowa i drzewo oliwne", "Eule & Ölbaum", "Lechuza y olivo", "Chouette et olivier", "ינשוף ועץ זית")),
        myth("apollo", [.beginner], .greek, .sunLove, ambiguous: true, olympian: true,
             names: mLoc("Apollo", "Apollo", "Apollon", "Apolo", "Apollon", "אפולו"),
             domain: mLoc("Sun, music & prophecy", "Słońce, muzyka i proroctwa", "Sonne, Musik & Weissagung", "Sol, música y profecía", "Soleil, musique et prophétie", "שמש, מוזיקה ונבואה"),
             symbol: mLoc("Lyre & golden bow", "Lira i złoty łuk", "Leier & Bogen", "Lira y arco dorado", "Lyre et arc d'or", "לירה וקשת זהב")),
        myth("aphrodite", [.beginner], .greek, .sunLove, olympian: true, pair: "venus",
             names: mLoc("Aphrodite", "Afrodyta", "Aphrodite", "Afrodita", "Aphrodite", "אפרודיטה"),
             domain: mLoc("Love & beauty", "Miłość i piękno", "Liebe & Schönheit", "Amor y belleza", "Amour et beauté", "אהבה ויופי"),
             symbol: mLoc("Dove & seashell", "Gołąb i muszla", "Taube & Muschel", "Paloma y concha", "Colombe et coquillage", "יונה וצדף")),
        myth("thor", [.beginner], .norse, .skyStorm,
             names: mLoc("Thor", "Thor", "Thor", "Thor", "Thor", "תור"),
             domain: mLoc("Thunder & strength", "Grzmot i siła", "Donner & Stärke", "Trueno y fuerza", "Tonnerre et force", "רעם וכוח"),
             symbol: mLoc("Hammer Mjölnir", "Młot Mjölnir", "Hammer Mjölnir", "Martillo Mjölnir", "Marteau Mjöllnir", "הפטיש מיולניר")),
        myth("odin", [.beginner], .norse, .wisdomCraft,
             names: mLoc("Odin", "Odyn", "Odin", "Odín", "Odin", "אודין"),
             domain: mLoc("Allfather, wisdom & runes", "Wszechojciec, mądrość i runy", "Allvater, Weisheit & Runen", "Padre de todo y runas", "Père de tout et runes", "אבי הכול, חוכמה ורונות"),
             symbol: mLoc("Spear Gungnir & ravens", "Włócznia Gungnir i kruki", "Speer Gungnir & Raben", "Lanza Gungnir y cuervos", "Lance Gungnir et corbeaux", "החנית גונגניר ועורבים")),
        myth("loki", [.beginner], .norse, .wisdomCraft,
             names: mLoc("Loki", "Loki", "Loki", "Loki", "Loki", "לוקי"),
             domain: mLoc("Trickery & shapeshifting", "Podstęp i zmiana kształtu", "List & Gestaltwandel", "Engaño y cambio de forma", "Ruse et métamorphose", "תחבולה ושינוי צורה"),
             symbol: mLoc("Serpent & flame", "Wąż i płomień", "Schlange & Flamme", "Serpiente y llama", "Serpent et flamme", "נחש ולהבה")),
        myth("ra", [.beginner], .egyptian, .sunLove,
             names: mLoc("Ra", "Ra", "Re", "Ra", "Rê", "רע"),
             domain: mLoc("Sun & creation", "Słońce i stworzenie świata", "Sonne & Schöpfung", "Sol y creación", "Soleil et création", "שמש ובריאה"),
             symbol: mLoc("Solar disk & cobra", "Dysk słoneczny i kobra", "Sonnenscheibe & Kobra", "Disco solar y cobra", "Disque solaire et cobra", "דיסק השמש וקוברה")),
        myth("anubis", [.beginner], .egyptian, .underworldDeath,
             names: mLoc("Anubis", "Anubis", "Anubis", "Anubis", "Anubis", "אנוביס"),
             domain: mLoc("Mummification & tombs", "Mumifikacja i grobowce", "Mumifizierung & Gräber", "Momificación y tumbas", "Momification et tombes", "חניטה וקברים"),
             symbol: mLoc("Jackal head & scales", "Głowa szakala i waga", "Schakalkopf & Waage", "Cabeza de chacal y balanza", "Tête de chacal et balance", "ראש תן ומאזניים")),
        myth("jupiter", [.beginner], .roman, .skyStorm, pair: "zeus",
             names: mLoc("Jupiter", "Jowisz", "Jupiter", "Júpiter", "Jupiter", "יופיטר"),
             domain: mLoc("King of Roman gods & sky", "Król rzymskich bogów i nieba", "Göttervater & Himmel", "Rey de los dioses romanos", "Roi des dieux romains", "מלך אלי רומא והשמיים"),
             symbol: mLoc("Thunderbolt & scepter", "Piorun i berło", "Blitz & Zepter", "Rayo y cetro", "Foudre et sceptre", "ברק ושרביט")),
        myth("mars", [.beginner], .roman, .warHunt, pair: "ares",
             names: mLoc("Mars", "Mars", "Mars", "Marte", "Mars", "מארס"),
             domain: mLoc("War & Roman vigor", "Wojna i męstwo", "Krieg & Tapferkeit", "Guerra y valor", "Guerre et vaillance", "מלחמה וגבורה"),
             symbol: mLoc("Spear & wolf", "Włócznia i wilk", "Speer & Wolf", "Lanza y lobo", "Lance et loup", "חנית וזאב")),
        myth("venus", [.beginner], .roman, .sunLove, pair: "aphrodite",
             names: mLoc("Venus", "Wenus", "Venus", "Venus", "Vénus", "ונוס"),
             domain: mLoc("Love, beauty & gardens", "Miłość, piękno i ogrody", "Liebe, Schönheit & Gärten", "Amor, belleza y jardines", "Amour, beauté et jardins", "אהבה, יופי וגנים"),
             symbol: mLoc("Myrtle & rose", "Mirt i róża", "Myrte & Rose", "Mirto y rosa", "Myrte et rose", "הדס וורד")),
        myth("neptune", [.beginner], .roman, .seaNature, pair: "poseidon",
             names: mLoc("Neptune", "Neptun", "Neptun", "Neptuno", "Neptune", "נפטון"),
             domain: mLoc("Oceans & freshwater", "Oceany i wody słodkie", "Meere & Quellen", "Océanos y manantiales", "Océans et eaux douces", "אוקיינוסים ומעיינות"),
             symbol: mLoc("Trident & dolphin", "Trójząb i delfin", "Dreizack & Delfin", "Tridente y delfín", "Trident et dauphin", "קלשון ודולפין")),
        myth("medusa", [.beginner], .greek, .creatures,
             names: mLoc("Medusa", "Meduza", "Medusa", "Medusa", "Méduse", "מדוזה"),
             domain: mLoc("Gorgon turning foes to stone", "Gorgona zamieniająca w kamień", "Gorgone mit versteinendem Blick", "Gorgona de mirada petrificante", "Gorgone au regard pétrifiant", "גורגונה המאבנת במבטה"),
             symbol: mLoc("Hair of living snakes", "Włosy z żywych węży", "Schlangenhaar", "Cabello de serpientes", "Chevelure de serpents", "שיער מנחשים חיים")),
        // Overlap b17..b20 into Easy
        myth("ares", [.beginner, .easy], .greek, .warHunt, olympian: true, pair: "mars",
             names: mLoc("Ares", "Ares", "Ares", "Ares", "Arès", "ארס"),
             domain: mLoc("Fierce battle & bloodshed", "Dzika bitwa i rozlew krwi", "Wilde Schlacht & Blutvergießen", "Batalla feroz y guerra", "Combat furieux et guerre", "קרב אכזרי ומלחמה"),
             symbol: mLoc("Bronze spear & helmet", "Brązowa włócznia i hełm", "Speer & Helm", "Lanza de bronce y yelmo", "Lance et casque de bronze", "חנית ארד וקסדה")),
        myth("hermes", [.beginner, .easy], .greek, .wisdomCraft, olympian: true, pair: "mercury",
             names: mLoc("Hermes", "Hermes", "Hermes", "Hermes", "Hermès", "הרמס"),
             domain: mLoc("Messenger & travelers", "Posłaniec i podróżnicy", "Götterbote & Reisende", "Mensajero y viajeros", "Messager et voyageurs", "שליח האלים והנוסעים"),
             symbol: mLoc("Winged sandals & caduceus", "Skrzydlate sandały i kaduceusz", "Flügelschuhe & Hermesstab", "Sandalias aladas y caduceo", "Sandales ailées et caducée", "סנדלים מכונפים ומטה הרמס")),
        myth("isis", [.beginner, .easy], .egyptian, .wisdomCraft,
             names: mLoc("Isis", "Izyda", "Isis", "Isis", "Isis", "איסיס"),
             domain: mLoc("Magic, healing & motherhood", "Magia, uzdrawianie i macierzyństwo", "Magie, Heilung & Mutterschaft", "Magia, curación y maternidad", "Magie, guérison et maternité", "קסם, ריפוי ואימהות"),
             symbol: mLoc("Throne crown & wings", "Korona-tron i skrzydła", "Thronkrone & Flügel", "Corona de trono y alas", "Trône et ailes", "כתר כס וכנפיים")),
        myth("pegasus", [.beginner, .easy], .greek, .creatures,
             names: mLoc("Pegasus", "Pegaz", "Pegasus", "Pegaso", "Pégase", "פגסוס"),
             domain: mLoc("Winged immortal horse", "Skrzydlaty nieśmiertelny koń", "Geflügeltes Götterpferd", "Caballo alado inmortal", "Cheval ailé immortel", "סוס מכונף בן-אלמוות"),
             symbol: mLoc("Feathered white wings", "Białe pierzaste skrzydła", "Weiße Flügel", "Alas blancas", "Ailes blanches", "כנפי נוצות לבנות")),

        // MARK: - Easy (16 new; e13..e16 overlap +Medium)
        myth("hera", [.easy], .greek, .sunLove, olympian: true, pair: "juno",
             names: mLoc("Hera", "Hera", "Hera", "Hera", "Héra", "הרה"),
             domain: mLoc("Marriage & queen of gods", "Małżeństwo i królowa bogów", "Ehe & Götterkönigin", "Matrimonio y reina divina", "Mariage et reine des dieux", "נישואין ומלכת האלים"),
             symbol: mLoc("Peacock & diadem", "Paw i diadem", "Pfau & Diadem", "Pavo real y diadema", "Paon et diadème", "טווס וכתר")),
        myth("artemis", [.easy], .greek, .warHunt, olympian: true, pair: "diana",
             names: mLoc("Artemis", "Artemida", "Artemis", "Artemisa", "Artémis", "ארטמיס"),
             domain: mLoc("Hunt, moon & wilderness", "Łowy, księżyc i dzika przyroda", "Jagd, Mond & Wildnis", "Caza, luna y naturaleza", "Chasse, lune et nature", "ציד, ירח וטבע פראי"),
             symbol: mLoc("Silver bow & deer", "Srebrny łuk i łania", "Silberbogen & Hirsch", "Arco de plata y ciervo", "Arc d'argent et biche", "קשת כסף ואיילה")),
        myth("hephaestus", [.easy], .greek, .wisdomCraft, olympian: true, pair: "vulcan",
             names: mLoc("Hephaestus", "Hefajstos", "Hephaistos", "Hefesto", "Héphaïstos", "הפייסטוס"),
             domain: mLoc("Blacksmithing & fire", "Kowalstwo i ogień", "Schmiedekunst & Feuer", "Forja y fuego", "Forge et feu", "נפחות ואש"),
             symbol: mLoc("Anvil & tongs", "Kowadło i szczypce", "Amboss & Zange", "Yunque y tenazas", "Enclume et pinces", "סדן ומלקחיים")),
        myth("mercury", [.easy], .roman, .wisdomCraft, pair: "hermes",
             names: mLoc("Mercury", "Merkury", "Merkur", "Mercurio", "Mercure", "מרקוריוס"),
             domain: mLoc("Trade, messages & speed", "Handel, wieści i szybkość", "Handel, Botschaften & Eile", "Comercio, mensajes y velocidad", "Commerce, messages et vitesse", "מסחר, מסרים ומהירות"),
             symbol: mLoc("Winged hat & coin pouch", "Skrzydlaty kapelusz i sakiewka", "Flügelhut & Beutel", "Sombrero alado y bolsa", "Chapeau ailé et bourse", "כובע מכונף וארנק מטבעות")),
        myth("minerva", [.easy], .roman, .wisdomCraft, pair: "athena",
             names: mLoc("Minerva", "Minerwa", "Minerva", "Minerva", "Minerve", "מינרווה"),
             domain: mLoc("Wisdom, crafts & arts", "Mądrość, rzemiosło i sztuka", "Weisheit, Handwerk & Kunst", "Sabiduría, artes y oficios", "Sagesse, arts et métiers", "חוכמה, מלאכה ואמנות"),
             symbol: mLoc("Owl & shield", "Sowa i tarcza", "Eule & Schild", "Lechuza y escudo", "Chouette et bouclier", "ינשוף ומגן")),
        myth("pluto", [.easy], .roman, .underworldDeath, pair: "hades",
             names: mLoc("Pluto", "Pluton", "Pluto", "Plutón", "Pluton", "פלוטו"),
             domain: mLoc("Underworld & buried wealth", "Podziemia i skarby ziemi", "Unterwelt & Bodenschätze", "Inframundo y riquezas", "Enfers et richesses cachées", "שאול ואוצרות האדמה"),
             symbol: mLoc("Cornucopia & dark crown", "Róg obfitości i korona", "Füllhorn & Krone", "Cornucopia y corona oscura", "Corne d'abondance", "קרן שפע וכתר כהה")),
        myth("diana", [.easy], .roman, .warHunt, pair: "artemis",
             names: mLoc("Diana", "Diana", "Diana", "Diana", "Diane", "דיאנה"),
             domain: mLoc("Forests, hunting & moon", "Lasy, łowy i księżyc", "Wälder, Jagd & Mond", "Bosques, caza y luna", "Forêts, chasse et lune", "יערות, ציד וירח"),
             symbol: mLoc("Crescent moon & quiver", "Półksiężyc i kołczan", "Mondsichel & Köcher", "Luna creciente y carcaj", "Croissant de lune et carquois", "סהר ואשפת חצים")),
        myth("juno", [.easy], .roman, .sunLove, pair: "hera",
             names: mLoc("Juno", "Junona", "Juno", "Juno", "Junon", "יונו"),
             domain: mLoc("Protection of state & women", "Opiekunka państwa i kobiet", "Schutzgöttin Roms & der Ehe", "Protectora de Roma y la unión", "Protectrice de Rome et du foyer", "מגינת המדינה והנישואין"),
             symbol: mLoc("Peacock & goose", "Paw i gęś", "Pfau & Gans", "Pavo real y ganso", "Paon et oie", "טווס ואווז")),
        myth("osiris", [.easy], .egyptian, .underworldDeath,
             names: mLoc("Osiris", "Ozyrys", "Osiris", "Osiris", "Osiris", "אוזיריס"),
             domain: mLoc("Afterlife, rebirth & judgment", "Zaświaty, odrodzenie i sąd", "Jenseits, Wiedergeburt & Gericht", "Más allá, renacer y juicio", "Au-delà, renaissance et jugement", "חיים שאחרי המוות ותחייה"),
             symbol: mLoc("Crook & flail", "Pastorał i bicz", "Krummstab & Geißel", "Cayado y flagelo", "Crosse et fléau", "מטה רועים ושוט")),
        myth("horus", [.easy], .egyptian, .skyStorm,
             names: mLoc("Horus", "Horus", "Horus", "Horus", "Horus", "הורוס"),
             domain: mLoc("Sky, kingship & protection", "Niebo, władza i ochrona", "Himmel, Königtum & Schutz", "Cielo, realeza y protección", "Ciel, royauté et protection", "שמיים, מלכות והגנה"),
             symbol: mLoc("Falcon head & sacred eye", "Głowa sokoła i Oko Horusa", "Falkenkopf & Udjat-Auge", "Cabeza de halcón y ojo", "Tête de faucon et œil sacré", "ראש בז ועין הורוס")),
        myth("freya", [.easy], .norse, .sunLove,
             names: mLoc("Freya", "Freja", "Freya", "Freya", "Freyja", "פרייה"),
             domain: mLoc("Love, fertility & sorcery", "Miłość, płodność i magia seiðr", "Liebe, Fruchtbarkeit & Zauber", "Amor, fertilidad y magia", "Amour, fertilité et magie", "אהבה, פריון וכישוף"),
             symbol: mLoc("Cat chariot & necklace", "Rydwan z kotów i naszyjnik", "Katzenwagen & Halskette", "Carro de gatos y collar", "Char de chats et collier", "מרכבת חתולים וענק")),
        myth("cerberus", [.easy], .greek, .creatures,
             names: mLoc("Cerberus", "Cerber", "Kerberos", "Cerbero", "Cerbère", "קרברוס"),
             domain: mLoc("Three-headed hound of Hades", "Trójgłowy pies strzegący bram", "Dreiköpfiger Höllenhund", "Perro de tres cabezas", "Chien à trois têtes des Enfers", "כלב תלת-ראשי השומר בשאול"),
             symbol: mLoc("Three heads & serpent tail", "Trzy głowy i wężowy ogon", "Drei Köpfe & Schlangenschwanz", "Tres cabezas y cola de serpiente", "Trois têtes et queue de serpent", "שלושה ראשים וזנב נחש")),
        // Overlap e13..e16 into Medium
        myth("vulcan", [.easy, .medium], .roman, .wisdomCraft, pair: "hephaestus",
             names: mLoc("Vulcan", "Wulkan", "Vulcanus", "Vulcano", "Vulcain", "וולקן"),
             domain: mLoc("Volcanoes & metalworking", "Wulkany i obróbka metali", "Vulkane & Metallkunst", "Volcanes y metalurgia", "Volcans et métallurgie", "הרי געש וחרשות מתכת"),
             symbol: mLoc("Hammer & volcano forge", "Młot i kuźnia wulkanu", "Hammer & Vulkanfeuer", "Martillo y fragua volcánica", "Marteau et forge volcanique", "פטיש וכבשן הר געש")),
        myth("dionysus", [.easy, .medium], .greek, .seaNature, olympian: nil, pair: "bacchus",
             names: mLoc("Dionysus", "Dionizos", "Dionysos", "Dioniso", "Dionysos", "דיוניסוס"),
             domain: mLoc("Wine, theater & festivity", "Wino, teatr i zabawa", "Wein, Theater & Rausch", "Vino, teatro y fiesta", "Vin, théâtre et fête", "יין, תיאטרון וחגיגה"),
             symbol: mLoc("Grapevine & thyrsus", "Winorośl i tyrs", "Weinrebe & Thyrsos", "Vid y tirso", "Vigne et thyrse", "גפן ומטה דיוניסוס")),
        myth("bastet", [.easy, .medium], .egyptian, .sunLove,
             names: mLoc("Bastet", "Bastet", "Bastet", "Bastet", "Bastet", "בסתת"),
             domain: mLoc("Home, cats & joy", "Dom, koty i radość", "Heim, Katzen & Freude", "Hogar, gatos y alegría", "Foyer, chats et joie", "בית, חתולים ושמחה"),
             symbol: mLoc("Cat head & sistrum", "Głowa kota i sistrum", "Katzenkopf & Sistrum", "Cabeza de gato y sistro", "Tête de chat et sistre", "ראש חתול וסיסטרום")),
        myth("minotaur", [.easy, .medium], .greek, .creatures,
             names: mLoc("Minotaur", "Minotaur", "Minotaurus", "Minotauro", "Minotaure", "מינוטאור"),
             domain: mLoc("Bull-headed beast of Crete", "Człowiek z głową byka z Krety", "Stierköpfiges Wesen von Kreta", "Bestia con cabeza de toro", "Monstre à tête de taureau", "מפלצת בעלת ראש שור בכרתים"),
             symbol: mLoc("Cretan Labyrinth", "Kreteński labirynt", "Labyrinth von Knossos", "Laberinto de Creta", "Labyrinthe de Crète", "המבוך של כרתים")),

        // MARK: - Medium (16 new; m13..m16 overlap +Hard)
        myth("demeter", [.medium], .greek, .seaNature, olympian: true, pair: "ceres",
             names: mLoc("Demeter", "Demeter", "Demeter", "Deméter", "Déméter", "דמטר"),
             domain: mLoc("Harvest & grain agriculture", "Zbiory i urodzaj zbóż", "Ernte & Ackerbau", "Cosecha y agricultura", "Moisson et agriculture", "קציר וחקלאות"),
             symbol: mLoc("Wheat sheaf & torch", "Snop zboża i pochodnia", "Ährenbündel & Fackel", "Haz de trigo y antorcha", "Gerbe de blé et torche", "אלומת חיטה ולפיד")),
        myth("persephone", [.medium], .greek, .underworldDeath, pair: "proserpina",
             names: mLoc("Persephone", "Persefona", "Persephone", "Perséfone", "Perséphone", "פרספונה"),
             domain: mLoc("Spring & queen of underworld", "Wiosna i królowa podziemi", "Frühling & Unterweltkönigin", "Primavera y reina infernal", "Printemps et reine des Enfers", "אביב ומלכת השאול"),
             symbol: mLoc("Pomegranate & flowers", "Granat i kwiaty", "Granatapfel & Blumen", "Granada y flores", "Grenade et fleurs", "רימון ופרחים")),
        myth("eros", [.medium], .greek, .sunLove, pair: "cupid",
             names: mLoc("Eros", "Eros", "Eros", "Eros", "Éros", "ארוס"),
             domain: mLoc("Romantic desire & passion", "Pożądanie i miłość", "Verlangen & Liebe", "Deseo y pasión amorosa", "Désir amoureux et passion", "תשוקה ואהבה רומנטית"),
             symbol: mLoc("Bow & tipped arrows", "Łuk i strzały", "Bogen & Pfeile", "Arco y flechas", "Arc et flèches", "קשת וחצים")),
        myth("bacchus", [.medium], .roman, .seaNature, pair: "dionysus",
             names: mLoc("Bacchus", "Bachus", "Bacchus", "Baco", "Bacchus", "בכחוס"),
             domain: mLoc("Wine, revelry & theater", "Wino, uczty i radość", "Wein, Gelage & Bühne", "Vino, júbilo y teatro", "Vin, ivresse et théâtre", "יין, משתאות ותיאטרון"),
             symbol: mLoc("Ivy crown & goblet", "Wieniec z bluszczu i puchar", "Efeukranz & Kelch", "Corona de hiedra y copa", "Couronne de lierre et coupe", "זר קיסוס וגביע")),
        myth("ceres", [.medium], .roman, .seaNature, pair: "demeter",
             names: mLoc("Ceres", "Ceres", "Ceres", "Ceres", "Cérès", "קרס"),
             domain: mLoc("Grain, crops & fertility", "Zboże, plony i urodzaj", "Getreide & Bodenfruchtbarkeit", "Cereal, cultivos y fertilidad", "Céréales et fertilité", "דגן, יבולים ופריון"),
             symbol: mLoc("Sickle & poppy", "Sierp i mak", "Sichel & Mohn", "Hoz y amapola", "Faucille et pavot", "מגל ופרג")),
        myth("cupid", [.medium], .roman, .sunLove, pair: "eros",
             names: mLoc("Cupid", "Kupidyn", "Amor", "Cupido", "Cupidon", "קופידון"),
             domain: mLoc("Affection & attraction", "Uczucie i zauroczenie", "Zuneigung & Verliebtheit", "Afecto y atracción", "Affection et attirance", "חיבה ומשיכה"),
             symbol: mLoc("Golden arrows & wings", "Złote strzały i skrzydła", "Goldene Pfeile & Flügel", "Flechas de oro y alas", "Flèches d'or et ailes", "חצי זהב וכנפיים")),
        myth("thoth", [.medium], .egyptian, .wisdomCraft,
             names: mLoc("Thoth", "Tot", "Thot", "Thot", "Thot", "תחות"),
             domain: mLoc("Writing, moon & knowledge", "Pismo, księżyc i wiedza", "Schrift, Mond & Wissen", "Escritura, luna y saber", "Écriture, lune et savoir", "כתיבה, ירח וידע"),
             symbol: mLoc("Ibis head & reed palette", "Głowa ibisa i paleta pisarza", "Ibiskopf & Schreibpalette", "Cabeza de ibis y paleta", "Tête d'ibis et calame", "ראש איביס וקסת סופרים")),
        myth("set", [.medium], .egyptian, .skyStorm,
             names: mLoc("Set", "Set", "Seth", "Set", "Seth", "סת"),
             domain: mLoc("Chaos, storms & deserts", "Chaos, burze i pustynie", "Chaos, Sturm & Wüste", "Caos, tormentas y desierto", "Chaos, tempêtes et désert", "כאוס, סופות ומדבר"),
             symbol: mLoc("Was scepter & desert animal", "Berło was i zwierzę Seta", "Was-Zepter & Sethtier", "Cetro uas y animal del desierto", "Sceptre ouas et créature du désert", "שרביט וואס וחיה מדברית")),
        myth("heimdall", [.medium], .norse, .skyStorm,
             names: mLoc("Heimdall", "Heimdall", "Heimdall", "Heimdall", "Heimdall", "היימדאל"),
             domain: mLoc("Watchman of the rainbow bridge", "Strażnik tęczowego mostu", "Wächter der Regenbogenbrücke", "Guardián del puente arcoíris", "Gardien du pont arc-en-ciel", "שומר גשר הקשת בענן"),
             symbol: mLoc("Horn Gjallarhorn", "Róg Gjallarhorn", "Horn Gjallarhorn", "Cuerno Gjallarhorn", "Cor Gjallarhorn", "הקרן גיאלארהורן")),
        myth("hel", [.medium], .norse, .underworldDeath,
             names: mLoc("Hel", "Hel", "Hel", "Hel", "Hel", "הל"),
             domain: mLoc("Ruler of the Norse dead", "Władczyni nordyckich zaświatów", "Herrin des nordischen Totenreichs", "Señora del reino nórdico muerto", "Souveraine du royaume des morts", "שליטת ממלכת המתים הנורדית"),
             symbol: mLoc("Half-living face & throne", "Pół-żywe oblicze i tron", "Zweifaches Antlitz", "Rostro bipartito", "Visage mi-vivant mi-mort", "פנים חצי-חיות חצי-מתות")),
        myth("fenrir", [.medium], .norse, .creatures,
             names: mLoc("Fenrir", "Fenrir", "Fenrir", "Fenrir", "Fenrir", "פנריר"),
             domain: mLoc("Giant wolf bound for Ragnarök", "Wielki wilk skuty przed Ragnarökiem", "Riesenwolf des Ragnarök", "Lobo gigante del Ragnarök", "Loup géant du Ragnarök", "זאב ענק הכבול לראגנארוק"),
             symbol: mLoc("Magical ribbon Gleipnir", "Magiczna wstęga Gleipnir", "Fessel Gleipnir", "Atadura Gleipnir", "Lien magique Gleipnir", "כבל הפלא גלייפניר")),
        myth("prometheus", [.medium], .greek, .wisdomCraft,
             names: mLoc("Prometheus", "Prometeusz", "Prometheus", "Prometeo", "Prométhée", "פרומתאוס"),
             domain: mLoc("Foresight & gift of fire", "Przewidywanie i dar ognia", "Voraussicht & Feuerbringer", "Previsión y don del fuego", "Prévoyance et don du feu", "חזון ומתנת האש"),
             symbol: mLoc("Stolen hearth flame", "Skradziony płomień ognia", "Gestohlenes Feuer", "Llama robada", "Flamme dérobée", "להבת האש הגנובה")),
        // Overlap m13..m16 into Hard
        myth("hestia", [.medium, .hard], .greek, .sunLove, olympian: nil, pair: "vesta",
             names: mLoc("Hestia", "Hestia", "Hestia", "Hestia", "Hestia", "הסטיה"),
             domain: mLoc("Hearth, home & family peace", "Ognisko domowe i pokój", "Herd, Heim & Frieden", "Hogar, casa y paz familiar", "Foyer domestique et paix", "אח, בית ושלום משפחתי"),
             symbol: mLoc("Sacred ever-burning fire", "Wiecznie płonący ogień", "Heiliges Herdfeuer", "Fuego sagrado perenne", "Feu sacré éternel", "אש קודש תמידית")),
        myth("vesta", [.medium, .hard], .roman, .sunLove, pair: "hestia",
             names: mLoc("Vesta", "Westa", "Vesta", "Vesta", "Vesta", "וסטה"),
             domain: mLoc("Sacred flame of Rome", "Święty ogień Rzymu", "Heiliges Feuer Roms", "Llama sagrada de Roma", "Flamme sacrée de Rome", "אש הקודש של רומא"),
             symbol: mLoc("Round hearth temple", "Okrągła świątynia ognia", "Rundtempel & Flamme", "Templo circular del fuego", "Temple rond du feu", "מקדש האש העגול")),
        myth("tyr", [.medium, .hard], .norse, .warHunt,
             names: mLoc("Tyr", "Tyr", "Tyr", "Tyr", "Týr", "טיר"),
             domain: mLoc("Single combat, law & oaths", "Pojedynki, prawo i przysięgi", "Zweikampf, Recht & Schwur", "Combate, ley y juramentos", "Duel, loi et serments", "דו-קרב, חוק ושבועות"),
             symbol: mLoc("One hand & war sword", "Jedna dłoń i miecz", "Eine Hand & Schwert", "Una mano y espada", "Main unique et épée", "יד אחת וחרב מלחמה")),
        myth("sobek", [.medium, .hard], .egyptian, .seaNature,
             names: mLoc("Sobek", "Sobek", "Sobek", "Sobek", "Sobek", "סובק"),
             domain: mLoc("Nile fertility & raw power", "Żyzność Nilu i potęga", "Nilfruchtbarkeit & Kraft", "Fertilidad del Nilo y poder", "Fertilité du Nil et force", "פוריות הנילוס ועוצמה"),
             symbol: mLoc("Crocodile head & reeds", "Głowa krokodyla i trzciny", "Krokodilkopf & Schilf", "Cabeza de cocodrilo y juncos", "Tête de crocodile et roseaux", "ראש תנין וקני סוף")),

        // MARK: - Hard (16 new; h13..h16 overlap +Ultimate)
        myth("cronus", [.hard], .greek, .seaNature, pair: "saturn",
             names: mLoc("Cronus", "Kronos", "Kronos", "Crono", "Cronos", "קרונוס"),
             domain: mLoc("Titan of time & harvests", "Tytan czasu i plonów", "Titan der Zeit & Ernte", "Titán del tiempo y la siega", "Titan du temps et des moissons", "טיטאן הזמן והקציר"),
             symbol: mLoc("Adamantine sickle", "Stalowy sierp", "Sichel der Titanen", "Hoz de diamante", "Faucille des Titans", "מגל יהלום")),
        myth("saturn", [.hard], .roman, .seaNature, pair: "cronus",
             names: mLoc("Saturn", "Saturn", "Saturn", "Saturno", "Saturne", "סטורן"),
             domain: mLoc("Sowing, abundance & golden age", "Siew, obfitość i złoty wiek", "Aussaat & Goldenes Zeitalter", "Siembra, abundancia y edad de oro", "Semailles et âge d'or", "זריעה, שפע ותור הזהב"),
             symbol: mLoc("Scythe & grain", "Kosa i ziarno", "Sense & Saat", "Guadaña y grano", "Faux et grain", "חרמש וזרעים")),
        myth("proserpina", [.hard], .roman, .underworldDeath, pair: "persephone",
             names: mLoc("Proserpina", "Prozerpina", "Proserpina", "Proserpina", "Proserpine", "פרוסרפינה"),
             domain: mLoc("Seasonal rebirth & shades", "Odrodzenie pór roku i cienie", "Jahreszeiten & Unterwelt", "Ciclo estacional y sombras", "Renouveau des saisons et ombres", "תחיית עונות השנה והצללים"),
             symbol: mLoc("Spring blossoms & seeds", "Wiosenne kwiaty i nasiona", "Frühlingsblüten", "Flores primaverales", "Fleurs de printemps", "פרחי אביב וזרעים")),
        myth("janus", [.hard], .roman, .wisdomCraft,
             names: mLoc("Janus", "Janus", "Janus", "Jano", "Janus", "יאנוס"),
             domain: mLoc("Doorways, beginnings & endings", "Bramy, początki i końce", "Tore, Anfang & Ende", "Puertas, inicios y finales", "Portes, débuts et fins", "שערים, התחלות וסיומים"),
             symbol: mLoc("Two opposite faces & key", "Dwie twarze i klucz", "Doppelgesicht & Schlüssel", "Dos rostros opuestos y llave", "Double visage et clé", "שני פנים מנוגדים ומפתח")),
        myth("nike", [.hard], .greek, .warHunt, pair: "victoria",
             names: mLoc("Nike", "Nike", "Nike", "Niké", "Niké", "ניקה"),
             domain: mLoc("Victory in war & games", "Zwycięstwo w boju i sporcie", "Sieg in Kampf & Spiel", "Victoria en guerra y juegos", "Victoire au combat et aux jeux", "ניצחון בקרב ובתחרויות"),
             symbol: mLoc("Wings & laurel wreath", "Skrzydła i wieniec laurowy", "Flügel & Lorbeerkranz", "Alas y corona de laurel", "Ailes et couronne de laurier", "כנפיים וזר דפנה")),
        myth("victoria", [.hard], .roman, .warHunt, pair: "nike",
             names: mLoc("Victoria", "Wiktoria", "Victoria", "Victoria", "Victoire", "ויקטוריה"),
             domain: mLoc("Triumph over foes & fate", "Triumf i chwała zwycięstwa", "Triumph & Siegesruhm", "Triunfo sobre adversarios", "Triomphe et gloire", "ניצחון ותהילה"),
             symbol: mLoc("Palm branch & wreath", "Gałązka palmy i wieniec", "Palmzweig & Kranz", "Rama de palma y corona", "Palme et couronne", "כף תמר וזר")),
        myth("frigg", [.hard], .norse, .sunLove,
             names: mLoc("Frigg", "Frigg", "Frigg", "Frigg", "Frigg", "פריג"),
             domain: mLoc("Queen of Asgard & foresight", "Królowa Asgardu i wróżbiarstwo", "Königin von Asgard", "Reina de Asgard y destino", "Reine d'Asgard et destin", "מלכת אסגארד וראיית הנולד"),
             symbol: mLoc("Spindle & falcon cloak", "Wrzeciono i płaszcz z piór", "Spindel & Falkengewand", "Huso y capa de halcón", "Fuseau et cape de faucon", "כישור וגלימת בז")),
        myth("baldr", [.hard], .norse, .sunLove,
             names: mLoc("Baldr", "Baldur", "Balder", "Balder", "Baldr", "בלדר"),
             domain: mLoc("Light, purity & peace", "Światło, czystość i pokój", "Licht, Reinheit & Frieden", "Luz, pureza y paz", "Lumière, pureté et paix", "אור, טוהר ושלום"),
             symbol: mLoc("Mistletoe branch", "Gałązka jemioły", "Mistelzweig", "Rama de muérdago", "Branche de gui", "ענף דבקון")),
        myth("jormungandr", [.hard], .norse, .creatures,
             names: mLoc("Jörmungandr", "Jörmungandr", "Jörmungandr", "Jörmungandr", "Jörmungand", "יורמונגנד"),
             domain: mLoc("Sea serpent encircling Midgard", "Wąż morski oplatający świat", "Weltschlange im Ozean", "Serpiente marina del mundo", "Serpent-monde des océans", "נחש הים המקיף את העולם"),
             symbol: mLoc("Tail biting coiled body", "Ciało z ogonem w pysku", "Ring aus Schuppen", "Cuerpo enroscado", "Anneau serpentin", "גוף מפותל הנושך את זנבו")),
        myth("sekhmet", [.hard], .egyptian, .warHunt,
             names: mLoc("Sekhmet", "Sachmet", "Sachmet", "Sejmet", "Sekhmet", "סח'מת"),
             domain: mLoc("Fierce war & desert plague", "Gwałtowna wojna i zaraza", "Krieg & glühender Zorn", "Guerra fiera y peste", "Guerre ardente et fléaux", "מלחמה עזה ומגפה"),
             symbol: mLoc("Lioness head & sun disk", "Głowa lwicy i tarcza słońca", "Löwenkopf & Sonnenscheibe", "Cabeza de leona y disco solar", "Tête de lionne et disque solaire", "ראש לביאה ודיסק השמש")),
        myth("hathor", [.hard], .egyptian, .sunLove,
             names: mLoc("Hathor", "Hathor", "Hathor", "Hathor", "Hathor", "חתחור"),
             domain: mLoc("Joy, dance & motherhood", "Radość, taniec i macierzyństwo", "Freude, Tanz & Musik", "Alegría, danza y música", "Joie, danse et musique", "שמחה, ריקוד ומוזיקה"),
             symbol: mLoc("Cow horns & sun disk", "Krowie rogi i dysk słońca", "Kuhhörner & Sonnenscheibe", "Cuernos de vaca y disco solar", "Cornes de vache et disque solaire", "קרני פרה ודיסק השמש")),
        myth("maat", [.hard], .egyptian, .wisdomCraft,
             names: mLoc("Ma'at", "Maat", "Maat", "Maat", "Maât", "מאעת"),
             domain: mLoc("Truth, justice & cosmic order", "Prawda, sprawiedliwość i ład", "Wahrheit, Recht & Ordnung", "Verdad, justicia y orden", "Vérité, justice et ordre", "אמת, צדק וסדר קוסמי"),
             symbol: mLoc("Ostrich feather of truth", "Strusie pióro prawdy", "Straußenfeder", "Pluma de avestruz", "Plume d'autruche", "נוצת יען האמת")),
        // Overlap h13..h16 into Ultimate
        myth("pan", [.hard, .ultimate], .greek, .seaNature,
             names: mLoc("Pan", "Pan", "Pan", "Pan", "Pan", "פאן"),
             domain: mLoc("Pastures, flocks & wild woods", "Pastwiska, stada i lasy", "Weiden, Herden & Wälder", "Pastos, rebaños y bosques", "Pâturages, troupeaux et bois", "מרעה, עדרים ויערות"),
             symbol: mLoc("Goat legs & panpipes", "Koźle nogi i fletnia", "Bocksbeine & Panflöte", "Patas de cabra y siringa", "Pattes de bouc et flûte", "רגלי עז וחליל רועים")),
        myth("atlas", [.hard, .ultimate], .greek, .skyStorm,
             names: mLoc("Atlas", "Atlas", "Atlas", "Atlas", "Atlas", "אטלס"),
             domain: mLoc("Titan holding up the heavens", "Tytan dźwigający sklepienie", "Titan, Träger des Himmels", "Titán que sostiene el cielo", "Titan portant la voûte céleste", "טיטאן הנושא את השמיים"),
             symbol: mLoc("Celestial globe on shoulders", "Sfera niebieska na barkach", "Himmelskugel auf Schultern", "Esfera celeste sobre hombros", "Sphère céleste sur l'épaule", "כיפת שמיים על כתפיו")),
        myth("sleipnir", [.hard, .ultimate], .norse, .creatures,
             names: mLoc("Sleipnir", "Sleipnir", "Sleipnir", "Sleipnir", "Sleipnir", "סלייפניר"),
             domain: mLoc("Odin's eight-legged steed", "Ośmionogi rumak Odyna", "Odins achtbeiniges Ross", "Corcel de ocho patas de Odín", "Destrier à huit pattes d'Odin", "סוסו בעל שמונה הרגליים של אודין"),
             symbol: mLoc("Eight galloping legs", "Osiem nóg w galopie", "Acht Beine", "Ocho patas", "Huit jambes", "שמונה רגליים דוהרות")),
        myth("hydra", [.hard, .ultimate], .greek, .creatures,
             names: mLoc("Lernaean Hydra", "Hydra lernejska", "Lernäische Hydra", "Hidra de Lerna", "Hydre de Lerne", "הידרה מלרנה"),
             domain: mLoc("Regenerating multi-head serpent", "Wąż odradzający głowy", "Vielköpfige Wasserschlange", "Serpiente cuyas cabezas renacen", "Serpent aux têtes renaissantes", "נחש מים שראשיו צומחים מחדש"),
             symbol: mLoc("Regrowing venomous heads", "Odrastające jadowite głowy", "Nachwachsende Schlangenköpfe", "Cabezas venenosas", "Têtes venimeuses", "ראשים ארסיים מתחדשים")),

        // MARK: - Ultimate (16 new; u13..u16 overlap +Godlike)
        myth("hecate", [.ultimate], .greek, .wisdomCraft,
             names: mLoc("Hecate", "Hekate", "Hekate", "Hécate", "Hécate", "הקטה"),
             domain: mLoc("Witchcraft, crossroads & night", "Magia, rozdroża i noc", "Hexerei, Kreuzungen & Nacht", "Brujería, cruces y noche", "Sorcellerie, carrefours et nuit", "כישוף, צמתים ולילה"),
             symbol: mLoc("Twin torches & triple form", "Dwie pochodnie i potrójna postać", "Zwei Fackeln & Drei Gestalten", "Dos antorchas y triple forma", "Deux torches et triple visage", "שני לפידים ודמות משולשת")),
        myth("eos", [.ultimate], .greek, .skyStorm, pair: "aurora",
             names: mLoc("Eos", "Eos", "Eos", "Eos", "Éos", "אאוס"),
             domain: mLoc("Dawn opening the day", "Jutrzenka otwierająca dzień", "Morgenröte", "Alba que abre el día", "Aurore ouvrant le jour", "השחר הפותח את היום"),
             symbol: mLoc("Rosy-fingered wings", "Różane palce i skrzydła", "Rosenfinger & Flügel", "Dedos rosados y alas", "Doigts de rose et ailes", "אצבעות ורודות וכנפיים")),
        myth("aurora", [.ultimate], .roman, .skyStorm, pair: "eos",
             names: mLoc("Aurora", "Aurora", "Aurora", "Aurora", "Aurore", "אורורה"),
             domain: mLoc("Roman goddess of early dawn", "Rzymska bogini świtu", "Römische Göttin der Morgendämmerung", "Diosa romana del amanecer", "Déesse romaine de l'aube", "אלת השחר הרומית"),
             symbol: mLoc("Golden dawn chariot", "Złoty rydwan świtu", "Wagen der Morgenröte", "Carro dorado del alba", "Char doré de l'aube", "מרכבת הזהב של השחר")),
        myth("hypnos", [.ultimate], .greek, .underworldDeath, pair: "somnus",
             names: mLoc("Hypnos", "Hypnos", "Hypnos", "Hipnos", "Hypnos", "היפנוס"),
             domain: mLoc("Sleep & restful dreams", "Sen i ukojenie", "Schlaf & Ruhe", "Sueño y reposo", "Sommeil et repos", "שינה ומנוחה"),
             symbol: mLoc("Poppy branch & brow wings", "Gałązka maku i skrzydełka", "Mohnstängel & Flügel", "Rama de amapola", "Rameau de pavot", "ענף פרג וכנפיים")),
        myth("somnus", [.ultimate], .roman, .underworldDeath, pair: "hypnos",
             names: mLoc("Somnus", "Somnus", "Somnus", "Somno", "Somnus", "סומנוס"),
             domain: mLoc("Slumber & silent night", "Głęboki sen i cisza nocy", "Tiefer Schlaf & Stille", "Letargo y noche serena", "Sommeil profond et nuit", "תרדמה ולילה שקט"),
             symbol: mLoc("Horn of sleep nectar", "Róg z nektarem snu", "Schlafhorn", "Cuerno del sueño", "Corne du sommeil", "קרן שינה")),
        myth("charon", [.ultimate], .greek, .underworldDeath,
             names: mLoc("Charon", "Charon", "Charon", "Caronte", "Charon", "כארון"),
             domain: mLoc("Ferryman of the River Styx", "Przewoźnik dusz przez Styks", "Fährmann über den Styx", "Barquero del río Estigia", "Passeur des âmes sur le Styx", "ספן המתים בנהר הסטיקס"),
             symbol: mLoc("Wooden skiff & obol coin", "Łódź i obol pod język", "Fähre & Obolus", "Barca y óbolo", "Barque et obole", "סירה ומטבע אובול")),
        myth("freyr", [.ultimate], .norse, .seaNature,
             names: mLoc("Freyr", "Frejr", "Freyr", "Freyr", "Freyr", "פרייר"),
             domain: mLoc("Sunlight, peace & bounty", "Słońce, pokój i urodzaj", "Sonnenschein, Friede & Ernte", "Luz solar, paz y cosecha", "Soleil, paix et abondance", "אור שמש, שלום ושפע"),
             symbol: mLoc("Golden boar Gullinbursti", "Złoty dzik Gullinbursti", "Goldener Eber", "Jabalí dorado Gullinbursti", "Sanglier d'or", "חזיר הבר הזהוב")),
        myth("njord", [.ultimate], .norse, .seaNature,
             names: mLoc("Njörðr", "Njord", "Njörd", "Njörðr", "Njörd", "ניורד"),
             domain: mLoc("Coastal winds & seafarers", "Wiatry przybrzeżne i żeglarze", "Küstenwinde & Seefahrt", "Vientos marinos y navegantes", "Vents côtiers et marins", "רוחות החוף ויורדי הים"),
             symbol: mLoc("Calm sea & wooden ship", "Spokojne morze i okręt", "Schiff & Küste", "Barco y mar calmo", "Navire et mer calme", "ים רגוע וספינת עץ")),
        myth("idunn", [.ultimate], .norse, .seaNature,
             names: mLoc("Idunn", "Idunn", "Idun", "Idunn", "Idunn", "אידון"),
             domain: mLoc("Keeper of youth's apples", "Strażniczka jabłek młodości", "Hüterin der Jugendäpfel", "Guardiana de las manzanas", "Gardienne des pommes d'or", "שומרת תפוחי הנעורים"),
             symbol: mLoc("Basket of golden apples", "Kosz złotych jabłek", "Korb goldener Äpfel", "Cesta de manzanas doradas", "Panier de pommes d'or", "סל תפוחי זהב")),
        myth("skadi", [.ultimate], .norse, .warHunt,
             names: mLoc("Skadi", "Skadi", "Skadi", "Skadi", "Skadi", "סקאדי"),
             domain: mLoc("Winter mountains & bowhunting", "Zimowe góry i łowiectwo", "Winterberge & Bogenjagd", "Montañas nevadas y caza", "Montagnes d'hiver et chasse", "הרי חורף וציד בקשת"),
             symbol: mLoc("Skis & hunting bow", "Narty i łuk myśliwski", "Ski & Jagdbogen", "Esquís y arco de caza", "Skis et arc de chasse", "מגלשיים וקשת ציד")),
        myth("ptah", [.ultimate], .egyptian, .wisdomCraft,
             names: mLoc("Ptah", "Ptah", "Ptah", "Ptah", "Ptah", "פתח"),
             domain: mLoc("Architects, sculptors & creation", "Architekci, rzeźbiarze i tworzenie", "Baumeister, Künstler & Schöpfung", "Arquitectos y creación", "Architectes et création", "אדריכלים, פסלים ובריאה"),
             symbol: mLoc("Mummy shroud & Djed pillar", "Całun i filar dżed", "Djed-Pfeiler", "Pilar dyed", "Pilier djed", "עמוד ג'ד ותכריכים")),
        myth("nut", [.ultimate], .egyptian, .skyStorm,
             names: mLoc("Nut", "Nut", "Nut", "Nut", "Nout", "נות"),
             domain: mLoc("Starry night sky arch", "Gwieździste sklepienie nieba", "Sternenhimmel", "Bóveda celeste estrellada", "Voûte étoilée du ciel", "כיפת שמי הלילה זרועת הכוכבים"),
             symbol: mLoc("Star-studded arched body", "Wygięte ciało pełne gwiazd", "Sternenkörper", "Cuerpo arqueado con estrellas", "Corps arqué constellé d'étoiles", "גוף מקושת בכוכבים")),
        // Overlap u13..u16 into Godlike
        myth("eris", [.ultimate, .godlike], .greek, .warHunt, pair: "discordia",
             names: mLoc("Eris", "Eris", "Eris", "Eris", "Éris", "אריס"),
             domain: mLoc("Strife, rivalry & discord", "Niezgoda, spór i rywalizacja", "Zwietracht & Streit", "Discordia y rivalidad", "Discorde et rivalité", "מריבה, סכסוך ויריבות"),
             symbol: mLoc("Golden apple of discord", "Złote jabłko niezgody", "Goldener Zankapfel", "Manzana dorada de la discordia", "Pomme d'or de la discorde", "תפוח הזהב של המריבה")),
        myth("discordia", [.ultimate, .godlike], .roman, .warHunt, pair: "eris",
             names: mLoc("Discordia", "Dyskordia", "Discordia", "Discordia", "Discorde", "דיסקורדיה"),
             domain: mLoc("Quarrels & broken harmony", "Kłótnie i chaos społeczny", "Hader & Zwist", "Riñas y ruptura de la paz", "Querelles et dissension", "קטטות והפרת הרמוניה"),
             symbol: mLoc("Serpents & torn scroll", "Węże i podarty zwój", "Schlangen & zerrissenes Band", "Serpientes y pergamino roto", "Serpents et bande déchirée", "נחשים ומגילה קרועה")),
        myth("geb", [.ultimate, .godlike], .egyptian, .seaNature,
             names: mLoc("Geb", "Geb", "Geb", "Geb", "Geb", "גב"),
             domain: mLoc("Earth, soil & earthquakes", "Ziemia, gleba i wstrząsy", "Erde, Boden & Beben", "Tierra, suelo y sismos", "Terre, sol et séismes", "אדמה, קרקע ורעידות אדמה"),
             symbol: mLoc("Goose crowned over earth", "Gęś na głowie", "Gans als Krone", "Oca sobre la cabeza", "Oie couronnant sa tête", "אווז ככתר על ראשו")),
        myth("apophis", [.ultimate, .godlike], .egyptian, .creatures,
             names: mLoc("Apophis (Apep)", "Apopis (Apep)", "Apophis (Apep)", "Apofis (Apep)", "Apophis (Apep)", "אפופיס (אפפ)"),
             domain: mLoc("Chaos serpent fighting Ra", "Wąż chaosu walczący z Ra", "Chaosschlange gegen Re", "Serpiente del caos contra Ra", "Serpent du chaos ennemi de Rê", "נחש הכאוס הנלחם באל רע"),
             symbol: mLoc("Endless coiled shadow serpent", "Nieskończony wąż mroku", "Schattenschlange", "Serpiente sombría", "Serpent des ténèbres", "נחש אפלה מפותל")),

        // MARK: - Godlike (16 new + 4 overlap = 20)
        myth("nemesis", [.godlike], .greek, .wisdomCraft,
             names: mLoc("Nemesis", "Nemezis", "Nemesis", "Némesis", "Némésis", "נמסיס"),
             domain: mLoc("Retribution against hubris", "Kara za pychę i niesprawiedliwość", "Vergeltung gegen Hochmut", "Castigo contra la soberbia", "Châtiment contre l'orgueil", "גמול ונקם כנגד גאווה"),
             symbol: mLoc("Measuring rod & whip", "Miarka sprawiedliwości i bicz", "Messstab & Geißel", "Vara de medida y látigo", "Coudée et fouet", "אמת מידה ושוט")),
        myth("thanatos", [.godlike], .greek, .underworldDeath,
             names: mLoc("Thanatos", "Tanatos", "Thanatos", "Tánatos", "Thanatos", "תנטוס"),
             domain: mLoc("Peaceful death personified", "Uosobienie spokojnej śmierci", "Personifikation des Todes", "Muerte serena personificada", "Personnification de la mort", "האנשת המוות השקט"),
             symbol: mLoc("Inverted extinguished torch", "Odwrócona zgaszona pochodnia", "Umgedrehte Fackel", "Antorcha invertida", "Torche renversée éteinte", "לפיד כבוי והפוך")),
        myth("morpheus", [.godlike], .greek, .underworldDeath,
             names: mLoc("Morpheus", "Morfeusz", "Morpheus", "Morfeo", "Morphée", "מורפאוס"),
             domain: mLoc("Shaper of human dreams", "Kształtowanie ludzkich snów", "Gestalter der Menschenträume", "Formador de los sueños", "Façonneur des songes", "מעצב החלומות האנושיים"),
             symbol: mLoc("Poppy blossoms & wings", "Kwiaty maku i skrzydła", "Mohnblüten & Flügel", "Amapolas y alas", "Pavots et ailes", "פרחי פרג וכנפיים")),
        myth("iris", [.godlike], .greek, .skyStorm,
             names: mLoc("Iris", "Iris", "Iris", "Iris", "Iris", "איריס"),
             domain: mLoc("Rainbow & divine messages", "Tęcza i boskie wiadomości", "Regenbogen & Botschaften", "Arcoíris y mensajes divinos", "Arc-en-ciel et messages", "קשת בענן ומסרים אלוהיים"),
             symbol: mLoc("Golden wings & water pitcher", "Złote skrzydła i dzban", "Goldflügel & Kanne", "Alas doradas y cántaro", "Ailes d'or et aiguière", "כנפי זהב וכד מים")),
        myth("flora", [.godlike], .roman, .seaNature,
             names: mLoc("Flora", "Flora", "Flora", "Flora", "Flore", "פלורה"),
             domain: mLoc("Flowers & blossoming spring", "Kwiaty i rozkwit wiosny", "Blumen & Frühlingsblüte", "Flores y floración primaveral", "Fleurs et éclosion printanière", "פרחים ופריחת האביב"),
             symbol: mLoc("Garland of fresh blooms", "Wieniec ze świeżych kwiatów", "Blütenkranz", "Guirnalda de flores", "Guirlande fleurie", "זר פרחים טריים")),
        myth("bellona", [.godlike], .roman, .warHunt,
             names: mLoc("Bellona", "Bellona", "Bellona", "Belona", "Bellone", "בלונה"),
             domain: mLoc("Roman goddess of war fury", "Rzymska bogini szału wojennego", "Römische Kriegsgöttin", "Diosa romana de la furia bélica", "Déesse romaine de la guerre", "אלת זעם המלחמה הרומית"),
             symbol: mLoc("War chariot & flaming torch", "Rydwan wojenny i pochodnia", "Streitwagen & Fackel", "Carro de guerra y antorcha", "Char de guerre et torche", "מרכבת קרב ולפיד")),
        myth("fortuna", [.godlike], .roman, .wisdomCraft,
             names: mLoc("Fortuna", "Fortuna", "Fortuna", "Fortuna", "Fortune", "פורטונה"),
             domain: mLoc("Luck, chance & shifting fate", "Szczęście, traf i zmienny los", "Glück, Zufall & Schicksal", "Suerte, azar y destino", "Chance, hasard et destin", "מזל, גורל ותפניות החיים"),
             symbol: mLoc("Spinning wheel of fortune", "Koło fortuny", "Schicksalsrad", "Rueda de la fortuna", "Roue de la fortune", "גלגל המזל")),
        myth("bragi", [.godlike], .norse, .wisdomCraft,
             names: mLoc("Bragi", "Bragi", "Bragi", "Bragi", "Bragi", "בראגי"),
             domain: mLoc("Skaldic poetry & eloquence", "Poezja skaldów i wymowność", "Dichtkunst & Beredsamkeit", "Poesía escáldica y oratoria", "Poésie scaldique et éloquence", "שירה נורדית ורהיטות"),
             symbol: mLoc("Harp & carved tongue runes", "Harfa i runy na języku", "Harfe & Zungenrunen", "Arpa y runas", "Harpe et runes", "נבל ורונות")),
        myth("vidar", [.godlike], .norse, .warHunt,
             names: mLoc("Vidar", "Widar", "Widar", "Vidar", "Vidar", "וידאר"),
             domain: mLoc("Silence & vengeance for Odin", "Cisza i pomsta za Odyna", "Schweigen & Rache für Odin", "Silencio y venganza de Odín", "Silence et vengeance d'Odin", "שתיקה ונקמת אודין"),
             symbol: mLoc("Indestructible leather shoe", "Niezniszczalny skórzany but", "Eisenbeschlagener Schuh", "Zapato indestructible", "Chaussure indestructible", "נעל עור בלתי ניתנת להריסה")),
        myth("ullr", [.godlike], .norse, .warHunt,
             names: mLoc("Ullr", "Ull", "Ullr", "Ullr", "Ull", "אול"),
             domain: mLoc("Archery, skating & winter", "Łucznictwo, narty i zima", "Bogenschießen & Winter", "Tiro con arco e invierno", "Tir à l'arc et hiver", "קשתות, החלקה וחורף"),
             symbol: mLoc("Yew bow & wooden shield", "Łuk cisowy i tarcza", "Eibenbogen & Schild", "Arco de tejo y escudo", "Arc d'if et bouclier", "קשת טקסוס ומגן עץ")),
        myth("nidhogg", [.godlike], .norse, .creatures,
             names: mLoc("Níðhöggr", "Nidhogg", "Nidhöggr", "Níðhöggr", "Nídhögg", "נידהוג"),
             domain: mLoc("Dragon gnawing Yggdrasil's roots", "Smok gryzący korzenie Yggdrasila", "Drache an Yggdrasils Wurzeln", "Dragón en las raíces del fresno", "Dragon rongeant Yggdrasil", "דרקון המכרסם את שורשי יגדראסיל"),
             symbol: mLoc("Coiled root-eating dragon", "Smok opleciony wokół korzeni", "Wurzeldrache", "Dragón de las raíces", "Dragon des racines", "דרקון השורשים")),
        myth("nephthys", [.godlike], .egyptian, .underworldDeath,
             names: mLoc("Nephthys", "Neftyda", "Nephthys", "Neftis", "Nephtys", "נפתיס"),
             domain: mLoc("Mourning, night & protection", "Żałoba, noc i opieka nad zmarłymi", "Trauer, Nacht & Totenschutz", "Duelo, noche y amparo", "Deuil, nuit et protection", "אבל, לילה והגנה על המתים"),
             symbol: mLoc("House-basket hieroglyph", "Hieroglif domu z koszem", "Hauskorb-Zeichen", "Jeroglífico de casa", "Hiéroglyphe de demeure", "סמל הבית והסל")),
        myth("khonsu", [.godlike], .egyptian, .skyStorm,
             names: mLoc("Khonsu", "Chonsu", "Chons", "Jonsu", "Khonsou", "ח'ונסו"),
             domain: mLoc("Moon & traveler of the sky", "Księżyc i nocny wędrowiec", "Mond & Himmelswanderer", "Luna y viajero celeste", "Lune et voyageur nocturne", "ירח ונווד השמיים"),
             symbol: mLoc("Crescent & full lunar disk", "Półksiężyc i pełnia", "Mondsichel & Mondscheibe", "Creciente y disco lunar", "Croissant et disque lunaire", "סהר ודיסק ירח מלא")),
        myth("khepri", [.godlike], .egyptian, .sunLove,
             names: mLoc("Khepri", "Chepri", "Chepri", "Jepri", "Khépri", "ח'פרי"),
             domain: mLoc("Rising morning sun & renewal", "Poranne słońce i odnowa", "Morgensonne & Erneuerung", "Sol naciente y renovación", "Soleil levant et renouveau", "שמש הבוקר והתחדשות"),
             symbol: mLoc("Scarab beetle rolling sun", "Skarabeusz toczący słońce", "Skarabäus-Käfer", "Escarabajo sagrado", "Scarabée solaire", "חיפושית פרעה המגלגלת שמש")),
        myth("khnum", [.godlike], .egyptian, .seaNature,
             names: mLoc("Khnum", "Chnum", "Chnum", "Jnum", "Khnoum", "ח'נום"),
             domain: mLoc("Nile source & potter of souls", "Źródła Nilu i garncarz ludzi", "Nilquelle & Töpfer der Menschen", "Fuente del Nilo y alfarero", "Source du Nil et potier", "מקור הנילוס ויוצר הנשמות מחימר"),
             symbol: mLoc("Ram head & potter's wheel", "Głowa barana i koło garncarskie", "Widderkopf & Töpferscheibe", "Cabeza de carnero y torno", "Tête de bélier et tour de potier", "ראש איל ואובניים")),
        myth("ammit", [.godlike], .egyptian, .creatures,
             names: mLoc("Ammit", "Ammit", "Ammit", "Ammit", "Ammout", "עמית"),
             domain: mLoc("Devourer of heavy hearts", "Pożeraczka niegodziwych serc", "Fresserin der schweren Herzen", "Devoradora de corazones impuros", "Dévoreuse des cœurs lourds", "אוכלת הלבבות הכבדים במשפט המתים"),
             symbol: mLoc("Crocodile, lion & hippo form", "Ciało krokodyla, lwa i hipopotama", "Krokodil, Löwe & Nilpferd", "Cocodrilo, león e hipopótamo", "Crocodile, lion et hippopotame", "שילוב תנין, אריה והיפופוטם"))
    ]

    // MARK: - 61. World Mythology Generator

    func generateWorldMythology(level: GameLevel, maxTime: Double) -> Question {
        let pool = mythsPool(for: level)
        let item = pool.randomElement() ?? Self.mythStorage[0]
        return makeMythQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeMythQuestion(from item: MythItem, level: GameLevel, maxTime: Double) -> Question {
        let canPantheon = !item.pantheonAmbiguous
        let canPair = item.counterpartKey != nil
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            if roll < 25 && canPair {
                return makeGreekRomanPairQuestion(for: item, maxTime: maxTime)
            } else if roll < 60 && canPantheon {
                return makeFigureToPantheonQuestion(for: item, maxTime: maxTime)
            } else {
                return makeFigureToDomainQuestion(for: item, maxTime: maxTime)
            }
        case .easy:
            if roll < 30 && canPair {
                return makeGreekRomanPairQuestion(for: item, maxTime: maxTime)
            } else if roll < 50 && canPantheon {
                return makeFigureToPantheonQuestion(for: item, maxTime: maxTime)
            } else if roll < 70 {
                return makeDomainToFigureQuestion(for: item, maxTime: maxTime)
            } else {
                return makeFigureToDomainQuestion(for: item, maxTime: maxTime)
            }
        default:
            if roll < 24 && canPair {
                return makeGreekRomanPairQuestion(for: item, maxTime: maxTime)
            } else if roll < 46 {
                return makeDomainToFigureQuestion(for: item, maxTime: maxTime)
            } else if roll < 66 {
                return makeMythMultiSelectQuestion(for: item, maxTime: maxTime)
            } else if roll < 76 && canPantheon {
                return makeFigureToPantheonQuestion(for: item, maxTime: maxTime)
            } else {
                return makeFigureToDomainQuestion(for: item, maxTime: maxTime)
            }
        }
    }

    private func makeFigureToDomainQuestion(for item: MythItem, maxTime: Double) -> Question {
        let correctDomain = localizedMythDomain(for: item)
        let diffArchetype = Self.mythStorage
            .filter { $0.key != item.key && $0.archetype != item.archetype }
            .shuffled()
            .map { localizedMythDomain(for: $0) }
        let fallback = Self.mythStorage
            .filter { $0.key != item.key }
            .shuffled()
            .map { localizedMythDomain(for: $0) }

        let options = makeStringOptions(correct: correctDomain, distractors: diffArchetype + fallback)
        let correctIdx = options.firstIndex(of: correctDomain) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedMythName(for: item),
            subtext: NSLocalizedString("prompt_myth_domain", comment: "What is this figure's domain or role?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeDomainToFigureQuestion(for item: MythItem, maxTime: Double) -> Question {
        let correctName = localizedMythName(for: item)
        let samePantheonDiffArch = Self.mythStorage
            .filter { $0.key != item.key && $0.pantheon == item.pantheon && $0.archetype != item.archetype }
            .shuffled()
            .map { localizedMythName(for: $0) }
        let samePantheonFallback = Self.mythStorage
            .filter { $0.key != item.key && $0.pantheon == item.pantheon }
            .shuffled()
            .map { localizedMythName(for: $0) }

        let options = makeStringOptions(correct: correctName, distractors: samePantheonDiffArch + samePantheonFallback)
        let correctIdx = options.firstIndex(of: correctName) ?? 0
        let promptText = "\(localizedMythDomain(for: item)) (\(localizedMythPantheon(for: item.pantheon)))"

        return Question(
            itemKey: item.key,
            text: promptText,
            subtext: NSLocalizedString("prompt_myth_who", comment: "Which mythological figure matches this?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeFigureToPantheonQuestion(for item: MythItem, maxTime: Double) -> Question {
        let correctPantheon = localizedMythPantheon(for: item.pantheon)
        let options = MythPantheon.allCases.map { localizedMythPantheon(for: $0) }.shuffled()
        let correctIdx = options.firstIndex(of: correctPantheon) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedMythName(for: item),
            subtext: NSLocalizedString("prompt_myth_pantheon", comment: "Which mythology does this figure belong to?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeGreekRomanPairQuestion(for item: MythItem, maxTime: Double) -> Question {
        guard let pairKey = item.counterpartKey, let pair = mythByKey(pairKey) else {
            return makeFigureToDomainQuestion(for: item, maxTime: maxTime)
        }
        let correctName = localizedMythName(for: pair)
        let distractors = Self.mythStorage
            .filter { $0.pantheon == pair.pantheon && $0.key != pair.key && !$0.pantheonAmbiguous }
            .shuffled()
            .map { localizedMythName(for: $0) }

        let options = makeStringOptions(correct: correctName, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctName) ?? 0
        let promptKey = (item.pantheon == .greek) ? "prompt_myth_roman_pair" : "prompt_myth_greek_pair"

        return Question(
            itemKey: item.key,
            text: localizedMythName(for: item),
            subtext: NSLocalizedString(promptKey, comment: "What is the counterpart?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeMythMultiSelectQuestion(for item: MythItem, maxTime: Double) -> Question {
        let challenge: MythChallenge
        if item.isOlympian == true && Bool.random() {
            challenge = .twelveOlympians
        } else {
            var candidates: [MythChallenge] = [.byArchetype(item.archetype)]
            if !item.pantheonAmbiguous {
                candidates.append(.byPantheon(item.pantheon))
            }
            challenge = candidates.randomElement() ?? .byArchetype(item.archetype)
        }

        let matchingPool = Self.mythStorage
            .filter { $0.key != item.key && challenge.matches($0) == true }
            .shuffled()
        let nonMatchingPool = Self.mythStorage
            .filter { $0.key != item.key && challenge.matches($0) == false }
            .shuffled()

        let maxPossibleCorrect = min(4, 1 + matchingPool.count)
        let desiredCorrect = Array(1...max(1, maxPossibleCorrect)).randomElement() ?? 1

        var chosenCorrect: [MythItem] = [item]
        var usedKeys = Set<String>([item.key])
        var usedLoc = Set<String>([localizedMythName(for: item).lowercased()])

        for cand in matchingPool {
            if chosenCorrect.count >= desiredCorrect { break }
            let loc = localizedMythName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenCorrect.append(cand)
            }
        }

        let neededDistractors = 4 - chosenCorrect.count
        var chosenDistractors: [MythItem] = []
        for cand in nonMatchingPool {
            if chosenDistractors.count >= neededDistractors { break }
            let loc = localizedMythName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenDistractors.append(cand)
            }
        }

        var combined: [(MythItem, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { localizedMythName(for: $0.0) }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: item.key,
            text: localizedMythChallenge(for: challenge),
            subtext: NSLocalizedString("prompt_myth_select_group", comment: "Select all matching figures"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
