import Foundation

// MARK: - Geography: World Landmarks & Wonders (60)

enum LandmarkRegion: String, CaseIterable {
    case europe
    case asia
    case africa
    case northAmerica
    case southAmerica
    case oceania

    var names: [String: String] {
        switch self {
        case .europe: return ["en": "Europe", "pl": "Europa", "de": "Europa", "es": "Europa", "fr": "Europe", "he": "אירופה"]
        case .asia: return ["en": "Asia", "pl": "Azja", "de": "Asien", "es": "Asia", "fr": "Asie", "he": "אסיה"]
        case .africa: return ["en": "Africa", "pl": "Afryka", "de": "Afrika", "es": "África", "fr": "Afrique", "he": "אפריקה"]
        case .northAmerica: return ["en": "North America", "pl": "Ameryka Północna", "de": "Nordamerika", "es": "América del Norte", "fr": "Amérique du Nord", "he": "אמריקה הצפונית"]
        case .southAmerica: return ["en": "South America", "pl": "Ameryka Południowa", "de": "Südamerika", "es": "América del Sur", "fr": "Amérique du Sud", "he": "אמריקה הדרומית"]
        case .oceania: return ["en": "Oceania", "pl": "Oceania", "de": "Ozeanien", "es": "Oceanía", "fr": "Océanie", "he": "אוקיאניה"]
        }
    }
}

enum LandmarkKind: String, CaseIterable {
    case ancientWonder
    case palaceCastle
    case sacredSite
    case modernIcon
    case naturalWonder
    case historicCity

    var names: [String: String] {
        switch self {
        case .ancientWonder: return ["en": "Ancient Monument", "pl": "Starożytny zabytek", "de": "Antikes Bauwerk", "es": "Monumento antiguo", "fr": "Monument antique", "he": "מונומנט עתיק"]
        case .palaceCastle: return ["en": "Palace & Castle", "pl": "Pałac lub zamek", "de": "Palast & Schloss", "es": "Palacio o castillo", "fr": "Palais & château", "he": "ארמון או טירה"]
        case .sacredSite: return ["en": "Sacred Site", "pl": "Miejsce kultu", "de": "Sakralbau", "es": "Lugar sagrado", "fr": "Lieu sacré", "he": "אתר קדוש"]
        case .modernIcon: return ["en": "Modern Icon", "pl": "Współczesna ikona", "de": "Modernes Wahrzeichen", "es": "Icono moderno", "fr": "Icône moderne", "he": "אייקון מודרני"]
        case .naturalWonder: return ["en": "Natural Wonder", "pl": "Cud natury", "de": "Naturwunder", "es": "Maravilla natural", "fr": "Merveille naturelle", "he": "פלא טבע"]
        case .historicCity: return ["en": "Historic City & Ruins", "pl": "Historyczne miasto i ruiny", "de": "Historische Stadt & Ruinen", "es": "Ciudad histórica y ruinas", "fr": "Cité historique & ruines", "he": "עיר היסטורית ועתיקות"]
        }
    }
}

enum LandmarkChallenge: Equatable {
    case byRegion(LandmarkRegion)
    case byKind(LandmarkKind)
    case newSevenWonders

    static let newSevenWondersTitles: [String: String] = [
        "en": "New 7 Wonders of the World",
        "pl": "Nowe 7 cudów świata",
        "de": "Neue 7 Weltwunder",
        "es": "Nuevas 7 Maravillas del Mundo",
        "fr": "Nouvelles 7 merveilles du monde",
        "he": "7 פלאי תבל החדשים"
    ]

    var titles: [String: String] {
        switch self {
        case .byRegion(let region): return region.names
        case .byKind(let kind): return kind.names
        case .newSevenWonders: return Self.newSevenWondersTitles
        }
    }

    func matches(_ item: LandmarkItem) -> Bool? {
        switch self {
        case .byRegion(let region):
            if item.regionAmbiguous { return nil }
            return item.region == region
        case .byKind(let kind):
            return item.kind == kind
        case .newSevenWonders:
            return item.isNewSevenWonder
        }
    }
}

struct LandmarkItem {
    let key: String
    let names: [String: String]
    let country: String
    let cityOrArea: [String: String]
    let hasDistinctCity: Bool
    let region: LandmarkRegion
    let regionAmbiguous: Bool
    let kind: LandmarkKind
    let isNewSevenWonder: Bool?
    let fact: [String: String]
    let levels: Set<GameLevel>
}

extension QuestionGenerator {

    var allLandmarkItems: [LandmarkItem] {
        Self.landmarkStorage
    }

    func landmarkByKey(_ key: String) -> LandmarkItem? {
        Self.landmarkStorage.first { $0.key == key }
    }

    func landmarksPool(for level: GameLevel) -> [LandmarkItem] {
        Self.landmarkStorage.filter { $0.levels.contains(level) }
    }

    func localizedLandmarkName(for item: LandmarkItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.names[lang] ?? item.names["en"] ?? item.key
    }

    func localizedLandmarkCity(for item: LandmarkItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.cityOrArea[lang] ?? item.cityOrArea["en"] ?? ""
    }

    func localizedLandmarkRegion(for region: LandmarkRegion) -> String {
        let lang = currentPreferredLanguageCode()
        return region.names[lang] ?? region.names["en"] ?? region.rawValue.capitalized
    }

    func localizedLandmarkKind(for kind: LandmarkKind) -> String {
        let lang = currentPreferredLanguageCode()
        return kind.names[lang] ?? kind.names["en"] ?? kind.rawValue.capitalized
    }

    func localizedLandmarkFact(for item: LandmarkItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.fact[lang] ?? item.fact["en"] ?? ""
    }

    func localizedLandmarkChallenge(for challenge: LandmarkChallenge) -> String {
        let lang = currentPreferredLanguageCode()
        return challenge.titles[lang] ?? challenge.titles["en"] ?? ""
    }

    func landmarkChallenge(matchingLocalizedTitle title: String) -> LandmarkChallenge? {
        let all: [LandmarkChallenge] =
            LandmarkRegion.allCases.map { .byRegion($0) } +
            LandmarkKind.allCases.map { .byKind($0) } +
            [.newSevenWonders]
        let lower = title.lowercased()
        return all.first { localizedLandmarkChallenge(for: $0).lowercased() == lower }
    }

    func localizedLandmarkDetails(for item: LandmarkItem) -> [String] {
        let countryFmt = NSLocalizedString("lmark_detail_country", comment: "Country: %@")
        let cityFmt = NSLocalizedString("lmark_detail_city", comment: "Location: %@")
        let factFmt = NSLocalizedString("lmark_detail_fact", comment: "Fact: %@")
        return [
            String(format: countryFmt, localizedCountryName(for: item.country)),
            String(format: cityFmt, localizedLandmarkCity(for: item)),
            String(format: factFmt, localizedLandmarkFact(for: item))
        ]
    }

    private static func lLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func lAll(_ value: String) -> [String: String] {
        ["en": value, "pl": value, "de": value, "es": value, "fr": value, "he": value]
    }

    private static func lmark(
        _ slug: String,
        _ levels: Set<GameLevel>,
        _ country: String,
        _ region: LandmarkRegion,
        _ kind: LandmarkKind,
        distinctCity: Bool,
        regionAmbiguous: Bool = false,
        newSeven: Bool? = false,
        names: [String: String],
        city: [String: String],
        fact: [String: String]
    ) -> LandmarkItem {
        LandmarkItem(
            key: "lmark_\(slug)",
            names: names,
            country: country,
            cityOrArea: city,
            hasDistinctCity: distinctCity,
            region: region,
            regionAmbiguous: regionAmbiguous,
            kind: kind,
            isNewSevenWonder: newSeven,
            fact: fact,
            levels: levels
        )
    }

