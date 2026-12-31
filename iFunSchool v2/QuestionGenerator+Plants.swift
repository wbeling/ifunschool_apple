import Foundation

// MARK: - Biology: Trees, Leaves & Plants (54)

enum PlantGroup: String, CaseIterable {
    case broadleafTree
    case conifer
    case flower
    case herbSpice
    case palmGrass
    case succulent
    case carnivorous
    case aquatic
    case sporePlant
    case ancientGymnosperm
    case parasiticVine

    var singularNames: [String: String] {
        switch self {
        case .broadleafTree: return ["en": "Broadleaf Tree", "pl": "Drzewo liściaste", "de": "Laubbaum", "es": "Árbol de hoja ancha", "fr": "Arbre feuillu", "he": "עץ רחב-עלים"]
        case .conifer: return ["en": "Conifer", "pl": "Drzewo iglaste", "de": "Nadelbaum", "es": "Conífera", "fr": "Conifère", "he": "עץ מחטני"]
        case .flower: return ["en": "Flowering Plant", "pl": "Roślina kwiatowa", "de": "Blütenpflanze", "es": "Planta con flor", "fr": "Plante à fleurs", "he": "צמח פרח"]
        case .herbSpice: return ["en": "Herb / Spice", "pl": "Zioło / przyprawa", "de": "Kraut / Gewürz", "es": "Hierba / especia", "fr": "Herbe / épice", "he": "עשב תבלין / בושם"]
        case .palmGrass: return ["en": "Palm / Grass", "pl": "Palma / trawa", "de": "Palme / Gras", "es": "Palmera / gramínea", "fr": "Palmier / graminée", "he": "דקל / דגן"]
        case .succulent: return ["en": "Succulent / Cactus", "pl": "Sukulent / kaktus", "de": "Sukkulente / Kaktus", "es": "Suculenta / cactus", "fr": "Succulente / cactus", "he": "סוקולנט / קקטוס"]
        case .carnivorous: return ["en": "Carnivorous Plant", "pl": "Roślina mięsożerna", "de": "Fleischfressende Pflanze", "es": "Planta carnívora", "fr": "Plante carnivore", "he": "צמח טורף"]
        case .aquatic: return ["en": "Aquatic Plant", "pl": "Roślina wodna", "de": "Wasserpflanze", "es": "Planta acuática", "fr": "Plante aquatique", "he": "צמח מים"]
        case .sporePlant: return ["en": "Spore Plant", "pl": "Roślina zarodnikowa", "de": "Sporenpflanze", "es": "Planta de esporas", "fr": "Plante à spores", "he": "צמח נבגים"]
        case .ancientGymnosperm: return ["en": "Ancient Gymnosperm", "pl": "Starożytna nagonasienna", "de": "Urtümlicher Nacktsamer", "es": "Gimnosperma antigua", "fr": "Gymnosperme ancienne", "he": "חשופת-זרע עתיקה"]
        case .parasiticVine: return ["en": "Parasitic / Climbing Plant", "pl": "Pasożyt / pnącze", "de": "Schmarotzer / Kletterpflanze", "es": "Parásita / trepadora", "fr": "Parasite / grimpante", "he": "טפיל / מטפס"]
        }
    }

    var pluralNames: [String: String] {
        switch self {
        case .broadleafTree: return ["en": "Broadleaf Trees", "pl": "Drzewa liściaste", "de": "Laubbäume", "es": "Árboles de hoja ancha", "fr": "Arbres feuillus", "he": "עצים רחבי-עלים"]
        case .conifer: return ["en": "Conifers", "pl": "Drzewa iglaste", "de": "Nadelbäume", "es": "Coníferas", "fr": "Conifères", "he": "עצים מחטניים"]
        case .flower: return ["en": "Flowering Plants", "pl": "Rośliny kwiatowe", "de": "Blütenpflanzen", "es": "Plantas con flor", "fr": "Plantes à fleurs", "he": "צמחי פרח"]
        case .herbSpice: return ["en": "Herbs & Spices", "pl": "Zioła i przyprawy", "de": "Kräuter & Gewürze", "es": "Hierbas y especias", "fr": "Herbes et épices", "he": "עשבי תבלין"]
        case .palmGrass: return ["en": "Palms & Grasses", "pl": "Palmy i trawy", "de": "Palmen & Gräser", "es": "Palmeras y gramíneas", "fr": "Palmiers et graminées", "he": "דקלים ודגניים"]
        case .succulent: return ["en": "Succulents & Cacti", "pl": "Sukulenty i kaktusy", "de": "Sukkulenten & Kakteen", "es": "Suculentas y cactus", "fr": "Succulentes et cactus", "he": "סוקולנטים וקקטוסים"]
        case .carnivorous: return ["en": "Carnivorous Plants", "pl": "Rośliny mięsożerne", "de": "Fleischfressende Pflanzen", "es": "Plantas carnívoras", "fr": "Plantes carnivores", "he": "צמחים טורפים"]
        case .aquatic: return ["en": "Aquatic Plants", "pl": "Rośliny wodne", "de": "Wasserpflanzen", "es": "Plantas acuáticas", "fr": "Plantes aquatiques", "he": "צמחי מים"]
        case .sporePlant: return ["en": "Spore Plants", "pl": "Rośliny zarodnikowe", "de": "Sporenpflanzen", "es": "Plantas de esporas", "fr": "Plantes à spores", "he": "צמחי נבגים"]
        case .ancientGymnosperm: return ["en": "Ancient Gymnosperms", "pl": "Starożytne nagonasienne", "de": "Urtümliche Nacktsamer", "es": "Gimnospermas antiguas", "fr": "Gymnospermes anciennes", "he": "חשופי-זרע עתיקים"]
        case .parasiticVine: return ["en": "Parasitic & Climbing Plants", "pl": "Pasożyty i pnącza", "de": "Schmarotzer & Kletterpflanzen", "es": "Parásitas y trepadoras", "fr": "Parasites et grimpantes", "he": "טפילים ומטפסים"]
        }
    }

    var confusingGroups: [PlantGroup] {
        switch self {
        case .broadleafTree: return [.conifer, .ancientGymnosperm, .palmGrass, .flower]
        case .conifer: return [.broadleafTree, .ancientGymnosperm, .sporePlant, .palmGrass]
        case .flower: return [.herbSpice, .aquatic, .carnivorous, .parasiticVine]
        case .herbSpice: return [.flower, .sporePlant, .succulent, .broadleafTree]
        case .palmGrass: return [.broadleafTree, .sporePlant, .aquatic, .succulent]
        case .succulent: return [.carnivorous, .herbSpice, .palmGrass, .flower]
        case .carnivorous: return [.succulent, .aquatic, .parasiticVine, .flower]
        case .aquatic: return [.carnivorous, .sporePlant, .palmGrass, .flower]
        case .sporePlant: return [.herbSpice, .aquatic, .conifer, .palmGrass]
        case .ancientGymnosperm: return [.conifer, .broadleafTree, .palmGrass, .sporePlant]
        case .parasiticVine: return [.carnivorous, .herbSpice, .flower, .succulent]
        }
    }
}

enum PlantClade: String, CaseIterable {
    case angiospermDicot
    case angiospermMonocot
    case gymnosperm
    case pteridophyte
    case bryophyte

    var names: [String: String] {
        switch self {
        case .angiospermDicot: return ["en": "Dicot (Angiosperm)", "pl": "Dwuliścienna (okrytonasienna)", "de": "Zweikeimblättrig (Bedecktsamer)", "es": "Dicotiledónea (angiosperma)", "fr": "Dicotylédone (angiosperme)", "he": "דו-פסיגי (מכוסי-זרע)"]
        case .angiospermMonocot: return ["en": "Monocot (Angiosperm)", "pl": "Jednoliścienna (okrytonasienna)", "de": "Einkeimblättrig (Bedecktsamer)", "es": "Monocotiledónea (angiosperma)", "fr": "Monocotylédone (angiosperme)", "he": "חד-פסיגי (מכוסי-זרע)"]
        case .gymnosperm: return ["en": "Gymnosperm", "pl": "Nagonasienna", "de": "Nacktsamer", "es": "Gimnosperma", "fr": "Gymnosperme", "he": "חשופי-זרע"]
        case .pteridophyte: return ["en": "Fern / Pteridophyte", "pl": "Paprotnik", "de": "Farnpflanze", "es": "Pteridofita (helecho)", "fr": "Ptéridophyte (fougère)", "he": "שרך"]
        case .bryophyte: return ["en": "Moss / Bryophyte", "pl": "Mszak", "de": "Moospflanze", "es": "Briofita (musgo)", "fr": "Bryophyte (mousse)", "he": "טחב"]
        }
    }
}

enum LeafHabit: String, CaseIterable {
    case deciduous
    case evergreen
    case herbaceous

    var names: [String: String] {
        switch self {
        case .deciduous: return ["en": "Deciduous", "pl": "Zrzucająca liście", "de": "Laubabwerfend", "es": "Caducifolia", "fr": "Caduque", "he": "נשיר"]
        case .evergreen: return ["en": "Evergreen", "pl": "Zimozielona", "de": "Immergrün", "es": "Perennifolia", "fr": "Persistante", "he": "ירוק-עד"]
        case .herbaceous: return ["en": "Herbaceous", "pl": "Zielna", "de": "Krautig", "es": "Herbácea", "fr": "Herbacée", "he": "עשבוני"]
        }
    }
}

enum PlantTrait: String, CaseIterable {
    case woodyCones
    case compoundLeaves
    case droughtAdapted
    case windDispersedSeeds
    case medicinalOrCulinary
}

enum PlantChallenge: Equatable {
    case byGroup(PlantGroup)
    case evergreen
    case deciduous
    case gymnosperm
    case monocot
    case sporeReproducing
    case woodyCones
    case compoundLeaves
    case droughtAdapted

    var titles: [String: String] {
        switch self {
        case .byGroup(let g): return g.pluralNames
        case .evergreen: return ["en": "Evergreen Plants", "pl": "Rośliny zimozielone", "de": "Immergrüne Pflanzen", "es": "Plantas perennifolias", "fr": "Plantes persistantes", "he": "צמחים ירוקי-עד"]
        case .deciduous: return ["en": "Deciduous Plants", "pl": "Rośliny zrzucające liście", "de": "Laubabwerfende Pflanzen", "es": "Plantas caducifolias", "fr": "Plantes caduques", "he": "צמחים נשירים"]
        case .gymnosperm: return ["en": "Gymnosperms", "pl": "Rośliny nagonasienne", "de": "Nacktsamer", "es": "Gimnospermas", "fr": "Gymnospermes", "he": "חשופי-זרע"]
        case .monocot: return ["en": "Monocots", "pl": "Rośliny jednoliścienne", "de": "Einkeimblättrige", "es": "Monocotiledóneas", "fr": "Monocotylédones", "he": "חד-פסיגיים"]
        case .sporeReproducing: return ["en": "Spore-Reproducing Plants", "pl": "Rośliny zarodnikowe", "de": "Sporenpflanzen", "es": "Plantas de esporas", "fr": "Plantes à spores", "he": "צמחי נבגים"]
        case .woodyCones: return ["en": "Plants with Woody Cones", "pl": "Z zdrewniałymi szyszkami", "de": "Mit verholzten Zapfen", "es": "Con conos leñosos", "fr": "À cônes ligneux", "he": "בעלי אצטרובלים עציים"]
        case .compoundLeaves: return ["en": "Compound Leaves", "pl": "Liście złożone", "de": "Zusammengesetzte Blätter", "es": "Hojas compuestas", "fr": "Feuilles composées", "he": "עלים מורכבים"]
        case .droughtAdapted: return ["en": "Drought-Adapted Plants", "pl": "Odporne na suszę", "de": "Trockenheitsangepasst", "es": "Adaptadas a la sequía", "fr": "Adaptées à la sécheresse", "he": "מותאמים ליובש"]
        }
    }

