import Foundation

// MARK: - Geography: World Rivers (47) & River Shapes (48)

enum WaterBody: String, CaseIterable {
    case mediterraneanSea
    case atlanticOcean
    case pacificOcean
    case indianOcean
    case arcticOcean
    case blackSea
    case northSea
    case balticSea
    case caspianSea
    case adriaticSea
    case tyrrhenianSea
    case englishChannel
    case bayOfBiscay
    case seaOfAzov
    case aegeanSea
    case deadSea
    case gulfOfMexico
    case gulfOfCalifornia
    case gulfOfSaintLawrence
    case hudsonBay
    case beringSea
    case beaufortSea
    case arabianSea
    case bayOfBengal
    case southChinaSea
    case eastChinaSea
    case yellowSea
    case persianGulf
    case andamanSea
    case seaOfOkhotsk
    case karaSea
    case laptevSea
    case eastSiberianSea
    case aralSea
    case gulfOfGuinea
    case redSea

    var names: [String: String] {
        switch self {
        case .mediterraneanSea:
            return ["en": "Mediterranean Sea", "pl": "Morze Śródziemne", "de": "Mittelmeer", "es": "Mar Mediterráneo", "fr": "Mer Méditerranée", "he": "הים התיכון"]
        case .atlanticOcean:
            return ["en": "Atlantic Ocean", "pl": "Ocean Atlantycki", "de": "Atlantischer Ozean", "es": "Océano Atlántico", "fr": "Océan Atlantique", "he": "האוקיינוס האטלנטי"]
        case .pacificOcean:
            return ["en": "Pacific Ocean", "pl": "Ocean Spokojny", "de": "Pazifischer Ozean", "es": "Océano Pacífico", "fr": "Océan Pacifique", "he": "האוקיינוס השקט"]
        case .indianOcean:
            return ["en": "Indian Ocean", "pl": "Ocean Indyjski", "de": "Indischer Ozean", "es": "Océano Índico", "fr": "Océan Indien", "he": "האוקיינוס ההודי"]
        case .arcticOcean:
            return ["en": "Arctic Ocean", "pl": "Ocean Arktyczny", "de": "Arktischer Ozean", "es": "Océano Ártico", "fr": "Océan Arctique", "he": "אוקיינוס הקרח הצפוני"]
        case .blackSea:
            return ["en": "Black Sea", "pl": "Morze Czarne", "de": "Schwarzes Meer", "es": "Mar Negro", "fr": "Mer Noire", "he": "הים השחור"]
        case .northSea:
            return ["en": "North Sea", "pl": "Morze Północne", "de": "Nordsee", "es": "Mar del Norte", "fr": "Mer du Nord", "he": "הים הצפוני"]
        case .balticSea:
            return ["en": "Baltic Sea", "pl": "Morze Bałtyckie", "de": "Ostsee", "es": "Mar Báltico", "fr": "Mer Baltique", "he": "הים הבלטי"]
        case .caspianSea:
            return ["en": "Caspian Sea", "pl": "Morze Kaspijskie", "de": "Kaspisches Meer", "es": "Mar Caspio", "fr": "Mer Caspienne", "he": "הים הכספי"]
        case .adriaticSea:
            return ["en": "Adriatic Sea", "pl": "Morze Adriatyckie", "de": "Adriatisches Meer", "es": "Mar Adriático", "fr": "Mer Adriatique", "he": "הים האדריאטי"]
        case .tyrrhenianSea:
            return ["en": "Tyrrhenian Sea", "pl": "Morze Tyrreńskie", "de": "Tyrrhenisches Meer", "es": "Mar Tirreno", "fr": "Mer Tyrrhénienne", "he": "הים הטירני"]
        case .englishChannel:
            return ["en": "English Channel", "pl": "Kanał La Manche", "de": "Ärmelkanal", "es": "Canal de la Mancha", "fr": "La Manche", "he": "תעלת למאנש"]
        case .bayOfBiscay:
            return ["en": "Bay of Biscay", "pl": "Zatoka Biskajska", "de": "Golf von Biskaya", "es": "Golfo de Vizcaya", "fr": "Golfe de Gascogne", "he": "מפרץ ביסקאיה"]
        case .seaOfAzov:
            return ["en": "Sea of Azov", "pl": "Morze Azowskie", "de": "Asowsches Meer", "es": "Mar de Azov", "fr": "Mer d'Azov", "he": "ים אזוב"]
        case .aegeanSea:
            return ["en": "Aegean Sea", "pl": "Morze Egejskie", "de": "Ägäisches Meer", "es": "Mar Egeo", "fr": "Mer Égée", "he": "הים האגאי"]
        case .deadSea:
            return ["en": "Dead Sea", "pl": "Morze Martwe", "de": "Totes Meer", "es": "Mar Muerto", "fr": "Mer Morte", "he": "ים המלח"]
        case .gulfOfMexico:
            return ["en": "Gulf of Mexico", "pl": "Zatoka Meksykańska", "de": "Golf von Mexiko", "es": "Golfo de México", "fr": "Golfe du Mexique", "he": "מפרץ מקסיקו"]
        case .gulfOfCalifornia:
            return ["en": "Gulf of California", "pl": "Zatoka Kalifornijska", "de": "Golf von Kalifornien", "es": "Golfo de California", "fr": "Golfe de Californie", "he": "מפרץ קליפורניה"]
        case .gulfOfSaintLawrence:
            return ["en": "Gulf of St. Lawrence", "pl": "Zatoka Świętego Wawrzyńca", "de": "Sankt-Lorenz-Golf", "es": "Golfo de San Lorenzo", "fr": "Golfe du Saint-Laurent", "he": "מפרץ סנט לורנס"]
        case .hudsonBay:
            return ["en": "Hudson Bay", "pl": "Zatoka Hudsona", "de": "Hudson Bay", "es": "Bahía de Hudson", "fr": "Baie d'Hudson", "he": "מפרץ הדסון"]
        case .beringSea:
            return ["en": "Bering Sea", "pl": "Morze Beringa", "de": "Beringmeer", "es": "Mar de Bering", "fr": "Mer de Béring", "he": "ים ברינג"]
        case .beaufortSea:
            return ["en": "Beaufort Sea", "pl": "Morze Beauforta", "de": "Beaufortsee", "es": "Mar de Beaufort", "fr": "Mer de Beaufort", "he": "ים בופור"]
        case .arabianSea:
            return ["en": "Arabian Sea", "pl": "Morze Arabskie", "de": "Arabisches Meer", "es": "Mar Arábigo", "fr": "Mer d'Arabie", "he": "הים הערבי"]
        case .bayOfBengal:
            return ["en": "Bay of Bengal", "pl": "Zatoka Bengalska", "de": "Golf von Bengalen", "es": "Bahía de Bengala", "fr": "Golfe du Bengale", "he": "מפרץ בנגל"]
        case .southChinaSea:
            return ["en": "South China Sea", "pl": "Morze Południowochińskie", "de": "Südchinesisches Meer", "es": "Mar de la China Meridional", "fr": "Mer de Chine méridionale", "he": "ים סין הדרומי"]
        case .eastChinaSea:
            return ["en": "East China Sea", "pl": "Morze Wschodniochińskie", "de": "Ostchinesisches Meer", "es": "Mar de la China Oriental", "fr": "Mer de Chine orientale", "he": "ים סין המזרחי"]
        case .yellowSea:
            return ["en": "Yellow Sea", "pl": "Morze Żółte", "de": "Gelbes Meer", "es": "Mar Amarillo", "fr": "Mer Jaune", "he": "הים הצהוב"]
        case .persianGulf:
            return ["en": "Persian Gulf", "pl": "Zatoka Perska", "de": "Persischer Golf", "es": "Golfo Pérsico", "fr": "Golfe Persique", "he": "המפרץ הפרסי"]
        case .andamanSea:
            return ["en": "Andaman Sea", "pl": "Morze Andamańskie", "de": "Andamanensee", "es": "Mar de Andamán", "fr": "Mer d'Andaman", "he": "ים אנדמן"]
        case .seaOfOkhotsk:
            return ["en": "Sea of Okhotsk", "pl": "Morze Ochockie", "de": "Ochotskisches Meer", "es": "Mar de Ojotsk", "fr": "Mer d'Okhotsk", "he": "ים אוחוצק"]
        case .karaSea:
            return ["en": "Kara Sea", "pl": "Morze Karskie", "de": "Karasee", "es": "Mar de Kara", "fr": "Mer de Kara", "he": "ים קארה"]
        case .laptevSea:
            return ["en": "Laptev Sea", "pl": "Morze Łaptiewów", "de": "Laptewsee", "es": "Mar de Láptev", "fr": "Mer des Laptev", "he": "ים לאפטב"]
        case .eastSiberianSea:
            return ["en": "East Siberian Sea", "pl": "Morze Wschodniosyberyjskie", "de": "Ostsibirische See", "es": "Mar de Siberia Oriental", "fr": "Mer de Sibérie orientale", "he": "ים סיביר המזרחי"]
        case .aralSea:
            return ["en": "Aral Sea", "pl": "Morze Aralskie", "de": "Aralsee", "es": "Mar de Aral", "fr": "Mer d'Aral", "he": "ימת אראל"]
        case .gulfOfGuinea:
            return ["en": "Gulf of Guinea", "pl": "Zatoka Gwinejska", "de": "Golf von Guinea", "es": "Golfo de Guinea", "fr": "Golfe de Guinée", "he": "מפרץ גינאה"]
        case .redSea:
            return ["en": "Red Sea", "pl": "Morze Czerwone", "de": "Rotes Meer", "es": "Mar Rojo", "fr": "Mer Rouge", "he": "הים האדום"]
        }
    }

    var regions: Set<String> {
        switch self {
        case .mediterraneanSea: return ["europe", "africa", "asia"]
        case .atlanticOcean: return ["europe", "americas", "africa"]
        case .pacificOcean: return ["americas", "asia", "oceania"]
        case .indianOcean: return ["africa", "asia", "oceania"]
        case .arcticOcean: return ["europe", "asia", "americas"]
        case .blackSea: return ["europe", "asia"]
        case .northSea: return ["europe"]
        case .balticSea: return ["europe"]
        case .caspianSea: return ["europe", "asia"]
        case .adriaticSea: return ["europe"]
        case .tyrrhenianSea: return ["europe"]
        case .englishChannel: return ["europe"]
        case .bayOfBiscay: return ["europe"]
        case .seaOfAzov: return ["europe", "asia"]
        case .aegeanSea: return ["europe", "asia"]
        case .deadSea: return ["asia"]
        case .gulfOfMexico: return ["americas"]
        case .gulfOfCalifornia: return ["americas"]
        case .gulfOfSaintLawrence: return ["americas"]
        case .hudsonBay: return ["americas"]
        case .beringSea: return ["americas", "asia"]
        case .beaufortSea: return ["americas"]
        case .arabianSea: return ["asia", "africa"]
        case .bayOfBengal: return ["asia"]
        case .southChinaSea: return ["asia"]
        case .eastChinaSea: return ["asia"]
        case .yellowSea: return ["asia"]
        case .persianGulf: return ["asia"]
        case .andamanSea: return ["asia"]
        case .seaOfOkhotsk: return ["asia"]
        case .karaSea: return ["asia", "europe"]
        case .laptevSea: return ["asia"]
        case .eastSiberianSea: return ["asia"]
        case .aralSea: return ["asia"]
        case .gulfOfGuinea: return ["africa"]
        case .redSea: return ["africa", "asia"]
        }
    }
}

enum RiverMouth: Equatable {
    case waterBody(WaterBody)
    case river(parentKey: String)
}

struct RiverInfo {
    let key: String
    let shapeKey: String
    let shapeAssetName: String
    let names: [String: String]
    let sourceCountry: String
    let isSourceUnambiguous: Bool
    let countries: [String]
    let mouth: RiverMouth
    let extraTributaries: [[String: String]]
    let region: String
    let lengthKm: Int
    let level: GameLevel
}

