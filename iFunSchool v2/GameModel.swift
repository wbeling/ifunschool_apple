import Foundation
import SwiftUI

enum TrafficSignRegion: String, CaseIterable, Identifiable, Codable {
    case european = "eu"
    case polish = "pl"
    case us = "us"

    var id: String { rawValue }

    private static let defaultsKey = "selectedTrafficSignRegion"

    var odrTag: String {
        switch self {
        case .european: return "traffic_signs_eu"
        case .polish: return "traffic_signs_pl"
        case .us: return "traffic_signs_us"
        }
    }

    var assetFolderName: String {
        switch self {
        case .european: return "TrafficSigns"
        case .polish: return "TrafficSignsPL"
        case .us: return "TrafficSignsUS"
        }
    }

    var flagEmoji: String {
        switch self {
        case .european: return "🇪🇺"
        case .polish: return "🇵🇱"
        case .us: return "🇺🇸"
        }
    }

    var titleKey: String {
        switch self {
        case .european: return "traffic_signs_region_eu"
        case .polish: return "traffic_signs_region_pl"
        case .us: return "traffic_signs_region_us"
        }
    }

    var subtitleKey: String {
        switch self {
        case .european: return "traffic_signs_region_eu_desc"
        case .polish: return "traffic_signs_region_pl_desc"
        case .us: return "traffic_signs_region_us_desc"
        }
    }

    var title: String {
        NSLocalizedString(titleKey, comment: "")
    }

    var subtitle: String {
        NSLocalizedString(subtitleKey, comment: "")
    }

    static var defaultRegion: TrafficSignRegion {
        let preferred = Locale.preferredLanguages.first?.lowercased() ?? ""
        if preferred.hasPrefix("pl") {
            return .polish
        }
        let regionCode = Locale.current.regionCode?.uppercased() ?? ""
        if regionCode == "US" {
            return .us
        }
        return .european
    }

    static var selectedRegion: TrafficSignRegion {
        get {
            if let raw = UserDefaults.standard.string(forKey: defaultsKey),
               let region = TrafficSignRegion(rawValue: raw) {
                return region
            }
            return defaultRegion
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: defaultsKey)
        }
    }
}

enum DrivingHandedness: String, CaseIterable, Identifiable, Codable {
    case rightHand = "right"
    case leftHand = "left"

    var id: String { rawValue }

    private static let defaultsKey = "selectedDrivingHandedness"
    private static let leftHandRegions: Set<String> = [
        "GB", "IE", "AU", "NZ", "JP", "IN", "ZA", "SG", "MY", "TH", "HK",
        "CY", "MT", "PK", "BD", "LK", "KE", "JM", "BB", "BS", "GY", "SR"
    ]

    static var defaultHandedness: DrivingHandedness {
        let code: String?
        if #available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *) {
            code = Locale.current.region?.identifier.uppercased()
        } else {
            code = Locale.current.regionCode?.uppercased()
        }
        if let code, leftHandRegions.contains(code) {
            return .leftHand
        }
        return .rightHand
    }

    static var selected: DrivingHandedness {
        get {
            if let raw = UserDefaults.standard.string(forKey: defaultsKey),
               let value = DrivingHandedness(rawValue: raw) {
                return value
            }
            return defaultHandedness
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: defaultsKey)
        }
    }

    var title: String {
        switch self {
        case .rightHand: return NSLocalizedString("driving_side_right_title", comment: "Right-Hand Traffic")
        case .leftHand: return NSLocalizedString("driving_side_left_title", comment: "Left-Hand Traffic")
        }
    }

    var subtitle: String {
        switch self {
        case .rightHand: return NSLocalizedString("driving_side_right_subtitle", comment: "Drive on right · yield to right")
        case .leftHand: return NSLocalizedString("driving_side_left_subtitle", comment: "Drive on left · yield to left")
        }
    }

    var flagBadges: String {
        switch self {
        case .rightHand: return "🇪🇺 🇺🇸 🇵🇱 🇩🇪"
        case .leftHand: return "🇬🇧 🇮🇪 🇦🇺 🇯🇵"
        }
    }

    var shortBadge: String {
        switch self {
        case .rightHand: return "RHT"
        case .leftHand: return "LHT"
        }
    }
}

enum ProgressCategory: String, CaseIterable, Identifiable {
    case addition = "Dodawanie"
    case subtraction = "Odejmowanie"
    case multiplication = "Mnożenie"
    case division = "Dzielenie"
    case flags = "Flagi"
    case capitals = "Stolice"
    case elements = "Pierwiastki"
    case compounds = "Związki"
    case romanNumerals = "Rzymskie"
    case powersRoots = "Potęgi"
    case fractions = "Ułamki"
    case unitConversions = "Jednostki"
    case binaryNumbers = "Systemy liczbowe"
    case worldCurrencies = "Waluty"
    case greekAlphabet = "Alfabet grecki"
    case physicsFormulas = "Fizyka"
    case primesDivisibility = "Liczby pierwsze"
    case geometry = "Geometria"
    case astronomy = "Astronomia"
    case analogClock = "Zegar"
    case musicNotation = "Muzyka"
    case trafficSigns = "Znaki drogowe"
    case countrySilhouettes = "Kontury"
    case countryBorders = "Granice"
    case primeSieve = "Sito liczbowe"
    case elementFamilies = "Rodziny pierwiastków"
    case colorMatching = "Dopasowanie kolorów"
    case sortNumbers = "Sortowanie liczb"
    case scienceSequences = "Sekwencje naukowe"
    case historicalTimelines = "Osie czasu"
    case earTraining = "Trening słuchu"
    case audioMorse = "Alfabet Morse'a"
    case irregularVerbs = "Czasowniki nieregularne"
    case worldRivers = "Rzeki świata"
    case riverShapes = "Kształty rzek"
    case seasCountries = "Morza i oceany"
    case animalKingdom = "Królestwo zwierząt"
    case humanAnatomy = "Anatomia człowieka"
    case foodChains = "Łańcuchy pokarmowe"
    case cellGenetics = "Biologia komórki i genetyka"
    case plantsTrees = "Drzewa, liście i rośliny"
    case wordRelations = "Synonimy, antonimy i mylące słowa"
    case partsOfSpeech = "Części mowy i przyimki"
    case wordRoots = "Rdzenie greckie i łacińskie"
    case writingSystems = "Systemy pisma świata"
    case inventions = "Wynalazki i odkrycia naukowe"
    case worldLandmarks = "Zabytki i cuda świata"
    case worldMythology = "Mitologia świata"
    case booksArt = "Książki, autorzy i nurty sztuki"
    case weatherCompass = "Pogoda i nawigacja"
    case safetySymbols = "Symbole bezpieczeństwa i codzienne"
    case csFundamentals = "Jednostki danych i podstawy IT"
    case worldPeaks = "Szczyty świata"
    case rangesDeserts = "Pasma górskie i pustynie"
    case musicalInstruments = "Instrumenty muzyczne i rodziny"
    case englishSpelling = "Pisownia angielska"
    case spokenLanguage = "Rozpoznawanie języków"
    case travelCodes = "Kody lotnisk IATA i kierunkowe"
    case colorTheory = "Teoria i mieszanie kolorów"
    case rhythmMeter = "Rytm i metrum"

