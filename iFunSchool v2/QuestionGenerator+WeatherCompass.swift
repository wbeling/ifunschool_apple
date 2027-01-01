import Foundation

// MARK: - Everyday Skills: Weather & Compass Navigation (65)

struct CompassPrompt: Equatable, Hashable {
    let bearingDegrees: Double
    let showCardinalLabels: Bool
    let showDegreeLabels: Bool
    let turnDegrees: Double?
    let caption: String?
}

enum WeatherNavTopic: String, CaseIterable {
    case compass
    case clouds
    case beaufort
    case meteorology

    var names: [String: String] {
        switch self {
        case .compass: return ["en": "Compass & Navigation", "pl": "Kompas i nawigacja", "de": "Kompass & Navigation", "es": "Brújula y navegación", "fr": "Boussole & navigation", "he": "מצפן וניווט"]
        case .clouds: return ["en": "Clouds & Sky", "pl": "Chmury i niebo", "de": "Wolken & Himmel", "es": "Nubes y cielo", "fr": "Nuages & ciel", "he": "עננים ושמיים"]
        case .beaufort: return ["en": "Beaufort Wind Scale", "pl": "Skala Beauforta", "de": "Beaufort-Skala", "es": "Escala Beaufort", "fr": "Échelle de Beaufort", "he": "סולם בופורט"]
        case .meteorology: return ["en": "Weather & Instruments", "pl": "Pogoda i przyrządy", "de": "Wetter & Instrumente", "es": "Clima e instrumentos", "fr": "Météo & instruments", "he": "מזג אוויר ומכשירים"]
        }
    }
}

enum WeatherNavGroup: String, CaseIterable {
    case cardinals
    case intercardinals
    case highClouds
    case lowClouds
    case stormWinds
    case instruments
    case fronts

    var names: [String: String] {
        switch self {
        case .cardinals: return ["en": "Cardinal Directions", "pl": "Kierunki główne", "de": "Haupthimmelsrichtungen", "es": "Puntos cardinales", "fr": "Points cardinaux", "he": "רוחות השמיים הראשיות"]
        case .intercardinals: return ["en": "Intercardinal Directions", "pl": "Kierunki pośrednie", "de": "Nebenhimmelsrichtungen", "es": "Puntos intercardinales", "fr": "Points intercardinaux", "he": "כיווני הביניים"]
        case .highClouds: return ["en": "High-Altitude Clouds", "pl": "Chmury wysokie", "de": "Hohe Wolken", "es": "Nubes altas", "fr": "Nuages élevés", "he": "עננים גבוהים"]
        case .lowClouds: return ["en": "Low-Altitude Clouds", "pl": "Chmury niskie", "de": "Tiefe Wolken", "es": "Nubes bajas", "fr": "Nuages bas", "he": "עננים נמוכים"]
        case .stormWinds: return ["en": "Storm Winds (Beaufort ≥ 8)", "pl": "Wiatry sztormowe (≥ 8° B)", "de": "Sturmwinde (Beaufort ≥ 8)", "es": "Vientos de tormenta (≥ 8 B)", "fr": "Vents de tempête (≥ 8 B)", "he": "רוחות סערה (≥ 8 בופורט)"]
        case .instruments: return ["en": "Weather Instruments", "pl": "Przyrządy pogodowe", "de": "Wetterinstrumente", "es": "Instrumentos meteorológicos", "fr": "Instruments météo", "he": "מכשירי מזג אוויר"]
        case .fronts: return ["en": "Weather Fronts", "pl": "Fronty atmosferyczne", "de": "Wetterfronten", "es": "Frentes meteorológicos", "fr": "Fronts météo", "he": "חזיתות מזג אוויר"]
        }
    }
}

struct WeatherNavItem {
    let key: String
    let topic: WeatherNavTopic
    let group: WeatherNavGroup?
    let term: [String: String]
    let clue: [String: String]
    let detail: [String: String]
    let compassBearing: Double?
    let compassTurn: Double?
    let compassShowCardinals: Bool
    let compassShowDegrees: Bool
    let symbolName: String?
    let symbolColorName: String?
    let levels: Set<GameLevel>
}

extension QuestionGenerator {

    var allWeatherNavItems: [WeatherNavItem] {
        Self.weatherNavStorage
    }

    func weatherNavByKey(_ key: String) -> WeatherNavItem? {
        Self.weatherNavStorage.first { $0.key == key }
    }

    func weatherNavPool(for level: GameLevel) -> [WeatherNavItem] {
        Self.weatherNavStorage.filter { $0.levels.contains(level) }
    }

    func localizedWeatherNavTerm(for item: WeatherNavItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.term[lang] ?? item.term["en"] ?? item.key
    }

    func localizedWeatherNavClue(for item: WeatherNavItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.clue[lang] ?? item.clue["en"] ?? ""
    }

    func localizedWeatherNavDetail(for item: WeatherNavItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.detail[lang] ?? item.detail["en"] ?? ""
    }

    func localizedWeatherNavTopic(for topic: WeatherNavTopic) -> String {
        let lang = currentPreferredLanguageCode()
        return topic.names[lang] ?? topic.names["en"] ?? topic.rawValue.capitalized
    }

    func localizedWeatherNavGroup(for group: WeatherNavGroup) -> String {
        let lang = currentPreferredLanguageCode()
        return group.names[lang] ?? group.names["en"] ?? group.rawValue.capitalized
    }

    func weatherNavGroup(matchingLocalizedTitle title: String) -> WeatherNavGroup? {
        let lower = title.lowercased()
        return WeatherNavGroup.allCases.first { localizedWeatherNavGroup(for: $0).lowercased() == lower }
    }

    func localizedWeatherNavDetails(for item: WeatherNavItem) -> [String] {
        let topicFmt = NSLocalizedString("wnav_detail_topic", comment: "Topic: %@")
        let clueFmt = NSLocalizedString("wnav_detail_clue", comment: "Key info: %@")
        let noteFmt = NSLocalizedString("wnav_detail_note", comment: "Note: %@")
        return [
            String(format: topicFmt, localizedWeatherNavTopic(for: item.topic)),
            String(format: clueFmt, localizedWeatherNavClue(for: item)),
            String(format: noteFmt, localizedWeatherNavDetail(for: item))
        ]
    }

    private static func wLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func wAll(_ value: String) -> [String: String] {
        ["en": value, "pl": value, "de": value, "es": value, "fr": value, "he": value]
    }

    private static func wnav(
        _ slug: String,
        _ levels: Set<GameLevel>,
        _ topic: WeatherNavTopic,
        group: WeatherNavGroup? = nil,
        term: [String: String],
        clue: [String: String],
        detail: [String: String],
        bearing: Double? = nil,
        turn: Double? = nil,
        cardinals: Bool = true,
        degrees: Bool = false,
        symbol: String? = nil,
        color: String? = nil
    ) -> WeatherNavItem {
        WeatherNavItem(
            key: "wnav_\(slug)",
            topic: topic,
            group: group,
            term: term,
            clue: clue,
            detail: detail,
            compassBearing: bearing,
            compassTurn: turn,
            compassShowCardinals: cardinals,
            compassShowDegrees: degrees,
            symbolName: symbol,
            symbolColorName: color,
            levels: levels
        )
    }

