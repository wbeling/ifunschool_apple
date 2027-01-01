import Foundation

// MARK: - World Peaks (110) & Mountain Ranges / Deserts (100 + 36 = 136)

enum GeoContinent: String, CaseIterable, Equatable {
    case asia
    case europe
    case northAmerica
    case southAmerica
    case africa
    case oceania
    case antarctica

    var names: [String: String] {
        switch self {
        case .asia:
            return ["en": "Asia", "pl": "Azja", "de": "Asien", "es": "Asia", "fr": "Asie", "he": "אסיה"]
        case .europe:
            return ["en": "Europe", "pl": "Europa", "de": "Europa", "es": "Europa", "fr": "Europe", "he": "אירופה"]
        case .northAmerica:
            return ["en": "North America", "pl": "Ameryka Północna", "de": "Nordamerika", "es": "América del Norte", "fr": "Amérique du Nord", "he": "אמריקה הצפונית"]
        case .southAmerica:
            return ["en": "South America", "pl": "Ameryka Południowa", "de": "Südamerika", "es": "América del Sur", "fr": "Amérique du Sud", "he": "אמריקה הדרומית"]
        case .africa:
            return ["en": "Africa", "pl": "Afryka", "de": "Afrika", "es": "África", "fr": "Afrique", "he": "אפריקה"]
        case .oceania:
            return ["en": "Oceania", "pl": "Oceania", "de": "Ozeanien", "es": "Oceanía", "fr": "Océanie", "he": "אוקיאניה"]
        case .antarctica:
            return ["en": "Antarctica", "pl": "Antarktyda", "de": "Antarktis", "es": "Antártida", "fr": "Antarctique", "he": "אנטארקטיקה"]
        }
    }
}

enum LandformKind: String, Equatable {
    case range
    case desert

    var titles: [String: String] {
        switch self {
        case .range:
            return ["en": "Mountain Range", "pl": "Pasmo górskie", "de": "Gebirge", "es": "Cordillera", "fr": "Chaîne de montagnes", "he": "רכס הרים"]
        case .desert:
            return ["en": "Desert", "pl": "Pustynia", "de": "Wüste", "es": "Desierto", "fr": "Désert", "he": "מדבר"]
        }
    }
}

struct WorldPeakItem {
    let key: String
    let names: [String: String]
    let elevationM: Int
    let countryEn: String
    let continent: GeoContinent
    let rangeEn: String
    let levels: Set<GameLevel>
}

struct RangeDesertItem {
    let key: String
    let kind: LandformKind
    let names: [String: String]
    let regionEn: String
    let continent: GeoContinent
    let levels: Set<GameLevel>
}

