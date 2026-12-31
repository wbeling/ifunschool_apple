import Foundation

// MARK: - Biology: Animal Kingdoms & Classification (50)

enum AnimalClass: String, CaseIterable {
    case mammal
    case bird
    case reptile
    case amphibian
    case fish
    case insect
    case arachnid
    case crustacean
    case mollusk
    case cnidarian
    case echinoderm
    case annelid
    case myriapod
    case chelicerate
    case tardigrade

    var isVertebrate: Bool {
        switch self {
        case .mammal, .bird, .reptile, .amphibian, .fish:
            return true
        default:
            return false
        }
    }

    var isArthropod: Bool {
        switch self {
        case .insect, .arachnid, .crustacean, .myriapod, .chelicerate:
            return true
        default:
            return false
        }
    }

    var isWarmBlooded: Bool {
        self == .mammal || self == .bird
    }

    var singularNames: [String: String] {
        switch self {
        case .mammal: return ["en": "Mammal", "pl": "Ssak", "de": "Säugetier", "es": "Mamífero", "fr": "Mammifère", "he": "יונק"]
        case .bird: return ["en": "Bird", "pl": "Ptak", "de": "Vogel", "es": "Ave", "fr": "Oiseau", "he": "עוף"]
        case .reptile: return ["en": "Reptile", "pl": "Gad", "de": "Reptil", "es": "Reptil", "fr": "Reptile", "he": "זוחל"]
        case .amphibian: return ["en": "Amphibian", "pl": "Płaz", "de": "Amphibie", "es": "Anfibio", "fr": "Amphibien", "he": "דו-חיים"]
        case .fish: return ["en": "Fish", "pl": "Ryba", "de": "Fisch", "es": "Pez", "fr": "Poisson", "he": "דג"]
        case .insect: return ["en": "Insect", "pl": "Owad", "de": "Insekt", "es": "Insecto", "fr": "Insecte", "he": "חרק"]
        case .arachnid: return ["en": "Arachnid", "pl": "Pajęczak", "de": "Spinnentier", "es": "Arácnido", "fr": "Arachnide", "he": "עכבישן"]
        case .crustacean: return ["en": "Crustacean", "pl": "Skorupiak", "de": "Krebstier", "es": "Crustáceo", "fr": "Crustacé", "he": "סרטן"]
        case .mollusk: return ["en": "Mollusk", "pl": "Mięczak", "de": "Weichtier", "es": "Molusco", "fr": "Mollusque", "he": "רכיכה"]
        case .cnidarian: return ["en": "Cnidarian", "pl": "Parzydełkowiec", "de": "Nesseltier", "es": "Cnidario", "fr": "Cnidaire", "he": "צורב"]
        case .echinoderm: return ["en": "Echinoderm", "pl": "Szkarłupień", "de": "Stachelhäuter", "es": "Equinodermo", "fr": "Échinoderme", "he": "קווץ-עור"]
        case .annelid: return ["en": "Annelid", "pl": "Pierścienica", "de": "Ringelwurm", "es": "Anélido", "fr": "Annélide", "he": "תולעת טבעתית"]
        case .myriapod: return ["en": "Myriapod", "pl": "Wij", "de": "Tausendfüßer", "es": "Miriápodo", "fr": "Myriapode", "he": "נדל / רב-רגל"]
        case .chelicerate: return ["en": "Chelicerate", "pl": "Szczękoczułkowiec", "de": "Kieferklauenträger", "es": "Quelicerado", "fr": "Chélicérate", "he": "כליצרי"]
        case .tardigrade: return ["en": "Tardigrade", "pl": "Niesporczak", "de": "Bärtierchen", "es": "Tardígrado", "fr": "Tardigrade", "he": "דובון מים"]
        }
    }

    var pluralNames: [String: String] {
        switch self {
        case .mammal: return ["en": "Mammals", "pl": "Ssaki", "de": "Säugetiere", "es": "Mamíferos", "fr": "Mammifères", "he": "יונקים"]
        case .bird: return ["en": "Birds", "pl": "Ptaki", "de": "Vögel", "es": "Aves", "fr": "Oiseaux", "he": "עופות"]
        case .reptile: return ["en": "Reptiles", "pl": "Gady", "de": "Reptilien", "es": "Reptiles", "fr": "Reptiles", "he": "זוחלים"]
        case .amphibian: return ["en": "Amphibians", "pl": "Płazy", "de": "Amphibien", "es": "Anfibios", "fr": "Amphibiens", "he": "דו-חיים"]
        case .fish: return ["en": "Fish", "pl": "Ryby", "de": "Fische", "es": "Peces", "fr": "Poissons", "he": "דגים"]
        case .insect: return ["en": "Insects", "pl": "Owady", "de": "Insekten", "es": "Insectos", "fr": "Insectes", "he": "חרקים"]
        case .arachnid: return ["en": "Arachnids", "pl": "Pajęczaki", "de": "Spinnentiere", "es": "Arácnidos", "fr": "Arachnides", "he": "עכבישנים"]
        case .crustacean: return ["en": "Crustaceans", "pl": "Skorupiaki", "de": "Krebstiere", "es": "Crustáceos", "fr": "Crustacés", "he": "סרטנאים"]
        case .mollusk: return ["en": "Mollusks", "pl": "Mięczaki", "de": "Weichtiere", "es": "Moluscos", "fr": "Mollusques", "he": "רכיכות"]
        case .cnidarian: return ["en": "Cnidarians", "pl": "Parzydełkowce", "de": "Nesseltiere", "es": "Cnidarios", "fr": "Cnidaires", "he": "צורבים"]
        case .echinoderm: return ["en": "Echinoderms", "pl": "Szkarłupnie", "de": "Stachelhäuter", "es": "Equinodermos", "fr": "Échinodermes", "he": "קווצי-עור"]
        case .annelid: return ["en": "Annelids", "pl": "Pierścienice", "de": "Ringelwürmer", "es": "Anélidos", "fr": "Annélides", "he": "תולעים טבעתיות"]
        case .myriapod: return ["en": "Myriapods", "pl": "Wije", "de": "Tausendfüßer", "es": "Miriápodos", "fr": "Myriapodes", "he": "מרבי-רגליים"]
        case .chelicerate: return ["en": "Chelicerates", "pl": "Szczękoczułkowce", "de": "Kieferklauenträger", "es": "Quelicerados", "fr": "Chélicérates", "he": "כליצריים"]
        case .tardigrade: return ["en": "Tardigrades", "pl": "Niesporczaki", "de": "Bärtierchen", "es": "Tardígrados", "fr": "Tardigrades", "he": "דובוני מים"]
        }
    }

    var confusingClasses: [AnimalClass] {
        switch self {
        case .mammal: return [.fish, .reptile, .bird, .amphibian]
        case .bird: return [.mammal, .reptile, .amphibian, .insect]
        case .reptile: return [.amphibian, .fish, .mammal, .bird]
        case .amphibian: return [.reptile, .fish, .mammal, .mollusk]
        case .fish: return [.mammal, .amphibian, .reptile, .crustacean, .cnidarian]
        case .insect: return [.arachnid, .myriapod, .crustacean, .annelid]
        case .arachnid: return [.insect, .crustacean, .chelicerate, .myriapod]
        case .crustacean: return [.mollusk, .insect, .arachnid, .chelicerate, .echinoderm]
        case .mollusk: return [.crustacean, .cnidarian, .echinoderm, .annelid, .amphibian]
        case .cnidarian: return [.mollusk, .echinoderm, .fish, .crustacean]
        case .echinoderm: return [.cnidarian, .mollusk, .crustacean, .annelid]
        case .annelid: return [.myriapod, .amphibian, .mollusk, .reptile, .insect]
        case .myriapod: return [.insect, .arachnid, .annelid, .crustacean]
        case .chelicerate: return [.crustacean, .arachnid, .mollusk, .echinoderm]
        case .tardigrade: return [.insect, .arachnid, .crustacean, .annelid, .mollusk]
        }
    }
}