    static let weatherNavStorage: [WeatherNavItem] = [
        // MARK: - Beginner (20 new; b17..b20 overlap +Easy)
        wnav("north", [.beginner], .compass, group: .cardinals,
             term: wLoc("North (N)", "Północ (N)", "Norden (N)", "Norte (N)", "Nord (N)", "צפון (N)"),
             clue: wAll("0° / 360°"),
             detail: wLoc("Top of a standard map; reference heading 0°.", "Góra standardowej mapy; azymut 0°.", "Oben auf Standardkarten; Peilung 0°.", "Parte superior del mapa; rumbo 0°.", "Haut d'une carte standard ; cap 0°.", "חלקה העליון של מפה רגילה; כיוון 0°."),
             bearing: 0, cardinals: true, degrees: true),
        wnav("east", [.beginner], .compass, group: .cardinals,
             term: wLoc("East (E)", "Wschód (E)", "Osten (O)", "Este (E)", "Est (E)", "מזרח (E)"),
             clue: wAll("90°"),
             detail: wLoc("Direction where the Sun rises at equinoxes.", "Kierunek wschodu słońca w równonoc.", "Richtung des Sonnenaufgangs bei Tagundnachtgleiche.", "Dirección donde sale el sol en equinoccio.", "Direction du lever du soleil à l'équinoxe.", "הכיוון שממנו זורחת השמש בימי השוויון."),
             bearing: 90, cardinals: true, degrees: true),
        wnav("south", [.beginner], .compass, group: .cardinals,
             term: wLoc("South (S)", "Południe (S)", "Süden (S)", "Sur (S)", "Sud (S)", "דרום (S)"),
             clue: wAll("180°"),
             detail: wLoc("Directly opposite North on the compass rose.", "Naprzeciwko północy na róży kompasowej.", "Direkt gegenüber von Norden.", "Opuesto al norte en la rosa náutica.", "Opposé au nord sur la rose des vents.", "ממול לצפון על שושנת הרוחות."),
             bearing: 180, cardinals: true, degrees: true),
        wnav("west", [.beginner], .compass, group: .cardinals,
             term: wLoc("West (W)", "Zachód (W)", "Westen (W)", "Oeste (O)", "Ouest (O)", "מערב (W)"),
             clue: wAll("270°"),
             detail: wLoc("Direction where the Sun sets at equinoxes.", "Kierunek zachodu słońca w równonoc.", "Richtung des Sonnenuntergangs.", "Dirección donde se pone el sol.", "Direction du coucher du soleil.", "הכיוון שבו שוקעת השמש בימי השוויון."),
             bearing: 270, cardinals: true, degrees: true),
        wnav("northeast", [.beginner], .compass, group: .intercardinals,
             term: wLoc("Northeast (NE)", "Północny wschód (NE)", "Nordosten (NO)", "Noreste (NE)", "Nord-est (NE)", "צפון-מזרח (NE)"),
             clue: wAll("45°"),
             detail: wLoc("Halfway between North (0°) and East (90°).", "W połowie między północą a wschodem.", "Genau zwischen Norden (0°) und Osten (90°).", "Punto medio entre el norte y el este.", "À mi-chemin entre le nord et l'est.", "בדיוק בין צפון (0°) למזרח (90°)."),
             bearing: 45, cardinals: true, degrees: true),
        wnav("southeast", [.beginner], .compass, group: .intercardinals,
             term: wLoc("Southeast (SE)", "Południowy wschód (SE)", "Südosten (SO)", "Sureste (SE)", "Sud-est (SE)", "דרום-מזרח (SE)"),
             clue: wAll("135°"),
             detail: wLoc("Halfway between East (90°) and South (180°).", "W połowie między wschodem a południem.", "Genau zwischen Osten (90°) und Süden (180°).", "Punto medio entre el este y el sur.", "À mi-chemin entre l'est et le sud.", "בדיוק בין מזרח (90°) לדרום (180°)."),
             bearing: 135, cardinals: true, degrees: true),
        wnav("southwest", [.beginner], .compass, group: .intercardinals,
             term: wLoc("Southwest (SW)", "Południowy zachód (SW)", "Südwesten (SW)", "Suroeste (SO)", "Sud-ouest (SO)", "דרום-מערב (SW)"),
             clue: wAll("225°"),
             detail: wLoc("Halfway between South (180°) and West (270°).", "W połowie między południem a zachodem.", "Genau zwischen Süden (180°) und Westen (270°).", "Punto medio entre el sur y el oeste.", "À mi-chemin entre le sud et l'ouest.", "בדיוק בין דרום (180°) למערב (270°)."),
             bearing: 225, cardinals: true, degrees: true),
        wnav("cumulus", [.beginner], .clouds, group: .lowClouds,
             term: wAll("Cumulus"),
             clue: wLoc("Puffy cotton-like fair-weather clouds", "Puszyste chmury pięknej pogody", "Bauschige Schönwetter-Quellwolken", "Nubes esponjosas de buen tiempo", "Nuages cotonneux de beau temps", "עננים נפוחים של מזג אוויר נאה"),
             detail: wLoc("Flat bases and fluffy white tops in sunny skies.", "Płaska podstawa i białe wierzchołki w słoneczne dni.", "Flache Unterseite und weiße Kuppen bei Sonnenschein.", "Base plana y cimas blancas bajo cielo soleado.", "Base plate et sommets blancs par temps ensoleillé.", "בסיס שטוח וראשים לבנים בימי שמש."),
             symbol: "cloud.sun.fill", color: "BLUE"),
        wnav("stratus", [.beginner], .clouds, group: .lowClouds,
             term: wAll("Stratus"),
             clue: wLoc("Flat low gray sheet cloud", "Niska szara warstwa chmur", "Flache, tiefe graue Schichtwolke", "Manto gris bajo y uniforme", "Couche grise basse et uniforme", "שכבת עננים אפורה ונמוכה"),
             detail: wLoc("Covers the sky like a blanket; may bring drizzle.", "Zakrywa niebo jak koc; przynosi mżawkę.", "Bedeckt den Himmel gleichmäßig; oft mit Nieselregen.", "Cubre el cielo y puede dejar llovizna.", "Couvre le ciel et apporte parfois de la bruine.", "מכסה את השמיים ועשוי להביא טפטוף."),
             symbol: "cloud.fill", color: "TEAL"),
        wnav("cirrus", [.beginner], .clouds, group: .highClouds,
             term: wAll("Cirrus"),
             clue: wLoc("High wispy ice-crystal streaks", "Wysokie pierzaste chmury lodowe", "Hohe faserige Eiswolken", "Nubes altas fibrosas de hielo", "Nuages élevés filamenteux de glace", "עננים גבוהים ונוצתיים מגבישי קרח"),
             detail: wLoc("Thin 'mare's tails' above 6 km warning of changing weather.", "Cienkie smugi powyżej 6 km zapowiadające zmianę pogody.", "Dünne Federwolken über 6 km Höhe.", "Finas estelas sobre 6 km que anuncian cambios.", "Fins filaments au-dessus de 6 km.", "פסים דקים מעל 6 ק״מ המבשרים שינוי מזג אוויר."),
             symbol: "wind", color: "CYAN"),
        wnav("fog", [.beginner], .clouds, group: .lowClouds,
             term: wLoc("Fog", "Mgła", "Nebel", "Niebla", "Brouillard", "ערפל"),
             clue: wLoc("Cloud touching the ground (<1 km visibility)", "Chmura przy ziemi (widoczność <1 km)", "Wolke am Boden (<1 km Sicht)", "Nube a ras de suelo (<1 km)", "Nuage au sol (visibilité <1 km)", "ענן הנוגע בקרקע (ראות <1 ק״מ)"),
             detail: wLoc("Tiny suspended water droplets right at Earth's surface.", "Drobne kropelki wody zawieszone tuż przy gruncie.", "Feine Wassertropfen direkt über dem Boden.", "Gotas suspendidas cerca de la superficie.", "Gouttelettes suspendues près du sol.", "טיפות מים זעירות סמוך לפני הקרקע."),
             symbol: "cloud.fog.fill", color: "TEAL"),
        wnav("beaufort_0", [.beginner], .beaufort,
             term: wLoc("Beaufort 0 — Calm", "0° B — Cisza", "Beaufort 0 — Windstille", "Beaufort 0 — Calma", "Beaufort 0 — Calme", "בופורט 0 — שקט"),
             clue: wLoc("<1 km/h • Smoke rises vertically", "<1 km/h • Dym unosi się pionowo", "<1 km/h • Rauch steigt senkrecht", "<1 km/h • El humo sube recto", "<1 km/h • La fumée monte droit", "<1 קמ״ש • העשן עולה ישר למעלה"),
             detail: wLoc("Sea looks completely smooth like a mirror.", "Powierzchnia morza gładka jak lustro.", "Spiegelglatte Wasseroberfläche.", "Superficie del mar como un espejo.", "Mer d'huile comme un miroir.", "פני הים חלקים לחלוטין כמראה."),
             symbol: "sun.max.fill", color: "ORANGE"),
        wnav("beaufort_3", [.beginner], .beaufort,
             term: wLoc("Beaufort 3 — Gentle Breeze", "3° B — Łagodny wiatr", "Beaufort 3 — Schwache Brise", "Beaufort 3 — Flojo", "Beaufort 3 — Petite brise", "בופורט 3 — משב קל"),
             clue: wLoc("12–19 km/h • Leaves & flags move", "12–19 km/h • Ruch liści i flag", "12–19 km/h • Blätter & Wimpel wehen", "12–19 km/h • Mueve hojas y banderas", "12–19 km/h • Feuilles et fanions bougent", "12–19 קמ״ש • עלים ודגלים מתנופפים"),
             detail: wLoc("Small twigs constantly wave in a gentle breeze.", "Gałązki i lekkie flagi stale falują.", "Zweige in ständiger Bewegung.", "Las ramas pequeñas se agitan sin cesar.", "Les brindilles s'agitent continuellement.", "ענפים קטנים נעים בהתמדה."),
             symbol: "wind", color: "TEAL"),
        wnav("beaufort_12", [.beginner], .beaufort, group: .stormWinds,
             term: wLoc("Beaufort 12 — Hurricane Force", "12° B — Huragan", "Beaufort 12 — Orkan", "Beaufort 12 — Huracán", "Beaufort 12 — Ouragan", "בופורט 12 — הוריקן"),
             clue: wLoc("≥118 km/h • Extreme devastation", "≥118 km/h • Ogromne zniszczenia", "≥118 km/h • Schwerste Verwüstung", "≥118 km/h • Devastación extrema", "≥118 km/h • Ravages extrêmes", "≥118 קמ״ש • הרס קיצוני"),
             detail: wLoc("Maximum level on the Beaufort scale; air filled with foam.", "Najwyższy stopień skali Beauforta.", "Höchststufe der Beaufort-Skala.", "Nivel máximo de la escala Beaufort.", "Niveau maximal de l'échelle Beaufort.", "הדרגה המרבית בסולם בופורט."),
             symbol: "tornado", color: "RED"),
        wnav("thermometer", [.beginner], .meteorology, group: .instruments,
             term: wLoc("Thermometer", "Termometr", "Thermometer", "Termómetro", "Thermomètre", "מדחום"),
             clue: wLoc("Measures air temperature", "Mierzy temperaturę powietrza", "Misst die Lufttemperatur", "Mide la temperatura del aire", "Mesure la température de l'air", "מודד את טמפרטורת האוויר"),
             detail: wLoc("Reports weather warmth in °C, °F, or K.", "Wskazuje temperaturę w °C lub °F.", "Zeigt Wärme in °C oder °F an.", "Indica la temperatura en °C o °F.", "Indique la température en °C ou °F.", "מציג טמפרטורה במעלות צלזיוס או פרנהייט."),
             symbol: "thermometer", color: "RED"),
        wnav("rain_gauge", [.beginner], .meteorology, group: .instruments,
             term: wLoc("Rain Gauge", "Deszczomierz", "Regenmesser", "Pluviómetro", "Pluviomètre", "מד גשם"),
             clue: wLoc("Measures rainfall depth (mm)", "Mierzy ilość opadów (mm)", "Misst die Niederschlagsmenge (mm)", "Mide la precipitación en mm", "Mesure la hauteur de pluie (mm)", "מודד כמות משקעים במ״מ"),
             detail: wLoc("Also called a pluviometer; 1 mm equals 1 L/m².", "1 mm opadu oznacza 1 litr wody na m².", "1 mm entspricht 1 Liter pro m².", "1 mm equivale a 1 litro por m².", "1 mm équivaut à 1 litre par m².", "1 מ״מ שקול לליטר אחד למ״ר."),
             symbol: "drop.fill", color: "BLUE"),
        // Overlap b17..b20 into Easy
        wnav("northwest", [.beginner, .easy], .compass, group: .intercardinals,
             term: wLoc("Northwest (NW)", "Północny zachód (NW)", "Nordwesten (NW)", "Noroeste (NO)", "Nord-ouest (NO)", "צפון-מערב (NW)"),
             clue: wAll("315°"),
             detail: wLoc("Halfway between West (270°) and North (360°).", "W połowie między zachodem a północą.", "Genau zwischen Westen (270°) und Norden.", "Punto medio entre oeste y norte.", "À mi-chemin entre l'ouest et le nord.", "בדיוק בין מערב (270°) לצפון (360°)."),
             bearing: 315, cardinals: true, degrees: true),
        wnav("cumulonimbus", [.beginner, .easy], .clouds,
             term: wAll("Cumulonimbus"),
             clue: wLoc("Towering thunderstorm anvil cloud", "Potężna chmura burzowa", "Turmhohe Gewitterwolke", "Nube de tormenta con yunque", "Nuage d'orage à enclume", "ענן סערה מתנשא בצורת סדן"),
             detail: wLoc("Produces lightning, thunder, heavy rain, and hail.", "Wywołuje błyskawice, grzmoty, ulewy i grad.", "Bringt Blitz, Donner, Starkregen und Hagel.", "Genera rayos, truenos, lluvias y granizo.", "Provoque foudre, tonnerre et grêle.", "מביא ברקים, רעמים, גשם כבד וברד."),
             symbol: "cloud.bolt.rain.fill", color: "PURPLE"),
        wnav("beaufort_6", [.beginner, .easy], .beaufort,
             term: wLoc("Beaufort 6 — Strong Breeze", "6° B — Silny wiatr", "Beaufort 6 — Starker Wind", "Beaufort 6 — Fresco", "Beaufort 6 — Vent frais", "בופורט 6 — רוח ערה"),
             clue: wLoc("39–49 km/h • Umbrellas hard to hold", "39–49 km/h • Trudno utrzymać parasol", "39–49 km/h • Schirme schwer zu halten", "39–49 km/h • Difícil usar paraguas", "39–49 km/h • Parapluies difficiles", "39–49 קמ״ש • קשה להחזיק מטרייה"),
             detail: wLoc("Large branches move and overhead wires whistle.", "Duże gałęzie kołyszą się, a druty świszczą.", "Große Äste bewegen sich, Leitungen pfeifen.", "Grandes ramas se mueven y los cables silban.", "Grosses branches agitées, câbles sifflants.", "ענפים גדולים מתנועעים וחוטי חשמל שורקים."),
             symbol: "wind", color: "ORANGE"),
        wnav("wind_vane", [.beginner, .easy], .meteorology, group: .instruments,
             term: wLoc("Wind Vane", "Wiatrowskaz", "Windfahne", "Veleta", "Girouette", "שבשבת רוח"),
             clue: wLoc("Shows wind direction", "Wskazuje kierunek wiatru", "Zeigt die Windrichtung an", "Indica la dirección del viento", "Indique la direction du vent", "מציגה את כיוון הרוח"),
             detail: wLoc("Pointer faces INTO the direction the wind blows from.", "Strzałka zwraca się w stronę, z której wieje wiatr.", "Zeigt in die Richtung, aus der der Wind kommt.", "Apunta hacia el origen del viento.", "Pointe vers l'origine du vent.", "מצביעה לעבר הכיוון שממנו הרוח נושבת."),
             symbol: "location.north.fill", color: "TEAL"),

        // MARK: - Easy (16 new; e13..e16 overlap +Medium)
        wnav("turn_n_90_cw", [.easy], .compass,
             term: wLoc("Face N, turn 90° right", "Z północy 90° w prawo", "Von N um 90° rechts", "Desde N, girar 90° derecha", "Depuis N, 90° à droite", "פנייה מצפון 90° ימינה"),
             clue: wLoc("East (090°)", "Wschód (090°)", "Osten (090°)", "Este (090°)", "Est (090°)", "מזרח (090°)"),
             detail: wLoc("Adding 90° clockwise from 0° gives 90°.", "0° + 90° = 90° (wschód).", "0° + 90° im Uhrzeigersinn = 90°.", "0° + 90° en sentido horario = 90°.", "0° + 90° horaire = 90°.", "0° + 90° עם כיוון השעון = 90°."),
             bearing: 0, turn: 90, cardinals: true, degrees: false),
        wnav("turn_e_90_cw", [.easy], .compass,
             term: wLoc("Face E, turn 90° right", "Ze wschodu 90° w prawo", "Von O um 90° rechts", "Desde E, girar 90° derecha", "Depuis E, 90° à droite", "פנייה ממזרח 90° ימינה"),
             clue: wLoc("South (180°)", "Południe (180°)", "Süden (180°)", "Sur (180°)", "Sud (180°)", "דרום (180°)"),
             detail: wLoc("Adding 90° clockwise from 90° gives 180°.", "90° + 90° = 180° (południe).", "90° + 90° = 180° (Süden).", "90° + 90° = 180° (sur).", "90° + 90° = 180° (sud).", "90° + 90° = 180° (דרום)."),
             bearing: 90, turn: 90, cardinals: true, degrees: false),
        wnav("turn_s_90_ccw", [.easy], .compass,
             term: wLoc("Face S, turn 90° left", "Z południa 90° w lewo", "Von S um 90° links", "Desde S, girar 90° izquierda", "Depuis S, 90° à gauche", "פנייה מדרום 90° שמאלה"),
             clue: wLoc("East (090°)", "Wschód (090°)", "Osten (090°)", "Este (090°)", "Est (090°)", "מזרח (090°)"),
             detail: wLoc("Subtracting 90° from 180° returns to 90°.", "180° − 90° = 90° (wschód).", "180° − 90° = 90° (Osten).", "180° − 90° = 90° (este).", "180° − 90° = 90° (est).", "180° − 90° = 90° (מזרח)."),
             bearing: 180, turn: -90, cardinals: true, degrees: false),
        wnav("turn_w_180", [.easy], .compass,
             term: wLoc("Face W, turn 180°", "Z zachodu zwrot 180°", "Von W um 180° drehen", "Desde O, girar 180°", "Depuis O, demi-tour 180°", "סיבוב 180° ממערב"),
             clue: wLoc("East (090°)", "Wschód (090°)", "Osten (090°)", "Este (090°)", "Est (090°)", "מזרח (090°)"),
             detail: wLoc("A half-turn always lands on the opposite heading.", "Obrót o 180° zawsze prowadzi w przeciwny kierunek.", "180° führt immer zur Gegenrichtung.", "Media vuelta apunta siempre al rumbo opuesto.", "Un demi-tour mène au cap opposé.", "חצי סיבוב תמיד מוביל לכיוון הנגדי."),
             bearing: 270, turn: 180, cardinals: true, degrees: false),
        wnav("nimbostratus", [.easy], .clouds,
             term: wAll("Nimbostratus"),
             clue: wLoc("Dark thick continuous rain cloud", "Ciemna gruba chmura ciągłego deszczu", "Dunkle Dauerregenwolke", "Nube oscura de lluvia continua", "Nuage sombre de pluie continue", "ענן גשם אפור, עבה ומתמשך"),
             detail: wLoc("Produces steady, long-lasting rain or snow without thunder.", "Przynosi długotrwały deszcz lub śnieg bez burzy.", "Bringt anhaltenden Regen oder Schnee.", "Causa lluvia o nieve constante sin truenos.", "Apporte pluie ou neige régulière sans orage.", "מביא גשם או שלג רצופים ללא סופת רעמים."),
             symbol: "cloud.rain.fill", color: "BLUE"),
        wnav("altocumulus", [.easy], .clouds,
             term: wAll("Altocumulus"),
             clue: wLoc("Mid-altitude white dappled patches", "Średnie kłębiaste płatki chmur", "Mittelhohe weiße Schäfchenwolken", "Nubes medias en parches blancos", "Nuages moyens en flocons blancs", "ענני גובה בינוני בכתמים לבנים"),
             detail: wLoc("Often resembles rows of fish scales or sheep wool (2–6 km).", "Często przypominają stado baranków na wysokości 2–6 km.", "Erinnern an Schafherden in 2–6 km Höhe.", "Parecen rebaños o escamas entre 2 y 6 km.", "Rappellent des moutons entre 2 et 6 km.", "נראים כלהקת כבשים בגובה 2–6 ק״מ."),
             symbol: "cloud.fill", color: "BLUE"),
        wnav("altostratus", [.easy], .clouds,
             term: wAll("Altostratus"),
             clue: wLoc("Mid-level gray veil dimming the Sun", "Średnia zasłona przyćmiewająca słońce", "Mittelhohe graue Wolkenschicht", "Velo gris medio que atenúa el sol", "Voile gris moyen voilant le soleil", "צעיף עננים אפור המסתיר את השמש"),
             detail: wLoc("Sun shines faintly as if viewed through frosted glass.", "Słońce prześwituje jak przez matową szybę.", "Die Sonne scheint wie durch Milchglas.", "El sol se ve opaco tras un vidrio esmerilado.", "Le soleil apparaît comme derrière un verre dépoli.", "השמש נראית עמומה כדרך זכוכית חלבית."),
             symbol: "cloud.sun.fill", color: "INDIGO"),
        wnav("beaufort_1", [.easy], .beaufort,
             term: wLoc("Beaufort 1 — Light Air", "1° B — Powiew", "Beaufort 1 — Leiser Zug", "Beaufort 1 — Ventolina", "Beaufort 1 — Très légère brise", "בופורט 1 — נשיבה קלה"),
             clue: wLoc("1–5 km/h • Smoke drifts slightly", "1–5 km/h • Dym lekko się odchyla", "1–5 km/h • Rauch treibt leicht ab", "1–5 km/h • El humo se inclina", "1–5 km/h • Fumée légèrement déviée", "1–5 קמ״ש • העשן נסחף קלות"),
             detail: wLoc("Direction shown by smoke, not yet by a wind vane.", "Kierunek widać po dymie, jeszcze nie na wiatrowskazie.", "Windfahne dreht sich noch nicht.", "El humo muestra dirección, la veleta no.", "La fumée bouge mais pas la girouette.", "העשן מראה כיוון, אך השבשבת עוד לא זזה."),
             symbol: "wind", color: "CYAN"),
        wnav("beaufort_2", [.easy], .beaufort,
             term: wLoc("Beaufort 2 — Light Breeze", "2° B — Słaby wiatr", "Beaufort 2 — Leichte Brise", "Beaufort 2 — Brisa ligera", "Beaufort 2 — Légère brise", "בופורט 2 — רוח קלה"),
             clue: wLoc("6–11 km/h • Felt on face, leaves rustle", "6–11 km/h • Szelest liści, czuć na twarzy", "6–11 km/h • Auf Haut spürbar", "6–11 km/h • Se siente en la cara", "6–11 km/h • Sentie sur le visage", "6–11 קמ״ש • מורגשת על הפנים"),
             detail: wLoc("Ordinary wind vanes begin turning gently.", "Wiatrowskazy zaczynają reagować na wiatr.", "Windfahnen beginnen sich zu drehen.", "Las veletas empiezan a moverse.", "Les girouettes commencent à tourner.", "שבשבות מתחילות להסתובב בעדינות."),
             symbol: "wind", color: "CYAN"),
        wnav("beaufort_4", [.easy], .beaufort,
             term: wLoc("Beaufort 4 — Moderate Breeze", "4° B — Umiarkowany wiatr", "Beaufort 4 — Mäßige Brise", "Beaufort 4 — Bonancible", "Beaufort 4 — Jolie brise", "בופורט 4 — רוח מתונה"),
             clue: wLoc("20–28 km/h • Raises dust & loose paper", "20–28 km/h • Podnosi kurz i papier", "20–28 km/h • Hebt Staub und Papier", "20–28 km/h • Levanta polvo y papeles", "20–28 km/h • Soulève poussière et papiers", "20–28 קמ״ש • מרימה אבק וניירות"),
             detail: wLoc("Small tree branches sway and small waves develop whitecaps.", "Małe gałęzie się kołyszą, pojawiają się białe grzywki.", "Kleine Äste schwanken, erste Schaumkronen.", "Pequeñas ramas oscilan; olas con espuma.", "Petites branches mobiles et moutons en mer.", "ענפים קטנים מתנועעים ונוצרים קצפים קלים."),
             symbol: "wind", color: "TEAL"),
        wnav("beaufort_5", [.easy], .beaufort,
             term: wLoc("Beaufort 5 — Fresh Breeze", "5° B — Dość silny wiatr", "Beaufort 5 — Frische Brise", "Beaufort 5 — Fresquito", "Beaufort 5 — Bonne brise", "בופורט 5 — רוח רעננה"),
             clue: wLoc("29–38 km/h • Small leafy trees sway", "29–38 km/h • Kołyszą się młode drzewa", "29–38 km/h • Kleine Bäume schwanken", "29–38 km/h • Árboles pequeños se mecen", "29–38 km/h • Petits arbres se balancent", "29–38 קמ״ש • עצים צעירים מתנועעים"),
             detail: wLoc("Crested wavelets form on inland lakes.", "Na jeziorach pojawiają się fale z białymi grzywami.", "Schaumkronen auch auf Binnenseen.", "Olas con crestas en lagos interiores.", "Vagues crêtées sur les lacs intérieurs.", "גלים עם קצף נוצרים גם באגמים."),
             symbol: "wind", color: "GREEN"),
        wnav("hygrometer", [.easy], .meteorology, group: .instruments,
             term: wLoc("Hygrometer", "Higrometr", "Hygrometer", "Higrómetro", "Hygromètre", "מד לחות"),
             clue: wLoc("Measures relative humidity (%)", "Mierzy wilgotność względną (%)", "Misst die relative Luftfeuchte (%)", "Mide la humedad relativa (%)", "Mesure l'humidité relative (%)", "מודד לחות יחסית (%)"),
             detail: wLoc("100% humidity means air is fully saturated with vapor.", "100% oznacza powietrze całkowicie nasycone parą wodną.", "100 % bedeutet gesättigte Luft.", "100 % indica aire totalmente saturado.", "100 % signifie un air saturé de vapeur.", "100% לחות מעידים על אוויר רווי לחלוטין."),
             symbol: "humidity.fill", color: "CYAN"),
        // Overlap e13..e16 into Medium
        wnav("stratocumulus", [.easy, .medium], .clouds, group: .lowClouds,
             term: wAll("Stratocumulus"),
             clue: wLoc("Low lumpy gray-white cloud rolls", "Niskie wały szaro-białych chmur", "Tiefe grau-weiße Wolkenballen", "Rollos bajos grisáceos y blancos", "Rouleaux bas gris et blancs", "עננים נמוכים וגבשושיים"),
             detail: wLoc("Most common cloud type covering vast portions of Earth.", "Najczęstszy rodzaj chmur nad powierzchnią Ziemi.", "Häufigste Wolkenart weltweit.", "Tipo de nube más común en el planeta.", "Type de nuage le plus fréquent sur Terre.", "סוג הענן הנפוץ ביותר על פני כדור הארץ."),
             symbol: "cloud.fill", color: "INDIGO"),
        wnav("beaufort_8", [.easy, .medium], .beaufort, group: .stormWinds,
             term: wLoc("Beaufort 8 — Gale", "8° B — Sztorm / Wichura", "Beaufort 8 — Stürmischer Wind", "Beaufort 8 — Temporal", "Beaufort 8 — Coup de vent", "בופורט 8 — סער"),
             clue: wLoc("62–74 km/h • Breaks twigs off trees", "62–74 km/h • Łamie gałązki drzew", "62–74 km/h • Bricht Zweige von Bäumen", "62–74 km/h • Rompe ramitas", "62–74 km/h • Casse des rameaux", "62–74 קמ״ש • שובר ענפים דקים"),
             detail: wLoc("Walking directly into the wind becomes difficult.", "Chodzenie pod wiatr staje się bardzo trudne.", "Gehen gegen den Wind wird schwer.", "Caminar contra el viento cuesta mucho.", "Avancer face au vent devient pénible.", "הליכה כנגד הרוח נעשית קשה מאוד."),
             symbol: "wind", color: "ORANGE"),
        wnav("barometer", [.easy, .medium], .meteorology, group: .instruments,
             term: wLoc("Barometer", "Barometr", "Barometer", "Barómetro", "Baromètre", "ברומטר"),
             clue: wLoc("Measures atmospheric air pressure", "Mierzy ciśnienie atmosferyczne", "Misst den Luftdruck", "Mide la presión atmosférica", "Mesure la pression atmosphérique", "מודד לחץ אטמוספירי"),
             detail: wLoc("Falling pressure often signals approaching storms.", "Spadek ciśnienia często zapowiada pogorszenie pogody.", "Fallender Luftdruck kündigt oft Stürme an.", "Presión en baja suele anunciar tormentas.", "Une baisse annonce souvent le mauvais temps.", "ירידת לחץ מבשרת לעיתים סערה מתקרבת."),
             symbol: "gauge", color: "INDIGO"),
        wnav("anemometer", [.easy, .medium], .meteorology, group: .instruments,
             term: wLoc("Anemometer", "Anemometr (wiatromierz)", "Anemometer", "Anemómetro", "Anémomètre", "מד רוח (אנמומטר)"),
             clue: wLoc("Measures wind speed", "Mierzy prędkość wiatru", "Misst die Windgeschwindigkeit", "Mide la velocidad del viento", "Mesure la vitesse du vent", "מודד את מהירות הרוח"),
             detail: wLoc("Spinning cups rotate faster as wind velocity rises.", "Obracające się czasze mierzą prędkość wiatru.", "Schalenkreuz dreht sich schneller bei starkem Wind.", "Sus cazoletas giran según la velocidad del aire.", "Ses coupelles tournent selon la force du vent.", "הכוסות המסתובבות מאיצות ככל שהרוח מתחזקת."),
             symbol: "speedometer", color: "ORANGE"),

        // MARK: - Medium (16 new; m13..m16 overlap +Hard)
        wnav("nne", [.medium], .compass,
             term: wLoc("North-Northeast (NNE)", "Północ-północny wschód (NNE)", "Nordnordost (NNO)", "Nornoreste (NNE)", "Nord-nord-est (NNE)", "צפון-צפון-מזרח (NNE)"),
             clue: wAll("22.5°"),
             detail: wLoc("Halfway between North (0°) and Northeast (45°).", "W połowie między N (0°) i NE (45°).", "Genau zwischen N (0°) und NO (45°).", "Entre N (0°) y NE (45°).", "Entre N (0°) et NE (45°).", "בדיוק בין צפון (0°) לצפון-מזרח (45°)."),
             bearing: 22.5, cardinals: true, degrees: true),
        wnav("ese", [.medium], .compass,
             term: wLoc("East-Southeast (ESE)", "Wschód-południowy wschód (ESE)", "Ostsüdost (OSO)", "Estesureste (ESE)", "Est-sud-est (ESE)", "מזרח-דרום-מזרח (ESE)"),
             clue: wAll("112.5°"),
             detail: wLoc("Halfway between East (90°) and Southeast (135°).", "W połowie między E (90°) i SE (135°).", "Genau zwischen O (90°) und SO (135°).", "Entre E (90°) y SE (135°).", "Entre E (90°) et SE (135°).", "בדיוק בין מזרח (90°) לדרום-מזרח (135°)."),
             bearing: 112.5, cardinals: true, degrees: true),
        wnav("ssw", [.medium], .compass,
             term: wLoc("South-Southwest (SSW)", "Południe-południowy zachód (SSW)", "Südsüdwest (SSW)", "Sursuroeste (SSO)", "Sud-sud-ouest (SSO)", "דרום-דרום-מערב (SSW)"),
             clue: wAll("202.5°"),
             detail: wLoc("Halfway between South (180°) and Southwest (225°).", "W połowie między S (180°) i SW (225°).", "Genau zwischen S (180°) und SW (225°).", "Entre S (180°) y SO (225°).", "Entre S (180°) et SO (225°).", "בדיוק בין דרום (180°) לדרום-מערב (225°)."),
             bearing: 202.5, cardinals: true, degrees: true),
        wnav("turn_e_135_cw", [.medium], .compass,
             term: wLoc("Face E, turn 135° right", "Ze wschodu 135° w prawo", "Von O um 135° rechts", "Desde E, girar 135° derecha", "Depuis E, 135° à droite", "ממזרח 135° ימינה"),
             clue: wLoc("Southwest (225°)", "Południowy zachód (225°)", "Südwesten (225°)", "Suroeste (225°)", "Sud-ouest (225°)", "דרום-מערב (225°)"),
             detail: wLoc("90° + 135° = 225° (Southwest).", "90° + 135° = 225° (SW).", "90° + 135° = 225° (SW).", "90° + 135° = 225° (SO).", "90° + 135° = 225° (SO).", "90° + 135° = 225° (דרום-מערב)."),
             bearing: 90, turn: 135, cardinals: true, degrees: false),
        wnav("turn_nw_180", [.medium], .compass,
             term: wLoc("Face NW, turn 180°", "Z NW zwrot 180°", "Von NW um 180° drehen", "Desde NO, girar 180°", "Depuis NO, demi-tour 180°", "סיבוב 180° מצפון-מערב"),
             clue: wLoc("Southeast (135°)", "Południowy wschód (135°)", "Südosten (135°)", "Sureste (135°)", "Sud-est (135°)", "דרום-מזרח (135°)"),
             detail: wLoc("315° − 180° = 135° (Southeast).", "315° − 180° = 135° (SE).", "315° − 180° = 135° (SO).", "315° − 180° = 135° (SE).", "315° − 180° = 135° (SE).", "315° − 180° = 135° (דרום-מזרח)."),
             bearing: 315, turn: 180, cardinals: true, degrees: false),
        wnav("cirrostratus", [.medium], .clouds, group: .highClouds,
             term: wAll("Cirrostratus"),
             clue: wLoc("High sheet creating Sun/Moon halo", "Wysoka zasłona tworząca halo", "Hoher Schleier mit Halo-Ring", "Velo alto que forma halo solar", "Voile élevé formant un halo", "צעיף עננים גבוה היוצר הילה"),
             detail: wLoc("Ice crystals refract sunlight into bright luminous rings.", "Kryształki lodu załamują światło tworząc świetlisty krąg.", "Eiskristalle erzeugen Lichtringe um Sonne oder Mond.", "Cristales de hielo refractan la luz en un anillo.", "Les cristaux de glace forment un anneau lumineux.", "גבישי הקרח שוברים את האור להילה סביב השמש או הירח."),
             symbol: "sun.haze.fill", color: "CYAN"),
        wnav("cirrocumulus", [.medium], .clouds, group: .highClouds,
             term: wAll("Cirrocumulus"),
             clue: wLoc("High tiny rippled 'mackerel sky'", "Wysokie drobne zmarszczki lodowe", "Hohe feine Rippen (Schäfchen)", "Nubes altas rizadas ('cielo aborregado')", "Petites rides élevées ('ciel pommelé')", "עננים גבוהים באדוות קטנות"),
             detail: wLoc("Pure ice-crystal ripples lacking gray shadows.", "Drobne fale bez szarych cieni powyżej 6 km.", "Schattenlose weiße Eiskristall-Wölkchen.", "Ondas blancas sin sombra sobre 6 km.", "Ondulations blanches sans ombre en altitude.", "אדוות לבנות ללא צל בגובה רב."),
             symbol: "cloud.sun.fill", color: "CYAN"),
        wnav("contrail", [.medium], .clouds, group: .highClouds,
             term: wLoc("Contrail", "Smuga kondensacyjna", "Kondensstreifen", "Estela de condensación", "Traînée de condensation", "פס התעבות"),
             clue: wLoc("Jet-engine ice trail at high altitude", "Smuga pary za samolotem odrzutowym", "Eisspur hinter Flugzeugtriebwerken", "Estela de hielo tras un avión", "Traînée de glace derrière un avion", "שובל קרח מאחורי מנועי סילון"),
             detail: wLoc("Hot exhaust moisture freezes instantly in cold upper air.", "Para wodna z silników błyskawicznie zamarza.", "Abgasfeuchte gefriert sofort in kalter Höhenluft.", "El vapor del motor se congela en altura.", "La vapeur des réacteurs gèle en altitude.", "אדי הפליטה קופאים מיד באוויר הקר בגובה."),
             symbol: "airplane", color: "BLUE"),
        wnav("beaufort_7", [.medium], .beaufort,
             term: wLoc("Beaufort 7 — Near Gale", "7° B — Bardzo silny wiatr", "Beaufort 7 — Steifer Wind", "Beaufort 7 — Frescachón", "Beaufort 7 — Grand frais", "בופורט 7 — רוח חזקה"),
             clue: wLoc("50–61 km/h • Whole trees sway", "50–61 km/h • Kołyszą się całe drzewa", "50–61 km/h • Ganze Bäume bewegen sich", "50–61 km/h • Se mecen árboles enteros", "50–61 km/h • Arbres entiers secoués", "50–61 קמ״ש • עצים שלמים מתנועעים"),
             detail: wLoc("Foam begins to blow in streaks across sea waves.", "Piana układa się w smugi na falach.", "Schaumstreifen bilden sich auf Wellen.", "La espuma forma rayas en el mar.", "L'écume forme des traînées sur la mer.", "קצף הים מסתדר בפסים על פני הגלים."),
             symbol: "wind", color: "ORANGE"),
        wnav("beaufort_9", [.medium], .beaufort, group: .stormWinds,
             term: wLoc("Beaufort 9 — Strong Gale", "9° B — Silny sztorm", "Beaufort 9 — Sturm", "Beaufort 9 — Temporal fuerte", "Beaufort 9 — Fort coup de vent", "בופורט 9 — סערה חזקה"),
             clue: wLoc("75–88 km/h • Minor roof damage", "75–88 km/h • Zrywa dachówki i kominy", "75–88 km/h • Kleinere Dachschäden", "75–88 km/h • Daños leves en tejados", "75–88 km/h • Dégâts légers aux toits", "75–88 קמ״ש • נזק קל לגגות"),
             detail: wLoc("High waves (up to 7 m) with rolling crests at sea.", "Wysokie fale na morzu do ok. 7 metrów.", "Hohe Wellen bis ca. 7 Meter.", "Olas altas de hasta unos 7 metros.", "Hautes vagues jusqu'à environ 7 mètres.", "גלים גבוהים של עד כ-7 מטרים בים."),
             symbol: "cloud.bolt.fill", color: "RED"),
        wnav("beaufort_11", [.medium], .beaufort, group: .stormWinds,
             term: wLoc("Beaufort 11 — Violent Storm", "11° B — Gwałtowny sztorm", "Beaufort 11 — Orkanartiger Sturm", "Beaufort 11 — Temporal huracanado", "Beaufort 11 — Violente tempête", "בופורט 11 — סופה אלימה"),
             clue: wLoc("103–117 km/h • Widespread damage", "103–117 km/h • Rozległe zniszczenia", "103–117 km/h • Schwere Schäden", "103–117 km/h • Daños generalizados", "103–117 km/h • Dégâts étendus", "103–117 קמ״ש • נזק נרחב"),
             detail: wLoc("Exceptionally high waves conceal mid-sized ships.", "Wyjątkowo wysokie fale mogą zakrywać statki.", "Riesige Wellen verdecken kleinere Schiffe.", "Olas inmensas ocultan embarcaciones.", "Vagues géantes masquant des navires.", "גלים עצומים העלולים להסתיר ספינות."),
             symbol: "tornado", color: "PURPLE"),
        wnav("high_pressure", [.medium], .meteorology,
             term: wLoc("High Pressure (Anticyclone)", "Wyż baryczny (antycyklon)", "Hochdruckgebiet", "Alta presión (anticiclón)", "Haute pression (anticyclone)", "לחץ גבוה (רמה)"),
             clue: wLoc("Sinking air → clear sunny weather", "Osiadające powietrze → pogodnie", "Absinkende Luft → meist heiter", "Aire descendente → cielo despejado", "Air descendant → temps dégagé", "אוויר שוקע → שמיים בהירים"),
             detail: wLoc("Marked 'H' on weather maps; spins clockwise in N. Hemisphere.", "Oznaczany literą 'W' / 'H' na mapach pogody.", "Auf Wetterkarten meist mit 'H' markiert.", "Marcada con 'A' o 'H' en mapas.", "Noté 'A' ou 'H' sur les cartes météo.", "מסומן באות H במפות סינופטיות."),
             symbol: "sun.max.fill", color: "ORANGE"),
        // Overlap m13..m16 into Hard
        wnav("wnw", [.medium, .hard], .compass,
             term: wLoc("West-Northwest (WNW)", "Zachód-północny zachód (WNW)", "Westnordwest (WNW)", "Oestenoroeste (ONO)", "Ouest-nord-ouest (ONO)", "מערב-צפון-מערב (WNW)"),
             clue: wAll("292.5°"),
             detail: wLoc("Halfway between West (270°) and Northwest (315°).", "W połowie między W (270°) i NW (315°).", "Genau zwischen W (270°) und NW (315°).", "Entre O (270°) y NO (315°).", "Entre O (270°) et NO (315°).", "בדיוק בין מערב (270°) לצפון-מערב (315°)."),
             bearing: 292.5, cardinals: true, degrees: true),
        wnav("anvil_cloud", [.medium, .hard], .clouds,
             term: wLoc("Anvil Cloud (Incus)", "Kowadło burzowe (incus)", "Ambosswolke (Incus)", "Nube yunque (incus)", "Nuage enclume (incus)", "ענן סדן (אינקוס)"),
             clue: wLoc("Flat spreading top of a storm cloud", "Spłaszczony szczyt chmury burzowej", "Flache Spitze einer Gewitterwolke", "Cima plana de un cumulonimbo", "Sommet plat d'un cumulonimbus", "פסגה שטוחה של ענן סערה"),
             detail: wLoc("Forms where rising air hits the stable tropopause ceiling.", "Powstaje przy tropopauzie, blokującej dalszy wzrost.", "Entsteht an der stabilen Tropopause.", "Se aplana al chocar con la tropopausa.", "S'étale en atteignant la tropopause.", "נוצר כשהאוויר העולה נבלם בטרופופאוזה."),
             symbol: "cloud.bolt.fill", color: "PURPLE"),
        wnav("beaufort_10", [.medium, .hard], .beaufort, group: .stormWinds,
             term: wLoc("Beaufort 10 — Storm", "10° B — Pełny sztorm", "Beaufort 10 — Schwerer Sturm", "Beaufort 10 — Temporal duro", "Beaufort 10 — Tempête", "בופורט 10 — סופה"),
             clue: wLoc("89–102 km/h • Uproots trees", "89–102 km/h • Wyrywa drzewa", "89–102 km/h • Entwurzelt Bäume", "89–102 km/h • Arranca árboles", "89–102 km/h • Déracine des arbres", "89–102 קמ״ש • עוקרת עצים"),
             detail: wLoc("Seldom experienced inland; sea surface turns white with foam.", "Rzadki w głębi lądu; morze pokryte białą pianą.", "Selten im Binnenland; See wirkt weiß.", "Raro tierra adentro; mar blanco de espuma.", "Rare à l'intérieur des terres ; mer blanche.", "נדירה בפנים הארץ; הים מלבין מקצף."),
             symbol: "cloud.bolt.rain.fill", color: "RED"),
        wnav("low_pressure", [.medium, .hard], .meteorology,
             term: wLoc("Low Pressure (Cyclone)", "Niż baryczny (cyklon)", "Tiefdruckgebiet", "Baja presión (ciclón)", "Basse pression (dépression)", "לחץ נמוך (שקע)"),
             clue: wLoc("Rising air → clouds & precipitation", "Wznoszące powietrze → chmury i deszcz", "Aufsteigende Luft → Wolken & Regen", "Aire ascendente → nubes y lluvia", "Air ascendant → nuages et pluie", "אוויר עולה → עננים ומשקעים"),
             detail: wLoc("Spins counter-clockwise in the Northern Hemisphere.", "W północnej półkuli kręci się przeciwnie do zegara.", "Dreht auf der Nordhalbkugel gegen die Uhr.", "Gira antihorario en el hemisferio norte.", "Tourne sens antihoraire au nord.", "מסתובב נגד כיוון השעון בחצי הכדור הצפוני."),
             symbol: "cloud.rain.fill", color: "BLUE"),

        // MARK: - Hard (16 new; h13..h16 overlap +Ultimate)
        wnav("ene", [.hard], .compass,
             term: wLoc("East-Northeast (ENE)", "Wschód-północny wschód (ENE)", "Ostnordost (ONO)", "Estenoreste (ENE)", "Est-nord-est (ENE)", "מזרח-צפון-מזרח (ENE)"),
             clue: wAll("67.5°"),
             detail: wLoc("Halfway between Northeast (45°) and East (90°).", "W połowie między NE (45°) i E (90°).", "Zwischen NO (45°) und O (90°).", "Entre NE (45°) y E (90°).", "Entre NE (45°) et E (90°).", "בדיוק בין צפון-מזרח למזרח."),
             bearing: 67.5, cardinals: false, degrees: true),
        wnav("sse", [.hard], .compass,
             term: wLoc("South-Southeast (SSE)", "Południe-południowy wschód (SSE)", "Südsüdost (SSO)", "Sursureste (SSE)", "Sud-sud-est (SSE)", "דרום-דרום-מזרח (SSE)"),
             clue: wAll("157.5°"),
             detail: wLoc("Halfway between Southeast (135°) and South (180°).", "W połowie między SE (135°) i S (180°).", "Zwischen SO (135°) und S (180°).", "Entre SE (135°) y S (180°).", "Entre SE (135°) et S (180°).", "בדיוק בין דרום-מזרח לדרום."),
             bearing: 157.5, cardinals: false, degrees: true),
        wnav("wsw", [.hard], .compass,
             term: wLoc("West-Southwest (WSW)", "Zachód-południowy zachód (WSW)", "Westsüdwest (WSW)", "Oestesuroeste (OSO)", "Ouest-sud-ouest (OSO)", "מערב-דרום-מערב (WSW)"),
             clue: wAll("247.5°"),
             detail: wLoc("Halfway between Southwest (225°) and West (270°).", "W połowie między SW (225°) i W (270°).", "Zwischen SW (225°) und W (270°).", "Entre SO (225°) y O (270°).", "Entre SO (225°) et O (270°).", "בדיוק בין דרום-מערב למערב."),
             bearing: 247.5, cardinals: false, degrees: true),
        wnav("turn_sw_90_ccw", [.hard], .compass,
             term: wLoc("Face SW, turn 90° left", "Z SW 90° w lewo", "Von SW um 90° links", "Desde SO, girar 90° izquierda", "Depuis SO, 90° à gauche", "מדרום-מערב 90° שמאלה"),
             clue: wLoc("Southeast (135°)", "Południowy wschód (135°)", "Südosten (135°)", "Sureste (135°)", "Sud-est (135°)", "דרום-מזרח (135°)"),
             detail: wLoc("225° − 90° = 135° (Southeast).", "225° − 90° = 135° (SE).", "225° − 90° = 135° (SO).", "225° − 90° = 135° (SE).", "225° − 90° = 135° (SE).", "225° − 90° = 135° (דרום-מזרח)."),
             bearing: 225, turn: -90, cardinals: true, degrees: false),
        wnav("recip_060", [.hard], .compass,
             term: wLoc("Opposite of 060°", "Odwrotny do 060°", "Gegenkurs zu 060°", "Opuesto a 060°", "Cap opposé à 060°", "כיוון נגדי ל-060°"),
             clue: wAll("240°"),
             detail: wLoc("Add 180° when bearing < 180°: 60 + 180 = 240°.", "Dla < 180° dodaj 180°: 60 + 180 = 240°.", "Unter 180° einfach 180° addieren.", "Si < 180°, suma 180°: 60 + 180 = 240°.", "Sous 180°, ajoutez 180° : 240°.", "מתחת ל-180° מוסיפים 180°: 240°."),
             bearing: 60, turn: 180, cardinals: false, degrees: true),
        wnav("lenticular", [.hard], .clouds,
             term: wLoc("Lenticular Cloud", "Chmura soczewkowata", "Lenticularis-Wolke", "Nube lenticular", "Nuage lenticulaire", "ענן עדשה"),
             clue: wLoc("Lens-shaped wave cloud near peaks", "Soczewkowata chmura nad górami", "Linsenwolke über Berggipfeln", "Nube con forma de lente en montañas", "Nuage en lentille près des sommets", "ענן בצורת עדשה מעל הרים"),
             detail: wLoc("Often mistaken for UFOs; signals strong mountain waves.", "Często mylona z UFO; oznacza silne prądy falowe.", "Oft für ein UFO gehalten; zeigt Gebirgswellen an.", "A veces confundida con ovnis; indica ondas de aire.", "Parfois prise pour un ovni ; signe d'ondes.", "מזוהה לעיתים בטעות כעב״ם; מסמן גלי הרים."),
             symbol: "cloud.fill", color: "ORANGE"),
        wnav("mammatus", [.hard], .clouds,
             term: wAll("Mammatus"),
             clue: wLoc("Pouch-like lobes under storm anvils", "Woreczkowate wypukłości pod burzą", "Beutelförmige Wolkenunterseiten", "Bolsas colgantes bajo tormentas", "Poches suspendues sous un orage", "בליטות דמויות כיס מתחת לסופה"),
             detail: wLoc("Form when cold sinking air plunges beneath storm clouds.", "Powstają przy opadaniu zimnego powietrza.", "Durch absinkende kalte Luftpakete.", "Nacen por aire frío descendente.", "Formées par de l'air froid descendant.", "נוצרות מירידת אוויר קר מתחת לענן."),
             symbol: "cloud.heavyrain.fill", color: "PURPLE"),
        wnav("shelf_cloud", [.hard], .clouds, group: .lowClouds,
             term: wLoc("Shelf Cloud (Arcus)", "Chmura szelfowa (wał szkwałowy)", "Böenkragen (Shelf Cloud)", "Nube estante (arcus)", "Arcus (nuage en rouleau)", "ענן מדף (ארקוס)"),
             clue: wLoc("Low wedge ahead of a squall line", "Niski klin przed nawałnicą", "Tiefer Keil vor einer Gewitterfront", "Cuña baja delante de una tormenta", "Coin bas précédant une ligne de grains", "טריז ענן נמוך בחזית סופה"),
             detail: wLoc("Signals an imminent burst of cool gusty winds.", "Zapowiada nagłe uderzenie chłodnych porywów wiatru.", "Kündigt plötzliche starke Böen an.", "Anuncia ráfagas frías repentinas.", "Annonce des rafales froides soudaines.", "מבשר משבי רוח קרים ופתאומיים."),
             symbol: "cloud.bolt.fill", color: "INDIGO"),
        wnav("cold_front", [.hard], .meteorology, group: .fronts,
             term: wLoc("Cold Front", "Front chłodny", "Kaltfront", "Frente frío", "Front froid", "חזית קרה"),
             clue: wLoc("Blue line with triangles on maps", "Niebieska linia z trójkątami", "Blaue Linie mit Dreiecken", "Línea azul con triángulos", "Ligne bleue à triangles", "קו כחול עם משולשים במפה"),
             detail: wLoc("Dense cold air wedges under warm air, triggering sharp showers.", "Zimne powietrze wypycha ciepłe, niosąc przelotne ulewy.", "Verdrängt warme Luft mit kurzen Schauern.", "Empuja el aire cálido generando chubascos.", "Soulève l'air chaud et cause des averses.", "דוחקת אוויר חם ומחוללת ממטרים חדים."),
             symbol: "arrow.down.right.circle.fill", color: "BLUE"),
        wnav("warm_front", [.hard], .meteorology, group: .fronts,
             term: wLoc("Warm Front", "Front ciepły", "Warmfront", "Frente cálido", "Front chaud", "חזית חמה"),
             clue: wLoc("Red line with semicircles on maps", "Czerwona linia z półkolami", "Rote Linie mit Halbkreisen", "Línea roja con semicírculos", "Ligne rouge à demi-cercles", "קו אדום עם חצאי עיגול"),
             detail: wLoc("Brings steady rain followed by milder humid air.", "Przynosi ciągły deszcz, potem ocieplenie.", "Bringt erst Dauerregen, dann mildere Luft.", "Deja lluvia persistente y luego aire templado.", "Apporte pluie continue puis air plus doux.", "מביאה גשם מתמשך ואחריו התחממות."),
             symbol: "arrow.up.right.circle.fill", color: "RED"),
        wnav("dew_point", [.hard], .meteorology,
             term: wLoc("Dew Point", "Punkt rosy", "Taupunkt", "Punto de rocío", "Point de rosée", "נקודת הטל"),
             clue: wLoc("Temperature where vapor condenses", "Temperatura skraplania pary wodnej", "Temperatur der Kondensation", "Temperatura en que el vapor condensa", "Température de condensation", "טמפרטורת התעבות אדי המים"),
             detail: wLoc("When air cools to its dew point, dew or fog forms.", "Gdy powietrze osiąga punkt rosy, powstaje rosa lub mgła.", "Bei Erreichen entsteht Tau oder Nebel.", "Al alcanzarse se forma rocío o niebla.", "À cette température se forment rosée ou brume.", "כשהאוויר מתקרר אליה נוצר טל או ערפל."),
             symbol: "drop.fill", color: "CYAN"),
        wnav("trade_winds", [.hard], .beaufort,
             term: wLoc("Trade Winds", "Pasaty", "Passatwinde", "Vientos alisios", "Alizés", "רוחות הסחר"),
             clue: wLoc("Steady tropical east-to-west winds", "Stałe tropikalne wiatry ze wschodu", "Beständige Tropenwinde nach Westen", "Vientos tropicales hacia el oeste", "Vents tropicaux d'est en ouest", "רוחות טרופיות קבועות ממזרח למערב"),
             detail: wLoc("Powered historic sailing routes across the Atlantic & Pacific.", "Napędzały dawne żaglowce przez oceany.", "Trieben einst Segelschiffe über den Atlantik.", "Impulsaron la navegación a vela histórica.", "Propulsèrent les voiliers historiques.", "הניעו את ספינות המפרש ההיסטוריות."),
             symbol: "wind", color: "TEAL"),
        // Overlap h13..h16 into Ultimate
        wnav("nnw", [.hard, .ultimate], .compass,
             term: wLoc("North-Northwest (NNW)", "Północ-północny zachód (NNW)", "Nordnordwest (NNW)", "Nornoroeste (NNO)", "Nord-nord-ouest (NNO)", "צפון-צפון-מערב (NNW)"),
             clue: wAll("337.5°"),
             detail: wLoc("Halfway between Northwest (315°) and North (360°).", "W połowie między NW (315°) i N (360°).", "Zwischen NW (315°) und N (360°).", "Entre NO (315°) y N (360°).", "Entre NO (315°) et N (360°).", "בדיוק בין צפון-מערב לצפון."),
             bearing: 337.5, cardinals: false, degrees: true),
        wnav("virga", [.hard, .ultimate], .clouds,
             term: wAll("Virga"),
             clue: wLoc("Rain evaporating before hitting ground", "Opad parujący zanim dotknie ziemi", "Regen, der vor dem Boden verdunstet", "Lluvia que se evapora al caer", "Pluie évaporée avant le sol", "גשם המתאדה לפני הגעתו לקרקע"),
             detail: wLoc("Appears as wispy dark curtains hanging beneath dry-air clouds.", "Wygląda jak smugi pod chmurami nad suchym terenem.", "Sichtbare Fallstreifen unter Wolken.", "Cortinas oscuras que no llegan al suelo.", "Rideaux sombres s'évaporant en l'air.", "וילונות כהים הנעלמים באוויר היבש."),
             symbol: "cloud.drizzle.fill", color: "CYAN"),
        wnav("isobar", [.hard, .ultimate], .meteorology,
             term: wLoc("Isobar", "Izobara", "Isobare", "Isobara", "Isobare", "איזוברה"),
             clue: wLoc("Map line joining equal air pressure", "Linia jednakowego ciśnienia", "Linie gleichen Luftdrucks", "Línea de igual presión atmosférica", "Ligne d'égale pression", "קו המחבר נקודות לחץ שווה"),
             detail: wLoc("Closely spaced isobars signal strong gusty winds.", "Gęste izobary oznaczają silny wiatr.", "Enge Isobaren deuten auf Starkwind hin.", "Isobaras juntas indican viento fuerte.", "Des isobares serrées annoncent du vent.", "איזוברות צפופות מעידות על רוח חזקה."),
             symbol: "waveform.path", color: "INDIGO"),
        wnav("jet_stream", [.hard, .ultimate], .beaufort,
             term: wLoc("Jet Stream", "Prąd strumieniowy", "Jetstream", "Corriente en chorro", "Courant-jet", "זרם הסילון"),
             clue: wLoc("Fast high-altitude air river", "Szybka rzeka powietrza w górze", "Schnelles Starkwindband in Höhe", "Río de viento rápido en altura", "Fleuve de vent rapide en altitude", "נהר אוויר מהיר בגובה רב"),
             detail: wLoc("Flows near 9–12 km altitude, speeding eastbound flights.", "Płynie na wys. 9–12 km i przyspiesza loty na wschód.", "Beschleunigt Flüge Richtung Osten.", "Acelera vuelos hacia el este.", "Accélère les vols vers l'est.", "מאיץ טיסות הטסות מזרחה."),
             symbol: "airplane", color: "BLUE"),

        // MARK: - Ultimate (16 new; u13..u16 overlap +Godlike)
        wnav("recip_135", [.ultimate], .compass,
             term: wLoc("Opposite of 135°", "Odwrotny do 135°", "Gegenkurs zu 135°", "Opuesto a 135°", "Cap opposé à 135°", "כיוון נגדי ל-135°"),
             clue: wAll("315°"),
             detail: wLoc("Reciprocal of Southeast (135°) is Northwest (315°).", "135° + 180° = 315° (NW).", "135° + 180° = 315° (NW).", "135° + 180° = 315° (NO).", "135° + 180° = 315° (NO).", "135° + 180° = 315° (צפון-מערב)."),
             bearing: 135, turn: 180, cardinals: false, degrees: false),
        wnav("recip_290", [.ultimate], .compass,
             term: wLoc("Opposite of 290°", "Odwrotny do 290°", "Gegenkurs zu 290°", "Opuesto a 290°", "Cap opposé à 290°", "כיוון נגדי ל-290°"),
             clue: wAll("110°"),
             detail: wLoc("Subtract 180° when bearing ≥ 180°: 290 − 180 = 110°.", "Dla ≥ 180° odejmij 180°: 290 − 180 = 110°.", "Ab 180° einfach 180° abziehen.", "Si ≥ 180°, resta 180°: 110°.", "Dès 180°, retirez 180° : 110°.", "מ-180° ומעלה מחסירים 180°: 110°."),
             bearing: 290, turn: -180, cardinals: false, degrees: false),
        wnav("azimuth", [.ultimate], .compass,
             term: wLoc("Azimuth", "Azymut", "Azimut", "Acimut", "Azimut", "אזימוט"),
             clue: wLoc("Clockwise angle measured from North", "Kąt mierzony zgodnie z zegarem od N", "Winkel im Uhrzeigersinn ab Nord", "Ángulo horario medido desde el norte", "Angle horaire depuis le nord", "זווית הנמדדת מצפון עם כיוון השעון"),
             detail: wLoc("Expressed as 000°–359° in surveying and navigation.", "Podawany jako kąt od 000° do 359°.", "Angegeben zwischen 000° und 359°.", "Se expresa entre 000° y 359°.", "Exprimé de 000° à 359°.", "מבוטא בין 000° ל-359°."),
             symbol: "safari.fill", color: "INDIGO"),
        wnav("nautical_knot", [.ultimate], .compass,
             term: wLoc("Knot (kn)", "Węzeł (kn)", "Knoten (kn)", "Nudo (kn)", "Nœud (kn)", "קשר (kn)"),
             clue: wLoc("1 nautical mile per hour (1.852 km/h)", "1 mila morska na godzinę (1,852 km/h)", "1 Seemeile pro Stunde (1,852 km/h)", "1 milla náutica por hora", "1 mille marin par heure", "מייל ימי אחד לשעה (1.852 קמ״ש)"),
             detail: wLoc("Standard speed unit for ships, aircraft, and wind reports.", "Standardowa jednostka prędkości na morzu i w lotnictwie.", "Standardeinheit in Luft- und Seefahrt.", "Unidad estándar náutica y aérea.", "Unité standard marine et aéronautique.", "יחידת מהירות תקנית בים ובאוויר."),
             symbol: "speedometer", color: "BLUE"),
        wnav("true_vs_mag", [.ultimate], .compass,
             term: wLoc("True North", "Północ geograficzna", "Geografisch Nord", "Norte geográfico", "Nord géographique", "צפון אמיתי"),
             clue: wLoc("Direction to Earth's rotational pole", "Kierunek do bieguna obrotu Ziemi", "Richtung zum geografischen Pol", "Hacia el polo de rotación terrestre", "Vers le pôle de rotation terrestre", "כיוון אל קוטב הסיבוב של כדור הארץ"),
             detail: wLoc("Printed map grids align with True North, not compass north.", "Siatka mapy odpowiada północy geograficznej.", "Kartenraster richten sich nach ihr.", "Las cuadrículas de mapas siguen este norte.", "Les cartes suivent le nord géographique.", "רשת המפה מיושרת לצפון האמיתי."),
             symbol: "globe", color: "BLUE"),
        wnav("monsoon", [.ultimate], .beaufort,
             term: wLoc("Monsoon", "Monsun", "Monsun", "Monzón", "Mousson", "מונסון"),
             clue: wLoc("Seasonal reversing wind bringing heavy rain", "Sezonowo zmienny wiatr z ulewami", "Saisonaler Wind mit Starkregen", "Viento estacional con lluvias intensas", "Vent saisonnier à fortes pluies", "רוח עונתית הפוכה עם גשמים עזים"),
             detail: wLoc("Drives wet summers and dry winters across South Asia.", "Wyznacza porę deszczową i suchą w Azji Południowej.", "Prägt Regen- und Trockenzeit in Südasien.", "Marca estaciones húmedas y secas en Asia.", "Rythme saisons humides et sèches en Asie.", "קובע עונות גשומות ויבשות בדרום אסיה."),
             symbol: "cloud.heavyrain.fill", color: "TEAL"),
        wnav("westerlies", [.ultimate], .beaufort,
             term: wLoc("Westerlies", "Wiatry zachodnie", "Westwindzone", "Vientos del oeste", "Vents d'ouest", "רוחות המערב"),
             clue: wLoc("Prevailing mid-latitude west-to-east winds", "Stałe wiatry umiarkowane z zachodu", "Vorherrschende Westwinde (30°–60°)", "Vientos dominantes de latitudes medias", "Vents dominants aux latitudes moyennes", "רוחות מערביות קבועות בקווי רוחב בינוניים"),
             detail: wLoc("Steer most weather systems across Europe and North America.", "Przenoszą układy pogodowe nad Europę i Amerykę Płn.", "Lenken Wettersysteme über Europa.", "Guían sistemas climáticos por Europa.", "Dirigent la météo sur l'Europe.", "מסיעות מערכות מזג אוויר מעל אירופה."),
             symbol: "wind", color: "BLUE"),
        wnav("fujita_scale", [.ultimate], .beaufort,
             term: wLoc("Enhanced Fujita (EF) Scale", "Skala EF (Fujity)", "Fujita-Skala (EF)", "Escala Fujita Mejorada", "Échelle de Fujita (EF)", "סולם פוג'יטה המשופר (EF)"),
             clue: wLoc("Rates tornado intensity (EF0–EF5)", "Klasyfikuje siłę tornad (EF0–EF5)", "Bewertet Tornadostärke (EF0–EF5)", "Clasifica tornados (EF0–EF5)", "Classe les tornades (EF0–EF5)", "מדרג עוצמת טורנדו (EF0–EF5)"),
             detail: wLoc("Based on structural wind damage surveys after a tornado.", "Opiera się na skali zniszczeń po przejściu tornada.", "Basiert auf Schadensanalysen.", "Basada en daños tras el tornado.", "Basée sur les dégâts observés.", "מבוסס על הערכת נזקי הרוח."),
             symbol: "tornado", color: "ORANGE"),
        wnav("stationary_front", [.ultimate], .meteorology, group: .fronts,
             term: wLoc("Stationary Front", "Front stacjonarny", "Stationäre Front", "Frente estacionario", "Front stationnaire", "חזית נייחת"),
             clue: wLoc("Stalled boundary; alternating red & blue", "Nieruchoma granica mas powietrza", "Stillstehende Luftmassengrenze", "Frente inmóvil azul y rojo", "Front immobile bleu et rouge", "גבול אוויר עומד (כחול ואדום)"),
             detail: wLoc("Can linger for days bringing prolonged cloudy wet weather.", "Może przez dni utrzymywać zachmurzenie i opady.", "Sorgt oft tagelang für trübes Wetter.", "Provoca días seguidos de nubosidad y lluvia.", "Peut stagner plusieurs jours avec pluie.", "עלולה להישאר ימים עם גשם ועננות."),
             symbol: "minus.circle.fill", color: "PURPLE"),
        wnav("coriolis_effect", [.ultimate], .meteorology,
             term: wLoc("Coriolis Effect", "Efekt Coriolisa", "Corioliskraft", "Efecto Coriolis", "Force de Coriolis", "כוח קוריוליס"),
             clue: wLoc("Earth's spin deflects global winds", "Obrót Ziemi odchyla wiatry", "Erdrotation lenkt Winde ab", "La rotación terrestre desvía vientos", "La rotation dévie les vents", "סיבוב כדור הארץ מטה רוחות"),
             detail: wLoc("Curves moving air right in the North and left in the South.", "Odchyla w prawo na północy i w lewo na południu.", "Auf der Nordhalbkugel nach rechts abgelenkt.", "Desvía a la derecha en el hemisferio norte.", "Dévie à droite au nord, à gauche au sud.", "מטה ימינה בצפון ושמאלה בדרום."),
             symbol: "arrow.triangle.2.circlepath", color: "INDIGO"),
        wnav("doppler_radar", [.ultimate], .meteorology, group: .instruments,
             term: wLoc("Doppler Radar", "Radar dopplerowski", "Dopplerradar", "Radar Doppler", "Radar Doppler", "מכ״ם דופלר"),
             clue: wLoc("Tracks rain motion & storm rotation", "Śledzi ruch deszczu i rotację burz", "Erkennt Regenbewegung & Rotation", "Rastrea lluvia y rotación de tormentas", "Suit pluie et rotation des orages", "עוקב אחר תנועת גשם וסיבוב סערות"),
             detail: wLoc("Uses frequency shift of reflected radio waves to spot tornadoes.", "Wykorzystuje efekt Dopplera do wykrywania tornad.", "Nutzt Frequenzverschiebungen reflektierter Wellen.", "Detecta tornados mediante cambio de frecuencia.", "Repère les tornades par décalage Doppler.", "מאתר טורנדו בעזרת היסט תדר."),
             symbol: "dot.radiowaves.left.and.right", color: "GREEN"),
        wnav("el_nino", [.ultimate], .meteorology,
             term: wLoc("El Niño", "El Niño", "El Niño", "El Niño", "El Niño", "אל ניניו"),
             clue: wLoc("Warm Pacific shift altering global weather", "Ocieplenie Pacyfiku zmieniające klimat", "Warmphase im Pazifik", "Calentamiento del Pacífico global", "Réchauffement du Pacifique", "התחממות האוקיינוס השקט המשפיעה עולמית"),
             detail: wLoc("Occurs every 2–7 years, shifting rainfall patterns worldwide.", "Występuje co 2–7 lat i przesuwa strefy opadów.", "Alle 2–7 Jahre mit weltweiten Wetterfolgen.", "Ocurre cada 2–7 años alterando lluvias.", "Survient tous les 2 à 7 ans.", "מתרחש כל 2–7 שנים ומשנה דפוסי גשם."),
             symbol: "globe.americas.fill", color: "ORANGE"),
        // Overlap u13..u16 into Godlike
        wnav("mag_declination", [.ultimate, .godlike], .compass,
             term: wLoc("Magnetic Declination", "Deklinacja magnetyczna", "Missweisung (Deklination)", "Declinación magnética", "Déclinaison magnétique", "נטייה מגנטית"),
             clue: wLoc("Angle between True and Magnetic North", "Kąt między północą geogr. a magn.", "Winkel zwischen wahr & magnetisch Nord", "Ángulo entre norte real y magnético", "Angle entre nord vrai et magnétique", "זווית בין צפון אמיתי למגנטי"),
             detail: wLoc("Varies by location and slowly drifts over decades.", "Zależy od miejsca na Ziemi i powoli się zmienia.", "Ändert sich je nach Ort und Jahrzehnt.", "Varía según la zona geográfica.", "Varie selon le lieu et le temps.", "משתנה לפי מיקום וזמן."),
             symbol: "safari.fill", color: "RED"),
        wnav("saffir_simpson", [.ultimate, .godlike], .beaufort,
             term: wLoc("Saffir–Simpson Scale", "Skala Saffira–Simpsona", "Saffir-Simpson-Skala", "Escala Saffir-Simpson", "Échelle de Saffir-Simpson", "סולם ספיר-סימפסון"),
             clue: wLoc("Rates hurricanes Category 1–5", "Klasyfikuje huragany (kat. 1–5)", "Kategorisiert Hurrikane (Kat. 1–5)", "Clasifica huracanes (Cat. 1–5)", "Classe les ouragans (cat. 1–5)", "מדרג הוריקנים (דרגות 1–5)"),
             detail: wLoc("Based strictly on maximum sustained wind speeds.", "Opiera się na maksymalnej stałej prędkości wiatru.", "Nach anhaltender Windgeschwindigkeit.", "Basada en viento sostenido máximo.", "Fondée sur le vent soutenu maximal.", "מבוסס על מהירות הרוח היציבה המרבית."),
             symbol: "hurricane", color: "RED"),
        wnav("occluded_front", [.ultimate, .godlike], .meteorology, group: .fronts,
             term: wLoc("Occluded Front", "Front zokludowany", "Okklusionsfront", "Frente ocluido", "Front occlus", "חזית חסומה (אוקלוזיה)"),
             clue: wLoc("Cold overtakes warm; purple map line", "Chłodny dogania ciepły (fioletowy)", "Kaltfront holt Warmfront ein (lila)", "Frío alcanza al cálido (violeta)", "Froid rattrape le chaud (violet)", "קרה משיגה חמה (קו סגול)"),
             detail: wLoc("Marks the mature, weakening stage of a mid-latitude cyclone.", "Oznacza dojrzałą fazę niżu atmosferycznego.", "Zeigt das Spätstadium eines Tiefs.", "Etapa madura de una borrasca.", "Stade mûr d'une dépression.", "שלב מתקדם של שקע ברומטרי."),
             symbol: "cloud.rain.fill", color: "PURPLE"),
        wnav("radiosonde", [.ultimate, .godlike], .meteorology, group: .instruments,
             term: wLoc("Radiosonde", "Radiosonda", "Radiosonde", "Radiosonda", "Radiosonde", "רדיוסונדה"),
             clue: wLoc("Weather balloon upper-air sensor", "Czujnik w balonie meteorologicznym", "Wetterballon-Messgerät", "Sensor aéreo en globo sonda", "Capteur météo sur ballon-sonde", "חיישן בלון מזג אוויר"),
             detail: wLoc("Transmits temperature, pressure, and wind up to ~30 km.", "Przesyła dane z atmosfery do ok. 30 km wysokości.", "Sendet Messdaten bis etwa 30 km Höhe.", "Envía datos hasta unos 30 km.", "Transmet des mesures jusqu'à 30 km.", "משדר נתונים עד גובה כ-30 ק״מ."),
             symbol: "arrow.up.circle.fill", color: "TEAL"),

        // MARK: - Godlike (16 new + 4 overlap = 20)
        wnav("noctilucent", [.godlike], .clouds, group: .highClouds,
             term: wLoc("Noctilucent Clouds", "Obłoki srebrzyste", "Leuchtende Nachtwolken", "Nubes noctilucentes", "Nuages noctulescents", "עננים מאירי לילה"),
             clue: wLoc("Highest Earth clouds (~82 km mesosphere)", "Najwyższe chmury Ziemi (~82 km)", "Höchste Wolken (~82 km Höhe)", "Las nubes más altas (~82 km)", "Nuages les plus hauts (~82 km)", "העננים הגבוהים בכדור הארץ (~82 ק״מ)"),
             detail: wLoc("Glow electric blue after sunset from sunlit ice crystals.", "Świecą po zmierzchu odbijając słońce w mezosferze.", "Leuchten bläulich nach Sonnenuntergang.", "Brillan en azul tras el atardecer.", "Brillent en bleu après le crépuscule.", "זוהרים בכחול לאחר השקיעה."),
             symbol: "moon.stars.fill", color: "CYAN"),
        wnav("nacreous", [.godlike], .clouds,
             term: wLoc("Nacreous Clouds", "Chmury perłowe", "Perlmuttwolken", "Nubes nacaradas", "Nuages nacrés", "ענני אם-הפנינה"),
             clue: wLoc("Iridescent polar stratospheric clouds", "Tęczowe chmury stratosferyczne", "Schillernde Polarwolken", "Nubes estratosféricas iridiscentes", "Nuages stratosphériques irisés", "עננים סטרטוספריים צבעוניים"),
             detail: wLoc("Form around 15–25 km in extremely cold polar winters.", "Powstają na wys. 15–25 km podczas polarnych mrozów.", "In 15–25 km bei extremer Polarkälte.", "Nacen en inviernos polares extremos.", "Formés par froid polaire extrême.", "נוצרים בחורפים קוטביים קיצוניים."),
             symbol: "sparkles", color: "PINK"),
        wnav("kelvin_helmholtz", [.godlike], .clouds,
             term: wLoc("Kelvin–Helmholtz Cloud", "Chmury Kelvina–Helmholtza", "Kelvin-Helmholtz-Wolke", "Nubes Kelvin-Helmholtz", "Nuages Kelvin-Helmholtz", "ענני קלווין-הלמהולץ"),
             clue: wLoc("Breaking ocean-wave cloud curls", "Chmury przypominające fale oceanu", "Wolken wie brechende Wellen", "Nubes con forma de olas rompiendo", "Nuages en vagues déferlantes", "עננים דמויי גלי ים נשברים"),
             detail: wLoc("Driven by strong wind shear between two air layers.", "Wywołane silnym uskokiem wiatru między warstwami.", "Durch starke Windscherung erzeugt.", "Causadas por fuerte cizalladura del viento.", "Dus au cisaillement du vent.", "נוצרים מגזירת רוח חזקה בין שכבות."),
             symbol: "wind", color: "INDIGO"),
        wnav("asperitas", [.godlike], .clouds,
             term: wAll("Asperitas"),
             clue: wLoc("Chaotic undulating wave-like underside", "Falująca burzliwa podstawa chmur", "Turbulente wellenartige Unterseite", "Base ondulada y turbulenta", "Dessous ondulé et tourmenté", "תחתית ענן גלית וסוערת"),
             detail: wLoc("Newest cloud feature added to the WMO Atlas in 2017.", "Nowy gatunek dodany do atlasu WMO w 2017 r.", "2017 in den WMO-Wolkenatlas aufgenommen.", "Añadida al atlas de la OMM en 2017.", "Ajoutée à l'atlas OMM en 2017.", "נוספה לאטלס העננים העולמי ב-2017."),
             symbol: "cloud.fill", color: "INDIGO"),
        wnav("pyrocumulus", [.godlike], .clouds,
             term: wLoc("Pyrocumulus", "Pyrocumulus (chmura pożarowa)", "Pyrocumulus", "Pirocúmulo", "Pyrocumulus", "פירוקומולוס"),
             clue: wLoc("Cloud formed over intense fires/volcanoes", "Chmura nad pożarem lub wulkanem", "Wolke über Großbrand oder Vulkan", "Nube generada por incendio o volcán", "Nuage issu d'un incendie ou volcan", "ענן הנוצר מעל שריפה או הר געש"),
             detail: wLoc("Intense heat pushes smoky moist air rapidly upward.", "Silne ciepło gwałtownie unosi dym i parę wodną.", "Extreme Hitze treibt Rauch steil empor.", "El calor extremo eleva humo y vapor.", "La chaleur propulse fumée et vapeur.", "חום עז דוחף עשן ולחות כלפי מעלה."),
             symbol: "flame.fill", color: "ORANGE"),
        wnav("pileus", [.godlike], .clouds,
             term: wLoc("Pileus (Cap Cloud)", "Pileus (czapeczka chmurowa)", "Pileus (Kappenwolke)", "Pileus (nube sombrero)", "Pileus (nuage bonnet)", "פילאוס (ענן כיפה)"),
             clue: wLoc("Smooth cap draped over rising cumulus", "Gładka czapeczka nad chmurą", "Glatte Kappe über Quellwolke", "Gorro liso sobre nube ascendente", "Chapeau lisse sur un nuage", "כיפה חלקה מעל ענן מתפתח"),
             detail: wLoc("Short-lived smooth veil created by swift upward growth.", "Krótkotrwała osłona nad szybko rosnącym obłokiem.", "Kurzlebig durch schnellen Aufwind.", "Efímera por fuerte ascenso del aire.", "Éphémère lors d'une forte poussée.", "תופעה קצרת מועד בעת עליית אוויר מהירה."),
             symbol: "cloud.fill", color: "CYAN"),
        wnav("wall_cloud", [.godlike], .clouds,
             term: wLoc("Wall Cloud", "Chmura stropowa", "Mauerwolke (Wall Cloud)", "Nube pared", "Nuage-mur", "ענן קיר"),
             clue: wLoc("Lowered rotating base of supercell", "Obniżona rotująca podstawa superkomórki", "Tiefe rotierende Superzellen-Basis", "Base baja giratoria de supercelda", "Base abaissée d'une supercellule", "בסיס נמוך ומסתובב של סופת-על"),
             detail: wLoc("Primary spotter warning sign for potential tornado formation.", "Główny znak ostrzegawczy możliwego tornada.", "Wichtigstes Warnzeichen für Tornados.", "Señal clave de posible tornado.", "Signe majeur d'un risque de tornade.", "סימן אזהרה מרכזי לאפשרות טורנדו."),
             symbol: "tornado", color: "PURPLE"),
        wnav("psychrometer", [.godlike], .meteorology, group: .instruments,
             term: wLoc("Psychrometer", "Psychrometr", "Psychrometer", "Psicrómetro", "Psychromètre", "פסיכרומטר"),
             clue: wLoc("Wet- & dry-bulb humidity sensor", "Termometr suchy i mokry (wilgotność)", "Nass- & Trockenthermometer", "Sensores seco y húmedo", "Thermomètres sec et humide", "מד לחות עם מדחום יבש ולח"),
             detail: wLoc("Evaporative cooling difference reveals relative humidity.", "Różnica temperatur pozwala obliczyć wilgotność.", "Temperaturdifferenz zeigt Luftfeuchte.", "La diferencia térmica da la humedad.", "L'écart thermique révèle l'humidité.", "הפרש הטמפרטורות מגלה את הלחות."),
             symbol: "thermometer", color: "BLUE"),
        wnav("ceilometer", [.godlike], .meteorology, group: .instruments,
             term: wLoc("Ceilometer", "Ceilometr (chmuromierz)", "Ceilometer", "Ceilómetro", "Célomètre", "מד גובה עננים"),
             clue: wLoc("Laser sensor measuring cloud base height", "Laser mierzący podstawę chmur", "Laser für Wolkenuntergrenze", "Láser que mide altura de nubes", "Laser mesurant la base nuageuse", "חיישן לייזר למדידת בסיס עננים"),
             detail: wLoc("Essential at airports for instrument-flight safety.", "Kluczowy na lotniskach dla bezpieczeństwa lądowań.", "Unverzichtbar an Flughäfen.", "Esencial en aeropuertos.", "Essentiel dans les aéroports.", "חיוני בשדות תעופה לבטיחות טיסה."),
             symbol: "arrow.up.and.down.circle.fill", color: "INDIGO"),
        wnav("sextant", [.godlike], .compass,
             term: wLoc("Sextant", "Sekstant", "Sextant", "Sextante", "Sextant", "סקסטנט"),
             clue: wLoc("Measures star angle above horizon", "Mierzy wysokość gwiazd nad horyzontem", "Misst Sternwinkel über dem Horizont", "Mide altura de astros sobre el horizonte", "Mesure l'angle des astres à l'horizon", "מודד זווית כוכבים מעל האופק"),
             detail: wLoc("Allowed sailors to determine latitude on open ocean.", "Pozwalał żeglarzom wyznaczać szerokość geograficzną.", "Zur Breitengradbestimmung auf See.", "Calculaba la latitud en alta mar.", "Permettait de calculer la latitude.", "אפשר לימאים לחשב קו רוחב בים."),
             symbol: "sparkles", color: "ORANGE"),
        wnav("windward_leeward", [.godlike], .compass,
             term: wLoc("Windward vs. Leeward", "Nawietrzna i zawietrzna", "Luv und Lee", "Barlovento y sotavento", "Au vent et sous le vent", "צד הרוח וצד המוגן"),
             clue: wLoc("Facing the wind vs. sheltered side", "Od strony wiatru vs. osłonięta", "Windzugewandte vs. geschützte Seite", "Lado al viento vs. protegido", "Face au vent vs. abrité", "הצד הפונה לרוח מול הצד המוגן"),
             detail: wLoc("Windward mountain slopes get rain; leeward stay dry.", "Stok nawietrzny ma opady; zawietrzny jest suchy.", "Luv erhält Regen, Lee liegt trocken.", "Barlovento recibe lluvia; sotavento seco.", "Le versant au vent est humide, l'autre sec.", "מדרון צד הרוח גשום והנגדי יבש."),
             symbol: "arrow.left.arrow.right", color: "TEAL"),
        wnav("recip_025", [.godlike], .compass,
             term: wLoc("Opposite of 025°", "Odwrotny do 025°", "Gegenkurs zu 025°", "Opuesto a 025°", "Cap opposé à 025°", "כיוון נגדי ל-025°"),
             clue: wAll("205°"),
             detail: wLoc("025° + 180° = 205° (just past SSW).", "025° + 180° = 205° (SSW).", "025° + 180° = 205° (SSW).", "025° + 180° = 205° (SSO).", "025° + 180° = 205° (SSO).", "025° + 180° = 205°."),
             bearing: 25, turn: 180, cardinals: false, degrees: false),
        wnav("troposphere", [.godlike], .meteorology,
             term: wLoc("Troposphere", "Troposfera", "Troposphäre", "Troposfera", "Troposphère", "טרופוספירה"),
             clue: wLoc("Lowest layer where all weather happens", "Najniższa warstwa z pogodą", "Unterste Wetterschicht", "Capa baja donde ocurre el clima", "Couche basse de toute la météo", "השכבה הנמוכה שבה מתרחש מזג האוויר"),
             detail: wLoc("Reaches ~8 km at poles and ~18 km over the equator.", "Sięga ok. 8 km na biegunach i 18 km na równiku.", "Etwa 8 km (Pole) bis 18 km (Äquator).", "8 km en polos hasta 18 km en ecuador.", "De 8 km aux pôles à 18 km à l'équateur.", "מגיעה ל-8 ק״מ בקטבים ו-18 ק״מ בקו המשווה."),
             symbol: "cloud.sun.fill", color: "BLUE"),
        wnav("foehn_wind", [.godlike], .meteorology,
             term: wLoc("Foehn / Chinook Wind", "Fen / wiatr Chinook", "Föhn / Chinook", "Viento Föhn / Chinook", "Foehn / Chinook", "רוח פהן / צ'ינוק"),
             clue: wLoc("Warm dry downslope mountain wind", "Ciepły suchy wiatr spływający z gór", "Warmer trockener Fallwind", "Viento cálido y seco de montaña", "Vent chaud et sec descendant", "רוח חמה ויבשה היורדת מהרים"),
             detail: wLoc("Heats rapidly by compression as air descends slopes.", "Ogrzewa się podczas sprężania przy opadaniu.", "Erwärmt sich beim Abstieg durch Druck.", "Se calienta al bajar por la ladera.", "Se réchauffe par compression en descendant.", "מתחממת מדחיסה בעת ירידתה במדרון."),
             symbol: "thermometer.sun.fill", color: "ORANGE"),
        wnav("wind_chill", [.godlike], .meteorology,
             term: wLoc("Wind Chill", "Temperatura odczuwalna", "Windchill (gefühlte Kälte)", "Sensación térmica", "Refroidissement éolien", "אפקט צינת הרוח"),
             clue: wLoc("Faster heat loss from moving air", "Szybsze wychładzanie przez wiatr", "Schnellerer Wärmeverlust bei Wind", "Mayor pérdida de calor por viento", "Perte de chaleur accrue par le vent", "איבוד חום מואץ בגלל הרוח"),
             detail: wLoc("Wind strips away the thin insulating layer near skin.", "Wiatr zrywa cienką warstwę ciepłego powietrza przy skórze.", "Entfernt die warme Luftschicht auf der Haut.", "El aire arrastra el calor corporal.", "Le vent balaie l'air chaud près de la peau.", "הרוח מסלקת את שכבת האוויר החמה שעל העור."),
             symbol: "snowflake", color: "CYAN"),
        wnav("sea_breeze", [.godlike], .meteorology,
             term: wLoc("Sea Breeze", "Bryza morska", "Seewind (Seebrise)", "Brisa marina", "Brise de mer", "בריזת ים"),
             clue: wLoc("Daytime cool wind from sea to land", "Dzienny chłodny wiatr znad morza", "Kühler Tageswind vom Meer an Land", "Viento diurno del mar a tierra", "Vent diurne de la mer vers terre", "רוח יום קרירה מהים ליבשה"),
             detail: wLoc("Sun warms land faster than water, drawing sea air inward.", "Ląd nagrzewa się szybciej i zasysa chłodne powietrze.", "Land erwärmt sich schneller als Wasser.", "La tierra caliente atrae aire marino fresco.", "La terre chaude attire l'air marin.", "היבשה מתחממת מהר ומושכת אוויר קריר מהים."),
             symbol: "sun.max.fill", color: "TEAL")
    ]