    var id: String { rawValue }

    var requiresIOS16: Bool {
        self == .astronomy
    }

    var isAvailableOnCurrentOS: Bool {
        if requiresIOS16 {
            if #available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *) {
                return true
            }
            return false
        }
        return true
    }

    static var availableCases: [ProgressCategory] {
        allCases.filter { $0.isAvailableOnCurrentOS }
    }

    var title: String {
        switch self {
        case .addition: return NSLocalizedString("progress_cat_addition", comment: "Addition")
        case .subtraction: return NSLocalizedString("progress_cat_subtraction", comment: "Subtraction")
        case .multiplication: return NSLocalizedString("progress_cat_multiplication", comment: "Multiplication")
        case .division: return NSLocalizedString("progress_cat_division", comment: "Division")
        case .flags: return NSLocalizedString("progress_cat_flags", comment: "Flags")
        case .capitals: return NSLocalizedString("progress_cat_capitals", comment: "Capitals")
        case .elements: return NSLocalizedString("progress_cat_elements", comment: "Elements")
        case .compounds: return NSLocalizedString("progress_cat_compounds", comment: "Chemical Compounds")
        case .romanNumerals: return NSLocalizedString("progress_cat_roman", comment: "Roman Numerals")
        case .powersRoots: return NSLocalizedString("progress_cat_powers", comment: "Powers & Roots")
        case .fractions: return NSLocalizedString("progress_cat_fractions", comment: "Fractions & Percentages")
        case .unitConversions: return NSLocalizedString("progress_cat_units", comment: "Unit Conversions")
        case .binaryNumbers: return NSLocalizedString("progress_cat_binary", comment: "Binary & Hex")
        case .worldCurrencies: return NSLocalizedString("progress_cat_currencies", comment: "World Currencies")
        case .greekAlphabet: return NSLocalizedString("progress_cat_greek", comment: "Greek & Symbols")
        case .physicsFormulas: return NSLocalizedString("progress_cat_physics", comment: "Physics")
        case .primesDivisibility: return NSLocalizedString("progress_cat_primes", comment: "Primes & Divisibility")
        case .geometry: return NSLocalizedString("progress_cat_geometry", comment: "Geometry")
        case .astronomy: return NSLocalizedString("progress_cat_astronomy", comment: "Astronomy")
        case .analogClock: return NSLocalizedString("progress_cat_analog_clock", comment: "Analog Clock")
        case .musicNotation: return NSLocalizedString("progress_cat_music_notation", comment: "Music Notation")
        case .trafficSigns: return NSLocalizedString("progress_cat_traffic_signs", comment: "Traffic Signs")
        case .countrySilhouettes: return NSLocalizedString("progress_cat_country_silhouettes", comment: "Country Silhouettes")
        case .countryBorders: return NSLocalizedString("progress_cat_country_borders", comment: "Country Borders")
        case .primeSieve: return NSLocalizedString("progress_cat_prime_sieve", comment: "Prime & Factor Sieve")
        case .elementFamilies: return NSLocalizedString("progress_cat_element_families", comment: "Element Families")
        case .colorMatching: return NSLocalizedString("progress_cat_color_matching", comment: "Color Matching")
        case .sortNumbers: return NSLocalizedString("progress_cat_sort_numbers", comment: "Sort Values")
        case .scienceSequences: return NSLocalizedString("progress_cat_science_sequences", comment: "Science Sequences")
        case .historicalTimelines: return NSLocalizedString("progress_cat_historical_timelines", comment: "Historical Timelines")
        case .earTraining: return NSLocalizedString("progress_cat_ear_training", comment: "Ear Training")
        case .audioMorse: return NSLocalizedString("progress_cat_audio_morse", comment: "Audio Morse Code")
        case .irregularVerbs: return NSLocalizedString("progress_cat_irregular_verbs", comment: "Irregular Verbs")
        case .worldRivers: return NSLocalizedString("progress_cat_world_rivers", comment: "World Rivers")
        case .riverShapes: return NSLocalizedString("progress_cat_river_shapes", comment: "River Shapes")
        case .seasCountries: return NSLocalizedString("progress_cat_seas_countries", comment: "Seas & Oceans")
        case .animalKingdom: return NSLocalizedString("progress_cat_animal_kingdom", comment: "Animal Kingdoms")
        case .humanAnatomy: return NSLocalizedString("progress_cat_human_anatomy", comment: "Human Anatomy")
        case .foodChains: return NSLocalizedString("progress_cat_food_chains", comment: "Food Chains & Scales")
        case .cellGenetics: return NSLocalizedString("progress_cat_cell_genetics", comment: "Cell Biology & Genetics")
        case .plantsTrees: return NSLocalizedString("progress_cat_plants_trees", comment: "Trees, Leaves & Plants")
        case .wordRelations: return NSLocalizedString("progress_cat_word_relations", comment: "Synonyms, Antonyms & Confusable Words")
        case .partsOfSpeech: return NSLocalizedString("progress_cat_parts_of_speech", comment: "Parts of Speech & Prepositions")
        case .wordRoots: return NSLocalizedString("progress_cat_word_roots", comment: "Greek & Latin Word Roots")
        case .writingSystems: return NSLocalizedString("progress_cat_writing_systems", comment: "World Writing Systems")
        case .inventions: return NSLocalizedString("progress_cat_inventions", comment: "Inventions & Scientific Discoveries")
        case .worldLandmarks: return NSLocalizedString("progress_cat_world_landmarks", comment: "World Landmarks & Wonders")
        case .worldMythology: return NSLocalizedString("progress_cat_world_mythology", comment: "World Mythology")
        case .booksArt: return NSLocalizedString("progress_cat_books_art", comment: "Books, Authors & Art")
        case .weatherCompass: return NSLocalizedString("progress_cat_weather_compass", comment: "Weather & Compass")
        case .safetySymbols: return NSLocalizedString("progress_cat_safety_symbols", comment: "Safety & Symbols")
        case .csFundamentals: return NSLocalizedString("progress_cat_cs_fundamentals", comment: "Data Units & CS")
        case .worldPeaks: return NSLocalizedString("progress_cat_world_peaks", comment: "World Peaks")
        case .rangesDeserts: return NSLocalizedString("progress_cat_ranges_deserts", comment: "Ranges & Deserts")
        case .musicalInstruments: return NSLocalizedString("progress_cat_musical_instruments", comment: "Musical Instruments")
        case .englishSpelling: return NSLocalizedString("progress_cat_english_spelling", comment: "English Spelling")
        case .spokenLanguage: return NSLocalizedString("progress_cat_spoken_language", comment: "Spoken Languages")
        case .travelCodes: return NSLocalizedString("progress_cat_travel_codes", comment: "Airport & Calling Codes")
        case .colorTheory: return NSLocalizedString("progress_cat_color_theory", comment: "Color Theory & Mixing")
        case .rhythmMeter: return NSLocalizedString("progress_cat_rhythm_meter", comment: "Rhythm & Meter")
        }
    }
}