enum AnimalDiet: String, CaseIterable {
    case carnivore
    case herbivore
    case omnivore

    var names: [String: String] {
        switch self {
        case .carnivore: return ["en": "Carnivore", "pl": "Mięsożerca", "de": "Fleischfresser", "es": "Carnívoro", "fr": "Carnivore", "he": "טורף"]
        case .herbivore: return ["en": "Herbivore", "pl": "Roślinożerca", "de": "Pflanzenfresser", "es": "Herbívoro", "fr": "Herbivore", "he": "אוכל עשב"]
        case .omnivore: return ["en": "Omnivore", "pl": "Wszystkożerca", "de": "Allesfresser", "es": "Omnívoro", "fr": "Omnivore", "he": "אוכל-כל"]
        }
    }
}

enum AnimalHabitat: String, CaseIterable {
    case land
    case ocean
    case freshwater
    case amphibious

    var names: [String: String] {
        switch self {
        case .land: return ["en": "Land", "pl": "Ląd", "de": "Land", "es": "Tierra", "fr": "Terre", "he": "יבשה"]
        case .ocean: return ["en": "Ocean", "pl": "Ocean", "de": "Ozean", "es": "Océano", "fr": "Océan", "he": "אוקיינוס"]
        case .freshwater: return ["en": "Freshwater", "pl": "Wody słodkie", "de": "Süßwasser", "es": "Agua dulce", "fr": "Eau douce", "he": "מים מתוקים"]
        case .amphibious: return ["en": "Land & Water", "pl": "Ląd i woda", "de": "Land & Wasser", "es": "Tierra y agua", "fr": "Terre et eau", "he": "יבשה ומים"]
        }
    }
}

enum AnimalSubgroup: String, CaseIterable {
    case marsupial
    case monotreme
    case primate
    case cetacean
    case flightlessBird
    case venomous

    var names: [String: String] {
        switch self {
        case .marsupial: return ["en": "Marsupials", "pl": "Torbacze", "de": "Beuteltiere", "es": "Marsupiales", "fr": "Marsupiaux", "he": "חיות כיס"]
        case .monotreme: return ["en": "Monotremes", "pl": "Stekowce", "de": "Kloakentiere", "es": "Monotremas", "fr": "Monotrèmes", "he": "יונקי הביב"]
        case .primate: return ["en": "Primates", "pl": "Naczelne", "de": "Primaten", "es": "Primates", "fr": "Primates", "he": "פרימטים"]
        case .cetacean: return ["en": "Cetaceans", "pl": "Walenie", "de": "Wale", "es": "Cetáceos", "fr": "Cétacés", "he": "לווייתנאים"]
        case .flightlessBird: return ["en": "Flightless Birds", "pl": "Ptaki nielotne", "de": "Flugunfähige Vögel", "es": "Aves no voladoras", "fr": "Oiseaux incapables de voler", "he": "עופות חסרי יכולת תעופה"]
        case .venomous: return ["en": "Venomous", "pl": "Jadowite", "de": "Giftig", "es": "Venenoso", "fr": "Venimeux", "he": "ארסי"]
        }
    }
}

struct AnimalInfo {
    let key: String
    let names: [String: String]
    let animalClass: AnimalClass
    let diet: AnimalDiet
    let habitat: AnimalHabitat
    let laysEggs: Bool?
    let subgroups: Set<AnimalSubgroup>
    let level: GameLevel

    init(
        key: String,
        names: [String: String],
        animalClass: AnimalClass,
        diet: AnimalDiet,
        habitat: AnimalHabitat,
        laysEggs: Bool?,
        subgroups: Set<AnimalSubgroup> = [],
        level: GameLevel
    ) {
        self.key = key
        self.names = names
        self.animalClass = animalClass
        self.diet = diet
        self.habitat = habitat
        self.laysEggs = laysEggs
        self.subgroups = subgroups
        self.level = level
    }
}

enum AnimalGroupChallenge: Equatable {
    case byClass(AnimalClass)
    case vertebrates
    case invertebrates
    case arthropods
    case warmBlooded
    case coldBlooded
    case eggLaying
    case liveBearing
    case marsupials
    case monotremes
    case primates
    case cetaceans
    case flightlessBirds

    var names: [String: String] {
        switch self {
        case .byClass(let c):
            return c.pluralNames
        case .vertebrates:
            return ["en": "Vertebrates", "pl": "Kręgowce", "de": "Wirbeltiere", "es": "Vertebrados", "fr": "Vertébrés", "he": "בעלי חוליות"]
        case .invertebrates:
            return ["en": "Invertebrates", "pl": "Bezkręgowce", "de": "Wirbellose", "es": "Invertebrados", "fr": "Invertébrés", "he": "חסרי חוליות"]
        case .arthropods:
            return ["en": "Arthropods", "pl": "Stawonogi", "de": "Gliederfüßer", "es": "Artrópodos", "fr": "Arthropodes", "he": "פרוקי-רגליים"]
        case .warmBlooded:
            return ["en": "Warm-blooded", "pl": "Stałocieplne", "de": "Warmblüter", "es": "De sangre caliente", "fr": "À sang chaud", "he": "בעלי דם חם"]
        case .coldBlooded:
            return ["en": "Cold-blooded", "pl": "Zmiennocieplne", "de": "Kaltblüter", "es": "De sangre fría", "fr": "À sang froid", "he": "בעלי דם קר"]
        case .eggLaying:
            return ["en": "Egg-laying animals", "pl": "Zwierzęta jajorodne", "de": "Eierlegende Tiere", "es": "Animales ovíparos", "fr": "Animaux ovipares", "he": "בעלי חיים מטילי ביצים"]
        case .liveBearing:
            return ["en": "Live-bearing animals", "pl": "Zwierzęta żyworodne", "de": "Lebendgebärende Tiere", "es": "Animales vivíparos", "fr": "Animaux vivipares", "he": "בעלי חיים משריצי חיים"]
        case .marsupials:
            return AnimalSubgroup.marsupial.names
        case .monotremes:
            return AnimalSubgroup.monotreme.names
        case .primates:
            return AnimalSubgroup.primate.names
        case .cetaceans:
            return AnimalSubgroup.cetacean.names
        case .flightlessBirds:
            return AnimalSubgroup.flightlessBird.names
        }
    }