    static let landmarkStorage: [LandmarkItem] = [
        // MARK: - Beginner (20 new; b17..b20 overlap +Easy)
        lmark("eiffel_tower", [.beginner], "France", .europe, .modernIcon, distinctCity: true,
              names: lLoc("Eiffel Tower", "Wieża Eiffla", "Eiffelturm", "Torre Eiffel", "Tour Eiffel", "מגדל אייפל"),
              city: lLoc("Paris", "Paryż", "Paris", "París", "Paris", "פריז"),
              fact: lLoc("Built in 1889 as the centerpiece of the Paris World's Fair.", "Zbudowana w 1889 r. na Wystawę Światową w Paryżu.", "1889 als Hauptattraktion der Pariser Weltausstellung erbaut.", "Construida en 1889 para la Exposición Universal de París.", "Construite en 1889 pour l'Exposition universelle de Paris.", "נבנה בשנת 1889 עבור התערוכה העולמית בפריז.")),
        lmark("statue_liberty", [.beginner], "United States", .northAmerica, .modernIcon, distinctCity: true,
              names: lLoc("Statue of Liberty", "Statua Wolności", "Freiheitsstatue", "Estatua de la Libertad", "Statue de la Liberté", "פסל החירות"),
              city: lLoc("New York", "Nowy Jork", "New York", "Nueva York", "New York", "ניו יורק"),
              fact: lLoc("A copper gift from France dedicated in 1886 on Liberty Island.", "Miedziany dar Francji odsłonięty w 1886 r. w porcie Nowego Jorku.", "Ein Kupfergeschenk Frankreichs, 1886 in New York eingeweiht.", "Regalo de cobre de Francia inaugurado en 1886 en Nueva York.", "Cadeau de la France inauguré en 1886 sur Liberty Island.", "מתנת נחושת מצרפת שנחנכה בשנת 1886 בניו יורק.")),
        lmark("great_pyramid", [.beginner], "Egypt", .africa, .ancientWonder, distinctCity: false, newSeven: nil,
              names: lLoc("Great Pyramid of Giza", "Wielka Piramida w Gizie", "Cheops-Pyramide von Gizeh", "Gran Pirámide de Guiza", "Grande Pyramide de Gizeh", "הפירמידה הגדולה של גיזה"),
              city: lLoc("Giza", "Giza", "Gizeh", "Guiza", "Gizeh", "גיזה"),
              fact: lLoc("The oldest and only surviving Wonder of the Ancient World.", "Najstarszy i jedyny zachowany cud świata starożytnego.", "Das älteste und einzig erhaltene Weltwunder der Antike.", "La más antigua y única maravilla antigua que sobrevive.", "La plus ancienne et seule merveille antique encore debout.", "העתיק והיחיד משבעת פלאי העולם העתיק ששרד.")),
        lmark("colosseum", [.beginner], "Italy", .europe, .ancientWonder, distinctCity: true, newSeven: true,
              names: lLoc("Colosseum", "Koloseum", "Kolosseum", "Coliseo", "Colisée", "הקולוסיאום"),
              city: lLoc("Rome", "Rzym", "Rom", "Roma", "Rome", "רומא"),
              fact: lLoc("Largest ancient amphitheater ever built, holding over 50,000 spectators.", "Największy starożytny amfiteatr, mieszczący ponad 50 tys. widzów.", "Größtes antikes Amphitheater mit Platz für über 50.000 Zuschauer.", "Mayor anfiteatro antiguo, con aforo para más de 50.000 personas.", "Plus grand amphithéâtre antique, accueillant plus de 50 000 spectateurs.", "האמפיתיאטרון העתיק הגדול בעולם, שהכיל מעל 50,000 צופים.")),
        lmark("taj_mahal", [.beginner], "India", .asia, .sacredSite, distinctCity: true, newSeven: true,
              names: lLoc("Taj Mahal", "Tadż Mahal", "Taj Mahal", "Taj Mahal", "Taj Mahal", "טאג' מאהל"),
              city: lAll("Agra"),
              fact: lLoc("White marble mausoleum built by Emperor Shah Jahan for Mumtaz Mahal.", "Białomarmurowe mauzoleum wzniesione przez Szahdżahana dla żony.", "Weißes Marmormausoleum, erbaut von Schah Jahan für seine Frau.", "Mausoleo de mármol blanco erigido por Shah Jahan en memoria de su esposa.", "Mausolée de marbre blanc bâti par Shah Jahan pour son épouse.", "מאוזוליאום משיש לבן שבנה הקיסר שאה ג'האן לזכר אשתו.")),
        lmark("great_wall", [.beginner], "People's Republic of China", .asia, .ancientWonder, distinctCity: false, newSeven: true,
              names: lLoc("Great Wall of China", "Wielki Mur Chiński", "Chinesische Mauer", "Gran Muralla China", "Grande Muraille de Chine", "החומה הגדולה של סין"),
              city: lLoc("Northern China", "Północne Chiny", "Nordchina", "Norte de China", "Nord de la Chine", "צפון סין"),
              fact: lLoc("Series of fortifications spanning over 20,000 km across dynasties.", "System fortyfikacji o łącznej długości ponad 20 000 km.", "Befestigungssystem mit über 20.000 km Gesamtlänge.", "Serie de fortificaciones que superan los 20.000 km de longitud.", "Réseau de fortifications dépassant 20 000 km de long.", "מערכת ביצורים המשתרעת על פני יותר מ-20,000 ק״מ.")),
        lmark("big_ben", [.beginner], "United Kingdom", .europe, .modernIcon, distinctCity: true,
              names: lLoc("Big Ben", "Big Ben", "Big Ben", "Big Ben", "Big Ben", "ביג בן"),
              city: lLoc("London", "Londyn", "London", "Londres", "Londres", "לונדון"),
              fact: lLoc("Nickname of the Great Bell inside Westminster's Elizabeth Tower.", "Przydomek wielkiego dzwonu w wieży Elżbiety przy parlamencie.", "Spitzname der großen Glocke im Elizabeth Tower von Westminster.", "Apodo de la gran campana de la Torre Isabel en Westminster.", "Surnom de la grande cloche de la tour Élisabeth à Westminster.", "כינויו של הפעמון הגדול במגדל אליזבת שבפרלמנט הבריטי.")),
        lmark("sydney_opera", [.beginner], "Australia", .oceania, .modernIcon, distinctCity: false,
              names: lLoc("Sydney Opera House", "Opera w Sydney", "Opernhaus von Sydney", "Ópera de Sídney", "Opéra de Sydney", "בית האופרה של סידני"),
              city: lLoc("Sydney", "Sydney", "Sydney", "Sídney", "Sydney", "סידני"),
              fact: lLoc("Sail-shaped roof shells designed by Danish architect Jørn Utzon.", "Dachy w kształcie żagli zaprojektował Duńczyk Jørn Utzon.", "Segelförmige Dachschalen des dänischen Architekten Jørn Utzon.", "Cubiertas en forma de velas diseñadas por el danés Jørn Utzon.", "Coques en forme de voiles conçues par le Danois Jørn Utzon.", "גגות דמויי מפרשים שתוכננו בידי האדריכל הדני ירן אוטזון.")),
        lmark("christ_redeemer", [.beginner], "Brazil", .southAmerica, .modernIcon, distinctCity: true, newSeven: true,
              names: lLoc("Christ the Redeemer", "Pomnik Chrystusa Odkupiciela", "Cristo Redentor", "Cristo Redentor", "Christ Rédempteur", "פסל ישו הגואל"),
              city: lAll("Rio de Janeiro"),
              fact: lLoc("30-meter Art Deco statue perched atop Mount Corcovado.", "30-metrowy posąg w stylu art déco na szczycie Corcovado.", "30 m hohe Art-déco-Statue auf dem Berg Corcovado.", "Estatua art déco de 30 metros en la cima del monte Corcovado.", "Statue Art déco de 30 m dressée au sommet du Corcovado.", "פסל ארט דקו בגובה 30 מטרים בראש הר קורקובדו.")),
        lmark("machu_picchu", [.beginner], "Peru", .southAmerica, .ancientWonder, distinctCity: true, newSeven: true,
              names: lLoc("Machu Picchu", "Machu Picchu", "Machu Picchu", "Machu Picchu", "Machu Picchu", "מאצ'ו פיצ'ו"),
              city: lLoc("Cusco Region", "Region Cuzco", "Region Cusco", "Región de Cusco", "Région de Cusco", "מחוז קוסקו"),
              fact: lLoc("15th-century Inca citadel resting high in the Andes at 2,430 m.", "XV-wieczna cytadela Inków w Andach na wysokości 2430 m n.p.m.", "Inka-Zitadelle aus dem 15. Jh. auf 2.430 m Höhe in den Anden.", "Ciudadela inca del siglo XV situada a 2.430 m en los Andes.", "Citadelle inca du XVe siècle perchée à 2 430 m dans les Andes.", "מצודת אינקה מהמאה ה-15 בגובה 2,430 מטר בהרי האנדים.")),
        lmark("pisa_tower", [.beginner], "Italy", .europe, .sacredSite, distinctCity: false,
              names: lLoc("Leaning Tower of Pisa", "Krzywa Wieża w Pizie", "Schiefer Turm von Pisa", "Torre inclinada de Pisa", "Tour penchée de Pise", "מגדל פיזה הנטוי"),
              city: lLoc("Pisa", "Piza", "Pisa", "Pisa", "Pise", "פיזה"),
              fact: lLoc("Bell tower that began tilting during construction on soft clay soil.", "Dzwonnica, która zaczęła się przechylać na miękkim gruncie.", "Glockenturm, der sich wegen weichen Lehmbodens neigte.", "Campanario que se inclinó durante su obra sobre suelo blando.", "Campanile incliné dès sa construction sur un sol argileux.", "מגדל פעמונים שהחל לנטות בשל קרקע חרסיתית רכה.")),
        lmark("golden_gate", [.beginner], "United States", .northAmerica, .modernIcon, distinctCity: true,
              names: lLoc("Golden Gate Bridge", "Most Golden Gate", "Golden Gate Bridge", "Puente Golden Gate", "Pont du Golden Gate", "גשר שער הזהב"),
              city: lAll("San Francisco"),
              fact: lLoc("Painted 'International Orange' for high visibility in coastal fog.", "Pomalowany na kolor International Orange dla widoczności we mgle.", "In International Orange gestrichen, damit er im Nebel sichtbar bleibt.", "Pintado de 'naranja internacional' para destacar en la niebla.", "Peint en orange international pour être visible dans le brouillard.", "צבוע בכתום בינלאומי כדי לבלוט בערפל של מפרץ סן פרנסיסקו.")),
        lmark("mount_fuji", [.beginner], "Japan", .asia, .naturalWonder, distinctCity: false,
              names: lLoc("Mount Fuji", "Góra Fudżi", "Berg Fuji", "Monte Fuji", "Mont Fuji", "הר פוג'י"),
              city: lLoc("Honshu", "Honsiu", "Honshū", "Honshu", "Honshū", "הונשו"),
              fact: lLoc("Japan's tallest peak (3,776 m) and a sacred active stratovolcano.", "Najwyższy szczyt Japonii (3776 m) i święty stratowulkan.", "Höchster Berg Japans (3.776 m) und heiliger Schichtvulkan.", "Pico más alto de Japón (3.776 m) y volcán sagrado activo.", "Plus haut sommet du Japon (3 776 m) et volcan sacré.", "ההר הגבוה ביפן (3,776 מ') והר געש פעיל ומקודש.")),
        lmark("stonehenge", [.beginner], "United Kingdom", .europe, .ancientWonder, distinctCity: false,
              names: lLoc("Stonehenge", "Stonehenge", "Stonehenge", "Stonehenge", "Stonehenge", "סטונהנג'"),
              city: lAll("Wiltshire"),
              fact: lLoc("Prehistoric megalithic ring aligned with the summer solstice sunrise.", "Prehistoryczny krąg kamienny ustawiony według przesilenia letniego.", "Prähistorischer Steinkreis, ausgerichtet auf die Sommersonnenwende.", "Círculo megalítico alineado con el solsticio de verano.", "Cercle mégalithique aligné sur le solstice d'été.", "מעגל אבנים פרהיסטורי המיושר עם זריחת היפוך הקיץ.")),
        lmark("acropolis", [.beginner], "Greece", .europe, .ancientWonder, distinctCity: true,
              names: lLoc("Acropolis & Parthenon", "Akropol i Partenon", "Akropolis & Parthenon", "Acrópolis y Partenón", "Acropole et Parthénon", "האקרופוליס והפרתנון"),
              city: lLoc("Athens", "Ateny", "Athen", "Atenas", "Athènes", "אתונה"),
              fact: lLoc("Classical citadel crowned by the 5th-century BCE temple of Athena.", "Klasyczna cytadela zwieńczona świątynią bogini Ateny.", "Antike Stadtfestung mit dem Tempel der Göttin Athene.", "Ciudadela clásica coronada por el templo de Atenea.", "Citadelle classique dominée par le temple d'Athéna.", "מצודה קלאסית שבראשה מקדש לאלה אתנה מהמאה ה-5 לפנה״ס.")),
        lmark("burj_khalifa", [.beginner], "United Arab Emirates", .asia, .modernIcon, distinctCity: true,
              names: lLoc("Burj Khalifa", "Burdż Chalifa", "Burj Khalifa", "Burj Khalifa", "Burj Khalifa", "בורג' ח'ליפה"),
              city: lLoc("Dubai", "Dubaj", "Dubai", "Dubái", "Dubaï", "דובאי"),
              fact: lLoc("World's tallest skyscraper, rising 828 meters into the desert sky.", "Najwyższy budynek świata — mierzy 828 metrów.", "Höchster Wolkenkratzer der Welt mit 828 Metern Höhe.", "El rascacielos más alto del mundo, con 828 metros.", "Plus haut gratte-ciel du monde, culminant à 828 mètres.", "גורד השחקים הגבוה בעולם, בגובה 828 מטרים.")),
        // Overlap b17..b20 into Easy
        lmark("sagrada_familia", [.beginner, .easy], "Spain", .europe, .sacredSite, distinctCity: true,
              names: lLoc("Sagrada Família", "Sagrada Família", "Sagrada Família", "Sagrada Familia", "Sagrada Família", "סגרדה פמיליה"),
              city: lAll("Barcelona"),
              fact: lLoc("Antoni Gaudí's monumental basilica under construction since 1882.", "Monumentalna bazylika Gaudíego budowana od 1882 roku.", "Antoni Gaudís berühmte Basilika, im Bau seit 1882.", "Basílica monumental de Antoni Gaudí en obras desde 1882.", "Basilique monumentale de Gaudí en construction depuis 1882.", "הבזיליקה המונומנטלית של גאודי שבנייתה החלה בשנת 1882.")),
        lmark("brandenburg_gate", [.beginner, .easy], "Germany", .europe, .modernIcon, distinctCity: true,
              names: lLoc("Brandenburg Gate", "Brama Brandenburska", "Brandenburger Tor", "Puerta de Brandeburgo", "Porte de Brandebourg", "שער ברנדנבורג"),
              city: lAll("Berlin"),
              fact: lLoc("18th-century neoclassical arch that became a symbol of German unity.", "XVIII-wieczna brama będąca symbolem zjednoczenia Niemiec.", "Klassizistisches Tor als Symbol der deutschen Einheit.", "Arco neoclásico del siglo XVIII, símbolo de unidad alemana.", "Monument néoclassique devenu symbole de l'unité allemande.", "שער נאו-קלאסי מהמאה ה-18 שהפך לסמל אחדות גרמניה.")),
        lmark("kremlin", [.beginner, .easy], "Russia", .europe, .palaceCastle, distinctCity: true,
              names: lLoc("Kremlin & Red Square", "Kreml i Plac Czerwony", "Kreml & Roter Platz", "Kremlin y Plaza Roja", "Kremlin et place Rouge", "הקרמלין והכיכר האדומה"),
              city: lLoc("Moscow", "Moskwa", "Moskau", "Moscú", "Moscou", "מוסקבה"),
              fact: lLoc("Fortified historic core of Moscow ringed by 20 medieval brick towers.", "Historyczna warownia Moskwy otoczona 20 wieżami.", "Befestigtes Zentrum Moskaus mit 20 historischen Türmen.", "Corazón fortificado de Moscú rodeado por 20 torres.", "Cœur fortifié de Moscou entouré de 20 tours historiques.", "הליבה המבוצרת ההיסטורית של מוסקבה המוקפת ב-20 מגדלים.")),
        lmark("grand_canyon", [.beginner, .easy], "United States", .northAmerica, .naturalWonder, distinctCity: true,
              names: lLoc("Grand Canyon", "Wielki Kanion", "Grand Canyon", "Gran Cañón", "Grand Canyon", "הגרנד קניון"),
              city: lAll("Arizona"),
              fact: lLoc("446-km gorge carved over millions of years by the Colorado River.", "Wąwóz o długości 446 km wyrzeźbiony przez rzekę Kolorado.", "446 km lange Schlucht, geformt vom Colorado River.", "Garganta de 446 km esculpida por el río Colorado.", "Gorge de 446 km creusée par le fleuve Colorado.", "קניון באורך 446 ק״מ שחצוב בידי נהר הקולורדו.")),

        // MARK: - Easy (16 new; e13..e16 overlap +Medium)
        lmark("angkor_wat", [.easy], "Cambodia", .asia, .sacredSite, distinctCity: true,
              names: lLoc("Angkor Wat", "Angkor Wat", "Angkor Wat", "Angkor Wat", "Angkor Wat", "אנגקור ואט"),
              city: lAll("Siem Reap"),
              fact: lLoc("Largest religious monument on Earth, built by the Khmer Empire.", "Największy kompleks sakralny świata, dzieło Imperium Khmerów.", "Größtes religiöses Bauwerk der Welt der Khmer-Dynastie.", "Mayor monumento religioso del planeta, obra del Imperio jemer.", "Plus grand monument religieux du monde, bâti par les Khmers.", "המתחם הדתי הגדול בעולם, שנבנה בידי האימפריה החמרית.")),
        lmark("hagia_sophia", [.easy], "Turkey", .europe, .sacredSite, distinctCity: true, regionAmbiguous: true,
              names: lLoc("Hagia Sophia", "Hagia Sophia", "Hagia Sophia", "Santa Sofía", "Sainte-Sophie", "האגיה סופיה"),
              city: lLoc("Istanbul", "Stambuł", "Istanbul", "Estambul", "Istanbul", "איסטנבול"),
              fact: lLoc("Byzantine cathedral finished in 537 CE with a soaring central dome.", "Bizantyjska świątynia z 537 r. słynąca z potężnej kopuły.", "Byzantinisches Bauwerk von 537 n. Chr. mit riesiger Kuppel.", "Templo bizantino de 537 d. C. famoso por su gran cúpula.", "Édifice byzantin achevé en 537 célèbre pour sa grande coupole.", "מבנה ביזנטי משנת 537 הידוע בכיפה המרכזית העצומה שלו.")),
        lmark("neuschwanstein", [.easy], "Germany", .europe, .palaceCastle, distinctCity: true,
              names: lLoc("Neuschwanstein Castle", "Zamek Neuschwanstein", "Schloss Neuschwanstein", "Castillo de Neuschwanstein", "Château de Neuschwanstein", "טירת נוישוונשטיין"),
              city: lLoc("Bavaria", "Bawaria", "Bayern", "Baviera", "Bavière", "בוואריה"),
              fact: lLoc("19th-century hilltop palace that inspired Disney's Sleeping Beauty Castle.", "XIX-wieczny zamek Ludwika II, który zainspirował zamek Disneya.", "Märchenschloss des 19. Jh., Vorbild für Disneys Dornröschenschloss.", "Palacio del siglo XIX que inspiró el castillo de Disney.", "Château du XIXe siècle ayant inspiré celui de Disney.", "ארמון מהמאה ה-19 שהיווה השראה לטירת היפהפייה הנרדמת של דיסני.")),
        lmark("niagara_falls", [.easy], "Canada", .northAmerica, .naturalWonder, distinctCity: true,
              names: lLoc("Niagara Falls", "Wodospad Niagara", "Niagarafälle", "Cataratas del Niágara", "Chutes du Niagara", "מפלי הניאגרה"),
              city: lAll("Ontario"),
              fact: lLoc("Massive trio of waterfalls straddling the Canada–US border.", "Potężny kompleks trzech wodospadów na granicy Kanady i USA.", "Dreiteiliges Wasserfallsystem an der Grenze Kanada–USA.", "Tres grandes cataratas en la frontera entre Canadá y EE. UU.", "Ensemble de trois chutes à la frontière Canada–États-Unis.", "שלושה מפלי ענק על הגבול שבין קנדה לארצות הברית.")),
        lmark("great_barrier_reef", [.easy], "Australia", .oceania, .naturalWonder, distinctCity: true,
              names: lLoc("Great Barrier Reef", "Wielka Rafa Koralowa", "Great Barrier Reef", "Gran Barrera de Coral", "Grande Barrière de corail", "שונית המחסום הגדולה"),
              city: lAll("Queensland"),
              fact: lLoc("World's largest coral reef system, visible even from outer space.", "Największa rafa koralowa świata, widoczna nawet z kosmosu.", "Größtes Korallenriffsystem der Erde, aus dem All sichtbar.", "El mayor sistema de arrecifes de coral, visible desde el espacio.", "Plus grand récif corallien du monde, visible de l'espace.", "מערכת שוניות האלמוגים הגדולה בעולם, הנראית גם מהחלל.")),
        lmark("mount_rushmore", [.easy], "United States", .northAmerica, .modernIcon, distinctCity: true,
              names: lLoc("Mount Rushmore", "Mount Rushmore", "Mount Rushmore", "Monte Rushmore", "Mont Rushmore", "הר ראשמור"),
              city: lLoc("South Dakota", "Dakota Południowa", "South Dakota", "Dakota del Sur", "Dakota du Sud", "דקוטה הדרומית"),
              fact: lLoc("Granite sculpture depicting four U.S. presidents in the Black Hills.", "Rzeźba czterech prezydentów USA wykuta w granicie.", "Granitrelief mit den Köpfen von vier US-Präsidenten.", "Escultura en granito con cuatro presidentes estadounidenses.", "Sculpture en granit de quatre présidents américains.", "פסל גרניט של ארבעה נשיאי ארצות הברית בהרים השחורים.")),
        lmark("louvre", [.easy], "France", .europe, .palaceCastle, distinctCity: true,
              names: lLoc("Louvre Palace", "Luwr", "Louvre", "Palacio del Louvre", "Palais du Louvre", "ארמון הלובר"),
              city: lLoc("Paris", "Paryż", "Paris", "París", "Paris", "פריז"),
              fact: lLoc("Former royal palace turned world's most visited art museum.", "Dawny pałac królewski, dziś najsłynniejsze muzeum sztuki.", "Ehemaliger Königspalast und größtes Kunstmuseum der Welt.", "Antiguo palacio real convertido en el museo más visitado.", "Ancien palais royal devenu le musée d'art le plus visité.", "ארמון מלכותי לשעבר שהפך למוזיאון האמנות המבוקר בעולם.")),
        lmark("st_peters", [.easy], "Vatican City", .europe, .sacredSite, distinctCity: false,
              names: lLoc("St. Peter's Basilica", "Bazylika św. Piotra", "Petersdom", "Basílica de San Pedro", "Basilique Saint-Pierre", "בזיליקת פטרוס הקדוש"),
              city: lLoc("Vatican City", "Watykan", "Vatikanstadt", "Ciudad del Vaticano", "Cité du Vatican", "קריית הוותיקן"),
              fact: lLoc("Renaissance masterpiece featuring a grand dome designed by Michelangelo.", "Renesansowa świątynia z potężną kopułą projektu Michała Anioła.", "Renaissancebau mit gewaltiger Kuppel nach Michelangelos Entwurf.", "Obra maestra del Renacimiento con cúpula de Miguel Ángel.", "Chef-d'œuvre de la Renaissance coiffé du dôme de Michel-Ange.", "יצירת מופת מהרנסאנס עם כיפה שעוצבה בידי מיכלאנג'לו.")),
        lmark("alhambra", [.easy], "Spain", .europe, .palaceCastle, distinctCity: true,
              names: lLoc("Alhambra", "Alhambra", "Alhambra", "La Alhambra", "Alhambra", "אלהמברה"),
              city: lLoc("Granada", "Grenada", "Granada", "Granada", "Grenade", "גרנדה"),
              fact: lLoc("Moorish fortress-palace famous for intricate Islamic stucco and courtyards.", "Mauretańska twierdza i pałac słynąca z dziedzińców i arabesek.", "Maurischer Festungspalast mit kunstvollen Stuckarbeiten.", "Palacio-fortaleza nazarí célebre por sus patios y yeserías.", "Forteresse-palais mauresque célèbre pour ses patios ornés.", "ארמון ומבצר מורי הידוע בחצרותיו ובעיטורי הסטוקו העדינים.")),
        lmark("charles_bridge", [.easy], "Czech Republic", .europe, .historicCity, distinctCity: true,
              names: lLoc("Charles Bridge", "Most Karola", "Karlsbrücke", "Puente de Carlos", "Pont Charles", "גשר קארל"),
              city: lLoc("Prague", "Praga", "Prag", "Praga", "Prague", "פראג"),
              fact: lLoc("14th-century stone bridge across the Vltava lined with 30 Baroque statues.", "XIV-wieczny most na Wełtawie zdobiony 30 barokowymi posągami.", "Steinbrücke aus dem 14. Jh. über die Moldau mit 30 Statuen.", "Puente de piedra del siglo XIV con 30 estatuas barrocas.", "Pont de pierre du XIVe siècle orné de 30 statues baroques.", "גשר אבן מהמאה ה-14 מעל הוולטאבה המעוטר ב-30 פסלי בארוק.")),
        lmark("wawel", [.easy], "Poland", .europe, .palaceCastle, distinctCity: true,
              names: lLoc("Wawel Castle", "Zamek Królewski na Wawelu", "Wawel-Schloss", "Castillo de Wawel", "Château du Wawel", "טירת ואוול"),
              city: lLoc("Kraków", "Kraków", "Krakau", "Cracovia", "Cracovie", "קרקוב"),
              fact: lLoc("Historic seat of Polish kings overlooking the Vistula River.", "Historyczna siedziba polskich królów nad Wisłą.", "Historischer Sitz polnischer Könige hoch über der Weichsel.", "Sede histórica de los reyes polacos sobre el río Vístula.", "Résidence historique des rois de Pologne dominant la Vistule.", "מושבם ההיסטורי של מלכי פולין המשקיף על נהר הוויסלה.")),
        lmark("victoria_falls", [.easy], "Zimbabwe", .africa, .naturalWonder, distinctCity: false,
              names: lLoc("Victoria Falls", "Wodospady Wiktorii", "Victoriafälle", "Cataratas Victoria", "Chutes Victoria", "מפלי ויקטוריה"),
              city: lLoc("Zambezi River", "Rzeka Zambezi", "Sambesi-Fluss", "Río Zambeze", "Fleuve Zambèze", "נהר הזמבזי"),
              fact: lLoc("Known locally as Mosi-oa-Tunya, 'The Smoke That Thunders'.", "W języku lokalnym zwane Mosi-oa-Tunya — 'Grzmiący Dym'.", "Lokal Mosi-oa-Tunya genannt: „Der Rauch, der donnert“.", "Llamadas localmente Mosi-oa-Tunya: 'El humo que truena'.", "Surnommées localement Mosi-oa-Tunya, « la fumée qui gronde ».", "מכונים במקור מוסי-אואה-טוניה — 'העשן הרועם'.")),
        // Overlap e13..e16 into Medium
        lmark("chichen_itza", [.easy, .medium], "Mexico", .northAmerica, .ancientWonder, distinctCity: true, newSeven: true,
              names: lLoc("Chichen Itza", "Chichén Itzá", "Chichén Itzá", "Chichén Itzá", "Chichén Itzá", "צ'יצ'ן איצה"),
              city: lLoc("Yucatán", "Jukatan", "Yucatán", "Yucatán", "Yucatán", "יוקטן"),
              fact: lLoc("Maya city whose El Castillo pyramid casts a serpent shadow at equinoxes.", "Miasto Majów, którego piramida tworzy cień węża w równonoc.", "Maya-Stadt, deren Pyramide zur Tagundnachtgleiche eine Schlange zeigt.", "Ciudad maya cuya pirámide proyecta una serpiente en equinoccio.", "Cité maya où une ombre de serpent glisse lors des équinoxes.", "עיר מאיה שפירמידתה מטילה צל של נחש בימי השוויון.")),
        lmark("petra", [.easy, .medium], "Jordan", .asia, .ancientWonder, distinctCity: false, newSeven: true,
              names: lLoc("Petra", "Petra", "Petra", "Petra", "Pétra", "פטרה"),
              city: lAll("Ma'an"),
              fact: lLoc("Rose-red Nabataean capital carved straight into desert sandstone cliffs.", "Skalne miasto Nabatejczyków wykute w różowym piaskowcu.", "Felsenstadt der Nabatäer, in roten Sandstein gehauen.", "Capital nabatea excavada directamente en acantilados rosados.", "Cité nabatéenne taillée dans des falaises de grès rose.", "בירת הנבטים שנחצבה ישירות במצוקי אבן החול הוורודה.")),
        lmark("forbidden_city", [.easy, .medium], "People's Republic of China", .asia, .palaceCastle, distinctCity: true,
              names: lLoc("Forbidden City", "Zakazane Miasto", "Verbotene Stadt", "Ciudad Prohibida", "Cité interdite", "העיר האסורה"),
              city: lLoc("Beijing", "Pekin", "Peking", "Pekín", "Pékin", "בייג'ינג"),
              fact: lLoc("Vast Ming and Qing imperial palace complex containing nearly 980 buildings.", "Ogromny kompleks cesarski dynastii Ming i Qing (ok. 980 budynków).", "Riesiger Kaiserpalast der Ming- und Qing-Dynastie mit rund 980 Bauten.", "Complejo imperial Ming y Qing con casi 980 edificios.", "Immense palais impérial Ming et Qing comptant près de 980 bâtiments.", "מתחם ארמונות קיסרי עצום של שושלות מינג וצ'ינג עם כ-980 מבנים.")),
        lmark("versailles", [.easy, .medium], "France", .europe, .palaceCastle, distinctCity: false,
              names: lLoc("Palace of Versailles", "Pałac w Wersalu", "Schloss Versailles", "Palacio de Versalles", "Château de Versailles", "ארמון ורסאי"),
              city: lLoc("Versailles", "Wersal", "Versailles", "Versalles", "Versailles", "ורסאי"),
              fact: lLoc("Opulent Baroque residence of Louis XIV famed for its Hall of Mirrors.", "Barokowa rezydencja Ludwika XIV słynąca z Sali Lustrzanej.", "Prachtresidenz Ludwigs XIV., berühmt für den Spiegelsaal.", "Residencia barroca de Luis XIV célebre por la Galería de los Espejos.", "Résidence baroque de Louis XIV célèbre pour sa galerie des Glaces.", "מעון בארוק מפואר של לואי ה-14 הידוע באולם המראות שלו.")),

        // MARK: - Medium (16 new; m13..m16 overlap +Hard)
        lmark("terracotta_army", [.medium], "People's Republic of China", .asia, .ancientWonder, distinctCity: true,
              names: lLoc("Terracotta Army", "Armia Terakotowa", "Terrakotta-Armee", "Ejército de terracota", "Armée de terre cuite", "צבא הטרקוטה"),
              city: lAll("Xi'an"),
              fact: lLoc("Thousands of life-sized clay soldiers guarding Emperor Qin Shi Huang's tomb.", "Tysiące glinianych żołnierzy strzegących grobowca cesarza Qin.", "Tausende Tonkrieger bewachen das Grab Kaiser Qin Shi Huangs.", "Miles de soldados de arcilla que custodian la tumba imperial.", "Milliers de soldats d'argile gardant la tombe de Qin Shi Huang.", "אלפי חיילי חרס בגודל טבעי השומרים על קבר הקיסר צ'ין.")),
        lmark("moai", [.medium], "Chile", .oceania, .ancientWonder, distinctCity: false, regionAmbiguous: true,
              names: lLoc("Moai of Easter Island", "Moai na Wyspie Wielkanocnej", "Moai auf der Osterinsel", "Moái de Isla de Pascua", "Moaï de l'île de Pâques", "פסלי המואי באי הפסחא"),
              city: lLoc("Easter Island", "Wyspa Wielkanocna", "Osterinsel", "Isla de Pascua", "Île de Pâques", "אי הפסחא"),
              fact: lLoc("Nearly 900 monolithic stone figures carved by the Rapa Nui people.", "Blisko 900 kamiennych posągów wyrzeźbionych przez lud Rapa Nui.", "Fast 900 monolithische Steinfiguren des Rapa-Nui-Volkes.", "Casi 900 estatuas monolíticas talladas por el pueblo rapanui.", "Près de 900 statues monolithiques sculptées par les Rapa Nui.", "כמעט 900 פסלי אבן ענקיים שגולפו בידי בני רפה נוי.")),
        lmark("mont_saint_michel", [.medium], "France", .europe, .sacredSite, distinctCity: true,
              names: lLoc("Mont-Saint-Michel", "Mont-Saint-Michel", "Mont-Saint-Michel", "Mont-Saint-Michel", "Mont-Saint-Michel", "מון-סן-מישל"),
              city: lLoc("Normandy", "Normandia", "Normandie", "Normandía", "Normandie", "נורמנדי"),
              fact: lLoc("Gothic abbey crowning a rocky tidal island in northern France.", "Gotyckie opactwo na skalistej wyspie pływowej w Normandii.", "Gotische Abtei auf einer Gezeiteninsel in der Normandie.", "Abadía gótica sobre un islote mareal en Normandía.", "Abbaye gothique perchée sur un îlot rocheux soumis aux marées.", "מנזר גותי בראש אי סלעי מושפע גאות בצפון צרפת.")),
        lmark("venice", [.medium], "Italy", .europe, .historicCity, distinctCity: false,
              names: lLoc("Venice & Its Lagoon", "Wenecja i jej laguna", "Venedig & Lagune", "Venecia y su laguna", "Venise et sa lagune", "ונציה והלגונה שלה"),
              city: lLoc("Veneto", "Wenecja Euganejska", "Venetien", "Véneto", "Vénétie", "ונטו"),
              fact: lLoc("Built atop over 100 small islands connected by canals and bridges.", "Zbudowana na ponad 100 wysepkach połączonych kanałami i mostami.", "Erbaut auf über 100 Inseln, verbunden durch Kanäle und Brücken.", "Edificada sobre más de 100 islas unidas por canales y puentes.", "Bâtie sur plus de 100 îles reliées par des canaux et ponts.", "בנויה על פני יותר מ-100 איים המחוברים בתעלות וגשרים.")),
        lmark("pompeii", [.medium], "Italy", .europe, .historicCity, distinctCity: false,
              names: lLoc("Pompeii", "Pompeje", "Pompeji", "Pompeya", "Pompéi", "פומפיי"),
              city: lLoc("Campania", "Kampania", "Kampanien", "Campania", "Campanie", "קמפניה"),
              fact: lLoc("Roman city preserved beneath volcanic ash after Vesuvius erupted in 79 CE.", "Rzymskie miasto zachowane pod popiołem Wezuwiusza z 79 r.", "Römische Stadt, 79 n. Chr. unter Vesuv-Asche konserviert.", "Ciudad romana sepultada por la ceniza del Vesubio en el 79 d. C.", "Cité romaine figée sous les cendres du Vésuve en 79 ap. J.-C.", "עיר רומית ששומרה תחת אפר הר הגעש וזוב בשנת 79 לספירה.")),
        lmark("blue_mosque", [.medium], "Turkey", .europe, .sacredSite, distinctCity: true, regionAmbiguous: true,
              names: lLoc("Blue Mosque", "Błękitny Meczet", "Blaue Moschee", "Mezquita Azul", "Mosquée bleue", "המסגד הכחול"),
              city: lLoc("Istanbul", "Stambuł", "Istanbul", "Estambul", "Istanbul", "איסטנבול"),
              fact: lLoc("Ottoman masterpiece lined with over 20,000 handmade blue İznik tiles.", "Osmański meczet zdobiony ponad 20 tys. niebieskich płytek z İzniku.", "Osmanische Moschee mit über 20.000 blauen İznik-Fliesen.", "Obra otomana revestida con más de 20.000 azulejos azules.", "Chef-d'œuvre ottoman orné de plus de 20 000 faïences bleues.", "יצירת מופת עות'מאנית המצופה ביותר מ-20,000 אריחי איזניק כחולים.")),
        lmark("sheikh_zayed", [.medium], "United Arab Emirates", .asia, .sacredSite, distinctCity: true,
              names: lLoc("Sheikh Zayed Grand Mosque", "Wielki Meczet Szejka Zajida", "Scheich-Zayid-Moschee", "Gran Mezquita Sheikh Zayed", "Grande Mosquée Sheikh Zayed", "המסגד הגדול של שייח' זאיד"),
              city: lLoc("Abu Dhabi", "Abu Zabi", "Abu Dhabi", "Abu Dabi", "Abou Dabi", "אבו דאבי"),
              fact: lLoc("Features 82 gleaming white marble domes and the world's largest hand-knotted carpet.", "Ma 82 białe marmurowe kopuły i największy ręcznie tkany dywan.", "Hat 82 weiße Marmorkuppeln und einen riesigen handgeknüpften Teppich.", "Cuenta con 82 cúpulas de mármol blanco y una alfombra gigante.", "Possède 82 dômes de marbre blanc et un immense tapis noué main.", "כולל 82 כיפות שיש לבנות ואת השטיח הארוג ביד הגדול בעולם.")),
        lmark("petronas", [.medium], "Malaysia", .asia, .modernIcon, distinctCity: true,
              names: lLoc("Petronas Towers", "Petronas Towers", "Petronas Towers", "Torres Petronas", "Tours Petronas", "מגדלי פטרונס"),
              city: lAll("Kuala Lumpur"),
              fact: lLoc("World's tallest twin skyscrapers, linked by a skybridge on floors 41–42.", "Najwyższe bliźniacze wieżowce świata połączone mostem na 41. piętrze.", "Höchste Zwillingstürme der Welt, verbunden durch eine Skybridge.", "Torres gemelas más altas del mundo, unidas por un puente aéreo.", "Plus hautes tours jumelles du monde, reliées par une passerelle.", "מגדלי התאומים הגבוהים בעולם, המחוברים בגשר שמיים בקומות 41–42.")),
        lmark("fushimi_inari", [.medium], "Japan", .asia, .sacredSite, distinctCity: true,
              names: lLoc("Fushimi Inari Shrine", "Chram Fushimi Inari", "Fushimi Inari-Taisha", "Santuario Fushimi Inari", "Sanctuaire Fushimi Inari", "מקדש פושימי אינארי"),
              city: lLoc("Kyoto", "Kioto", "Kyōto", "Kioto", "Kyoto", "קיוטו"),
              fact: lLoc("Shinto shrine famous for thousands of vermilion torii gates up a forested hill.", "Słynny szintoistyczny chram z tysiącami czerwonych bram torii.", "Berühmter Shintō-Schrein mit tausenden zinnoberroten Torii-Toren.", "Santuario sintoísta famoso por miles de puertas torii rojas.", "Sanctuaire shinto célèbre pour ses milliers de portiques torii.", "מקדש שינטו הידוע באלפי שערי הטוריאי האדומים שלו.")),
        lmark("gyeongbokgung", [.medium], "South Korea", .asia, .palaceCastle, distinctCity: true,
              names: lLoc("Gyeongbokgung Palace", "Pałac Gyeongbokgung", "Gyeongbokgung-Palast", "Palacio Gyeongbokgung", "Palais Gyeongbokgung", "ארמון גיונגבוקגונג"),
              city: lLoc("Seoul", "Seul", "Seoul", "Seúl", "Séoul", "סיאול"),
              fact: lLoc("Main royal palace of the Joseon dynasty, originally built in 1395.", "Główny pałac królewski dynastii Joseon zbudowany w 1395 r.", "Hauptpalast der Joseon-Dynastie, erbaut im Jahr 1395.", "Palacio principal de la dinastía Joseon, fundado en 1395.", "Palais royal principal de la dynastie Joseon, fondé en 1395.", "הארמון המלכותי הראשי של שושלת ג'וסון, נבנה ב-1395.")),
        lmark("table_mountain", [.medium], "South Africa", .africa, .naturalWonder, distinctCity: true,
              names: lLoc("Table Mountain", "Góra Stołowa", "Tafelberg", "Montaña de la Mesa", "Montagne de la Table", "הר השולחן"),
              city: lLoc("Cape Town", "Kapsztad", "Kapstadt", "Ciudad del Cabo", "Le Cap", "קייפטאון"),
              fact: lLoc("Flat-topped sandstone plateau overlooking Table Bay and the Atlantic.", "Charakterystyczny płaski masyw wznoszący się nad Zatoką Stołową.", "Markantes Plateau über der Tafelbucht am Atlantik.", "Meseta plana que domina la bahía y el Atlántico.", "Plateau tabulaire dominant la baie et l'océan Atlantique.", "רמה שטוחת-פסגה המשקיפה על מפרץ השולחן והאוקיינוס האטלנטי.")),
        lmark("serengeti", [.medium], "Tanzania", .africa, .naturalWonder, distinctCity: false,
              names: lLoc("Serengeti National Park", "Park Narodowy Serengeti", "Serengeti-Nationalpark", "Parque Nacional Serengueti", "Parc national du Serengeti", "הפארק הלאומי סרנגטי"),
              city: lLoc("Northern Tanzania", "Północna Tanzania", "Nordtansania", "Norte de Tanzania", "Nord de la Tanzanie", "צפון טנזניה"),
              fact: lLoc("Iconic savanna famed for the annual Great Migration of millions of wildebeest.", "Słynna sawanna znana z wielkiej migracji milionów antylop gnu.", "Berühmte Savanne mit der großen Wanderung Millionen Gnus.", "Sabana célebre por la gran migración anual de ñus.", "Savane célèbre pour la grande migration des gnous.", "סוואנה מפורסמת הידועה בנדידה הגדולה השנתית של מיליוני גנו.")),
        // Overlap m13..m16 into Hard
        lmark("wieliczka", [.medium, .hard], "Poland", .europe, .historicCity, distinctCity: false,
              names: lLoc("Wieliczka Salt Mine", "Kopalnia Soli w Wieliczce", "Salzbergwerk Wieliczka", "Mina de sal de Wieliczka", "Mine de sel de Wieliczka", "מכרה המלח וייליצ'קה"),
              city: lLoc("Lesser Poland", "Małopolska", "Kleinpolen", "Pequeña Polonia", "Petite-Pologne", "פולין קטן"),
              fact: lLoc("Subterranean chambers and chapels carved out of rock salt since the 13th century.", "Podziemne komory i kaplice wykute w soli od XIII wieku.", "Seit dem 13. Jh. aus Steinsalz gehauene Hallen und Kapellen.", "Cámaras y capillas excavadas en sal gema desde el siglo XIII.", "Salles et chapelles taillées dans le sel gemme depuis le XIIIe s.", "אולמות וקפלות תת-קרקעיים שנחצבו במלח מאז המאה ה-13.")),
        lmark("schonbrunn", [.medium, .hard], "Austria", .europe, .palaceCastle, distinctCity: true,
              names: lLoc("Schönbrunn Palace", "Pałac Schönbrunn", "Schloss Schönbrunn", "Palacio de Schönbrunn", "Château de Schönbrunn", "ארמון שנברון"),
              city: lLoc("Vienna", "Wiedeń", "Wien", "Viena", "Vienne", "וינה"),
              fact: lLoc("1,441-room Habsburg summer palace with extensive formal Baroque gardens.", "Letnia rezydencja Habsburgów licząca aż 1441 pokoi.", "Sommerresidenz der Habsburger mit 1.441 Räumen und Barockpark.", "Residencia veraniega de los Habsburgo con 1.441 estancias.", "Résidence d'été des Habsbourg dotée de 1 441 pièces.", "ארמון הקיץ של שושלת הבסבורג עם 1,441 חדרים.")),
        lmark("galapagos", [.medium, .hard], "Ecuador", .southAmerica, .naturalWonder, distinctCity: false,
              names: lLoc("Galápagos Islands", "Wyspy Galapagos", "Galápagos-Inseln", "Islas Galápagos", "Îles Galápagos", "איי גלאפגוס"),
              city: lLoc("Pacific Ocean", "Ocean Spokojny", "Pazifischer Ozean", "Océano Pacífico", "Océan Pacifique", "האוקיינוס השקט"),
              fact: lLoc("Volcanic archipelago whose unique wildlife inspired Darwin's evolution theory.", "Wulkaniczny archipelag, który zainspirował teorię ewolucji Darwina.", "Vulkanarchipel, dessen Tierwelt Darwin zur Evolutionstheorie führte.", "Archipiélago volcánico que inspiró la teoría evolutiva de Darwin.", "Archipel volcanique ayant inspiré la théorie de Darwin.", "ארכיפלג געשי שבעלי החיים שבו נתנו השראה לדרווין.")),
        lmark("iguazu_falls", [.medium, .hard], "Argentina", .southAmerica, .naturalWonder, distinctCity: false,
              names: lLoc("Iguazu Falls", "Wodospady Iguazú", "Iguazú-Wasserfälle", "Cataratas del Iguazú", "Chutes d'Iguazú", "מפלי האיגואסו"),
              city: lAll("Misiones"),
              fact: lLoc("Chain of roughly 275 rainforest waterfalls along the Argentina–Brazil border.", "Łańcuch ok. 275 wodospadów na granicy Argentyny i Brazylii.", "Etwa 275 Wasserfälle im Regenwald zwischen Argentinien und Brasilien.", "Unas 275 cataratas en la frontera entre Argentina y Brasil.", "Environ 275 chutes entre l'Argentine et le Brésil.", "שרשרת של כ-275 מפלים בגבול ארגנטינה וברזיל.")),

        // MARK: - Hard (16 new; h13..h16 overlap +Ultimate)
        lmark("borobudur", [.hard], "Indonesia", .asia, .sacredSite, distinctCity: true,
              names: lLoc("Borobudur", "Borobudur", "Borobudur", "Borobudur", "Borobudur", "בורובודור"),
              city: lLoc("Java", "Jawa", "Java", "Java", "Java", "ג'אווה"),
              fact: lLoc("9th-century stepped Mahayana Buddhist temple with 504 Buddha statues.", "IX-wieczna świątynia buddyjska na Jawie z 504 posągami Buddy.", "Buddhistischer Stufentempel des 9. Jh. mit 504 Buddha-Statuen.", "Templo budista escalonado del siglo IX con 504 estatuas.", "Temple bouddhique en gradins du IXe s. aux 504 statues.", "מקדש בודהיסטי מדורג מהמאה ה-9 עם 504 פסלי בודהה.")),
        lmark("prambanan", [.hard], "Indonesia", .asia, .sacredSite, distinctCity: true,
              names: lLoc("Prambanan", "Prambanan", "Prambanan", "Prambanan", "Prambanan", "פרמבנן"),
              city: lAll("Yogyakarta"),
              fact: lLoc("Towering 9th-century Hindu temple compound dedicated to the Trimurti.", "Strzelisty hinduistyczny kompleks świątynny z IX wieku.", "Hinduistische Tempelanlage des 9. Jh. für die Trimurti.", "Complejo hindú del siglo IX dedicado a la Trimurti.", "Grand complexe hindou du IXe siècle dédié à la Trimurti.", "מתחם מקדשים הינדי נישא מהמאה ה-9.")),
        lmark("bagan", [.hard], "Myanmar", .asia, .sacredSite, distinctCity: false,
              names: lLoc("Bagan Temples", "Świątynie Bagan", "Tempel von Bagan", "Templos de Bagan", "Temples de Bagan", "מקדשי באגאן"),
              city: lLoc("Mandalay Region", "Region Mandalaj", "Region Mandalay", "Región de Mandalay", "Région de Mandalay", "מחוז מנדליי"),
              fact: lLoc("Ancient plain dotted with over 2,000 surviving brick stupas and pagodas.", "Równina z ponad 2000 zachowanych ceglanych stup i pagód.", "Ebene mit über 2.000 erhaltenen Stupas und Pagoden.", "Llanura salpicada por más de 2.000 estupas y pagodas.", "Plaine parsemée de plus de 2 000 stupas et pagodes.", "מישור עתיק זרוע ביותר מ-2,000 סטופות ופגודות לבנים.")),
        lmark("shwedagon", [.hard], "Myanmar", .asia, .sacredSite, distinctCity: true,
              names: lLoc("Shwedagon Pagoda", "Pagoda Szwedagon", "Shwedagon-Pagode", "Pagoda Shwedagon", "Pagode Shwedagon", "פגודת שוודגון"),
              city: lLoc("Yangon", "Rangun", "Rangun", "Rangún", "Rangoun", "יאנגון"),
              fact: lLoc("99-meter gilded stupa gleaming over the skyline of Yangon.", "Pozłacana stupa o wysokości 99 m górująca nad Rangunem.", "99 m hohe vergoldete Stupa über der Skyline von Rangun.", "Estupa dorada de 99 metros que domina Rangún.", "Stupa doré de 99 mètres dominant Rangoun.", "סטופה מוזהבת בגובה 99 מטר המתנשאת מעל יאנגון.")),
        lmark("potala", [.hard], "People's Republic of China", .asia, .palaceCastle, distinctCity: true,
              names: lLoc("Potala Palace", "Pałac Potala", "Potala-Palast", "Palacio de Potala", "Palais du Potala", "ארמון פוטאלה"),
              city: lLoc("Lhasa", "Lhasa", "Lhasa", "Lhasa", "Lhassa", "להסה"),
              fact: lLoc("High-altitude dzong fortress rising dramatically above Lhasa at 3,700 m.", "Forteca i dawna rezydencja Dalajlamów na wysokości 3700 m.", "Hochgebirgsfestung über Lhasa in 3.700 m Höhe.", "Fortaleza histórica que se alza sobre Lhasa a 3.700 m.", "Forteresse perchée au-dessus de Lhassa à 3 700 m d'altitude.", "מבצר נישא מעל להסה בגובה 3,700 מטרים.")),
        lmark("tikal", [.hard], "Guatemala", .northAmerica, .ancientWonder, distinctCity: false,
              names: lLoc("Tikal", "Tikal", "Tikal", "Tikal", "Tikal", "טיקאל"),
              city: lAll("Petén"),
              fact: lLoc("Major Maya metropolis whose limestone pyramids pierce the rainforest canopy.", "Wielkie miasto Majów z piramidami wyrastającymi ponad dżunglę.", "Maya-Metropole mit Pyramiden über dem Regenwalddach.", "Gran urbe maya con pirámides que emergen de la selva.", "Cité maya dont les pyramides percent la canopée tropicale.", "עיר מאיה מרכזית שפירמידותיה מתנשאות מעל חופת הג'ונגל.")),
        lmark("teotihuacan", [.hard], "Mexico", .northAmerica, .ancientWonder, distinctCity: false,
              names: lLoc("Teotihuacan", "Teotihuacán", "Teotihuacán", "Teotihuacán", "Teotihuacán", "טאוטיווקאן"),
              city: lLoc("Valley of Mexico", "Dolina Meksyku", "Tal von Mexiko", "Valle de México", "Vallée de Mexico", "עמק מקסיקו"),
              fact: lLoc("Pre-Aztec metropolis centered on the giant Pyramids of the Sun and Moon.", "Metropolia sprzed ery Azteków z Piramidą Słońca i Księżyca.", "Vor-aztekische Stadt mit Sonnen- und Mondpyramide.", "Urbe preazteca famosa por las pirámides del Sol y la Luna.", "Cité pré-aztèque centrée sur les pyramides du Soleil et de la Lune.", "עיר פרה-אצטקית שבמרכזה פירמידות השמש והירח.")),
        lmark("karnak", [.hard], "Egypt", .africa, .ancientWonder, distinctCity: true,
              names: lLoc("Karnak Temple", "Świątynia w Karnaku", "Karnak-Tempel", "Templo de Karnak", "Temple de Karnak", "מקדש כרנך"),
              city: lLoc("Luxor", "Luksor", "Luxor", "Luxor", "Louxor", "לוקסור"),
              fact: lLoc("Immense ancient complex famous for its Great Hypostyle Hall of 134 columns.", "Ogromny kompleks słynący z sali kolumnowej ze 134 kolumnami.", "Riesiger Tempelkomplex mit einem Saal aus 134 Säulen.", "Complejo célebre por su gran sala de 134 columnas.", "Complexe célèbre pour sa grande salle aux 134 colonnes.", "מתחם עתיק עצום הידוע באולם העמודים שבו 134 עמודים.")),
        lmark("abu_simbel", [.hard], "Egypt", .africa, .ancientWonder, distinctCity: false,
              names: lLoc("Abu Simbel", "Abu Simbel", "Abu Simbel", "Abu Simbel", "Abou Simbel", "אבו סימבל"),
              city: lLoc("Aswan Region", "Region Asuan", "Region Assuan", "Región de Asuán", "Région d'Assouan", "אזור אסואן"),
              fact: lLoc("Twin rock temples of Ramesses II relocated in the 1960s above Lake Nasser.", "Świątynie Ramzesa II przeniesione w całości nad jezioro Nasera.", "Felsentempel Ramses’ II., in den 1960ern komplett umgesetzt.", "Templos de Ramsés II trasladados en los años sesenta.", "Temples de Ramsès II déplacés dans les années 1960.", "מקדשי רעמסס השני שהועתקו בשלמותם בשנות ה-60.")),
        lmark("registan", [.hard], "Uzbekistan", .asia, .historicCity, distinctCity: true,
              names: lLoc("Registan Square", "Plac Registan", "Registan-Platz", "Plaza del Registán", "Place du Régistan", "כיכר רגיסטן"),
              city: lLoc("Samarkand", "Samarkanda", "Samarkand", "Samarcanda", "Samarcande", "סמרקנד"),
              fact: lLoc("Silk Road plaza framed by three ornate mosaic-clad madrasas.", "Plac Jedwabnego Szlaku otoczony trzema zdobionymi medresami.", "Platz an der Seidenstraße mit drei kunstvollen Medresen.", "Plaza de la Ruta de la Seda con tres madrasas decoradas.", "Place de la route de la Soie bordée de trois médersas.", "כיכר דרך המשי המוקפת בשלוש מדרסות מעוטרות.")),
        lmark("persepolis", [.hard], "Iran", .asia, .ancientWonder, distinctCity: false,
              names: lLoc("Persepolis", "Persepolis", "Persepolis", "Persépolis", "Persépolis", "פרספוליס"),
              city: lAll("Fars"),
              fact: lLoc("Ceremonial capital of the Achaemenid Persian Empire founded by Darius I.", "Ceremonialna stolica imperium Achemenidów założona przez Dariusza I.", "Zeremonielle Hauptstadt des persischen Achämenidenreichs.", "Capital ceremonial del Imperio persa aqueménida.", "Capitale cérémonielle de l'Empire perse achéménide.", "בירת הטקסים של האימפריה הפרסית האחמנית.")),
        lmark("cappadocia", [.hard], "Turkey", .asia, .naturalWonder, distinctCity: false,
              names: lLoc("Cappadocia Rock Sites", "Kapadocja", "Kappadokien", "Capadocia", "Cappadoce", "קפדוקיה"),
              city: lLoc("Central Anatolia", "Środkowa Anatolia", "Zentralanatolien", "Anatolia central", "Anatolie centrale", "מרכז אנטוליה"),
              fact: lLoc("Volcanic 'fairy chimneys', cave dwellings, and underground cities.", "Wulkaniczne kominy skalne, domy w jaskiniach i podziemne miasta.", "Vulkanische Feenkamine, Höhlenwohnungen und unterirdische Städte.", "Chimeneas de hadas volcánicas y ciudades subterráneas.", "Cheminées de fées volcaniques et cités souterraines.", "ארובות סלע געשיות, בתי מערות וערים תת-קרקעיות.")),
        // Overlap h13..h16 into Ultimate
        lmark("malbork", [.hard, .ultimate], "Poland", .europe, .palaceCastle, distinctCity: false,
              names: lLoc("Malbork Castle", "Zamek w Malborku", "Marienburg (Malbork)", "Castillo de Malbork", "Château de Malbork", "טירת מלבורק"),
              city: lLoc("Pomerania", "Pomorze", "Pommern", "Pomerania", "Poméranie", "פומרניה"),
              fact: lLoc("World's largest brick castle by land area, built by the Teutonic Order.", "Największy zamek ceglany świata, zbudowany przez Krzyżaków.", "Größte Backsteinburg der Welt, erbaut vom Deutschen Orden.", "El mayor castillo de ladrillo del mundo, obra teutónica.", "Plus grand château de briques du monde, bâti par les Teutoniques.", "טירת הלבנים הגדולה בעולם, שנבנתה בידי המסדר הטווטוני.")),
        lmark("dubrovnik", [.hard, .ultimate], "Croatia", .europe, .historicCity, distinctCity: false,
              names: lLoc("Dubrovnik Old City", "Stare Miasto w Dubrowniku", "Altstadt von Dubrovnik", "Casco antiguo de Dubrovnik", "Vieille ville de Dubrovnik", "העיר העתיקה של דוברובניק"),
              city: lLoc("Dalmatia", "Dalmacja", "Dalmatien", "Dalmacia", "Dalmatie", "דלמטיה"),
              fact: lLoc("Adriatic 'Pearl' encircled by intact medieval limestone walls.", "'Perła Adriatyku' otoczona zachowanymi średniowiecznymi murami.", "„Perle der Adria“ mit vollständig erhaltenen Stadtmauern.", "La 'Perla del Adriático', rodeada de murallas medievales.", "« Perle de l'Adriatique » ceinte de remparts médiévaux.", "'פנינת האדריאטי', מוקפת חומות אבן מימי הביניים.")),
        lmark("plitvice", [.hard, .ultimate], "Croatia", .europe, .naturalWonder, distinctCity: false,
              names: lLoc("Plitvice Lakes", "Jeziora Plitwickie", "Plitvicer Seen", "Lagos de Plitvice", "Lacs de Plitvice", "אגמי פליטביצה"),
              city: lAll("Lika"),
              fact: lLoc("16 terraced turquoise lakes connected by cascading travertine waterfalls.", "16 tarasowych jezior połączonych dziesiątkami wodospadów.", "16 terrassenförmige Seen, verbunden durch Wasserfälle.", "16 lagos turquesa en terraza unidos por cascadas.", "16 lacs turquoise en terrasses reliés par des cascades.", "16 אגמי טורקיז מדורגים המחוברים במפלים.")),
        lmark("uluru", [.hard, .ultimate], "Australia", .oceania, .naturalWonder, distinctCity: true,
              names: lLoc("Uluru (Ayers Rock)", "Uluru (Ayers Rock)", "Uluru (Ayers Rock)", "Uluru (Ayers Rock)", "Uluru (Ayers Rock)", "אולורו (איירס רוק)"),
              city: lLoc("Northern Territory", "Terytorium Północne", "Northern Territory", "Territorio del Norte", "Territoire du Nord", "הטריטוריה הצפונית"),
              fact: lLoc("Sacred red sandstone monolith shifting hue from ochre to crimson at sunset.", "Święty czerwony monolit zmieniający barwę o zachodzie słońca.", "Heiliger roter Monolith, der bei Sonnenuntergang leuchtet.", "Monolito sagrado de arenisca que cambia de color al atardecer.", "Monolithe sacré de grès qui rougit au coucher du soleil.", "מונולית אבן חול אדום מקודש המשנה גווניו בשקיעה.")),

        // MARK: - Ultimate (16 new; u13..u16 overlap +Godlike)
        lmark("lalibela", [.ultimate], "Ethiopia", .africa, .sacredSite, distinctCity: false,
              names: lLoc("Rock-Hewn Churches of Lalibela", "Skalne kościoły w Lalibeli", "Felsenkirchen von Lalibela", "Iglesias excavadas de Lalibela", "Églises creusées de Lalibela", "הכנסיות החצובות של לליבלה"),
              city: lAll("Amhara"),
              fact: lLoc("11 medieval churches carved downward directly out of solid volcanic rock.", "11 średniowiecznych kościołów wykutych wprost w skale wulkanicznej.", "11 mittelalterliche Kirchen, aus massivem Vulkangestein gehauen.", "11 iglesias medievales esculpidas en roca volcánica sólida.", "11 églises médiévales taillées directement dans la roche.", "11 כנסיות מימי הביניים שנחצבו ישירות בסלע געשי.")),
        lmark("great_zimbabwe", [.ultimate], "Zimbabwe", .africa, .historicCity, distinctCity: false,
              names: lLoc("Great Zimbabwe Ruins", "Ruiny Wielkiego Zimbabwe", "Ruinen von Groß-Simbabwe", "Ruinas del Gran Zimbabue", "Ruines du Grand Zimbabwe", "חורבות זימבבואה הגדולה"),
              city: lAll("Masvingo"),
              fact: lLoc("Dry-stone medieval capital of the Kingdom of Zimbabwe, built without mortar.", "Średniowieczna kamienna stolica wzniesiona bez zaprawy.", "Mittelalterliche Hauptstadt aus mörtelfreiem Trockenmauerwerk.", "Capital medieval de piedra seca construida sin mortero.", "Capitale médiévale bâtie en pierre sèche sans mortier.", "בירת אבן מימי הביניים שנבנתה ללא טיט.")),
        lmark("timbuktu", [.ultimate], "Mali", .africa, .historicCity, distinctCity: false,
              names: lLoc("Timbuktu", "Timbuktu", "Timbuktu", "Tombuctú", "Tombouctou", "טימבוקטו"),
              city: lLoc("Niger River Bend", "Łuk Nigru", "Nigerbogen", "Curva del Níger", "Boucle du Niger", "עיקול נהר הניז'ר"),
              fact: lLoc("Historic Saharan crossroads renowned for medieval earthen mosques and manuscripts.", "Historyczne centrum karawanowe słynące z rękopisów i meczetów.", "Historisches Handels- und Gelehrtenzentrum am Rande der Sahara.", "Encrucijada sahariana célebre por sus manuscritos y mezquitas.", "Carrefour saharien célèbre pour ses manuscrits et mosquées.", "צומת סהרית היסטורית הידועה במסגדי הבוץ וכתבי היד שלה.")),
        lmark("ait_benhaddou", [.ultimate], "Morocco", .africa, .historicCity, distinctCity: false,
              names: lLoc("Aït Benhaddou", "Ajt Bin Haddou", "Aït-Ben-Haddou", "Ait Ben Haddou", "Aït-Ben-Haddou", "איית בן חדו"),
              city: lAll("Ouarzazate"),
              fact: lLoc("Fortified earthen ksar village along the former caravan route across the Atlas.", "Ufortyfikowana gliniana osada na dawnym szlaku karawanowym.", "Befestigtes Lehmdorf an der alten Karawanenroute.", "Pueblo fortificado de adobe en la ruta de las caravanas.", "Village fortifié en terre crue sur la route des caravanes.", "כפר בוץ מבוצר לאורך נתיב השיירות העתיק בהרי האטלס.")),
        lmark("carthage", [.ultimate], "Tunisia", .africa, .ancientWonder, distinctCity: false,
              names: lLoc("Carthage Ruins", "Ruiny Kartaginy", "Ruinen von Karthago", "Ruinas de Cartago", "Ruines de Carthage", "חורבות קרתגו"),
              city: lLoc("Bay of Tunis", "Zatoka Tuniska", "Bucht von Tunis", "Bahía de Túnez", "Baie de Tunis", "מפרץ תוניס"),
              fact: lLoc("Ancient Phoenician powerhouse and rival to Rome on the Mediterranean coast.", "Starożytna fenicka potęga i rywal Rzymu nad Morzem Śródziemnym.", "Antike phönizische Handelsmacht und Rivalin Roms.", "Antigua potencia fenicia y gran rival de Roma.", "Ancienne puissance phénicienne, rivale de Rome.", "מעצמה פיניקית עתיקה ויריבתה הגדולה של רומא.")),
        lmark("meteora", [.ultimate], "Greece", .europe, .sacredSite, distinctCity: false,
              names: lLoc("Meteora Monasteries", "Klasztory w Meteorach", "Metéora-Klöster", "Monasterios de Meteora", "Monastères des Météores", "מנזרי מטאורה"),
              city: lLoc("Thessaly", "Tesalia", "Thessalien", "Tesalia", "Thessalie", "תסאליה"),
              fact: lLoc("Orthodox monasteries perched dramatically atop natural sandstone pillars.", "Prawosławne klasztory zbudowane na szczytach skalnych kolumn.", "Orthodoxe Klöster auf steilen Sandsteinfelsen.", "Monasterios ortodoxos alzados sobre pilares de roca.", "Monastères orthodoxes perchés sur des pitons rocheux.", "מנזרים אורתודוקסיים הניצבים על פסגות עמודי סלע.")),
        lmark("ephesus", [.ultimate], "Turkey", .asia, .ancientWonder, distinctCity: false,
              names: lLoc("Ephesus", "Efez", "Ephesos", "Éfeso", "Éphèse", "אפסוס"),
              city: lLoc("İzmir Province", "Prowincja Izmir", "Provinz Izmir", "Provincia de Esmirna", "Province d'Izmir", "מחוז איזמיר"),
              fact: lLoc("Classical port city home to the Library of Celsus and Temple of Artemis.", "Antyczny port słynący z Biblioteki Celsusa i świątyni Artemidy.", "Antike Hafenstadt mit Celsus-Bibliothek und Artemistempel.", "Antiguo puerto con la Biblioteca de Celso.", "Cité portuaire célèbre pour la bibliothèque de Celse.", "עיר נמל קלאסית ובה ספריית קלסוס ומקדש ארטמיס.")),
        lmark("palmyra", [.ultimate], "Syria", .asia, .ancientWonder, distinctCity: false,
              names: lLoc("Palmyra", "Palmyra", "Palmyra", "Palmira", "Palmyre", "תדמור (פלמירה)"),
              city: lLoc("Syrian Desert", "Pustynia Syryjska", "Syrische Wüste", "Desierto de Siria", "Désert de Syrie", "מדבר סוריה"),
              fact: lLoc("Ancient oasis city famed for its grand colonnaded street.", "Starożytna oaza słynąca z monumentalnej ulicy kolumnowej.", "Antike Oasenstadt mit berühmter Säulenstraße.", "Antigua ciudad oasis célebre por su gran columnata.", "Cité oasienne antique célèbre pour sa grande colonnade.", "עיר נווה-מדבר עתיקה הידועה בשדרת העמודים שלה.")),
        lmark("sigiriya", [.ultimate], "Sri Lanka", .asia, .palaceCastle, distinctCity: false,
              names: lLoc("Sigiriya Rock Fortress", "Twierdza Sigiriya", "Felsenfestung Sigiriya", "Fortaleza de Sigiriya", "Forteresse de Sigiriya", "מבצר הסלע סיגיריה"),
              city: lAll("Matale"),
              fact: lLoc("5th-century royal citadel built atop a 180-meter granite column.", "V-wieczna cytadela wzniesiona na szczycie 180-metrowej skały.", "Königszitadelle des 5. Jh. auf einer 180 m hohen Felssäule.", "Ciudadela real del siglo V sobre un peñasco de 180 m.", "Citadelle royale du Ve s. juchée sur un rocher de 180 m.", "מצודה מלכותית מהמאה ה-5 על גבי עמוד סלע בגובה 180 מטר.")),
        lmark("ellora", [.ultimate], "India", .asia, .sacredSite, distinctCity: false,
              names: lLoc("Ellora Caves", "Jaskinie Ellora", "Ellora-Höhlen", "Cuevas de Ellora", "Grottes d'Ellora", "מערות אלורה"),
              city: lAll("Maharashtra"),
              fact: lLoc("34 rock-cut Hindu, Buddhist, and Jain temples carved from basalt cliffs.", "34 świątynie hinduistyczne, buddyjskie i dżinijskie wykute w bazalcie.", "34 in Basalt gehauene Hindu-, Buddha- und Jain-Tempel.", "34 templos hindúes, budistas y jainistas excavados en basalto.", "34 temples creusés dans une falaise de basalte.", "34 מקדשים הינדיים, בודהיסטיים וג'ייניים שנחצבו בבזלת.")),
        lmark("hampi", [.ultimate], "India", .asia, .historicCity, distinctCity: false,
              names: lLoc("Hampi Ruins", "Ruiny Hampi", "Ruinen von Hampi", "Ruinas de Hampi", "Ruines de Hampi", "חורבות האמפי"),
              city: lAll("Karnataka"),
              fact: lLoc("Boulder-strewn ruins of the wealthy 14th-century Vijayanagara Empire.", "Ruiny potężnej XIV-wiecznej stolicy Imperium Widżajanagaru.", "Ruinen des einst reichen Vijayanagara-Reichs.", "Ruinas del antiguo e imponente Imperio vijayanagara.", "Ruines de l'ancien empire de Vijayanagara.", "חורבות עיר הבירה העשירה של אימפריית ויג'איאנגארה.")),
        lmark("ha_long_bay", [.ultimate], "Vietnam", .asia, .naturalWonder, distinctCity: false,
              names: lLoc("Ha Long Bay", "Zatoka Ha Long", "Ha-Long-Bucht", "Bahía de Ha Long", "Baie d'Ha Long", "מפרץ הא לונג"),
              city: lAll("Quang Ninh"),
              fact: lLoc("Emerald waters studded with over 1,600 limestone karst islands and islets.", "Szmaragdowe wody z ponad 1600 wapiennymi wysepkami.", "Smaragdgrüne Bucht mit über 1.600 Kalksteininseln.", "Aguas esmeralda con más de 1.600 islotes kársticos.", "Eaux émeraude ponctuées de plus de 1 600 îlots calcaires.", "מי אזמרגד ובהם יותר מ-1,600 איוני גיר קרסטיים.")),
        // Overlap u13..u16 into Godlike
        lmark("bruges", [.ultimate, .godlike], "Belgium", .europe, .historicCity, distinctCity: false,
              names: lLoc("Historic Centre of Bruges", "Historyczne centrum Brugii", "Altstadt von Brügge", "Centro histórico de Brujas", "Centre historique de Bruges", "המרכז ההיסטורי של ברוז'"),
              city: lLoc("West Flanders", "Flandria Zachodnia", "Westflandern", "Flandes Occidental", "Flandre-Occidentale", "פלנדריה המערבית"),
              fact: lLoc("Preserved medieval Flemish trading port crisscrossed by peaceful canals.", "Średniowieczny flamandzki port poprzecinany malowniczymi kanałami.", "Erhaltene mittelalterliche Handelsstadt voller Kanäle.", "Puerto comercial flamenco medieval surcado por canales.", "Ancien port marchand flamand sillonné de canaux.", "עיר נמל פלמית מימי הביניים החרוצה בתעלות שקטות.")),
        lmark("sintra", [.ultimate, .godlike], "Portugal", .europe, .palaceCastle, distinctCity: false,
              names: lLoc("Sintra Palaces", "Pałace w Sintrze", "Paläste von Sintra", "Palacios de Sintra", "Palais de Sintra", "ארמונות סינטרה"),
              city: lLoc("Lisbon Region", "Region Lizbony", "Region Lissabon", "Región de Lisboa", "Région de Lisbonne", "אזור ליסבון"),
              fact: lLoc("Misty hillside town famed for the colorful Romantic Pena Palace.", "Mgliste wzgórze słynące z barwnego romantycznego pałacu Pena.", "Hügelstadt, berühmt für den farbenfrohen Palácio da Pena.", "Villa serrana famosa por el colorido Palacio da Pena.", "Ville célèbre pour le palais romantique coloré de Pena.", "עיירת גבעות הידועה בארמון פנה הרומנטי והצבעוני.")),
        lmark("geirangerfjord", [.ultimate, .godlike], "Norway", .europe, .naturalWonder, distinctCity: false,
              names: lLoc("Geirangerfjord", "Geirangerfjord", "Geirangerfjord", "Fiordo de Geiranger", "Geirangerfjord", "פיורד גייראנגר"),
              city: lLoc("Western Norway", "Zachodnia Norwegia", "Westnorwegen", "Oeste de Noruega", "Norvège occidentale", "מערב נורווגיה"),
              fact: lLoc("Steep glacially carved fjord lined with dramatic waterfalls like Seven Sisters.", "Stromy fiord polodowcowy ze słynnymi wodospadami Siedem Sióstr.", "Steiler Gletscherfjord mit den Sieben-Schwestern-Wasserfällen.", "Fiordo glaciar de paredes abruptas y altas cascadas.", "Fjord glaciaire escarpé jalonné de cascades spectaculaires.", "פיורד קרחוני תלול שלאורכו מפלים מרשימים כמו שבע האחיות.")),
        lmark("thingvellir", [.ultimate, .godlike], "Iceland", .europe, .naturalWonder, distinctCity: false,
              names: lLoc("Þingvellir National Park", "Park Narodowy Þingvellir", "Nationalpark Þingvellir", "Parque Nacional Þingvellir", "Parc national de Þingvellir", "הפארק הלאומי ת'ינגווליר"),
              city: lLoc("Southwestern Iceland", "Południowo-zachodnia Islandia", "Südwestisland", "Suroeste de Islandia", "Sud-ouest de l'Islande", "דרום-מערב איסלנד"),
              fact: lLoc("Site of Iceland's 930 CE parliament resting right on a tectonic rift.", "Miejsce średniowiecznego parlamentu położone w ryfcie tektonicznym.", "Ort des ältesten Parlaments (930 n. Chr.) im Grabenbruch.", "Sede del antiguo parlamento islandés en una falla tectónica.", "Lieu du parlement fondé en 930 sur un rift tectonique.", "מקום הפרלמנט האיסלנדי משנת 930 על גבי שבר טקטוני.")),

        // MARK: - Godlike (16 new + 4 overlap = 20)
        lmark("nan_madol", [.godlike], "Federated States of Micronesia", .oceania, .ancientWonder, distinctCity: true,
              names: lLoc("Nan Madol", "Nan Madol", "Nan Madol", "Nan Madol", "Nan Madol", "נאן מדול"),
              city: lAll("Pohnpei"),
              fact: lLoc("Basalt-megalith canal city built across nearly 100 artificial islets.", "Bazaltowe miasto kanałów wzniesione na blisko 100 sztucznych wysepkach.", "Basalt-Kanalstadt auf rund 100 künstlichen Inseln.", "Ciudad megalítica de basalto sobre casi 100 islotes artificiales.", "Cité de basalte bâtie sur près de 100 îlots artificiels.", "עיר תעלות מבזלת שנבנתה על כמעט 100 איים מלאכותיים.")),
        lmark("mohenjo_daro", [.godlike], "Pakistan", .asia, .ancientWonder, distinctCity: false,
              names: lLoc("Mohenjo-daro", "Mohendżo-Daro", "Mohenjo-Daro", "Mohenjo-daro", "Mohenjo-daro", "מואנג'ודארו"),
              city: lAll("Sindh"),
              fact: lLoc("Indus Valley city from 2500 BCE famous for advanced brick drainage.", "Miasto doliny Indusu z zaawansowaną kanalizacją z 2500 r. p.n.e.", "Indus-Stadt um 2500 v. Chr. mit moderner Kanalisation.", "Urbe del Indo del 2500 a. C. con drenaje urbano avanzado.", "Cité de l'Indus dotée d'un réseau d'égouts vers 2500 av. J.-C.", "עיר מתרבות עמק האינדוס עם מערכת ניקוז מתקדמת.")),
        lmark("gobekli_tepe", [.godlike], "Turkey", .asia, .ancientWonder, distinctCity: false,
              names: lLoc("Göbekli Tepe", "Göbekli Tepe", "Göbekli Tepe", "Göbekli Tepe", "Göbekli Tepe", "גבקלי טפה"),
              city: lAll("Şanlıurfa"),
              fact: lLoc("World's oldest known monumental sanctuary, predating Stonehenge by 6,000 years.", "Najstarsze znane sanktuarium świata, starsze od Stonehenge o 6000 lat.", "Ältester bekannter Tempelbau, 6.000 Jahre älter als Stonehenge.", "El santuario megalítico más antiguo, 6.000 años anterior a Stonehenge.", "Plus ancien sanctuaire connu, antérieur à Stonehenge de 6 000 ans.", "המקדש המונומנטלי העתיק בעולם, קדום מסטונהנג' ב-6,000 שנה.")),
        lmark("mesa_verde", [.godlike], "United States", .northAmerica, .historicCity, distinctCity: true,
              names: lLoc("Mesa Verde Cliff Dwellings", "Osady skalne w Mesa Verde", "Felsensiedlungen von Mesa Verde", "Viviendas de Mesa Verde", "Habitations de Mesa Verde", "בתי המצוק במסה ורדה"),
              city: lAll("Colorado"),
              fact: lLoc("Ancestral Puebloan stone villages built inside sheltered canyon alcoves.", "Kamienne osady ludu Pueblo zbudowane w niszach skalnych kanionu.", "Steindörfer der Pueblo-Kultur unter Felsüberhängen.", "Aldeas ancestrales pueblo construidas bajo abrigos rocosos.", "Villages pueblo construits dans les alcôves des falaises.", "כפרי אבן קדומים שנבנו בתוך גומחות מצוקי קניון.")),
        lmark("chan_chan", [.godlike], "Peru", .southAmerica, .historicCity, distinctCity: true,
              names: lLoc("Chan Chan", "Chan Chan", "Chan Chan", "Chan Chan", "Chan Chan", "צ'אן צ'אן"),
              city: lAll("Trujillo"),
              fact: lLoc("Largest adobe city of the pre-Columbian Americas, capital of the Chimú.", "Największe miasto z cegły mułowej w prekolumbijskiej Ameryce.", "Größte Lehmziegelstadt des präkolumbischen Amerikas.", "Mayor ciudad de adobe precolombina de América.", "Plus grande cité d'adobe précolombienne d'Amérique.", "עיר לבני הבוץ הגדולה ביותר באמריקה הפרה-קולומביאנית.")),
        lmark("tiwanaku", [.godlike], "Bolivia", .southAmerica, .ancientWonder, distinctCity: false,
              names: lLoc("Tiwanaku", "Tiwanaku", "Tiwanaku", "Tiahuanaco", "Tiwanaku", "טיוואנאקו"),
              city: lLoc("Lake Titicaca Basin", "Basen jeziora Titicaca", "Titicaca-Becken", "Cuenca del Titicaca", "Bassin du Titicaca", "אגן אגם טיטיקקה"),
              fact: lLoc("High-altitude pre-Inca center known for the carved Gate of the Sun.", "Wysokogórski ośrodek preinkaski słynący z Bramy Słońca.", "Prä-inkaisches Zentrum mit dem berühmten Sonnentor.", "Centro preincaico célebre por la Puerta del Sol.", "Centre pré-inca célèbre pour sa Porte du Soleil.", "מרכז פרה-אינקה רם הידוע בשער השמש המגולף.")),
        lmark("newgrange", [.godlike], "Ireland", .europe, .ancientWonder, distinctCity: false,
              names: lLoc("Newgrange (Brú na Bóinne)", "Newgrange (Brú na Bóinne)", "Newgrange (Brú na Bóinne)", "Newgrange (Brú na Bóinne)", "Newgrange (Brú na Bóinne)", "ניוגריינג' (ברו נה בוינה)"),
              city: lLoc("County Meath", "Hrabstwo Meath", "County Meath", "Condado de Meath", "Comté de Meath", "מחוז מית'"),
              fact: lLoc("Neolithic passage tomb older than Egypt's pyramids that lights up on winter solstice.", "Neolityczny grobowiec starszy od piramid, rozświetlany w przesilenie zimowe.", "Jungsteinzeitliches Grab, älter als die Pyramiden von Gizeh.", "Tumba neolítica más antigua que las pirámides de Egipto.", "Tombe néolithique plus ancienne que les pyramides d'Égypte.", "קבר נאוליתי עתיק מפירמידות מצרים המואר ביום ההיפוך החורפי.")),
        lmark("skellig_michael", [.godlike], "Ireland", .europe, .sacredSite, distinctCity: false,
              names: lLoc("Skellig Michael", "Skellig Michael", "Skellig Michael", "Skellig Michael", "Skellig Michael", "סקליג מייקל"),
              city: lLoc("County Kerry", "Hrabstwo Kerry", "County Kerry", "Condado de Kerry", "Comté de Kerry", "מחוז קרי"),
              fact: lLoc("Steep Atlantic sea crag housing medieval stone beehive cells.", "Stroma skalista wyspa z kamiennymi celami średniowiecznych mnichów.", "Steile Atlantikinsel mit mittelalterlichen Mönchszellen.", "Peñón atlántico con celdas monásticas de piedra.", "Îlot escarpé de l'Atlantique abritant des cellules de pierre.", "צוק אטלנטי תלול עם תאי נזירים עתיקים מאבן.")),
        lmark("rila_monastery", [.godlike], "Bulgaria", .europe, .sacredSite, distinctCity: false,
              names: lLoc("Rila Monastery", "Monastyr Rylski", "Kloster Rila", "Monasterio de Rila", "Monastère de Rila", "מנזר רילה"),
              city: lLoc("Rila Mountains", "Góry Riła", "Rila-Gebirge", "Montes Rila", "Massif du Rila", "הרי רילה"),
              fact: lLoc("10th-century Eastern Orthodox landmark famed for striped arches and frescoes.", "X-wieczny prawosławny klasztor słynący z pasiastych łuków i fresków.", "Orthodoxes Kloster des 10. Jh. mit gestreiften Bögen.", "Monasterio ortodoxo del siglo X célebre por sus frescos.", "Monastère orthodoxe du Xe s. connu pour ses fresques.", "מנזר אורתודוקסי מהמאה ה-10 הידוע בקשתותיו המפוספסות.")),
        lmark("sighisoara", [.godlike], "Romania", .europe, .historicCity, distinctCity: true,
              names: lLoc("Sighişoara Citadel", "Cytadela w Sighișoarze", "Zitadelle von Schäßburg", "Ciudadela de Sighişoara", "Citadelle de Sighişoara", "מצודת סיגישוארה"),
              city: lLoc("Transylvania", "Transylwania", "Siebenbürgen", "Transilvania", "Transylvanie", "טרנסילבניה"),
              fact: lLoc("Intact inhabited medieval citadel founded by Transylvanian Saxons.", "Zachowana zamieszkana cytadela założona przez Sasów siedmiogrodzkich.", "Vollständig erhaltene, bewohnte mittelalterliche Zitadelle.", "Ciudadela medieval habitada fundada por sajones.", "Citadelle médiévale encore habitée, fondée par des Saxons.", "מצודה מיושבת מימי הביניים שנוסדה בידי הסקסונים.")),
        lmark("kizhi_pogost", [.godlike], "Russia", .europe, .sacredSite, distinctCity: false,
              names: lLoc("Kizhi Pogost", "Kiży Pogost", "Kischi Pogost", "Kizhi Pogost", "Kiji Pogost", "קיז'י פוגוסט"),
              city: lLoc("Lake Onega", "Jezioro Onega", "Onegasee", "Lago Onega", "Lac Onega", "אגם אונגה"),
              fact: lLoc("18th-century wooden church topped with 22 onion domes built without nails.", "XVIII-wieczna drewniana cerkiew z 22 kopułami zbudowana bez gwoździ.", "Holzkirche des 18. Jh. mit 22 Zwiebeltürmen ohne Nägel.", "Iglesia de madera de 22 cúpulas construida sin clavos.", "Église en bois à 22 coupoles bâtie sans clous.", "כנסיית עץ מהמאה ה-18 עם 22 כיפות שנבנתה ללא מסמרים.")),
        lmark("itchan_kala", [.godlike], "Uzbekistan", .asia, .historicCity, distinctCity: false,
              names: lLoc("Itchan Kala of Khiva", "Iczan Kala w Chiwie", "Ichan Qala von Chiwa", "Itchan Kala de Jiva", "Itchan Kala de Khiva", "איצ'אן קלה בחיווה"),
              city: lLoc("Khorezm", "Chorezm", "Choresmien", "Corasmia", "Khorezm", "ח'ורזם"),
              fact: lLoc("Walled mud-brick inner oasis town on the ancient Silk Road.", "Otoczone murami ceglane miasto-oaza na dawnym Jedwabnym Szlaku.", "Ummauerte Lehmziegel-Altstadt an der Seidenstraße.", "Ciudad interior amurallada de adobe en la Ruta de la Seda.", "Ville intérieure fortifiée de terre crue sur la route de la Soie.", "עיר פנימית מוקפת חומת לבני בוץ על דרך המשי.")),
        lmark("meroe", [.godlike], "Sudan", .africa, .ancientWonder, distinctCity: false,
              names: lLoc("Meroë Pyramids", "Piramidy w Meroe", "Pyramiden von Meroe", "Pirámides de Meroe", "Pyramides de Méroé", "פירמידות מרואה"),
              city: lLoc("Nile Valley", "Dolina Nilu", "Niltal", "Valle del Nilo", "Vallée du Nil", "עמק הנילוס"),
              fact: lLoc("Cluster of steep-sided Nubian pyramids built for ancient Kushite royalty.", "Grupa stromych nubijskich piramid władców Królestwa Kusz.", "Steile nubische Pyramiden der Herrscher von Kusch.", "Conjunto de pirámides nubias de la realeza de Kush.", "Ensemble de pyramides nubiennes des souverains de Koush.", "מקבץ פירמידות נוביות תלולות של מלכי כוש.")),
        lmark("leptis_magna", [.godlike], "Libya", .africa, .ancientWonder, distinctCity: false,
              names: lLoc("Leptis Magna", "Leptis Magna", "Leptis Magna", "Leptis Magna", "Leptis Magna", "לפטיס מגנה"),
              city: lLoc("Khoms Coast", "Wybrzeże Chums", "Küste bei al-Chums", "Costa de Joms", "Côte de Khoms", "חוף חומס"),
              fact: lLoc("Expansive Roman port city enlarged under Emperor Septimius Severus.", "Rozległy rzymski port rozbudowany przez cesarza Septymiusza Sewera.", "Großzügige römische Hafenstadt unter Septimius Severus.", "Gran puerto romano ampliado por Septimio Severo.", "Vaste cité portuaire romaine agrandie par Septime Sévère.", "עיר נמל רומית רחבת ידיים שהורחבה בידי ספטימיוס סוורוס.")),
        lmark("naqsh_e_jahan", [.godlike], "Iran", .asia, .historicCity, distinctCity: true,
              names: lLoc("Naqsh-e Jahan Square", "Plac Nagsz-e Dżahan", "Naqsch-e-Dschahan-Platz", "Plaza de Naqsh-e Jahan", "Place Naghch-e Djahan", "כיכר נאקש-י ג'האן"),
              city: lLoc("Isfahan", "Isfahan", "Isfahan", "Isfahán", "Ispahan", "אספהאן"),
              fact: lLoc("One of the world's largest Safavid plazas, lined with turquoise-domed mosques.", "Jeden z największych placów epoki Safawidów z turkusowymi kopułami.", "Einer der größten Safawiden-Plätze mit türkisfarbenen Kuppeln.", "Gran plaza safávida bordeada de mezquitas turquesas.", "Grande place safavide bordée de mosquées aux dômes turquoise.", "אחת הכיכרות הספאוויות הגדולות בעולם עם כיפות טורקיז.")),
        lmark("sukhothai", [.godlike], "Thailand", .asia, .historicCity, distinctCity: false,
              names: lLoc("Sukhothai Historical Park", "Park Historyczny Sukhothai", "Historischer Park Sukhothai", "Parque Histórico de Sukhothai", "Parc historique de Sukhothaï", "הפארק ההיסטורי סוקותאי"),
              city: lLoc("Northern Thailand", "Północna Tajlandia", "Nordthailand", "Norte de Tailandia", "Nord de la Thaïlande", "צפון תאילנד"),
              fact: lLoc("Lotus-filled moats and serene Buddha statues of Siam's first capital.", "Stawy lotosowe i posągi Buddy w pierwszej stolicy Syjamu.", "Lotusteiche und Buddha-Statuen in Siams erster Hauptstadt.", "Fosos de loto y estatuas de Buda en la primera capital siamesa.", "Douves fleuries et bouddhas de la première capitale du Siam.", "חפירים מלאי לוטוס ופסלי בודהה בבירתה הראשונה של סיאם."))
    ]