enum CategoryMasteryTier: Int, Comparable {
    case none = 0
    case bronze = 1
    case silver = 2
    case gold = 3
    case master = 4

    static func < (lhs: CategoryMasteryTier, rhs: CategoryMasteryTier) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    static func tier(earned: Int, total: Int) -> CategoryMasteryTier {
        guard total > 0, earned > 0 else { return .none }
        let ratio = Double(earned) / Double(total)
        if earned >= total || ratio >= 1.0 { return .master }
        if ratio >= 0.75 { return .gold }
        if ratio >= 0.50 { return .silver }
        if ratio >= 0.25 { return .bronze }
        return .none
    }

    var titleKey: String? {
        switch self {
        case .none: return nil
        case .bronze: return "mastery_tier_bronze"
        case .silver: return "mastery_tier_silver"
        case .gold: return "mastery_tier_gold"
        case .master: return "mastery_tier_master"
        }
    }

    var title: String? {
        titleKey.map { NSLocalizedString($0, comment: "") }
    }

    var iconName: String? {
        switch self {
        case .none: return nil
        case .bronze, .silver, .gold: return "rosette"
        case .master: return "crown.fill"
        }
    }

    var color: Color {
        switch self {
        case .none: return .clear
        case .bronze: return .brown
        case .silver: return .gray
        case .gold: return .orange
        case .master: return .yellow
        }
    }
}

enum GameCategory: String, CaseIterable, Identifiable, Hashable {
    case math = "math"
    case memory = "memory"
    case geography = "geography"
    case science = "science"
    case biology = "biology"
    case computing = "computing"
    case musicArts = "music_arts"
    case languagesHistory = "languages_history"
    case everydaySkills = "everyday_skills"

    var id: String { rawValue }

    var titleKey: String {
        "category_\(rawValue)"
    }

    var title: String {
        NSLocalizedString(titleKey, comment: "")
    }

    var systemIcon: String {
        switch self {
        case .math: return "function"
        case .memory: return "brain.head.profile"
        case .geography: return "globe"
        case .science: return "atom"
        case .biology: return "leaf.fill"
        case .computing: return "cpu.fill"
        case .musicArts: return "music.note"
        case .languagesHistory: return "text.book.closed.fill"
        case .everydaySkills: return "signpost.right.fill"
        }
    }

    var color: Color {
        switch self {
        case .math: return .blue
        case .memory: return .purple
        case .geography: return .orange
        case .science: return .green
        case .biology: return .teal
        case .computing: return .indigo
        case .musicArts: return .pink
        case .languagesHistory: return .brown
        case .everydaySkills: return .teal
        }
    }

    var availableGames: [GameType] {
        GameType.availableCases.filter { $0.category == self }
    }

    static let minimumStreakDays: Int = 30

    static var maxCategoryGameCount: Int {
        max(1, allCases.map { $0.availableGames.count }.max() ?? 1)
    }

    static var totalStreakDays: Int {
        max(minimumStreakDays, maxCategoryGameCount)
    }

    static func requiredDayForMedium(gameIndexInCategory idx: Int, categoryCount count: Int, maxDays: Int) -> Int {
        let safeCount = max(1, count)
        let safeMax = max(1, maxDays)
        let ordinal = min(max(1, idx + 1), safeCount)
        return (ordinal * safeMax + safeCount - 1) / safeCount
    }

    static func unlockedMediumCount(forDay day: Int, categoryCount count: Int, maxDays: Int) -> Int {
        guard count > 0, maxDays > 0, day > 0 else { return 0 }
        return min(count, (day * count) / maxDays)
    }

    func requiredDayForMedium(gameIndexInCategory idx: Int, maxDays: Int = GameCategory.totalStreakDays) -> Int {
        Self.requiredDayForMedium(gameIndexInCategory: idx, categoryCount: availableGames.count, maxDays: maxDays)
    }