    func matches(_ animal: AnimalInfo) -> Bool? {
        switch self {
        case .byClass(let c):
            return animal.animalClass == c
        case .vertebrates:
            return animal.animalClass.isVertebrate
        case .invertebrates:
            return !animal.animalClass.isVertebrate
        case .arthropods:
            return animal.animalClass.isArthropod
        case .warmBlooded:
            return animal.animalClass.isWarmBlooded
        case .coldBlooded:
            return !animal.animalClass.isWarmBlooded
        case .eggLaying:
            return animal.laysEggs
        case .liveBearing:
            return animal.laysEggs.map { !$0 }
        case .marsupials:
            return animal.subgroups.contains(.marsupial)
        case .monotremes:
            return animal.subgroups.contains(.monotreme)
        case .primates:
            return animal.subgroups.contains(.primate)
        case .cetaceans:
            return animal.subgroups.contains(.cetacean)
        case .flightlessBirds:
            return animal.subgroups.contains(.flightlessBird)
        }
    }

    var minLevel: GameLevel {
        switch self {
        case .byClass(let c):
            switch c {
            case .mammal, .bird, .reptile, .amphibian, .fish, .insect:
                return .beginner
            case .arachnid, .crustacean, .mollusk:
                return .easy
            case .cnidarian, .echinoderm, .annelid:
                return .medium
            case .myriapod, .chelicerate, .tardigrade:
                return .godlike
            }
        case .vertebrates, .invertebrates:
            return .beginner
        case .warmBlooded, .coldBlooded, .eggLaying, .liveBearing, .flightlessBirds, .cetaceans:
            return .easy
        case .arthropods, .primates, .marsupials:
            return .medium
        case .monotremes:
            return .hard
        }
    }
}

extension QuestionGenerator {

    var allAnimalItems: [AnimalInfo] {
        Self.animalStorage
    }

    func animalByKey(_ key: String) -> AnimalInfo? {
        Self.animalStorage.first { $0.key == key }
    }

    func animalKingdomPool(for level: GameLevel) -> [AnimalInfo] {
        Self.animalStorage.filter { $0.level == level }
    }

    func localizedAnimalName(for animal: AnimalInfo) -> String {
        let lang = currentPreferredLanguageCode()
        return animal.names[lang] ?? animal.names["en"] ?? animal.key
    }

    func localizedAnimalClass(for animalClass: AnimalClass, plural: Bool = false) -> String {
        let lang = currentPreferredLanguageCode()
        let dict = plural ? animalClass.pluralNames : animalClass.singularNames
        return dict[lang] ?? dict["en"] ?? animalClass.rawValue.capitalized
    }

    func localizedAnimalChallenge(for challenge: AnimalGroupChallenge) -> String {
        let lang = currentPreferredLanguageCode()
        return challenge.names[lang] ?? challenge.names["en"] ?? ""
    }

    func localizedAnimalDetails(for animal: AnimalInfo) -> [String] {
        let lang = currentPreferredLanguageCode()
        let className = localizedAnimalClass(for: animal.animalClass)
        let backboneLabels: [String: String] = animal.animalClass.isVertebrate
            ? ["en": "Vertebrate", "pl": "Kręgowiec", "de": "Wirbeltier", "es": "Vertebrado", "fr": "Vertébré", "he": "בעל חוליות"]
            : ["en": "Invertebrate", "pl": "Bezkręgowiec", "de": "Wirbellos", "es": "Invertebrado", "fr": "Invertébré", "he": "חסר חוליות"]
        let bloodLabels: [String: String] = animal.animalClass.isWarmBlooded
            ? ["en": "Warm-blooded", "pl": "Stałocieplny", "de": "Warmblüter", "es": "De sangre caliente", "fr": "À sang chaud", "he": "דם חם"]
            : ["en": "Cold-blooded", "pl": "Zmiennocieplny", "de": "Kaltblüter", "es": "De sangre fría", "fr": "À sang froid", "he": "דם קר"]

        var details: [String] = [
            String(format: NSLocalizedString("animal_detail_class", comment: "Group: %@"), className),
            String(format: NSLocalizedString("animal_detail_backbone", comment: "Skeleton: %@"), backboneLabels[lang] ?? backboneLabels["en"] ?? ""),
            String(format: NSLocalizedString("animal_detail_blood", comment: "Body temp: %@"), bloodLabels[lang] ?? bloodLabels["en"] ?? ""),
            String(format: NSLocalizedString("animal_detail_diet", comment: "Diet: %@"), animal.diet.names[lang] ?? animal.diet.names["en"] ?? ""),
            String(format: NSLocalizedString("animal_detail_habitat", comment: "Habitat: %@"), animal.habitat.names[lang] ?? animal.habitat.names["en"] ?? "")
        ]
        if !animal.subgroups.isEmpty {
            let traitList = animal.subgroups
                .sorted { $0.rawValue < $1.rawValue }
                .compactMap { $0.names[lang] ?? $0.names["en"] }
                .joined(separator: ", ")
            details.append(String(format: NSLocalizedString("animal_detail_traits", comment: "Notable traits: %@"), traitList))
        }
        return details
    }