    // MARK: - 60. World Landmarks & Wonders Generator

    private func canAskLandmarkCity(for item: LandmarkItem) -> Bool {
        guard item.hasDistinctCity else { return false }
        let name = localizedLandmarkName(for: item).lowercased()
        let city = localizedLandmarkCity(for: item).lowercased()
        guard !city.isEmpty else { return false }
        return !name.contains(city)
    }

    func generateWorldLandmarks(level: GameLevel, maxTime: Double) -> Question {
        let pool = landmarksPool(for: level)
        let item = pool.randomElement() ?? Self.landmarkStorage[0]
        return makeLandmarkQuestion(from: item, level: level, maxTime: maxTime)
    }

    func makeLandmarkQuestion(from item: LandmarkItem, level: GameLevel, maxTime: Double) -> Question {
        let canCity = canAskLandmarkCity(for: item)
        let roll = Int.random(in: 0..<100)

        switch level {
        case .beginner:
            if canCity && roll < 35 {
                return makeLandmarkCityQuestion(for: item, maxTime: maxTime)
            } else {
                return makeLandmarkCountryQuestion(for: item, maxTime: maxTime)
            }
        case .easy:
            if canCity && roll < 25 {
                return makeLandmarkCityQuestion(for: item, maxTime: maxTime)
            } else if roll < 55 {
                return makeCountryToLandmarkQuestion(for: item, maxTime: maxTime)
            } else {
                return makeLandmarkCountryQuestion(for: item, maxTime: maxTime)
            }
        default:
            if roll < 34 {
                return makeLandmarkCountryQuestion(for: item, maxTime: maxTime)
            } else if canCity && roll < 52 {
                return makeLandmarkCityQuestion(for: item, maxTime: maxTime)
            } else if roll < 76 {
                return makeCountryToLandmarkQuestion(for: item, maxTime: maxTime)
            } else {
                return makeLandmarkMultiSelectQuestion(for: item, maxTime: maxTime)
            }
        }
    }