    func requiredDayForMedium(gameType: GameType, maxDays: Int = GameCategory.totalStreakDays) -> Int {
        let games = availableGames
        let idx = games.firstIndex(of: gameType) ?? 0
        return Self.requiredDayForMedium(gameIndexInCategory: idx, categoryCount: games.count, maxDays: maxDays)
    }

    func unlockedMediumCount(forDay day: Int, maxDays: Int = GameCategory.totalStreakDays) -> Int {
        Self.unlockedMediumCount(forDay: day, categoryCount: availableGames.count, maxDays: maxDays)
    }

    func mediumSchedule(maxDays: Int = GameCategory.totalStreakDays) -> [(game: GameType, requiredDay: Int)] {
        let games = availableGames
        let count = games.count
        return games.enumerated().map { idx, game in
            (game: game, requiredDay: Self.requiredDayForMedium(gameIndexInCategory: idx, categoryCount: count, maxDays: maxDays))
        }
    }

    func nextMediumUnlock(afterDay day: Int, maxDays: Int = GameCategory.totalStreakDays) -> (game: GameType, day: Int)? {
        guard let item = mediumSchedule(maxDays: maxDays).first(where: { $0.requiredDay > day }) else {
            return nil
        }
        return (game: item.game, day: item.requiredDay)
    }

    static func allMediumUnlocks(onDay day: Int, maxDays: Int = GameCategory.totalStreakDays) -> [GameType] {
        guard day > 0 else { return [] }
        return allCases.flatMap { category in
            category.mediumSchedule(maxDays: maxDays)
                .filter { $0.requiredDay == day }
                .map(\.game)
        }
    }

    static func totalUnlockedMediumCount(forDay day: Int, maxDays: Int = GameCategory.totalStreakDays) -> Int {
        allCases.reduce(0) { sum, category in
            sum + category.unlockedMediumCount(forDay: day, maxDays: maxDays)
        }
    }

    static func nextUpcomingMediumUnlock(afterDay day: Int, maxDays: Int = GameCategory.totalStreakDays) -> (day: Int, games: [GameType])? {
        let upcoming = allCases.flatMap { category in
            category.mediumSchedule(maxDays: maxDays).filter { $0.requiredDay > day }
        }
        guard let nextDay = upcoming.map(\.requiredDay).min() else {
            return nil
        }
        let games = upcoming.filter { $0.requiredDay == nextDay }.map(\.game)
        return (day: nextDay, games: games)
    }
}

enum GameType: Int, CaseIterable, Identifiable {
    case addition = 1
    case multiplication = 2
    case subtraction = 3
    case division = 4
    case order = 5
    case sequences = 6
    case equations = 7
    case memoryAdd = 8
    case memoryAddSub = 9
    case memoryAddSubMult = 10
    case memoryShapes = 11
    case memoryColors = 12
    case chemSymbols = 13
    case chemNames = 14
    case flags = 15
    case capitals = 16
    case romanNumerals = 17
    case powersRoots = 18
    case fractions = 19
    case unitConversions = 20
    case chemCompounds = 21
    case binaryNumbers = 22
    case worldCurrencies = 23
    case greekAlphabet = 24
    case physicsFormulas = 25
    case primesDivisibility = 26
    case memorySequence = 27
    case geometry = 28
    case astronomy = 29
    case analogClock = 30
    case musicNotation = 31
    case trafficSigns = 32
    case countrySilhouettes = 33
    case countryBorders = 34
    case primeSieve = 35
    case elementFamilies = 36
    case reverseFlags = 37
    case trueFalseBlitz = 38
    case colorMatching = 39
    case sortNumbers = 40
    case scienceSequences = 41
    case historicalTimelines = 42
    case earTraining = 43
    case audioMorse = 44
    case spokenMath = 45
    case irregularVerbs = 46
    case worldRivers = 47
    case riverShapes = 48
    case seasCountries = 49
    case animalKingdom = 50
    case humanAnatomy = 51
    case foodChains = 52
    case cellGenetics = 53
    case plantsTrees = 54
    case wordRelations = 55
    case partsOfSpeech = 56
    case wordRoots = 57
    case writingSystems = 58
    case inventions = 59
    case worldLandmarks = 60
    case worldMythology = 61
    case booksArt = 62
    case balanceScales = 63
    case moneyDiscounts = 64
    case weatherCompass = 65
    case logicGates = 66
    case calendarTimeZones = 67
    case safetySymbols = 68
    case csFundamentals = 69
    case worldPeaks = 70
    case rangesDeserts = 71
    case patternMatrix = 72
    case coordinateGrid = 73
    case musicalInstruments = 74
    case englishSpelling = 75
    case fractionArithmetic = 76
    case trafficPriority = 77
    case spokenLanguage = 78
    case travelCodes = 79
    case colorTheory = 80
    case rhythmMeter = 81

    var id: Int { rawValue }

    var requiresIOS16: Bool {
        self == .astronomy
    }

    var suppressesBackgroundMusic: Bool {
        switch self {
        case .earTraining, .audioMorse, .spokenMath, .spokenLanguage, .rhythmMeter:
            return true
        default:
            return false
        }
    }