    private static let animalStorage: [AnimalInfo] = [
        // MARK: Beginner (16)
        AnimalInfo(key: "animal_lion", names: ["en": "Lion", "pl": "Lew", "de": "Löwe", "es": "León", "fr": "Lion", "he": "אריה"], animalClass: .mammal, diet: .carnivore, habitat: .land, laysEggs: false, level: .beginner),
        AnimalInfo(key: "animal_elephant", names: ["en": "African Elephant", "pl": "Słoń afrykański", "de": "Afrikanischer Elefant", "es": "Elefante africano", "fr": "Éléphant d'Afrique", "he": "פיל אפריקאי"], animalClass: .mammal, diet: .herbivore, habitat: .land, laysEggs: false, level: .beginner),
        AnimalInfo(key: "animal_dolphin", names: ["en": "Bottlenose Dolphin", "pl": "Delfin butlonosy", "de": "Großer Tümmler", "es": "Delfín mular", "fr": "Grand dauphin", "he": "דולפינן"], animalClass: .mammal, diet: .carnivore, habitat: .ocean, laysEggs: false, subgroups: [.cetacean], level: .beginner),
        AnimalInfo(key: "animal_eagle", names: ["en": "Bald Eagle", "pl": "Bielik amerykański", "de": "Weißkopfseeadler", "es": "Águila calva", "fr": "Pygargue à tête blanche", "he": "עיטם לבן-ראש"], animalClass: .bird, diet: .carnivore, habitat: .land, laysEggs: true, level: .beginner),
        AnimalInfo(key: "animal_penguin", names: ["en": "Emperor Penguin", "pl": "Pingwin cesarski", "de": "Kaiserpinguin", "es": "Pingüino emperador", "fr": "Manchot empereur", "he": "פינגווין קיסרי"], animalClass: .bird, diet: .carnivore, habitat: .amphibious, laysEggs: true, subgroups: [.flightlessBird], level: .beginner),
        AnimalInfo(key: "animal_tree_frog", names: ["en": "Tree Frog", "pl": "Rzekotka", "de": "Laubfrosch", "es": "Rana arbórea", "fr": "Rainette", "he": "אילנית"], animalClass: .amphibian, diet: .carnivore, habitat: .amphibious, laysEggs: true, level: .beginner),
        AnimalInfo(key: "animal_crocodile", names: ["en": "Nile Crocodile", "pl": "Krokodyl nilowy", "de": "Nilkrokodil", "es": "Cocodrilo del Nilo", "fr": "Crocodile du Nil", "he": "תנין היאור"], animalClass: .reptile, diet: .carnivore, habitat: .amphibious, laysEggs: true, level: .beginner),
        AnimalInfo(key: "animal_shark", names: ["en": "Great White Shark", "pl": "Żarłacz biały", "de": "Weißer Hai", "es": "Tiburón blanco", "fr": "Grand requin blanc", "he": "עמלץ לבן"], animalClass: .fish, diet: .carnivore, habitat: .ocean, laysEggs: nil, level: .beginner),
        AnimalInfo(key: "animal_honeybee", names: ["en": "Honeybee", "pl": "Pszczoła miodna", "de": "Honigbiene", "es": "Abeja melífera", "fr": "Abeille domestique", "he": "דבורת דבש"], animalClass: .insect, diet: .herbivore, habitat: .land, laysEggs: true, subgroups: [.venomous], level: .beginner),
        AnimalInfo(key: "animal_butterfly", names: ["en": "Monarch Butterfly", "pl": "Motyl monarcha", "de": "Monarchfalter", "es": "Mariposa monarca", "fr": "Monarque", "he": "דנאית מלכותית"], animalClass: .insect, diet: .herbivore, habitat: .land, laysEggs: true, level: .beginner),
        AnimalInfo(key: "animal_panda", names: ["en": "Giant Panda", "pl": "Panda wielka", "de": "Großer Panda", "es": "Panda gigante", "fr": "Panda géant", "he": "פנדה ענקית"], animalClass: .mammal, diet: .herbivore, habitat: .land, laysEggs: false, level: .beginner),
        AnimalInfo(key: "animal_giraffe", names: ["en": "Giraffe", "pl": "Żyrafa", "de": "Giraffe", "es": "Jirafa", "fr": "Girafe", "he": "ג'ירפה"], animalClass: .mammal, diet: .herbivore, habitat: .land, laysEggs: false, level: .beginner),
        AnimalInfo(key: "animal_dog", names: ["en": "Domestic Dog", "pl": "Pies domowy", "de": "Haushund", "es": "Perro doméstico", "fr": "Chien domestique", "he": "כלב בית"], animalClass: .mammal, diet: .omnivore, habitat: .land, laysEggs: false, level: .beginner),
        AnimalInfo(key: "animal_salmon", names: ["en": "Atlantic Salmon", "pl": "Łosoś atlantycki", "de": "Atlantischer Lachs", "es": "Salmón atlántico", "fr": "Saumon atlantique", "he": "סלמון אטלנטי"], animalClass: .fish, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .beginner),
        AnimalInfo(key: "animal_sea_turtle", names: ["en": "Green Sea Turtle", "pl": "Żółw zielony", "de": "Grüne Meeresschildkröte", "es": "Tortuga verde", "fr": "Tortue verte", "he": "צב ים ירוק"], animalClass: .reptile, diet: .herbivore, habitat: .ocean, laysEggs: true, level: .beginner),
        AnimalInfo(key: "animal_owl", names: ["en": "Barn Owl", "pl": "Płomykówka", "de": "Schleiereule", "es": "Lechuza común", "fr": "Effraie des clochers", "he": "תנשמת לבנה"], animalClass: .bird, diet: .carnivore, habitat: .land, laysEggs: true, level: .beginner),

        // MARK: Easy (16)
        AnimalInfo(key: "animal_bat", names: ["en": "Fruit Bat", "pl": "Rudawka", "de": "Flughund", "es": "Zorro volador", "fr": "Roussette", "he": "עטלף פירות"], animalClass: .mammal, diet: .herbivore, habitat: .land, laysEggs: false, level: .easy),
        AnimalInfo(key: "animal_blue_whale", names: ["en": "Blue Whale", "pl": "Płetwal błękitny", "de": "Blauwal", "es": "Ballena azul", "fr": "Baleine bleue", "he": "לווייתן כחול"], animalClass: .mammal, diet: .carnivore, habitat: .ocean, laysEggs: false, subgroups: [.cetacean], level: .easy),
        AnimalInfo(key: "animal_kangaroo", names: ["en": "Red Kangaroo", "pl": "Kangur rudy", "de": "Rotes Riesenkänguru", "es": "Canguro rojo", "fr": "Kangourou roux", "he": "קנגורו אדום"], animalClass: .mammal, diet: .herbivore, habitat: .land, laysEggs: false, subgroups: [.marsupial], level: .easy),
        AnimalInfo(key: "animal_ostrich", names: ["en": "Ostrich", "pl": "Struś", "de": "Strauß", "es": "Avestruz", "fr": "Autruche", "he": "יען"], animalClass: .bird, diet: .omnivore, habitat: .land, laysEggs: true, subgroups: [.flightlessBird], level: .easy),
        AnimalInfo(key: "animal_king_cobra", names: ["en": "King Cobra", "pl": "Kobra królewska", "de": "Königskobra", "es": "Cobra real", "fr": "Cobra royal", "he": "קוברה מלכותית"], animalClass: .reptile, diet: .carnivore, habitat: .land, laysEggs: true, subgroups: [.venomous], level: .easy),
        AnimalInfo(key: "animal_fire_salamander", names: ["en": "Fire Salamander", "pl": "Salamandra plamista", "de": "Feuersalamander", "es": "Salamandra común", "fr": "Salamandre tachetée", "he": "סלמנדרת אש"], animalClass: .amphibian, diet: .carnivore, habitat: .amphibious, laysEggs: nil, level: .easy),
        AnimalInfo(key: "animal_clownfish", names: ["en": "Clownfish", "pl": "Błazenek", "de": "Clownfisch", "es": "Pez payaso", "fr": "Poisson-clown", "he": "שושנון"], animalClass: .fish, diet: .omnivore, habitat: .ocean, laysEggs: true, level: .easy),
        AnimalInfo(key: "animal_garden_spider", names: ["en": "Garden Spider", "pl": "Krzyżak ogrodowy", "de": "Gartenkreuzspinne", "es": "Araña de jardín", "fr": "Épeire diadème", "he": "עכביש הגינה"], animalClass: .arachnid, diet: .carnivore, habitat: .land, laysEggs: true, level: .easy),
        AnimalInfo(key: "animal_blue_crab", names: ["en": "Blue Crab", "pl": "Krab błękitny", "de": "Blaukrabbe", "es": "Cangrejo azul", "fr": "Crabe bleu", "he": "סרטן כחול"], animalClass: .crustacean, diet: .omnivore, habitat: .ocean, laysEggs: true, level: .easy),
        AnimalInfo(key: "animal_octopus", names: ["en": "Common Octopus", "pl": "Ośmiornica zwyczajna", "de": "Gewöhnlicher Krake", "es": "Pulpo común", "fr": "Pieuvre commune", "he": "תמנון מצוי"], animalClass: .mollusk, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .easy),
        AnimalInfo(key: "animal_wolf", names: ["en": "Gray Wolf", "pl": "Wilk szary", "de": "Wolf", "es": "Lobo gris", "fr": "Loup gris", "he": "זאב אפור"], animalClass: .mammal, diet: .carnivore, habitat: .land, laysEggs: false, level: .easy),
        AnimalInfo(key: "animal_zebra", names: ["en": "Plains Zebra", "pl": "Zebra stepowa", "de": "Steppenzebra", "es": "Cebra común", "fr": "Zèbre des plaines", "he": "זברה מצויה"], animalClass: .mammal, diet: .herbivore, habitat: .land, laysEggs: false, level: .easy),
        AnimalInfo(key: "animal_flamingo", names: ["en": "Greater Flamingo", "pl": "Flaming różowy", "de": "Rosaflamingo", "es": "Flamenco común", "fr": "Flamant rose", "he": "פלמינגו מצוי"], animalClass: .bird, diet: .omnivore, habitat: .amphibious, laysEggs: true, level: .easy),
        AnimalInfo(key: "animal_chameleon", names: ["en": "Veiled Chameleon", "pl": "Kameleon jemeński", "de": "Jemenchamäleon", "es": "Camaleón del Yemen", "fr": "Caméléon casqué", "he": "זיקית תימנית"], animalClass: .reptile, diet: .carnivore, habitat: .land, laysEggs: true, level: .easy),
        AnimalInfo(key: "animal_toad", names: ["en": "Common Toad", "pl": "Ropucha szara", "de": "Erdkröte", "es": "Sapo común", "fr": "Crapaud commun", "he": "קרפדה מצויה"], animalClass: .amphibian, diet: .carnivore, habitat: .amphibious, laysEggs: true, level: .easy),
        AnimalInfo(key: "animal_ant", names: ["en": "Red Ant", "pl": "Mrówka rudnica", "de": "Rote Waldameise", "es": "Hormiga roja", "fr": "Fourmi rousse", "he": "נמלת אש"], animalClass: .insect, diet: .omnivore, habitat: .land, laysEggs: true, level: .easy),

        // MARK: Medium (16)
        AnimalInfo(key: "animal_koala", names: ["en": "Koala", "pl": "Koala", "de": "Koala", "es": "Koala", "fr": "Koala", "he": "קואלה"], animalClass: .mammal, diet: .herbivore, habitat: .land, laysEggs: false, subgroups: [.marsupial], level: .medium),
        AnimalInfo(key: "animal_chimpanzee", names: ["en": "Chimpanzee", "pl": "Szympans", "de": "Schimpanse", "es": "Chimpancé", "fr": "Chimpanzé", "he": "שימפנזה"], animalClass: .mammal, diet: .omnivore, habitat: .land, laysEggs: false, subgroups: [.primate], level: .medium),
        AnimalInfo(key: "animal_seal", names: ["en": "Harbor Seal", "pl": "Foka pospolita", "de": "Seehund", "es": "Foca común", "fr": "Phoque veau-marin", "he": "כלב ים מצוי"], animalClass: .mammal, diet: .carnivore, habitat: .amphibious, laysEggs: false, level: .medium),
        AnimalInfo(key: "animal_seahorse", names: ["en": "Seahorse", "pl": "Konik morski", "de": "Seepferdchen", "es": "Caballito de mar", "fr": "Hippocampe", "he": "סוסון ים"], animalClass: .fish, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .medium),
        AnimalInfo(key: "animal_scorpion", names: ["en": "Emperor Scorpion", "pl": "Skorpion cesarski", "de": "Kaiserskorpion", "es": "Escorpión emperador", "fr": "Scorpion empereur", "he": "עקרב קיסרי"], animalClass: .arachnid, diet: .carnivore, habitat: .land, laysEggs: nil, subgroups: [.venomous], level: .medium),
        AnimalInfo(key: "animal_lobster", names: ["en": "American Lobster", "pl": "Homar amerykański", "de": "Amerikanischer Hummer", "es": "Bogavante americano", "fr": "Homard américain", "he": "לובסטר אמריקאי"], animalClass: .crustacean, diet: .omnivore, habitat: .ocean, laysEggs: true, level: .medium),
        AnimalInfo(key: "animal_snail", names: ["en": "Garden Snail", "pl": "Ślimak ogrodowy", "de": "Garten-Bänderschnecke", "es": "Caracol de jardín", "fr": "Escargot petit-gris", "he": "חילזון גינה"], animalClass: .mollusk, diet: .herbivore, habitat: .land, laysEggs: true, level: .medium),
        AnimalInfo(key: "animal_jellyfish", names: ["en": "Moon Jellyfish", "pl": "Chełbia modra", "de": "Ohrenqualle", "es": "Medusa luna", "fr": "Méduse lune", "he": "מדוזת ירח"], animalClass: .cnidarian, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .medium),
        AnimalInfo(key: "animal_starfish", names: ["en": "Common Starfish", "pl": "Rozgwiazda pospolita", "de": "Gemeiner Seestern", "es": "Estrella de mar común", "fr": "Étoile de mer commune", "he": "כוכב ים מצוי"], animalClass: .echinoderm, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .medium),
        AnimalInfo(key: "animal_iguana", names: ["en": "Green Iguana", "pl": "Legwan zielony", "de": "Grüner Leguan", "es": "Iguana verde", "fr": "Iguane vert", "he": "איגואנה ירוקה"], animalClass: .reptile, diet: .herbivore, habitat: .land, laysEggs: true, level: .medium),
        AnimalInfo(key: "animal_newt", names: ["en": "Smooth Newt", "pl": "Traszka zwyczajna", "de": "Teichmolch", "es": "Tritón común", "fr": "Triton ponctué", "he": "טריטון מצוי"], animalClass: .amphibian, diet: .carnivore, habitat: .amphibious, laysEggs: true, level: .medium),
        AnimalInfo(key: "animal_mantis", names: ["en": "Praying Mantis", "pl": "Modliszka", "de": "Gottesanbeterin", "es": "Mantis religiosa", "fr": "Mante religieuse", "he": "גמל שלמה"], animalClass: .insect, diet: .carnivore, habitat: .land, laysEggs: true, level: .medium),
        AnimalInfo(key: "animal_puffin", names: ["en": "Atlantic Puffin", "pl": "Maskonur", "de": "Papageitaucher", "es": "Frailecillo atlántico", "fr": "Macareux moine", "he": "תוכי ים"], animalClass: .bird, diet: .carnivore, habitat: .amphibious, laysEggs: true, level: .medium),
        AnimalInfo(key: "animal_hippo", names: ["en": "Hippopotamus", "pl": "Hipopotam", "de": "Flusspferd", "es": "Hipopótamo", "fr": "Hippopotame", "he": "היפופוטם"], animalClass: .mammal, diet: .herbivore, habitat: .amphibious, laysEggs: false, level: .medium),
        AnimalInfo(key: "animal_orca", names: ["en": "Orca", "pl": "Orka", "de": "Orca", "es": "Orca", "fr": "Orque", "he": "אורקה"], animalClass: .mammal, diet: .carnivore, habitat: .ocean, laysEggs: false, subgroups: [.cetacean], level: .medium),
        AnimalInfo(key: "animal_gorilla", names: ["en": "Western Gorilla", "pl": "Goryl nizinny", "de": "Westlicher Gorilla", "es": "Gorila occidental", "fr": "Gorille de l'Ouest", "he": "גורילה מערבית"], animalClass: .mammal, diet: .herbivore, habitat: .land, laysEggs: false, subgroups: [.primate], level: .medium),

        // MARK: Hard (16)
        AnimalInfo(key: "animal_platypus", names: ["en": "Platypus", "pl": "Dziobak", "de": "Schnabeltier", "es": "Ornitorrinco", "fr": "Ornithorynque", "he": "ברווזן"], animalClass: .mammal, diet: .carnivore, habitat: .amphibious, laysEggs: true, subgroups: [.monotreme, .venomous], level: .hard),
        AnimalInfo(key: "animal_echidna", names: ["en": "Echidna", "pl": "Kolczatka", "de": "Ameisenigel", "es": "Equidna", "fr": "Échidné", "he": "קיפודן נמלים"], animalClass: .mammal, diet: .carnivore, habitat: .land, laysEggs: true, subgroups: [.monotreme], level: .hard),
        AnimalInfo(key: "animal_axolotl", names: ["en": "Axolotl", "pl": "Aksolotl", "de": "Axolotl", "es": "Ajolote", "fr": "Axolotl", "he": "אקסולוטל"], animalClass: .amphibian, diet: .carnivore, habitat: .freshwater, laysEggs: true, level: .hard),
        AnimalInfo(key: "animal_komodo", names: ["en": "Komodo Dragon", "pl": "Waran z Komodo", "de": "Komodowaran", "es": "Dragón de Komodo", "fr": "Dragon de Komodo", "he": "דרקון קומודו"], animalClass: .reptile, diet: .carnivore, habitat: .land, laysEggs: true, subgroups: [.venomous], level: .hard),
        AnimalInfo(key: "animal_kiwi", names: ["en": "Kiwi", "pl": "Kiwi", "de": "Kiwi", "es": "Kiwi", "fr": "Kiwi", "he": "קיווי"], animalClass: .bird, diet: .omnivore, habitat: .land, laysEggs: true, subgroups: [.flightlessBird], level: .hard),
        AnimalInfo(key: "animal_wombat", names: ["en": "Common Wombat", "pl": "Wombat", "de": "Nacktnasenwombat", "es": "Wombat común", "fr": "Wombat commun", "he": "וומבט מצוי"], animalClass: .mammal, diet: .herbivore, habitat: .land, laysEggs: false, subgroups: [.marsupial], level: .hard),
        AnimalInfo(key: "animal_orangutan", names: ["en": "Orangutan", "pl": "Orangutan", "de": "Orang-Utan", "es": "Orangután", "fr": "Orang-outan", "he": "אורנגאוטן"], animalClass: .mammal, diet: .omnivore, habitat: .land, laysEggs: false, subgroups: [.primate], level: .hard),
        AnimalInfo(key: "animal_manta_ray", names: ["en": "Manta Ray", "pl": "Manta", "de": "Mantarochen", "es": "Mantarraya", "fr": "Raie manta", "he": "מנטה ענקית"], animalClass: .fish, diet: .carnivore, habitat: .ocean, laysEggs: nil, level: .hard),
        AnimalInfo(key: "animal_giant_squid", names: ["en": "Giant Squid", "pl": "Kałamarnica olbrzymia", "de": "Riesenkalmar", "es": "Calamar gigante", "fr": "Calmar géant", "he": "דיונון ענק"], animalClass: .mollusk, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .hard),
        AnimalInfo(key: "animal_giant_clam", names: ["en": "Giant Clam", "pl": "Przydacznia olbrzymia", "de": "Riesenmuschel", "es": "Almeja gigante", "fr": "Bénitier géant", "he": "צדפת ענק"], animalClass: .mollusk, diet: .omnivore, habitat: .ocean, laysEggs: true, level: .hard),
        AnimalInfo(key: "animal_sea_anemone", names: ["en": "Sea Anemone", "pl": "Ukwiał", "de": "Seeanemone", "es": "Anémona de mar", "fr": "Anémone de mer", "he": "שושנת ים"], animalClass: .cnidarian, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .hard),
        AnimalInfo(key: "animal_sea_urchin", names: ["en": "Purple Sea Urchin", "pl": "Jeżowiec purpurowy", "de": "Purpur-Seeigel", "es": "Erizo de mar púrpura", "fr": "Oursin violet", "he": "קיפוד ים סגול"], animalClass: .echinoderm, diet: .herbivore, habitat: .ocean, laysEggs: true, level: .hard),
        AnimalInfo(key: "animal_earthworm", names: ["en": "Earthworm", "pl": "Dżdżownica", "de": "Regenwurm", "es": "Lombriz de tierra", "fr": "Ver de terre", "he": "שלשול"], animalClass: .annelid, diet: .omnivore, habitat: .land, laysEggs: true, level: .hard),
        AnimalInfo(key: "animal_dragonfly", names: ["en": "Dragonfly", "pl": "Ważka", "de": "Libelle", "es": "Libélula", "fr": "Libellule", "he": "שפירית"], animalClass: .insect, diet: .carnivore, habitat: .amphibious, laysEggs: true, level: .hard),
        AnimalInfo(key: "animal_narwhal", names: ["en": "Narwhal", "pl": "Narwal", "de": "Narwal", "es": "Narval", "fr": "Narval", "he": "חדשן"], animalClass: .mammal, diet: .carnivore, habitat: .ocean, laysEggs: false, subgroups: [.cetacean], level: .hard),
        AnimalInfo(key: "animal_manatee", names: ["en": "Manatee", "pl": "Manat", "de": "Seekuh", "es": "Manatí", "fr": "Lamantin", "he": "תחש נהרות"], animalClass: .mammal, diet: .herbivore, habitat: .amphibious, laysEggs: false, level: .hard),

        // MARK: Ultimate (16)
        AnimalInfo(key: "animal_opossum", names: ["en": "Virginia Opossum", "pl": "Dydelf północny", "de": "Nordopossum", "es": "Zarigüeya común", "fr": "Opossum de Virginie", "he": "אופוסום וירג'יניה"], animalClass: .mammal, diet: .omnivore, habitat: .land, laysEggs: false, subgroups: [.marsupial], level: .ultimate),
        AnimalInfo(key: "animal_tasmanian_devil", names: ["en": "Tasmanian Devil", "pl": "Diabeł tasmański", "de": "Beutelteufel", "es": "Demonio de Tasmania", "fr": "Diable de Tasmanie", "he": "שד טסמני"], animalClass: .mammal, diet: .carnivore, habitat: .land, laysEggs: false, subgroups: [.marsupial], level: .ultimate),
        AnimalInfo(key: "animal_lemur", names: ["en": "Ring-Tailed Lemur", "pl": "Lemur katta", "de": "Katta", "es": "Lémur de cola anillada", "fr": "Maki catta", "he": "למור זנב-טבעת"], animalClass: .mammal, diet: .omnivore, habitat: .land, laysEggs: false, subgroups: [.primate], level: .ultimate),
        AnimalInfo(key: "animal_cassowary", names: ["en": "Cassowary", "pl": "Kazuar", "de": "Kasuar", "es": "Casuario", "fr": "Casoar", "he": "קזואר"], animalClass: .bird, diet: .omnivore, habitat: .land, laysEggs: true, subgroups: [.flightlessBird], level: .ultimate),
        AnimalInfo(key: "animal_gecko", names: ["en": "Leopard Gecko", "pl": "Gekon lamparci", "de": "Leopardgecko", "es": "Gecko leopardo", "fr": "Gecko léopard", "he": "שממית נמרית"], animalClass: .reptile, diet: .carnivore, habitat: .land, laysEggs: true, level: .ultimate),
        AnimalInfo(key: "animal_caecilian", names: ["en": "Caecilian", "pl": "Płaz beznogi", "de": "Blindwühle", "es": "Cecilia", "fr": "Cécilie", "he": "חסר-רגליים"], animalClass: .amphibian, diet: .carnivore, habitat: .amphibious, laysEggs: nil, level: .ultimate),
        AnimalInfo(key: "animal_eel", names: ["en": "European Eel", "pl": "Węgorz europejski", "de": "Europäischer Aal", "es": "Anguila europea", "fr": "Anguille d'Europe", "he": "צלופח אירופי"], animalClass: .fish, diet: .carnivore, habitat: .amphibious, laysEggs: true, level: .ultimate),
        AnimalInfo(key: "animal_piranha", names: ["en": "Red-Bellied Piranha", "pl": "Pirania czerwona", "de": "Roter Piranha", "es": "Piraña roja", "fr": "Piranha rouge", "he": "פיראניה אדומה"], animalClass: .fish, diet: .omnivore, habitat: .freshwater, laysEggs: true, level: .ultimate),
        AnimalInfo(key: "animal_tarantula", names: ["en": "Goliath Tarantula", "pl": "Ptasznik goliat", "de": "Goliath-Vogelspinne", "es": "Tarántula goliat", "fr": "Mygale de Leblond", "he": "טרנטולת גוליית"], animalClass: .arachnid, diet: .carnivore, habitat: .land, laysEggs: true, subgroups: [.venomous], level: .ultimate),
        AnimalInfo(key: "animal_tick", names: ["en": "Deer Tick", "pl": "Kleszcz", "de": "Hirschzecke", "es": "Garrapata del ciervo", "fr": "Tique du cerf", "he": "קרציית אייל"], animalClass: .arachnid, diet: .carnivore, habitat: .land, laysEggs: true, level: .ultimate),
        AnimalInfo(key: "animal_shrimp", names: ["en": "Whiteleg Shrimp", "pl": "Krewetka białonoga", "de": "Weißfußgarnele", "es": "Camarón patiblanco", "fr": "Crevette à pattes blanches", "he": "שרימפס לבן-רגל"], animalClass: .crustacean, diet: .omnivore, habitat: .ocean, laysEggs: true, level: .ultimate),
        AnimalInfo(key: "animal_barnacle", names: ["en": "Acorn Barnacle", "pl": "Pąkla", "de": "Seepocke", "es": "Percebe bellota", "fr": "Balane", "he": "בלוט ים"], animalClass: .crustacean, diet: .omnivore, habitat: .ocean, laysEggs: true, level: .ultimate),
        AnimalInfo(key: "animal_cuttlefish", names: ["en": "Common Cuttlefish", "pl": "Mątwa zwyczajna", "de": "Gemeiner Tintenfisch", "es": "Sepia común", "fr": "Seiche commune", "he": "דיונון הרוקחים"], animalClass: .mollusk, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .ultimate),
        AnimalInfo(key: "animal_nautilus", names: ["en": "Chambered Nautilus", "pl": "Łodzik", "de": "Perlboot", "es": "Nautilo", "fr": "Nautile", "he": "נאוטילוס"], animalClass: .mollusk, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .ultimate),
        AnimalInfo(key: "animal_brain_coral", names: ["en": "Brain Coral", "pl": "Koralowiec mózgowy", "de": "Hirnkoralle", "es": "Coral cerebro", "fr": "Corail cerveau", "he": "אלמוג מוח"], animalClass: .cnidarian, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .ultimate),
        AnimalInfo(key: "animal_leech", names: ["en": "Medicinal Leech", "pl": "Pijawka lekarska", "de": "Medizinischer Blutegel", "es": "Sanguijuela medicinal", "fr": "Sangsue médicinale", "he": "עלוקה רפואית"], animalClass: .annelid, diet: .carnivore, habitat: .freshwater, laysEggs: true, level: .ultimate),

        // MARK: Godlike (16)
        AnimalInfo(key: "animal_pangolin", names: ["en": "Pangolin", "pl": "Łuskowiec", "de": "Schuppentier", "es": "Pangolín", "fr": "Pangolin", "he": "פנגולין"], animalClass: .mammal, diet: .carnivore, habitat: .land, laysEggs: false, level: .godlike),
        AnimalInfo(key: "animal_capybara", names: ["en": "Capybara", "pl": "Kapibara", "de": "Wasserschwein", "es": "Capibara", "fr": "Capybara", "he": "קפיבארה"], animalClass: .mammal, diet: .herbivore, habitat: .amphibious, laysEggs: false, level: .godlike),
        AnimalInfo(key: "animal_dugong", names: ["en": "Dugong", "pl": "Diugoń", "de": "Dugong", "es": "Dugongo", "fr": "Dugong", "he": "תחש המשכן"], animalClass: .mammal, diet: .herbivore, habitat: .ocean, laysEggs: false, level: .godlike),
        AnimalInfo(key: "animal_emu", names: ["en": "Emu", "pl": "Emu", "de": "Emu", "es": "Emú", "fr": "Émeu", "he": "אמו"], animalClass: .bird, diet: .omnivore, habitat: .land, laysEggs: true, subgroups: [.flightlessBird], level: .godlike),
        AnimalInfo(key: "animal_tuatara", names: ["en": "Tuatara", "pl": "Hatteria", "de": "Brückenechse", "es": "Tuátara", "fr": "Tuatara", "he": "טואטרה"], animalClass: .reptile, diet: .carnivore, habitat: .land, laysEggs: true, level: .godlike),
        AnimalInfo(key: "animal_gharial", names: ["en": "Gharial", "pl": "Gawial", "de": "Gangesgavial", "es": "Gavial", "fr": "Gavial", "he": "גביאל"], animalClass: .reptile, diet: .carnivore, habitat: .freshwater, laysEggs: true, level: .godlike),
        AnimalInfo(key: "animal_coelacanth", names: ["en": "Coelacanth", "pl": "Latimeria", "de": "Quastenflosser", "es": "Celacanto", "fr": "Cœlacanthe", "he": "צלקנת"], animalClass: .fish, diet: .carnivore, habitat: .ocean, laysEggs: nil, level: .godlike),
        AnimalInfo(key: "animal_mudskipper", names: ["en": "Mudskipper", "pl": "Poskoczek mułowy", "de": "Schlammspringer", "es": "Saltarín del fango", "fr": "Périophtalme", "he": "יבשתן"], animalClass: .fish, diet: .omnivore, habitat: .amphibious, laysEggs: true, level: .godlike),
        AnimalInfo(key: "animal_horseshoe_crab", names: ["en": "Horseshoe Crab", "pl": "Skrzypłocz", "de": "Pfeilschwanzkrebs", "es": "Cangrejo herradura", "fr": "Limule", "he": "סרטן פרסה"], animalClass: .chelicerate, diet: .carnivore, habitat: .ocean, laysEggs: true, level: .godlike),
        AnimalInfo(key: "animal_woodlouse", names: ["en": "Woodlouse", "pl": "Prosionek", "de": "Assel", "es": "Cochinilla de humedad", "fr": "Cloporte", "he": "כדרורית"], animalClass: .crustacean, diet: .omnivore, habitat: .land, laysEggs: true, level: .godlike),
        AnimalInfo(key: "animal_centipede", names: ["en": "Giant Centipede", "pl": "Skolopendra olbrzymia", "de": "Riesenläufer", "es": "Ciempiés gigante", "fr": "Scolopendre géante", "he": "נדל ענק"], animalClass: .myriapod, diet: .carnivore, habitat: .land, laysEggs: true, subgroups: [.venomous], level: .godlike),
        AnimalInfo(key: "animal_millipede", names: ["en": "Giant Millipede", "pl": "Krocionóg olbrzymi", "de": "Riesenschnurfüßer", "es": "Milpiés gigante", "fr": "Mille-pattes géant", "he": "רב-רגל ענק"], animalClass: .myriapod, diet: .herbivore, habitat: .land, laysEggs: true, level: .godlike),
        AnimalInfo(key: "animal_sea_cucumber", names: ["en": "Sea Cucumber", "pl": "Strzykwa", "de": "Seegurke", "es": "Pepino de mar", "fr": "Concombre de mer", "he": "מלפפון ים"], animalClass: .echinoderm, diet: .omnivore, habitat: .ocean, laysEggs: true, level: .godlike),
        AnimalInfo(key: "animal_man_o_war", names: ["en": "Portuguese Man o' War", "pl": "Żeglarz portugalski", "de": "Portugiesische Galeere", "es": "Carabela portuguesa", "fr": "Physalie", "he": "ספינת קרב פורטוגזית"], animalClass: .cnidarian, diet: .carnivore, habitat: .ocean, laysEggs: nil, subgroups: [.venomous], level: .godlike),
        AnimalInfo(key: "animal_hydra", names: ["en": "Freshwater Hydra", "pl": "Stułbia", "de": "Süßwasserpolyp", "es": "Hidra de agua dulce", "fr": "Hydre d'eau douce", "he": "הידרה"], animalClass: .cnidarian, diet: .carnivore, habitat: .freshwater, laysEggs: nil, level: .godlike),
        AnimalInfo(key: "animal_tardigrade", names: ["en": "Tardigrade", "pl": "Niesporczak", "de": "Bärtierchen", "es": "Tardígrado", "fr": "Tardigrade", "he": "דובון מים"], animalClass: .tardigrade, diet: .omnivore, habitat: .amphibious, laysEggs: true, level: .godlike)
    ]

