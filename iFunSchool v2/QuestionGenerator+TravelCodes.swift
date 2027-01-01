import Foundation

// MARK: - Game 79: IATA Airport Codes & Country Calling Codes (72 IATA + 48 Calling = 120 Items)

enum TravelCodeKind: String, Equatable {
    case iata
    case calling

    var titles: [String: String] {
        switch self {
        case .iata:
            return ["en": "IATA Airport Code", "pl": "Kod lotniska IATA", "de": "IATA-Flughafencode", "es": "Código de aeropuerto IATA", "fr": "Code aéroport IATA", "he": "קוד שדה תעופה IATA"]
        case .calling:
            return ["en": "Country Calling Code", "pl": "Numer kierunkowy kraju", "de": "Ländervorwahl", "es": "Prefijo telefónico", "fr": "Indicatif téléphonique", "he": "קידומת חיוג בינלאומית"]
        }
    }
}

enum TravelRegion: String, CaseIterable, Equatable {
    case europe
    case northAmerica
    case southAmerica
    case asia
    case middleEast
    case africa
    case oceania

    var names: [String: String] {
        switch self {
        case .europe:
            return ["en": "Europe", "pl": "Europa", "de": "Europa", "es": "Europa", "fr": "Europe", "he": "אירופה"]
        case .northAmerica:
            return ["en": "North America", "pl": "Ameryka Północna", "de": "Nordamerika", "es": "América del Norte", "fr": "Amérique du Nord", "he": "אמריקה הצפונית"]
        case .southAmerica:
            return ["en": "Latin America", "pl": "Ameryka Łacińska", "de": "Lateinamerika", "es": "América Latina", "fr": "Amérique latine", "he": "אמריקה הלטינית"]
        case .asia:
            return ["en": "Asia", "pl": "Azja", "de": "Asien", "es": "Asia", "fr": "Asie", "he": "אסיה"]
        case .middleEast:
            return ["en": "Middle East", "pl": "Bliski Wschód", "de": "Naher Osten", "es": "Oriente Medio", "fr": "Moyen-Orient", "he": "המזרח התיכון"]
        case .africa:
            return ["en": "Africa", "pl": "Afryka", "de": "Afrika", "es": "África", "fr": "Afrique", "he": "אפריקה"]
        case .oceania:
            return ["en": "Oceania", "pl": "Oceania", "de": "Ozeanien", "es": "Oceanía", "fr": "Océanie", "he": "אוקיאניה"]
        }
    }
}

struct TravelCodeItem {
    let key: String
    let kind: TravelCodeKind
    let code: String
    let placeNames: [String: String]
    let subtitleEn: String
    let region: TravelRegion
    let levels: Set<GameLevel>

    var isolatedCode: String {
        "\u{2066}\(code)\u{2069}"
    }
}