    var isAvailableOnCurrentOS: Bool {
        if requiresIOS16 {
            if #available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *) {
                return true
            }
            return false
        }
        return true
    }

    static let watchOSMathGames: [GameType] = [.addition, .subtraction, .multiplication, .division]
    static let watchOSFlagGames: [GameType] = [.flags]
    static let watchOSMemoryGames: [GameType] = [.memoryAdd, .memoryAddSub, .memoryAddSubMult]
    static var watchOSCases: [GameType] {
        watchOSMathGames + watchOSFlagGames + watchOSMemoryGames
    }

    static var availableCases: [GameType] {
        allCases.filter { $0.isAvailableOnCurrentOS }
    }

    /// 1-based contiguous ordinal among games available on the current OS version.
    var availableOrdinal: Int {
        (GameType.availableCases.firstIndex(of: self) ?? (rawValue - 1)) + 1
    }

    var title: String {
        switch self {
        case .addition: return NSLocalizedString("game_addition", comment: "Addition")
        case .multiplication: return NSLocalizedString("game_multiplication", comment: "Multiplication")
        case .subtraction: return NSLocalizedString("game_subtraction", comment: "Subtraction")
        case .division: return NSLocalizedString("game_division", comment: "Division")
        case .order: return NSLocalizedString("game_order", comment: "Order")
        case .sequences: return NSLocalizedString("game_sequences", comment: "Sequences")
        case .equations: return NSLocalizedString("game_equations", comment: "Equations")
        case .memoryAdd: return NSLocalizedString("game_memory_add", comment: "Memory Add")
        case .memoryAddSub: return NSLocalizedString("game_memory_add_sub", comment: "Memory Add/Sub")
        case .memoryAddSubMult: return NSLocalizedString("game_memory_add_sub_mult", comment: "Memory Math Ops")
        case .memoryShapes: return NSLocalizedString("game_memory_shapes", comment: "Memory Shapes")
        case .memoryColors: return NSLocalizedString("game_memory_colors", comment: "Memory Colors")
        case .chemSymbols: return NSLocalizedString("game_chem_symbols", comment: "Chemical Symbols")
        case .chemNames: return NSLocalizedString("game_chem_names", comment: "Chemical Names")
        case .flags: return NSLocalizedString("game_flags", comment: "Country Flags")
        case .capitals: return NSLocalizedString("game_capitals", comment: "Countries - Cities")
        case .romanNumerals: return NSLocalizedString("game_roman_numerals", comment: "Roman Numerals")
        case .powersRoots: return NSLocalizedString("game_powers_roots", comment: "Powers & Roots")
        case .fractions: return NSLocalizedString("game_fractions", comment: "Fractions & Percentages")
        case .unitConversions: return NSLocalizedString("game_unit_conversions", comment: "Unit Conversions")
        case .chemCompounds: return NSLocalizedString("game_chem_compounds", comment: "Chemical Compounds")
        case .binaryNumbers: return NSLocalizedString("game_binary_numbers", comment: "Binary & Hex")
        case .worldCurrencies: return NSLocalizedString("game_world_currencies", comment: "World Currencies")
        case .greekAlphabet: return NSLocalizedString("game_greek_alphabet", comment: "Greek & Symbols")
        case .physicsFormulas: return NSLocalizedString("game_physics_formulas", comment: "Physics")
        case .primesDivisibility: return NSLocalizedString("game_primes_divisibility", comment: "Primes & Divisibility")
        case .memorySequence: return NSLocalizedString("game_memory_sequence", comment: "Memory Sequence")
        case .geometry: return NSLocalizedString("game_geometry", comment: "Geometry")
        case .astronomy: return NSLocalizedString("game_astronomy", comment: "Astronomy")
        case .analogClock: return NSLocalizedString("game_analog_clock", comment: "Analog Clock")
        case .musicNotation: return NSLocalizedString("game_music_notation", comment: "Music Notation")
        case .trafficSigns: return NSLocalizedString("game_traffic_signs", comment: "Traffic Signs")
        case .countrySilhouettes: return NSLocalizedString("game_country_silhouettes", comment: "Country Silhouettes")
        case .countryBorders: return NSLocalizedString("game_country_borders", comment: "Country Borders")
        case .primeSieve: return NSLocalizedString("game_prime_sieve", comment: "Prime & Factor Sieve")
        case .elementFamilies: return NSLocalizedString("game_element_families", comment: "Element Families")
        case .reverseFlags: return NSLocalizedString("game_reverse_flags", comment: "Reverse Flags")
        case .trueFalseBlitz: return NSLocalizedString("game_true_false_blitz", comment: "True / False Blitz")
        case .colorMatching: return NSLocalizedString("game_color_matching", comment: "Color Matching")
        case .sortNumbers: return NSLocalizedString("game_sort_numbers", comment: "Sort Values")
        case .scienceSequences: return NSLocalizedString("game_science_sequences", comment: "Science Sequences")
        case .historicalTimelines: return NSLocalizedString("game_historical_timelines", comment: "Historical Timelines")
        case .earTraining: return NSLocalizedString("game_ear_training", comment: "Ear Training")
        case .audioMorse: return NSLocalizedString("game_audio_morse", comment: "Audio Morse Code")
        case .spokenMath: return NSLocalizedString("game_spoken_math", comment: "Spoken Mental Math")
        case .irregularVerbs: return NSLocalizedString("game_irregular_verbs", comment: "Irregular Verbs")
        case .worldRivers: return NSLocalizedString("game_world_rivers", comment: "World Rivers")
        case .riverShapes: return NSLocalizedString("game_river_shapes", comment: "River Shapes")
        case .seasCountries: return NSLocalizedString("game_seas_countries", comment: "Seas & Oceans")
        case .animalKingdom: return NSLocalizedString("game_animal_kingdom", comment: "Animal Kingdoms")
        case .humanAnatomy: return NSLocalizedString("game_human_anatomy", comment: "Human Anatomy")
        case .foodChains: return NSLocalizedString("game_food_chains", comment: "Food Chains & Scales")
        case .cellGenetics: return NSLocalizedString("game_cell_genetics", comment: "Cell Biology & Genetics")
        case .plantsTrees: return NSLocalizedString("game_plants_trees", comment: "Trees, Leaves & Plants")
        case .wordRelations: return NSLocalizedString("game_word_relations", comment: "Synonyms, Antonyms & Confusable Words")
        case .partsOfSpeech: return NSLocalizedString("game_parts_of_speech", comment: "Parts of Speech & Prepositions")
        case .wordRoots: return NSLocalizedString("game_word_roots", comment: "Greek & Latin Word Roots")
        case .writingSystems: return NSLocalizedString("game_writing_systems", comment: "World Writing Systems")
        case .inventions: return NSLocalizedString("game_inventions", comment: "Inventions & Scientific Discoveries")
        case .worldLandmarks: return NSLocalizedString("game_world_landmarks", comment: "World Landmarks & Wonders")
        case .worldMythology: return NSLocalizedString("game_world_mythology", comment: "World Mythology")
        case .booksArt: return NSLocalizedString("game_books_art", comment: "Books, Authors & Art")
        case .balanceScales: return NSLocalizedString("game_balance_scales", comment: "Balance Scale Logic")
        case .moneyDiscounts: return NSLocalizedString("game_money_discounts", comment: "Money & Discounts")
        case .weatherCompass: return NSLocalizedString("game_weather_compass", comment: "Weather & Compass")
        case .logicGates: return NSLocalizedString("game_logic_gates", comment: "Logic Gates & Boolean Algebra")
        case .calendarTimeZones: return NSLocalizedString("game_calendar_time_zones", comment: "Calendar & Time Zones")
        case .safetySymbols: return NSLocalizedString("game_safety_symbols", comment: "Safety & Everyday Symbols")
        case .csFundamentals: return NSLocalizedString("game_cs_fundamentals", comment: "Data Units & CS Fundamentals")
        case .worldPeaks: return NSLocalizedString("game_world_peaks", comment: "World Peaks & Summits")
        case .rangesDeserts: return NSLocalizedString("game_ranges_deserts", comment: "Mountain Ranges & Deserts")
        case .patternMatrix: return NSLocalizedString("game_pattern_matrix", comment: "Pattern & Matrix Reasoning")
        case .coordinateGrid: return NSLocalizedString("game_coordinate_grid", comment: "Coordinate Grids")
        case .musicalInstruments: return NSLocalizedString("game_musical_instruments", comment: "Musical Instruments & Families")
        case .englishSpelling: return NSLocalizedString("game_english_spelling", comment: "English Spelling Gaps")
        case .fractionArithmetic: return NSLocalizedString("game_fraction_arithmetic", comment: "Visual & Arithmetic Fractions")
        case .trafficPriority: return NSLocalizedString("game_traffic_priority", comment: "Intersection Right-of-Way")
        case .spokenLanguage: return NSLocalizedString("game_spoken_language", comment: "Guess the Spoken Language")
        case .travelCodes: return NSLocalizedString("game_travel_codes", comment: "IATA & Calling Codes")
        case .colorTheory: return NSLocalizedString("game_color_theory", comment: "Color Theory & Mixing")
        case .rhythmMeter: return NSLocalizedString("game_rhythm_meter", comment: "Rhythm & Meter")
        }
    }

    var systemIcon: String {
        switch self {
        case .addition: return "plus.circle.fill"
        case .multiplication: return "multiply.circle.fill"
        case .subtraction: return "minus.circle.fill"
        case .division: return "divide.circle.fill"
        case .order: return "list.number"
        case .sequences: return "chart.line.uptrend.xyaxis"
        case .equations: return "function"
        case .memoryAdd: return "brain.head.profile"
        case .memoryAddSub: return "brain"
        case .memoryAddSubMult: return "sparkles"
        case .memoryShapes: return "square.on.circle"
        case .memoryColors: return "paintpalette.fill"
        case .chemSymbols: return "atom"
        case .chemNames: return "flask.fill"
        case .flags: return "flag.fill"
        case .capitals: return "building.2.fill"
        case .romanNumerals: return "building.columns.fill"
        case .powersRoots: return "x.squareroot"
        case .fractions: return "percent"
        case .unitConversions: return "ruler.fill"
        case .chemCompounds: return "testtube.2"
        case .binaryNumbers: return "cpu.fill"
        case .worldCurrencies: return "banknote.fill"
        case .greekAlphabet: return "sum"
        case .physicsFormulas: return "bolt.fill"
        case .primesDivisibility: return "number.square.fill"
        case .memorySequence: return "arrow.uturn.backward.circle.fill"
        case .geometry: return "triangle.fill"
        case .astronomy: return "moon.stars.fill"
        case .analogClock: return "clock.fill"
        case .musicNotation: return "music.note"
        case .trafficSigns: return "signpost.right.fill"
        case .countrySilhouettes: return "map.fill"
        case .countryBorders: return "globe"
        case .primeSieve: return "circle.grid.3x3.fill"
        case .elementFamilies: return "circle.hexagongrid.fill"
        case .reverseFlags: return "flag.2.crossed.fill"
        case .trueFalseBlitz: return "checkmark.seal.fill"
        case .colorMatching: return "eyedropper.halffull"
        case .sortNumbers: return "arrow.up.arrow.down.circle.fill"
        case .scienceSequences: return "sun.max.fill"
        case .historicalTimelines: return "scroll.fill"
        case .earTraining: return "ear.fill"
        case .audioMorse: return "dot.radiowaves.left.and.right"
        case .spokenMath: return "waveform.circle.fill"
        case .irregularVerbs: return "text.book.closed.fill"
        case .worldRivers: return "drop.fill"
        case .riverShapes: return "point.topleft.down.curvedto.point.bottomright.up"
        case .seasCountries: return "globe.europe.africa.fill"
        case .animalKingdom: return "pawprint.fill"
        case .humanAnatomy: return "heart.fill"
        case .foodChains: return "leaf.arrow.triangle.circlepath"
        case .cellGenetics: return "allergens"
        case .plantsTrees: return "leaf.fill"
        case .wordRelations: return "character.book.closed.fill"
        case .partsOfSpeech: return "text.badge.checkmark"
        case .wordRoots: return "books.vertical.fill"
        case .writingSystems: return "character.bubble.fill"
        case .inventions: return "lightbulb.fill"
        case .worldLandmarks: return "mappin.and.ellipse"
        case .worldMythology: return "flame.fill"
        case .booksArt: return "theatermasks.fill"
        case .balanceScales: return "scalemass.fill"
        case .moneyDiscounts: return "cart.fill"
        case .weatherCompass: return "safari.fill"
        case .logicGates: return "arrow.triangle.branch"
        case .calendarTimeZones: return "calendar.badge.clock"
        case .safetySymbols: return "exclamationmark.triangle.fill"
        case .csFundamentals: return "server.rack"
        case .worldPeaks:
            if #available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *) {
                return "mountain.2.fill"
            }
            return "globe.americas.fill"
        case .rangesDeserts: return "sun.dust.fill"
        case .patternMatrix: return "square.grid.3x3.fill"
        case .coordinateGrid: return "chart.xyaxis.line"
        case .musicalInstruments: return "guitars.fill"
        case .englishSpelling: return "textformat.abc"
        case .fractionArithmetic: return "chart.pie.fill"
        case .trafficPriority: return "car.2.fill"
        case .spokenLanguage: return "quote.bubble.fill"
        case .travelCodes: return "airplane"
        case .colorTheory: return "paintbrush.pointed.fill"
        case .rhythmMeter: return "metronome.fill"
        }
    }

    var category: GameCategory {
        switch self {
        case .addition, .subtraction, .multiplication, .division, .order, .sequences, .equations, .romanNumerals, .powersRoots, .fractions, .primesDivisibility, .geometry, .primeSieve, .sortNumbers, .coordinateGrid, .fractionArithmetic:
            return .math
        case .memoryAdd, .memoryAddSub, .memoryAddSubMult, .memoryShapes, .memoryColors, .memorySequence, .spokenMath, .trueFalseBlitz, .patternMatrix:
            return .memory
        case .flags, .reverseFlags, .capitals, .worldCurrencies, .countrySilhouettes, .countryBorders, .worldRivers, .riverShapes, .seasCountries, .worldLandmarks, .worldPeaks, .rangesDeserts, .travelCodes:
            return .geography
        case .chemSymbols, .chemNames, .chemCompounds, .elementFamilies, .unitConversions, .physicsFormulas, .astronomy, .scienceSequences:
            return .science
        case .animalKingdom, .humanAnatomy, .foodChains, .cellGenetics, .plantsTrees:
            return .biology
        case .binaryNumbers, .greekAlphabet, .audioMorse, .balanceScales, .logicGates, .csFundamentals:
            return .computing
        case .musicNotation, .earTraining, .colorMatching, .booksArt, .musicalInstruments, .colorTheory, .rhythmMeter:
            return .musicArts
        case .irregularVerbs, .historicalTimelines, .wordRelations, .partsOfSpeech, .wordRoots, .writingSystems, .inventions, .worldMythology, .englishSpelling, .spokenLanguage:
            return .languagesHistory
        case .analogClock, .trafficSigns, .moneyDiscounts, .weatherCompass, .calendarTimeZones, .safetySymbols, .trafficPriority:
            return .everydaySkills
        }
    }

    var categoryColor: Color {
        category.color
    }

    var usesTrafficSigns: Bool {
        self == .trafficSigns
    }

    var usesDrivingHandedness: Bool {
        self == .trafficPriority
    }

    var progressCategory: ProgressCategory? {
        switch self {
        case .addition: return .addition
        case .subtraction: return .subtraction
        case .multiplication: return .multiplication
        case .division: return .division
        case .flags: return .flags
        case .capitals: return .capitals
        case .chemSymbols, .chemNames: return .elements
        case .romanNumerals: return .romanNumerals
        case .powersRoots: return .powersRoots
        case .fractions: return .fractions
        case .unitConversions: return .unitConversions
        case .chemCompounds: return .compounds
        case .binaryNumbers: return .binaryNumbers
        case .worldCurrencies: return .worldCurrencies
        case .greekAlphabet: return .greekAlphabet
        case .physicsFormulas: return .physicsFormulas
        case .primesDivisibility: return .primesDivisibility
        case .geometry: return .geometry
        case .astronomy: return .astronomy
        case .analogClock: return .analogClock
        case .musicNotation: return .musicNotation
        case .trafficSigns: return .trafficSigns
        case .countrySilhouettes: return .countrySilhouettes
        case .countryBorders: return .countryBorders
        case .primeSieve: return .primeSieve
        case .elementFamilies: return .elementFamilies
        case .reverseFlags: return .flags
        case .colorMatching: return .colorMatching
        case .sortNumbers: return .sortNumbers
        case .scienceSequences: return .scienceSequences
        case .historicalTimelines: return .historicalTimelines
        case .earTraining: return .earTraining
        case .audioMorse: return .audioMorse
        case .irregularVerbs: return .irregularVerbs
        case .worldRivers: return .worldRivers
        case .riverShapes: return .riverShapes
        case .seasCountries: return .seasCountries
        case .animalKingdom: return .animalKingdom
        case .humanAnatomy: return .humanAnatomy
        case .foodChains: return .foodChains
        case .cellGenetics: return .cellGenetics
        case .plantsTrees: return .plantsTrees
        case .wordRelations: return .wordRelations
        case .partsOfSpeech: return .partsOfSpeech
        case .wordRoots: return .wordRoots
        case .writingSystems: return .writingSystems
        case .inventions: return .inventions
        case .worldLandmarks: return .worldLandmarks
        case .worldMythology: return .worldMythology
        case .booksArt: return .booksArt
        case .weatherCompass: return .weatherCompass
        case .safetySymbols: return .safetySymbols
        case .csFundamentals: return .csFundamentals
        case .worldPeaks: return .worldPeaks
        case .rangesDeserts: return .rangesDeserts
        case .musicalInstruments: return .musicalInstruments
        case .englishSpelling: return .englishSpelling
        case .spokenLanguage: return .spokenLanguage
        case .travelCodes: return .travelCodes
        case .colorTheory: return .colorTheory
        case .rhythmMeter: return .rhythmMeter
        default: return nil
        }
    }
}