    // MARK: - 50. Animal Kingdoms Generator

    func generateAnimalKingdom(level: GameLevel, maxTime: Double) -> Question {
        let pool = animalKingdomPool(for: level)
        let animal = pool.randomElement() ?? Self.animalStorage[0]
        return makeAnimalKingdomQuestion(from: animal, level: level, maxTime: maxTime)
    }

    private func eligibleAnimalChallenges(for animal: AnimalInfo, level: GameLevel) -> [AnimalGroupChallenge] {
        var candidates: [AnimalGroupChallenge] = [
            .byClass(animal.animalClass),
            .vertebrates,
            .invertebrates,
            .arthropods,
            .warmBlooded,
            .coldBlooded,
            .eggLaying,
            .liveBearing,
            .marsupials,
            .monotremes,
            .primates,
            .cetaceans,
            .flightlessBirds
        ]
        candidates = candidates.filter { challenge in
            guard challenge.minLevel.rawValue <= level.rawValue else { return false }
            guard challenge.matches(animal) == true else { return false }
            let matchingCount = Self.animalStorage.filter { challenge.matches($0) == true }.count
            let nonMatchingCount = Self.animalStorage.filter { challenge.matches($0) == false }.count
            return matchingCount >= 2 && nonMatchingCount >= 3
        }
        return candidates
    }