private func tcName(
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

private func tcIATA(
    _ code: String,
    _ en: String,
    _ airport: String,
    _ region: TravelRegion,
    _ levels: Set<GameLevel>,
    pl: String? = nil,
    de: String? = nil,
    es: String? = nil,
    fr: String? = nil,
    he: String? = nil
) -> TravelCodeItem {
    TravelCodeItem(
        key: "iata_\(code)",
        kind: .iata,
        code: code,
        placeNames: tcName(en, pl: pl, de: de, es: es, fr: fr, he: he),
        subtitleEn: airport,
        region: region,
        levels: levels
    )
}

private func tcDial(
    _ code: String,
    _ en: String,
    _ zone: String,
    _ region: TravelRegion,
    _ levels: Set<GameLevel>,
    pl: String? = nil,
    de: String? = nil,
    es: String? = nil,
    fr: String? = nil,
    he: String? = nil
) -> TravelCodeItem {
    TravelCodeItem(
        key: "dial_\(code.replacingOccurrences(of: "+", with: ""))",
        kind: .calling,
        code: code,
        placeNames: tcName(en, pl: pl, de: de, es: es, fr: fr, he: he),
        subtitleEn: zone,
        region: region,
        levels: levels
    )
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func travelLangCode() -> String {
        let code = Locale.preferredLanguages.first?.lowercased() ?? "en"
        for lang in ["pl", "de", "es", "fr", "he", "en"] {
            if code.hasPrefix(lang) { return lang }
        }
        return "en"
    }

    private func travelLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    private func travelFormat(_ key: String, fallback: String, _ args: CVarArg...) -> String {
        let template = travelLocalized(key, fallback: fallback)
        return String(format: template, arguments: args)
    }

    func localizedTravelPlace(for item: TravelCodeItem) -> String {
        let lang = travelLangCode()
        return item.placeNames[lang] ?? item.placeNames["en"] ?? item.code
    }

    func localizedTravelKind(_ kind: TravelCodeKind) -> String {
        let lang = travelLangCode()
        return kind.titles[lang] ?? kind.titles["en"] ?? kind.rawValue
    }

    private func localizedTravelRegion(_ region: TravelRegion) -> String {
        let lang = travelLangCode()
        return region.names[lang] ?? region.names["en"] ?? region.rawValue
    }

    func localizedTravelDetails(for item: TravelCodeItem) -> [String] {
        [
            localizedTravelKind(item.kind),
            item.subtitleEn,
            localizedTravelRegion(item.region)
        ]
    }

    // MARK: - Curated Catalog (72 IATA Airport Codes + 48 Calling Codes = 120 Items)

    private static let travelCodesCatalog: [TravelCodeItem] = [
        // ── Europe IATA (30) ──
        tcIATA("LHR", "London Heathrow", "Heathrow Airport", .europe, [.beginner, .easy], pl: "Londyn Heathrow", de: "London Heathrow", es: "Londres Heathrow", fr: "Londres Heathrow", he: "לונדון הית׳רו"),
        tcIATA("CDG", "Paris", "Charles de Gaulle Airport", .europe, [.beginner, .easy], pl: "Paryż", fr: "Paris", he: "פריז"),
        tcIATA("FRA", "Frankfurt", "Frankfurt Airport", .europe, [.beginner, .easy], he: "פרנקפורט"),
        tcIATA("AMS", "Amsterdam", "Schiphol Airport", .europe, [.beginner, .easy], he: "אמסטרדם"),
        tcIATA("MAD", "Madrid", "Adolfo Suárez Madrid–Barajas", .europe, [.beginner, .easy], pl: "Madryt", he: "מדריד"),
        tcIATA("FCO", "Rome", "Leonardo da Vinci–Fiumicino", .europe, [.beginner, .easy], pl: "Rzym", de: "Rom", es: "Roma", fr: "Rome", he: "רומא"),
        tcIATA("WAW", "Warsaw", "Warsaw Chopin Airport", .europe, [.beginner, .easy], pl: "Warszawa", de: "Warschau", es: "Varsovia", fr: "Varsovie", he: "ורשה"),
        tcIATA("IST", "Istanbul", "Istanbul Airport", .europe, [.beginner, .easy], pl: "Stambuł", de: "Istanbul", es: "Estambul", fr: "Istanbul", he: "איסטנבול"),
        tcIATA("BCN", "Barcelona", "Josep Tarradellas El Prat", .europe, [.easy, .medium], he: "ברצלונה"),
        tcIATA("MUC", "Munich", "Munich Airport", .europe, [.easy, .medium], pl: "Monachium", de: "München", es: "Múnich", fr: "Munich", he: "מינכן"),
        tcIATA("BER", "Berlin", "Berlin Brandenburg Airport", .europe, [.easy, .medium], he: "ברלין"),
        tcIATA("ZRH", "Zurich", "Zurich Airport", .europe, [.easy, .medium], pl: "Zurych", de: "Zürich", es: "Zúrich", fr: "Zurich", he: "ציריך"),
        tcIATA("VIE", "Vienna", "Vienna International Airport", .europe, [.easy, .medium], pl: "Wiedeń", de: "Wien", es: "Viena", fr: "Vienne", he: "וינה"),
        tcIATA("PRG", "Prague", "Václav Havel Airport Prague", .europe, [.easy, .medium], pl: "Praga", de: "Prag", es: "Praga", fr: "Prague", he: "פראג"),
        tcIATA("ATH", "Athens", "Athens International Airport", .europe, [.easy, .medium], pl: "Ateny", de: "Athen", es: "Atenas", fr: "Athènes", he: "אתונה"),
        tcIATA("DUB", "Dublin", "Dublin Airport", .europe, [.easy, .medium], he: "דבלין"),
        tcIATA("LIS", "Lisbon", "Humberto Delgado Airport", .europe, [.easy, .medium], pl: "Lizbona", de: "Lissabon", es: "Lisboa", fr: "Lisbonne", he: "ליסבון"),
        tcIATA("KRK", "Kraków", "John Paul II International", .europe, [.medium, .hard], pl: "Kraków", de: "Krakau", es: "Cracovia", fr: "Cracovie", he: "קרקוב"),
        tcIATA("GDN", "Gdańsk", "Lech Wałęsa Airport", .europe, [.hard, .ultimate], pl: "Gdańsk", de: "Danzig", es: "Gdansk", fr: "Gdańsk", he: "גדנסק"),
        tcIATA("MXP", "Milan", "Milan Malpensa Airport", .europe, [.medium, .hard], pl: "Mediolan", de: "Mailand", es: "Milán", fr: "Milan", he: "מילאנו"),
        tcIATA("VCE", "Venice", "Marco Polo Airport", .europe, [.hard, .ultimate], pl: "Wenecja", de: "Venedig", es: "Venecia", fr: "Venise", he: "ונציה"),
        tcIATA("ARN", "Stockholm", "Stockholm Arlanda Airport", .europe, [.medium, .hard, .godlike], pl: "Sztokholm", he: "סטוקהולם"),
        tcIATA("CPH", "Copenhagen", "Copenhagen Airport", .europe, [.medium, .hard], pl: "Kopenhaga", de: "Kopenhagen", es: "Copenhague", fr: "Copenhague", he: "קופנהגן"),
        tcIATA("OSL", "Oslo", "Oslo Gardermoen Airport", .europe, [.medium, .hard], he: "אוסלו"),
        tcIATA("HEL", "Helsinki", "Helsinki-Vantaa Airport", .europe, [.medium, .hard], he: "הלסינקי"),
        tcIATA("BUD", "Budapest", "Ferenc Liszt International", .europe, [.easy, .medium], pl: "Budapeszt", he: "בודפשט"),
        tcIATA("BRU", "Brussels", "Brussels Airport", .europe, [.medium, .hard], pl: "Bruksela", de: "Brüssel", es: "Bruselas", fr: "Bruxelles", he: "בריסל"),
        tcIATA("EDI", "Edinburgh", "Edinburgh Airport", .europe, [.hard, .ultimate], pl: "Edynburg", es: "Edimburgo", fr: "Édimbourg", he: "אדינבורו"),
        tcIATA("KEF", "Reykjavík", "Keflavík International", .europe, [.ultimate, .godlike], pl: "Reykjavík", he: "רייקיאוויק"),
        tcIATA("OTP", "Bucharest", "Henri Coandă International", .europe, [.ultimate, .godlike], pl: "Bukareszt", de: "Bukarest", es: "Bucarest", fr: "Bucarest", he: "בוקרשט"),

        // ── North America IATA (15) ──
        tcIATA("JFK", "New York", "John F. Kennedy International", .northAmerica, [.beginner, .easy], pl: "Nowy Jork", es: "Nueva York", he: "ניו יורק"),
        tcIATA("LAX", "Los Angeles", "Los Angeles International", .northAmerica, [.beginner, .easy], he: "לוס אנג׳לס"),
        tcIATA("ORD", "Chicago", "O’Hare International Airport", .northAmerica, [.medium, .hard, .godlike], he: "שיקגו"),
        tcIATA("SFO", "San Francisco", "San Francisco International", .northAmerica, [.easy, .medium], he: "סן פרנסיסקו"),
        tcIATA("MIA", "Miami", "Miami International Airport", .northAmerica, [.easy, .medium], he: "מיאמי"),
        tcIATA("ATL", "Atlanta", "Hartsfield–Jackson Atlanta", .northAmerica, [.medium, .hard], he: "אטלנטה"),
        tcIATA("DFW", "Dallas", "Dallas/Fort Worth Intl", .northAmerica, [.hard, .ultimate], he: "דאלאס"),
        tcIATA("BOS", "Boston", "Logan International Airport", .northAmerica, [.hard, .ultimate], he: "בוסטון"),
        tcIATA("SEA", "Seattle", "Seattle–Tacoma International", .northAmerica, [.hard, .ultimate], he: "סיאטל"),
        tcIATA("IAD", "Washington Dulles", "Dulles International Airport", .northAmerica, [.ultimate, .godlike], pl: "Waszyngton Dulles", he: "וושינגטון דאלס"),
        tcIATA("MCO", "Orlando", "Orlando International Airport", .northAmerica, [.ultimate, .godlike], he: "אורלנדו"),
        tcIATA("MSY", "New Orleans", "Louis Armstrong New Orleans", .northAmerica, [.ultimate, .godlike], pl: "Nowy Orlean", de: "New Orleans", es: "Nueva Orleans", fr: "La Nouvelle-Orléans", he: "ניו אורלינס"),
        tcIATA("YYZ", "Toronto", "Toronto Pearson International", .northAmerica, [.medium, .hard, .godlike], he: "טורונטו"),
        tcIATA("YUL", "Montreal", "Montréal–Trudeau Intl", .northAmerica, [.ultimate, .godlike], fr: "Montréal", he: "מונטריאול"),
        tcIATA("YVR", "Vancouver", "Vancouver International", .northAmerica, [.ultimate, .godlike], he: "ונקובר"),

        // ── Latin America IATA (7) ──
        tcIATA("MEX", "Mexico City", "Benito Juárez International", .southAmerica, [.easy, .medium], pl: "Meksyk (miasto)", de: "Mexiko-Stadt", es: "Ciudad de México", fr: "Mexico", he: "מקסיקו סיטי"),
        tcIATA("GRU", "São Paulo", "Guarulhos International", .southAmerica, [.medium, .hard, .godlike], he: "סאו פאולו"),
        tcIATA("GIG", "Rio de Janeiro", "Galeão International", .southAmerica, [.ultimate, .godlike], he: "ריו דה ז׳ניירו"),
        tcIATA("EZE", "Buenos Aires", "Ministro Pistarini (Ezeiza)", .southAmerica, [.ultimate, .godlike], he: "בואנוס איירס"),
        tcIATA("BOG", "Bogotá", "El Dorado International", .southAmerica, [.hard, .ultimate], he: "בוגוטה"),
        tcIATA("LIM", "Lima", "Jorge Chávez International", .southAmerica, [.hard, .ultimate], he: "לימה"),
        tcIATA("SCL", "Santiago", "Arturo Merino Benítez Intl", .southAmerica, [.ultimate, .godlike], he: "סנטיאגו"),

        // ── Asia & Middle East IATA (14) ──
        tcIATA("HND", "Tokyo Haneda", "Haneda Airport", .asia, [.beginner, .easy], pl: "Tokio Haneda", de: "Tokio Haneda", es: "Tokio Haneda", fr: "Tokyo Haneda", he: "טוקיו הנדה"),
        tcIATA("NRT", "Tokyo Narita", "Narita International Airport", .asia, [.beginner, .easy, .godlike], pl: "Tokio Narita", de: "Tokio Narita", es: "Tokio Narita", fr: "Tokyo Narita", he: "טוקיו נריטה"),
        tcIATA("SIN", "Singapore", "Changi Airport", .asia, [.beginner, .easy], pl: "Singapur", de: "Singapur", es: "Singapur", fr: "Singapour", he: "סינגפור"),
        tcIATA("ICN", "Seoul", "Incheon International", .asia, [.easy, .medium], pl: "Seul", de: "Seoul", es: "Seúl", fr: "Séoul", he: "סיאול"),
        tcIATA("PEK", "Beijing", "Beijing Capital International", .asia, [.hard, .ultimate, .godlike], pl: "Pekin", de: "Peking", es: "Pekín", fr: "Pékin", he: "בייג׳ינג"),
        tcIATA("PVG", "Shanghai", "Shanghai Pudong Intl", .asia, [.hard, .ultimate, .godlike], pl: "Szanghaj", he: "שנגחאי"),
        tcIATA("HKG", "Hong Kong", "Hong Kong International", .asia, [.easy, .medium], pl: "Hongkong", he: "הונג קונג"),
        tcIATA("KIX", "Osaka", "Kansai International", .asia, [.ultimate, .godlike], he: "אוסקה"),
        tcIATA("BOM", "Mumbai", "Chhatrapati Shivaji Maharaj", .asia, [.medium, .hard, .godlike], pl: "Mumbaj", he: "מומבאי"),
        tcIATA("DEL", "New Delhi", "Indira Gandhi International", .asia, [.easy, .medium], pl: "Nowe Delhi", de: "Neu-Delhi", es: "Nueva Delhi", fr: "New Delhi", he: "ניו דלהי"),
        tcIATA("BKK", "Bangkok", "Suvarnabhumi Airport", .asia, [.easy, .medium], he: "בנגקוק"),
        tcIATA("DXB", "Dubai", "Dubai International Airport", .middleEast, [.beginner, .easy], pl: "Dubaj", es: "Dubái", fr: "Dubaï", he: "דובאי"),
        tcIATA("DOH", "Doha", "Hamad International Airport", .middleEast, [.hard, .ultimate], he: "דוחא"),
        tcIATA("TLV", "Tel Aviv", "Ben Gurion Airport", .middleEast, [.easy, .medium], he: "תל אביב"),

        // ── Africa & Oceania IATA (6) ──
        tcIATA("SYD", "Sydney", "Sydney Kingsford Smith", .oceania, [.beginner, .easy], he: "סידני"),
        tcIATA("AKL", "Auckland", "Auckland Airport", .oceania, [.hard, .ultimate], he: "אוקלנד"),
        tcIATA("CAI", "Cairo", "Cairo International Airport", .africa, [.easy, .medium], pl: "Kair", de: "Kairo", es: "El Cairo", fr: "Le Caire", he: "קהיר"),
        tcIATA("JNB", "Johannesburg", "O. R. Tambo International", .africa, [.hard, .ultimate], he: "יוהנסבורג"),
        tcIATA("CPT", "Cape Town", "Cape Town International", .africa, [.hard, .ultimate], pl: "Kapsztad", de: "Kapstadt", es: "Ciudad del Cabo", fr: "Le Cap", he: "קייפטאון"),
        tcIATA("CMN", "Casablanca", "Mohammed V International", .africa, [.ultimate, .godlike], he: "קזבלנקה"),

        // ── Country Calling Codes (48) ──
        tcDial("+1", "USA & Canada", "ITU Zone +1 (NANP)", .northAmerica, [.beginner, .easy], pl: "USA i Kanada", de: "USA & Kanada", es: "EE. UU. y Canadá", fr: "États-Unis et Canada", he: "ארה״ב וקנדה"),
        tcDial("+20", "Egypt", "ITU Zone +2 (Africa)", .africa, [.medium, .hard], pl: "Egipt", de: "Ägypten", es: "Egipto", fr: "Égypte", he: "מצרים"),
        tcDial("+27", "South Africa", "ITU Zone +2 (Africa)", .africa, [.hard, .ultimate], pl: "RPA", de: "Südafrika", es: "Sudáfrica", fr: "Afrique du Sud", he: "דרום אפריקה"),
        tcDial("+212", "Morocco", "ITU Zone +2 (Africa)", .africa, [.ultimate, .godlike], pl: "Maroko", de: "Marokko", es: "Marruecos", fr: "Maroc", he: "מרוקו"),

        tcDial("+30", "Greece", "ITU Zone +3 (Europe)", .europe, [.medium, .hard], pl: "Grecja", de: "Griechenland", es: "Grecia", fr: "Grèce", he: "יוון"),
        tcDial("+31", "Netherlands", "ITU Zone +3 (Europe)", .europe, [.easy, .medium], pl: "Holandia", de: "Niederlande", es: "Países Bajos", fr: "Pays-Bas", he: "הולנד"),
        tcDial("+32", "Belgium", "ITU Zone +3 (Europe)", .europe, [.hard, .ultimate], pl: "Belgia", de: "Belgien", es: "Bélgica", fr: "Belgique", he: "בלגיה"),
        tcDial("+33", "France", "ITU Zone +3 (Europe)", .europe, [.beginner, .easy], pl: "Francja", de: "Frankreich", es: "Francia", fr: "France", he: "צרפת"),
        tcDial("+34", "Spain", "ITU Zone +3 (Europe)", .europe, [.beginner, .easy], pl: "Hiszpania", de: "Spanien", es: "España", fr: "Espagne", he: "ספרד"),
        tcDial("+36", "Hungary", "ITU Zone +3 (Europe)", .europe, [.hard, .ultimate, .godlike], pl: "Węgry", de: "Ungarn", es: "Hungría", fr: "Hongrie", he: "הונגריה"),
        tcDial("+39", "Italy", "ITU Zone +3 (Europe)", .europe, [.beginner, .easy], pl: "Włochy", de: "Italien", es: "Italia", fr: "Italie", he: "איטליה"),
        tcDial("+40", "Romania", "ITU Zone +4 (Europe)", .europe, [.ultimate, .godlike], pl: "Rumunia", de: "Rumänien", es: "Rumanía", fr: "Roumanie", he: "רומניה"),
        tcDial("+41", "Switzerland", "ITU Zone +4 (Europe)", .europe, [.medium, .hard], pl: "Szwajcaria", de: "Schweiz", es: "Suiza", fr: "Suisse", he: "שווייץ"),
        tcDial("+43", "Austria", "ITU Zone +4 (Europe)", .europe, [.hard, .ultimate], pl: "Austria", de: "Österreich", es: "Austria", fr: "Autriche", he: "אוסטריה"),
        tcDial("+44", "United Kingdom", "ITU Zone +4 (Europe)", .europe, [.beginner, .easy], pl: "Wielka Brytania", de: "Vereinigtes Königreich", es: "Reino Unido", fr: "Royaume-Uni", he: "בריטניה"),
        tcDial("+45", "Denmark", "ITU Zone +4 (Europe)", .europe, [.hard, .ultimate, .godlike], pl: "Dania", de: "Dänemark", es: "Dinamarca", fr: "Danemark", he: "דנמרק"),
        tcDial("+46", "Sweden", "ITU Zone +4 (Europe)", .europe, [.medium, .hard], pl: "Szwecja", de: "Schweden", es: "Suecia", fr: "Suède", he: "שוודיה"),
        tcDial("+47", "Norway", "ITU Zone +4 (Europe)", .europe, [.medium, .hard], pl: "Norwegia", de: "Norwegen", es: "Noruega", fr: "Norvège", he: "נורווגיה"),
        tcDial("+48", "Poland", "ITU Zone +4 (Europe)", .europe, [.beginner, .easy], pl: "Polska", de: "Polen", es: "Polonia", fr: "Pologne", he: "פולין"),
        tcDial("+49", "Germany", "ITU Zone +4 (Europe)", .europe, [.beginner, .easy], pl: "Niemcy", de: "Deutschland", es: "Alemania", fr: "Allemagne", he: "גרמניה"),
        tcDial("+351", "Portugal", "ITU Zone +35 (Europe)", .europe, [.medium, .hard, .godlike], pl: "Portugalia", de: "Portugal", es: "Portugal", fr: "Portugal", he: "פורטוגל"),
        tcDial("+353", "Ireland", "ITU Zone +35 (Europe)", .europe, [.medium, .ultimate, .godlike], pl: "Irlandia", de: "Irland", es: "Irlanda", fr: "Irlande", he: "אירלנד"),
        tcDial("+354", "Iceland", "ITU Zone +35 (Europe)", .europe, [.ultimate, .godlike], pl: "Islandia", de: "Island", es: "Islandia", fr: "Islande", he: "איסלנד"),
        tcDial("+358", "Finland", "ITU Zone +35 (Europe)", .europe, [.medium, .ultimate, .godlike], pl: "Finlandia", de: "Finnland", es: "Finlandia", fr: "Finlande", he: "פינלנד"),
        tcDial("+380", "Ukraine", "ITU Zone +38 (Europe)", .europe, [.hard, .ultimate, .godlike], pl: "Ukraina", de: "Ukraine", es: "Ucrania", fr: "Ukraine", he: "אוקראינה"),
        tcDial("+385", "Croatia", "ITU Zone +38 (Europe)", .europe, [.ultimate, .godlike], pl: "Chorwacja", de: "Kroatien", es: "Croacia", fr: "Croatie", he: "קרואטיה"),
        tcDial("+420", "Czechia", "ITU Zone +42 (Europe)", .europe, [.medium, .ultimate, .godlike], pl: "Czechy", de: "Tschechien", es: "Chequia", fr: "Tchéquie", he: "צ׳כיה"),
        tcDial("+421", "Slovakia", "ITU Zone +42 (Europe)", .europe, [.ultimate, .godlike], pl: "Słowacja", de: "Slowakei", es: "Eslovaquia", fr: "Slovaquie", he: "סלובקיה"),

        tcDial("+51", "Peru", "ITU Zone +5 (LatAm)", .southAmerica, [.ultimate, .godlike], pl: "Peru", de: "Peru", es: "Perú", fr: "Pérou", he: "פרו"),
        tcDial("+52", "Mexico", "ITU Zone +5 (LatAm)", .southAmerica, [.easy, .medium], pl: "Meksyk", de: "Mexiko", es: "México", fr: "Mexique", he: "מקסיקו"),
        tcDial("+54", "Argentina", "ITU Zone +5 (LatAm)", .southAmerica, [.medium, .hard], pl: "Argentyna", de: "Argentinien", es: "Argentina", fr: "Argentine", he: "ארגנטינה"),
        tcDial("+55", "Brazil", "ITU Zone +5 (LatAm)", .southAmerica, [.beginner, .easy], pl: "Brazylia", de: "Brasilien", es: "Brasil", fr: "Brésil", he: "ברזיל"),
        tcDial("+56", "Chile", "ITU Zone +5 (LatAm)", .southAmerica, [.hard, .ultimate, .godlike], pl: "Chile", de: "Chile", es: "Chile", fr: "Chili", he: "צ׳ילה"),
        tcDial("+57", "Colombia", "ITU Zone +5 (LatAm)", .southAmerica, [.ultimate, .godlike], pl: "Kolumbia", de: "Kolumbien", es: "Colombia", fr: "Colombie", he: "קולומביה"),

        tcDial("+61", "Australia", "ITU Zone +6 (Oceania)", .oceania, [.beginner, .easy], pl: "Australia", de: "Australien", es: "Australia", fr: "Australie", he: "אוסטרליה"),
        tcDial("+62", "Indonesia", "ITU Zone +6 (SE Asia)", .asia, [.hard, .ultimate, .godlike], pl: "Indonezja", de: "Indonesien", es: "Indonesia", fr: "Indonésie", he: "אינדונזיה"),
        tcDial("+64", "New Zealand", "ITU Zone +6 (Oceania)", .oceania, [.hard, .ultimate, .godlike], pl: "Nowa Zelandia", de: "Neuseeland", es: "Nueva Zelanda", fr: "Nouvelle-Zélande", he: "ניו זילנד"),
        tcDial("+65", "Singapore", "ITU Zone +6 (SE Asia)", .asia, [.medium, .ultimate, .godlike], pl: "Singapur", de: "Singapur", es: "Singapur", fr: "Singapour", he: "סינגפור"),
        tcDial("+66", "Thailand", "ITU Zone +6 (SE Asia)", .asia, [.medium, .ultimate, .godlike], pl: "Tajlandia", de: "Thailand", es: "Tailandia", fr: "Thaïlande", he: "תאילנד"),

        tcDial("+81", "Japan", "ITU Zone +8 (East Asia)", .asia, [.beginner, .easy], pl: "Japonia", de: "Japan", es: "Japón", fr: "Japon", he: "יפן"),
        tcDial("+82", "South Korea", "ITU Zone +8 (East Asia)", .asia, [.easy, .medium, .godlike], pl: "Korea Południowa", de: "Südkorea", es: "Corea del Sur", fr: "Corée du Sud", he: "דרום קוריאה"),
        tcDial("+84", "Vietnam", "ITU Zone +8 (SE Asia)", .asia, [.hard, .ultimate, .godlike], pl: "Wietnam", de: "Vietnam", es: "Vietnam", fr: "Viêt Nam", he: "וייטנאם"),
        tcDial("+86", "China", "ITU Zone +8 (East Asia)", .asia, [.beginner, .easy], pl: "Chiny", de: "China", es: "China", fr: "Chine", he: "סין"),

        tcDial("+90", "Turkey", "ITU Zone +9 (West Asia)", .middleEast, [.easy, .medium], pl: "Turcja", de: "Türkei", es: "Turquía", fr: "Turquie", he: "טורקיה"),
        tcDial("+91", "India", "ITU Zone +9 (South Asia)", .asia, [.beginner, .easy], pl: "Indie", de: "Indien", es: "India", fr: "Inde", he: "הודו"),
        tcDial("+966", "Saudi Arabia", "ITU Zone +9 (Middle East)", .middleEast, [.ultimate, .godlike], pl: "Arabia Saudyjska", de: "Saudi-Arabien", es: "Arabia Saudita", fr: "Arabie saoudite", he: "ערב הסעודית"),
        tcDial("+971", "United Arab Emirates", "ITU Zone +9 (Middle East)", .middleEast, [.hard, .ultimate, .godlike], pl: "ZEA", de: "VAE", es: "Emiratos Árabes Unidos", fr: "Émirats arabes unis", he: "איחוד האמירויות"),
        tcDial("+972", "Israel", "ITU Zone +9 (Middle East)", .middleEast, [.medium, .ultimate, .godlike], pl: "Izrael", de: "Israel", es: "Israel", fr: "Israël", he: "ישראל")
    ]

    // MARK: - Pools & Generators

    var allTravelCodeItems: [TravelCodeItem] { Self.travelCodesCatalog }

    func travelCodesPool(for level: GameLevel) -> [TravelCodeItem] {
        Self.travelCodesCatalog.filter { $0.levels.contains(level) }
    }

    private func travelMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 12
        case .easy: return 13
        case .medium: return 14
        case .hard: return 15
        case .ultimate: return 16
        case .godlike: return 18
        }
    }

    func generateTravelCodes(level: GameLevel, maxTime: Double) -> Question {
        let pool = travelCodesPool(for: level)
        let item = pool.randomElement() ?? Self.travelCodesCatalog[0]
        return makeTravelCodeQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeTravelCodeQuestion(from item: TravelCodeItem, level: GameLevel, maxTime: Double) -> Question {
        let time = travelMaxTime(for: level)
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            return makeForwardTravelQuestion(item: item, tight: false, maxTime: time)
        case .easy:
            return roll < 70
                ? makeForwardTravelQuestion(item: item, tight: false, maxTime: time)
                : makeReverseTravelQuestion(item: item, tight: false, maxTime: time)
        case .medium:
            if roll < 55 {
                return makeForwardTravelQuestion(item: item, tight: false, maxTime: time)
            } else if roll < 85 {
                return makeReverseTravelQuestion(item: item, tight: false, maxTime: time)
            }
            return makeTravelMultiSelectQuestion(seed: item, maxTime: time + 4)
        case .hard:
            if roll < 45 {
                return makeForwardTravelQuestion(item: item, tight: true, maxTime: time)
            } else if roll < 80 {
                return makeReverseTravelQuestion(item: item, tight: true, maxTime: time)
            }
            return makeTravelMultiSelectQuestion(seed: item, maxTime: time + 4)
        case .ultimate:
            if roll < 30 {
                return makeForwardTravelQuestion(item: item, tight: true, maxTime: time)
            } else if roll < 80 {
                return makeReverseTravelQuestion(item: item, tight: true, maxTime: time)
            }
            return makeTravelMultiSelectQuestion(seed: item, maxTime: time + 4)
        case .godlike:
            if roll < 30 {
                return makeForwardTravelQuestion(item: item, tight: true, maxTime: time)
            } else if roll < 70 {
                return makeReverseTravelQuestion(item: item, tight: true, maxTime: time)
            }
            return makeTravelMultiSelectQuestion(seed: item, maxTime: time + 4)
        }
    }

    private func sameZoneOrRegion(item: TravelCodeItem, other: TravelCodeItem) -> Bool {
        if item.kind == .calling {
            return item.code.prefix(2) == other.code.prefix(2) || item.region == other.region
        }
        return item.region == other.region
    }

    private func makeForwardTravelQuestion(item: TravelCodeItem, tight: Bool, maxTime: Double) -> Question {
        let correct = localizedTravelPlace(for: item)
        let sameKind = Self.travelCodesCatalog.filter { $0.kind == item.kind && $0.key != item.key }
        let preferred = sameKind.filter { tight ? sameZoneOrRegion(item: item, other: $0) : $0.region != item.region }.shuffled()
        let fallback = sameKind.filter { tight ? !sameZoneOrRegion(item: item, other: $0) : $0.region == item.region }.shuffled()

        var used: Set<String> = [correct]
        var opts: [String] = [correct]
        for other in (preferred + fallback) where opts.count < 4 {
            let nm = localizedTravelPlace(for: other)
            if !used.contains(nm) {
                used.insert(nm)
                opts.append(nm)
            }
        }
        opts.shuffle()
        let sub = item.kind == .iata
            ? travelLocalized("travel_subtext_iata_city", fallback: "Which city uses this IATA airport code?")
            : travelLocalized("travel_subtext_dial_country", fallback: "Which country uses this calling code?")
        return Question(
            itemKey: item.key,
            text: item.isolatedCode,
            subtext: sub,
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makeReverseTravelQuestion(item: TravelCodeItem, tight: Bool, maxTime: Double) -> Question {
        let correct = item.isolatedCode
        let sameKind = Self.travelCodesCatalog.filter { $0.kind == item.kind && $0.key != item.key }
        let preferred = sameKind.filter { tight ? sameZoneOrRegion(item: item, other: $0) : $0.region != item.region }.shuffled()
        let fallback = sameKind.filter { tight ? !sameZoneOrRegion(item: item, other: $0) : $0.region == item.region }.shuffled()

        var used: Set<String> = [correct]
        var opts: [String] = [correct]
        for other in (preferred + fallback) where opts.count < 4 {
            let c = other.isolatedCode
            if !used.contains(c) {
                used.insert(c)
                opts.append(c)
            }
        }
        opts.shuffle()
        let sub = item.kind == .iata
            ? travelLocalized("travel_subtext_city_iata", fallback: "What is the IATA airport code for this city?")
            : travelLocalized("travel_subtext_country_dial", fallback: "What is the international calling code?")
        return Question(
            itemKey: item.key,
            text: localizedTravelPlace(for: item),
            subtext: sub,
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makeTravelMultiSelectQuestion(seed: TravelCodeItem, maxTime: Double) -> Question {
        struct TGroup {
            let kind: TravelCodeKind
            let labels: [String: String]
            let predicate: (TravelCodeItem) -> Bool
        }
        let groups: [TGroup] = [
            TGroup(kind: .iata, labels: ["en": "Airports in Europe", "pl": "Lotniska w Europie", "de": "Flughäfen in Europa", "es": "Aeropuertos en Europa", "fr": "Aéroports en Europe", "he": "שדות תעופה באירופה"], predicate: { $0.kind == .iata && $0.region == .europe }),
            TGroup(kind: .iata, labels: ["en": "Airports in Asia", "pl": "Lotniska w Azji", "de": "Flughäfen in Asien", "es": "Aeropuertos en Asia", "fr": "Aéroports en Asie", "he": "שדות תעופה באסיה"], predicate: { $0.kind == .iata && $0.region == .asia }),
            TGroup(kind: .iata, labels: ["en": "Airports in North America", "pl": "Lotniska w Ameryce Płn.", "de": "Flughäfen in Nordamerika", "es": "Aeropuertos en Norteamérica", "fr": "Aéroports en Amérique du Nord", "he": "שדות תעופה בצפון אמריקה"], predicate: { $0.kind == .iata && $0.region == .northAmerica }),
            TGroup(kind: .iata, labels: ["en": "Airports in Latin America", "pl": "Lotniska w Ameryce Łac.", "de": "Flughäfen in Lateinamerika", "es": "Aeropuertos en América Latina", "fr": "Aéroports en Amérique latine", "he": "שדות תעופה באמריקה הלטינית"], predicate: { $0.kind == .iata && $0.region == .southAmerica }),
            TGroup(kind: .calling, labels: ["en": "Calling codes starting with +3", "pl": "Kierunkowe zaczynające się od +3", "de": "Vorwahlen mit +3", "es": "Prefijos que empiezan por +3", "fr": "Indicatifs commençant par +3", "he": "קידומות המתחילות ב-+3"], predicate: { $0.kind == .calling && $0.code.hasPrefix("+3") }),
            TGroup(kind: .calling, labels: ["en": "Calling codes starting with +4", "pl": "Kierunkowe zaczynające się od +4", "de": "Vorwahlen mit +4", "es": "Prefijos que empiezan por +4", "fr": "Indicatifs commençant par +4", "he": "קידומות המתחילות ב-+4"], predicate: { $0.kind == .calling && $0.code.hasPrefix("+4") }),
            TGroup(kind: .calling, labels: ["en": "Calling codes starting with +5", "pl": "Kierunkowe zaczynające się od +5", "de": "Vorwahlen mit +5", "es": "Prefijos que empiezan por +5", "fr": "Indicatifs commençant par +5", "he": "קידומות המתחילות ב-+5"], predicate: { $0.kind == .calling && $0.code.hasPrefix("+5") }),
            TGroup(kind: .calling, labels: ["en": "Calling codes starting with +6", "pl": "Kierunkowe zaczynające się od +6", "de": "Vorwahlen mit +6", "es": "Prefijos que empiezan por +6", "fr": "Indicatifs commençant par +6", "he": "קידומות המתחילות ב-+6"], predicate: { $0.kind == .calling && $0.code.hasPrefix("+6") }),
            TGroup(kind: .calling, labels: ["en": "Calling codes starting with +8", "pl": "Kierunkowe zaczynające się od +8", "de": "Vorwahlen mit +8", "es": "Prefijos que empiezan por +8", "fr": "Indicatifs commençant par +8", "he": "קידומות המתחילות ב-+8"], predicate: { $0.kind == .calling && $0.code.hasPrefix("+8") })
        ]
        let matching = groups.filter { $0.predicate(seed) }
        let group = (matching.randomElement() ?? groups.filter { $0.kind == seed.kind }.randomElement() ?? groups[0])
        let sameKind = Self.travelCodesCatalog.filter { $0.kind == group.kind }
        let matches = sameKind.filter(group.predicate).shuffled()
        let nonMatches = sameKind.filter { !group.predicate($0) }.shuffled()
        let targetCount = min(Int.random(in: 1...3), matches.count)

        var chosen: [TravelCodeItem] = [seed]
        var usedKeys: Set<String> = [seed.key]
        let seedMatch = group.predicate(seed)
        let neededMatches = seedMatch ? (targetCount - 1) : targetCount
        for c in matches where neededMatches > 0 && !usedKeys.contains(c.key) {
            chosen.append(c); usedKeys.insert(c.key)
            if chosen.filter(group.predicate).count >= targetCount { break }
        }
        for c in nonMatches where chosen.count < 4 && !usedKeys.contains(c.key) {
            chosen.append(c); usedKeys.insert(c.key)
        }
        guard chosen.count == 4 else {
            return makeForwardTravelQuestion(item: seed, tight: true, maxTime: maxTime)
        }
        chosen.shuffle()
        var correctIndices = Set<Int>()
        for (idx, it) in chosen.enumerated() where group.predicate(it) {
            correctIndices.insert(idx)
        }
        guard !correctIndices.isEmpty && correctIndices.count < 4 else {
            return makeForwardTravelQuestion(item: seed, tight: true, maxTime: maxTime)
        }
        let lang = travelLangCode()
        let label = group.labels[lang] ?? group.labels["en"] ?? ""
        return Question(
            itemKey: seed.key,
            text: label,
            subtext: travelFormat("travel_subtext_multiselect_format", fallback: "Select all: %@", label),
            options: chosen.map { localizedTravelPlace(for: $0) },
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