enum GameLevel: Int, CaseIterable, Identifiable, Comparable {
    case beginner = 0
    case easy = 1
    case medium = 2
    case hard = 3
    case ultimate = 4
    case godlike = 5

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .beginner: return NSLocalizedString("level_beginner", comment: "Beginner")
        case .easy: return NSLocalizedString("level_easy", comment: "Easy")
        case .medium: return NSLocalizedString("level_medium", comment: "Medium")
        case .hard: return NSLocalizedString("level_hard", comment: "Hard")
        case .ultimate: return NSLocalizedString("level_ultimate", comment: "Ultimate")
        case .godlike: return NSLocalizedString("level_godlike", comment: "Godlike")
        }
    }

    var badgeColor: Color {
        switch self {
        case .beginner: return .green
        case .easy: return .blue
        case .medium: return .orange
        case .hard: return .purple
        case .ultimate: return .red
        case .godlike: return .black
        }
    }

    static func < (lhs: GameLevel, rhs: GameLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    static let watchOSLevels: [GameLevel] = [.beginner, .easy, .medium]
}

enum GameStatus {
    case unplayed
    case standard
    case perfect
    case locked

    var title: String {
        switch self {
        case .locked: return NSLocalizedString("status_locked", comment: "Locked")
        case .unplayed: return NSLocalizedString("status_unplayed", comment: "Unplayed")
        case .standard: return NSLocalizedString("status_played", comment: "Played")
        case .perfect: return NSLocalizedString("status_perfect", comment: "Perfect")
        }
    }
}