    private static let ambiguousWoodyConeKeys: Set<String> = [
        "plant_yew", "plant_juniper", "plant_ginkgo", "plant_sago_cycad", "plant_welwitschia"
    ]

    func matches(_ plant: PlantInfo) -> Bool? {
        switch self {
        case .byGroup(let g):
            return plant.group == g
        case .evergreen:
            switch plant.leafHabit {
            case .evergreen: return true
            case .deciduous: return false
            case .herbaceous: return nil
            }
        case .deciduous:
            switch plant.leafHabit {
            case .deciduous: return true
            case .evergreen: return false
            case .herbaceous: return nil
            }
        case .gymnosperm:
            return plant.clade == .gymnosperm
        case .monocot:
            return plant.clade == .angiospermMonocot
        case .sporeReproducing:
            return plant.clade == .pteridophyte || plant.clade == .bryophyte
        case .woodyCones:
            if plant.traits.contains(.woodyCones) { return true }
            if Self.ambiguousWoodyConeKeys.contains(plant.key) { return nil }
            return false
        case .compoundLeaves:
            if plant.traits.contains(.compoundLeaves) { return true }
            if plant.group == .broadleafTree || plant.group == .flower || plant.group == .herbSpice {
                return false
            }
            return nil
        case .droughtAdapted:
            return plant.traits.contains(.droughtAdapted)
        }
    }
}

struct PlantInfo {
    let key: String
    let names: [String: String]
    let clue: [String: String]
    let group: PlantGroup
    let clade: PlantClade
    let leafHabit: LeafHabit
    let traits: Set<PlantTrait>
    let nameRevealsGroup: Bool
    let level: GameLevel
}

extension QuestionGenerator {

    var allPlantItems: [PlantInfo] {
        Self.plantStorage
    }

    func plantByKey(_ key: String) -> PlantInfo? {
        Self.plantStorage.first { $0.key == key }
    }

    func plantsPool(for level: GameLevel) -> [PlantInfo] {
        Self.plantStorage.filter { $0.level == level }
    }

    func localizedPlantName(for plant: PlantInfo) -> String {
        let lang = currentPreferredLanguageCode()
        return plant.names[lang] ?? plant.names["en"] ?? plant.key
    }

    func localizedPlantClue(for plant: PlantInfo) -> String {
        let lang = currentPreferredLanguageCode()
        return plant.clue[lang] ?? plant.clue["en"] ?? ""
    }

    func localizedPlantGroup(for group: PlantGroup) -> String {
        let lang = currentPreferredLanguageCode()
        return group.singularNames[lang] ?? group.singularNames["en"] ?? group.rawValue.capitalized
    }

    func localizedPlantClade(for clade: PlantClade) -> String {
        let lang = currentPreferredLanguageCode()
        return clade.names[lang] ?? clade.names["en"] ?? clade.rawValue.capitalized
    }

    func localizedLeafHabit(for habit: LeafHabit) -> String {
        let lang = currentPreferredLanguageCode()
        return habit.names[lang] ?? habit.names["en"] ?? habit.rawValue.capitalized
    }

    func localizedPlantChallenge(for challenge: PlantChallenge) -> String {
        let lang = currentPreferredLanguageCode()
        return challenge.titles[lang] ?? challenge.titles["en"] ?? ""
    }

    func localizedPlantDetails(for plant: PlantInfo) -> [String] {
        let groupFmt = NSLocalizedString("plant_detail_group", comment: "Group: %@")
        let cladeFmt = NSLocalizedString("plant_detail_clade", comment: "Botanical clade: %@")
        let foliageFmt = NSLocalizedString("plant_detail_foliage", comment: "Foliage: %@")
        let clueFmt = NSLocalizedString("plant_detail_clue", comment: "Key trait: %@")
        return [
            String(format: groupFmt, localizedPlantGroup(for: plant.group)),
            String(format: cladeFmt, localizedPlantClade(for: plant.clade)),
            String(format: foliageFmt, localizedLeafHabit(for: plant.leafHabit)),
            String(format: clueFmt, localizedPlantClue(for: plant))
        ]
    }

    private static func pLoc(_ en: String, _ pl: String, _ de: String, _ es: String, _ fr: String, _ he: String) -> [String: String] {
        ["en": en, "pl": pl, "de": de, "es": es, "fr": fr, "he": he]
    }

    private static func plant(
        _ slug: String,
        _ level: GameLevel,
        _ group: PlantGroup,
        _ clade: PlantClade,
        _ habit: LeafHabit,
        traits: Set<PlantTrait> = [],
        reveals: Bool = false,
        names: [String: String],
        clue: [String: String]
    ) -> PlantInfo {
        PlantInfo(
            key: "plant_\(slug)",
            names: names,
            clue: clue,
            group: group,
            clade: clade,
            leafHabit: habit,
            traits: traits,
            nameRevealsGroup: reveals,
            level: level
        )
    }

    static let plantStorage: [PlantInfo] = [
        // MARK: - Beginner (16)
        plant("oak", .beginner, .broadleafTree, .angiospermDicot, .deciduous,
            names: pLoc("English Oak", "Dąb szypułkowy", "Stieleiche", "Roble común", "Chêne pédonculé", "אלון אנגלי"),
            clue: pLoc("Deeply lobed leaves and nut fruits called acorns", "Głęboko klapowane liście i owoce zwane żołędziami", "Tief gelappte Blätter und Früchte namens Eicheln", "Hojas lobuladas y frutos llamados bellotas", "Feuilles lobées et fruits appelés glands", "עלים מפורצים עמוקות ופירות הנקראים בלוטים")),

        plant("maple", .beginner, .broadleafTree, .angiospermDicot, .deciduous, traits: [.windDispersedSeeds],
            names: pLoc("Sugar Maple", "Klon cukrowy", "Zuckerahorn", "Arce azucarero", "Érable à sucre", "אדר הסוכר"),
            clue: pLoc("Star-shaped five-lobed leaves, winged seeds, and sweet sap", "Pięcioklapowe liście, skrzydlaki i słodki sok", "Fünflappige Blätter, Flügelnüsschen und süßer Saft", "Hojas de cinco lóbulos, semillas aladas y savia dulce", "Feuilles à cinq lobes, samares et sève sucrée", "עלים בני חמש אונות, זרעים מכונפים ולשד מתוק")),

        plant("scots_pine", .beginner, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones, .droughtAdapted], reveals: true,
            names: pLoc("Scots Pine", "Sosna zwyczajna", "Waldkiefer", "Pino silvestre", "Pin sylvestre", "אורן סקוטי"),
            clue: pLoc("Blue-green needles bundled in pairs and reddish upper bark", "Niebieskozielone igły w parach i rudawa górna kora", "Blaugrüne Nadeln in Paaren und rötliche obere Rinde", "Acículas en pares y corteza superior rojiza", "Aiguilles par deux et écorce supérieure rousse", "מחטים בזוגות וקליפת גזע עליונה אדמדמה")),

        plant("birch", .beginner, .broadleafTree, .angiospermDicot, .deciduous, traits: [.windDispersedSeeds],
            names: pLoc("Silver Birch", "Brzoza brodawkowata", "Hängebirke", "Abedul plateado", "Bouleau verruqueux", "שדר מצוי"),
            clue: pLoc("Peeling papery white bark with dark horizontal markings", "Łuszcząca się biała kora z ciemnymi pasami", "Abschälende weiße Rinde mit dunklen Streifen", "Corteza blanca exfoliable con marcas oscuras", "Écorce blanche qui s'exfolie avec stries sombres", "קליפה לבנה מתקלפת עם פסים כהים אופקיים")),

        plant("willow", .beginner, .broadleafTree, .angiospermDicot, .deciduous, traits: [.windDispersedSeeds],
            names: pLoc("Weeping Willow", "Wierzba płacząca", "Trauerweide", "Sauce llorón", "Saule pleureur", "ערבה בוכייה"),
            clue: pLoc("Long drooping branches trailing beside rivers with narrow lance leaves", "Długie zwisające gałęzie nad wodą i wąskie liście", "Lange hängende Zweige am Ufer und schmale Blätter", "Ramas colgantes junto al río y hojas estrechas", "Longues branches tombantes au bord de l'eau", "ענפים שמוטים ארוכים לצד מים ועלים צרים")),

        plant("apple", .beginner, .broadleafTree, .angiospermDicot, .deciduous, reveals: true,
            names: pLoc("Apple Tree", "Jabłoń domowa", "Apfelbaum", "Manzano", "Pommier", "עץ תפוח"),
            clue: pLoc("Pink-white spring blossoms yielding crisp round pome fruits", "Różowobiałe wiosenne kwiaty i chrupiące okrągłe owoce", "Rosa-weiße Blüten und knackige runde Kernfrüchte", "Flores primaverales blanquecinas y frutos crujientes", "Fleurs printanières roses-blanches et fruits croquants", "פריחה אביבית לבנה-ורודה ופירות עגולים ופריכים")),

        plant("sunflower", .beginner, .flower, .angiospermDicot, .herbaceous,
            names: pLoc("Sunflower", "Słonecznik zwyczajny", "Sonnenblume", "Girasol", "Tournesol", "חמנייה"),
            clue: pLoc("Tall stem with a golden disk head packed with oil-rich seeds", "Wysoka łodyga z żółtą głową pełną oleistych nasion", "Hoher Stängel mit goldener Scheibe voller ölreicher Kerne", "Tallo alto con cabezuela dorada llena de semillas", "Haute tige à tête dorée remplie de graines", "גבעול גבוה ותפרחת זהובה מלאה בגרעינים עשירים בשמן")),

        plant("rose", .beginner, .flower, .angiospermDicot, .deciduous, traits: [.compoundLeaves],
            names: pLoc("Dog Rose", "Róża dzika", "Hundsrose", "Rosal silvestre", "Églantier", "ורד הכלב"),
            clue: pLoc("Thorny stems, fragrant pink petals, and vitamin-rich red hips", "Kolczaste pędy, pachnące płatki i czerwone owoce", "Dornige Triebe, duftende Blüten und rote Hagebutten", "Tallos espinosos, pétalos fragantes y escaramujos rojos", "Tiges épineuses, pétales parfumés et cynorrhodons", "גבעולים קוצניים, עלי כותרת ריחניים ופירות אדומים")),

        plant("tulip", .beginner, .flower, .angiospermMonocot, .herbaceous,
            names: pLoc("Tulip", "Tulipan", "Tulpe", "Tulipán", "Tulipe", "צבעוני"),
            clue: pLoc("Cup-shaped spring bloom growing from an underground bulb", "Kielichowaty wiosenny kwiat wyrastający z cebulki", "Becherförmige Frühlingsblüte aus einer Zwiebel", "Flor primaveral en copa que brota de un bulbo", "Fleur printanière en coupe issue d'un bulbe", "פרח אביב בצורת גביע הגדל מבצל תת-קרקעי")),