    func makeAnimalKingdomQuestion(from animal: AnimalInfo, level: GameLevel, maxTime: Double) -> Question {
        let useMultiSelect = Bool.random()
        if useMultiSelect, let challenge = eligibleAnimalChallenges(for: animal, level: level).randomElement() {
            return makeAnimalMultiSelectQuestion(for: animal, challenge: challenge, level: level, maxTime: maxTime)
        }
        return makeAnimalClassSingleChoiceQuestion(for: animal, level: level, maxTime: maxTime)
    }

    private func makeAnimalClassSingleChoiceQuestion(for animal: AnimalInfo, level: GameLevel, maxTime: Double) -> Question {
        let correctClass = animal.animalClass
        let correctText = localizedAnimalClass(for: correctClass)

        let confusing = correctClass.confusingClasses.filter { $0 != correctClass }.shuffled()
        let sameTierFallback = AnimalClass.allCases
            .filter { $0 != correctClass && AnimalGroupChallenge.byClass($0).minLevel.rawValue <= max(level.rawValue, GameLevel.easy.rawValue) }
            .shuffled()
        let allFallback = AnimalClass.allCases.filter { $0 != correctClass }.shuffled()

        var chosenDistractors: [String] = []
        var used = Set<String>([correctText.lowercased()])
        for cls in (confusing + sameTierFallback + allFallback) {
            if chosenDistractors.count >= 3 { break }
            let text = localizedAnimalClass(for: cls)
            if used.insert(text.lowercased()).inserted {
                chosenDistractors.append(text)
            }
        }

        let options = makeStringOptions(correct: correctText, distractors: chosenDistractors)
        let correctIdx = options.firstIndex(of: correctText) ?? 0

        return Question(
            itemKey: animal.key,
            text: localizedAnimalName(for: animal),
            subtext: NSLocalizedString("prompt_animal_which_class", comment: "Which animal group does this belong to?"),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func makeAnimalMultiSelectQuestion(
        for animal: AnimalInfo,
        challenge: AnimalGroupChallenge,
        level: GameLevel,
        maxTime: Double
    ) -> Question {
        let matchingPool = Self.animalStorage
            .filter { $0.key != animal.key && challenge.matches($0) == true }
            .shuffled()
        let nonMatchingConfusing = Self.animalStorage
            .filter {
                $0.key != animal.key &&
                challenge.matches($0) == false &&
                animal.animalClass.confusingClasses.contains($0.animalClass)
            }
            .shuffled()
        let nonMatchingFallback = Self.animalStorage
            .filter { $0.key != animal.key && challenge.matches($0) == false }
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

        var chosenCorrect: [AnimalInfo] = [animal]
        var usedKeys = Set<String>([animal.key])
        var usedLoc = Set<String>([localizedAnimalName(for: animal).lowercased()])

        for cand in matchingPool {
            if chosenCorrect.count >= desiredCorrect { break }
            let loc = localizedAnimalName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenCorrect.append(cand)
            }
        }

        let neededDistractors = 4 - chosenCorrect.count
        var chosenDistractors: [AnimalInfo] = []
        for cand in (nonMatchingConfusing + nonMatchingFallback) {
            if chosenDistractors.count >= neededDistractors { break }
            let loc = localizedAnimalName(for: cand).lowercased()
            if usedKeys.insert(cand.key).inserted && usedLoc.insert(loc).inserted {
                chosenDistractors.append(cand)
            }
        }

        var combined: [(AnimalInfo, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { localizedAnimalName(for: $0.0) }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: animal.key,
            text: localizedAnimalChallenge(for: challenge),
            subtext: NSLocalizedString("prompt_animal_select_group", comment: "Select all animals in this group"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    func animalChallenge(matchingLocalizedTitle title: String) -> AnimalGroupChallenge? {
        let allChallenges: [AnimalGroupChallenge] =
            AnimalClass.allCases.map { .byClass($0) } +
            [.vertebrates, .invertebrates, .arthropods, .warmBlooded, .coldBlooded, .eggLaying, .liveBearing, .marsupials, .monotremes, .primates, .cetaceans, .flightlessBirds]
        let lower = title.lowercased()
        return allChallenges.first { localizedAnimalChallenge(for: $0).lowercased() == lower }
    }
}