enum LockReason {
    case notEnoughStars
    case requiresStreakDay
    case starLimitCapped
    case godlikeLocked
    case requiresSubscription
    case requiresPurchase
}

struct GameItem: Identifiable {
    let id: String // e.g. "1_0" (gameType_gameLevel)
    let gameType: GameType
    let level: GameLevel
    let requiredGoldStars: Int
    let requiredSilverStars: Int
    var requiredStreakDay: Int = 0
    var categoryGoldStars: Int = 0
    var currentStreakDay: Int = 0
    var status: GameStatus = .unplayed
    var lockReason: LockReason? = nil
    var topScore: Double = 0.0
    var topTime: Int = 0
    var topStars: Int = 0

    // Computed property aliases for ContentView & GameListViewModel compatibility
    var gameStatus: GameStatus {
        get { status }
        set { status = newValue }
    }

    var isUnlocked: Bool {
        status != .locked
    }

    var isPurchaseGated: Bool {
        !isUnlocked &&
        (level >= .medium || level == .godlike) &&
        (lockReason == .requiresPurchase || lockReason == .requiresSubscription || lockReason == .godlikeLocked || lockReason == .requiresStreakDay)
    }

    var highScore: Int {
        get { Int(topScore) }
        set { topScore = Double(newValue) }
    }