    private func makeLandmarkCountryQuestion(for item: LandmarkItem, maxTime: Double) -> Question {
        let correctCountry = localizedCountryName(for: item.country)
        let sameRegion = Self.landmarkStorage
            .filter { $0.country != item.country && $0.region == item.region }
            .shuffled()
            .map { localizedCountryName(for: $0.country) }
        let otherLandmarks = Self.landmarkStorage
            .filter { $0.country != item.country }
            .shuffled()
            .map { localizedCountryName(for: $0.country) }
        let fallback = allCountries
            .filter { $0 != item.country }
            .shuffled()
            .map { localizedCountryName(for: $0) }

        let options = makeStringOptions(correct: correctCountry, distractors: sameRegion + otherLandmarks + fallback)
        let correctIdx = options.firstIndex(of: correctCountry) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedLandmarkName(for: item),
            subtext: NSLocalizedString("prompt_lmark_country", comment: "Which country is this landmark in?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeLandmarkCityQuestion(for item: LandmarkItem, maxTime: Double) -> Question {
        let correctCity = localizedLandmarkCity(for: item)
        let correctEn = (item.cityOrArea["en"] ?? "").lowercased()
        let sameRegion = Self.landmarkStorage
            .filter {
                $0.key != item.key &&
                $0.hasDistinctCity &&
                $0.region == item.region &&
                ($0.cityOrArea["en"] ?? "").lowercased() != correctEn
            }
            .shuffled()
            .map { localizedLandmarkCity(for: $0) }
        let otherCities = Self.landmarkStorage
            .filter {
                $0.key != item.key &&
                $0.hasDistinctCity &&
                ($0.cityOrArea["en"] ?? "").lowercased() != correctEn
            }
            .shuffled()
            .map { localizedLandmarkCity(for: $0) }

        let options = makeStringOptions(correct: correctCity, distractors: sameRegion + otherCities)
        let correctIdx = options.firstIndex(of: correctCity) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedLandmarkName(for: item),
            subtext: NSLocalizedString("prompt_lmark_city", comment: "Which city or region is it located in?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeCountryToLandmarkQuestion(for item: LandmarkItem, maxTime: Double) -> Question {
        let correctName = localizedLandmarkName(for: item)
        let sameRegionKind = Self.landmarkStorage
            .filter { $0.country != item.country && $0.region == item.region && $0.kind == item.kind }
            .shuffled()
        let sameRegion = Self.landmarkStorage
            .filter { $0.country != item.country && $0.region == item.region }
            .shuffled()
        let fallback = Self.landmarkStorage
            .filter { $0.country != item.country }
            .shuffled()

        let distractors = (sameRegionKind + sameRegion + fallback).map { localizedLandmarkName(for: $0) }
        let options = makeStringOptions(correct: correctName, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctName) ?? 0

        return Question(
            itemKey: item.key,
            text: localizedCountryName(for: item.country),
            subtext: NSLocalizedString("prompt_lmark_in_country", comment: "Which landmark is in this country?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeLandmarkMultiSelectQuestion(for item: LandmarkItem, maxTime: Double) -> Question {
        let challenge: LandmarkChallenge
        if item.isNewSevenWonder == true && Bool.random() {
            challenge = .newSevenWonders
        } else {
            var candidates: [LandmarkChallenge] = [.byKind(item.kind)]
            if !item.regionAmbiguous {
                candidates.append(.byRegion(item.region))
            }
            challenge = candidates.randomElement() ?? .byKind(item.kind)
        }

        let matchingPool = Self.landmarkStorage
            .filter { $0.key != item.key && challenge.matches($0) == true }
            .shuffled()
        let nonMatchingPool = Self.landmarkStorage
            .filter { $0.key != item.key && challenge.matches($0) == false }
            .shuffled()

        let maxPossibleCorrect = min(4, 1 + matchingPool.count)
        let desiredCorrect = Array(1...max(1, maxPossibleCorrect)).randomElement() ?? 1

        var chosenCorrect: [LandmarkItem] = [item]
        var usedKeys = Set<String>([item.key])
        var usedLoc = Set<String>([localizedLandmarkName(for: item).lowercased()])

        for cand in matchingPool {
            if chosenCorrect.count >= desiredCorrect { break }
            let loc = localizedLandmarkName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenCorrect.append(cand)
            }
        }

        let neededDistractors = 4 - chosenCorrect.count
        var chosenDistractors: [LandmarkItem] = []
        for cand in nonMatchingPool {
            if chosenDistractors.count >= neededDistractors { break }
            let loc = localizedLandmarkName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenDistractors.append(cand)
            }
        }

        var combined: [(LandmarkItem, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { localizedLandmarkName(for: $0.0) }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: item.key,
            text: localizedLandmarkChallenge(for: challenge),
            subtext: NSLocalizedString("prompt_lmark_select_group", comment: "Select all matching landmarks"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