        plant("dandelion", .beginner, .flower, .angiospermDicot, .herbaceous, traits: [.windDispersedSeeds],
            names: pLoc("Dandelion", "Mniszek lekarski", "Löwenzahn", "Diente de león", "Pissenlit", "שן הארי"),
            clue: pLoc("Toothed rosette leaves and fluffy white parachute seed globes", "Ząbkowane liście i puszyste białe kule nasion", "Gezackte Blätter und flauschige weiße Schirmchen", "Hojas dentadas y esferas blancas de semillas voladoras", "Feuilles dentées et boules blanches plumeuses", "עלים משוננים וכדור זרעים לבן ונוצתי הנישא ברוח")),

        plant("daisy", .beginner, .flower, .angiospermDicot, .herbaceous,
            names: pLoc("Oxeye Daisy", "Jastrun właściwy", "Margerite", "Margarita mayor", "Grande marguerite", "קחוונית גדולה"),
            clue: pLoc("Classic meadow flower with bright white rays around a yellow center", "Łąkowy kwiat z białymi płatkami i żółtym środkiem", "Wiesenblume mit weißen Strahlen und gelber Mitte", "Flor silvestre de pétalos blancos y centro amarillo", "Fleur des prés à pétales blancs et cœur jaune", "פרח אחו עם עלי כותרת לבנים ומרכז צהוב")),

        plant("meadow_grass", .beginner, .palmGrass, .angiospermMonocot, .herbaceous, reveals: true,
            names: pLoc("Meadow Grass", "Wiechlina łąkowa", "Wiesen-Rispengras", "Poa de los prados", "Pâturin des prés", "סיסנית האחו"),
            clue: pLoc("Narrow parallel-veined blades covering lawns and green pastures", "Wąskie liście z równoległym użyłkowaniem tworzące darń", "Schmale paralleladrige Halme auf Rasen und Weiden", "Hojas estrechas con nervios paralelos en praderas", "Fines lames à nervures parallèles formant le gazon", "להבי עלים צרים בעלי עורקים מקבילים המכסים מדשאות")),

        plant("saguaro", .beginner, .succulent, .angiospermDicot, .evergreen, traits: [.droughtAdapted], reveals: true,
            names: pLoc("Saguaro Cactus", "Kaktus saguaro", "Saguaro-Kaktus", "Cactus saguaro", "Cactus saguaro", "קקטוס סגוארו"),
            clue: pLoc("Giant pleated desert column with upturned arms and sharp spines", "Ogromna pustynna kolumna z ramionami i cierniami", "Riesige Wüstensäule mit Armen und Stacheln", "Columna gigante del desierto con brazos y espinas", "Géant du désert cannelé à bras dressés et épines", "עמוד מדברי ענק עם זרועות מופנות מעלה וקוצים")),

        plant("banana", .beginner, .palmGrass, .angiospermMonocot, .herbaceous,
            names: pLoc("Banana Plant", "Bananowiec", "Bananenstaude", "Platanera", "Bananier", "צמח הבננה"),
            clue: pLoc("World's largest herb with huge paddle leaves and curved yellow berry bunches", "Wielka bylina o ogromnych liściach i kiściach żółtych owoców", "Größte Staude mit riesigen Blättern und gelben Fruchtbündeln", "Gran hierba de hojas enormes y racimos amarillos", "Grande herbe à feuilles géantes et régimes jaunes", "העשב הגדול בעולם עם ענקי עלים ואשכולות פרי צהובים")),

        plant("bamboo", .beginner, .palmGrass, .angiospermMonocot, .evergreen,
            names: pLoc("Giant Bamboo", "Bambus olbrzymi", "Riesenbambus", "Bambú gigante", "Bambou géant", "במבוק ענק"),
            clue: pLoc("Fastest-growing woody plant with hollow segmented culms", "Najszybciej rosnąca roślina o pustych segmentowanych łodygach", "Schnellstwachsende Pflanze mit hohlen gegliederten Halmen", "Planta de crecimiento rapidísimo y tallos huecos", "Plante à croissance record et tiges creuses segmentées", "צמח הצומח במהירות שיא עם גבעולים חלולים ומחולקים")),

        plant("strawberry", .beginner, .flower, .angiospermDicot, .herbaceous, traits: [.compoundLeaves, .medicinalOrCulinary],
            names: pLoc("Wild Strawberry", "Poziomka pospolita", "Walderdbeere", "Fresa silvestre", "Fraisier des bois", "תות בר"),
            clue: pLoc("Spreading runners, three-part leaves, and red fruits dotted with achenes", "Rozłogi, trójlistkowe liście i czerwone owoce z orzeszkami", "Ausläufer, dreiteilige Blätter und rote Scheinfrüchte", "Estolones, hojas trifoliadas y frutos rojos con semillas", "Stolons, feuilles trifoliées et fruits rouges parfumés", "שלוחות, עלים תלתניים ופירות אדומים זרועי גרגירים")),