    var perfectTime: Int {
        get { topTime }
        set { topTime = newValue }
    }

    var levelStars: Int {
        get { topStars }
        set { topStars = newValue }
    }
}

struct GameGroup: Identifiable {
    let gameType: GameType
    let levels: [GameItem] // Ordered from .beginner to .godlike

    var id: GameType { gameType }

    /// Highest difficulty unlocked via stars (excluding IAP-gated Godlike).
    var highestStarUnlockedLevel: GameLevel {
        levels
            .filter { $0.level != .godlike && $0.isUnlocked }
            .map { $0.level }
            .max() ?? .beginner
    }

    /// Whether the Store-gated Godlike difficulty is unlocked.
    var isGodlikeUnlocked: Bool {
        levels.first(where: { $0.level == .godlike })?.isUnlocked ?? false
    }

    /// Highest difficulty where a gold star (5 stars / `.perfect`) has been earned.
    var highestGoldStarLevel: GameLevel? {
        levels
            .filter { $0.gameStatus == .perfect }
            .map { $0.level }
            .max()
    }

    /// Highest unlocked difficulty overall.
    var highestUnlockedLevel: GameLevel {
        levels
            .filter { $0.isUnlocked }
            .map { $0.level }
            .max() ?? .beginner
    }
}

struct GameCategorySection: Identifiable {
    let category: GameCategory
    let groups: [GameGroup]

    var id: GameCategory { category }

    var earnedGoldStars: Int {
        groups.reduce(0) { sum, group in
            sum + group.levels.filter { $0.gameStatus == .perfect }.count
        }
    }

    var totalPossibleGoldStars: Int {
        groups.reduce(0) { $0 + $1.levels.count }
    }

    var masteryTier: CategoryMasteryTier {
        CategoryMasteryTier.tier(earned: earnedGoldStars, total: totalPossibleGoldStars)
    }

    var masteryFraction: Double {
        totalPossibleGoldStars > 0 ? Double(earnedGoldStars) / Double(totalPossibleGoldStars) : 0
    }
}

struct GameListCategorySection: Identifiable {
    let category: GameCategory
    let games: [GameItem]
    let earnedGoldStars: Int
    let totalPossibleGoldStars: Int

    var id: GameCategory { category }

    var masteryTier: CategoryMasteryTier {
        CategoryMasteryTier.tier(earned: earnedGoldStars, total: totalPossibleGoldStars)
    }

    var masteryFraction: Double {
        totalPossibleGoldStars > 0 ? Double(earnedGoldStars) / Double(totalPossibleGoldStars) : 0
    }
}

extension Text {
    /// Formats `lock_category_stars_req_msg` replacing the `🟡` placeholder with the app's inline gold star SF Symbol.
    static func categoryGoldStarRequirement(requiredStars: Int, categoryTitle: String) -> Text {
        let formatStr = NSLocalizedString("lock_category_stars_req_msg", comment: "Requires %d stars in %@")
        let formatted = String(format: formatStr, requiredStars, categoryTitle)
        let parts = formatted.components(separatedBy: "🟡")
        guard parts.count > 1 else {
            return Text(formatted)
        }
        let goldStar = Text(Image(systemName: "star.circle.fill")).foregroundColor(.yellow)
        return parts.enumerated().reduce(Text("")) { result, entry in
            if entry.offset == 0 {
                return Text(entry.element)
            }
            return result + goldStar + Text(entry.element)
        }
    }
}