    // MARK: - 65. Weather & Compass Navigation Generator

    func generateWeatherCompass(level: GameLevel, maxTime: Double) -> Question {
        let pool = weatherNavPool(for: level)
        let item = pool.randomElement() ?? Self.weatherNavStorage[0]
        return makeWeatherNavQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeWeatherNavQuestion(from item: WeatherNavItem, level: GameLevel, maxTime: Double) -> Question {
        // 1. Compass turn or reciprocal item -> visual compass + target bearing
        if item.compassTurn != nil || item.key.hasPrefix("wnav_recip_") {
            return makeCompassTurnQuestion(for: item, maxTime: maxTime)
        }

        // 2. Direct compass bearing item -> live CompassRoseView
        if item.compassBearing != nil {
            if Bool.random() {
                return makeCompassDirectionQuestion(for: item, maxTime: maxTime)
            } else {
                return makeCompassDegreeQuestion(for: item, maxTime: maxTime)
            }
        }

        // 3. Multi-select on Medium+ when item belongs to a group
        if level >= .medium, let group = item.group, Int.random(in: 0..<100) < 28 {
            return makeWeatherNavMultiSelectQuestion(for: item, group: group, maxTime: maxTime)
        }

        // 4. Clue <-> Term (same-topic distractors)
        if Bool.random() {
            return makeWeatherNavIdentifyQuestion(for: item, maxTime: maxTime)
        } else {
            return makeWeatherNavMeaningQuestion(for: item, maxTime: maxTime)
        }
    }

    private func makeCompassDirectionQuestion(for item: WeatherNavItem, maxTime: Double) -> Question {
        let correct = localizedWeatherNavTerm(for: item)
        let distractors = Self.weatherNavStorage
            .filter { $0.key != item.key && $0.compassBearing != nil && $0.compassTurn == nil }
            .shuffled()
            .map { localizedWeatherNavTerm(for: $0) }
        let options = makeStringOptions(correct: correct, distractors: distractors)
        let correctIdx = options.firstIndex(of: correct) ?? 0

        let prompt = CompassPrompt(
            bearingDegrees: item.compassBearing ?? 0,
            showCardinalLabels: item.compassShowCardinals,
            showDegreeLabels: false,
            turnDegrees: nil,
            caption: nil
        )
        return Question(
            itemKey: item.key,
            text: localizedWeatherNavClue(for: item),
            subtext: NSLocalizedString("prompt_wnav_compass", comment: "Which compass direction is shown?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            compassPrompt: prompt
        )
    }

    private func makeCompassDegreeQuestion(for item: WeatherNavItem, maxTime: Double) -> Question {
        let correct = localizedWeatherNavClue(for: item)
        let distractors = Self.weatherNavStorage
            .filter { $0.key != item.key && $0.compassBearing != nil && $0.compassTurn == nil }
            .shuffled()
            .map { localizedWeatherNavClue(for: $0) }
        let options = makeStringOptions(correct: correct, distractors: distractors)
        let correctIdx = options.firstIndex(of: correct) ?? 0

        let prompt = CompassPrompt(
            bearingDegrees: item.compassBearing ?? 0,
            showCardinalLabels: item.compassShowCardinals,
            showDegreeLabels: false,
            turnDegrees: nil,
            caption: localizedWeatherNavTerm(for: item)
        )
        return Question(
            itemKey: item.key,
            text: localizedWeatherNavTerm(for: item),
            subtext: NSLocalizedString("prompt_wnav_bearing", comment: "What is the compass bearing?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            compassPrompt: prompt
        )
    }

    private func makeCompassTurnQuestion(for item: WeatherNavItem, maxTime: Double) -> Question {
        let correct = localizedWeatherNavClue(for: item)
        let isRecip = item.key.hasPrefix("wnav_recip_")
        let fallbackHeadings = isRecip
            ? ["020°", "060°", "110°", "135°", "205°", "240°", "290°", "315°"]
            : Self.weatherNavStorage
                .filter { $0.key != item.key && $0.compassBearing != nil && $0.compassTurn == nil && !$0.key.hasPrefix("wnav_recip_") }
                .shuffled()
                .map { localizedWeatherNavClue(for: $0) }
        let turnDistractors = Self.weatherNavStorage
            .filter { $0.key != item.key && ($0.compassTurn != nil || $0.key.hasPrefix("wnav_recip_")) }
            .shuffled()
            .map { localizedWeatherNavClue(for: $0) }
        let options = makeStringOptions(correct: correct, distractors: (isRecip ? fallbackHeadings + turnDistractors : turnDistractors + fallbackHeadings))
        let correctIdx = options.firstIndex(of: correct) ?? 0

        let prompt = CompassPrompt(
            bearingDegrees: item.compassBearing ?? 0,
            showCardinalLabels: item.compassShowCardinals,
            showDegreeLabels: item.compassShowDegrees,
            turnDegrees: item.compassTurn,
            caption: localizedWeatherNavTerm(for: item)
        )
        return Question(
            itemKey: item.key,
            text: localizedWeatherNavTerm(for: item),
            subtext: NSLocalizedString("prompt_wnav_bearing", comment: "What is the compass bearing?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime * 1.15,
            compassPrompt: prompt
        )
    }

    private func makeWeatherNavIdentifyQuestion(for item: WeatherNavItem, maxTime: Double) -> Question {
        let correct = localizedWeatherNavTerm(for: item)
        let sameTopic = Self.weatherNavStorage
            .filter { $0.key != item.key && $0.topic == item.topic && $0.compassBearing == nil }
            .shuffled()
            .map { localizedWeatherNavTerm(for: $0) }
        let fallback = Self.weatherNavStorage
            .filter { $0.key != item.key && $0.compassBearing == nil }
            .shuffled()
            .map { localizedWeatherNavTerm(for: $0) }
        let options = makeStringOptions(correct: correct, distractors: sameTopic + fallback)
        let correctIdx = options.firstIndex(of: correct) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedWeatherNavClue(for: item),
            subtext: NSLocalizedString("prompt_wnav_identify", comment: "Which weather or navigation term matches?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            promptSymbolName: item.symbolName,
            promptSymbolColorName: item.symbolColorName,
            promptImageCaption: item.symbolName != nil ? localizedWeatherNavClue(for: item) : nil
        )
    }

    private func makeWeatherNavMeaningQuestion(for item: WeatherNavItem, maxTime: Double) -> Question {
        let correct = localizedWeatherNavClue(for: item)
        let sameTopic = Self.weatherNavStorage
            .filter { $0.key != item.key && $0.topic == item.topic && $0.compassBearing == nil }
            .shuffled()
            .map { localizedWeatherNavClue(for: $0) }
        let fallback = Self.weatherNavStorage
            .filter { $0.key != item.key && $0.compassBearing == nil }
            .shuffled()
            .map { localizedWeatherNavClue(for: $0) }
        let options = makeStringOptions(correct: correct, distractors: sameTopic + fallback)
        let correctIdx = options.firstIndex(of: correct) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedWeatherNavTerm(for: item),
            subtext: NSLocalizedString("prompt_wnav_meaning", comment: "What best describes this?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeWeatherNavMultiSelectQuestion(
        for item: WeatherNavItem,
        group: WeatherNavGroup,
        maxTime: Double
    ) -> Question {
        let matchingPool = Self.weatherNavStorage
            .filter { $0.key != item.key && $0.group == group }
            .shuffled()
        let nonMatchingPool = Self.weatherNavStorage
            .filter { $0.key != item.key && $0.group != group && $0.compassTurn == nil && !$0.key.hasPrefix("wnav_recip_") }
            .shuffled()

        let maxPossibleCorrect = min(4, 1 + matchingPool.count)
        let desiredCorrect = Array(1...max(1, maxPossibleCorrect)).randomElement() ?? 1

        var chosenCorrect: [WeatherNavItem] = [item]
        var usedKeys = Set<String>([item.key])
        var usedLoc = Set<String>([localizedWeatherNavTerm(for: item).lowercased()])

        for cand in matchingPool {
            if chosenCorrect.count >= desiredCorrect { break }
            let loc = localizedWeatherNavTerm(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenCorrect.append(cand)
            }
        }

        let neededDistractors = 4 - chosenCorrect.count
        var chosenDistractors: [WeatherNavItem] = []
        for cand in nonMatchingPool {
            if chosenDistractors.count >= neededDistractors { break }
            let loc = localizedWeatherNavTerm(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenDistractors.append(cand)
            }
        }

        var combined: [(WeatherNavItem, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { localizedWeatherNavTerm(for: $0.0) }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: item.key,
            text: localizedWeatherNavGroup(for: group),
            subtext: NSLocalizedString("prompt_wnav_select_group", comment: "Select all matching items"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