        // MARK: - Easy (16)
        plant("spruce", .easy, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones],
            names: pLoc("Norway Spruce", "Świerk pospolity", "Gemeine Fichte", "Pícea común", "Épicéa commun", "אשוחית נורווגית"),
            clue: pLoc("Short sharp four-sided needles and long hanging cylindrical cones", "Krótkie kłujące igły i długie zwisające szyszki", "Kurze stechende Nadeln und lange hängende Zapfen", "Acículas cortas punzantes y conos largos colgantes", "Aiguilles courtes piquantes et longs cônes pendants", "מחטים קצרות ודוקרניות ואצטרובלים תלויים ארוכים")),

        plant("silver_fir", .easy, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones],
            names: pLoc("Silver Fir", "Jodła pospolita", "Weißtanne", "Abeto blanco", "Sapin blanc", "אשוח לבן"),
            clue: pLoc("Flat blunt needles with two white stripes beneath and upright cones", "Płaskie tępe igły z białymi paskami i stojące szyszki", "Flache Nadeln mit weißen Streifen und aufrechte Zapfen", "Acículas planas con franjas blancas y conos erguidos", "Aiguilles plates striées de blanc et cônes dressés", "מחטים שטוחות עם שני פסים לבנים ואצטרובלים זקופים")),

        plant("beech", .easy, .broadleafTree, .angiospermDicot, .deciduous,
            names: pLoc("European Beech", "Buk pospolity", "Rotbuche", "Haya europea", "Hêtre commun", "אשור אירופי"),
            clue: pLoc("Smooth elephant-gray bark, wavy glossy leaves, and prickly three-sided nuts", "Gładka szara kora, faliste liście i trójkątne bukwie", "Glatte graue Rinde, wellige Blätter und Bucheckern", "Corteza gris lisa, hojas onduladas y hayucos", "Écorce grise lisse, feuilles ondulées et faînes", "קליפה אפורה חלקה, עלים גליים ואגוזים קוצניים")),

        plant("horse_chestnut", .easy, .broadleafTree, .angiospermDicot, .deciduous, traits: [.compoundLeaves],
            names: pLoc("Horse Chestnut", "Kasztanowiec pospolity", "Gewöhnliche Rosskastanie", "Castaño de Indias", "Marronnier d'Inde", "ערמונית הסוסים"),
            clue: pLoc("Large palmate leaves, upright flower candles, and glossy seeds in spiky husks", "Dłoniaste liście, świecowate kwiaty i kolczaste skorupy", "Fingerförmige Blätter, Blütenkerzen und stachelige Hüllen", "Hojas palmeadas, flores erectas y cápsulas espinosas", "Feuilles palmées, chandelles fleuries et bogues piquantes", "עלים כפניים, תפרחות זקופות וקליפות קוצניות עם זרע מבריק")),

        plant("poplar", .easy, .broadleafTree, .angiospermDicot, .deciduous, traits: [.windDispersedSeeds],
            names: pLoc("White Poplar", "Topola biała", "Silberpappel", "Álamo blanco", "Peuplier blanc", "צפצפה מכסיפה"),
            clue: pLoc("Leaves green on top and bright snowy felt underneath", "Liście zielone z wierzchu i srebrzyście białe pod spodem", "Blätter oben grün und unten weißfilzig", "Hojas verdes arriba y blanco aterciopeladas abajo", "Feuilles vertes dessus et feutrées de blanc dessous", "עלים ירוקים מלמעלה ומכוסים פלומה לבנה מלמטה")),

        plant("cherry", .easy, .broadleafTree, .angiospermDicot, .deciduous,
            names: pLoc("Sweet Cherry", "Czereśnia", "Vogelkirsche", "Cerezo silvestre", "Merisier", "דובדבן מתוק"),
            clue: pLoc("Glossy reddish bark with horizontal bands and clustered red stone fruits", "Lśniąca kora z poziomymi paskami i czerwone pestkowce", "Glänzende Rinde mit Querstreifen und rote Steinfrüchte", "Corteza brillante con bandas y frutos rojos con hueso", "Écorce brillante à lenticelles et fruits rouges à noyau", "קליפה מבריקה עם פסים אופקיים ופירות גלעין אדומים")),

        plant("olive", .easy, .broadleafTree, .angiospermDicot, .evergreen, traits: [.droughtAdapted, .medicinalOrCulinary], reveals: true,
            names: pLoc("Olive Tree", "Oliwka europejska", "Ölbaum", "Olivo", "Olivier", "עץ זית"),
            clue: pLoc("Gnarled trunk, silvery-green narrow leathery leaves, and oil-rich drupes", "Sękaty pień, srebrzystozielone liście i oleiste owoce", "Knorriger Stamm, silbrige Blätter und ölreiche Früchte", "Tronco nudoso, hojas plateadas y frutos aceitosos", "Tronc noueux, feuilles argentées et fruits huileux", "גזע מסוקס, עלים כסופים-ירוקים ופירות עשירים בשמן")),

        plant("coconut_palm", .easy, .palmGrass, .angiospermMonocot, .evergreen, reveals: true,
            names: pLoc("Coconut Palm", "Palma kokosowa", "Kokospalme", "Cocotero", "Cocotier", "דקל קוקוס"),
            clue: pLoc("Curved coastal trunk topped with feathery fronds and giant fibrous floating nuts", "Wygięty pień, pierzaste liście i włókniste orzechy", "Gebogener Stamm, Fiederblätter und schwimmfähige Nüsse", "Tronco curvo costero, frondas y frutos fibrosos flotantes", "Tronc courbé côtier, palmes et noix flottantes fibreuses", "גזע חופי כפוף, כפות נוצתיות ואגוזים סיביים צפים")),

        plant("lavender", .easy, .herbSpice, .angiospermDicot, .evergreen, traits: [.droughtAdapted, .medicinalOrCulinary],
            names: pLoc("Lavender", "Lawenda wąskolistna", "Echter Lavendel", "Lavanda", "Lavande vraie", "לבנדר"),
            clue: pLoc("Aromatic silvery stems with purple flower spikes loved by bees", "Aromatyczne srebrzyste łodygi i fioletowe kłosy kwiatów", "Duftende silbrige Triebe mit violetten Blütenähren", "Tallos aromáticos plateados con espigas moradas", "Tiges argentées aromatiques à épis violets", "גבעולים ריחניים כסופים ותפרחות סגולות אהובות על דבורים")),

        plant("peppermint", .easy, .herbSpice, .angiospermDicot, .herbaceous, traits: [.medicinalOrCulinary],
            names: pLoc("Peppermint", "Mięta pieprzowa", "Pfefferminze", "Menta piperita", "Menthe poivrée", "נענע חריפה"),
            clue: pLoc("Square stem with serrated leaves releasing cooling menthol aroma", "Kanciasta łodyga i liście o chłodzącym zapachu mentolu", "Vierkantiger Stängel mit kühlendem Mentholduft", "Tallo cuadrado y hojas con aroma refrescante a mentol", "Tige carrée et feuilles au parfum frais de menthol", "גבעול מרובע ועלים בעלי ניחוח מנטול מרענן")),

        plant("basil", .easy, .herbSpice, .angiospermDicot, .herbaceous, traits: [.medicinalOrCulinary],
            names: pLoc("Sweet Basil", "Bazylia pospolita", "Basilikum", "Albahaca", "Basilic", "בזיליקום"),
            clue: pLoc("Glossy cupped aromatic leaves paired in classic Mediterranean pesto", "Błyszczące aromatyczne liście używane do sosu pesto", "Glänzende duftende Blätter für klassisches Pesto", "Hojas brillantes aromáticas usadas en pesto", "Feuilles luisantes parfumées utilisées dans le pesto", "עלים מבריקים וריחניים המשמשים לרוטב פסטו")),

        plant("bracken_fern", .easy, .sporePlant, .pteridophyte, .herbaceous, reveals: true,
            names: pLoc("Bracken Fern", "Orlica pospolita", "Adlerfarn", "Helecho común", "Fougère aigle", "שרך אברנית"),
            clue: pLoc("Uncoiling fiddleheads opening into triangular spore-bearing fronds", "Rozwijające się pastorały i trójkątne liście z zarodnikami", "Eingerollte Wedel mit Sporenlagern auf der Unterseite", "Frondas triangulares que brotan enrolladas con esporas", "Frondes triangulaires enroulées portant des spores", "עלי מניפה המתגלגלים החוצה ונושאים נבגים בצדם התחתון")),

        plant("peat_moss", .easy, .sporePlant, .bryophyte, .evergreen, reveals: true,
            names: pLoc("Peat Moss", "Torfowiec", "Torfmoos", "Musgo de turbera", "Sphaigne", "טחב כבול"),
            clue: pLoc("Bog-building sponge plant holding twenty times its dry weight in water", "Bagienna roślina chłonąca dwadzieścia razy więcej wody niż waży", "Moorpflanze, die das Zwanzigfache ihres Gewichts an Wasser speichert", "Planta de turbera que absorbe veinte veces su peso en agua", "Plante de tourbière retenant vingt fois son poids en eau", "צמח ביצות הסופח מים פי עשרים ממשקלו היבש")),

        plant("red_clover", .easy, .flower, .angiospermDicot, .herbaceous, traits: [.compoundLeaves],
            names: pLoc("Red Clover", "Koniczyna łąkowa", "Rotklee", "Trébol rojo", "Trèfle violet", "תלתן אדום"),
            clue: pLoc("Three-leaflet leaves with pale chevrons and round pink nectar heads", "Trójlistkowe liście z jasnym wzorem i różowe główki", "Dreiblättrige Blätter mit hellem Muster und rosa Blütenköpfe", "Hojas de tres folíolos y cabezuelas rosadas con néctar", "Feuilles trifoliées marquées de clair et fleurs roses", "עלים בני שלושה עלעלים עם דגם בהיר ותפרחות ורודות")),

        plant("wheat", .easy, .palmGrass, .angiospermMonocot, .herbaceous, traits: [.medicinalOrCulinary],
            names: pLoc("Bread Wheat", "Pszenica zwyczajna", "Weichweizen", "Trigo harinero", "Blé tendre", "חיטה רכה"),
            clue: pLoc("Golden grain heads forming the staple flour crop worldwide", "Złociste kłosy będące podstawą światowej mąki", "Goldene Ähren als Grundnahrungsmittel für Mehl", "Espigas doradas base de la harina en todo el mundo", "Épis dorés à la base de la farine mondiale", "שיבולים זהובות המהוות את הבסיס לקמח ברחבי העולם")),

        plant("rice", .easy, .palmGrass, .angiospermMonocot, .herbaceous, traits: [.medicinalOrCulinary],
            names: pLoc("Asian Rice", "Ryż siewny", "Reis", "Arroz", "Riz cultivé", "אורז"),
            clue: pLoc("Semi-aquatic cereal grown in flooded paddies with drooping grain panicles", "Zboże uprawiane na zalanych polach o zwisających wiechach", "Sumpfkorn mit hängenden Rispen in überfluteten Feldern", "Cereal semiacuático cultivado en campos inundados", "Céréale semi-aquatique cultivée en rizières inondées", "דגן הגדל בשדות מוצפים עם תפרחות גרגירים שמוטות")),

        // MARK: - Medium (16)
        plant("linden", .medium, .broadleafTree, .angiospermDicot, .deciduous, traits: [.medicinalOrCulinary, .windDispersedSeeds],
            names: pLoc("Small-Leaved Linden", "Lipa drobnolistna", "Winterlinde", "Tilo de hoja pequeña", "Tilleul à petites feuilles", "תרזה קטנת-עלים"),
            clue: pLoc("Heart-shaped leaves and fragrant blooms attached to a leafy wing bract", "Sercowate liście i wonne kwiaty ze skrzydełkową podsadką", "Herzförmige Blätter und duftende Blüten am Flugblatt", "Hojas acorazonadas y flores fragantes con bráctea alada", "Feuilles en cœur et fleurs parfumées à bractée ailée", "עלים בצורת לב ופרחים ריחניים הצמודים לחפה מכונף")),

        plant("ash", .medium, .broadleafTree, .angiospermDicot, .deciduous, traits: [.compoundLeaves, .windDispersedSeeds],
            names: pLoc("European Ash", "Jesion wyniosły", "Gemeine Esche", "Fresno común", "Frêne commun", "מילה אירופית"),
            clue: pLoc("Opposite pinnate leaves, black winter buds, and dangling seed keys", "Pierzaste liście, czarne pąki zimowe i skrzydlaki", "Gefiederte Blätter, schwarze Winterknospen und Flügelfrüchte", "Hojas pinnadas opuestas, yemas negras y sámaras", "Feuilles pennées opposées, bourgeons noirs et samares", "עלים מנוצים נגדיים, ניצנים שחורים וזרעים מכונפים")),

        plant("rowan", .medium, .broadleafTree, .angiospermDicot, .deciduous, traits: [.compoundLeaves],
            names: pLoc("Rowan", "Jarząb pospolity", "Vogelbeere", "Serbal de los cazadores", "Sorbier des oiseleurs", "בן-חוזרר אירופי"),
            clue: pLoc("Toothed feathered leaflets and bright scarlet berry clusters eaten by birds", "Ząbkowane pierzaste liście i jaskrawoczerwone grona owoców", "Gesägte Fiederblätter und leuchtend rote Beerenbüschel", "Hojas pinnadas dentadas y racimos de bayas rojas", "Feuilles pennées dentées et grappes de baies écarlates", "עלים מנוצים משוננים ואשכולות פירות אדומים בהירים לציפורים")),

        plant("hornbeam", .medium, .broadleafTree, .angiospermDicot, .deciduous, traits: [.windDispersedSeeds],
            names: pLoc("European Hornbeam", "Grab pospolity", "Hainbuche", "Carpe común", "Charme commun", "קרפינוס אירופי"),
            clue: pLoc("Fluted muscular trunk bark, double-toothed pleated leaves, and ultra-hard wood", "Falisty pień, podwójnie ząbkowane liście i bardzo twarde drewno", "Spannrückiger Stamm, doppelt gesägte Blätter und hartes Holz", "Tronco acanalado, hojas doblemente dentadas y madera dura", "Tronc cannelé, feuilles doublement dentées et bois très dur", "גזע גלי ושרירי, עלים משוננים פעמיים ועץ קשה במיוחד")),

        plant("larch", .medium, .conifer, .gymnosperm, .deciduous, traits: [.woodyCones, .windDispersedSeeds],
            names: pLoc("European Larch", "Modrzew europejski", "Europäische Lärche", "Alerce europeo", "Mélèze d'Europe", "ארזית אירופית"),
            clue: pLoc("Soft needle clusters that turn brilliant gold and drop every autumn", "Miękkie pęczki igieł żółknące i opadające co jesień", "Weiche Nadelbüschel, die sich golden färben und abfallen", "Manojos de agujas suaves que se vuelven doradas y caen", "Faisceaux d'aiguilles douces dorées qui tombent en automne", "קבוצות מחטים רכות המצהיבות לזהב ונושרות בכל סתיו")),

        plant("atlas_cedar", .medium, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones, .droughtAdapted],
            names: pLoc("Atlas Cedar", "Cedr atlaski", "Atlas-Zeder", "Cedro del Atlas", "Cèdre de l'Atlas", "ארז האטלס"),
            clue: pLoc("North African mountain evergreen with silvery needles in rosettes and barrel cones", "Górskie drzewo ze srebrzystymi igłami i beczkowatymi szyszkami", "Nordafrikanischer Bergbaum mit silbrigen Nadeln und Fasszapfen", "Conífera africana de agujas plateadas y conos en barril", "Conifère africain à aiguilles argentées et cônes en tonneau", "מחטני מהרי צפון אפריקה עם מחטים כסופות ואצטרובלים דמויי חבית")),

        plant("med_cypress", .medium, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones, .droughtAdapted],
            names: pLoc("Mediterranean Cypress", "Cyprys wieczniezielony", "Mittelmeer-Zypresse", "Ciprés mediterráneo", "Cyprès toujours vert", "ברוש מצוי"),
            clue: pLoc("Tall slender flame-shaped column clad in tiny overlapping scale leaves", "Smukła kolumna o drobnych łuskowatych liściach", "Schlanke Säule mit winzigen schuppenförmigen Blättern", "Columna esbelta con diminutas hojas escamosas", "Colonne élancée vêtue de minuscules feuilles en écailles", "עמוד צר וגבוה עטוף בעלים זעירים דמויי קשקשים")),

        plant("yew", .medium, .conifer, .gymnosperm, .evergreen,
            names: pLoc("English Yew", "Cis pospolity", "Europäische Eibe", "Tejo común", "If commun", "טקסוס אירופי"),
            clue: pLoc("Poisonous dark flat needles and single seeds wrapped in fleshy red cups", "Trujące ciemne igły i nasiona w czerwonej mięsistej osnówce", "Giftige dunkle Nadeln und Samen in rotem Fruchtbecher", "Acículas tóxicas oscuras y semillas en copa roja carnosa", "Aiguilles toxiques sombres et graines à arille rouge", "מחטים כהות רעילות וזרעים בודדים עטופים בגביע אדום בשרני")),

        plant("ivy", .medium, .parasiticVine, .angiospermDicot, .evergreen,
            names: pLoc("English Ivy", "Bluszcz pospolity", "Gemeiner Efeu", "Hiedra común", "Lierre grimpant", "קיסוס החורש"),
            clue: pLoc("Self-clinging woody climber with glossy dark five-lobed shade leaves", "Pnącze z korzeniami czepnymi i lśniącymi pięcioklapowymi liśćmi", "Kletterpflanze mit Haftwurzeln und glänzenden gelappten Blättern", "Trepadora leñosa con raíces aéreas y hojas oscuras", "Grimpante ligneuse à crampons et feuilles sombres lobées", "מטפס מעוצה הנצמד בקיר עם עלים כהים ומבריקים")),

        plant("mistletoe", .medium, .parasiticVine, .angiospermDicot, .evergreen,
            names: pLoc("European Mistletoe", "Jemioła pospolita", "Weißbeerige Mistel", "Muérdago blanco", "Gui commun", "דבקון לבן"),
            clue: pLoc("Green hemiparasitic sphere on host branches with sticky white winter berries", "Zielona kula półpasożytnicza na gałęziach o białych jagodach", "Grüne Halbschmarotzerkugel mit klebrigen weißen Beeren", "Esfera hemiparásita en ramas con bayas blancas pegajosas", "Boule hémiparasite sur branches à baies blanches collantes", "כדור ירוק טפיל-למחצה על ענפים עם פירות לבנים דביקים")),

        plant("aloe_vera", .medium, .succulent, .angiospermMonocot, .evergreen, traits: [.droughtAdapted, .medicinalOrCulinary],
            names: pLoc("Aloe Vera", "Aloes zwyczajny", "Echte Aloe", "Aloe vera", "Aloès vera", "אלוורה"),
            clue: pLoc("Spotted fleshy toothed rosettes filled with soothing clear healing gel", "Mięsiste ząbkowane rozety wypełnione kojącym żelem", "Fleischige Rosetten gefüllt mit kühlendem Heilgel", "Rosetas carnosas llenas de gel calmante transparente", "Rosettes charnues gorgées de gel apaisant transparent", "שושנת עלים בשרניים ומשוננים מלאה בג'ל מרגיע שקוף")),

        plant("venus_flytrap", .medium, .carnivorous, .angiospermDicot, .herbaceous,
            names: pLoc("Venus Flytrap", "Muchołówka amerykańska", "Venusfliegenfalle", "Venus atrapamoscas", "Dionée attrape-mouche", "דיונאה"),
            clue: pLoc("Hinged red-lined leaf jaws triggered when insects touch tiny hairs", "Zawiasowe pułapki z włoskami czuciowymi łapiące owady", "Klappfallen mit Sinneshärchen zum Insektenfang", "Trampas en bisagra activadas al rozar sus pelos", "Pièges à mâchoires activés par des poils sensibles", "מלכודת עלים דו-אוגנית הנסגרת כשחרק נוגע בשערות חישה")),

        plant("white_water_lily", .medium, .aquatic, .angiospermDicot, .herbaceous,
            names: pLoc("White Water Lily", "Grzybień biały", "Weiße Seerose", "Nenúfar blanco", "Nénuphar blanc", "נימפאה לבנה"),
            clue: pLoc("Floating notched round pads anchoring fragrant snowy multi-petal blooms", "Pływające okrągłe liście i białe wielopłatkowe kwiaty", "Schwimmende runde Blätter und schneeweiße Blüten", "Hojas redondas flotantes y flores blancas fragantes", "Feuilles rondes flottantes et fleurs blanches parfumées", "עלים עגולים צפים ופרחים לבנים ריחניים מרובי עלי כותרת")),

        plant("eucalyptus", .medium, .broadleafTree, .angiospermDicot, .evergreen, traits: [.droughtAdapted, .medicinalOrCulinary],
            names: pLoc("Blue Gum Eucalyptus", "Eukaliptus gałkowy", "Blauer Eukalyptus", "Eucalipto azul", "Eucalyptus globuleux", "אקליפטוס כחול"),
            clue: pLoc("Peeling aromatic bark, hanging sickle leaves, and koala staple foliage", "Łuszcząca się pachnąca kora i sierpowate liście", "Duftende schälende Rinde und hängende sichelförmige Blätter", "Corteza aromática exfoliable y hojas en forma de hoz", "Écorce aromatique pelante et feuilles en faucille", "קליפה מתקלפת ריחנית ועלים תלויים בצורת מגל")),

        plant("baobab", .medium, .broadleafTree, .angiospermDicot, .deciduous, traits: [.droughtAdapted],
            names: pLoc("African Baobab", "Baobab afrykański", "Affenbrotbaum", "Baobab africano", "Baobab africain", "באובב אפריקאי"),
            clue: pLoc("Barrel-wide water-storing trunk with root-like branches across savannas", "Pękaty pień magazynujący wodę i gałęzie przypominające korzenie", "Fassdicker Wasserspeicher-Stamm mit wurzelartigen Ästen", "Tronco enorme que almacena agua y ramas como raíces", "Tronc massif stockant l'eau à branches en racines", "גזע חביתי ענק האוגר מים וענפים דמויי שורשים")),

        plant("coast_redwood", .medium, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones],
            names: pLoc("Coast Redwood", "Sekwoja wieczniezielona", "Küstenmammutbaum", "Secuoya roja", "Séquoia à feuilles d'if", "סקוויה חופית"),
            clue: pLoc("Earth's tallest tree species with fibrous cinnamon bark in foggy forests", "Najwyższe drzewa Ziemi z włóknistą rudą korą", "Höchste Bäume der Erde mit faseriger roter Rinde", "Los árboles más altos del mundo con corteza rojiza", "Plus grands arbres du monde à écorce fibreuse rouge", "מין העץ הגבוה בעולם עם קליפה סיבית בצבע קינמון")),

        // MARK: - Hard (16)
        plant("ginkgo", .hard, .ancientGymnosperm, .gymnosperm, .deciduous,
            names: pLoc("Ginkgo", "Miłorząb dwuklapowy", "Ginkgo", "Ginkgo biloba", "Ginkgo biloba", "גינקגו דו-אונתי"),
            clue: pLoc("Living fossil with distinctive fan-shaped parallel-veined golden autumn leaves", "Żywa skamieniałość o wachlarzowatych złotych liściach", "Lebendes Fossil mit fächerförmigen goldenen Blättern", "Fósil viviente con hojas en abanico doradas en otoño", "Fossile vivant à feuilles en éventail dorées", "מאובן חי עם עלים מניפתיים המצהיבים לזהב בסתיו")),

        plant("magnolia", .hard, .broadleafTree, .angiospermDicot, .evergreen,
            names: pLoc("Southern Magnolia", "Magnolia wielkokwiatowa", "Immergrüne Magnolie", "Magnolio común", "Magnolia grandiflora", "מגנוליה דרומית"),
            clue: pLoc("Thick glossy leaves rusty beneath and massive creamy lemon-scented flowers", "Grube lśniące liście i ogromne kremowe pachnące kwiaty", "Dicke glänzende Blätter und riesige cremefarbene Blüten", "Hojas gruesas brillantes y enormes flores cremosas", "Feuilles épaisses luisantes et grandes fleurs crème", "עלים עבים ומבריקים ופרחים ענקיים בגוון שמנת וריח לימוני")),

        plant("london_plane", .hard, .broadleafTree, .angiospermDicot, .deciduous,
            names: pLoc("London Plane", "Platan klonolistny", "Ahornblättrige Platane", "Plátano de sombra", "Platane à feuilles d'érable", "דולב לונדוני"),
            clue: pLoc("Camouflage-patterned flaking bark and hanging spiky round seed balls", "Łuszcząca się kora moro i wiszące kuliste owoce", "Tarnmuster-Rinde und hängende kugelige Fruchtstände", "Corteza exfoliable en camuflaje y bolas colgantes", "Écorce camouflage exfoliante et boules pendantes", "קליפה מתקלפת בדגם הסוואה וכדורי זרעים תלויים")),

        plant("alder", .hard, .broadleafTree, .angiospermDicot, .deciduous,
            names: pLoc("Black Alder", "Olsza czarna", "Schwarzerle", "Aliso negro", "Aulne glutineux", "אלנוס שחור"),
            clue: pLoc("Notched-tip leaves, tiny woody false cones, and nitrogen-fixing root nodules", "Liście z wyciętym czubkiem i drobne drewniejące szyszeczki", "Ausgerandete Blätter und kleine holzige Fruchtzapfen", "Hojas escotadas y pequeños falsos conos leñosos", "Feuilles échancrées et petits cônes ligneux", "עלים בעלי קצה שקוע ואצטרובלים עציים קטנים וקיבוע חנקן")),

        plant("hazel", .hard, .broadleafTree, .angiospermDicot, .deciduous,
            names: pLoc("Common Hazel", "Leszczyna pospolita", "Gemeine Hasel", "Avellano común", "Noisetier commun", "לוז מצוי"),
            clue: pLoc("Yellow hanging winter catkins producing hard-shelled nuts in leafy husks", "Żółte zwisające kotki i orzechy w listkowych okrywach", "Gelbe Winterkätzchen und Nüsse in Laubhüllen", "Amentos amarillos colgantes y avellanas con brácteas", "Chatons jaunes pendants et noisettes en involucre", "תפרחות חורף צהובות תלויות ואגוזים בעלי מעטפת עלעלים")),

        plant("juniper", .hard, .conifer, .gymnosperm, .evergreen, traits: [.droughtAdapted, .medicinalOrCulinary],
            names: pLoc("Common Juniper", "Jałowiec pospolity", "Gemeiner Wacholder", "Enebro común", "Genévrier commun", "ערער מצוי"),
            clue: pLoc("Prickly awl needles with dark blue berry-like fused seed cones", "Kłujące igły i granatowe jagodopodobne szyszkojagody", "Stechende Nadeln und blaue beerenartige Zapfen", "Agujas punzantes y gálbulos azul oscuro aromáticos", "Aiguilles piquantes et cônes charnus bleu foncé", "מחטים דוקרניות ואצטרובלים כחולים כהים דמויי גרגיר")),

        plant("giant_sequoia", .hard, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones],
            names: pLoc("Giant Sequoia", "Mamutowiec olbrzymi", "Riesenmammutbaum", "Secuoya gigante", "Séquoia géant", "סקוויה ענקית"),
            clue: pLoc("World's most massive trunk by volume clad in thick fireproof bark", "Najpotężniejszy pień świata o grubej ognioodpornej korze", "Volumenstärkster Baumstamm mit dicker feuerfester Rinde", "El tronco más voluminoso con corteza ignífuga", "Tronc le plus massif du monde à écorce ignifuge", "הגזע המסיבי ביותר בעולם בנפח, עם קליפה עבה חסינת אש")),

        plant("red_mangrove", .hard, .broadleafTree, .angiospermDicot, .evergreen,
            names: pLoc("Red Mangrove", "Namorzyn czerwony", "Rote Mangrove", "Mangle rojo", "Palétuvier rouge", "מנגרוב אדום"),
            clue: pLoc("Coastal salt-tolerant tree perched on arched tangled prop roots", "Drzewo słonolubne stojące na łukowatych korzeniach podporowych", "Salztoleranter Küstenbaum auf hohen Stelzwurzeln", "Árbol costero salino sostenido por raíces zancudas", "Arbre côtier salin juché sur racines-échasses", "עץ חופי העמיד למלח הנשען על שורשי תמיכה קשתיים")),

        plant("pitcher_plant", .hard, .carnivorous, .angiospermDicot, .evergreen,
            names: pLoc("Tropical Pitcher Plant", "Dzbanecznik", "Kannenpflanze", "Planta jarro tropical", "Népenthès", "כדנית טרופית"),
            clue: pLoc("Hanging lidded leaf cups filled with digestive liquid trapping insects", "Zwisające dzbanki z wieczkiem i płynem trawiennym", "Hängende Kannen mit Deckel voller Verdauungsflüssigkeit", "Jarras colgantes con tapa llenas de líquido digestivo", "Urnes suspendues à couvercle remplies d'enzymes", "גביעי עלים תלויים עם מכסה מלאים בנוזל עיכול")),

        plant("sundew", .hard, .carnivorous, .angiospermDicot, .herbaceous,
            names: pLoc("Round-Leaved Sundew", "Rosiczka okrągłolistna", "Rundblättriger Sonnentau", "Rocío de sol", "Rossolis à feuilles rondes", "טללית עגולת-עלים"),
            clue: pLoc("Bog rosettes glistening with sticky red tentacles that curl around prey", "Bagienne rozety z lepkimi czerwonymi czułkami owijającymi ofiarę", "Moorrosetten mit klebrigen roten Tentakeln", "Rosetas con tentáculos rojos pegajosos que se enrollan", "Rosettes à tentacules rouges collants enroulant les proies", "שושנת עלים ביצתית עם זרועות אדומות דביקות המתכופפות על טרף")),

        plant("sacred_lotus", .hard, .aquatic, .angiospermDicot, .herbaceous,
            names: pLoc("Sacred Lotus", "Lotos orzechodajny", "Indische Lotosblume", "Loto sagrado", "Lotus sacré", "לוטוס קדוש"),
            clue: pLoc("Elevated water-repellent circular leaves whose droplets roll off spotless", "Uniesione hydrofobowe liście odpychające krople wody", "Wasserabweisende Blätter mit Selbstreinigungseffekt", "Hojas elevadas hidrofóbicas que repelen el agua", "Feuilles surélevées hydrophobes autonettoyantes", "עלים עגולים דוחי-מים המתרוממים מעל פני המים ונותרים נקיים")),

        plant("blue_agave", .hard, .succulent, .angiospermMonocot, .evergreen, traits: [.droughtAdapted],
            names: pLoc("Blue Agave", "Agawa niebieska", "Blaue Agave", "Agave azul", "Agave bleu", "אגבה כחולה"),
            clue: pLoc("Spiky blue-gray desert sword leaves fermenting into tequila", "Kłujące niebieskoszare liście służące do wyrobu tequili", "Stachelige blaugraue Schwertblätter aus Mexiko", "Hojas espada azuladas usadas para elaborar tequila", "Feuilles en épée bleutées servant à faire la tequila", "עלי חרב כחלחלים קוצניים מהם מפיקים טקילה")),

        plant("rosemary", .hard, .herbSpice, .angiospermDicot, .evergreen, traits: [.droughtAdapted, .medicinalOrCulinary],
            names: pLoc("Rosemary", "Rozmaryn lekarski", "Rosmarin", "Romero", "Romarin", "רוזמרין"),
            clue: pLoc("Needle-like woody Mediterranean herb with piney aroma and blue flowers", "Śródziemnomorskie zioło o igiełkowatych liściach i niebieskich kwiatach", "Nadelblättriges Gewürzkraut mit harzigem Duft", "Hierba leñosa de hojas finas aromáticas y flores azules", "Herbe ligneuse à feuilles fines parfumées et fleurs bleues", "שיח תבלין מעוצה עם עלים דמויי מחט וניחוח אורן")),

        plant("saffron", .hard, .flower, .angiospermMonocot, .herbaceous, traits: [.medicinalOrCulinary],
            names: pLoc("Saffron Crocus", "Szafran uprawny", "Safrankrokus", "Azafrán", "Safran", "כרכום התבלין"),
            clue: pLoc("Autumn violet bloom hiding three crimson threads used as costly spice", "Jesienny fioletowy kwiat z trzema czerwonymi znamionami", "Violette Herbstblüte mit drei kostbaren roten Fäden", "Flor otoñal violeta con tres hebras rojas preciadas", "Fleur violette d'automne aux trois stigmates écarlates", "פרח סגול סתווי החובק שלושה חוטי צלקת אדומים ויקרים")),

        plant("vanilla", .hard, .flower, .angiospermMonocot, .evergreen, traits: [.medicinalOrCulinary], reveals: true,
            names: pLoc("Vanilla Orchid", "Wanilia płaskolistna", "Gewürzvanille", "Vainilla", "Vanillier", "סחלב הווניל"),
            clue: pLoc("Climbing tropical orchid producing cured dark bean pods rich in sweet scent", "Pnąca orchidea dająca ciemne strąki o słodkim aromacie", "Kletternde Orchidee mit aromatischen dunklen Schoten", "Orquídea trepadora cuyas vainas dan aroma dulce", "Orchidée grimpante produisant des gousses parfumées", "סחלב מטפס טרופי המניב תרמילים כהים וריחניים")),

        plant("coffee", .hard, .herbSpice, .angiospermDicot, .evergreen, traits: [.medicinalOrCulinary],
            names: pLoc("Arabica Coffee", "Kawa arabska", "Arabica-Kaffee", "Café arábica", "Caféier arabica", "קפה ערביקה"),
            clue: pLoc("Shade-loving tropical shrub bearing glossy leaves and red two-seeded cherries", "Tropikalny krzew o czerwonych owocach kryjących dwa ziarna", "Tropischer Strauch mit roten Kaffeekirschen voller Bohnen", "Arbusto tropical de cerezas rojas con dos semillas", "Arbuste tropical à cerises rouges contenant deux graines", "שיח טרופי בעל פירות אדומים המכילים שני פולים")),

        // MARK: - Ultimate (16)
        plant("douglas_fir", .ultimate, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones],
            names: pLoc("Douglas Fir", "Daglezja zielona", "Douglasie", "Abeto de Douglas", "Sapin de Douglas", "אשוחית דאגלס"),
            clue: pLoc("Soft citrus-scented needles and hanging cones sporting tiny three-pronged bracts", "Szyszki z wystającymi trójzębnymi łuskami i miękkie igły", "Zapfen mit dreizackigen Deckschuppen und weichen Nadeln", "Conos colgantes con brácteas de tres puntas", "Cônes pendants munis de bractées à trois pointes", "אצטרובלים תלויים בעלי חפים תלת-חודיים ומחטים רכות")),

        plant("hemlock", .ultimate, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones],
            names: pLoc("Eastern Hemlock", "Choina kanadyjska", "Kanadische Hemlocktanne", "Tsuga del Canadá", "Pruche du Canada", "צוגה מזרחית"),
            clue: pLoc("Shade-loving tree with drooping top leader and tiny flat white-lined needles", "Drzewo o zwisającym czubku i krótkich igłach", "Schattenbaum mit überhängender Spitze und winzigen Nadeln", "Árbol de sombra con ápice inclinado y agujas cortas", "Arbre d'ombre à flèche penchée et courtes aiguilles", "עץ חובב צל עם צמרת כפופה ומחטים שטוחות קצרות")),

        plant("bald_cypress", .ultimate, .conifer, .gymnosperm, .deciduous, traits: [.woodyCones],
            names: pLoc("Bald Cypress", "Cypryśnik błotny", "Sumpfzypresse", "Ciprés calvo", "Cyprès chauve", "ברוש הביצות"),
            clue: pLoc("Swamp giant with woody breathing knees dropping russet feathery needles in autumn", "Bagienne drzewo z kolanami korzeniowymi zrzucające igły", "Sumpfbaum mit Atemknien, der im Herbst Nadeln abwirft", "Árbol pantanoso con raíces aéreas que pierde sus agujas", "Arbre de marais à pneumatophores perdant ses aiguilles", "עץ ביצות עם ברכי שורש נושמות המשיר את מחטיו בסתיו")),

        plant("monkey_puzzle", .ultimate, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones],
            names: pLoc("Monkey Puzzle Tree", "Araukaria chilijska", "Chilenische Schmucktanne", "Araucaria de Chile", "Désespoir des singes", "אראוקריה צ'יליאנית"),
            clue: pLoc("Prehistoric Chilean conifer armored in sharp triangular overlapping scale blades", "Prehistoryczne drzewo o ostrych trójkątnych skórzastych łuskach", "Urtümlicher Baum mit scharfen dreieckigen Schuppenblättern", "Conífera prehistórica de escamas triangulares punzantes", "Conifère préhistorique aux écailles triangulaires dures", "מחטני פרהיסטורי משוריין בעלים משולשים חדים וחופפים")),

        plant("banyan", .ultimate, .broadleafTree, .angiospermDicot, .evergreen,
            names: pLoc("Banyan Fig", "Figowiec bengalski", "Banyan-Feige", "Higuera de Bengala", "Banian", "פיקוס בנגלי"),
            clue: pLoc("Spreading sacred giant sending aerial roots down to become extra trunks", "Ogromne drzewo puszczające korzenie powietrzne jak pnie", "Riesige Feige, deren Luftwurzeln zu neuen Stämmen werden", "Árbol gigante cuyas raíces aéreas forman nuevos troncos", "Géant sacré aux racines aériennes formant des troncs", "עץ קדוש עצום השולח שורשי אוויר ההופכים לגזעים נוספים")),

        plant("strangler_fig", .ultimate, .broadleafTree, .angiospermDicot, .evergreen,
            names: pLoc("Strangler Fig", "Figowiec dusiciel", "Würgefeige", "Higuera estranguladora", "Figuier étrangleur", "פיקוס חונק"),
            clue: pLoc("Starts as a canopy epiphyte, wrapping its host tree in a wooden root cage", "Zaczyna w koronie drzewa, oplatając gospodarza siecią korzeni", "Umschlingt seinen Wirtsbaum mit einem Netz aus Wurzeln", "Envuelve a su árbol huésped en una jaula de raíces", "Enserre son arbre hôte dans une cage de racines", "מתחיל כאפיפיט ועוטף את עץ הפונדקאי בכלוב שורשים")),

        plant("dragon_blood", .ultimate, .succulent, .angiospermMonocot, .evergreen, traits: [.droughtAdapted],
            names: pLoc("Dragon Blood Tree", "Dracena smocza", "Drachenblutbaum", "Drago de Socotra", "Dragonnier de Socotra", "עץ דם הדרקון"),
            clue: pLoc("Mushroom-canopied Socotra icon bleeding crimson sap when its bark is cut", "Parasolowate drzewo z Sokotry sączące czerwony sok", "Schirmförmiger Baum von Sokotra mit rotem Harz", "Árbol en sombrilla de Socotra que exuda savia roja", "Arbre parasol de Socotra à sève rouge cramoisi", "עץ דמוי מטרייה מסוקוטרה המפריש שרף אדום כדם")),

        plant("cork_oak", .ultimate, .broadleafTree, .angiospermDicot, .evergreen, traits: [.droughtAdapted],
            names: pLoc("Cork Oak", "Dąb korkowy", "Korkeiche", "Alcornoque", "Chêne-liège", "אלון השעם"),
            clue: pLoc("Mediterranean evergreen harvested every nine years for thick buoyant bark", "Śródziemnomorskie drzewo dające grubą lekką korę na korki", "Immergrüne Eiche mit dicker, abschälbarer Korkrinde", "Árbol mediterráneo cuya corteza gruesa produce corcho", "Chêne méditerranéen dont l'écorce épaisse donne le liège", "אלון ים-תיכוני שקליפתו העבה נקטפת ליצירת שעם")),

        plant("quaking_aspen", .ultimate, .broadleafTree, .angiospermDicot, .deciduous, traits: [.windDispersedSeeds],
            names: pLoc("Quaking Aspen", "Topola osika amerykańska", "Amerikanische Zitterpappel", "Álamo temblón", "Peuplier faux-tremble", "צפצפה רועדת"),
            clue: pLoc("Flattened leaf stalks shimmer in the breeze; clones share one vast root network", "Spłaszczone ogonki drżą na wietrze; tworzy klonalne lasy", "Abgeflachte Blattstiele zittern im Wind; riesige Klone", "Pecíolos planos que tiemblan y forman enormes colonias", "Pétioles plats qui tremblent; forme d'immenses clones", "פטוטרות שטוחות הרועדות ברוח ומערכת שורשים משותפת ענקית")),

        plant("cacao", .ultimate, .broadleafTree, .angiospermDicot, .evergreen, traits: [.medicinalOrCulinary],
            names: pLoc("Cacao Tree", "Kakaowiec właściwy", "Kakaobaum", "Árbol de cacao", "Cacaoyer", "עץ הקקאו"),
            clue: pLoc("Understory tropical tree sprouting ridged chocolate pods straight from its trunk", "Tropikalne drzewo z owocami wyrastającymi prosto z pnia", "Tropenbaum mit großen Fruchtschoten direkt am Stamm", "Árbol tropical con mazorcas que brotan del tronco", "Arbre tropical aux cabosses poussant sur le tronc", "עץ טרופי המצמיח תרמילים ענקיים ישירות מתוך הגזע")),

        plant("tea_plant", .ultimate, .herbSpice, .angiospermDicot, .evergreen, traits: [.medicinalOrCulinary],
            names: pLoc("Tea Plant", "Herbata chińska", "Teepflanze", "Planta del té", "Théier", "צמח התה"),
            clue: pLoc("Camellia relative whose tender young leaf buds yield green and black brews", "Krzew spokrewniony z kamelią dający liście do naparów", "Kamelienverwandter, dessen junge Triebe aufgegossen werden", "Arbusto pariente de la camelia usado para infusiones", "Parent du camélia dont les bourgeons font l'infusion", "קרוב של הקמליה שניצני עליו משמשים להכנת חליטות")),

        plant("papyrus", .ultimate, .aquatic, .angiospermMonocot, .evergreen,
            names: pLoc("Nile Papyrus", "Papirus", "Papyrusstaude", "Papiro del Nilo", "Papyrus du Nil", "גומא הפפירוס"),
            clue: pLoc("Triangular marsh reed topped with feathery umbels used for ancient scrolls", "Trójkątna łodyga z pióropuszem używana w starożytnym Egipcie", "Dreikantiger Sumpfhalm, Grundlage antiker Schriftrollen", "Junco triangular de pantano usado para pergaminos", "Roseau triangulaire à ombrelle utilisé en Égypte", "קנה ביצות משולש ששימש להכנת מגילות במצרים העתיקה")),

        plant("horsetail", .ultimate, .sporePlant, .pteridophyte, .herbaceous,
            names: pLoc("Field Horsetail", "Skrzyp polny", "Ackerschachtelhalm", "Cola de caballo", "Prêle des champs", "שבטבט השדות"),
            clue: pLoc("Silica-rich jointed hollow stems resembling miniature bottle brushes", "Członowane łodygi bogate w krzemionkę jak małe szczotki", "Gegliederte kieselsäurereiche Triebe wie kleine Bürsten", "Tallos huecos articulados ricos en sílice", "Tiges creuses articulées riches en silice", "גבעולים חלולים מפורקים העשירים בצורן")),

        plant("clubmoss", .ultimate, .sporePlant, .pteridophyte, .evergreen,
            names: pLoc("Staghorn Clubmoss", "Widłak goździsty", "Keulen-Bärlapp", "Licopodio común", "Lycopode en massue", "לייקופוד"),
            clue: pLoc("Creeping ancient spore plant releasing flash-flammable powdery spores", "Płożąca stara roślina zarodnikowa o palnych zarodnikach", "Kriechende alte Sporenpflanze mit brennbarem Sporenstaub", "Planta rastrera antigua con esporas muy inflamables", "Plante rampante ancienne aux spores inflammables", "צמח נבגים זוחל עתיק המשחרר נבגים אבקתיים דליקים")),

        plant("bladderwort", .ultimate, .carnivorous, .angiospermDicot, .herbaceous,
            names: pLoc("Greater Bladderwort", "Pływacz zwyczajny", "Wasserschlauch", "Utricularia común", "Utriculaire commune", "נאדיד המים"),
            clue: pLoc("Rootless aquatic hunter firing millisecond vacuum suction traps underwater", "Bezkozeniowy łowca wodny z podciśnieniowymi pułapkami", "Wurzelloser Wasserjäger mit blitzschnellen Saugblasen", "Cazadora acuática sin raíces con trampas de succión", "Chasseuse aquatique sans racines à pièges aspirantes", "צייד מים חסר שורשים המפעיל מלכודות יניקה תוך אלפית שנייה")),

        plant("corpse_lily", .ultimate, .parasiticVine, .angiospermDicot, .herbaceous,
            names: pLoc("Corpse Lily", "Raflezja Arnolda", "Riesenrafflesie", "Rafflesia", "Rafflésie", "רפלסיה"),
            clue: pLoc("Leafless rootless parasite blooming into the world's largest single flower", "Bezkorzeniowy pasożyt wytwarzający największy pojedynczy kwiat", "Blattloser Schmarotzer mit der größten Einzelblüte", "Parásita sin hojas con la flor individual más grande", "Parasite sans feuilles produisant la plus grande fleur", "טפיל חסר עלים ושורשים המצמיח את הפרח הבודד הגדול בעולם")),

        // MARK: - Godlike (16)
        plant("wollemi_pine", .godlike, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones],
            names: pLoc("Wollemi Pine", "Wolemia szlachetna", "Wollemie", "Pino de Wollemi", "Pin de Wollemi", "אורן וולמי"),
            clue: pLoc("Australian Jurassic survivor rediscovered in a remote gorge in 1994 with bubbly bark", "Ocalałe drzewo jurajskie z Australii odkryte w 1994 roku", "Australisches Jura-Relikt, 1994 in einer Schlucht entdeckt", "Reliquia jurásica australiana redescubierta en 1994", "Relique jurassique australienne redécouverte en 1994", "עץ ששרד מתקופת היורה והתגלה מחדש באוסטרליה ב-1994")),

        plant("dawn_redwood", .godlike, .conifer, .gymnosperm, .deciduous, traits: [.woodyCones],
            names: pLoc("Dawn Redwood", "Metasekwoja chińska", "Urweltmammutbaum", "Metasequoia", "Métaséquoia de Chine", "מטסקוויה סינית"),
            clue: pLoc("Deciduous living fossil found in China after being known only from fossils", "Zrzucająca igły żywa skamieniałość znana wcześniej ze skamielin", "Sommergrünes Fossil, in China lebend wiederentdeckt", "Conífera caduca redescubierta viva tras conocerse en fósil", "Conifère caduc retrouvé vivant après des fossiles", "עץ מחטני נשיר שהתגלה חי בסין אחרי שהוכר תחילה כמאובן")),

        plant("bristlecone_pine", .godlike, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones, .droughtAdapted],
            names: pLoc("Bristlecone Pine", "Sosna długowieczna", "Langlebige Kiefer", "Pino longevo", "Pin aristé", "אורן הברסטלקון"),
            clue: pLoc("High-altitude gnarled conifer reaching nearly five thousand years of age", "Górskie drzewo dożywające prawie pięciu tysięcy lat", "Hochgebirgsbaum, der fast fünftausend Jahre alt wird", "Conífera de altura que alcanza casi cinco mil años", "Conifère d'altitude frôlant les cinq mille ans", "מחטני עקום בגובה רב החי כמעט חמשת אלפים שנה")),

        plant("welwitschia", .godlike, .ancientGymnosperm, .gymnosperm, .evergreen, traits: [.droughtAdapted],
            names: pLoc("Welwitschia", "Welwiczja przedziwna", "Welwitschie", "Welwitschia", "Welwitschia", "ולויצ'יה מופלאה"),
            clue: pLoc("Namib desert marvel growing only two endlessly shredding strap leaves for centuries", "Roślina pustyni Namib o dwóch ciągle rosnących liściach", "Namib-Wunder mit nur zwei lebenslang wachsenden Blättern", "Maravilla del Namib con solo dos hojas perennes rasgadas", "Merveille du Namib n'ayant que deux feuilles éternelles", "פלא מדבר נמיב המגדל שני עלים נקרעים בלבד במשך מאות שנים")),

        plant("sago_cycad", .godlike, .ancientGymnosperm, .gymnosperm, .evergreen,
            names: pLoc("Sago Cycad", "Sagowiec odwinięty", "Japanischer Sagopalmfarn", "Cica japonesa", "Cycas du Japon", "ציקס יפני"),
            clue: pLoc("Palm-like prehistoric seed plant pollinated by beetles rather than flowers", "Prehistoryczna roślina przypominająca palmę, niebędąca palmą", "Palmenähnlicher Nacktsamer aus der Zeit der Dinosaurier", "Planta prehistórica similar a una palmera sin flores", "Plante préhistorique rappelant un palmier sans fleurs", "צמח זרע פרהיסטורי הדומה לדקל ללא פרחים אמיתיים")),

        plant("titan_arum", .godlike, .flower, .angiospermMonocot, .herbaceous,
            names: pLoc("Titan Arum", "Dziwidło olbrzymie", "Titanenwurz", "Aro gigante", "Arum titan", "לוף ענק"),
            clue: pLoc("Tallest unbranched flower spike emitting rotting-flesh scent to lure beetles", "Najwyższy kwiatostan o zapachu padliny wabiący chrząszcze", "Größter unverzweigter Blütenstand mit Aasgeruch", "Inflorescencia enorme con olor a carne en descomposición", "Plus grande inflorescence dégageant une odeur de charogne", "התפרחת הבלתי-מסועפת הגבוהה בעולם בעלת ריח ריקבון")),

        plant("sensitive_plant", .godlike, .flower, .angiospermDicot, .herbaceous, traits: [.compoundLeaves],
            names: pLoc("Sensitive Plant", "Mimoza wstydliwa", "Schamhafte Sinnpflanze", "Dormidera", "Sensitive pudique", "מימוזה ביישנית"),
            clue: pLoc("Feathery leaflets fold shut within seconds when touched using turgor pressure", "Pierzaste listki składają się natychmiast po dotknięciu", "Fiederblättchen klappen bei Berührung blitzschnell zusammen", "Hojuelas que se pliegan al instante al ser tocadas", "Folioles qui se replient en secondes au moindre toucher", "עלעלים נוצתיים המתקפלים מיד במגע באמצעות שינוי לחץ מים")),

        plant("lithops", .godlike, .succulent, .angiospermDicot, .evergreen, traits: [.droughtAdapted],
            names: pLoc("Living Stone", "Żywy kamień", "Lebender Stein", "Piedra viva", "Plante-caillou", "אבן חיה"),
            clue: pLoc("Camouflaged pebble-like leaf pair with translucent windows admitting desert sunlight", "Sukulent przypominający kamyk z okienkiem dla światła", "Getarntes Blattpaar mit lichtdurchlässigen Fenstern", "Par de hojas camufladas como guijarros con ventanas", "Paire de feuilles en galet à fenêtres translucides", "זוג עלים המוסווה כחלוק נחל עם חלונות שקופים לאור")),

        plant("ghost_pipe", .godlike, .parasiticVine, .angiospermDicot, .herbaceous,
            names: pLoc("Ghost Pipe", "Monotropa jednokwiatowa", "Fichtenspargel-Art", "Pipa fantasma", "Monotrope uniflore", "מקטרת רפאים"),
            clue: pLoc("Chlorophyll-free translucent white plant stealing nutrients from forest fungi", "Biała roślina bez chlorofilu czerpiąca z grzybów leśnych", "Blattgrünfreie weiße Pflanze, die Waldpilze anzapft", "Planta blanca sin clorofila que roba nutrientes a hongos", "Plante blanche sans chlorophylle parasitant des champignons", "צמח לבן שקוף ללא כלורופיל הניזון מפטריות היער")),

        plant("dodder", .godlike, .parasiticVine, .angiospermDicot, .herbaceous,
            names: pLoc("Field Dodder", "Kanianka polna", "Acker-Seide", "Cúscuta común", "Cuscute", "כשות השדות"),
            clue: pLoc("Leafless orange-yellow thread vine piercing host stems with haustoria suckers", "Bezkorzeniowe żółte nitki wbijające ssawki w inne rośliny", "Blattlose gelbe Fäden mit Saugorganen an Wirtspflanzen", "Hilos amarillos sin hojas que perforan tallos huéspedes", "Fils jaunes sans feuilles perçant les tiges hôtes", "חוטים צהובים חסרי עלים החודרים לגבעולי צמחים פונדקאים")),

        plant("duckweed", .godlike, .aquatic, .angiospermMonocot, .herbaceous,
            names: pLoc("Rootless Duckweed", "Wolfia bezkorzeniowa", "Wurzellose Zwerglinse", "Lenteja de agua mínima", "Wolffie sans racine", "וולפיה חסרת שורש"),
            clue: pLoc("Earth's smallest flowering plant drifting as grain-sized green specks on ponds", "Najmniejsza roślina kwiatowa świata wielkości ziarenka piasku", "Kleinste Blütenpflanze der Erde, kaum größer als ein Sandkorn", "La planta con flor más pequeña, del tamaño de un grano", "Plus petite plante à fleurs, grande comme un grain", "הצמח הפורח הקטן בעולם, בגודל גרגיר חול ירוק")),

        plant("victoria_lily", .godlike, .aquatic, .angiospermDicot, .herbaceous,
            names: pLoc("Giant Victoria Lily", "Wiktoria amazońska", "Riesenseerose", "Victoria amazónica", "Victoria d'Amazonie", "נימפאה ענקית ויקטוריה"),
            clue: pLoc("Rimmed floating platter up to three meters wide supporting a small child", "Ogromny pływający liść o podniesionych brzegach do 3 metrów", "Schwimmendes Blatt bis drei Meter mit aufgestelltem Rand", "Disco flotante con borde de hasta tres metros de ancho", "Plateau flottant à rebord pouvant porter un enfant", "עלה צף עצום בעל שוליים זקופים בקוטר עד שלושה מטרים")),

        plant("quinine", .godlike, .broadleafTree, .angiospermDicot, .evergreen, traits: [.medicinalOrCulinary],
            names: pLoc("Quinine Tree", "Chinowiec", "Chinarindenbaum", "Quino", "Quinquina", "עץ הכינין"),
            clue: pLoc("Andean evergreen whose bitter bark yielded the first antimalarial medicine", "Andyjskie drzewo o gorzkiej korze zwalczającej malarię", "Andenbaum, dessen bittere Rinde Malaria bekämpfte", "Árbol andino cuya corteza amarga combatía la malaria", "Arbre andin dont l'écorce amère traitait le paludisme", "עץ מהרי האנדים שקליפתו המרה סיפקה את התרופה הראשונה למלריה")),

        plant("japanese_cedar", .godlike, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones],
            names: pLoc("Japanese Cedar", "Szydlica japońska", "Japanische Sicheltanne", "Criptomeria japonesa", "Cèdre du Japon", "קריפטומריה יפנית"),
            clue: pLoc("Towering sacred Japanese conifer lined with spiraled awl needles and fibrous red bark", "Święte drzewo Japonii o spiralnie ułożonych igłach", "Heiliger Baum Japans mit spiralförmig stehenden Nadeln", "Conífera sagrada japonesa de agujas dispuestas en espiral", "Conifère sacré japonais à aiguilles en spirale", "מחטני יפני מקודש בעל מחטים מסודרות בספירלה וקליפה אדומה")),

        plant("kauri", .godlike, .conifer, .gymnosperm, .evergreen, traits: [.woodyCones],
            names: pLoc("Kauri Tree", "Damara południowa", "Kauri-Baum", "Árbol kauri", "Kauri", "עץ הקאורי"),
            clue: pLoc("Colossal New Zealand conifer producing prized ancient amber-like resin", "Potężne nowozelandzkie drzewo dające cenną żywicę", "Mächtiger Baum Neuseelands mit berühmtem fossilem Harz", "Colosal conífera neozelandesa de valiosa resina fósil", "Colossal conifère néo-zélandais à résine fossilisée", "מחטני ענק מניו זילנד המפיק שרף יקר ערך הדומה לענבר")),

        plant("neptune_grass", .godlike, .aquatic, .angiospermMonocot, .evergreen,
            names: pLoc("Neptune Grass", "Posidonia oceanica", "Neptungras", "Posidonia oceánica", "Posidonie", "פוסידוניה ים-תיכונית"),
            clue: pLoc("Flowering marine meadow builder forming oxygen-rich Mediterranean underwater forests", "Kwitnąca roślina morska tworząca łąki w Morzu Śródziemnym", "Blühende Meerespflanze in Wiesen des Mittelmeers", "Planta marina con flor que forma praderas mediterráneas", "Plante marine à fleurs formant des herbiers méditerranéens", "צמח ים פורח היוצר כרי דשא עשירים בחמצן בים התיכון"))
    ]

    // MARK: - 54. Trees, Leaves & Plants Generator

    func generatePlantsTrees(level: GameLevel, maxTime: Double) -> Question {
        let pool = plantsPool(for: level)
        let plant = pool.randomElement() ?? Self.plantStorage[0]
        return makePlantsTreesQuestion(from: plant, level: level, maxTime: maxTime)
    }

    func makePlantsTreesQuestion(from plant: PlantInfo, level: GameLevel, maxTime: Double) -> Question {
        let validChallenges = availableChallenges(for: plant)
        let canAskGroup = !plant.nameRevealsGroup
        let roll = Int.random(in: 0..<100)

        if roll < 38, !validChallenges.isEmpty {
            let challenge = validChallenges.randomElement()!
            return makePlantMultiSelectQuestion(for: plant, challenge: challenge, maxTime: maxTime)
        } else if roll < 70 && canAskGroup {
            return makePlantGroupQuestion(for: plant, maxTime: maxTime)
        } else {
            return makePlantClueQuestion(for: plant, level: level, maxTime: maxTime)
        }
    }

    private func availableChallenges(for plant: PlantInfo) -> [PlantChallenge] {
        var candidates: [PlantChallenge] = [
            .evergreen, .deciduous, .gymnosperm, .monocot,
            .sporeReproducing, .woodyCones, .compoundLeaves, .droughtAdapted
        ]

        let groupCount = Self.plantStorage.filter { $0.group == plant.group }.count
        if groupCount >= 4 {
            candidates.append(.byGroup(plant.group))
        }

        return candidates.filter { ch in
            guard ch.matches(plant) == true else { return false }
            let falseCount = Self.plantStorage.filter { $0.key != plant.key && ch.matches($0) == false }.count
            return falseCount >= 3
        }
    }

    private func makePlantClueQuestion(for plant: PlantInfo, level: GameLevel, maxTime: Double) -> Question {
        let correctName = localizedPlantName(for: plant)
        let sameGroupSameLevel = Self.plantStorage
            .filter { $0.key != plant.key && $0.level == level && $0.group == plant.group }
            .shuffled()
        let sameGroup = Self.plantStorage
            .filter { $0.key != plant.key && $0.group == plant.group }
            .shuffled()
        let sameLevel = Self.plantStorage
            .filter { $0.key != plant.key && $0.level == level }
            .shuffled()
        let fallback = Self.plantStorage
            .filter { $0.key != plant.key }
            .shuffled()

        let distractors = (sameGroupSameLevel + sameGroup + sameLevel + fallback).map { localizedPlantName(for: $0) }
        let options = makeStringOptions(correct: correctName, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctName) ?? 0

        return Question(
            itemKey: plant.key,
            text: localizedPlantClue(for: plant),
            subtext: NSLocalizedString("prompt_plant_by_clue", comment: "Which tree or plant matches this trait?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makePlantGroupQuestion(for plant: PlantInfo, maxTime: Double) -> Question {
        let correctGroup = localizedPlantGroup(for: plant.group)
        let confusing = plant.group.confusingGroups.shuffled()
        let rest = PlantGroup.allCases.filter { $0 != plant.group && !confusing.contains($0) }.shuffled()
        let distractors = (confusing + rest).map { localizedPlantGroup(for: $0) }

        let options = makeStringOptions(correct: correctGroup, distractors: distractors)
        let correctIdx = options.firstIndex(of: correctGroup) ?? 0

        return Question(
            itemKey: plant.key,
            text: localizedPlantName(for: plant),
            subtext: NSLocalizedString("prompt_plant_which_group", comment: "Which botanical group does this belong to?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makePlantMultiSelectQuestion(
        for plant: PlantInfo,
        challenge: PlantChallenge,
        maxTime: Double
    ) -> Question {
        let matchingPool = Self.plantStorage
            .filter { $0.key != plant.key && challenge.matches($0) == true }
            .shuffled()
        let nonMatchingSimilar = Self.plantStorage
            .filter {
                $0.key != plant.key &&
                challenge.matches($0) == false &&
                plant.group.confusingGroups.contains($0.group)
            }
            .shuffled()
        let nonMatchingFallback = Self.plantStorage
            .filter { $0.key != plant.key && challenge.matches($0) == false }
            .shuffled()

        let maxPossibleCorrect = min(4, 1 + matchingPool.count)
        let weights: [Int]
        switch maxPossibleCorrect {
        case 1: weights = [1]
        case 2: weights = [1, 2]
        case 3: weights = [1, 2, 2, 3]
        default: weights = [1, 2, 2, 3, 3, 4]
        }
        let desiredCorrect = weights.randomElement() ?? 1

        var chosenCorrect: [PlantInfo] = [plant]
        var usedKeys = Set<String>([plant.key])
        var usedLoc = Set<String>([localizedPlantName(for: plant).lowercased()])

        for cand in matchingPool {
            if chosenCorrect.count >= desiredCorrect { break }
            let loc = localizedPlantName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenCorrect.append(cand)
            }
        }

        let neededDistractors = 4 - chosenCorrect.count
        var chosenDistractors: [PlantInfo] = []
        for cand in (nonMatchingSimilar + nonMatchingFallback) {
            if chosenDistractors.count >= neededDistractors { break }
            let loc = localizedPlantName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenDistractors.append(cand)
            }
        }

        var combined: [(PlantInfo, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { localizedPlantName(for: $0.0) }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: plant.key,
            text: localizedPlantChallenge(for: challenge),
            subtext: NSLocalizedString("prompt_plant_select_group", comment: "Select all matching trees & plants"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    func plantChallenge(matchingLocalizedTitle title: String) -> PlantChallenge? {
        let allChallenges: [PlantChallenge] =
            PlantGroup.allCases.map { .byGroup($0) } +
            [.evergreen, .deciduous, .gymnosperm, .monocot, .sporeReproducing, .woodyCones, .compoundLeaves, .droughtAdapted]
        let lower = title.lowercased()
        return allChallenges.first { localizedPlantChallenge(for: $0).lowercased() == lower }
    }
}