private enum RiverQuestionKind {
    case riversInCountry
    case countriesOfRiver
    case sourceCountry
    case mouthWaterBody
    case flowsIntoRiver
    case tributariesOfRiver
}

extension QuestionGenerator {

    // MARK: - 96 Major World Rivers (16 per GameLevel)

    var allRiverItems: [RiverInfo] {
        Self.riverStorage
    }

    private static let riverIndexByKey: [String: RiverInfo] = {
        var dict: [String: RiverInfo] = [:]
        dict.reserveCapacity(riverStorage.count)
        for river in riverStorage {
            dict[river.key] = river
        }
        return dict
    }()

    private static let riverStorage: [RiverInfo] = [
        // MARK: Beginner (16)
        RiverInfo(
            key: "river_nile", shapeKey: "rivershape_nile", shapeAssetName: "river_shape_nile",
            names: ["en": "Nile", "pl": "Nil", "de": "Nil", "es": "Nilo", "fr": "Nil", "he": "נילוס"],
            sourceCountry: "Uganda", isSourceUnambiguous: false,
            countries: ["Uganda", "Sudan", "Egypt"],
            mouth: .waterBody(.mediterraneanSea),
            extraTributaries: [
                ["en": "Atbara", "pl": "Atbara", "de": "Atbara", "es": "Atbara", "fr": "Atbara", "he": "עטברה"]
            ],
            region: "africa", lengthKm: 6650, level: .beginner
        ),
        RiverInfo(
            key: "river_amazon", shapeKey: "rivershape_amazon", shapeAssetName: "river_shape_amazon",
            names: ["en": "Amazon", "pl": "Amazonka", "de": "Amazonas", "es": "Amazonas", "fr": "Amazone", "he": "אמזונס"],
            sourceCountry: "Peru", isSourceUnambiguous: true,
            countries: ["Peru", "Colombia", "Brazil"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [
                ["en": "Tapajós", "pl": "Tapajós", "de": "Tapajós", "es": "Tapajós", "fr": "Tapajós", "he": "טפז׳וס"],
                ["en": "Xingu", "pl": "Xingu", "de": "Xingu", "es": "Xingú", "fr": "Xingu", "he": "שינגו"]
            ],
            region: "americas", lengthKm: 6400, level: .beginner
        ),
        RiverInfo(
            key: "river_danube", shapeKey: "rivershape_danube", shapeAssetName: "river_shape_danube",
            names: ["en": "Danube", "pl": "Dunaj", "de": "Donau", "es": "Danubio", "fr": "Danube", "he": "דנובה"],
            sourceCountry: "Germany", isSourceUnambiguous: true,
            countries: ["Germany", "Austria", "Slovakia", "Hungary", "Croatia", "Serbia", "Romania", "Bulgaria", "Moldova", "Ukraine"],
            mouth: .waterBody(.blackSea),
            extraTributaries: [],
            region: "europe", lengthKm: 2850, level: .beginner
        ),
        RiverInfo(
            key: "river_rhine", shapeKey: "rivershape_rhine", shapeAssetName: "river_shape_rhine",
            names: ["en": "Rhine", "pl": "Ren", "de": "Rhein", "es": "Rin", "fr": "Rhin", "he": "ריין"],
            sourceCountry: "Switzerland", isSourceUnambiguous: true,
            countries: ["Switzerland", "Liechtenstein", "Austria", "Germany", "France", "Netherlands"],
            mouth: .waterBody(.northSea),
            extraTributaries: [
                ["en": "Neckar", "pl": "Neckar", "de": "Neckar", "es": "Neckar", "fr": "Neckar", "he": "נקאר"],
                ["en": "Aare", "pl": "Aare", "de": "Aare", "es": "Aar", "fr": "Aar", "he": "ארה"]
            ],
            region: "europe", lengthKm: 1230, level: .beginner
        ),
        RiverInfo(
            key: "river_vistula", shapeKey: "rivershape_vistula", shapeAssetName: "river_shape_vistula",
            names: ["en": "Vistula", "pl": "Wisła", "de": "Weichsel", "es": "Vístula", "fr": "Vistule", "he": "ויסלה"],
            sourceCountry: "Poland", isSourceUnambiguous: true,
            countries: ["Poland"],
            mouth: .waterBody(.balticSea),
            extraTributaries: [
                ["en": "Pilica", "pl": "Pilica", "de": "Pilica", "es": "Pilica", "fr": "Pilica", "he": "פיליצה"]
            ],
            region: "europe", lengthKm: 1047, level: .beginner
        ),
        RiverInfo(
            key: "river_oder", shapeKey: "rivershape_oder", shapeAssetName: "river_shape_oder",
            names: ["en": "Oder", "pl": "Odra", "de": "Oder", "es": "Óder", "fr": "Oder", "he": "אודר"],
            sourceCountry: "Czech Republic", isSourceUnambiguous: true,
            countries: ["Czech Republic", "Poland", "Germany"],
            mouth: .waterBody(.balticSea),
            extraTributaries: [
                ["en": "Bóbr", "pl": "Bóbr", "de": "Bober", "es": "Bóbr", "fr": "Bóbr", "he": "בובר"]
            ],
            region: "europe", lengthKm: 854, level: .beginner
        ),
        RiverInfo(
            key: "river_elbe", shapeKey: "rivershape_elbe", shapeAssetName: "river_shape_elbe",
            names: ["en": "Elbe", "pl": "Łaba", "de": "Elbe", "es": "Elba", "fr": "Elbe", "he": "אלבה"],
            sourceCountry: "Czech Republic", isSourceUnambiguous: true,
            countries: ["Czech Republic", "Germany"],
            mouth: .waterBody(.northSea),
            extraTributaries: [
                ["en": "Vltava", "pl": "Wełtawa", "de": "Moldau", "es": "Moldava", "fr": "Vltava", "he": "ולטבה"],
                ["en": "Saale", "pl": "Soława", "de": "Saale", "es": "Saale", "fr": "Saale", "he": "זאלה"]
            ],
            region: "europe", lengthKm: 1094, level: .beginner
        ),
        RiverInfo(
            key: "river_thames", shapeKey: "rivershape_thames", shapeAssetName: "river_shape_thames",
            names: ["en": "Thames", "pl": "Tamiza", "de": "Themse", "es": "Támesis", "fr": "Tamise", "he": "תמזה"],
            sourceCountry: "United Kingdom", isSourceUnambiguous: true,
            countries: ["United Kingdom"],
            mouth: .waterBody(.northSea),
            extraTributaries: [
                ["en": "Lea", "pl": "Lea", "de": "Lea", "es": "Lea", "fr": "Lea", "he": "לי"]
            ],
            region: "europe", lengthKm: 346, level: .beginner
        ),
        RiverInfo(
            key: "river_seine", shapeKey: "rivershape_seine", shapeAssetName: "river_shape_seine",
            names: ["en": "Seine", "pl": "Sekwana", "de": "Seine", "es": "Sena", "fr": "Seine", "he": "סן"],
            sourceCountry: "France", isSourceUnambiguous: true,
            countries: ["France"],
            mouth: .waterBody(.englishChannel),
            extraTributaries: [
                ["en": "Marne", "pl": "Marna", "de": "Marne", "es": "Marne", "fr": "Marne", "he": "מארן"],
                ["en": "Oise", "pl": "Oise", "de": "Oise", "es": "Oise", "fr": "Oise", "he": "אואז"]
            ],
            region: "europe", lengthKm: 777, level: .beginner
        ),
        RiverInfo(
            key: "river_mississippi", shapeKey: "rivershape_mississippi", shapeAssetName: "river_shape_mississippi",
            names: ["en": "Mississippi", "pl": "Missisipi", "de": "Mississippi", "es": "Misisipi", "fr": "Mississippi", "he": "מיסיסיפי"],
            sourceCountry: "United States", isSourceUnambiguous: true,
            countries: ["United States"],
            mouth: .waterBody(.gulfOfMexico),
            extraTributaries: [
                ["en": "Arkansas", "pl": "Arkansas", "de": "Arkansas", "es": "Arkansas", "fr": "Arkansas", "he": "ארקנסו"]
            ],
            region: "americas", lengthKm: 3730, level: .beginner
        ),
        RiverInfo(
            key: "river_volga", shapeKey: "rivershape_volga", shapeAssetName: "river_shape_volga",
            names: ["en": "Volga", "pl": "Wołga", "de": "Wolga", "es": "Volga", "fr": "Volga", "he": "וולגה"],
            sourceCountry: "Russia", isSourceUnambiguous: true,
            countries: ["Russia"],
            mouth: .waterBody(.caspianSea),
            extraTributaries: [
                ["en": "Kama", "pl": "Kama", "de": "Kama", "es": "Kama", "fr": "Kama", "he": "קאמה"],
                ["en": "Oka", "pl": "Oka", "de": "Oka", "es": "Oká", "fr": "Oka", "he": "אוקה"]
            ],
            region: "europe", lengthKm: 3530, level: .beginner
        ),
        RiverInfo(
            key: "river_yangtze", shapeKey: "rivershape_yangtze", shapeAssetName: "river_shape_yangtze",
            names: ["en": "Yangtze", "pl": "Jangcy", "de": "Jangtsekiang", "es": "Yangtsé", "fr": "Yangtsé", "he": "יאנגצה"],
            sourceCountry: "People's Republic of China", isSourceUnambiguous: true,
            countries: ["People's Republic of China"],
            mouth: .waterBody(.eastChinaSea),
            extraTributaries: [
                ["en": "Han", "pl": "Han", "de": "Han", "es": "Han", "fr": "Han", "he": "האן"],
                ["en": "Min", "pl": "Min", "de": "Min", "es": "Min", "fr": "Min", "he": "מין"]
            ],
            region: "asia", lengthKm: 6300, level: .beginner
        ),
        RiverInfo(
            key: "river_yellow", shapeKey: "rivershape_yellow", shapeAssetName: "river_shape_yellow",
            names: ["en": "Yellow River", "pl": "Rzeka Żółta", "de": "Gelber Fluss", "es": "Río Amarillo", "fr": "Fleuve Jaune", "he": "הנהר הצהוב"],
            sourceCountry: "People's Republic of China", isSourceUnambiguous: true,
            countries: ["People's Republic of China"],
            mouth: .waterBody(.yellowSea),
            extraTributaries: [
                ["en": "Wei", "pl": "Wei", "de": "Wei", "es": "Wei", "fr": "Wei", "he": "ויי"]
            ],
            region: "asia", lengthKm: 5464, level: .beginner
        ),
        RiverInfo(
            key: "river_ganges", shapeKey: "rivershape_ganges", shapeAssetName: "river_shape_ganges",
            names: ["en": "Ganges", "pl": "Ganges", "de": "Ganges", "es": "Ganges", "fr": "Gange", "he": "גנגס"],
            sourceCountry: "India", isSourceUnambiguous: true,
            countries: ["India", "Bangladesh"],
            mouth: .waterBody(.bayOfBengal),
            extraTributaries: [
                ["en": "Ghaghara", "pl": "Ghaghara", "de": "Ghaghara", "es": "Ghaghara", "fr": "Ghaghara", "he": "גהגארה"]
            ],
            region: "asia", lengthKm: 2525, level: .beginner
        ),
        RiverInfo(
            key: "river_po", shapeKey: "rivershape_po", shapeAssetName: "river_shape_po",
            names: ["en": "Po", "pl": "Pad", "de": "Po", "es": "Po", "fr": "Pô", "he": "פו"],
            sourceCountry: "Italy", isSourceUnambiguous: true,
            countries: ["Italy"],
            mouth: .waterBody(.adriaticSea),
            extraTributaries: [
                ["en": "Ticino", "pl": "Ticino", "de": "Tessin", "es": "Tesino", "fr": "Tessin", "he": "טיצ׳ינו"],
                ["en": "Adda", "pl": "Adda", "de": "Adda", "es": "Adda", "fr": "Adda", "he": "אדה"]
            ],
            region: "europe", lengthKm: 652, level: .beginner
        ),
        RiverInfo(
            key: "river_tiber", shapeKey: "rivershape_tiber", shapeAssetName: "river_shape_tiber",
            names: ["en": "Tiber", "pl": "Tyber", "de": "Tiber", "es": "Tíber", "fr": "Tibre", "he": "טיבר"],
            sourceCountry: "Italy", isSourceUnambiguous: true,
            countries: ["Italy"],
            mouth: .waterBody(.tyrrhenianSea),
            extraTributaries: [
                ["en": "Nera", "pl": "Nera", "de": "Nera", "es": "Nera", "fr": "Nera", "he": "נרה"]
            ],
            region: "europe", lengthKm: 406, level: .beginner
        ),

        // MARK: Easy (16)
        RiverInfo(
            key: "river_missouri", shapeKey: "rivershape_missouri", shapeAssetName: "river_shape_missouri",
            names: ["en": "Missouri", "pl": "Missouri", "de": "Missouri", "es": "Misuri", "fr": "Missouri", "he": "מיזורי"],
            sourceCountry: "United States", isSourceUnambiguous: true,
            countries: ["United States"],
            mouth: .river(parentKey: "river_mississippi"),
            extraTributaries: [
                ["en": "Platte", "pl": "Platte", "de": "Platte", "es": "Platte", "fr": "Platte", "he": "פלאט"],
                ["en": "Yellowstone", "pl": "Yellowstone", "de": "Yellowstone", "es": "Yellowstone", "fr": "Yellowstone", "he": "ילוסטון"]
            ],
            region: "americas", lengthKm: 3767, level: .easy
        ),
        RiverInfo(
            key: "river_loire", shapeKey: "rivershape_loire", shapeAssetName: "river_shape_loire",
            names: ["en": "Loire", "pl": "Loara", "de": "Loire", "es": "Loira", "fr": "Loire", "he": "לואר"],
            sourceCountry: "France", isSourceUnambiguous: true,
            countries: ["France"],
            mouth: .waterBody(.bayOfBiscay),
            extraTributaries: [
                ["en": "Allier", "pl": "Allier", "de": "Allier", "es": "Allier", "fr": "Allier", "he": "אלייה"],
                ["en": "Cher", "pl": "Cher", "de": "Cher", "es": "Cher", "fr": "Cher", "he": "שר"]
            ],
            region: "europe", lengthKm: 1006, level: .easy
        ),
        RiverInfo(
            key: "river_rhone", shapeKey: "rivershape_rhone", shapeAssetName: "river_shape_rhone",
            names: ["en": "Rhône", "pl": "Rodan", "de": "Rhone", "es": "Ródano", "fr": "Rhône", "he": "רון"],
            sourceCountry: "Switzerland", isSourceUnambiguous: true,
            countries: ["Switzerland", "France"],
            mouth: .waterBody(.mediterraneanSea),
            extraTributaries: [
                ["en": "Saône", "pl": "Saona", "de": "Saône", "es": "Saona", "fr": "Saône", "he": "סון"],
                ["en": "Isère", "pl": "Isère", "de": "Isère", "es": "Isère", "fr": "Isère", "he": "איזר"]
            ],
            region: "europe", lengthKm: 813, level: .easy
        ),
        RiverInfo(
            key: "river_tagus", shapeKey: "rivershape_tagus", shapeAssetName: "river_shape_tagus",
            names: ["en": "Tagus", "pl": "Tag", "de": "Tajo", "es": "Tajo", "fr": "Tage", "he": "טחו"],
            sourceCountry: "Spain", isSourceUnambiguous: true,
            countries: ["Spain", "Portugal"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [
                ["en": "Jarama", "pl": "Jarama", "de": "Jarama", "es": "Jarama", "fr": "Jarama", "he": "חראמה"]
            ],
            region: "europe", lengthKm: 1007, level: .easy
        ),
        RiverInfo(
            key: "river_ebro", shapeKey: "rivershape_ebro", shapeAssetName: "river_shape_ebro",
            names: ["en": "Ebro", "pl": "Ebro", "de": "Ebro", "es": "Ebro", "fr": "Èbre", "he": "אברו"],
            sourceCountry: "Spain", isSourceUnambiguous: true,
            countries: ["Spain"],
            mouth: .waterBody(.mediterraneanSea),
            extraTributaries: [
                ["en": "Segre", "pl": "Segre", "de": "Segre", "es": "Segre", "fr": "Sègre", "he": "סגרה"]
            ],
            region: "europe", lengthKm: 930, level: .easy
        ),
        RiverInfo(
            key: "river_douro", shapeKey: "rivershape_douro", shapeAssetName: "river_shape_douro",
            names: ["en": "Douro", "pl": "Duero", "de": "Douro", "es": "Duero", "fr": "Douro", "he": "דורו"],
            sourceCountry: "Spain", isSourceUnambiguous: true,
            countries: ["Spain", "Portugal"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [
                ["en": "Pisuerga", "pl": "Pisuerga", "de": "Pisuerga", "es": "Pisuerga", "fr": "Pisuerga", "he": "פיסוארגה"]
            ],
            region: "europe", lengthKm: 897, level: .easy
        ),
        RiverInfo(
            key: "river_dnieper", shapeKey: "rivershape_dnieper", shapeAssetName: "river_shape_dnieper",
            names: ["en": "Dnieper", "pl": "Dniepr", "de": "Dnepr", "es": "Dniéper", "fr": "Dniepr", "he": "דנייפר"],
            sourceCountry: "Russia", isSourceUnambiguous: true,
            countries: ["Russia", "Belarus", "Ukraine"],
            mouth: .waterBody(.blackSea),
            extraTributaries: [
                ["en": "Pripyat", "pl": "Prypeć", "de": "Pripjat", "es": "Prípiat", "fr": "Pripiat", "he": "פריפיאט"],
                ["en": "Desna", "pl": "Desna", "de": "Desna", "es": "Desná", "fr": "Desna", "he": "דסנה"]
            ],
            region: "europe", lengthKm: 2201, level: .easy
        ),
        RiverInfo(
            key: "river_don", shapeKey: "rivershape_don", shapeAssetName: "river_shape_don",
            names: ["en": "Don", "pl": "Don", "de": "Don", "es": "Don", "fr": "Don", "he": "דון"],
            sourceCountry: "Russia", isSourceUnambiguous: true,
            countries: ["Russia"],
            mouth: .waterBody(.seaOfAzov),
            extraTributaries: [
                ["en": "Donets", "pl": "Doniec", "de": "Donez", "es": "Donets", "fr": "Donets", "he": "דונץ"]
            ],
            region: "europe", lengthKm: 1870, level: .easy
        ),
        RiverInfo(
            key: "river_tigris", shapeKey: "rivershape_tigris", shapeAssetName: "river_shape_tigris",
            names: ["en": "Tigris", "pl": "Tygrys", "de": "Tigris", "es": "Tigris", "fr": "Tigre", "he": "חידקל"],
            sourceCountry: "Turkey", isSourceUnambiguous: true,
            countries: ["Turkey", "Syria", "Iraq"],
            mouth: .waterBody(.persianGulf),
            extraTributaries: [
                ["en": "Diyala", "pl": "Dijala", "de": "Diyala", "es": "Diyala", "fr": "Diyala", "he": "דיאלה"]
            ],
            region: "asia", lengthKm: 1850, level: .easy
        ),
        RiverInfo(
            key: "river_euphrates", shapeKey: "rivershape_euphrates", shapeAssetName: "river_shape_euphrates",
            names: ["en": "Euphrates", "pl": "Eufrat", "de": "Euphrat", "es": "Éufrates", "fr": "Euphrate", "he": "פרת"],
            sourceCountry: "Turkey", isSourceUnambiguous: true,
            countries: ["Turkey", "Syria", "Iraq"],
            mouth: .waterBody(.persianGulf),
            extraTributaries: [
                ["en": "Khabur", "pl": "Chabur", "de": "Chabur", "es": "Jabur", "fr": "Khabour", "he": "חבור"]
            ],
            region: "asia", lengthKm: 2800, level: .easy
        ),
        RiverInfo(
            key: "river_indus", shapeKey: "rivershape_indus", shapeAssetName: "river_shape_indus",
            names: ["en": "Indus", "pl": "Indus", "de": "Indus", "es": "Indo", "fr": "Indus", "he": "אינדוס"],
            sourceCountry: "People's Republic of China", isSourceUnambiguous: true,
            countries: ["People's Republic of China", "India", "Pakistan"],
            mouth: .waterBody(.arabianSea),
            extraTributaries: [
                ["en": "Chenab", "pl": "Ćinab", "de": "Chanab", "es": "Chenab", "fr": "Chenab", "he": "צ׳נאב"]
            ],
            region: "asia", lengthKm: 3180, level: .easy
        ),
        RiverInfo(
            key: "river_mekong", shapeKey: "rivershape_mekong", shapeAssetName: "river_shape_mekong",
            names: ["en": "Mekong", "pl": "Mekong", "de": "Mekong", "es": "Mekong", "fr": "Mékong", "he": "מקונג"],
            sourceCountry: "People's Republic of China", isSourceUnambiguous: true,
            countries: ["People's Republic of China", "Myanmar", "Laos", "Thailand", "Cambodia", "Vietnam"],
            mouth: .waterBody(.southChinaSea),
            extraTributaries: [
                ["en": "Mun", "pl": "Mun", "de": "Mun", "es": "Mun", "fr": "Mun", "he": "מון"]
            ],
            region: "asia", lengthKm: 4350, level: .easy
        ),
        RiverInfo(
            key: "river_congo", shapeKey: "rivershape_congo", shapeAssetName: "river_shape_congo",
            names: ["en": "Congo", "pl": "Kongo", "de": "Kongo", "es": "Congo", "fr": "Congo", "he": "קונגו"],
            sourceCountry: "Democratic Republic of the Congo", isSourceUnambiguous: false,
            countries: ["Democratic Republic of the Congo", "Republic of the Congo", "Angola"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [
                ["en": "Ubangi", "pl": "Ubangi", "de": "Ubangi", "es": "Ubangui", "fr": "Oubangui", "he": "אובנגי"]
            ],
            region: "africa", lengthKm: 4700, level: .easy
        ),
        RiverInfo(
            key: "river_niger", shapeKey: "rivershape_niger", shapeAssetName: "river_shape_niger",
            names: ["en": "Niger", "pl": "Niger", "de": "Niger", "es": "Níger", "fr": "Niger", "he": "ניז׳ר"],
            sourceCountry: "Guinea", isSourceUnambiguous: true,
            countries: ["Guinea", "Mali", "Niger", "Benin", "Nigeria"],
            mouth: .waterBody(.gulfOfGuinea),
            extraTributaries: [
                ["en": "Bani", "pl": "Bani", "de": "Bani", "es": "Bani", "fr": "Bani", "he": "באני"]
            ],
            region: "africa", lengthKm: 4180, level: .easy
        ),
        RiverInfo(
            key: "river_zambezi", shapeKey: "rivershape_zambezi", shapeAssetName: "river_shape_zambezi",
            names: ["en": "Zambezi", "pl": "Zambezi", "de": "Sambesi", "es": "Zambeze", "fr": "Zambèze", "he": "זמבזי"],
            sourceCountry: "Zambia", isSourceUnambiguous: true,
            countries: ["Zambia", "Angola", "Namibia", "Botswana", "Zimbabwe", "Mozambique"],
            mouth: .waterBody(.indianOcean),
            extraTributaries: [
                ["en": "Kafue", "pl": "Kafue", "de": "Kafue", "es": "Kafue", "fr": "Kafue", "he": "קפואה"]
            ],
            region: "africa", lengthKm: 2574, level: .easy
        ),
        RiverInfo(
            key: "river_colorado", shapeKey: "rivershape_colorado", shapeAssetName: "river_shape_colorado",
            names: ["en": "Colorado", "pl": "Kolorado", "de": "Colorado", "es": "Colorado", "fr": "Colorado", "he": "קולורדו"],
            sourceCountry: "United States", isSourceUnambiguous: true,
            countries: ["United States", "Mexico"],
            mouth: .waterBody(.gulfOfCalifornia),
            extraTributaries: [
                ["en": "Gila", "pl": "Gila", "de": "Gila", "es": "Gila", "fr": "Gila", "he": "חילה"]
            ],
            region: "americas", lengthKm: 2330, level: .easy
        ),

        // MARK: Medium (16)
        RiverInfo(
            key: "river_parana", shapeKey: "rivershape_parana", shapeAssetName: "river_shape_parana",
            names: ["en": "Paraná", "pl": "Parana", "de": "Paraná", "es": "Paraná", "fr": "Paraná", "he": "פרנה"],
            sourceCountry: "Brazil", isSourceUnambiguous: true,
            countries: ["Brazil", "Paraguay", "Argentina"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [
                ["en": "Iguazu", "pl": "Iguazu", "de": "Iguaçu", "es": "Iguazú", "fr": "Iguaçu", "he": "איגואסו"]
            ],
            region: "americas", lengthKm: 4880, level: .medium
        ),
        RiverInfo(
            key: "river_orinoco", shapeKey: "rivershape_orinoco", shapeAssetName: "river_shape_orinoco",
            names: ["en": "Orinoco", "pl": "Orinoko", "de": "Orinoco", "es": "Orinoco", "fr": "Orénoque", "he": "אורינוקו"],
            sourceCountry: "Venezuela", isSourceUnambiguous: true,
            countries: ["Venezuela", "Colombia"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [
                ["en": "Caroní", "pl": "Caroní", "de": "Caroní", "es": "Caroní", "fr": "Caroní", "he": "קרוני"]
            ],
            region: "americas", lengthKm: 2140, level: .medium
        ),
        RiverInfo(
            key: "river_rio_grande", shapeKey: "rivershape_rio_grande", shapeAssetName: "river_shape_rio_grande",
            names: ["en": "Rio Grande", "pl": "Rio Grande", "de": "Rio Grande", "es": "Río Bravo", "fr": "Rio Grande", "he": "ריו גראנדה"],
            sourceCountry: "United States", isSourceUnambiguous: true,
            countries: ["United States", "Mexico"],
            mouth: .waterBody(.gulfOfMexico),
            extraTributaries: [
                ["en": "Pecos", "pl": "Pecos", "de": "Pecos", "es": "Pecos", "fr": "Pecos", "he": "פקוס"]
            ],
            region: "americas", lengthKm: 3051, level: .medium
        ),
        RiverInfo(
            key: "river_saint_lawrence", shapeKey: "rivershape_saint_lawrence", shapeAssetName: "river_shape_saint_lawrence",
            names: ["en": "Saint Lawrence", "pl": "Rzeka Świętego Wawrzyńca", "de": "Sankt-Lorenz-Strom", "es": "San Lorenzo", "fr": "Saint-Laurent", "he": "סנט לורנס"],
            sourceCountry: "Canada", isSourceUnambiguous: false,
            countries: ["Canada", "United States"],
            mouth: .waterBody(.gulfOfSaintLawrence),
            extraTributaries: [
                ["en": "Ottawa", "pl": "Ottawa", "de": "Ottawa", "es": "Ottawa", "fr": "Outaouais", "he": "אוטווה"]
            ],
            region: "americas", lengthKm: 3058, level: .medium
        ),
        RiverInfo(
            key: "river_yukon", shapeKey: "rivershape_yukon", shapeAssetName: "river_shape_yukon",
            names: ["en": "Yukon", "pl": "Jukon", "de": "Yukon", "es": "Yukón", "fr": "Yukon", "he": "יוקון"],
            sourceCountry: "Canada", isSourceUnambiguous: true,
            countries: ["Canada", "United States"],
            mouth: .waterBody(.beringSea),
            extraTributaries: [
                ["en": "Tanana", "pl": "Tanana", "de": "Tanana", "es": "Tanana", "fr": "Tanana", "he": "טננה"]
            ],
            region: "americas", lengthKm: 3190, level: .medium
        ),
        RiverInfo(
            key: "river_mackenzie", shapeKey: "rivershape_mackenzie", shapeAssetName: "river_shape_mackenzie",
            names: ["en": "Mackenzie", "pl": "Mackenzie", "de": "Mackenzie", "es": "Mackenzie", "fr": "Mackenzie", "he": "מקנזי"],
            sourceCountry: "Canada", isSourceUnambiguous: true,
            countries: ["Canada"],
            mouth: .waterBody(.beaufortSea),
            extraTributaries: [
                ["en": "Liard", "pl": "Liard", "de": "Liard", "es": "Liard", "fr": "Liard", "he": "ליארד"]
            ],
            region: "americas", lengthKm: 4241, level: .medium
        ),
        RiverInfo(
            key: "river_brahmaputra", shapeKey: "rivershape_brahmaputra", shapeAssetName: "river_shape_brahmaputra",
            names: ["en": "Brahmaputra", "pl": "Brahmaputra", "de": "Brahmaputra", "es": "Brahmaputra", "fr": "Brahmapoutre", "he": "ברהמפוטרה"],
            sourceCountry: "People's Republic of China", isSourceUnambiguous: true,
            countries: ["People's Republic of China", "India", "Bangladesh"],
            mouth: .waterBody(.bayOfBengal),
            extraTributaries: [
                ["en": "Subansiri", "pl": "Subansiri", "de": "Subansiri", "es": "Subansiri", "fr": "Subansiri", "he": "סובאנסירי"]
            ],
            region: "asia", lengthKm: 2900, level: .medium
        ),
        RiverInfo(
            key: "river_amur", shapeKey: "rivershape_amur", shapeAssetName: "river_shape_amur",
            names: ["en": "Amur", "pl": "Amur", "de": "Amur", "es": "Amur", "fr": "Amour", "he": "אמור"],
            sourceCountry: "Russia", isSourceUnambiguous: false,
            countries: ["Russia", "People's Republic of China"],
            mouth: .waterBody(.seaOfOkhotsk),
            extraTributaries: [
                ["en": "Songhua", "pl": "Sungari", "de": "Songhua", "es": "Songhua", "fr": "Songhua", "he": "סונגהואה"]
            ],
            region: "asia", lengthKm: 4444, level: .medium
        ),
        RiverInfo(
            key: "river_ob", shapeKey: "rivershape_ob", shapeAssetName: "river_shape_ob",
            names: ["en": "Ob", "pl": "Ob", "de": "Ob", "es": "Obi", "fr": "Ob", "he": "אוב"],
            sourceCountry: "Russia", isSourceUnambiguous: true,
            countries: ["Russia"],
            mouth: .waterBody(.karaSea),
            extraTributaries: [
                ["en": "Tom", "pl": "Tom", "de": "Tom", "es": "Tom", "fr": "Tom", "he": "טום"]
            ],
            region: "asia", lengthKm: 3650, level: .medium
        ),
        RiverInfo(
            key: "river_yenisei", shapeKey: "rivershape_yenisei", shapeAssetName: "river_shape_yenisei",
            names: ["en": "Yenisei", "pl": "Jenisej", "de": "Jenissei", "es": "Yeniséi", "fr": "Ienisseï", "he": "יניסיי"],
            sourceCountry: "Russia", isSourceUnambiguous: false,
            countries: ["Russia"],
            mouth: .waterBody(.karaSea),
            extraTributaries: [
                ["en": "Lower Tunguska", "pl": "Dolna Tunguzka", "de": "Untere Tunguska", "es": "Tunguska Inferior", "fr": "Toungouska Inférieure", "he": "טונגוסקה התחתונה"]
            ],
            region: "asia", lengthKm: 3487, level: .medium
        ),
        RiverInfo(
            key: "river_lena", shapeKey: "rivershape_lena", shapeAssetName: "river_shape_lena",
            names: ["en": "Lena", "pl": "Lena", "de": "Lena", "es": "Lena", "fr": "Léna", "he": "לנה"],
            sourceCountry: "Russia", isSourceUnambiguous: true,
            countries: ["Russia"],
            mouth: .waterBody(.laptevSea),
            extraTributaries: [
                ["en": "Aldan", "pl": "Ałdan", "de": "Aldan", "es": "Aldán", "fr": "Aldan", "he": "אלדן"]
            ],
            region: "asia", lengthKm: 4294, level: .medium
        ),
        RiverInfo(
            key: "river_murray", shapeKey: "rivershape_murray", shapeAssetName: "river_shape_murray",
            names: ["en": "Murray", "pl": "Murray", "de": "Murray", "es": "Murray", "fr": "Murray", "he": "מארי"],
            sourceCountry: "Australia", isSourceUnambiguous: true,
            countries: ["Australia"],
            mouth: .waterBody(.indianOcean),
            extraTributaries: [
                ["en": "Murrumbidgee", "pl": "Murrumbidgee", "de": "Murrumbidgee", "es": "Murrumbidgee", "fr": "Murrumbidgee", "he": "מורומבידג׳י"]
            ],
            region: "oceania", lengthKm: 2508, level: .medium
        ),
        RiverInfo(
            key: "river_ural", shapeKey: "rivershape_ural", shapeAssetName: "river_shape_ural",
            names: ["en": "Ural", "pl": "Ural", "de": "Ural", "es": "Ural", "fr": "Oural", "he": "אורל"],
            sourceCountry: "Russia", isSourceUnambiguous: true,
            countries: ["Russia", "Kazakhstan"],
            mouth: .waterBody(.caspianSea),
            extraTributaries: [
                ["en": "Sakmara", "pl": "Sakmara", "de": "Sakmara", "es": "Sakmara", "fr": "Sakmara", "he": "סאקמארה"]
            ],
            region: "europe", lengthKm: 2428, level: .medium
        ),
        RiverInfo(
            key: "river_sava", shapeKey: "rivershape_sava", shapeAssetName: "river_shape_sava",
            names: ["en": "Sava", "pl": "Sawa", "de": "Save", "es": "Sava", "fr": "Save", "he": "סאווה"],
            sourceCountry: "Slovenia", isSourceUnambiguous: true,
            countries: ["Slovenia", "Croatia", "Bosnia and Herzegovina", "Serbia"],
            mouth: .river(parentKey: "river_danube"),
            extraTributaries: [
                ["en": "Drina", "pl": "Drina", "de": "Drina", "es": "Drina", "fr": "Drina", "he": "דרינה"]
            ],
            region: "europe", lengthKm: 990, level: .medium
        ),
        RiverInfo(
            key: "river_tisza", shapeKey: "rivershape_tisza", shapeAssetName: "river_shape_tisza",
            names: ["en": "Tisza", "pl": "Cisa", "de": "Theiß", "es": "Tisza", "fr": "Tisza", "he": "טיסה"],
            sourceCountry: "Ukraine", isSourceUnambiguous: true,
            countries: ["Ukraine", "Romania", "Slovakia", "Hungary", "Serbia"],
            mouth: .river(parentKey: "river_danube"),
            extraTributaries: [
                ["en": "Mureș", "pl": "Marusza", "de": "Mieresch", "es": "Mureș", "fr": "Mureș", "he": "מורש"]
            ],
            region: "europe", lengthKm: 966, level: .medium
        ),
        RiverInfo(
            key: "river_main", shapeKey: "rivershape_main", shapeAssetName: "river_shape_main",
            names: ["en": "Main", "pl": "Men", "de": "Main", "es": "Meno", "fr": "Main", "he": "מיין"],
            sourceCountry: "Germany", isSourceUnambiguous: true,
            countries: ["Germany"],
            mouth: .river(parentKey: "river_rhine"),
            extraTributaries: [],
            region: "europe", lengthKm: 527, level: .medium
        ),

        // MARK: Hard (16)
        RiverInfo(
            key: "river_bug", shapeKey: "rivershape_bug", shapeAssetName: "river_shape_bug",
            names: ["en": "Bug", "pl": "Bug", "de": "Bug", "es": "Bug Occidental", "fr": "Boug occidental", "he": "בוג"],
            sourceCountry: "Ukraine", isSourceUnambiguous: true,
            countries: ["Ukraine", "Belarus", "Poland"],
            mouth: .river(parentKey: "river_narew"),
            extraTributaries: [],
            region: "europe", lengthKm: 772, level: .hard
        ),
        RiverInfo(
            key: "river_narew", shapeKey: "rivershape_narew", shapeAssetName: "river_shape_narew",
            names: ["en": "Narew", "pl": "Narew", "de": "Narew", "es": "Narew", "fr": "Narew", "he": "נרב"],
            sourceCountry: "Belarus", isSourceUnambiguous: true,
            countries: ["Belarus", "Poland"],
            mouth: .river(parentKey: "river_vistula"),
            extraTributaries: [],
            region: "europe", lengthKm: 484, level: .hard
        ),
        RiverInfo(
            key: "river_warta", shapeKey: "rivershape_warta", shapeAssetName: "river_shape_warta",
            names: ["en": "Warta", "pl": "Warta", "de": "Warthe", "es": "Varta", "fr": "Warta", "he": "ורטה"],
            sourceCountry: "Poland", isSourceUnambiguous: true,
            countries: ["Poland"],
            mouth: .river(parentKey: "river_oder"),
            extraTributaries: [
                ["en": "Noteć", "pl": "Noteć", "de": "Netze", "es": "Noteć", "fr": "Noteć", "he": "נוטץ׳"]
            ],
            region: "europe", lengthKm: 808, level: .hard
        ),
        RiverInfo(
            key: "river_san", shapeKey: "rivershape_san", shapeAssetName: "river_shape_san",
            names: ["en": "San", "pl": "San", "de": "San", "es": "San", "fr": "San", "he": "סאן"],
            sourceCountry: "Ukraine", isSourceUnambiguous: true,
            countries: ["Ukraine", "Poland"],
            mouth: .river(parentKey: "river_vistula"),
            extraTributaries: [],
            region: "europe", lengthKm: 443, level: .hard
        ),
        RiverInfo(
            key: "river_drava", shapeKey: "rivershape_drava", shapeAssetName: "river_shape_drava",
            names: ["en": "Drava", "pl": "Drawa", "de": "Drau", "es": "Drava", "fr": "Drave", "he": "דראווה"],
            sourceCountry: "Italy", isSourceUnambiguous: true,
            countries: ["Italy", "Austria", "Slovenia", "Croatia", "Hungary"],
            mouth: .river(parentKey: "river_danube"),
            extraTributaries: [],
            region: "europe", lengthKm: 710, level: .hard
        ),
        RiverInfo(
            key: "river_inn", shapeKey: "rivershape_inn", shapeAssetName: "river_shape_inn",
            names: ["en": "Inn", "pl": "Inn", "de": "Inn", "es": "Eno", "fr": "Inn", "he": "אין"],
            sourceCountry: "Switzerland", isSourceUnambiguous: true,
            countries: ["Switzerland", "Austria", "Germany"],
            mouth: .river(parentKey: "river_danube"),
            extraTributaries: [
                ["en": "Salzach", "pl": "Salzach", "de": "Salzach", "es": "Salzach", "fr": "Salzach", "he": "זלצאך"]
            ],
            region: "europe", lengthKm: 517, level: .hard
        ),
        RiverInfo(
            key: "river_moselle", shapeKey: "rivershape_moselle", shapeAssetName: "river_shape_moselle",
            names: ["en": "Moselle", "pl": "Mozela", "de": "Mosel", "es": "Mosela", "fr": "Moselle", "he": "מוזל"],
            sourceCountry: "France", isSourceUnambiguous: true,
            countries: ["France", "Luxembourg", "Germany"],
            mouth: .river(parentKey: "river_rhine"),
            extraTributaries: [],
            region: "europe", lengthKm: 544, level: .hard
        ),
        RiverInfo(
            key: "river_weser", shapeKey: "rivershape_weser", shapeAssetName: "river_shape_weser",
            names: ["en": "Weser", "pl": "Wezera", "de": "Weser", "es": "Weser", "fr": "Weser", "he": "וזר"],
            sourceCountry: "Germany", isSourceUnambiguous: true,
            countries: ["Germany"],
            mouth: .waterBody(.northSea),
            extraTributaries: [],
            region: "europe", lengthKm: 452, level: .hard
        ),
        RiverInfo(
            key: "river_severn", shapeKey: "rivershape_severn", shapeAssetName: "river_shape_severn",
            names: ["en": "Severn", "pl": "Severn", "de": "Severn", "es": "Severn", "fr": "Severn", "he": "סוורן"],
            sourceCountry: "United Kingdom", isSourceUnambiguous: true,
            countries: ["United Kingdom"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [],
            region: "europe", lengthKm: 354, level: .hard
        ),
        RiverInfo(
            key: "river_shannon", shapeKey: "rivershape_shannon", shapeAssetName: "river_shape_shannon",
            names: ["en": "Shannon", "pl": "Shannon", "de": "Shannon", "es": "Shannon", "fr": "Shannon", "he": "שנון"],
            sourceCountry: "Ireland", isSourceUnambiguous: true,
            countries: ["Ireland"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [],
            region: "europe", lengthKm: 360, level: .hard
        ),
        RiverInfo(
            key: "river_guadiana", shapeKey: "rivershape_guadiana", shapeAssetName: "river_shape_guadiana",
            names: ["en": "Guadiana", "pl": "Gwadiana", "de": "Guadiana", "es": "Guadiana", "fr": "Guadiana", "he": "גוודיאנה"],
            sourceCountry: "Spain", isSourceUnambiguous: true,
            countries: ["Spain", "Portugal"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [],
            region: "europe", lengthKm: 742, level: .hard
        ),
        RiverInfo(
            key: "river_guadalquivir", shapeKey: "rivershape_guadalquivir", shapeAssetName: "river_shape_guadalquivir",
            names: ["en": "Guadalquivir", "pl": "Gwadalkiwir", "de": "Guadalquivir", "es": "Guadalquivir", "fr": "Guadalquivir", "he": "גוודלקיוויר"],
            sourceCountry: "Spain", isSourceUnambiguous: true,
            countries: ["Spain"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [],
            region: "europe", lengthKm: 657, level: .hard
        ),
        RiverInfo(
            key: "river_maritsa", shapeKey: "rivershape_maritsa", shapeAssetName: "river_shape_maritsa",
            names: ["en": "Maritsa", "pl": "Marica", "de": "Mariza", "es": "Maritsa", "fr": "Maritsa", "he": "מריצה"],
            sourceCountry: "Bulgaria", isSourceUnambiguous: true,
            countries: ["Bulgaria", "Greece", "Turkey"],
            mouth: .waterBody(.aegeanSea),
            extraTributaries: [],
            region: "europe", lengthKm: 480, level: .hard
        ),
        RiverInfo(
            key: "river_vardar", shapeKey: "rivershape_vardar", shapeAssetName: "river_shape_vardar",
            names: ["en": "Vardar", "pl": "Wardar", "de": "Vardar", "es": "Vardar", "fr": "Vardar", "he": "ורדר"],
            sourceCountry: "Macedonia", isSourceUnambiguous: true,
            countries: ["Macedonia", "Greece"],
            mouth: .waterBody(.aegeanSea),
            extraTributaries: [],
            region: "europe", lengthKm: 388, level: .hard
        ),
        RiverInfo(
            key: "river_jordan", shapeKey: "rivershape_jordan", shapeAssetName: "river_shape_jordan",
            names: ["en": "Jordan", "pl": "Jordan", "de": "Jordan", "es": "Jordán", "fr": "Jourdain", "he": "ירדן"],
            sourceCountry: "Syria", isSourceUnambiguous: false,
            countries: ["Syria", "Israel", "Palestine", "Jordan"],
            mouth: .waterBody(.deadSea),
            extraTributaries: [
                ["en": "Yarmouk", "pl": "Jarmuk", "de": "Jarmuk", "es": "Yarmuk", "fr": "Yarmouk", "he": "ירמוך"]
            ],
            region: "asia", lengthKm: 251, level: .hard
        ),
        RiverInfo(
            key: "river_irrawaddy", shapeKey: "rivershape_irrawaddy", shapeAssetName: "river_shape_irrawaddy",
            names: ["en": "Irrawaddy", "pl": "Irawadi", "de": "Irrawaddy", "es": "Irawadi", "fr": "Irrawaddy", "he": "אירוואדי"],
            sourceCountry: "Myanmar", isSourceUnambiguous: true,
            countries: ["Myanmar"],
            mouth: .waterBody(.andamanSea),
            extraTributaries: [
                ["en": "Chindwin", "pl": "Czindwin", "de": "Chindwin", "es": "Chindwin", "fr": "Chindwin", "he": "צ׳ינדווין"]
            ],
            region: "asia", lengthKm: 2170, level: .hard
        ),

        // MARK: Ultimate (16)
        RiverInfo(
            key: "river_limpopo", shapeKey: "rivershape_limpopo", shapeAssetName: "river_shape_limpopo",
            names: ["en": "Limpopo", "pl": "Limpopo", "de": "Limpopo", "es": "Limpopo", "fr": "Limpopo", "he": "לימפופו"],
            sourceCountry: "South Africa", isSourceUnambiguous: true,
            countries: ["South Africa", "Botswana", "Zimbabwe", "Mozambique"],
            mouth: .waterBody(.indianOcean),
            extraTributaries: [],
            region: "africa", lengthKm: 1750, level: .ultimate
        ),
        RiverInfo(
            key: "river_orange", shapeKey: "rivershape_orange", shapeAssetName: "river_shape_orange",
            names: ["en": "Orange", "pl": "Oranje", "de": "Oranje", "es": "Orange", "fr": "Orange", "he": "אורנג׳"],
            sourceCountry: "Lesotho", isSourceUnambiguous: true,
            countries: ["Lesotho", "South Africa", "Namibia"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [
                ["en": "Vaal", "pl": "Vaal", "de": "Vaal", "es": "Vaal", "fr": "Vaal", "he": "ואל"]
            ],
            region: "africa", lengthKm: 2200, level: .ultimate
        ),
        RiverInfo(
            key: "river_senegal", shapeKey: "rivershape_senegal", shapeAssetName: "river_shape_senegal",
            names: ["en": "Senegal", "pl": "Senegal", "de": "Senegal", "es": "Senegal", "fr": "Sénégal", "he": "סנגל"],
            sourceCountry: "Mali", isSourceUnambiguous: false,
            countries: ["Mali", "Senegal", "Mauritania"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [],
            region: "africa", lengthKm: 1086, level: .ultimate
        ),
        RiverInfo(
            key: "river_volta", shapeKey: "rivershape_volta", shapeAssetName: "river_shape_volta",
            names: ["en": "Volta", "pl": "Wolta", "de": "Volta", "es": "Volta", "fr": "Volta", "he": "וולטה"],
            sourceCountry: "Burkina Faso", isSourceUnambiguous: true,
            countries: ["Burkina Faso", "Ghana"],
            mouth: .waterBody(.gulfOfGuinea),
            extraTributaries: [],
            region: "africa", lengthKm: 1500, level: .ultimate
        ),
        RiverInfo(
            key: "river_blue_nile", shapeKey: "rivershape_blue_nile", shapeAssetName: "river_shape_blue_nile",
            names: ["en": "Blue Nile", "pl": "Nil Błękitny", "de": "Blauer Nil", "es": "Nilo Azul", "fr": "Nil Bleu", "he": "הנילוס הכחול"],
            sourceCountry: "Ethiopia", isSourceUnambiguous: true,
            countries: ["Ethiopia", "Sudan"],
            mouth: .river(parentKey: "river_nile"),
            extraTributaries: [],
            region: "africa", lengthKm: 1450, level: .ultimate
        ),
        RiverInfo(
            key: "river_white_nile", shapeKey: "rivershape_white_nile", shapeAssetName: "river_shape_white_nile",
            names: ["en": "White Nile", "pl": "Nil Biały", "de": "Weißer Nil", "es": "Nilo Blanco", "fr": "Nil Blanc", "he": "הנילוס הלבן"],
            sourceCountry: "Uganda", isSourceUnambiguous: false,
            countries: ["Uganda", "Sudan"],
            mouth: .river(parentKey: "river_nile"),
            extraTributaries: [],
            region: "africa", lengthKm: 3700, level: .ultimate
        ),
        RiverInfo(
            key: "river_kasai", shapeKey: "rivershape_kasai", shapeAssetName: "river_shape_kasai",
            names: ["en": "Kasai", "pl": "Kasai", "de": "Kassai", "es": "Kasai", "fr": "Kasaï", "he": "קסאי"],
            sourceCountry: "Angola", isSourceUnambiguous: true,
            countries: ["Angola", "Democratic Republic of the Congo"],
            mouth: .river(parentKey: "river_congo"),
            extraTributaries: [],
            region: "africa", lengthKm: 2153, level: .ultimate
        ),
        RiverInfo(
            key: "river_benue", shapeKey: "rivershape_benue", shapeAssetName: "river_shape_benue",
            names: ["en": "Benue", "pl": "Benue", "de": "Benue", "es": "Benue", "fr": "Bénoué", "he": "בנואה"],
            sourceCountry: "Cameroon", isSourceUnambiguous: true,
            countries: ["Cameroon", "Nigeria"],
            mouth: .river(parentKey: "river_niger"),
            extraTributaries: [],
            region: "africa", lengthKm: 1400, level: .ultimate
        ),
        RiverInfo(
            key: "river_ohio", shapeKey: "rivershape_ohio", shapeAssetName: "river_shape_ohio",
            names: ["en": "Ohio", "pl": "Ohio", "de": "Ohio", "es": "Ohio", "fr": "Ohio", "he": "אוהיו"],
            sourceCountry: "United States", isSourceUnambiguous: true,
            countries: ["United States"],
            mouth: .river(parentKey: "river_mississippi"),
            extraTributaries: [
                ["en": "Tennessee", "pl": "Tennessee", "de": "Tennessee", "es": "Tennessee", "fr": "Tennessee", "he": "טנסי"]
            ],
            region: "americas", lengthKm: 1579, level: .ultimate
        ),
        RiverInfo(
            key: "river_godavari", shapeKey: "rivershape_godavari", shapeAssetName: "river_shape_godavari",
            names: ["en": "Godavari", "pl": "Godawari", "de": "Godavari", "es": "Godavari", "fr": "Godavari", "he": "גודאוורי"],
            sourceCountry: "India", isSourceUnambiguous: true,
            countries: ["India"],
            mouth: .waterBody(.bayOfBengal),
            extraTributaries: [],
            region: "asia", lengthKm: 1465, level: .ultimate
        ),
        RiverInfo(
            key: "river_krishna", shapeKey: "rivershape_krishna", shapeAssetName: "river_shape_krishna",
            names: ["en": "Krishna", "pl": "Kryszna", "de": "Krishna", "es": "Krishna", "fr": "Krishna", "he": "קרישנה"],
            sourceCountry: "India", isSourceUnambiguous: true,
            countries: ["India"],
            mouth: .waterBody(.bayOfBengal),
            extraTributaries: [],
            region: "asia", lengthKm: 1400, level: .ultimate
        ),
        RiverInfo(
            key: "river_yamuna", shapeKey: "rivershape_yamuna", shapeAssetName: "river_shape_yamuna",
            names: ["en": "Yamuna", "pl": "Jamuna", "de": "Yamuna", "es": "Yamuna", "fr": "Yamuna", "he": "יאמונה"],
            sourceCountry: "India", isSourceUnambiguous: true,
            countries: ["India"],
            mouth: .river(parentKey: "river_ganges"),
            extraTributaries: [
                ["en": "Chambal", "pl": "Czambal", "de": "Chambal", "es": "Chambal", "fr": "Chambal", "he": "צ׳אמבל"]
            ],
            region: "asia", lengthKm: 1376, level: .ultimate
        ),
        RiverInfo(
            key: "river_sutlej", shapeKey: "rivershape_sutlej", shapeAssetName: "river_shape_sutlej",
            names: ["en": "Sutlej", "pl": "Satledź", "de": "Satluj", "es": "Sutlej", "fr": "Sutlej", "he": "סטלג׳"],
            sourceCountry: "People's Republic of China", isSourceUnambiguous: true,
            countries: ["People's Republic of China", "India", "Pakistan"],
            mouth: .river(parentKey: "river_indus"),
            extraTributaries: [],
            region: "asia", lengthKm: 1450, level: .ultimate
        ),
        RiverInfo(
            key: "river_salween", shapeKey: "rivershape_salween", shapeAssetName: "river_shape_salween",
            names: ["en": "Salween", "pl": "Saluin", "de": "Saluen", "es": "Saluén", "fr": "Salouen", "he": "סלווין"],
            sourceCountry: "People's Republic of China", isSourceUnambiguous: true,
            countries: ["People's Republic of China", "Myanmar", "Thailand"],
            mouth: .waterBody(.andamanSea),
            extraTributaries: [],
            region: "asia", lengthKm: 2815, level: .ultimate
        ),
        RiverInfo(
            key: "river_red_vn", shapeKey: "rivershape_red_vn", shapeAssetName: "river_shape_red_vn",
            names: ["en": "Red River (Asia)", "pl": "Rzeka Czerwona", "de": "Roter Fluss", "es": "Río Rojo (Asia)", "fr": "Fleuve Rouge", "he": "הנהר האדום (וייטנאם)"],
            sourceCountry: "People's Republic of China", isSourceUnambiguous: true,
            countries: ["People's Republic of China", "Vietnam"],
            mouth: .waterBody(.southChinaSea),
            extraTributaries: [],
            region: "asia", lengthKm: 1149, level: .ultimate
        ),
        RiverInfo(
            key: "river_syr_darya", shapeKey: "rivershape_syr_darya", shapeAssetName: "river_shape_syr_darya",
            names: ["en": "Syr Darya", "pl": "Syr-daria", "de": "Syrdarja", "es": "Sir Daria", "fr": "Syr-Daria", "he": "סיר דריה"],
            sourceCountry: "Kyrgyzstan", isSourceUnambiguous: false,
            countries: ["Kyrgyzstan", "Uzbekistan", "Tajikistan", "Kazakhstan"],
            mouth: .waterBody(.aralSea),
            extraTributaries: [],
            region: "asia", lengthKm: 2212, level: .ultimate
        ),

        // MARK: Godlike (16)
        RiverInfo(
            key: "river_amu_darya", shapeKey: "rivershape_amu_darya", shapeAssetName: "river_shape_amu_darya",
            names: ["en": "Amu Darya", "pl": "Amu-daria", "de": "Amudarja", "es": "Amu Daria", "fr": "Amou-Daria", "he": "אמו דריה"],
            sourceCountry: "Tajikistan", isSourceUnambiguous: false,
            countries: ["Tajikistan", "Afghanistan", "Uzbekistan", "Turkmenistan"],
            mouth: .waterBody(.aralSea),
            extraTributaries: [],
            region: "asia", lengthKm: 2540, level: .godlike
        ),
        RiverInfo(
            key: "river_irtysh", shapeKey: "rivershape_irtysh", shapeAssetName: "river_shape_irtysh",
            names: ["en": "Irtysh", "pl": "Irtysz", "de": "Irtysch", "es": "Irtish", "fr": "Irtych", "he": "אירטיש"],
            sourceCountry: "People's Republic of China", isSourceUnambiguous: true,
            countries: ["People's Republic of China", "Kazakhstan", "Russia"],
            mouth: .river(parentKey: "river_ob"),
            extraTributaries: [
                ["en": "Tobol", "pl": "Toboł", "de": "Tobol", "es": "Tobol", "fr": "Tobol", "he": "טובול"]
            ],
            region: "asia", lengthKm: 4248, level: .godlike
        ),
        RiverInfo(
            key: "river_angara", shapeKey: "rivershape_angara", shapeAssetName: "river_shape_angara",
            names: ["en": "Angara", "pl": "Angara", "de": "Angara", "es": "Angará", "fr": "Angara", "he": "אנגרה"],
            sourceCountry: "Russia", isSourceUnambiguous: true,
            countries: ["Russia"],
            mouth: .river(parentKey: "river_yenisei"),
            extraTributaries: [],
            region: "asia", lengthKm: 1779, level: .godlike
        ),
        RiverInfo(
            key: "river_kolyma", shapeKey: "rivershape_kolyma", shapeAssetName: "river_shape_kolyma",
            names: ["en": "Kolyma", "pl": "Kołyma", "de": "Kolyma", "es": "Kolimá", "fr": "Kolyma", "he": "קולימה"],
            sourceCountry: "Russia", isSourceUnambiguous: true,
            countries: ["Russia"],
            mouth: .waterBody(.eastSiberianSea),
            extraTributaries: [],
            region: "asia", lengthKm: 2129, level: .godlike
        ),
        RiverInfo(
            key: "river_pechora", shapeKey: "rivershape_pechora", shapeAssetName: "river_shape_pechora",
            names: ["en": "Pechora", "pl": "Peczora", "de": "Petschora", "es": "Pechora", "fr": "Petchora", "he": "פצ׳ורה"],
            sourceCountry: "Russia", isSourceUnambiguous: true,
            countries: ["Russia"],
            mouth: .waterBody(.arcticOcean),
            extraTributaries: [],
            region: "europe", lengthKm: 1809, level: .godlike
        ),
        RiverInfo(
            key: "river_dniester", shapeKey: "rivershape_dniester", shapeAssetName: "river_shape_dniester",
            names: ["en": "Dniester", "pl": "Dniestr", "de": "Dnister", "es": "Dniéster", "fr": "Dniestr", "he": "דנייסטר"],
            sourceCountry: "Ukraine", isSourceUnambiguous: true,
            countries: ["Ukraine", "Moldova"],
            mouth: .waterBody(.blackSea),
            extraTributaries: [],
            region: "europe", lengthKm: 1362, level: .godlike
        ),
        RiverInfo(
            key: "river_daugava", shapeKey: "rivershape_daugava", shapeAssetName: "river_shape_daugava",
            names: ["en": "Daugava", "pl": "Dźwina", "de": "Düna", "es": "Daugava", "fr": "Daugava", "he": "דאוגאבה"],
            sourceCountry: "Russia", isSourceUnambiguous: true,
            countries: ["Russia", "Belarus", "Latvia"],
            mouth: .waterBody(.balticSea),
            extraTributaries: [],
            region: "europe", lengthKm: 1020, level: .godlike
        ),
        RiverInfo(
            key: "river_neman", shapeKey: "rivershape_neman", shapeAssetName: "river_shape_neman",
            names: ["en": "Neman", "pl": "Niemen", "de": "Memel", "es": "Niemen", "fr": "Niémen", "he": "נימן"],
            sourceCountry: "Belarus", isSourceUnambiguous: true,
            countries: ["Belarus", "Lithuania", "Russia"],
            mouth: .waterBody(.balticSea),
            extraTributaries: [],
            region: "europe", lengthKm: 937, level: .godlike
        ),
        RiverInfo(
            key: "river_prut", shapeKey: "rivershape_prut", shapeAssetName: "river_shape_prut",
            names: ["en": "Prut", "pl": "Prut", "de": "Pruth", "es": "Prut", "fr": "Prout", "he": "פרוט"],
            sourceCountry: "Ukraine", isSourceUnambiguous: true,
            countries: ["Ukraine", "Romania", "Moldova"],
            mouth: .river(parentKey: "river_danube"),
            extraTributaries: [],
            region: "europe", lengthKm: 953, level: .godlike
        ),
        RiverInfo(
            key: "river_sao_francisco", shapeKey: "rivershape_sao_francisco", shapeAssetName: "river_shape_sao_francisco",
            names: ["en": "São Francisco", "pl": "São Francisco", "de": "São Francisco", "es": "São Francisco", "fr": "São Francisco", "he": "סאו פרנסיסקו"],
            sourceCountry: "Brazil", isSourceUnambiguous: true,
            countries: ["Brazil"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [],
            region: "americas", lengthKm: 2914, level: .godlike
        ),
        RiverInfo(
            key: "river_madeira", shapeKey: "rivershape_madeira", shapeAssetName: "river_shape_madeira",
            names: ["en": "Madeira", "pl": "Madeira", "de": "Madeira", "es": "Madeira", "fr": "Madeira", "he": "מדיירה"],
            sourceCountry: "Bolivia", isSourceUnambiguous: false,
            countries: ["Bolivia", "Brazil"],
            mouth: .river(parentKey: "river_amazon"),
            extraTributaries: [],
            region: "americas", lengthKm: 3380, level: .godlike
        ),
        RiverInfo(
            key: "river_rio_negro", shapeKey: "rivershape_rio_negro", shapeAssetName: "river_shape_rio_negro",
            names: ["en": "Rio Negro", "pl": "Rio Negro", "de": "Rio Negro", "es": "Río Negro", "fr": "Rio Negro", "he": "ריו נגרו"],
            sourceCountry: "Colombia", isSourceUnambiguous: true,
            countries: ["Colombia", "Venezuela", "Brazil"],
            mouth: .river(parentKey: "river_amazon"),
            extraTributaries: [],
            region: "americas", lengthKm: 2250, level: .godlike
        ),
        RiverInfo(
            key: "river_paraguay", shapeKey: "rivershape_paraguay", shapeAssetName: "river_shape_paraguay",
            names: ["en": "Paraguay", "pl": "Paragwaj", "de": "Paraguay", "es": "Paraguay", "fr": "Paraguay", "he": "פרגוואי"],
            sourceCountry: "Brazil", isSourceUnambiguous: true,
            countries: ["Brazil", "Bolivia", "Paraguay", "Argentina"],
            mouth: .river(parentKey: "river_parana"),
            extraTributaries: [],
            region: "americas", lengthKm: 2621, level: .godlike
        ),
        RiverInfo(
            key: "river_uruguay", shapeKey: "rivershape_uruguay", shapeAssetName: "river_shape_uruguay",
            names: ["en": "Uruguay", "pl": "Urugwaj", "de": "Uruguay", "es": "Uruguay", "fr": "Uruguay", "he": "אורוגוואי"],
            sourceCountry: "Brazil", isSourceUnambiguous: true,
            countries: ["Brazil", "Argentina", "Uruguay"],
            mouth: .waterBody(.atlanticOcean),
            extraTributaries: [],
            region: "americas", lengthKm: 1838, level: .godlike
        ),
        RiverInfo(
            key: "river_darling", shapeKey: "rivershape_darling", shapeAssetName: "river_shape_darling",
            names: ["en": "Darling", "pl": "Darling", "de": "Darling", "es": "Darling", "fr": "Darling", "he": "דרלינג"],
            sourceCountry: "Australia", isSourceUnambiguous: true,
            countries: ["Australia"],
            mouth: .river(parentKey: "river_murray"),
            extraTributaries: [],
            region: "oceania", lengthKm: 1472, level: .godlike
        ),
        RiverInfo(
            key: "river_columbia", shapeKey: "rivershape_columbia", shapeAssetName: "river_shape_columbia",
            names: ["en": "Columbia", "pl": "Kolumbia", "de": "Columbia", "es": "Columbia", "fr": "Columbia", "he": "קולומביה"],
            sourceCountry: "Canada", isSourceUnambiguous: true,
            countries: ["Canada", "United States"],
            mouth: .waterBody(.pacificOcean),
            extraTributaries: [
                ["en": "Snake", "pl": "Snake", "de": "Snake", "es": "Snake", "fr": "Snake", "he": "סנייק"]
            ],
            region: "americas", lengthKm: 2000, level: .godlike
        )
    ]

    // MARK: - Lookup & Localization Helpers

    func riverByKey(_ key: String) -> RiverInfo? {
        Self.riverIndexByKey[key]
    }

    func worldRiversPool(for level: GameLevel) -> [RiverInfo] {
        Self.riverStorage.filter { $0.level == level }
    }

    func riverShapesPool(for level: GameLevel) -> [RiverInfo] {
        Self.riverStorage.filter { $0.level == level }
    }

    func localizedRiverName(for river: RiverInfo) -> String {
        let lang = currentPreferredLanguageCode()
        return river.names[lang] ?? river.names["en"] ?? river.key
    }

    func localizedWaterBodyName(for body: WaterBody) -> String {
        let lang = currentPreferredLanguageCode()
        return body.names[lang] ?? body.names["en"] ?? body.rawValue
    }

    func localizedRiverMouth(for river: RiverInfo) -> String {
        switch river.mouth {
        case .waterBody(let body):
            return localizedWaterBodyName(for: body)
        case .river(let parentKey):
            if let parent = riverByKey(parentKey) {
                return localizedRiverName(for: parent)
            }
            return parentKey
        }
    }

    func localizedRiverRegion(for region: String) -> String {
        switch region {
        case "europe": return NSLocalizedString("river_region_europe", comment: "Europe")
        case "americas": return NSLocalizedString("river_region_americas", comment: "Americas")
        case "asia": return NSLocalizedString("river_region_asia", comment: "Asia")
        case "africa": return NSLocalizedString("river_region_africa", comment: "Africa")
        case "oceania": return NSLocalizedString("river_region_oceania", comment: "Oceania")
        default: return region.capitalized
        }
    }

    func directTributaries(of river: RiverInfo) -> [RiverInfo] {
        Self.riverStorage.filter {
            if case .river(let parentKey) = $0.mouth {
                return parentKey == river.key
            }
            return false
        }
    }

    func allTransitiveTributaryKeys(of river: RiverInfo) -> Set<String> {
        var result = Set<String>()
        var queue = directTributaries(of: river).map { $0.key }
        while let currentKey = queue.popLast() {
            if result.insert(currentKey).inserted, let currentRiver = riverByKey(currentKey) {
                queue.append(contentsOf: directTributaries(of: currentRiver).map { $0.key })
            }
        }
        return result
    }

    func allAncestorKeys(of river: RiverInfo) -> Set<String> {
        var result = Set<String>()
        var current = river
        while case .river(let parentKey) = current.mouth,
              !result.contains(parentKey),
              let parent = riverByKey(parentKey) {
            result.insert(parentKey)
            current = parent
        }
        return result
    }

    func localizedTributaryNames(for river: RiverInfo) -> [String] {
        let lang = currentPreferredLanguageCode()
        var names: [String] = []
        var seen = Set<String>()
        for child in directTributaries(of: river) {
            let name = localizedRiverName(for: child)
            let key = name.lowercased()
            if seen.insert(key).inserted {
                names.append(name)
            }
        }
        for extra in river.extraTributaries {
            let name = extra[lang] ?? extra["en"] ?? ""
            guard !name.isEmpty else { continue }
            let key = name.lowercased()
            if seen.insert(key).inserted {
                names.append(name)
            }
        }
        return names
    }

    func riversFlowingThrough(country: String) -> [RiverInfo] {
        Self.riverStorage.filter { $0.countries.contains(country) }
    }

    private func riverRegionCountries(for region: String) -> [String] {
        switch region {
        case "europe":
            return [
                "Poland", "Germany", "France", "Spain", "Portugal", "Italy", "Switzerland", "Austria",
                "Czech Republic", "Slovakia", "Hungary", "Netherlands", "Belgium", "Luxembourg", "Denmark",
                "Sweden", "Norway", "Finland", "Ireland", "United Kingdom", "Ukraine", "Belarus",
                "Lithuania", "Latvia", "Estonia", "Romania", "Bulgaria", "Greece", "Croatia", "Slovenia",
                "Serbia", "Bosnia and Herzegovina", "Montenegro", "Albania", "Macedonia", "Moldova",
                "Liechtenstein", "Russia"
            ]
        case "americas":
            return [
                "United States", "Canada", "Mexico", "Brazil", "Argentina", "Chile", "Peru", "Colombia",
                "Venezuela", "Bolivia", "Paraguay", "Uruguay", "Ecuador", "Guyana", "Suriname"
            ]
        case "asia":
            return [
                "People's Republic of China", "India", "Russia", "Pakistan", "Afghanistan", "Iran",
                "Turkey", "Iraq", "Syria", "Jordan", "Israel", "Palestine", "Kazakhstan", "Uzbekistan",
                "Kyrgyzstan", "Tajikistan", "Turkmenistan", "Mongolia", "Nepal", "Bhutan", "Bangladesh",
                "Myanmar", "Thailand", "Laos", "Vietnam", "Cambodia", "Malaysia", "Japan", "South Korea"
            ]
        case "africa":
            return [
                "Egypt", "Sudan", "Ethiopia", "Uganda", "Kenya", "Tanzania", "Democratic Republic of the Congo",
                "Republic of the Congo", "Angola", "Zambia", "Zimbabwe", "Mozambique", "Namibia", "Botswana",
                "South Africa", "Lesotho", "Nigeria", "Niger", "Mali", "Guinea", "Benin", "Cameroon",
                "Ghana", "Burkina Faso", "Senegal", "Mauritania", "Algeria", "Morocco", "Libya", "Chad"
            ]
        case "oceania":
            return ["Australia", "New Zealand", "Papua New Guinea", "Indonesia", "Philippines", "Fiji"]
        default:
            return allCountries
        }
    }

    // MARK: - 47. World Rivers Generator

    func generateWorldRivers(level: GameLevel, maxTime: Double) -> Question {
        let pool = worldRiversPool(for: level)
        let river = pool.randomElement() ?? Self.riverStorage[0]
        return makeWorldRiverQuestion(from: river, level: level, maxTime: maxTime)
    }

    func makeWorldRiverQuestion(from river: RiverInfo, level: GameLevel, maxTime: Double) -> Question {
        var eligible: [RiverQuestionKind] = []

        if river.isSourceUnambiguous {
            eligible.append(.sourceCountry)
        }
        if case .waterBody = river.mouth {
            eligible.append(.mouthWaterBody)
        }
        eligible.append(.countriesOfRiver)

        if level >= .easy {
            eligible.append(.riversInCountry)
            if case .river = river.mouth {
                eligible.append(.flowsIntoRiver)
            }
        }
        if level >= .medium, !localizedTributaryNames(for: river).isEmpty {
            eligible.append(.tributariesOfRiver)
        }

        let chosenKind = eligible.randomElement() ?? .countriesOfRiver
        switch chosenKind {
        case .riversInCountry:
            return makeRiversInCountryQuestion(for: river, maxTime: maxTime)
        case .countriesOfRiver:
            return makeCountriesOfRiverQuestion(for: river, level: level, maxTime: maxTime)
        case .sourceCountry:
            return makeRiverSourceQuestion(for: river, level: level, maxTime: maxTime)
        case .mouthWaterBody:
            if case .waterBody(let body) = river.mouth {
                return makeRiverMouthQuestion(for: river, waterBody: body, maxTime: maxTime)
            }
            return makeCountriesOfRiverQuestion(for: river, level: level, maxTime: maxTime)
        case .flowsIntoRiver:
            if case .river(let parentKey) = river.mouth, let parent = riverByKey(parentKey) {
                return makeRiverFlowsIntoRiverQuestion(for: river, parent: parent, maxTime: maxTime)
            }
            return makeCountriesOfRiverQuestion(for: river, level: level, maxTime: maxTime)
        case .tributariesOfRiver:
            return makeRiverTributariesQuestion(for: river, maxTime: maxTime)
        }
    }

    private func makeRiversInCountryQuestion(for river: RiverInfo, maxTime: Double) -> Question {
        let multiRiverCountries = river.countries.filter { riversFlowingThrough(country: $0).count >= 2 }
        let targetCountry = (multiRiverCountries.isEmpty ? river.countries : multiRiverCountries).randomElement() ?? river.sourceCountry

        let matching = riversFlowingThrough(country: targetCountry)
        let maxCorrect = min(4, matching.count)
        let desiredCorrect = maxCorrect >= 2 ? Int.random(in: 1...maxCorrect) : 1

        var chosenCorrect: [RiverInfo] = [river]
        var usedKeys = Set<String>([river.key])
        var usedNames = Set<String>([localizedRiverName(for: river).lowercased()])

        for candidate in matching.shuffled() where chosenCorrect.count < desiredCorrect {
            let nameLower = localizedRiverName(for: candidate).lowercased()
            if !usedKeys.contains(candidate.key) && !usedNames.contains(nameLower) {
                usedKeys.insert(candidate.key)
                usedNames.insert(nameLower)
                chosenCorrect.append(candidate)
            }
        }

        let sameRegionDecoys = Self.riverStorage
            .filter { $0.region == river.region && !$0.countries.contains(targetCountry) }
            .shuffled()
        let otherDecoys = Self.riverStorage
            .filter { $0.region != river.region && !$0.countries.contains(targetCountry) }
            .shuffled()

        let neededDecoys = 4 - chosenCorrect.count
        var chosenDecoys: [RiverInfo] = []
        for candidate in (sameRegionDecoys + otherDecoys) where chosenDecoys.count < neededDecoys {
            let nameLower = localizedRiverName(for: candidate).lowercased()
            if !usedKeys.contains(candidate.key) && !usedNames.contains(nameLower) {
                usedKeys.insert(candidate.key)
                usedNames.insert(nameLower)
                chosenDecoys.append(candidate)
            }
        }

        var combined: [(String, Bool)] = chosenCorrect.map { (localizedRiverName(for: $0), true) }
            + chosenDecoys.map { (localizedRiverName(for: $0), false) }
        combined.shuffle()

        var correctIndices = Set<Int>()
        for (idx, item) in combined.enumerated() where item.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: river.key,
            text: localizedCountryName(for: targetCountry),
            subtext: NSLocalizedString("prompt_river_select_in_country", comment: "Select all rivers flowing through this country"),
            options: combined.map { $0.0 },
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    private func makeCountriesOfRiverQuestion(for river: RiverInfo, level: GameLevel, maxTime: Double) -> Question {
        let validCountries = river.countries.filter { allCountries.contains($0) }
        let validSet = Set(validCountries)

        if level == .beginner {
            let correctCountry = validCountries.randomElement() ?? river.sourceCountry
            let correctLocalized = localizedCountryName(for: correctCountry)
            let regionDecoys = riverRegionCountries(for: river.region)
                .filter { !validSet.contains($0) && allCountries.contains($0) }
                .shuffled()
            let fallbackDecoys = allCountries
                .filter { !validSet.contains($0) }
                .shuffled()
            let distractors = (regionDecoys + fallbackDecoys).map { localizedCountryName(for: $0) }
            let options = makeStringOptions(correct: correctLocalized, distractors: distractors)
            let correctIdx = options.firstIndex(of: correctLocalized) ?? 0

            return Question(
                itemKey: river.key,
                text: localizedRiverName(for: river),
                subtext: NSLocalizedString("prompt_river_country_single", comment: "Which country does this river flow through?"),
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime
            )
        }

        let maxCorrect = min(4, validCountries.count)
        let desiredCorrect = maxCorrect >= 2 ? Int.random(in: 1...maxCorrect) : 1
        let chosenCorrect = Array(validCountries.shuffled().prefix(desiredCorrect))

        let regionDecoys = riverRegionCountries(for: river.region)
            .filter { !validSet.contains($0) && allCountries.contains($0) }
            .shuffled()
        let fallbackDecoys = allCountries
            .filter { !validSet.contains($0) }
            .shuffled()

        let neededDecoys = 4 - chosenCorrect.count
        var chosenDecoys: [String] = []
        var usedRaw = Set<String>(chosenCorrect)
        var usedNames = Set<String>(chosenCorrect.map { localizedCountryName(for: $0).lowercased() })
        for candidate in (regionDecoys + fallbackDecoys) where chosenDecoys.count < neededDecoys {
            let localized = localizedCountryName(for: candidate)
            let lower = localized.lowercased()
            if !usedRaw.contains(candidate) && !usedNames.contains(lower) {
                usedRaw.insert(candidate)
                usedNames.insert(lower)
                chosenDecoys.append(candidate)
            }
        }

        var combined: [(String, Bool)] = chosenCorrect.map { (localizedCountryName(for: $0), true) }
            + chosenDecoys.map { (localizedCountryName(for: $0), false) }
        combined.shuffle()

        var correctIndices = Set<Int>()
        for (idx, item) in combined.enumerated() where item.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: river.key,
            text: localizedRiverName(for: river),
            subtext: NSLocalizedString("prompt_river_select_countries", comment: "Select all countries this river flows through"),
            options: combined.map { $0.0 },
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    private func makeRiverSourceQuestion(for river: RiverInfo, level: GameLevel, maxTime: Double) -> Question {
        let correctLocalized = localizedCountryName(for: river.sourceCountry)
        let courseTraps = river.countries
            .filter { $0 != river.sourceCountry && allCountries.contains($0) }
            .shuffled()
        let regionDecoys = riverRegionCountries(for: river.region)
            .filter { $0 != river.sourceCountry && !courseTraps.contains($0) && allCountries.contains($0) }
            .shuffled()
        let fallbackDecoys = allCountries
            .filter { $0 != river.sourceCountry }
            .shuffled()

        let orderedRaw = (level >= .hard)
            ? (courseTraps + regionDecoys + fallbackDecoys)
            : (regionDecoys + courseTraps + fallbackDecoys)

        let options = makeStringOptions(
            correct: correctLocalized,
            distractors: orderedRaw.map { localizedCountryName(for: $0) }
        )
        let correctIdx = options.firstIndex(of: correctLocalized) ?? 0

        return Question(
            itemKey: river.key,
            text: localizedRiverName(for: river),
            subtext: NSLocalizedString("prompt_river_source", comment: "In which country does this river start?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeRiverMouthQuestion(for river: RiverInfo, waterBody: WaterBody, maxTime: Double) -> Question {
        let correctLocalized = localizedWaterBodyName(for: waterBody)
        let sameRegion = WaterBody.allCases
            .filter { $0 != waterBody && $0.regions.contains(river.region) }
            .shuffled()
        let others = WaterBody.allCases
            .filter { $0 != waterBody && !$0.regions.contains(river.region) }
            .shuffled()

        let options = makeStringOptions(
            correct: correctLocalized,
            distractors: (sameRegion + others).map { localizedWaterBodyName(for: $0) }
        )
        let correctIdx = options.firstIndex(of: correctLocalized) ?? 0

        return Question(
            itemKey: river.key,
            text: localizedRiverName(for: river),
            subtext: NSLocalizedString("prompt_river_mouth_sea", comment: "Into which sea or ocean does this river flow?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeRiverFlowsIntoRiverQuestion(for river: RiverInfo, parent: RiverInfo, maxTime: Double) -> Question {
        let correctLocalized = localizedRiverName(for: parent)
        let excludedKeys = allAncestorKeys(of: river)
            .union(allTransitiveTributaryKeys(of: river))
            .union([river.key, parent.key])

        let sameRegion = Self.riverStorage
            .filter { $0.region == river.region && !excludedKeys.contains($0.key) }
            .shuffled()
        let others = Self.riverStorage
            .filter { $0.region != river.region && !excludedKeys.contains($0.key) }
            .shuffled()

        let options = makeStringOptions(
            correct: correctLocalized,
            distractors: (sameRegion + others).map { localizedRiverName(for: $0) }
        )
        let correctIdx = options.firstIndex(of: correctLocalized) ?? 0

        return Question(
            itemKey: river.key,
            text: localizedRiverName(for: river),
            subtext: NSLocalizedString("prompt_river_flows_into_river", comment: "Into which river does this river flow?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeRiverTributariesQuestion(for river: RiverInfo, maxTime: Double) -> Question {
        let allTribs = localizedTributaryNames(for: river)
        let allTribLower = Set(allTribs.map { $0.lowercased() })
        let excludedKeys = allTransitiveTributaryKeys(of: river)
            .union(allAncestorKeys(of: river))
            .union([river.key])

        let sameRegionDecoys = Self.riverStorage
            .filter { $0.region == river.region && !excludedKeys.contains($0.key) && !allTribLower.contains(localizedRiverName(for: $0).lowercased()) }
            .shuffled()
        let otherDecoys = Self.riverStorage
            .filter { $0.region != river.region && !excludedKeys.contains($0.key) && !allTribLower.contains(localizedRiverName(for: $0).lowercased()) }
            .shuffled()

        if allTribs.count == 1 {
            let correctLocalized = allTribs[0]
            let options = makeStringOptions(
                correct: correctLocalized,
                distractors: (sameRegionDecoys + otherDecoys).map { localizedRiverName(for: $0) }
            )
            let correctIdx = options.firstIndex(of: correctLocalized) ?? 0

            return Question(
                itemKey: river.key,
                text: localizedRiverName(for: river),
                subtext: NSLocalizedString("prompt_river_tributary_single", comment: "Which river flows into this river?"),
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime
            )
        }

        let maxCorrect = min(3, allTribs.count)
        let desiredCorrect = Int.random(in: 1...maxCorrect)
        let chosenCorrect = Array(allTribs.shuffled().prefix(desiredCorrect))

        let neededDecoys = 4 - chosenCorrect.count
        var chosenDecoys: [String] = []
        var usedLower = Set<String>(chosenCorrect.map { $0.lowercased() })
        for candidate in (sameRegionDecoys + otherDecoys) where chosenDecoys.count < neededDecoys {
            let name = localizedRiverName(for: candidate)
            let lower = name.lowercased()
            if !usedLower.contains(lower) {
                usedLower.insert(lower)
                chosenDecoys.append(name)
            }
        }

        var combined: [(String, Bool)] = chosenCorrect.map { ($0, true) }
            + chosenDecoys.map { ($0, false) }
        combined.shuffle()

        var correctIndices = Set<Int>()
        for (idx, item) in combined.enumerated() where item.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: river.key,
            text: localizedRiverName(for: river),
            subtext: NSLocalizedString("prompt_river_select_tributaries", comment: "Select all rivers that flow into this river"),
            options: combined.map { $0.0 },
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    // MARK: - 48. River Shapes Generator

    func generateRiverShapes(level: GameLevel, maxTime: Double) -> Question {
        let pool = riverShapesPool(for: level)
        let river = pool.randomElement() ?? Self.riverStorage[0]
        return makeRiverShapeQuestion(from: river, level: level, maxTime: maxTime)
    }

    func makeRiverShapeQuestion(from river: RiverInfo, level: GameLevel, maxTime: Double) -> Question {
        let correctLocalized = localizedRiverName(for: river)

        let sameRegionSameLevel = Self.riverStorage
            .filter { $0.key != river.key && $0.region == river.region && $0.level == level }
            .shuffled()
        let sameRegionAdjacent = Self.riverStorage
            .filter { $0.key != river.key && $0.region == river.region && abs($0.level.rawValue - level.rawValue) == 1 }
            .shuffled()
        let sameRegionOther = Self.riverStorage
            .filter { $0.key != river.key && $0.region == river.region && abs($0.level.rawValue - level.rawValue) > 1 }
            .shuffled()
        let globalFallback = Self.riverStorage
            .filter { $0.key != river.key && $0.region != river.region }
            .shuffled()

        let distractorNames = (sameRegionSameLevel + sameRegionAdjacent + sameRegionOther + globalFallback)
            .map { localizedRiverName(for: $0) }
        let options = makeStringOptions(correct: correctLocalized, distractors: distractorNames)
        let correctIdx = options.firstIndex(of: correctLocalized) ?? 0

        return Question(
            itemKey: river.shapeKey,
            text: "",
            subtext: NSLocalizedString("prompt_river_shape", comment: "Which river is shown?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime,
            flagImageName: river.shapeAssetName,
            promptImageIsTemplate: false
        )
    }
}