private func mdName(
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

private func mdPeak(
    _ key: String,
    _ en: String,
    _ elev: Int,
    _ country: String,
    _ cont: GeoContinent,
    _ range: String,
    _ lvls: Set<GameLevel>,
    pl: String? = nil,
    de: String? = nil,
    es: String? = nil,
    fr: String? = nil,
    he: String? = nil
) -> WorldPeakItem {
    WorldPeakItem(
        key: key,
        names: mdName(en, pl: pl, de: de, es: es, fr: fr, he: he),
        elevationM: elev,
        countryEn: country,
        continent: cont,
        rangeEn: range,
        levels: lvls
    )
}

private func mdForm(
    _ key: String,
    _ kind: LandformKind,
    _ en: String,
    _ region: String,
    _ cont: GeoContinent,
    _ lvls: Set<GameLevel>,
    pl: String? = nil,
    de: String? = nil,
    es: String? = nil,
    fr: String? = nil,
    he: String? = nil
) -> RangeDesertItem {
    RangeDesertItem(
        key: key,
        kind: kind,
        names: mdName(en, pl: pl, de: de, es: es, fr: fr, he: he),
        regionEn: region,
        continent: cont,
        levels: lvls
    )
}

// MARK: - QuestionGenerator Extension

extension QuestionGenerator {

    private func geoLangCode() -> String {
        let code = Locale.preferredLanguages.first?.lowercased() ?? "en"
        for lang in ["pl", "de", "es", "fr", "he", "en"] {
            if code.hasPrefix(lang) { return lang }
        }
        return "en"
    }

    private func geoLocalized(_ key: String, fallback: String) -> String {
        let v = NSLocalizedString(key, comment: "")
        return v != key ? v : fallback
    }

    private func geoFormat(_ key: String, fallback: String, _ args: CVarArg...) -> String {
        let template = geoLocalized(key, fallback: fallback)
        return String(format: template, arguments: args)
    }

    private func geoContinentName(_ continent: GeoContinent) -> String {
        let lang = geoLangCode()
        return continent.names[lang] ?? continent.names["en"] ?? continent.rawValue
    }

    func localizedLandformKind(_ kind: LandformKind) -> String {
        let lang = geoLangCode()
        return kind.titles[lang] ?? kind.titles["en"] ?? kind.rawValue
    }

    private func localizedGeoRegion(_ en: String) -> String {
        let lang = geoLangCode()
        if let dict = Self.geoRegionNames[en] {
            return dict[lang] ?? dict["en"] ?? en
        }
        return en
    }

    func localizedPeakName(for item: WorldPeakItem) -> String {
        let lang = geoLangCode()
        return item.names[lang] ?? item.names["en"] ?? item.key
    }

    func localizedPeakRegion(for item: WorldPeakItem) -> String {
        localizedGeoRegion(item.countryEn)
    }

    func localizedPeakDetails(for item: WorldPeakItem) -> [String] {
        [
            "\(item.elevationM) m",
            localizedGeoRegion(item.rangeEn),
            geoContinentName(item.continent)
        ]
    }

    func localizedRangeDesertName(for item: RangeDesertItem) -> String {
        let lang = geoLangCode()
        return item.names[lang] ?? item.names["en"] ?? item.key
    }

    func localizedRangeDesertRegion(for item: RangeDesertItem) -> String {
        localizedGeoRegion(item.regionEn)
    }

    func localizedRangeDesertDetails(for item: RangeDesertItem) -> [String] {
        [
            localizedLandformKind(item.kind),
            geoContinentName(item.continent)
        ]
    }

    // Shared 6-language translation table for countries, regions & ranges referenced on cards
    private static let geoRegionNames: [String: [String: String]] = [
        "Nepal / China": mdName("Nepal / China", pl: "Nepal / Chiny", de: "Nepal / China", es: "Nepal / China", fr: "Népal / Chine", he: "נפאל / סין"),
        "Pakistan / China": mdName("Pakistan / China", pl: "Pakistan / Chiny", de: "Pakistan / China", es: "Pakistán / China", fr: "Pakistan / Chine", he: "פקיסטן / סין"),
        "India / Nepal": mdName("India / Nepal", pl: "Indie / Nepal", de: "Indien / Nepal", es: "India / Nepal", fr: "Inde / Népal", he: "הודו / נפאל"),
        "Nepal": mdName("Nepal", pl: "Nepal", de: "Nepal", es: "Nepal", fr: "Népal", he: "נפאל"),
        "Pakistan": mdName("Pakistan", pl: "Pakistan", de: "Pakistan", es: "Pakistán", fr: "Pakistan", he: "פקיסטן"),
        "China": mdName("China", pl: "Chiny", de: "China", es: "China", fr: "Chine", he: "סין"),
        "India": mdName("India", pl: "Indie", de: "Indien", es: "India", fr: "Inde", he: "הודו"),
        "Tajikistan": mdName("Tajikistan", pl: "Tadżykistan", de: "Tadschikistan", es: "Tayikistán", fr: "Tadjikistan", he: "טג׳יקיסטן"),
        "Kyrgyzstan / China": mdName("Kyrgyzstan / China", pl: "Kirgistan / Chiny", de: "Kirgisistan / China", es: "Kirguistán / China", fr: "Kirghizistan / Chine", he: "קירגיזסטן / סין"),
        "Kyrgyzstan / Tajikistan": mdName("Kyrgyzstan / Tajikistan", pl: "Kirgistan / Tadżykistan", de: "Kirgisistan / Tadschikistan", es: "Kirguistán / Tayikistán", fr: "Kirghizistan / Tadjikistan", he: "קירגיזסטן / טג׳יקיסטן"),
        "Iran": mdName("Iran", pl: "Iran", de: "Iran", es: "Irán", fr: "Iran", he: "איראן"),
        "Turkey": mdName("Turkey", pl: "Turcja", de: "Türkei", es: "Turquía", fr: "Turquie", he: "טורקיה"),
        "Russia": mdName("Russia", pl: "Rosja", de: "Russland", es: "Rusia", fr: "Russie", he: "רוסיה"),
        "Kazakhstan / Russia": mdName("Kazakhstan / Russia", pl: "Kazachstan / Rosja", de: "Kasachstan / Russland", es: "Kazajistán / Rusia", fr: "Kazakhstan / Russie", he: "קזחסטן / רוסיה"),
        "Malaysia": mdName("Malaysia", pl: "Malezja", de: "Malaysia", es: "Malasia", fr: "Malaisie", he: "מלזיה"),
        "Taiwan": mdName("Taiwan", pl: "Tajwan", de: "Taiwan", es: "Taiwán", fr: "Taïwan", he: "טאיוואן"),
        "Indonesia": mdName("Indonesia", pl: "Indonezja", de: "Indonesien", es: "Indonesia", fr: "Indonésie", he: "אינדונזיה"),
        "Japan": mdName("Japan", pl: "Japonia", de: "Japan", es: "Japón", fr: "Japon", he: "יפן"),
        "Philippines": mdName("Philippines", pl: "Filipiny", de: "Philippinen", es: "Filipinas", fr: "Philippines", he: "פיליפינים"),
        "South Korea": mdName("South Korea", pl: "Korea Południowa", de: "Südkorea", es: "Corea del Sur", fr: "Corée du Sud", he: "דרום קוריאה"),
        "Georgia": mdName("Georgia", pl: "Gruzja", de: "Georgien", es: "Georgia", fr: "Géorgie", he: "גאורגיה"),
        "Georgia / Russia": mdName("Georgia / Russia", pl: "Gruzja / Rosja", de: "Georgien / Russland", es: "Georgia / Rusia", fr: "Géorgie / Russie", he: "גאורגיה / רוסיה"),
        "France / Italy": mdName("France / Italy", pl: "Francja / Włochy", de: "Frankreich / Italien", es: "Francia / Italia", fr: "France / Italie", he: "צרפת / איטליה"),
        "Switzerland / Italy": mdName("Switzerland / Italy", pl: "Szwajcaria / Włochy", de: "Schweiz / Italien", es: "Suiza / Italia", fr: "Suisse / Italie", he: "שווייץ / איטליה"),
        "Switzerland": mdName("Switzerland", pl: "Szwajcaria", de: "Schweiz", es: "Suiza", fr: "Suisse", he: "שווייץ"),
        "Austria": mdName("Austria", pl: "Austria", de: "Österreich", es: "Austria", fr: "Autriche", he: "אוסטריה"),
        "Spain": mdName("Spain", pl: "Hiszpania", de: "Spanien", es: "España", fr: "Espagne", he: "ספרד"),
        "Italy": mdName("Italy", pl: "Włochy", de: "Italien", es: "Italia", fr: "Italie", he: "איטליה"),
        "Germany": mdName("Germany", pl: "Niemcy", de: "Deutschland", es: "Alemania", fr: "Allemagne", he: "גרמניה"),
        "Bulgaria": mdName("Bulgaria", pl: "Bułgaria", de: "Bulgarien", es: "Bulgaria", fr: "Bulgarie", he: "בולגריה"),
        "Greece": mdName("Greece", pl: "Grecja", de: "Griechenland", es: "Grecia", fr: "Grèce", he: "יוון"),
        "Slovenia": mdName("Slovenia", pl: "Słowenia", de: "Slowenien", es: "Eslovenia", fr: "Slovénie", he: "סלובניה"),
        "Slovakia": mdName("Slovakia", pl: "Słowacja", de: "Slowakei", es: "Eslovaquia", fr: "Slovaquie", he: "סלובקיה"),
        "Romania": mdName("Romania", pl: "Rumunia", de: "Rumänien", es: "Rumanía", fr: "Roumanie", he: "רומניה"),
        "Poland / Slovakia": mdName("Poland / Slovakia", pl: "Polska / Słowacja", de: "Polen / Slowakei", es: "Polonia / Eslovaquia", fr: "Pologne / Slovaquie", he: "פולין / סלובקיה"),
        "Poland / Czechia": mdName("Poland / Czechia", pl: "Polska / Czechy", de: "Polen / Tschechien", es: "Polonia / Chequia", fr: "Pologne / Tchéquie", he: "פולין / צ׳כיה"),
        "Norway": mdName("Norway", pl: "Norwegia", de: "Norwegen", es: "Noruega", fr: "Norvège", he: "נורווגיה"),
        "Iceland": mdName("Iceland", pl: "Islandia", de: "Island", es: "Islandia", fr: "Islande", he: "איסלנד"),
        "Sweden": mdName("Sweden", pl: "Szwecja", de: "Schweden", es: "Suecia", fr: "Suède", he: "שוודיה"),
        "United Kingdom": mdName("United Kingdom", pl: "Wielka Brytania", de: "Vereinigtes Königreich", es: "Reino Unido", fr: "Royaume-Uni", he: "בריטניה"),
        "United States": mdName("United States", pl: "Stany Zjednoczone", de: "USA", es: "Estados Unidos", fr: "États-Unis", he: "ארצות הברית"),
        "Canada": mdName("Canada", pl: "Kanada", de: "Kanada", es: "Canadá", fr: "Canada", he: "קנדה"),
        "USA / Canada": mdName("USA / Canada", pl: "USA / Kanada", de: "USA / Kanada", es: "EE. UU. / Canadá", fr: "États-Unis / Canada", he: "ארה״ב / קנדה"),
        "Mexico": mdName("Mexico", pl: "Meksyk", de: "Mexiko", es: "México", fr: "Mexique", he: "מקסיקו"),
        "Guatemala": mdName("Guatemala", pl: "Gwatemala", de: "Guatemala", es: "Guatemala", fr: "Guatemala", he: "גואטמלה"),
        "Argentina": mdName("Argentina", pl: "Argentyna", de: "Argentinien", es: "Argentina", fr: "Argentine", he: "ארגנטינה"),
        "Argentina / Chile": mdName("Argentina / Chile", pl: "Argentyna / Chile", de: "Argentinien / Chile", es: "Argentina / Chile", fr: "Argentine / Chili", he: "ארגנטינה / צ׳ילה"),
        "Chile": mdName("Chile", pl: "Chile", de: "Chile", es: "Chile", fr: "Chili", he: "צ׳ילה"),
        "Peru": mdName("Peru", pl: "Peru", de: "Peru", es: "Perú", fr: "Pérou", he: "פרו"),
        "Bolivia": mdName("Bolivia", pl: "Boliwia", de: "Bolivien", es: "Bolivia", fr: "Bolivie", he: "בוליביה"),
        "Ecuador": mdName("Ecuador", pl: "Ekwador", de: "Ecuador", es: "Ecuador", fr: "Équateur", he: "אקוודור"),
        "Colombia": mdName("Colombia", pl: "Kolumbia", de: "Kolumbien", es: "Colombia", fr: "Colombie", he: "קולומביה"),
        "Brazil": mdName("Brazil", pl: "Brazylia", de: "Brasilien", es: "Brasil", fr: "Brésil", he: "ברזיל"),
        "Venezuela / Guyana": mdName("Venezuela / Guyana", pl: "Wenezuela / Gujana", de: "Venezuela / Guyana", es: "Venezuela / Guyana", fr: "Venezuela / Guyana", he: "ונצואלה / גיאנה"),
        "Tanzania": mdName("Tanzania", pl: "Tanzania", de: "Tansania", es: "Tanzania", fr: "Tanzanie", he: "טנזניה"),
        "Kenya": mdName("Kenya", pl: "Kenia", de: "Kenia", es: "Kenia", fr: "Kenya", he: "קניה"),
        "Uganda / DR Congo": mdName("Uganda / DR Congo", pl: "Uganda / DR Konga", de: "Uganda / DR Kongo", es: "Uganda / RD Congo", fr: "Ouganda / RD Congo", he: "אוגנדה / קונגו"),
        "Ethiopia": mdName("Ethiopia", pl: "Etiopia", de: "Äthiopien", es: "Etiopía", fr: "Éthiopie", he: "אתיופיה"),
        "Rwanda / DR Congo": mdName("Rwanda / DR Congo", pl: "Rwanda / DR Konga", de: "Ruanda / DR Kongo", es: "Ruanda / RD Congo", fr: "Rwanda / RD Congo", he: "רואנדה / קונגו"),
        "Morocco": mdName("Morocco", pl: "Maroko", de: "Marokko", es: "Marruecos", fr: "Maroc", he: "מרוקו"),
        "Cameroon": mdName("Cameroon", pl: "Kamerun", de: "Kamerun", es: "Camerún", fr: "Cameroun", he: "קמרון"),
        "Chad": mdName("Chad", pl: "Czad", de: "Tschad", es: "Chad", fr: "Tchad", he: "צ׳אד"),
        "South Africa": mdName("South Africa", pl: "RPA", de: "Südafrika", es: "Sudáfrica", fr: "Afrique du Sud", he: "דרום אפריקה"),
        "Antarctica": mdName("Antarctica", pl: "Antarktyda", de: "Antarktis", es: "Antártida", fr: "Antarctique", he: "אנטארקטיקה"),
        "Papua New Guinea": mdName("Papua New Guinea", pl: "Papua-Nowa Gwinea", de: "Papua-Neuguinea", es: "Papua Nueva Guinea", fr: "Papouasie-Nouvelle-Guinée", he: "פפואה גינאה החדשה"),
        "New Zealand": mdName("New Zealand", pl: "Nowa Zelandia", de: "Neuseeland", es: "Nueva Zelanda", fr: "Nouvelle-Zélande", he: "ניו זילנד"),
        "Australia": mdName("Australia", pl: "Australia", de: "Australien", es: "Australia", fr: "Australie", he: "אוסטרליה"),
        "France / Switzerland / Italy": mdName("France / Switzerland / Italy", pl: "Francja / Szwajcaria / Włochy", de: "Frankreich / Schweiz / Italien", es: "Francia / Suiza / Italia", fr: "France / Suisse / Italie", he: "צרפת / שווייץ / איטליה"),
        "France / Spain": mdName("France / Spain", pl: "Francja / Hiszpania", de: "Frankreich / Spanien", es: "Francia / España", fr: "France / Espagne", he: "צרפת / ספרד"),
        "Central & Eastern Europe": mdName("Central & Eastern Europe", pl: "Europa Środkowo-Wschodnia", de: "Mittel- & Osteuropa", es: "Europa Central y Oriental", fr: "Europe centrale et orientale", he: "מרכז ומזרח אירופה"),
        "Northern Italy": mdName("Northern Italy", pl: "Północne Włochy", de: "Norditalien", es: "Norte de Italia", fr: "Nord de l’Italie", he: "צפון איטליה"),
        "Scotland (UK)": mdName("Scotland (UK)", pl: "Szkocja (Wlk. Brytania)", de: "Schottland (UK)", es: "Escocia (RU)", fr: "Écosse (RU)", he: "סקוטלנד (בריטניה)"),
        "Norway / Sweden": mdName("Norway / Sweden", pl: "Norwegia / Szwecja", de: "Norwegen / Schweden", es: "Noruega / Suecia", fr: "Norvège / Suède", he: "נורווגיה / שוודיה"),
        "Bulgaria / Serbia": mdName("Bulgaria / Serbia", pl: "Bułgaria / Serbia", de: "Bulgarien / Serbien", es: "Bulgaria / Serbia", fr: "Bulgarie / Serbie", he: "בולגריה / סרביה"),
        "Balkans": mdName("Balkans", pl: "Bałkany", de: "Balkan", es: "Balcanes", fr: "Balkans", he: "הבלקן"),
        "Poland / Czechia / Germany": mdName("Poland / Czechia / Germany", pl: "Polska / Czechy / Niemcy", de: "Polen / Tschechien / Deutschland", es: "Polonia / Chequia / Alemania", fr: "Pologne / Tchéquie / Allemagne", he: "פולין / צ׳כיה / גרמניה"),
        "Germany / Czechia": mdName("Germany / Czechia", pl: "Niemcy / Czechy", de: "Deutschland / Tschechien", es: "Alemania / Chequia", fr: "Allemagne / Tchéquie", he: "גרמניה / צ׳כיה"),
        "France": mdName("France", pl: "Francja", de: "Frankreich", es: "Francia", fr: "France", he: "צרפת"),
        "France / Switzerland": mdName("France / Switzerland", pl: "Francja / Szwajcaria", de: "Frankreich / Schweiz", es: "Francia / Suiza", fr: "France / Suisse", he: "צרפת / שווייץ"),
        "Greece / Albania": mdName("Greece / Albania", pl: "Grecja / Albania", de: "Griechenland / Albanien", es: "Grecia / Albania", fr: "Grèce / Albanie", he: "יוון / אלבניה"),
        "Bulgaria / Greece": mdName("Bulgaria / Greece", pl: "Bułgaria / Grecja", de: "Bulgarien / Griechenland", es: "Bulgaria / Grecia", fr: "Bulgarie / Grèce", he: "בולגריה / יוון"),
        "Poland / Slovakia / Ukraine": mdName("Poland / Slovakia / Ukraine", pl: "Polska / Słowacja / Ukraina", de: "Polen / Slowakei / Ukraine", es: "Polonia / Eslovaquia / Ucrania", fr: "Pologne / Slovaquie / Ukraine", he: "פולין / סלובקיה / אוקראינה"),
        "Asia (Multiple)": mdName("South Asia (Himalayas)", pl: "Azja Południowa", de: "Südasien", es: "Asia del Sur", fr: "Asie du Sud", he: "דרום אסיה"),
        "Pakistan / India / China": mdName("Pakistan / India / China", pl: "Pakistan / Indie / Chiny", de: "Pakistan / Indien / China", es: "Pakistán / India / China", fr: "Pakistan / Inde / Chine", he: "פקיסטן / הודו / סין"),
        "Afghanistan / Pakistan": mdName("Afghanistan / Pakistan", pl: "Afganistan / Pakistan", de: "Afghanistan / Pakistan", es: "Afganistán / Pakistán", fr: "Afghanistan / Pakistan", he: "אפגניסטן / פקיסטן"),
        "Central Asia": mdName("Central Asia", pl: "Azja Środkowa", de: "Zentralasien", es: "Asia Central", fr: "Asie centrale", he: "מרכז אסיה"),
        "Russia / Mongolia / China": mdName("Russia / Mongolia / China", pl: "Rosja / Mongolia / Chiny", de: "Russland / Mongolei / China", es: "Rusia / Mongolia / China", fr: "Russie / Mongolie / Chine", he: "רוסיה / מונגוליה / סין"),
        "Iran / Iraq / Turkey": mdName("Iran / Iraq / Turkey", pl: "Iran / Irak / Turcja", de: "Iran / Irak / Türkei", es: "Irán / Irak / Turquía", fr: "Iran / Irak / Turquie", he: "איראן / עיראק / טורקיה"),
        "China / North Korea": mdName("China / North Korea", pl: "Chiny / Korea Płn.", de: "China / Nordkorea", es: "China / Corea del Norte", fr: "Chine / Corée du Nord", he: "סין / קוריאה הצפונית"),
        "Vietnam / Laos": mdName("Vietnam / Laos", pl: "Wietnam / Laos", de: "Vietnam / Laos", es: "Vietnam / Laos", fr: "Vietnam / Laos", he: "וייטנאם / לאוס"),
        "Russia / Mongolia": mdName("Russia / Mongolia", pl: "Rosja / Mongolia", de: "Russland / Mongolei", es: "Rusia / Mongolia", fr: "Russie / Mongolie", he: "רוסיה / מונגוליה"),
        "Costa Rica / Panama": mdName("Costa Rica / Panama", pl: "Kostaryka / Panama", de: "Costa Rica / Panama", es: "Costa Rica / Panamá", fr: "Costa Rica / Panama", he: "קוסטה ריקה / פנמה"),
        "Andes (South America)": mdName("South America (7 countries)", pl: "Ameryka Płd. (7 krajów)", de: "Südamerika (7 Länder)", es: "Sudamérica (7 países)", fr: "Amérique du Sud (7 pays)", he: "דרום אמריקה (7 מדינות)"),
        "Northern South America": mdName("Venezuela / Guyana / Brazil", pl: "Wenezuela / Gujana / Brazylia", de: "Venezuela / Guyana / Brasilien", es: "Venezuela / Guyana / Brasil", fr: "Venezuela / Guyana / Brésil", he: "ונצואלה / גיאנה / ברזיל"),
        "Morocco / Algeria / Tunisia": mdName("Morocco / Algeria / Tunisia", pl: "Maroko / Algieria / Tunezja", de: "Marokko / Algerien / Tunesien", es: "Marruecos / Argelia / Túnez", fr: "Maroc / Algérie / Tunisie", he: "מרוקו / אלג׳יריה / תוניסיה"),
        "Algeria": mdName("Algeria", pl: "Algieria", de: "Algerien", es: "Argelia", fr: "Algérie", he: "אלג׳יריה"),
        "Chad / Libya": mdName("Chad / Libya", pl: "Czad / Libia", de: "Tschad / Libyen", es: "Chad / Libia", fr: "Tchad / Libye", he: "צ׳אד / לוב"),
        "Sudan": mdName("Sudan", pl: "Sudan", de: "Sudan", es: "Sudán", fr: "Soudan", he: "סודאן"),
        "North Africa": mdName("North Africa", pl: "Afryka Północna", de: "Nordafrika", es: "Norte de África", fr: "Afrique du Nord", he: "צפון אפריקה"),
        "Botswana / Namibia / S. Africa": mdName("Botswana / Namibia / S. Africa", pl: "Botswana / Namibia / RPA", de: "Botswana / Namibia / Südafrika", es: "Botsuana / Namibia / Sudáfrica", fr: "Botswana / Namibie / Afrique du Sud", he: "בוצוואנה / נמיביה / דרא״פ"),
        "Namibia": mdName("Namibia", pl: "Namibia", de: "Namibia", es: "Namibia", fr: "Namibie", he: "נמיביה"),
        "Libya": mdName("Libya", pl: "Libia", de: "Libyen", es: "Libia", fr: "Libye", he: "לוב"),
        "Egypt / Sudan": mdName("Egypt / Sudan", pl: "Egipt / Sudan", de: "Ägypten / Sudan", es: "Egipto / Sudán", fr: "Égypte / Soudan", he: "מצרים / סודאן"),
        "Egypt": mdName("Egypt", pl: "Egipt", de: "Ägypten", es: "Egipto", fr: "Égypte", he: "מצרים"),
        "Arabian Peninsula": mdName("Arabian Peninsula", pl: "Półwysep Arabski", de: "Arabische Halbinsel", es: "Península Arábiga", fr: "Péninsule arabique", he: "חצי האי ערב"),
        "Saudi Arabia / Oman / Yemen": mdName("Saudi Arabia / Oman / Yemen", pl: "Arabia Saud. / Oman / Jemen", de: "Saudi-Arabien / Oman / Jemen", es: "Arabia Saudita / Omán / Yemen", fr: "Arabie saoudite / Oman / Yémen", he: "ערב הסעודית / עומאן / תימן"),
        "Syria / Jordan / Iraq": mdName("Syria / Jordan / Iraq", pl: "Syria / Jordania / Irak", de: "Syrien / Jordanien / Irak", es: "Siria / Jordania / Irak", fr: "Syrie / Jordanie / Irak", he: "סוריה / ירדן / עיראק"),
        "Israel": mdName("Israel", pl: "Izrael", de: "Israel", es: "Israel", fr: "Israël", he: "ישראל"),
        "Israel / Palestine": mdName("Israel / West Bank", pl: "Izrael / Judea", de: "Israel / Judäa", es: "Israel / Judea", fr: "Israël / Judée", he: "ישראל / מדבר יהודה"),
        "Mongolia / China": mdName("Mongolia / China", pl: "Mongolia / Chiny", de: "Mongolei / China", es: "Mongolia / China", fr: "Mongolie / Chine", he: "מונגוליה / סין"),
        "India / Pakistan": mdName("India / Pakistan", pl: "Indie / Pakistan", de: "Indien / Pakistan", es: "India / Pakistán", fr: "Inde / Pakistan", he: "הודו / פקיסטן"),
        "Turkmenistan": mdName("Turkmenistan", pl: "Turkmenistan", de: "Turkmenistan", es: "Turkmenistán", fr: "Turkménistan", he: "טורקמניסטן"),
        "Kazakhstan / Uzbekistan": mdName("Kazakhstan / Uzbekistan", pl: "Kazachstan / Uzbekistan", de: "Kasachstan / Usbekistan", es: "Kazajistán / Uzbekistán", fr: "Kazakhstan / Ouzbékistan", he: "קזחסטן / אוזבקיסטן"),
        "Afghanistan": mdName("Afghanistan", pl: "Afganistan", de: "Afghanistan", es: "Afganistán", fr: "Afghanistan", he: "אפגניסטן"),
        "USA / Mexico": mdName("USA / Mexico", pl: "USA / Meksyk", de: "USA / Mexiko", es: "EE. UU. / México", fr: "États-Unis / Mexique", he: "ארה״ב / מקסיקו"),
        "Arctic": mdName("Arctic (Polar)", pl: "Arktyka", de: "Arktis", es: "Ártico", fr: "Arctique", he: "האזור הארקטי"),
        // Ranges used in peak details
        "Himalayas": mdName("Himalayas", pl: "Himalaje", de: "Himalaya", es: "Himalaya", fr: "Himalaya", he: "הרי ההימלאיה"),
        "Karakoram": mdName("Karakoram", pl: "Karakorum", de: "Karakorum", es: "Karakórum", fr: "Karakoram", he: "קארקורם"),
        "Kunlun": mdName("Kunlun Mountains", pl: "Góry Kunlun", de: "Kunlun", es: "Kunlun", fr: "Kunlun", he: "הרי קונלון"),
        "Pamirs": mdName("Pamir Mountains", pl: "Pamir", de: "Pamir", es: "Pamir", fr: "Pamir", he: "הרי פמיר"),
        "Tian Shan": mdName("Tian Shan", pl: "Tienszan", de: "Tianshan", es: "Tian Shan", fr: "Tian Shan", he: "טיאן שאן"),
        "Alborz": mdName("Alborz", pl: "Elburs", de: "Elburs", es: "Elburz", fr: "Elbourz", he: "הרי אלבורז"),
        "Armenian Highlands": mdName("Armenian Highlands", pl: "Wyżyna Armeńska", de: "Armenisches Hochland", es: "Altiplano Armenio", fr: "Haut-plateau arménien", he: "רמת ארמניה"),
        "Kamchatka": mdName("Kamchatka Range", pl: "Kamczatka", de: "Kamtschatka", es: "Kamchatka", fr: "Kamtchatka", he: "קמצ׳טקה"),
        "Altai": mdName("Altai Mountains", pl: "Ałtaj", de: "Altai", es: "Altái", fr: "Altaï", he: "הרי אלטאי"),
        "Crocker Range": mdName("Crocker Range", pl: "Góry Crockera", de: "Crocker Range", es: "Cordillera Crocker", fr: "Chaîne Crocker", he: "רכס קרוקר"),
        "Yushan Range": mdName("Yushan Range", pl: "Góry Yushan", de: "Yushan-Gebirge", es: "Cordillera Yushan", fr: "Chaîne Yushan", he: "רכס יו-שאן"),
        "Barisan": mdName("Barisan Mountains", pl: "Góry Barisan", de: "Barisangebirge", es: "Montes Barisán", fr: "Monts Barisan", he: "הרי באריסאן"),
        "Volcanic Arc": mdName("Volcanic Arc", pl: "Łuk wulkaniczny", de: "Vulkanbogen", es: "Arco volcánico", fr: "Arc volcanique", he: "קשת געשית"),
        "Caucasus": mdName("Caucasus Mountains", pl: "Kaukaz", de: "Kaukasus", es: "Cáucaso", fr: "Caucase", he: "הרי הקווקז"),
        "Alps": mdName("Alps", pl: "Alpy", de: "Alpen", es: "Alpes", fr: "Alpes", he: "הרי האלפים"),
        "Dolomites": mdName("Dolomites", pl: "Dolomity", de: "Dolomiten", es: "Dolomitas", fr: "Dolomites", he: "הדולומיטים"),
        "Pyrenees": mdName("Pyrenees", pl: "Pireneje", de: "Pyrenäen", es: "Pirineos", fr: "Pyrénées", he: "הרי הפירנאים"),
        "Sierra Nevada (Spain)": mdName("Sierra Nevada (Spain)", pl: "Sierra Nevada (Hiszpania)", de: "Sierra Nevada (Spanien)", es: "Sierra Nevada", fr: "Sierra Nevada", he: "סיירה נבדה (ספרד)"),
        "Rila": mdName("Rila Mountains", pl: "Riła", de: "Rila", es: "Rila", fr: "Rila", he: "הרי רילה"),
        "Olympus": mdName("Mount Olympus Massif", pl: "Masyw Olimpu", de: "Olymp-Massiv", es: "Macizo del Olimpo", fr: "Massif de l’Olympe", he: "אולימפוס"),
        "Julian Alps": mdName("Julian Alps", pl: "Alpy Julijskie", de: "Julische Alpen", es: "Alpes Julianos", fr: "Alpes juliennes", he: "האלפים היוליאניים"),
        "Tatras": mdName("Tatra Mountains", pl: "Tatry", de: "Tatra", es: "Tatras", fr: "Tatras", he: "הרי הטטרה"),
        "Carpathians": mdName("Carpathians", pl: "Karpaty", de: "Karpaten", es: "Cárpatos", fr: "Carpates", he: "הקרפטים"),
        "Scandes": mdName("Scandinavian Mountains", pl: "Góry Skandynawskie", de: "Skanden", es: "Montes Escandinavos", fr: "Scandes", he: "הרי סקנדינביה"),
        "Sudetes": mdName("Sudetes", pl: "Sudety", de: "Sudeten", es: "Sudetes", fr: "Sudètes", he: "הסודטים"),
        "Grampians": mdName("Grampian Mountains", pl: "Grampiany", de: "Grampians", es: "Montes Grampianos", fr: "Monts Grampians", he: "הרי גרמפיאן"),
        "Apennines": mdName("Apennines", pl: "Apeniny", de: "Apennin", es: "Apeninos", fr: "Apennins", he: "האפנינים"),
        "Canary Islands": mdName("Canary Islands", pl: "Wyspy Kanaryjskie", de: "Kanarische Inseln", es: "Islas Canarias", fr: "Îles Canaries", he: "האיים הקנריים"),
        "Vatnajökull": mdName("Öræfajökull", pl: "Öræfajökull", de: "Öræfajökull", es: "Öræfajökull", fr: "Öræfajökull", he: "אורייפיוקול"),
        "Alaska Range": mdName("Alaska Range", pl: "Góry Alaska", de: "Alaskakette", es: "Cordillera de Alaska", fr: "Chaîne d’Alaska", he: "רכס אלסקה"),
        "Saint Elias": mdName("Saint Elias Mountains", pl: "Góry św. Eliasza", de: "Eliaskette", es: "Montañas San Elías", fr: "Chaîne Saint-Élie", he: "הרי סנט אליאס"),
        "Trans-Mexican Belt": mdName("Trans-Mexican Volcanic Belt", pl: "Kordyliera Wulkaniczna", de: "Sierra Volcánica", es: "Eje Neovolcánico", fr: "Axe néovolcanique", he: "החגורה הגעשית המקסיקנית"),
        "Sierra Nevada (US)": mdName("Sierra Nevada (US)", pl: "Sierra Nevada (USA)", de: "Sierra Nevada (USA)", es: "Sierra Nevada (EE. UU.)", fr: "Sierra Nevada (É.-U.)", he: "סיירה נבדה (ארה״ב)"),
        "Rockies": mdName("Rocky Mountains", pl: "Góry Skaliste", de: "Rocky Mountains", es: "Montañas Rocosas", fr: "Montagnes Rocheuses", he: "הרי הרוקי"),
        "Cascades": mdName("Cascade Range", pl: "Góry Kaskadowe", de: "Kaskadenkette", es: "Cordillera de las Cascadas", fr: "Chaîne des Cascades", he: "רכס קסקייד"),
        "Sierra Madre": mdName("Sierra Madre de Chiapas", pl: "Sierra Madre", de: "Sierra Madre", es: "Sierra Madre", fr: "Sierra Madre", he: "סיירה מדרה"),
        "Hawaii": mdName("Hawaiian Islands", pl: "Hawaje", de: "Hawaii", es: "Hawái", fr: "Hawaï", he: "הוואי"),
        "Appalachians": mdName("Appalachian Mountains", pl: "Appalachy", de: "Appalachen", es: "Apalaches", fr: "Appalaches", he: "הרי האפלצ׳ים"),
        "Andes": mdName("Andes", pl: "Andy", de: "Anden", es: "Andes", fr: "Andes", he: "הרי האנדים"),
        "Sierra Nevada de Santa Marta": mdName("Sierra Nevada de Santa Marta", pl: "Sierra Nevada de Santa Marta", de: "Sierra Nevada de Santa Marta", es: "Sierra Nevada de Santa Marta", fr: "Sierra Nevada de Santa Marta", he: "סיירה נבדה דה סנטה מרתה"),
        "Guiana Highlands": mdName("Guiana Highlands", pl: "Wyżyna Gujańska", de: "Bergland von Guayana", es: "Escudo Guayanés", fr: "Plateau des Guyanes", he: "רמת גיאנה"),
        "East African Rift": mdName("East African Rift", pl: "Wielki Rów Wschodni", de: "Ostafrikanischer Graben", es: "Rift de África Oriental", fr: "Rift est-africain", he: "השבר הסורי-אפריקאי"),
        "Rwenzori": mdName("Rwenzori Mountains", pl: "Góry Księżycowe (Rwenzori)", de: "Ruwenzori", es: "Montes Rwenzori", fr: "Rwenzori", he: "הרי רוונזורי"),
        "Simien": mdName("Simien Mountains", pl: "Góry Semien", de: "Semien-Gebirge", es: "Montañas Simien", fr: "Monts Simien", he: "הרי סמיין"),
        "Virunga": mdName("Virunga Mountains", pl: "Góry Wirunga", de: "Virunga-Vulkane", es: "Montañas Virunga", fr: "Monts Virunga", he: "הרי וירונגה"),
        "Atlas": mdName("Atlas Mountains", pl: "Atlas", de: "Atlasgebirge", es: "Cordillera del Atlas", fr: "Massif de l’Atlas", he: "הרי האטלס"),
        "Tibesti": mdName("Tibesti Mountains", pl: "Tibesti", de: "Tibesti", es: "Tibesti", fr: "Tibesti", he: "הרי טיבסטי"),
        "Cape Fold": mdName("Cape Fold Belt", pl: "Góry Przylądkowe", de: "Kap-Faltengürtel", es: "Cinturón del Cabo", fr: "Ceinture du Cap", he: "רכס הכף"),
        "Ellsworth": mdName("Ellsworth Mountains", pl: "Góry Ellswortha", de: "Ellsworthgebirge", es: "Montes Ellsworth", fr: "Monts Ellsworth", he: "הרי אלזוורת׳"),
        "Sudirman": mdName("Sudirman Range", pl: "Góry Sudirman", de: "Sudirmangebirge", es: "Cordillera Sudirman", fr: "Chaîne Sudirman", he: "רכס סודירמן"),
        "Bismarck": mdName("Bismarck Range", pl: "Góry Bismarcka", de: "Bismarckgebirge", es: "Cordillera Bismarck", fr: "Chaîne Bismarck", he: "רכס ביסמרק"),
        "Southern Alps": mdName("Southern Alps", pl: "Alpy Południowe", de: "Neuseeländische Alpen", es: "Alpes Neozelandeses", fr: "Alpes du Sud", he: "האלפים הדרומיים"),
        "Snowy Mountains": mdName("Snowy Mountains", pl: "Góry Śnieżne", de: "Snowy Mountains", es: "Montañas Nevadas", fr: "Snowy Mountains", he: "הרי השלג"),
        "Transantarctic": mdName("Transantarctic Mountains", pl: "Góry Transantarktyczne", de: "Transantarktisches Gebirge", es: "Montes Transantárticos", fr: "Chaîne Transantarctique", he: "ההרים הטרנס-אנטארקטיים")
    ]

    // MARK: - Game 70: 110 Iconic World Peaks

    private static let worldPeaksCatalog: [WorldPeakItem] = [
        // 14 Eight-Thousanders (14)
        mdPeak("pk_everest", "Mount Everest", 8849, "Nepal / China", .asia, "Himalayas", [.beginner, .easy], pl: "Mount Everest (Czomolungma)", he: "אוורסט"),
        mdPeak("pk_k2", "K2", 8611, "Pakistan / China", .asia, "Karakoram", [.beginner, .easy], he: "K2"),
        mdPeak("pk_kangchenjunga", "Kangchenjunga", 8586, "India / Nepal", .asia, "Himalayas", [.hard, .godlike], pl: "Kanczendzonga"),
        mdPeak("pk_lhotse", "Lhotse", 8516, "Nepal / China", .asia, "Himalayas", [.hard, .godlike]),
        mdPeak("pk_makalu", "Makalu", 8485, "Nepal / China", .asia, "Himalayas", [.hard, .godlike]),
        mdPeak("pk_cho_oyu", "Cho Oyu", 8188, "Nepal / China", .asia, "Himalayas", [.ultimate, .godlike], pl: "Czo Oju"),
        mdPeak("pk_dhaulagiri", "Dhaulagiri I", 8167, "Nepal", .asia, "Himalayas", [.ultimate, .godlike]),
        mdPeak("pk_manaslu", "Manaslu", 8163, "Nepal", .asia, "Himalayas", [.ultimate, .godlike]),
        mdPeak("pk_nanga_parbat", "Nanga Parbat", 8126, "Pakistan", .asia, "Himalayas", [.hard, .ultimate, .godlike]),
        mdPeak("pk_annapurna", "Annapurna I", 8091, "Nepal", .asia, "Himalayas", [.medium, .hard, .godlike]),
        mdPeak("pk_gasherbrum1", "Gasherbrum I", 8080, "Pakistan / China", .asia, "Karakoram", [.godlike]),
        mdPeak("pk_broad_peak", "Broad Peak", 8051, "Pakistan / China", .asia, "Karakoram", [.ultimate, .godlike]),
        mdPeak("pk_gasherbrum2", "Gasherbrum II", 8035, "Pakistan / China", .asia, "Karakoram", [.godlike]),
        mdPeak("pk_shishapangma", "Shishapangma", 8027, "China", .asia, "Himalayas", [.godlike]),

        // Other Famous Asian Peaks (19)
        mdPeak("pk_nanda_devi", "Nanda Devi", 7816, "India", .asia, "Himalayas", [.ultimate]),
        mdPeak("pk_rakaposhi", "Rakaposhi", 7788, "Pakistan", .asia, "Karakoram", [.godlike]),
        mdPeak("pk_kongur", "Kongur Tagh", 7649, "China", .asia, "Kunlun", [.godlike]),
        mdPeak("pk_muztagh_ata", "Muztagh Ata", 7509, "China", .asia, "Pamirs", [.godlike]),
        mdPeak("pk_ismail_samani", "Ismail Samani Peak", 7495, "Tajikistan", .asia, "Pamirs", [.ultimate, .godlike]),
        mdPeak("pk_jengish_chokusu", "Jengish Chokusu", 7439, "Kyrgyzstan / China", .asia, "Tian Shan", [.godlike]),
        mdPeak("pk_lenin_peak", "Lenin Peak", 7134, "Kyrgyzstan / Tajikistan", .asia, "Pamirs", [.ultimate]),
        mdPeak("pk_ama_dablam", "Ama Dablam", 6812, "Nepal", .asia, "Himalayas", [.hard]),
        mdPeak("pk_kailash", "Mount Kailash", 6638, "China", .asia, "Himalayas", [.medium, .hard]),
        mdPeak("pk_damavand", "Mount Damavand", 5609, "Iran", .asia, "Alborz", [.hard]),
        mdPeak("pk_ararat", "Mount Ararat", 5137, "Turkey", .asia, "Armenian Highlands", [.medium, .hard], pl: "Ararat", he: "אררט"),
        mdPeak("pk_klyuchevskaya", "Klyuchevskaya Sopka", 4754, "Russia", .asia, "Kamchatka", [.ultimate]),
        mdPeak("pk_belukha", "Belukha Mountain", 4506, "Kazakhstan / Russia", .asia, "Altai", [.ultimate]),
        mdPeak("pk_kinabalu", "Mount Kinabalu", 4095, "Malaysia", .asia, "Crocker Range", [.medium]),
        mdPeak("pk_yu_shan", "Yu Shan (Jade Mountain)", 3952, "Taiwan", .asia, "Yushan Range", [.ultimate]),
        mdPeak("pk_kerinci", "Mount Kerinci", 3805, "Indonesia", .asia, "Barisan", [.godlike]),
        mdPeak("pk_fuji", "Mount Fuji", 3776, "Japan", .asia, "Volcanic Arc", [.beginner, .easy], pl: "Fudżi", de: "Fuji", es: "Monte Fuji", fr: "Mont Fuji", he: "פוג׳י"),
        mdPeak("pk_apo", "Mount Apo", 2954, "Philippines", .asia, "Volcanic Arc", [.ultimate]),
        mdPeak("pk_hallasan", "Hallasan", 1947, "South Korea", .asia, "Volcanic Arc", [.hard]),

        // European Peaks (28)
        mdPeak("pk_elbrus", "Mount Elbrus", 5642, "Russia", .europe, "Caucasus", [.beginner, .easy], pl: "Elbrus", he: "אלברוס"),
        mdPeak("pk_shkhara", "Shkhara", 5193, "Georgia / Russia", .europe, "Caucasus", [.ultimate, .godlike]),
        mdPeak("pk_kazbek", "Mount Kazbek", 5054, "Georgia / Russia", .europe, "Caucasus", [.hard]),
        mdPeak("pk_mont_blanc", "Mont Blanc", 4808, "France / Italy", .europe, "Alps", [.beginner, .easy], he: "מון בלאן"),
        mdPeak("pk_monte_rosa", "Monte Rosa (Dufourspitze)", 4634, "Switzerland / Italy", .europe, "Alps", [.medium, .hard]),
        mdPeak("pk_dom", "Dom", 4545, "Switzerland", .europe, "Alps", [.ultimate, .godlike]),
        mdPeak("pk_matterhorn", "Matterhorn", 4478, "Switzerland / Italy", .europe, "Alps", [.beginner, .easy], fr: "Cervin", he: "מטרהורן"),
        mdPeak("pk_jungfrau", "Jungfrau", 4158, "Switzerland", .europe, "Alps", [.medium]),
        mdPeak("pk_eiger", "Eiger", 3967, "Switzerland", .europe, "Alps", [.medium]),
        mdPeak("pk_grossglockner", "Grossglockner", 3798, "Austria", .europe, "Alps", [.medium]),
        mdPeak("pk_teide", "Mount Teide", 3715, "Spain", .europe, "Canary Islands", [.medium, .hard]),
        mdPeak("pk_mulhacen", "Mulhacén", 3479, "Spain", .europe, "Sierra Nevada (Spain)", [.hard]),
        mdPeak("pk_aneto", "Aneto", 3404, "Spain", .europe, "Pyrenees", [.ultimate]),
        mdPeak("pk_etna", "Mount Etna", 3357, "Italy", .europe, "Apennines", [.beginner, .easy], pl: "Etna", de: "Ätna", he: "אטנה"),
        mdPeak("pk_marmolada", "Marmolada", 3343, "Italy", .europe, "Dolomites", [.hard]),
        mdPeak("pk_zugspitze", "Zugspitze", 2962, "Germany", .europe, "Alps", [.medium]),
        mdPeak("pk_musala", "Musala", 2925, "Bulgaria", .europe, "Rila", [.hard]),
        mdPeak("pk_olympus", "Mount Olympus", 2917, "Greece", .europe, "Olympus", [.beginner, .easy, .medium], pl: "Olimp", de: "Olymp", es: "Monte Olimpo", fr: "Mont Olympe", he: "אולימפוס"),
        mdPeak("pk_triglav", "Triglav", 2864, "Slovenia", .europe, "Julian Alps", [.hard]),
        mdPeak("pk_gerlach", "Gerlachovský štít", 2655, "Slovakia", .europe, "Tatras", [.medium, .hard], pl: "Gerlach"),
        mdPeak("pk_moldoveanu", "Moldoveanu", 2544, "Romania", .europe, "Carpathians", [.ultimate]),
        mdPeak("pk_rysy", "Rysy", 2499, "Poland / Slovakia", .europe, "Tatras", [.beginner, .easy, .medium]),
        mdPeak("pk_galdhopiggen", "Galdhøpiggen", 2469, "Norway", .europe, "Scandes", [.hard]),
        mdPeak("pk_hvannadalshnjukur", "Hvannadalshnjúkur", 2110, "Iceland", .europe, "Vatnajökull", [.godlike]),
        mdPeak("pk_kebnekaise", "Kebnekaise", 2096, "Sweden", .europe, "Scandes", [.ultimate]),
        mdPeak("pk_sniezka", "Śnieżka", 1603, "Poland / Czechia", .europe, "Sudetes", [.easy]),
        mdPeak("pk_ben_nevis", "Ben Nevis", 1345, "United Kingdom", .europe, "Grampians", [.beginner, .easy, .medium]),
        mdPeak("pk_vesuvius", "Mount Vesuvius", 1281, "Italy", .europe, "Apennines", [.beginner, .easy], pl: "Wezuwiusz", de: "Vesuv", es: "Vesubio", fr: "Vésuve", he: "וזוב"),

        // North & Central American Peaks (19)
        mdPeak("pk_denali", "Denali", 6190, "United States", .northAmerica, "Alaska Range", [.beginner, .easy], he: "דנאלי"),
        mdPeak("pk_logan", "Mount Logan", 5959, "Canada", .northAmerica, "Saint Elias", [.medium, .hard]),
        mdPeak("pk_orizaba", "Pico de Orizaba", 5636, "Mexico", .northAmerica, "Trans-Mexican Belt", [.hard, .ultimate]),
        mdPeak("pk_st_elias", "Mount Saint Elias", 5489, "USA / Canada", .northAmerica, "Saint Elias", [.ultimate]),
        mdPeak("pk_popocatepetl", "Popocatépetl", 5426, "Mexico", .northAmerica, "Trans-Mexican Belt", [.beginner, .easy, .medium]),
        mdPeak("pk_iztaccihuatl", "Iztaccíhuatl", 5230, "Mexico", .northAmerica, "Trans-Mexican Belt", [.ultimate]),
        mdPeak("pk_whitney", "Mount Whitney", 4421, "United States", .northAmerica, "Sierra Nevada (US)", [.beginner, .easy, .medium]),
        mdPeak("pk_elbert", "Mount Elbert", 4401, "United States", .northAmerica, "Rockies", [.hard]),
        mdPeak("pk_rainier", "Mount Rainier", 4392, "United States", .northAmerica, "Cascades", [.beginner, .easy, .medium]),
        mdPeak("pk_shasta", "Mount Shasta", 4322, "United States", .northAmerica, "Cascades", [.medium]),
        mdPeak("pk_pikes_peak", "Pikes Peak", 4302, "United States", .northAmerica, "Rockies", [.medium]),
        mdPeak("pk_tajumulco", "Volcán Tajumulco", 4220, "Guatemala", .northAmerica, "Sierra Madre", [.ultimate]),
        mdPeak("pk_mauna_kea", "Mauna Kea", 4207, "United States", .northAmerica, "Hawaii", [.beginner, .easy]),
        mdPeak("pk_grand_teton", "Grand Teton", 4199, "United States", .northAmerica, "Rockies", [.medium]),
        mdPeak("pk_mauna_loa", "Mauna Loa", 4169, "United States", .northAmerica, "Hawaii", [.medium]),
        mdPeak("pk_robson", "Mount Robson", 3954, "Canada", .northAmerica, "Rockies", [.ultimate]),
        mdPeak("pk_hood", "Mount Hood", 3429, "United States", .northAmerica, "Cascades", [.easy]),
        mdPeak("pk_st_helens", "Mount St. Helens", 2549, "United States", .northAmerica, "Cascades", [.beginner, .easy]),
        mdPeak("pk_washington", "Mount Washington", 1917, "United States", .northAmerica, "Appalachians", [.hard]),

        // South American Peaks (13)
        mdPeak("pk_aconcagua", "Aconcagua", 6961, "Argentina", .southAmerica, "Andes", [.beginner, .easy], he: "אקונקגווה"),
        mdPeak("pk_ojos", "Ojos del Salado", 6893, "Argentina / Chile", .southAmerica, "Andes", [.ultimate, .godlike]),
        mdPeak("pk_pissis", "Monte Pissis", 6793, "Argentina", .southAmerica, "Andes", [.godlike]),
        mdPeak("pk_huascaran", "Huascarán", 6768, "Peru", .southAmerica, "Andes", [.hard, .ultimate]),
        mdPeak("pk_sajama", "Nevado Sajama", 6542, "Bolivia", .southAmerica, "Andes", [.ultimate]),
        mdPeak("pk_illimani", "Illimani", 6438, "Bolivia", .southAmerica, "Andes", [.hard]),
        mdPeak("pk_chimborazo", "Chimborazo", 6263, "Ecuador", .southAmerica, "Andes", [.medium, .hard]),
        mdPeak("pk_alpamayo", "Alpamayo", 5947, "Peru", .southAmerica, "Andes", [.godlike]),
        mdPeak("pk_cotopaxi", "Cotopaxi", 5897, "Ecuador", .southAmerica, "Andes", [.medium]),
        mdPeak("pk_cristobal_colon", "Pico Cristóbal Colón", 5730, "Colombia", .southAmerica, "Sierra Nevada de Santa Marta", [.ultimate]),
        mdPeak("pk_fitz_roy", "Cerro Fitz Roy", 3405, "Argentina / Chile", .southAmerica, "Andes", [.medium, .hard]),
        mdPeak("pk_neblina", "Pico da Neblina", 2995, "Brazil", .southAmerica, "Guiana Highlands", [.hard]),
        mdPeak("pk_roraima", "Mount Roraima", 2810, "Venezuela / Guyana", .southAmerica, "Guiana Highlands", [.medium]),

        // African Peaks (10)
        mdPeak("pk_kilimanjaro", "Mount Kilimanjaro", 5895, "Tanzania", .africa, "East African Rift", [.beginner, .easy], pl: "Kilimandżaro", de: "Kilimandscharo", fr: "Kilimandjaro", he: "קילימנג׳רו"),
        mdPeak("pk_mount_kenya", "Mount Kenya", 5199, "Kenya", .africa, "East African Rift", [.medium, .hard]),
        mdPeak("pk_stanley", "Mount Stanley", 5109, "Uganda / DR Congo", .africa, "Rwenzori", [.hard, .ultimate]),
        mdPeak("pk_meru", "Mount Meru", 4562, "Tanzania", .africa, "East African Rift", [.ultimate]),
        mdPeak("pk_ras_dashen", "Ras Dashen", 4550, "Ethiopia", .africa, "Simien", [.ultimate, .godlike]),
        mdPeak("pk_karisimbi", "Mount Karisimbi", 4507, "Rwanda / DR Congo", .africa, "Virunga", [.godlike]),
        mdPeak("pk_toubkal", "Toubkal", 4167, "Morocco", .africa, "Atlas", [.hard]),
        mdPeak("pk_cameroon", "Mount Cameroon", 4040, "Cameroon", .africa, "East African Rift", [.ultimate]),
        mdPeak("pk_emi_koussi", "Emi Koussi", 3445, "Chad", .africa, "Tibesti", [.godlike]),
        mdPeak("pk_table_mountain", "Table Mountain", 1085, "South Africa", .africa, "Cape Fold", [.beginner, .easy], pl: "Góra Stołowa", de: "Tafelberg", es: "Montaña de la Mesa", fr: "Montagne de la Table", he: "הר השולחן"),

        // Oceania & Antarctica Peaks (7)
        mdPeak("pk_vinson", "Vinson Massif", 4892, "Antarctica", .antarctica, "Ellsworth", [.beginner, .easy], pl: "Masyw Vinsona"),
        mdPeak("pk_puncak_jaya", "Puncak Jaya", 4884, "Indonesia", .oceania, "Sudirman", [.medium, .hard]),
        mdPeak("pk_wilhelm", "Mount Wilhelm", 4509, "Papua New Guinea", .oceania, "Bismarck", [.ultimate]),
        mdPeak("pk_sidley", "Mount Sidley", 4285, "Antarctica", .antarctica, "Ellsworth", [.godlike]),
        mdPeak("pk_erebus", "Mount Erebus", 3794, "Antarctica", .antarctica, "Transantarctic", [.hard]),
        mdPeak("pk_mount_cook", "Aoraki / Mount Cook", 3724, "New Zealand", .oceania, "Southern Alps", [.medium]),
        mdPeak("pk_kosciuszko", "Mount Kosciuszko", 2228, "Australia", .oceania, "Snowy Mountains", [.beginner, .easy], pl: "Góra Kościuszki")
    ]

    // MARK: - Game 71: 100 Mountain Ranges + 36 Deserts = 136 Items

    private static let rangesDesertsCatalog: [RangeDesertItem] = [
        // ── Europe Ranges (28) ───────────────────────────────────────────────
        mdForm("rg_alps", .range, "Alps", "France / Switzerland / Italy", .europe, [.beginner, .easy], pl: "Alpy", de: "Alpen", es: "Alpes", fr: "Alpes", he: "הרי האלפים"),
        mdForm("rg_pyrenees", .range, "Pyrenees", "France / Spain", .europe, [.beginner, .easy], pl: "Pireneje", de: "Pyrenäen", es: "Pirineos", fr: "Pyrénées", he: "הרי הפירנאים"),
        mdForm("rg_carpathians", .range, "Carpathians", "Central & Eastern Europe", .europe, [.beginner, .easy, .medium], pl: "Karpaty", de: "Karpaten", es: "Cárpatos", fr: "Carpates", he: "הקרפטים"),
        mdForm("rg_tatras", .range, "Tatra Mountains", "Poland / Slovakia", .europe, [.beginner, .easy, .medium], pl: "Tatry", de: "Tatra", es: "Tatras", fr: "Tatras", he: "הרי הטטרה"),
        mdForm("rg_dolomites", .range, "Dolomites", "Northern Italy", .europe, [.beginner, .easy, .medium], pl: "Dolomity", de: "Dolomiten", es: "Dolomitas", fr: "Dolomites", he: "הדולומיטים"),
        mdForm("rg_apennines", .range, "Apennines", "Italy", .europe, [.medium], pl: "Apeniny", de: "Apennin", es: "Apeninos", fr: "Apennins", he: "האפנינים"),
        mdForm("rg_pennines", .range, "Pennines", "United Kingdom", .europe, [.hard]),
        mdForm("rg_scottish_highlands", .range, "Scottish Highlands", "Scotland (UK)", .europe, [.easy]),
        mdForm("rg_scandes", .range, "Scandinavian Mountains", "Norway / Sweden", .europe, [.medium], pl: "Góry Skandynawskie", de: "Skanden"),
        mdForm("rg_urals", .range, "Ural Mountains", "Russia", .europe, [.beginner, .easy], pl: "Ural", de: "Ural", es: "Urales", fr: "Oural", he: "הרי אורל"),
        mdForm("rg_caucasus", .range, "Caucasus Mountains", "Georgia / Russia", .europe, [.medium], pl: "Kaukaz", de: "Kaukasus", es: "Cáucaso", fr: "Caucase", he: "הרי הקווקז"),
        mdForm("rg_balkan_mts", .range, "Balkan Mountains", "Bulgaria / Serbia", .europe, [.hard], pl: "Bałkany (Stara Płanina)"),
        mdForm("rg_dinaric_alps", .range, "Dinaric Alps", "Balkans", .europe, [.hard], pl: "Góry Dynarskie"),
        mdForm("rg_sudetes", .range, "Sudetes", "Poland / Czechia / Germany", .europe, [.easy, .medium], pl: "Sudety"),
        mdForm("rg_ore_mts", .range, "Ore Mountains", "Germany / Czechia", .europe, [.ultimate], pl: "Rudawy", de: "Erzgebirge"),
        mdForm("rg_black_forest", .range, "Black Forest", "Germany", .europe, [.easy], pl: "Schwarzwald", de: "Schwarzwald", es: "Selva Negra", fr: "Forêt-Noire", he: "היער השחור"),
        mdForm("rg_vosges", .range, "Vosges", "France", .europe, [.ultimate], pl: "Wogezy", de: "Vogesen"),
        mdForm("rg_massif_central", .range, "Massif Central", "France", .europe, [.hard], pl: "Masyw Centralny"),
        mdForm("rg_jura", .range, "Jura Mountains", "France / Switzerland", .europe, [.hard], pl: "Jura"),
        mdForm("rg_sierra_nevada_es", .range, "Sierra Nevada (Spain)", "Spain", .europe, [.medium]),
        mdForm("rg_cantabrian", .range, "Cantabrian Mountains", "Spain", .europe, [.ultimate], pl: "Góry Kantabryjskie"),
        mdForm("rg_pindus", .range, "Pindus Mountains", "Greece / Albania", .europe, [.ultimate]),
        mdForm("rg_rhodope", .range, "Rhodope Mountains", "Bulgaria / Greece", .europe, [.godlike], pl: "Rodopy"),
        mdForm("rg_harz", .range, "Harz Mountains", "Germany", .europe, [.ultimate]),
        mdForm("rg_grampians", .range, "Grampian Mountains", "Scotland (UK)", .europe, [.hard]),
        mdForm("rg_beskids", .range, "Beskids", "Poland / Slovakia", .europe, [.hard], pl: "Beskidy"),
        mdForm("rg_bieszczady", .range, "Bieszczady", "Poland / Slovakia / Ukraine", .europe, [.hard]),
        mdForm("rg_iberian_system", .range, "Iberian System", "Spain", .europe, [.godlike], es: "Sistema Ibérico"),

        // ── Asia Ranges (26) ─────────────────────────────────────────────────
        mdForm("rg_himalayas", .range, "Himalayas", "Asia (Multiple)", .asia, [.beginner, .easy], pl: "Himalaje", de: "Himalaya", es: "Himalaya", fr: "Himalaya", he: "הרי ההימלאיה"),
        mdForm("rg_karakoram", .range, "Karakoram", "Pakistan / India / China", .asia, [.medium, .hard], pl: "Karakorum"),
        mdForm("rg_hindu_kush", .range, "Hindu Kush", "Afghanistan / Pakistan", .asia, [.hard], pl: "Hindukusz"),
        mdForm("rg_pamir", .range, "Pamir Mountains", "Central Asia", .asia, [.hard, .ultimate], pl: "Pamir"),
        mdForm("rg_tian_shan", .range, "Tian Shan", "Central Asia", .asia, [.hard, .ultimate], pl: "Tienszan"),
        mdForm("rg_kunlun", .range, "Kunlun Mountains", "China", .asia, [.ultimate]),
        mdForm("rg_altai", .range, "Altai Mountains", "Russia / Mongolia / China", .asia, [.hard], pl: "Ałtaj"),
        mdForm("rg_zagros", .range, "Zagros Mountains", "Iran / Iraq / Turkey", .asia, [.hard]),
        mdForm("rg_taurus", .range, "Taurus Mountains", "Turkey", .asia, [.hard]),
        mdForm("rg_pontic", .range, "Pontic Mountains", "Turkey", .asia, [.ultimate]),
        mdForm("rg_alborz", .range, "Alborz Mountains", "Iran", .asia, [.ultimate], pl: "Elburs"),
        mdForm("rg_western_ghats", .range, "Western Ghats", "India", .asia, [.medium, .hard], pl: "Ghaty Zachodnie"),
        mdForm("rg_eastern_ghats", .range, "Eastern Ghats", "India", .asia, [.ultimate], pl: "Ghaty Wschodnie"),
        mdForm("rg_aravalli", .range, "Aravalli Range", "India", .asia, [.godlike]),
        mdForm("rg_vindhya", .range, "Vindhya Range", "India", .asia, [.godlike]),
        mdForm("rg_japanese_alps", .range, "Japanese Alps", "Japan", .asia, [.medium], pl: "Alpy Japońskie"),
        mdForm("rg_verkhoyansk", .range, "Verkhoyansk Range", "Russia", .asia, [.ultimate, .godlike], pl: "Góry Wierchojańskie"),
        mdForm("rg_stanovoy", .range, "Stanovoy Range", "Russia", .asia, [.godlike]),
        mdForm("rg_sayan", .range, "Sayan Mountains", "Russia / Mongolia", .asia, [.godlike], pl: "Sajany"),
        mdForm("rg_hengduan", .range, "Hengduan Mountains", "China", .asia, [.godlike]),
        mdForm("rg_qinling", .range, "Qinling Mountains", "China", .asia, [.godlike]),
        mdForm("rg_changbai", .range, "Changbai Mountains", "China / North Korea", .asia, [.ultimate]),
        mdForm("rg_annamite", .range, "Annamite Range", "Vietnam / Laos", .asia, [.godlike]),
        mdForm("rg_barisan", .range, "Barisan Mountains", "Indonesia", .asia, [.godlike]),
        mdForm("rg_sudirman", .range, "Sudirman Range", "Indonesia", .asia, [.godlike]),
        mdForm("rg_chersky", .range, "Chersky Range", "Russia", .asia, [.godlike]),

        // ── North & Central America Ranges (18) ──────────────────────────────
        mdForm("rg_rockies", .range, "Rocky Mountains", "USA / Canada", .northAmerica, [.beginner, .easy], pl: "Góry Skaliste", es: "Montañas Rocosas", fr: "Montagnes Rocheuses", he: "הרי הרוקי"),
        mdForm("rg_sierra_nevada_us", .range, "Sierra Nevada (US)", "United States", .northAmerica, [.beginner, .easy, .medium]),
        mdForm("rg_cascades", .range, "Cascade Range", "USA / Canada", .northAmerica, [.medium], pl: "Góry Kaskadowe"),
        mdForm("rg_appalachians", .range, "Appalachian Mountains", "United States", .northAmerica, [.beginner, .easy], pl: "Appalachy", he: "הרי האפלצ׳ים"),
        mdForm("rg_coast_mts", .range, "Coast Mountains", "Canada", .northAmerica, [.hard]),
        mdForm("rg_brooks", .range, "Brooks Range", "United States", .northAmerica, [.ultimate]),
        mdForm("rg_alaska_range", .range, "Alaska Range", "United States", .northAmerica, [.medium]),
        mdForm("rg_sierra_madre_occ", .range, "Sierra Madre Occidental", "Mexico", .northAmerica, [.hard]),
        mdForm("rg_sierra_madre_ori", .range, "Sierra Madre Oriental", "Mexico", .northAmerica, [.ultimate]),
        mdForm("rg_sierra_madre_sur", .range, "Sierra Madre del Sur", "Mexico", .northAmerica, [.godlike]),
        mdForm("rg_blue_ridge", .range, "Blue Ridge Mountains", "United States", .northAmerica, [.medium]),
        mdForm("rg_adirondacks", .range, "Adirondack Mountains", "United States", .northAmerica, [.hard]),
        mdForm("rg_catskills", .range, "Catskill Mountains", "United States", .northAmerica, [.ultimate]),
        mdForm("rg_ozarks", .range, "Ozark Mountains", "United States", .northAmerica, [.hard]),
        mdForm("rg_black_hills", .range, "Black Hills", "United States", .northAmerica, [.medium]),
        mdForm("rg_wasatch", .range, "Wasatch Range", "United States", .northAmerica, [.ultimate]),
        mdForm("rg_laurentians", .range, "Laurentian Mountains", "Canada", .northAmerica, [.godlike]),
        mdForm("rg_talamanca", .range, "Cordillera de Talamanca", "Costa Rica / Panama", .northAmerica, [.godlike]),

        // ── South America Ranges (8) ─────────────────────────────────────────
        mdForm("rg_andes", .range, "Andes", "Andes (South America)", .southAmerica, [.beginner, .easy], pl: "Andy", de: "Anden", fr: "Andes", he: "הרי האנדים"),
        mdForm("rg_cordillera_blanca", .range, "Cordillera Blanca", "Peru", .southAmerica, [.ultimate]),
        mdForm("rg_cordillera_real", .range, "Cordillera Real", "Bolivia", .southAmerica, [.godlike]),
        mdForm("rg_santa_marta", .range, "Sierra Nevada de Santa Marta", "Colombia", .southAmerica, [.ultimate]),
        mdForm("rg_serra_do_mar", .range, "Serra do Mar", "Brazil", .southAmerica, [.godlike]),
        mdForm("rg_mantiqueira", .range, "Serra da Mantiqueira", "Brazil", .southAmerica, [.godlike]),
        mdForm("rg_guiana_highlands", .range, "Guiana Highlands", "Northern South America", .southAmerica, [.medium, .hard], pl: "Wyżyna Gujańska"),
        mdForm("rg_brazilian_highlands", .range, "Brazilian Highlands", "Brazil", .southAmerica, [.hard], pl: "Wyżyna Brazylijska"),

        // ── Africa Ranges (10) ───────────────────────────────────────────────
        mdForm("rg_atlas", .range, "Atlas Mountains", "Morocco / Algeria / Tunisia", .africa, [.beginner, .easy], pl: "Atlas", de: "Atlasgebirge", he: "הרי האטלס"),
        mdForm("rg_drakensberg", .range, "Drakensberg", "South Africa", .africa, [.medium, .hard], pl: "Góry Smocze"),
        mdForm("rg_ethiopian_highlands", .range, "Ethiopian Highlands", "Ethiopia", .africa, [.medium], pl: "Wyżyna Abisyńska"),
        mdForm("rg_rwenzori", .range, "Rwenzori Mountains", "Uganda / DR Congo", .africa, [.ultimate]),
        mdForm("rg_virunga", .range, "Virunga Mountains", "Rwanda / DR Congo", .africa, [.ultimate]),
        mdForm("rg_hoggar", .range, "Hoggar Mountains", "Algeria", .africa, [.godlike]),
        mdForm("rg_tibesti", .range, "Tibesti Mountains", "Chad / Libya", .africa, [.ultimate, .godlike]),
        mdForm("rg_rif", .range, "Rif Mountains", "Morocco", .africa, [.hard]),
        mdForm("rg_simien", .range, "Simien Mountains", "Ethiopia", .africa, [.godlike]),
        mdForm("rg_marrah", .range, "Marrah Mountains", "Sudan", .africa, [.godlike]),

        // ── Oceania & Antarctica Ranges (10) ─────────────────────────────────
        mdForm("rg_great_dividing", .range, "Great Dividing Range", "Australia", .oceania, [.medium], pl: "Wielkie Góry Wododziałowe"),
        mdForm("rg_southern_alps", .range, "Southern Alps (NZ)", "New Zealand", .oceania, [.beginner, .easy, .medium], pl: "Alpy Południowe"),
        mdForm("rg_snowy_mts", .range, "Snowy Mountains", "Australia", .oceania, [.hard], pl: "Góry Śnieżne"),
        mdForm("rg_blue_mts", .range, "Blue Mountains (Australia)", "Australia", .oceania, [.medium]),
        mdForm("rg_flinders", .range, "Flinders Ranges", "Australia", .oceania, [.ultimate]),
        mdForm("rg_macdonnell", .range, "MacDonnell Ranges", "Australia", .oceania, [.godlike]),
        mdForm("rg_owen_stanley", .range, "Owen Stanley Range", "Papua New Guinea", .oceania, [.godlike]),
        mdForm("rg_transantarctic", .range, "Transantarctic Mountains", "Antarctica", .antarctica, [.hard], pl: "Góry Transantarktyczne"),
        mdForm("rg_ellsworth", .range, "Ellsworth Mountains", "Antarctica", .antarctica, [.godlike]),
        mdForm("rg_prince_charles", .range, "Prince Charles Mountains", "Antarctica", .antarctica, [.godlike]),

        // ── Deserts (36) ─────────────────────────────────────────────────────
        // Africa (8)
        mdForm("ds_sahara", .desert, "Sahara", "North Africa", .africa, [.beginner, .easy], he: "סהרה"),
        mdForm("ds_kalahari", .desert, "Kalahari Desert", "Botswana / Namibia / S. Africa", .africa, [.beginner, .easy], pl: "Kalahari", he: "קלהארי"),
        mdForm("ds_namib", .desert, "Namib Desert", "Namibia", .africa, [.beginner, .easy, .medium], pl: "Namib", he: "נמיב"),
        mdForm("ds_libyan", .desert, "Libyan Desert", "Libya", .africa, [.hard], pl: "Pustynia Libijska"),
        mdForm("ds_nubian", .desert, "Nubian Desert", "Egypt / Sudan", .africa, [.hard], pl: "Pustynia Nubijska"),
        mdForm("ds_danakil", .desert, "Danakil Desert", "Ethiopia", .africa, [.ultimate, .godlike]),
        mdForm("ds_white_desert", .desert, "White Desert", "Egypt", .africa, [.ultimate], pl: "Biała Pustynia"),
        mdForm("ds_sinai", .desert, "Sinai Desert", "Egypt", .africa, [.medium], pl: "Synaj", he: "מדבר סיני"),

        // Asia & Middle East (13)
        mdForm("ds_arabian", .desert, "Arabian Desert", "Arabian Peninsula", .asia, [.beginner, .easy], pl: "Pustynia Arabska", he: "המדבר הערבי"),
        mdForm("ds_rub_al_khali", .desert, "Rub' al Khali", "Saudi Arabia / Oman / Yemen", .asia, [.medium, .hard]),
        mdForm("ds_syrian", .desert, "Syrian Desert", "Syria / Jordan / Iraq", .asia, [.hard], pl: "Pustynia Syryjska"),
        mdForm("ds_negev", .desert, "Negev Desert", "Israel", .asia, [.medium], pl: "Negew", he: "הנגב"),
        mdForm("ds_judean", .desert, "Judean Desert", "Israel / Palestine", .asia, [.hard], pl: "Pustynia Judzka", he: "מדבר יהודה"),
        mdForm("ds_dasht_kavir", .desert, "Dasht-e Kavir", "Iran", .asia, [.ultimate, .godlike]),
        mdForm("ds_dasht_lut", .desert, "Dasht-e Lut", "Iran", .asia, [.ultimate, .godlike]),
        mdForm("ds_gobi", .desert, "Gobi Desert", "Mongolia / China", .asia, [.beginner, .easy], pl: "Gobi", he: "גובי"),
        mdForm("ds_taklamakan", .desert, "Taklamakan Desert", "China", .asia, [.medium, .hard], pl: "Takla Makan"),
        mdForm("ds_thar", .desert, "Thar Desert", "India / Pakistan", .asia, [.medium], pl: "Thar"),
        mdForm("ds_karakum", .desert, "Karakum Desert", "Turkmenistan", .asia, [.hard, .ultimate], pl: "Kara-kum"),
        mdForm("ds_kyzylkum", .desert, "Kyzylkum Desert", "Kazakhstan / Uzbekistan", .asia, [.ultimate, .godlike], pl: "Kyzyl-kum"),
        mdForm("ds_registan", .desert, "Registan Desert", "Afghanistan", .asia, [.godlike]),

        // Americas (8)
        mdForm("ds_atacama", .desert, "Atacama Desert", "Chile", .southAmerica, [.beginner, .easy], pl: "Atakama", he: "אטקמה"),
        mdForm("ds_patagonian", .desert, "Patagonian Desert", "Argentina", .southAmerica, [.medium, .hard], pl: "Pustynia Patagońska"),
        mdForm("ds_mojave", .desert, "Mojave Desert", "United States", .northAmerica, [.beginner, .easy, .medium], pl: "Mojave", he: "מוהאבי"),
        mdForm("ds_sonoran", .desert, "Sonoran Desert", "USA / Mexico", .northAmerica, [.hard], pl: "Sonora"),
        mdForm("ds_chihuahuan", .desert, "Chihuahuan Desert", "USA / Mexico", .northAmerica, [.ultimate]),
        mdForm("ds_great_basin", .desert, "Great Basin Desert", "United States", .northAmerica, [.hard]),
        mdForm("ds_painted", .desert, "Painted Desert", "United States", .northAmerica, [.ultimate]),
        mdForm("ds_sechura", .desert, "Sechura Desert", "Peru", .southAmerica, [.godlike]),

        // Oceania & Polar (7)
        mdForm("ds_great_victoria", .desert, "Great Victoria Desert", "Australia", .oceania, [.medium], pl: "Wielka Pustynia Wiktorii"),
        mdForm("ds_great_sandy", .desert, "Great Sandy Desert", "Australia", .oceania, [.hard], pl: "Wielka Pustynia Piaszczysta"),
        mdForm("ds_gibson", .desert, "Gibson Desert", "Australia", .oceania, [.ultimate]),
        mdForm("ds_simpson", .desert, "Simpson Desert", "Australia", .oceania, [.ultimate, .godlike]),
        mdForm("ds_tanami", .desert, "Tanami Desert", "Australia", .oceania, [.godlike]),
        mdForm("ds_antarctic", .desert, "Antarctic Polar Desert", "Antarctica", .antarctica, [.beginner, .easy], pl: "Pustynia Antarktyczna"),
        mdForm("ds_arctic", .desert, "Arctic Polar Desert", "Arctic", .northAmerica, [.beginner, .easy, .medium], pl: "Pustynia Arktyczna")
    ]

    // MARK: - Pools & Generators

    var allWorldPeakItems: [WorldPeakItem] { Self.worldPeaksCatalog }
    var allRangeDesertItems: [RangeDesertItem] { Self.rangesDesertsCatalog }

    func worldPeaksPool(for level: GameLevel) -> [WorldPeakItem] {
        Self.worldPeaksCatalog.filter { $0.levels.contains(level) }
    }

    func rangesDesertsPool(for level: GameLevel) -> [RangeDesertItem] {
        Self.rangesDesertsCatalog.filter { $0.levels.contains(level) }
    }

    private func mdMaxTime(for level: GameLevel) -> Double {
        switch level {
        case .beginner: return 12
        case .easy: return 14
        case .medium: return 16
        case .hard: return 18
        case .ultimate: return 20
        case .godlike: return 22
        }
    }

    // ── Game 70: World Peaks & Summits ───────────────────────────────────────

    func generateWorldPeaks(level: GameLevel, maxTime: Double) -> Question {
        let pool = worldPeaksPool(for: level)
        guard let item = pool.randomElement() ?? Self.worldPeaksCatalog.first else {
            return Question(text: "Mount Everest", options: ["Nepal / China", "Peru", "Japan", "Italy"], correctIndex: 0, maxTime: maxTime)
        }
        return makeWorldPeakQuestion(from: item, level: level, maxTime: mdMaxTime(for: level))
    }

    func makeWorldPeakQuestion(from item: WorldPeakItem, level: GameLevel, maxTime: Double) -> Question {
        let timeLimit = mdMaxTime(for: level)
        let roll = Int.random(in: 0..<100)

        // Tap-to-Order by elevation (Easy..Godlike)
        let orderChance: Int = {
            switch level {
            case .beginner: return 0
            case .easy: return 30
            case .medium: return 30
            case .hard: return 32
            case .ultimate: return 35
            case .godlike: return 32
            }
        }()
        if roll < orderChance {
            return makePeakTapToOrderQuestion(seed: item, level: level, maxTime: timeLimit)
        }

        // Godlike multi-select
        if level == .godlike && roll < 60 {
            return makePeakMultiSelectQuestion(seed: item, maxTime: timeLimit)
        }

        switch level {
        case .beginner:
            if Bool.random() {
                return makePeakCountryQuestion(item: item, sameContinent: false, maxTime: timeLimit)
            } else {
                return makePeakContinentQuestion(item: item, maxTime: timeLimit)
            }
        case .easy:
            if Int.random(in: 0..<3) == 0 {
                return makePeakContinentQuestion(item: item, maxTime: timeLimit)
            }
            return makePeakCountryQuestion(item: item, sameContinent: false, maxTime: timeLimit)
        case .medium:
            if Int.random(in: 0..<3) == 0 {
                return makePeakRangeQuestion(item: item, maxTime: timeLimit)
            }
            return makePeakCountryQuestion(item: item, sameContinent: false, maxTime: timeLimit)
        case .hard:
            if Int.random(in: 0..<3) == 0 {
                return makePeakRangeQuestion(item: item, maxTime: timeLimit)
            }
            return makePeakCountryQuestion(item: item, sameContinent: true, maxTime: timeLimit)
        case .ultimate, .godlike:
            if Int.random(in: 0..<3) == 0 {
                return makeReversePeakQuestion(item: item, maxTime: timeLimit)
            }
            return makePeakCountryQuestion(item: item, sameContinent: true, maxTime: timeLimit)
        }
    }

    private func makePeakCountryQuestion(item: WorldPeakItem, sameContinent: Bool, maxTime: Double) -> Question {
        let correct = localizedGeoRegion(item.countryEn)
        var used: Set<String> = [correct]
        let same = Self.worldPeaksCatalog.filter { $0.continent == item.continent }.shuffled().map { localizedGeoRegion($0.countryEn) }
        let other = Self.worldPeaksCatalog.filter { $0.continent != item.continent }.shuffled().map { localizedGeoRegion($0.countryEn) }
        let cands = sameContinent ? (same + other) : (other + same)
        var opts: [String] = [correct]
        for c in cands where !used.contains(c) {
            used.insert(c)
            opts.append(c)
            if opts.count == 4 { break }
        }
        opts.shuffle()
        return Question(
            itemKey: item.key,
            text: localizedPeakName(for: item),
            subtext: geoLocalized("geo_subtext_peak_country", fallback: "Where is this peak located?"),
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makePeakContinentQuestion(item: WorldPeakItem, maxTime: Double) -> Question {
        let correct = geoContinentName(item.continent)
        let others = GeoContinent.allCases.filter { $0 != item.continent }.shuffled().prefix(3).map { geoContinentName($0) }
        var opts = [correct] + Array(others)
        opts.shuffle()
        return Question(
            itemKey: item.key,
            text: localizedPeakName(for: item),
            subtext: geoLocalized("geo_subtext_peak_continent", fallback: "On which continent is this peak?"),
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makePeakRangeQuestion(item: WorldPeakItem, maxTime: Double) -> Question {
        let correct = localizedGeoRegion(item.rangeEn)
        var used: Set<String> = [correct]
        var opts: [String] = [correct]
        for other in Self.worldPeaksCatalog.shuffled() {
            let label = localizedGeoRegion(other.rangeEn)
            if !used.contains(label) {
                used.insert(label)
                opts.append(label)
                if opts.count == 4 { break }
            }
        }
        opts.shuffle()
        return Question(
            itemKey: item.key,
            text: localizedPeakName(for: item),
            subtext: geoLocalized("geo_subtext_peak_range", fallback: "Which mountain range is this peak in?"),
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makeReversePeakQuestion(item: WorldPeakItem, maxTime: Double) -> Question {
        let correct = localizedPeakName(for: item)
        var usedNames: Set<String> = [correct]
        var opts: [String] = [correct]
        let cands = Self.worldPeaksCatalog.filter { $0.countryEn != item.countryEn }.shuffled()
        for other in cands {
            let name = localizedPeakName(for: other)
            if !usedNames.contains(name) {
                usedNames.insert(name)
                opts.append(name)
                if opts.count == 4 { break }
            }
        }
        opts.shuffle()
        return Question(
            itemKey: item.key,
            text: "\(localizedGeoRegion(item.countryEn)) (\(item.elevationM) m)",
            subtext: geoLocalized("geo_subtext_pick_peak", fallback: "Which peak is located here?"),
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makePeakTapToOrderQuestion(seed: WorldPeakItem, level: GameLevel, maxTime: Double) -> Question {
        let minGap: Int = {
            switch level {
            case .beginner: return 1000
            case .easy: return 700
            case .medium: return 450
            case .hard: return 220
            case .ultimate: return 90
            case .godlike: return 25
            }
        }()

        let pool = worldPeaksPool(for: level)
        let widerPool = pool.count >= 8 ? pool : Self.worldPeaksCatalog
        var picked: [WorldPeakItem] = []

        for attempt in 0..<100 {
            let source = attempt < 60 ? widerPool : Self.worldPeaksCatalog
            var candidate = [seed]
            var usedElevs: Set<Int> = [seed.elevationM]
            var usedNames: Set<String> = [localizedPeakName(for: seed)]

            for p in source.shuffled() {
                if p.key == seed.key { continue }
                let nm = localizedPeakName(for: p)
                if usedElevs.contains(p.elevationM) || usedNames.contains(nm) { continue }
                if candidate.allSatisfy({ abs($0.elevationM - p.elevationM) >= minGap }) {
                    candidate.append(p)
                    usedElevs.insert(p.elevationM)
                    usedNames.insert(nm)
                    if candidate.count == 4 { break }
                }
            }
            if candidate.count == 4 {
                picked = candidate
                break
            }
        }

        if picked.count < 4 {
            // Guaranteed distinct fallback
            picked = Array(Self.worldPeaksCatalog.prefix(4))
        }

        picked.shuffle()
        let ascending = Bool.random()
        let correctOrder = picked.indices.sorted { i, j in
            ascending ? (picked[i].elevationM < picked[j].elevationM) : (picked[i].elevationM > picked[j].elevationM)
        }
        let prompt = ascending
            ? geoLocalized("geo_subtext_order_asc", fallback: "Order peaks: Lowest → Highest")
            : geoLocalized("geo_subtext_order_desc", fallback: "Order peaks: Highest → Lowest")

        return Question(
            itemKey: seed.key,
            text: prompt,
            subtext: prompt,
            options: picked.map { localizedPeakName(for: $0) },
            correctIndex: correctOrder.first ?? 0,
            maxTime: maxTime,
            interactionMode: .tapToOrder(correctOrder: correctOrder)
        )
    }

    private func makePeakMultiSelectQuestion(seed: WorldPeakItem, maxTime: Double) -> Question {
        struct PeakGroup {
            let labels: [String: String]
            let predicate: (WorldPeakItem) -> Bool
        }
        let groups: [PeakGroup] = [
            PeakGroup(
                labels: ["en": "Eight-Thousanders (≥ 8,000 m)", "pl": "Ośmiotysięczniki (≥ 8 000 m)", "de": "Achttausender (≥ 8.000 m)", "es": "Ochomiles (≥ 8.000 m)", "fr": "Plus de 8 000 m", "he": "פסגות מעל 8,000 מ׳"],
                predicate: { $0.elevationM >= 8000 }
            ),
            PeakGroup(
                labels: ["en": "Peaks in Europe", "pl": "Szczyty w Europie", "de": "Gipfel in Europa", "es": "Picos en Europa", "fr": "Sommets d’Europe", "he": "פסגות באירופה"],
                predicate: { $0.continent == .europe }
            ),
            PeakGroup(
                labels: ["en": "Peaks in Asia", "pl": "Szczyty w Azji", "de": "Gipfel in Asien", "es": "Picos en Asia", "fr": "Sommets d’Asie", "he": "פסגות באסיה"],
                predicate: { $0.continent == .asia }
            ),
            PeakGroup(
                labels: ["en": "Peaks in South America", "pl": "Szczyty w Ameryce Płd.", "de": "Gipfel in Südamerika", "es": "Picos en Sudamérica", "fr": "Sommets d’Amérique du Sud", "he": "פסגות בדרום אמריקה"],
                predicate: { $0.continent == .southAmerica }
            ),
            PeakGroup(
                labels: ["en": "Peaks in North America", "pl": "Szczyty w Ameryce Płn.", "de": "Gipfel in Nordamerika", "es": "Picos en Norteamérica", "fr": "Sommets d’Amérique du Nord", "he": "פסגות בצפון אמריקה"],
                predicate: { $0.continent == .northAmerica }
            ),
            PeakGroup(
                labels: ["en": "Peaks in Africa", "pl": "Szczyty w Afryce", "de": "Gipfel in Afrika", "es": "Picos en África", "fr": "Sommets d’Afrique", "he": "פסגות באפריקה"],
                predicate: { $0.continent == .africa }
            )
        ]
        let group = groups.randomElement()!
        let matches = Self.worldPeaksCatalog.filter(group.predicate).shuffled()
        let nonMatches = Self.worldPeaksCatalog.filter { !group.predicate($0) }.shuffled()
        let correctCount = Int.random(in: 1...3)

        var chosen = Array(matches.prefix(correctCount)) + Array(nonMatches.prefix(4 - correctCount))
        chosen.shuffle()
        var correctIndices = Set<Int>()
        for (idx, p) in chosen.enumerated() where group.predicate(p) {
            correctIndices.insert(idx)
        }
        let lang = geoLangCode()
        let label = group.labels[lang] ?? group.labels["en"] ?? ""
        return Question(
            itemKey: seed.key,
            text: label,
            subtext: geoFormat("geo_subtext_multiselect_format", fallback: "Select all: %@", label),
            options: chosen.map { localizedPeakName(for: $0) },
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    // ── Game 71: Mountain Ranges & Deserts ───────────────────────────────────

    func generateRangesDeserts(level: GameLevel, maxTime: Double) -> Question {
        let pool = rangesDesertsPool(for: level)
        guard let item = pool.randomElement() ?? Self.rangesDesertsCatalog.first else {
            return Question(text: "Sahara", options: ["Africa", "Asia", "Europe", "Oceania"], correctIndex: 0, maxTime: maxTime)
        }
        return makeRangeDesertQuestion(from: item, level: level, maxTime: mdMaxTime(for: level))
    }

    func makeRangeDesertQuestion(from item: RangeDesertItem, level: GameLevel, maxTime: Double) -> Question {
        let timeLimit = mdMaxTime(for: level)
        let roll = Int.random(in: 0..<100)

        if level == .godlike && roll < 30 {
            return makeRangeDesertMultiSelectQuestion(seed: item, maxTime: timeLimit)
        }

        switch level {
        case .beginner, .easy:
            if Bool.random() {
                return makeRangeDesertRegionQuestion(item: item, sameContinent: false, maxTime: timeLimit)
            } else {
                return makeRangeDesertContinentQuestion(item: item, maxTime: timeLimit)
            }
        case .medium:
            if roll < 30 {
                return makeReverseRangeDesertQuestion(item: item, maxTime: timeLimit)
            }
            return makeRangeDesertRegionQuestion(item: item, sameContinent: false, maxTime: timeLimit)
        case .hard, .ultimate, .godlike:
            if roll < 36 {
                return makeReverseRangeDesertQuestion(item: item, maxTime: timeLimit)
            }
            return makeRangeDesertRegionQuestion(item: item, sameContinent: true, maxTime: timeLimit)
        }
    }

    private func makeRangeDesertRegionQuestion(item: RangeDesertItem, sameContinent: Bool, maxTime: Double) -> Question {
        let correct = localizedGeoRegion(item.regionEn)
        var used: Set<String> = [correct]
        let sameKind = Self.rangesDesertsCatalog.filter { $0.kind == item.kind }
        let same = sameKind.filter { $0.continent == item.continent }.shuffled().map { localizedGeoRegion($0.regionEn) }
        let other = sameKind.filter { $0.continent != item.continent }.shuffled().map { localizedGeoRegion($0.regionEn) }
        let cands = sameContinent ? (same + other) : (other + same)
        var opts: [String] = [correct]
        for c in cands where !used.contains(c) {
            used.insert(c)
            opts.append(c)
            if opts.count == 4 { break }
        }
        opts.shuffle()
        let sub = item.kind == .range
            ? geoLocalized("geo_subtext_range_where", fallback: "Where is this mountain range located?")
            : geoLocalized("geo_subtext_desert_where", fallback: "Where is this desert located?")
        return Question(
            itemKey: item.key,
            text: localizedRangeDesertName(for: item),
            subtext: sub,
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makeRangeDesertContinentQuestion(item: RangeDesertItem, maxTime: Double) -> Question {
        let correct = geoContinentName(item.continent)
        let others = GeoContinent.allCases.filter { $0 != item.continent }.shuffled().prefix(3).map { geoContinentName($0) }
        var opts = [correct] + Array(others)
        opts.shuffle()
        let sub = item.kind == .range
            ? geoLocalized("geo_subtext_range_where", fallback: "Where is this mountain range located?")
            : geoLocalized("geo_subtext_desert_where", fallback: "Where is this desert located?")
        return Question(
            itemKey: item.key,
            text: localizedRangeDesertName(for: item),
            subtext: sub,
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makeReverseRangeDesertQuestion(item: RangeDesertItem, maxTime: Double) -> Question {
        let correct = localizedRangeDesertName(for: item)
        var usedNames: Set<String> = [correct]
        var opts: [String] = [correct]
        let cands = Self.rangesDesertsCatalog.filter { $0.kind == item.kind && $0.regionEn != item.regionEn }.shuffled()
        for other in cands {
            let nm = localizedRangeDesertName(for: other)
            if !usedNames.contains(nm) {
                usedNames.insert(nm)
                opts.append(nm)
                if opts.count == 4 { break }
            }
        }
        opts.shuffle()
        let sub = item.kind == .range
            ? geoLocalized("geo_subtext_pick_range", fallback: "Which mountain range is here?")
            : geoLocalized("geo_subtext_pick_desert", fallback: "Which desert is here?")
        return Question(
            itemKey: item.key,
            text: localizedGeoRegion(item.regionEn),
            subtext: sub,
            options: opts,
            correctIndex: opts.firstIndex(of: correct) ?? 0,
            maxTime: maxTime
        )
    }

    private func makeRangeDesertMultiSelectQuestion(seed: RangeDesertItem, maxTime: Double) -> Question {
        struct RDGroup {
            let labels: [String: String]
            let predicate: (RangeDesertItem) -> Bool
        }
        let groups: [RDGroup] = [
            RDGroup(
                labels: ["en": "Deserts in Africa", "pl": "Pustynie w Afryce", "de": "Wüsten in Afrika", "es": "Desiertos en África", "fr": "Déserts d’Afrique", "he": "מדבריות באפריקה"],
                predicate: { $0.kind == .desert && $0.continent == .africa }
            ),
            RDGroup(
                labels: ["en": "Deserts in Asia", "pl": "Pustynie w Azji", "de": "Wüsten in Asien", "es": "Desiertos en Asia", "fr": "Déserts d’Asie", "he": "מדבריות באסיה"],
                predicate: { $0.kind == .desert && $0.continent == .asia }
            ),
            RDGroup(
                labels: ["en": "European Mountain Ranges", "pl": "Pasma górskie Europy", "de": "Europäische Gebirge", "es": "Cordilleras de Europa", "fr": "Massifs d’Europe", "he": "רכסי הרים באירופה"],
                predicate: { $0.kind == .range && $0.continent == .europe }
            ),
            RDGroup(
                labels: ["en": "Asian Mountain Ranges", "pl": "Pasma górskie Azji", "de": "Asiatische Gebirge", "es": "Cordilleras de Asia", "fr": "Massifs d’Asie", "he": "רכסי הרים באסיה"],
                predicate: { $0.kind == .range && $0.continent == .asia }
            ),
            RDGroup(
                labels: ["en": "North American Ranges", "pl": "Pasma Ameryki Płn.", "de": "Nordamerikanische Gebirge", "es": "Cordilleras de Norteamérica", "fr": "Massifs d’Amérique du Nord", "he": "רכסים בצפון אמריקה"],
                predicate: { $0.kind == .range && $0.continent == .northAmerica }
            ),
            RDGroup(
                labels: ["en": "African Mountain Ranges", "pl": "Pasma górskie Afryki", "de": "Afrikanische Gebirge", "es": "Cordilleras de África", "fr": "Massifs d’Afrique", "he": "רכסים באפריקה"],
                predicate: { $0.kind == .range && $0.continent == .africa }
            )
        ]
        let group = groups.randomElement()!
        let matches = Self.rangesDesertsCatalog.filter(group.predicate).shuffled()
        let nonMatches = Self.rangesDesertsCatalog.filter { !group.predicate($0) }.shuffled()
        let correctCount = Int.random(in: 1...3)

        var chosen = Array(matches.prefix(correctCount)) + Array(nonMatches.prefix(4 - correctCount))
        chosen.shuffle()
        var correctIndices = Set<Int>()
        for (idx, it) in chosen.enumerated() where group.predicate(it) {
            correctIndices.insert(idx)
        }
        let lang = geoLangCode()
        let label = group.labels[lang] ?? group.labels["en"] ?? ""
        return Question(
            itemKey: seed.key,
            text: label,
            subtext: geoFormat("geo_subtext_multiselect_format", fallback: "Select all: %@", label),
            options: chosen.map { localizedRangeDesertName(for: $0) },
            correctIndex: correctIndices.min() ?? 0,
            maxTime: maxTime,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
