import Foundation

// MARK: - Track B Phase 1 (Multi-Select Games: B2 Country Borders, Prime & Factor Sieve, Element Families)

struct CountryBorderItem {
    let key: String
    let country: String
    let neighbors: [String]
    let region: String
    let level: GameLevel
}

struct PrimeSieveItem {
    let key: String
    let expression: String
    let titles: [String: String]
    let correctOptions: [String]
    let distractorOptions: [String]
    let summaryAnswer: String
    let level: GameLevel
}

struct ElementFamilyItem {
    let key: String
    let expression: String
    let titles: [String: String]
    let matchingSymbols: Set<String>
    let decoySymbols: [String]
    let useSymbolsOnly: Bool
    let level: GameLevel
}

extension QuestionGenerator {

    fileprivate func ltr(_ s: String) -> String {
        "\u{2066}\(s)\u{2069}"
    }

    // MARK: - 34. Country Borders (Multi-Select)

    var allCountryBorderItems: [CountryBorderItem] {
        Self.countryBorderStorage
    }

    private static let regionPools: [String: [String]] = [
        "europe": [
            "Poland", "Germany", "France", "Spain", "Portugal", "Italy", "Switzerland", "Austria",
            "Czech Republic", "Slovakia", "Hungary", "Netherlands", "Belgium", "Luxembourg", "Denmark",
            "Sweden", "Norway", "Finland", "Ireland", "United Kingdom", "Ukraine", "Belarus",
            "Lithuania", "Latvia", "Estonia", "Romania", "Bulgaria", "Greece", "Croatia", "Slovenia",
            "Serbia", "Bosnia and Herzegovina", "Montenegro", "Albania", "Macedonia", "Moldova",
            "Andorra", "Monaco", "San Marino", "Vatican City", "Liechtenstein", "Iceland", "Russia"
        ],
        "americas": [
            "United States", "Canada", "Mexico", "Brazil", "Argentina", "Chile", "Peru", "Colombia",
            "Venezuela", "Bolivia", "Paraguay", "Uruguay", "Ecuador", "Guyana", "Suriname",
            "Guatemala", "Belize", "Honduras", "El Salvador", "Nicaragua", "Costa Rica", "Panama",
            "Haiti", "Dominican Republic", "Cuba", "Jamaica"
        ],
        "asia": [
            "People's Republic of China", "India", "Russia", "Pakistan", "Afghanistan", "Iran",
            "Turkey", "Iraq", "Syria", "Jordan", "Saudi Arabia", "Yemen", "Oman", "United Arab Emirates",
            "Qatar", "Kuwait", "Israel", "Lebanon", "Kazakhstan", "Uzbekistan", "Kyrgyzstan",
            "Tajikistan", "Turkmenistan", "Mongolia", "Nepal", "Bhutan", "Bangladesh", "Myanmar",
            "Thailand", "Laos", "Vietnam", "Cambodia", "Malaysia", "Indonesia", "Brunei",
            "North Korea", "South Korea", "Georgia", "Armenia", "Azerbaijan", "East Timor", "Papua New Guinea"
        ],
        "africa": [
            "Egypt", "Libya", "Tunisia", "Algeria", "Morocco", "Western Sahara", "Mauritania", "Mali",
            "Niger", "Chad", "Sudan", "Ethiopia", "Eritrea", "Djibouti", "Somalia", "Kenya",
            "Uganda", "Tanzania", "Rwanda", "Burundi", "Democratic Republic of the Congo",
            "Republic of the Congo", "Central African Republic", "Cameroon", "Nigeria", "Benin",
            "Togo", "Ghana", "Burkina Faso", "Cote d'Ivoire", "Liberia", "Sierra Leone", "Guinea",
            "Guinea-Bissau", "Senegal", "Gambia", "Gabon", "Equatorial Guinea", "Angola", "Zambia",
            "Malawi", "Mozambique", "Zimbabwe", "Botswana", "Namibia", "South Africa", "Lesotho", "Swaziland"
        ]
    ]

    private static let countryBorderStorage: [CountryBorderItem] = [
        // MARK: Beginner (16): Iconic countries & famous neighbors
        CountryBorderItem(key: "border_Poland", country: "Poland", neighbors: ["Germany", "Czech Republic", "Slovakia", "Ukraine", "Belarus", "Lithuania", "Russia"], region: "europe", level: .beginner),
        CountryBorderItem(key: "border_Germany", country: "Germany", neighbors: ["Denmark", "Poland", "Czech Republic", "Austria", "Switzerland", "France", "Luxembourg", "Belgium", "Netherlands"], region: "europe", level: .beginner),
        CountryBorderItem(key: "border_France", country: "France", neighbors: ["Belgium", "Luxembourg", "Germany", "Switzerland", "Italy", "Monaco", "Spain", "Andorra"], region: "europe", level: .beginner),
        CountryBorderItem(key: "border_Spain", country: "Spain", neighbors: ["Portugal", "France", "Andorra", "Morocco"], region: "europe", level: .beginner),
        CountryBorderItem(key: "border_Italy", country: "Italy", neighbors: ["France", "Switzerland", "Austria", "Slovenia", "San Marino", "Vatican City"], region: "europe", level: .beginner),
        CountryBorderItem(key: "border_United States", country: "United States", neighbors: ["Canada", "Mexico"], region: "americas", level: .beginner),
        CountryBorderItem(key: "border_Canada", country: "Canada", neighbors: ["United States"], region: "americas", level: .beginner),
        CountryBorderItem(key: "border_Mexico", country: "Mexico", neighbors: ["United States", "Guatemala", "Belize"], region: "americas", level: .beginner),
        CountryBorderItem(key: "border_Portugal", country: "Portugal", neighbors: ["Spain"], region: "europe", level: .beginner),
        CountryBorderItem(key: "border_United Kingdom", country: "United Kingdom", neighbors: ["Ireland"], region: "europe", level: .beginner),
        CountryBorderItem(key: "border_Ireland", country: "Ireland", neighbors: ["United Kingdom"], region: "europe", level: .beginner),
        CountryBorderItem(key: "border_Switzerland", country: "Switzerland", neighbors: ["Germany", "Austria", "Liechtenstein", "Italy", "France"], region: "europe", level: .beginner),
        CountryBorderItem(key: "border_Czech Republic", country: "Czech Republic", neighbors: ["Germany", "Poland", "Slovakia", "Austria"], region: "europe", level: .beginner),
        CountryBorderItem(key: "border_Brazil", country: "Brazil", neighbors: ["Uruguay", "Argentina", "Paraguay", "Bolivia", "Peru", "Colombia", "Venezuela", "Guyana", "Suriname"], region: "americas", level: .beginner),
        CountryBorderItem(key: "border_India", country: "India", neighbors: ["Pakistan", "People's Republic of China", "Nepal", "Bhutan", "Bangladesh", "Myanmar"], region: "asia", level: .beginner),
        CountryBorderItem(key: "border_Russia", country: "Russia", neighbors: ["Norway", "Finland", "Estonia", "Latvia", "Lithuania", "Poland", "Belarus", "Ukraine", "Georgia", "Azerbaijan", "Kazakhstan", "People's Republic of China", "Mongolia", "North Korea"], region: "asia", level: .beginner),

        // MARK: Easy (16): Well-known Europe, East Asia & South America
        CountryBorderItem(key: "border_Austria", country: "Austria", neighbors: ["Germany", "Czech Republic", "Slovakia", "Hungary", "Slovenia", "Italy", "Switzerland", "Liechtenstein"], region: "europe", level: .easy),
        CountryBorderItem(key: "border_Netherlands", country: "Netherlands", neighbors: ["Germany", "Belgium"], region: "europe", level: .easy),
        CountryBorderItem(key: "border_Belgium", country: "Belgium", neighbors: ["Netherlands", "Germany", "Luxembourg", "France"], region: "europe", level: .easy),
        CountryBorderItem(key: "border_Sweden", country: "Sweden", neighbors: ["Norway", "Finland"], region: "europe", level: .easy),
        CountryBorderItem(key: "border_Norway", country: "Norway", neighbors: ["Sweden", "Finland", "Russia"], region: "europe", level: .easy),
        CountryBorderItem(key: "border_Finland", country: "Finland", neighbors: ["Norway", "Sweden", "Russia"], region: "europe", level: .easy),
        CountryBorderItem(key: "border_Denmark", country: "Denmark", neighbors: ["Germany"], region: "europe", level: .easy),
        CountryBorderItem(key: "border_Ukraine", country: "Ukraine", neighbors: ["Poland", "Slovakia", "Hungary", "Romania", "Moldova", "Belarus", "Russia"], region: "europe", level: .easy),
        CountryBorderItem(key: "border_Greece", country: "Greece", neighbors: ["Albania", "Macedonia", "Bulgaria", "Turkey"], region: "europe", level: .easy),
        CountryBorderItem(key: "border_Turkey", country: "Turkey", neighbors: ["Greece", "Bulgaria", "Georgia", "Armenia", "Azerbaijan", "Iran", "Iraq", "Syria"], region: "asia", level: .easy),
        CountryBorderItem(key: "border_South Korea", country: "South Korea", neighbors: ["North Korea"], region: "asia", level: .easy),
        CountryBorderItem(key: "border_North Korea", country: "North Korea", neighbors: ["South Korea", "People's Republic of China", "Russia"], region: "asia", level: .easy),
        CountryBorderItem(key: "border_Argentina", country: "Argentina", neighbors: ["Chile", "Bolivia", "Paraguay", "Brazil", "Uruguay"], region: "americas", level: .easy),
        CountryBorderItem(key: "border_Chile", country: "Chile", neighbors: ["Peru", "Bolivia", "Argentina"], region: "americas", level: .easy),
        CountryBorderItem(key: "border_Egypt", country: "Egypt", neighbors: ["Libya", "Sudan", "Israel", "Palestine"], region: "africa", level: .easy),
        CountryBorderItem(key: "border_South Africa", country: "South Africa", neighbors: ["Namibia", "Botswana", "Zimbabwe", "Mozambique", "Swaziland", "Lesotho"], region: "africa", level: .easy),

        // MARK: Medium (16): Central/Eastern Europe, Baltics & Americas
        CountryBorderItem(key: "border_Slovakia", country: "Slovakia", neighbors: ["Poland", "Czech Republic", "Austria", "Hungary", "Ukraine"], region: "europe", level: .medium),
        CountryBorderItem(key: "border_Hungary", country: "Hungary", neighbors: ["Austria", "Slovakia", "Ukraine", "Romania", "Serbia", "Croatia", "Slovenia"], region: "europe", level: .medium),
        CountryBorderItem(key: "border_Romania", country: "Romania", neighbors: ["Ukraine", "Moldova", "Bulgaria", "Serbia", "Hungary"], region: "europe", level: .medium),
        CountryBorderItem(key: "border_Bulgaria", country: "Bulgaria", neighbors: ["Romania", "Serbia", "Macedonia", "Greece", "Turkey"], region: "europe", level: .medium),
        CountryBorderItem(key: "border_Croatia", country: "Croatia", neighbors: ["Slovenia", "Hungary", "Serbia", "Bosnia and Herzegovina", "Montenegro"], region: "europe", level: .medium),
        CountryBorderItem(key: "border_Slovenia", country: "Slovenia", neighbors: ["Italy", "Austria", "Hungary", "Croatia"], region: "europe", level: .medium),
        CountryBorderItem(key: "border_Lithuania", country: "Lithuania", neighbors: ["Latvia", "Belarus", "Poland", "Russia"], region: "europe", level: .medium),
        CountryBorderItem(key: "border_Latvia", country: "Latvia", neighbors: ["Estonia", "Russia", "Belarus", "Lithuania"], region: "europe", level: .medium),
        CountryBorderItem(key: "border_Estonia", country: "Estonia", neighbors: ["Latvia", "Russia"], region: "europe", level: .medium),
        CountryBorderItem(key: "border_Belarus", country: "Belarus", neighbors: ["Latvia", "Russia", "Ukraine", "Poland", "Lithuania"], region: "europe", level: .medium),
        CountryBorderItem(key: "border_Colombia", country: "Colombia", neighbors: ["Panama", "Venezuela", "Brazil", "Peru", "Ecuador"], region: "americas", level: .medium),
        CountryBorderItem(key: "border_Peru", country: "Peru", neighbors: ["Ecuador", "Colombia", "Brazil", "Bolivia", "Chile"], region: "americas", level: .medium),
        CountryBorderItem(key: "border_Bolivia", country: "Bolivia", neighbors: ["Peru", "Brazil", "Paraguay", "Argentina", "Chile"], region: "americas", level: .medium),
        CountryBorderItem(key: "border_Paraguay", country: "Paraguay", neighbors: ["Bolivia", "Brazil", "Argentina"], region: "americas", level: .medium),
        CountryBorderItem(key: "border_Uruguay", country: "Uruguay", neighbors: ["Brazil", "Argentina"], region: "americas", level: .medium),
        CountryBorderItem(key: "border_Morocco", country: "Morocco", neighbors: ["Algeria", "Western Sahara", "Spain"], region: "africa", level: .medium),

        // MARK: Hard (16): Balkans, Middle East & Southeast Asia
        CountryBorderItem(key: "border_Serbia", country: "Serbia", neighbors: ["Hungary", "Romania", "Bulgaria", "Macedonia", "Kosovo", "Montenegro", "Bosnia and Herzegovina", "Croatia"], region: "europe", level: .hard),
        CountryBorderItem(key: "border_Bosnia and Herzegovina", country: "Bosnia and Herzegovina", neighbors: ["Croatia", "Serbia", "Montenegro"], region: "europe", level: .hard),
        CountryBorderItem(key: "border_Albania", country: "Albania", neighbors: ["Montenegro", "Kosovo", "Macedonia", "Greece"], region: "europe", level: .hard),
        CountryBorderItem(key: "border_Macedonia", country: "Macedonia", neighbors: ["Kosovo", "Serbia", "Bulgaria", "Greece", "Albania"], region: "europe", level: .hard),
        CountryBorderItem(key: "border_Moldova", country: "Moldova", neighbors: ["Romania", "Ukraine"], region: "europe", level: .hard),
        CountryBorderItem(key: "border_Israel", country: "Israel", neighbors: ["Lebanon", "Syria", "Jordan", "Egypt", "Palestine"], region: "asia", level: .hard),
        CountryBorderItem(key: "border_Jordan", country: "Jordan", neighbors: ["Syria", "Iraq", "Saudi Arabia", "Israel", "Palestine"], region: "asia", level: .hard),
        CountryBorderItem(key: "border_Saudi Arabia", country: "Saudi Arabia", neighbors: ["Jordan", "Iraq", "Kuwait", "Qatar", "United Arab Emirates", "Oman", "Yemen"], region: "asia", level: .hard),
        CountryBorderItem(key: "border_Iraq", country: "Iraq", neighbors: ["Turkey", "Iran", "Kuwait", "Saudi Arabia", "Jordan", "Syria"], region: "asia", level: .hard),
        CountryBorderItem(key: "border_Iran", country: "Iran", neighbors: ["Turkey", "Armenia", "Azerbaijan", "Turkmenistan", "Afghanistan", "Pakistan", "Iraq"], region: "asia", level: .hard),
        CountryBorderItem(key: "border_Pakistan", country: "Pakistan", neighbors: ["Iran", "Afghanistan", "People's Republic of China", "India"], region: "asia", level: .hard),
        CountryBorderItem(key: "border_Thailand", country: "Thailand", neighbors: ["Myanmar", "Laos", "Cambodia", "Malaysia"], region: "asia", level: .hard),
        CountryBorderItem(key: "border_Vietnam", country: "Vietnam", neighbors: ["People's Republic of China", "Laos", "Cambodia"], region: "asia", level: .hard),
        CountryBorderItem(key: "border_Cambodia", country: "Cambodia", neighbors: ["Thailand", "Laos", "Vietnam"], region: "asia", level: .hard),
        CountryBorderItem(key: "border_Malaysia", country: "Malaysia", neighbors: ["Thailand", "Indonesia", "Brunei"], region: "asia", level: .hard),
        CountryBorderItem(key: "border_People's Republic of China", country: "People's Republic of China", neighbors: ["North Korea", "Russia", "Mongolia", "Kazakhstan", "Kyrgyzstan", "Tajikistan", "Afghanistan", "Pakistan", "India", "Nepal", "Bhutan", "Myanmar", "Laos", "Vietnam"], region: "asia", level: .hard),

        // MARK: Ultimate (16): Africa, Central America & Caucasus
        CountryBorderItem(key: "border_Algeria", country: "Algeria", neighbors: ["Tunisia", "Libya", "Niger", "Mali", "Mauritania", "Western Sahara", "Morocco"], region: "africa", level: .ultimate),
        CountryBorderItem(key: "border_Tunisia", country: "Tunisia", neighbors: ["Algeria", "Libya"], region: "africa", level: .ultimate),
        CountryBorderItem(key: "border_Libya", country: "Libya", neighbors: ["Tunisia", "Algeria", "Niger", "Chad", "Sudan", "Egypt"], region: "africa", level: .ultimate),
        CountryBorderItem(key: "border_Nigeria", country: "Nigeria", neighbors: ["Benin", "Niger", "Chad", "Cameroon"], region: "africa", level: .ultimate),
        CountryBorderItem(key: "border_Ghana", country: "Ghana", neighbors: ["Cote d'Ivoire", "Burkina Faso", "Togo"], region: "africa", level: .ultimate),
        CountryBorderItem(key: "border_Kenya", country: "Kenya", neighbors: ["Ethiopia", "Somalia", "Tanzania", "Uganda"], region: "africa", level: .ultimate),
        CountryBorderItem(key: "border_Tanzania", country: "Tanzania", neighbors: ["Kenya", "Uganda", "Rwanda", "Burundi", "Democratic Republic of the Congo", "Zambia", "Malawi", "Mozambique"], region: "africa", level: .ultimate),
        CountryBorderItem(key: "border_Ethiopia", country: "Ethiopia", neighbors: ["Eritrea", "Djibouti", "Somalia", "Kenya", "Sudan"], region: "africa", level: .ultimate),
        CountryBorderItem(key: "border_Namibia", country: "Namibia", neighbors: ["Angola", "Zambia", "Botswana", "South Africa"], region: "africa", level: .ultimate),
        CountryBorderItem(key: "border_Botswana", country: "Botswana", neighbors: ["Namibia", "Zambia", "Zimbabwe", "South Africa"], region: "africa", level: .ultimate),
        CountryBorderItem(key: "border_Costa Rica", country: "Costa Rica", neighbors: ["Nicaragua", "Panama"], region: "americas", level: .ultimate),
        CountryBorderItem(key: "border_Panama", country: "Panama", neighbors: ["Costa Rica", "Colombia"], region: "americas", level: .ultimate),
        CountryBorderItem(key: "border_Guatemala", country: "Guatemala", neighbors: ["Mexico", "Belize", "Honduras", "El Salvador"], region: "americas", level: .ultimate),
        CountryBorderItem(key: "border_Georgia", country: "Georgia", neighbors: ["Russia", "Azerbaijan", "Armenia", "Turkey"], region: "asia", level: .ultimate),
        CountryBorderItem(key: "border_Armenia", country: "Armenia", neighbors: ["Georgia", "Azerbaijan", "Iran", "Turkey"], region: "asia", level: .ultimate),
        CountryBorderItem(key: "border_Azerbaijan", country: "Azerbaijan", neighbors: ["Russia", "Georgia", "Armenia", "Iran", "Turkey"], region: "asia", level: .ultimate),

        // MARK: Godlike (16): Landlocked Stans, Himalayan States, Microstates & Enclave Traps
        CountryBorderItem(key: "border_Andorra", country: "Andorra", neighbors: ["France", "Spain"], region: "europe", level: .godlike),
        CountryBorderItem(key: "border_Liechtenstein", country: "Liechtenstein", neighbors: ["Switzerland", "Austria"], region: "europe", level: .godlike),
        CountryBorderItem(key: "border_Luxembourg", country: "Luxembourg", neighbors: ["Belgium", "Germany", "France"], region: "europe", level: .godlike),
        CountryBorderItem(key: "border_San Marino", country: "San Marino", neighbors: ["Italy"], region: "europe", level: .godlike),
        CountryBorderItem(key: "border_Vatican City", country: "Vatican City", neighbors: ["Italy"], region: "europe", level: .godlike),
        CountryBorderItem(key: "border_Monaco", country: "Monaco", neighbors: ["France"], region: "europe", level: .godlike),
        CountryBorderItem(key: "border_Kazakhstan", country: "Kazakhstan", neighbors: ["Russia", "People's Republic of China", "Kyrgyzstan", "Uzbekistan", "Turkmenistan"], region: "asia", level: .godlike),
        CountryBorderItem(key: "border_Uzbekistan", country: "Uzbekistan", neighbors: ["Kazakhstan", "Kyrgyzstan", "Tajikistan", "Afghanistan", "Turkmenistan"], region: "asia", level: .godlike),
        CountryBorderItem(key: "border_Kyrgyzstan", country: "Kyrgyzstan", neighbors: ["Kazakhstan", "People's Republic of China", "Tajikistan", "Uzbekistan"], region: "asia", level: .godlike),
        CountryBorderItem(key: "border_Tajikistan", country: "Tajikistan", neighbors: ["Uzbekistan", "Kyrgyzstan", "People's Republic of China", "Afghanistan"], region: "asia", level: .godlike),
        CountryBorderItem(key: "border_Turkmenistan", country: "Turkmenistan", neighbors: ["Kazakhstan", "Uzbekistan", "Afghanistan", "Iran"], region: "asia", level: .godlike),
        CountryBorderItem(key: "border_Nepal", country: "Nepal", neighbors: ["People's Republic of China", "India"], region: "asia", level: .godlike),
        CountryBorderItem(key: "border_Bhutan", country: "Bhutan", neighbors: ["People's Republic of China", "India"], region: "asia", level: .godlike),
        CountryBorderItem(key: "border_Laos", country: "Laos", neighbors: ["Myanmar", "People's Republic of China", "Vietnam", "Cambodia", "Thailand"], region: "asia", level: .godlike),
        CountryBorderItem(key: "border_Lesotho", country: "Lesotho", neighbors: ["South Africa"], region: "africa", level: .godlike),
        CountryBorderItem(key: "border_Haiti", country: "Haiti", neighbors: ["Dominican Republic"], region: "americas", level: .godlike)
    ]

    func countryBordersPool(for level: GameLevel) -> [CountryBorderItem] {
        Self.countryBorderStorage.filter { $0.level == level }
    }

    func generateCountryBorders(level: GameLevel, maxTime: Double) -> Question {
        let pool = countryBordersPool(for: level)
        let item = pool.randomElement() ?? Self.countryBorderStorage[0]
        return makeCountryBorderQuestion(from: item, maxTime: maxTime)
    }

    func makeCountryBorderQuestion(from item: CountryBorderItem, maxTime: Double) -> Question {
        let validNeighbors = item.neighbors.filter { $0 != item.country && allCountries.contains($0) }
        let neighborSet = Set(validNeighbors)

        let desiredCorrectCount: Int
        if validNeighbors.count >= 3 {
            desiredCorrectCount = Int.random(in: 2...3)
        } else if validNeighbors.count == 2 {
            desiredCorrectCount = Bool.random() ? 2 : 1
        } else {
            desiredCorrectCount = 1
        }

        let chosenCorrect = Array(validNeighbors.shuffled().prefix(desiredCorrectCount))
        let regionPool = (Self.regionPools[item.region] ?? [])
            .filter { $0 != item.country && !neighborSet.contains($0) && allCountries.contains($0) }
            .shuffled()
        let globalFallback = allCountries
            .filter { $0 != item.country && !neighborSet.contains($0) }
            .shuffled()

        let distractorCount = 4 - chosenCorrect.count
        var chosenDistractors: [String] = []
        var usedRaw = Set<String>(chosenCorrect + [item.country])
        for cand in (regionPool + globalFallback) {
            if chosenDistractors.count >= distractorCount { break }
            if !usedRaw.contains(cand) {
                usedRaw.insert(cand)
                chosenDistractors.append(cand)
            }
        }

        var combined: [(String, Bool)] = chosenCorrect.map { ($0, true) } + chosenDistractors.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { localizedCountryName(for: $0.0) }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: item.key,
            text: localizedCountryName(for: item.country),
            subtext: NSLocalizedString("prompt_select_borders", comment: "Select all bordering countries"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    // MARK: - 35. Prime & Factor Sieve (Multi-Select)

    var allPrimeSieveItems: [PrimeSieveItem] {
        Self.primeSieveStorage
    }

    private static let primeSieveStorage: [PrimeSieveItem] = {
        func sieveEven(k: String, n: Int, l: GameLevel) -> PrimeSieveItem {
            let evens = Array(stride(from: 2, through: n, by: 2)).map { "\($0)" }
            let odds = Array(stride(from: 1, through: n, by: 2)).map { "\($0)" }
            return PrimeSieveItem(
                key: k,
                expression: "÷ 2 (≤ \(n))",
                titles: ["en": "Even numbers", "pl": "Liczby parzyste", "de": "Gerade Zahlen", "es": "Números pares", "fr": "Nombres pairs", "he": "מספרים זוגיים"],
                correctOptions: evens,
                distractorOptions: odds,
                summaryAnswer: "2, 4, 6...",
                level: l
            )
        }

        func sieveOdd(k: String, n: Int, l: GameLevel) -> PrimeSieveItem {
            let odds = Array(stride(from: 1, through: n, by: 2)).map { "\($0)" }
            let evens = Array(stride(from: 2, through: n, by: 2)).map { "\($0)" }
            return PrimeSieveItem(
                key: k,
                expression: "2n+1 (≤ \(n))",
                titles: ["en": "Odd numbers", "pl": "Liczby nieparzyste", "de": "Ungerade Zahlen", "es": "Números impares", "fr": "Nombres impairs", "he": "מספרים אי-זוגיים"],
                correctOptions: odds,
                distractorOptions: evens,
                summaryAnswer: "1, 3, 5...",
                level: l
            )
        }

        func sieveMultiple(k: String, d: Int, maxVal: Int, l: GameLevel) -> PrimeSieveItem {
            let mults = (1...(maxVal / d)).map { "\($0 * d)" }
            let nonMults = (2...maxVal).filter { $0 % d != 0 }.map { "\($0)" }
            return PrimeSieveItem(
                key: k,
                expression: "⋮ \(d) (≤ \(maxVal))",
                titles: ["en": "Divisible by \(d)", "pl": "Podzielne przez \(d)", "de": "Teilbar durch \(d)", "es": "Divisibles entre \(d)", "fr": "Divisibles par \(d)", "he": "מתחלקים ב-\(d)"],
                correctOptions: mults,
                distractorOptions: nonMults,
                summaryAnswer: mults.prefix(3).joined(separator: ", "),
                level: l
            )
        }

        func sieveGreater(k: String, threshold: Int, spread: Int, l: GameLevel) -> PrimeSieveItem {
            let gt = ((threshold + 1)...(threshold + spread)).map { "\($0)" }
            let le = (max(1, threshold - spread)...threshold).map { "\($0)" }
            return PrimeSieveItem(
                key: k,
                expression: "> \(threshold)",
                titles: ["en": "Greater than \(threshold)", "pl": "Większe niż \(threshold)", "de": "Größer als \(threshold)", "es": "Mayores que \(threshold)", "fr": "Plus grands que \(threshold)", "he": "גדולים מ-\(threshold)"],
                correctOptions: gt,
                distractorOptions: le,
                summaryAnswer: "> \(threshold)",
                level: l
            )
        }

        func sieveLess(k: String, threshold: Int, l: GameLevel) -> PrimeSieveItem {
            let lt = (1..<threshold).map { "\($0)" }
            let ge = (threshold...(threshold + 18)).map { "\($0)" }
            return PrimeSieveItem(
                key: k,
                expression: "< \(threshold)",
                titles: ["en": "Less than \(threshold)", "pl": "Mniejsze niż \(threshold)", "de": "Kleiner als \(threshold)", "es": "Menores que \(threshold)", "fr": "Plus petits que \(threshold)", "he": "קטנים מ-\(threshold)"],
                correctOptions: lt,
                distractorOptions: ge,
                summaryAnswer: "< \(threshold)",
                level: l
            )
        }

        func isPrimeInt(_ n: Int) -> Bool {
            if n < 2 { return false }
            if n == 2 { return true }
            if n % 2 == 0 { return false }
            var d = 3
            while d * d <= n {
                if n % d == 0 { return false }
                d += 2
            }
            return true
        }

        func sievePrimes(k: String, low: Int, high: Int, traps: [Int] = [], l: GameLevel) -> PrimeSieveItem {
            let primes = (low...high).filter { isPrimeInt($0) }.map { "\($0)" }
            var composites = traps.filter { !isPrimeInt($0) }.map { "\($0)" }
            let extra = (low...high).filter { !isPrimeInt($0) && $0 % 2 != 0 && !traps.contains($0) }.map { "\($0)" }
            composites.append(contentsOf: extra)
            if composites.count < 5 {
                composites.append(contentsOf: (low...high).filter { !isPrimeInt($0) }.map { "\($0)" })
            }
            return PrimeSieveItem(
                key: k,
                expression: "ℙ [\(low)–\(high)]",
                titles: ["en": "Prime numbers", "pl": "Liczby pierwsze", "de": "Primzahlen", "es": "Números primos", "fr": "Nombres premiers", "he": "מספרים ראשוניים"],
                correctOptions: primes,
                distractorOptions: Array(NSOrderedSet(array: composites).array as? [String] ?? composites),
                summaryAnswer: primes.prefix(3).joined(separator: ", "),
                level: l
            )
        }

        func sieveDivisors(k: String, target: Int, l: GameLevel) -> PrimeSieveItem {
            let divs = (1...target).filter { target % $0 == 0 }.map { "\($0)" }
            let nonDivs = (2...(target + 6)).filter { target % $0 != 0 }.map { "\($0)" }
            return PrimeSieveItem(
                key: k,
                expression: "d | \(target)",
                titles: ["en": "Divisors of \(target)", "pl": "Dzielniki liczby \(target)", "de": "Teiler von \(target)", "es": "Divisores de \(target)", "fr": "Diviseurs de \(target)", "he": "מחלקים של \(target)"],
                correctOptions: divs,
                distractorOptions: nonDivs,
                summaryAnswer: divs.prefix(4).joined(separator: ", "),
                level: l
            )
        }

        func sieveCommonDivisors(k: String, a: Int, b: Int, l: GameLevel) -> PrimeSieveItem {
            let top = min(a, b)
            let common = (1...top).filter { a % $0 == 0 && b % $0 == 0 }.map { "\($0)" }
            let nonCommon = (2...(top + 6)).filter { !(a % $0 == 0 && b % $0 == 0) }.map { "\($0)" }
            return PrimeSieveItem(
                key: k,
                expression: "d | (\(a), \(b))",
                titles: ["en": "Common divisors of \(a) & \(b)", "pl": "Wspólne dzielniki \(a) i \(b)", "de": "Gemeinsame Teiler von \(a) & \(b)", "es": "Divisores comunes de \(a) y \(b)", "fr": "Diviseurs communs de \(a) et \(b)", "he": "מחלקים משותפים של \(a) ו-\(b)"],
                correctOptions: common,
                distractorOptions: nonCommon,
                summaryAnswer: common.joined(separator: ", "),
                level: l
            )
        }

        func sieveSquares(k: String, minRoot: Int, maxRoot: Int, l: GameLevel) -> PrimeSieveItem {
            let sq = (minRoot...maxRoot).map { $0 * $0 }
            let sqSet = Set(sq)
            let lo = minRoot * minRoot
            let hi = maxRoot * maxRoot + 5
            let nonSq = (lo...hi).filter { !sqSet.contains($0) }.map { "\($0)" }
            return PrimeSieveItem(
                key: k,
                expression: "n² (\(minRoot)–\(maxRoot))",
                titles: ["en": "Perfect squares", "pl": "Kwadraty liczb całk.", "de": "Quadratzahlen", "es": "Cuadrados perfectos", "fr": "Carrés parfaits", "he": "ריבועים שלמים"],
                correctOptions: sq.map { "\($0)" },
                distractorOptions: nonSq,
                summaryAnswer: sq.prefix(3).map { "\($0)" }.joined(separator: ", "),
                level: l
            )
        }

        func sieveEquiv(k: String, expr: String, title: [String: String], good: [String], bad: [String], l: GameLevel) -> PrimeSieveItem {
            PrimeSieveItem(key: k, expression: expr, titles: title, correctOptions: good, distractorOptions: bad, summaryAnswer: good.first ?? expr, level: l)
        }

        var list: [PrimeSieveItem] = []

        // MARK: Beginner (16)
        list.append(sieveEven(k: "sieve_b_even20", n: 20, l: .beginner))
        list.append(sieveEven(k: "sieve_b_even50", n: 50, l: .beginner))
        list.append(sieveOdd(k: "sieve_b_odd20", n: 20, l: .beginner))
        list.append(sieveOdd(k: "sieve_b_odd50", n: 50, l: .beginner))
        list.append(sieveMultiple(k: "sieve_b_mult2", d: 2, maxVal: 30, l: .beginner))
        list.append(sieveMultiple(k: "sieve_b_mult3", d: 3, maxVal: 36, l: .beginner))
        list.append(sieveMultiple(k: "sieve_b_mult5", d: 5, maxVal: 60, l: .beginner))
        list.append(sieveMultiple(k: "sieve_b_mult10", d: 10, maxVal: 120, l: .beginner))
        list.append(sieveMultiple(k: "sieve_b_mult4", d: 4, maxVal: 48, l: .beginner))
        list.append(sieveGreater(k: "sieve_b_gt25", threshold: 25, spread: 25, l: .beginner))
        list.append(sieveGreater(k: "sieve_b_gt50", threshold: 50, spread: 30, l: .beginner))
        list.append(sieveGreater(k: "sieve_b_gt100", threshold: 100, spread: 40, l: .beginner))
        list.append(sieveLess(k: "sieve_b_lt15", threshold: 15, l: .beginner))
        list.append(sieveLess(k: "sieve_b_lt30", threshold: 30, l: .beginner))
        list.append(sieveLess(k: "sieve_b_lt50", threshold: 50, l: .beginner))
        list.append(sieveEquiv(
            k: "sieve_b_eq10",
            expr: "= 10",
            title: ["en": "Equals 10", "pl": "Równe 10", "de": "Gleich 10", "es": "Igual a 10", "fr": "Égal à 10", "he": "שווה ל-10"],
            good: ["\u{2066}6 + 4\u{2069}", "\u{2066}15 − 5\u{2069}", "\u{2066}2 × 5\u{2069}", "\u{2066}20 ÷ 2\u{2069}"],
            bad: ["\u{2066}6 + 5\u{2069}", "\u{2066}14 − 5\u{2069}", "\u{2066}3 × 4\u{2069}", "\u{2066}18 ÷ 2\u{2069}"],
            l: .beginner
        ))

        // MARK: Easy (16): Primes <= 40 & Divisors
        list.append(sievePrimes(k: "sieve_e_p20", low: 2, high: 20, traps: [1, 9, 15], l: .easy))
        list.append(sievePrimes(k: "sieve_e_p30", low: 2, high: 30, traps: [9, 15, 21, 25, 27], l: .easy))
        list.append(sievePrimes(k: "sieve_e_p40", low: 10, high: 40, traps: [15, 21, 27, 33, 39], l: .easy))
        list.append(sieveDivisors(k: "sieve_e_d12", target: 12, l: .easy))
        list.append(sieveDivisors(k: "sieve_e_d16", target: 16, l: .easy))
        list.append(sieveDivisors(k: "sieve_e_d18", target: 18, l: .easy))
        list.append(sieveDivisors(k: "sieve_e_d20", target: 20, l: .easy))
        list.append(sieveDivisors(k: "sieve_e_d24", target: 24, l: .easy))
        list.append(sieveDivisors(k: "sieve_e_d30", target: 30, l: .easy))
        list.append(sieveDivisors(k: "sieve_e_d36", target: 36, l: .easy))
        list.append(sieveDivisors(k: "sieve_e_d40", target: 40, l: .easy))
        list.append(sieveDivisors(k: "sieve_e_d48", target: 48, l: .easy))
        list.append(sieveDivisors(k: "sieve_e_d60", target: 60, l: .easy))
        list.append(sieveMultiple(k: "sieve_e_m6", d: 6, maxVal: 60, l: .easy))
        list.append(sieveMultiple(k: "sieve_e_m9", d: 9, maxVal: 90, l: .easy))
        list.append(sieveSquares(k: "sieve_e_sq10", minRoot: 1, maxRoot: 10, l: .easy))

        // MARK: Medium (16): Primes <= 100, Multiples, Squares & Cubes
        list.append(sievePrimes(k: "sieve_m_p50", low: 20, high: 50, traps: [21, 27, 33, 39, 45, 49], l: .medium))
        list.append(sievePrimes(k: "sieve_m_p75", low: 30, high: 75, traps: [33, 39, 51, 57, 63, 69], l: .medium))
        list.append(sievePrimes(k: "sieve_m_p100", low: 50, high: 100, traps: [51, 57, 63, 69, 81, 87, 91, 93], l: .medium))
        list.append(sieveMultiple(k: "sieve_m_m7", d: 7, maxVal: 98, l: .medium))
        list.append(sieveMultiple(k: "sieve_m_m8", d: 8, maxVal: 96, l: .medium))
        list.append(sieveMultiple(k: "sieve_m_m11", d: 11, maxVal: 132, l: .medium))
        list.append(sieveMultiple(k: "sieve_m_m12", d: 12, maxVal: 144, l: .medium))
        list.append(sieveMultiple(k: "sieve_m_m15", d: 15, maxVal: 150, l: .medium))
        list.append(sieveDivisors(k: "sieve_m_d72", target: 72, l: .medium))
        list.append(sieveDivisors(k: "sieve_m_d84", target: 84, l: .medium))
        list.append(sieveDivisors(k: "sieve_m_d90", target: 90, l: .medium))
        list.append(sieveDivisors(k: "sieve_m_d96", target: 96, l: .medium))
        list.append(sieveDivisors(k: "sieve_m_d100", target: 100, l: .medium))
        list.append(sieveSquares(k: "sieve_m_sq20", minRoot: 8, maxRoot: 20, l: .medium))
        list.append(sieveCommonDivisors(k: "sieve_m_cd24_36", a: 24, b: 36, l: .medium))
        list.append(sieveEquiv(
            k: "sieve_m_cubes",
            expr: "n³",
            title: ["en": "Perfect cubes", "pl": "Sześciany liczb całk.", "de": "Kubikzahlen", "es": "Cubos perfectos", "fr": "Cubes parfaits", "he": "חזקות שלישיות"],
            good: ["8", "27", "64", "125", "216"],
            bad: ["16", "36", "48", "81", "100", "144"],
            l: .medium
        ))

        // MARK: Hard (16): Equivalent Arithmetic & Fractions
        let equivTargets: [(Int, [String], [String])] = [
            (12, ["\u{2066}3 × 4\u{2069}", "\u{2066}24 ÷ 2\u{2069}", "\u{2066}19 − 7\u{2069}", "\u{2066}5 + 7\u{2069}"], ["\u{2066}2 × 7\u{2069}", "\u{2066}36 ÷ 4\u{2069}", "\u{2066}20 − 6\u{2069}", "\u{2066}8 + 5\u{2069}"]),
            (18, ["\u{2066}3 × 6\u{2069}", "\u{2066}36 ÷ 2\u{2069}", "\u{2066}25 − 7\u{2069}", "\u{2066}9 + 9\u{2069}"], ["\u{2066}4 × 5\u{2069}", "\u{2066}48 ÷ 3\u{2069}", "\u{2066}24 − 8\u{2069}", "\u{2066}7 + 9\u{2069}"]),
            (24, ["\u{2066}4 × 6\u{2069}", "\u{2066}48 ÷ 2\u{2069}", "\u{2066}3 × 8\u{2069}", "\u{2066}31 − 7\u{2069}"], ["\u{2066}4 × 7\u{2069}", "\u{2066}54 ÷ 3\u{2069}", "\u{2066}3 × 9\u{2069}", "\u{2066}30 − 8\u{2069}"]),
            (36, ["\u{2066}6 × 6\u{2069}", "\u{2066}4 × 9\u{2069}", "\u{2066}72 ÷ 2\u{2069}", "\u{2066}108 ÷ 3\u{2069}"], ["\u{2066}6 × 7\u{2069}", "\u{2066}4 × 8\u{2069}", "\u{2066}64 ÷ 2\u{2069}", "\u{2066}96 ÷ 3\u{2069}"]),
            (48, ["\u{2066}6 × 8\u{2069}", "\u{2066}4 × 12\u{2069}", "\u{2066}96 ÷ 2\u{2069}", "\u{2066}3 × 16\u{2069}"], ["\u{2066}7 × 7\u{2069}", "\u{2066}5 × 9\u{2069}", "\u{2066}84 ÷ 2\u{2069}", "\u{2066}3 × 15\u{2069}"]),
            (60, ["\u{2066}5 × 12\u{2069}", "\u{2066}4 × 15\u{2069}", "\u{2066}120 ÷ 2\u{2069}", "\u{2066}180 ÷ 3\u{2069}"], ["\u{2066}6 × 9\u{2069}", "\u{2066}4 × 16\u{2069}", "\u{2066}110 ÷ 2\u{2069}", "\u{2066}150 ÷ 3\u{2069}"]),
            (100, ["\u{2066}4 × 25\u{2069}", "\u{2066}10²\u{2069}", "\u{2066}200 ÷ 2\u{2069}", "\u{2066}5 × 20\u{2069}"], ["\u{2066}4 × 24\u{2069}", "\u{2066}9²\u{2069}", "\u{2066}210 ÷ 2\u{2069}", "\u{2066}6 × 15\u{2069}"])
        ]
        for (val, good, bad) in equivTargets {
            list.append(sieveEquiv(
                k: "sieve_h_eq\(val)",
                expr: "= \(val)",
                title: ["en": "Equals \(val)", "pl": "Równe \(val)", "de": "Gleich \(val)", "es": "Igual a \(val)", "fr": "Égal à \(val)", "he": "שווה ל-\(val)"],
                good: good,
                bad: bad,
                l: .hard
            ))
        }
        let fracTargets: [(String, String, [String], [String])] = [
            ("1_2", "1/2", ["\u{2066}2/4\u{2069}", "\u{2066}3/6\u{2069}", "\u{2066}5/10\u{2069}", "\u{2066}50%\u{2069}"], ["\u{2066}2/3\u{2069}", "\u{2066}3/8\u{2069}", "\u{2066}4/6\u{2069}", "\u{2066}40%\u{2069}"]),
            ("1_3", "1/3", ["\u{2066}2/6\u{2069}", "\u{2066}3/9\u{2069}", "\u{2066}4/12\u{2069}", "\u{2066}5/15\u{2069}"], ["\u{2066}2/5\u{2069}", "\u{2066}3/10\u{2069}", "\u{2066}5/12\u{2069}", "\u{2066}4/9\u{2069}"]),
            ("2_3", "2/3", ["\u{2066}4/6\u{2069}", "\u{2066}6/9\u{2069}", "\u{2066}8/12\u{2069}", "\u{2066}10/15\u{2069}"], ["\u{2066}3/5\u{2069}", "\u{2066}5/9\u{2069}", "\u{2066}7/12\u{2069}", "\u{2066}9/12\u{2069}"]),
            ("3_4", "3/4", ["\u{2066}6/8\u{2069}", "\u{2066}9/12\u{2069}", "\u{2066}75%\u{2069}", "\u{2066}0.75\u{2069}"], ["\u{2066}4/5\u{2069}", "\u{2066}7/10\u{2069}", "\u{2066}65%\u{2069}", "\u{2066}0.6\u{2069}"]),
            ("1_4", "1/4", ["\u{2066}2/8\u{2069}", "\u{2066}3/12\u{2069}", "\u{2066}25%\u{2069}", "\u{2066}0.25\u{2069}"], ["\u{2066}1/5\u{2069}", "\u{2066}3/10\u{2069}", "\u{2066}20%\u{2069}", "\u{2066}0.4\u{2069}"]),
            ("2_5", "2/5", ["\u{2066}4/10\u{2069}", "\u{2066}6/15\u{2069}", "\u{2066}40%\u{2069}", "\u{2066}0.4\u{2069}"], ["\u{2066}3/8\u{2069}", "\u{2066}5/12\u{2069}", "\u{2066}45%\u{2069}", "\u{2066}0.25\u{2069}"])
        ]
        for (fid, fstr, good, bad) in fracTargets {
            list.append(sieveEquiv(
                k: "sieve_h_frac_\(fid)",
                expr: "= \(fstr)",
                title: ["en": "Equivalent to \(fstr)", "pl": "Równe \(fstr)", "de": "Gleich \(fstr)", "es": "Equivalente a \(fstr)", "fr": "Équivalent à \(fstr)", "he": "שווה ל-\(fstr)"],
                good: good,
                bad: bad,
                l: .hard
            ))
        }
        list.append(sieveCommonDivisors(k: "sieve_h_cd36_48", a: 36, b: 48, l: .hard))
        list.append(sieveCommonDivisors(k: "sieve_h_cd45_75", a: 45, b: 75, l: .hard))
        list.append(sieveCommonDivisors(k: "sieve_h_cd60_90", a: 60, b: 90, l: .hard))

        // MARK: Ultimate (16): Semiprime traps, Common Divisors, Powers of 2
        list.append(sievePrimes(k: "sieve_u_p80_120", low: 80, high: 120, traps: [81, 87, 91, 93, 99, 111, 117, 119], l: .ultimate))
        list.append(sievePrimes(k: "sieve_u_p120_165", low: 120, high: 165, traps: [121, 123, 129, 133, 141, 143, 147, 153, 161], l: .ultimate))
        list.append(sievePrimes(k: "sieve_u_p165_210", low: 165, high: 210, traps: [169, 171, 177, 183, 187, 189, 201, 203, 207, 209], l: .ultimate))
        list.append(sieveMultiple(k: "sieve_u_m13", d: 13, maxVal: 169, l: .ultimate))
        list.append(sieveMultiple(k: "sieve_u_m17", d: 17, maxVal: 170, l: .ultimate))
        list.append(sieveMultiple(k: "sieve_u_m19", d: 19, maxVal: 190, l: .ultimate))
        list.append(sieveDivisors(k: "sieve_u_d120", target: 120, l: .ultimate))
        list.append(sieveDivisors(k: "sieve_u_d144", target: 144, l: .ultimate))
        list.append(sieveCommonDivisors(k: "sieve_u_cd48_72", a: 48, b: 72, l: .ultimate))
        list.append(sieveCommonDivisors(k: "sieve_u_cd54_90", a: 54, b: 90, l: .ultimate))
        list.append(sieveCommonDivisors(k: "sieve_u_cd72_108", a: 72, b: 108, l: .ultimate))
        list.append(sieveCommonDivisors(k: "sieve_u_cd64_96", a: 64, b: 96, l: .ultimate))
        list.append(sieveEquiv(
            k: "sieve_u_pow2",
            expr: "2ⁿ",
            title: ["en": "Powers of 2", "pl": "Potęgi dwójki", "de": "Zweierpotenzen", "es": "Potencias de 2", "fr": "Puissances de 2", "he": "חזקות של 2"],
            good: ["32", "64", "128", "256", "512"],
            bad: ["24", "48", "96", "192", "300", "500"],
            l: .ultimate
        ))
        list.append(sieveEquiv(
            k: "sieve_u_pow3",
            expr: "3ⁿ",
            title: ["en": "Powers of 3", "pl": "Potęgi trójki", "de": "Dreierpotenzen", "es": "Potencias de 3", "fr": "Puissances de 3", "he": "חזקות של 3"],
            good: ["9", "27", "81", "243", "729"],
            bad: ["18", "36", "54", "108", "216", "369"],
            l: .ultimate
        ))
        list.append(sieveEquiv(
            k: "sieve_u_fib",
            expr: "Fₙ",
            title: ["en": "Fibonacci numbers", "pl": "Liczby Fibonacciego", "de": "Fibonacci-Zahlen", "es": "Números de Fibonacci", "fr": "Nombres de Fibonacci", "he": "מספרי פיבונאצ׳י"],
            good: ["13", "21", "34", "55", "89"],
            bad: ["14", "22", "35", "54", "84", "99"],
            l: .ultimate
        ))
        list.append(sieveEquiv(
            k: "sieve_u_tri",
            expr: "n(n+1)/2",
            title: ["en": "Triangular numbers", "pl": "Liczby trójkątne", "de": "Dreieckszahlen", "es": "Números triangulares", "fr": "Nombres triangulaires", "he": "מספרים משולשיים"],
            good: ["10", "15", "21", "28", "36", "45"],
            bad: ["12", "18", "24", "30", "40", "48"],
            l: .ultimate
        ))

        // MARK: Godlike (16): Modular arithmetic, high primes & mixed identities
        list.append(sievePrimes(k: "sieve_g_p210_260", low: 210, high: 260, traps: [213, 217, 219, 221, 231, 237, 243, 247, 253, 259], l: .godlike))
        list.append(sievePrimes(k: "sieve_g_p260_320", low: 260, high: 320, traps: [261, 267, 273, 287, 289, 291, 299, 301, 303, 319], l: .godlike))
        list.append(sievePrimes(k: "sieve_g_p320_380", low: 320, high: 380, traps: [321, 323, 329, 341, 343, 357, 361, 369, 371, 377], l: .godlike))
        let modSpecs: [(Int, Int, [String], [String])] = [
            (1, 5, ["16", "26", "41", "66", "101"], ["14", "24", "43", "67", "99"]),
            (2, 6, ["14", "26", "38", "50", "74"], ["15", "28", "39", "52", "76"]),
            (3, 7, ["17", "24", "38", "45", "66"], ["16", "25", "37", "46", "67"]),
            (4, 9, ["22", "31", "49", "58", "85"], ["21", "33", "48", "60", "84"]),
            (5, 8, ["21", "29", "45", "61", "77"], ["23", "27", "47", "59", "79"]),
            (3, 10, ["23", "43", "73", "93", "113"], ["24", "42", "75", "91", "117"])
        ]
        for (r, m, good, bad) in modSpecs {
            list.append(sieveEquiv(
                k: "sieve_g_mod_\(r)_\(m)",
                expr: "≡ \(r) (mod \(m))",
                title: ["en": "Remainder \(r) mod \(m)", "pl": "Reszta \(r) (mod \(m))", "de": "Rest \(r) mod \(m)", "es": "Resto \(r) mód \(m)", "fr": "Reste \(r) mod \(m)", "he": "שארית \(r) מודולו \(m)"],
                good: good,
                bad: bad,
                l: .godlike
            ))
        }
        let hardEquivs: [(Int, [String], [String])] = [
            (16, ["\u{2066}2⁴\u{2069}", "\u{2066}√256\u{2069}", "\u{2066}64 ÷ 4\u{2069}", "\u{2066}0x10\u{2069}"], ["\u{2066}2³\u{2069}", "\u{2066}√196\u{2069}", "\u{2066}72 ÷ 4\u{2069}", "\u{2066}0x16\u{2069}"]),
            (27, ["\u{2066}3³\u{2069}", "\u{2066}√729\u{2069}", "\u{2066}108 ÷ 4\u{2069}", "\u{2066}0x1B\u{2069}"], ["\u{2066}3⁴\u{2069}", "\u{2066}√625\u{2069}", "\u{2066}96 ÷ 4\u{2069}", "\u{2066}0x27\u{2069}"]),
            (64, ["\u{2066}2⁶\u{2069}", "\u{2066}4³\u{2069}", "\u{2066}8²\u{2069}", "\u{2066}0x40\u{2069}"], ["\u{2066}2⁵\u{2069}", "\u{2066}4⁴\u{2069}", "\u{2066}6²\u{2069}", "\u{2066}0x64\u{2069}"]),
            (81, ["\u{2066}3⁴\u{2069}", "\u{2066}9²\u{2069}", "\u{2066}243 ÷ 3\u{2069}", "\u{2066}0x51\u{2069}"], ["\u{2066}3⁵\u{2069}", "\u{2066}8²\u{2069}", "\u{2066}216 ÷ 3\u{2069}", "\u{2066}0x81\u{2069}"]),
            (32, ["\u{2066}2⁵\u{2069}", "\u{2066}√1024\u{2069}", "\u{2066}160 ÷ 5\u{2069}", "\u{2066}0x20\u{2069}"], ["\u{2066}2⁴\u{2069}", "\u{2066}√900\u{2069}", "\u{2066}140 ÷ 5\u{2069}", "\u{2066}0x32\u{2069}"])
        ]
        for (val, good, bad) in hardEquivs {
            list.append(sieveEquiv(
                k: "sieve_g_id\(val)",
                expr: "= \(val)",
                title: ["en": "Equals \(val)", "pl": "Równe \(val)", "de": "Gleich \(val)", "es": "Igual a \(val)", "fr": "Égal à \(val)", "he": "שווה ל-\(val)"],
                good: good,
                bad: bad,
                l: .godlike
            ))
        }
        list.append(sieveCommonDivisors(k: "sieve_g_cd96_144", a: 96, b: 144, l: .godlike))
        list.append(sieveCommonDivisors(k: "sieve_g_cd108_180", a: 108, b: 180, l: .godlike))

        return list
    }()

    func localizedPrimeSieveTitle(for item: PrimeSieveItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.titles[lang] ?? item.titles["en"] ?? item.expression
    }

    func primeSievePool(for level: GameLevel) -> [PrimeSieveItem] {
        Self.primeSieveStorage.filter { $0.level == level }
    }

    func generatePrimeSieve(level: GameLevel, maxTime: Double) -> Question {
        let pool = primeSievePool(for: level)
        let item = pool.randomElement() ?? Self.primeSieveStorage[0]
        return makePrimeSieveQuestion(from: item, maxTime: maxTime)
    }

    func makePrimeSieveQuestion(from item: PrimeSieveItem, maxTime: Double) -> Question {
        let maxGood = min(3, item.correctOptions.count)
        let desiredGood = maxGood >= 1 ? Int.random(in: 1...maxGood) : 1
        let chosenGood = Array(item.correctOptions.shuffled().prefix(desiredGood))
        let neededBad = 4 - chosenGood.count
        let chosenBad = Array(item.distractorOptions.filter { !chosenGood.contains($0) }.shuffled().prefix(neededBad))

        var combined: [(String, Bool)] = chosenGood.map { ($0, true) } + chosenBad.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { $0.0 }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: item.key,
            text: localizedPrimeSieveTitle(for: item),
            subtext: NSLocalizedString("prompt_select_all_matching", comment: "Select all matching options"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }

    // MARK: - 36. Element Families (Multi-Select)

    var allElementFamilyItems: [ElementFamilyItem] {
        Self.elementFamilyStorage
    }

    private static let elementFamilyStorage: [ElementFamilyItem] = {
        func fam(_ k: String, _ expr: String, _ titles: [String: String], _ syms: [String], _ decoys: [String] = [], symOnly: Bool = false, _ lvl: GameLevel) -> ElementFamilyItem {
            ElementFamilyItem(key: k, expression: expr, titles: titles, matchingSymbols: Set(syms), decoySymbols: decoys, useSymbolsOnly: symOnly, level: lvl)
        }

        return [
            // MARK: Beginner (16)
            fam("efam_b_noble", "Group 18", ["en": "Noble Gases", "pl": "Gazy szlachetne", "de": "Edelgase", "es": "Gases nobles", "fr": "Gaz nobles", "he": "גזים אצילים"], ["He", "Ne", "Ar", "Kr", "Xe", "Rn"], ["H", "N", "O", "Cl", "Na"], .beginner),
            fam("efam_b_gases", "Gas (25°C)", ["en": "Gases at room temp", "pl": "Gazy w temp. pokojowej", "de": "Gase bei Raumtemp.", "es": "Gases a temp. ambiente", "fr": "Gaz à temp. ambiante", "he": "גזים בטמפ׳ החדר"], ["H", "He", "N", "O", "F", "Ne", "Cl", "Ar", "Kr", "Xe", "Rn"], ["C", "S", "Br", "Hg", "Na", "Fe"], .beginner),
            fam("efam_b_metals", "Metals", ["en": "Metals", "pl": "Metale", "de": "Metalle", "es": "Metales", "fr": "Métaux", "he": "מתכות"], ["Li", "Na", "K", "Mg", "Ca", "Al", "Fe", "Cu", "Zn", "Ag", "Au", "Pb", "Hg"], ["H", "C", "N", "O", "S", "Cl", "He", "Ne"], .beginner),
            fam("efam_b_nonmetals", "Nonmetals", ["en": "Nonmetals", "pl": "Niemetale", "de": "Nichtmetalle", "es": "No metales", "fr": "Non-métaux", "he": "אל-מתכות"], ["H", "C", "N", "O", "P", "S", "Se", "F", "Cl", "Br", "I", "He", "Ne", "Ar"], ["Fe", "Cu", "Au", "Na", "Ca", "Al", "Zn"], .beginner),
            fam("efam_b_precious", "Au / Ag / Pt", ["en": "Precious Metals", "pl": "Metale szlachetne", "de": "Edelmetalle", "es": "Metales preciosos", "fr": "Métaux précieux", "he": "מתכות יקרות"], ["Au", "Ag", "Pt", "Pd", "Rh", "Ir"], ["Fe", "Al", "Zn", "Pb", "Sn", "Na"], .beginner),
            fam("efam_b_coinage", "Group 11", ["en": "Coinage Metals", "pl": "Miedziowce", "de": "Münzmetalle", "es": "Metales de acuñación", "fr": "Métaux de monnaie", "he": "מתכות מטבע"], ["Cu", "Ag", "Au"], ["Fe", "Al", "Zn", "Ni", "Pb"], .beginner),
            fam("efam_b_liquids", "Liquid (25°C)", ["en": "Liquids at room temp", "pl": "Ciecze w temp. pokojowej", "de": "Flüssigkeiten bei 25°C", "es": "Líquidos a 25°C", "fr": "Liquides à 25°C", "he": "נוזלים בטמפ׳ החדר"], ["Br", "Hg"], ["H", "He", "Fe", "Na", "O", "Cl", "I"], .beginner),
            fam("efam_b_life", "CHONPS", ["en": "Elements of Life (CHONPS)", "pl": "Pierwiastki życia (CHONPS)", "de": "Elemente des Lebens", "es": "Elementos biogénicos", "fr": "Éléments du vivant", "he": "יסודות החיים"], ["C", "H", "O", "N", "P", "S"], ["Fe", "Au", "Pb", "Ne", "Cl", "Na"], .beginner),
            fam("efam_b_water", "H₂O", ["en": "Found in pure Water", "pl": "Składniki wody", "de": "Bestandteile von Wasser", "es": "Presentes en el agua", "fr": "Composants de l'eau", "he": "מרכיבי המים"], ["H", "O"], ["C", "N", "Na", "Cl", "S", "He"], .beginner),
            fam("efam_b_salt", "NaCl", ["en": "Found in Table Salt", "pl": "Składniki soli kuchennej", "de": "Bestandteile von Kochsalz", "es": "Presentes en la sal", "fr": "Composants du sel", "he": "מרכיבי מלח השולחן"], ["Na", "Cl"], ["K", "Br", "Ca", "O", "H", "S"], .beginner),
            fam("efam_b_air", "Air > 0.5%", ["en": "Main gases of dry Air", "pl": "Główne składniki powietrza", "de": "Hauptgase der Luft", "es": "Gases principales del aire", "fr": "Gaz principaux de l'air", "he": "הגזים העיקריים באוויר"], ["N", "O", "Ar"], ["He", "H", "Cl", "F", "Kr"], .beginner),
            fam("efam_b_first4", "Z = 1..4", ["en": "First 4 elements (Z ≤ 4)", "pl": "Pierwsze 4 pierwiastki", "de": "Erste 4 Elemente", "es": "Primeros 4 elementos", "fr": "4 premiers éléments", "he": "4 היסודות הראשונים"], ["H", "He", "Li", "Be"], ["B", "C", "N", "O", "Ne"], .beginner),
            fam("efam_b_one_letter", "1-Letter", ["en": "One-letter symbols", "pl": "Symbole jednoliterowe", "de": "Einbuchstabige Symbole", "es": "Símbolos de 1 letra", "fr": "Symboles à 1 lettre", "he": "סמלים של אות אחת"], ["H", "B", "C", "N", "O", "F", "P", "S", "K", "V", "Y", "I", "W", "U"], ["He", "Li", "Na", "Fe", "Au", "Cl"], .beginner),
            fam("efam_b_magnetic", "Ferromagn.", ["en": "Strongly magnetic metals", "pl": "Ferromagnetyki (Fe, Co, Ni)", "de": "Ferromagnetische Metalle", "es": "Metales ferromagnéticos", "fr": "Métaux ferromagnétiques", "he": "מתכות מגנטיות"], ["Fe", "Co", "Ni"], ["Cu", "Al", "Zn", "Ag", "Pb"], .beginner),
            fam("efam_b_battery", "Li / Co / Ni", ["en": "Li-ion battery metals", "pl": "Metale baterii Li-ion", "de": "Li-Ion-Batteriemetalle", "es": "Metales de baterías Li-ion", "fr": "Métaux des batteries Li-ion", "he": "מתכות בסוללות ליתיום"], ["Li", "Co", "Ni", "Mn"], ["Au", "Pt", "Hg", "Pb", "Bi"], .beginner),
            fam("efam_b_earth_crust", "O / Si / Al / Fe", ["en": "Top 4 Earth's crust", "pl": "Najczęstsze w skorupie Ziemi", "de": "Häufigste in Erdkruste", "es": "Más comunes en la corteza", "fr": "Plus abondants (croûte)", "he": "השכיחים בקרום כדור הארץ"], ["O", "Si", "Al", "Fe"], ["Au", "U", "He", "Ne", "Xe"], .beginner),

            // MARK: Easy (16): Chemical Groups
            fam("efam_e_alkali", "Group 1", ["en": "Alkali Metals", "pl": "Metale alkaliczne", "de": "Alkalimetalle", "es": "Metales alcalinos", "fr": "Métaux alcalins", "he": "מתכות אלקליות"], ["Li", "Na", "K", "Rb", "Cs", "Fr"], ["H", "Mg", "Ca", "Al", "Fe"], .easy),
            fam("efam_e_alkaline", "Group 2", ["en": "Alkaline Earth Metals", "pl": "Berylowce (Ziem alkal.)", "de": "Erdalkalimetalle", "es": "Alcalinotérreos", "fr": "Alcalino-terreux", "he": "מתכות אלקליות עפרוריות"], ["Be", "Mg", "Ca", "Sr", "Ba", "Ra"], ["Li", "Na", "Al", "Fe", "Zn"], .easy),
            fam("efam_e_halogens", "Group 17", ["en": "Halogens", "pl": "Halogeny (Fluorowce)", "de": "Halogene", "es": "Halógenos", "fr": "Halogènes", "he": "הלוגנים"], ["F", "Cl", "Br", "I", "At"], ["O", "N", "Ne", "Ar", "S", "P"], .easy),
            fam("efam_e_chalcogens", "Group 16", ["en": "Oxygen Group (Chalcogens)", "pl": "Tlenowce", "de": "Chalkogene", "es": "Anfígenos (Grupo del O)", "fr": "Chalcogènes", "he": "משפחת החמצן"], ["O", "S", "Se", "Te", "Po"], ["N", "F", "Cl", "C", "P"], .easy),
            fam("efam_e_pnictogens", "Group 15", ["en": "Nitrogen Group", "pl": "Azotowce", "de": "Stickstoffgruppe", "es": "Grupo del nitrógeno", "fr": "Pnictogènes", "he": "משפחת החנקן"], ["N", "P", "As", "Sb", "Bi"], ["O", "S", "C", "Si", "F"], .easy),
            fam("efam_e_carbon_grp", "Group 14", ["en": "Carbon Group", "pl": "Węglowce", "de": "Kohlenstoffgruppe", "es": "Grupo del carbono", "fr": "Cristallogènes", "he": "משפחת הפחמן"], ["C", "Si", "Ge", "Sn", "Pb"], ["N", "P", "B", "Al", "O"], .easy),
            fam("efam_e_boron_grp", "Group 13", ["en": "Boron Group", "pl": "Borowce", "de": "Borgruppe", "es": "Grupo del boro", "fr": "Groupe du bore", "he": "משפחת הבור"], ["B", "Al", "Ga", "In", "Tl"], ["C", "Si", "Mg", "Ca", "Zn"], .easy),
            fam("efam_e_diatomic", "X₂ Molecules", ["en": "Diatomic Elements", "pl": "Cząsteczki dwuatomowe", "de": "Zweiatomige Elemente", "es": "Elementos diatómicos", "fr": "Éléments diatomiques", "he": "יסודות דו-אטומיים"], ["H", "N", "O", "F", "Cl", "Br", "I"], ["He", "Ne", "Ar", "C", "S"], .easy),
            fam("efam_e_bronze", "Cu + Sn", ["en": "Metals in Bronze", "pl": "Metale w brązie", "de": "Metalle in Bronze", "es": "Metales del bronce", "fr": "Métaux du bronze", "he": "מתכות בארד (ברונזה)"], ["Cu", "Sn"], ["Fe", "Au", "Mg", "Ti", "Hg"], .easy),
            fam("efam_e_brass", "Cu + Zn", ["en": "Metals in Brass", "pl": "Metale w mosiądzu", "de": "Metalle in Messing", "es": "Metales del latón", "fr": "Métaux du laiton", "he": "מתכות בפליז"], ["Cu", "Zn"], ["Fe", "Al", "Pb", "Au", "Na"], .easy),
            fam("efam_e_steel", "Fe + C + Cr", ["en": "Key in Stainless Steel", "pl": "W stali nierdzewnej", "de": "In Edelstahl", "es": "En acero inoxidable", "fr": "Dans l'acier inoxydable", "he": "בפלדת אל-חלד"], ["Fe", "C", "Cr", "Ni"], ["Na", "Ca", "He", "Hg", "Au"], .easy),
            fam("efam_e_semicond", "Si / Ge / Ga", ["en": "Classic Semiconductors", "pl": "Półprzewodniki", "de": "Halbleiter-Elemente", "es": "Semiconductores", "fr": "Semi-conducteurs", "he": "מוליכים למחצה"], ["Si", "Ge", "Ga", "As"], ["Fe", "Au", "Ne", "Na", "He"], .easy),
            fam("efam_e_period2", "Period 2", ["en": "Period 2 Elements", "pl": "Pierwiastki 2. okresu", "de": "Elemente der 2. Periode", "es": "Elementos del período 2", "fr": "Éléments de période 2", "he": "שורה 2 בטבלה"], ["Li", "Be", "B", "C", "N", "O", "F", "Ne"], ["H", "He", "Na", "Mg", "Si", "Cl"], .easy),
            fam("efam_e_period3", "Period 3", ["en": "Period 3 Elements", "pl": "Pierwiastki 3. okresu", "de": "Elemente der 3. Periode", "es": "Elementos del período 3", "fr": "Éléments de période 3", "he": "שורה 3 בטבלה"], ["Na", "Mg", "Al", "Si", "P", "S", "Cl", "Ar"], ["Li", "C", "N", "O", "K", "Ca"], .easy),
            fam("efam_e_vitamins_bio", "Body Minerals", ["en": "Essential Bone & Blood", "pl": "Ważne dla kości i krwi", "de": "Für Knochen & Blut", "es": "Esenciales (huesos/sangre)", "fr": "Os et sang essentiels", "he": "מינרלים חיוניים לגוף"], ["Ca", "P", "Fe", "Mg", "K"], ["Hg", "Pb", "Cd", "Ar", "Ne"], .easy),
            fam("efam_e_lights", "Neon Signs", ["en": "Used in Light Bulbs / Signs", "pl": "W żarówkach i neonach", "de": "In Lampen & Leuchtreklame", "es": "En lámparas y neones", "fr": "Dans ampoules et néons", "he": "בנורות ובשלטי ניאון"], ["W", "Ne", "Ar", "Kr", "Xe"], ["Fe", "Pb", "Li", "B", "P"], .easy),

            // MARK: Medium (16): Transition, Metalloids, Post-Transition
            fam("efam_m_metalloids", "Metalloids", ["en": "Metalloids (Semimetals)", "pl": "Półmetale (Metaloidy)", "de": "Halbmetalle", "es": "Metaloides", "fr": "Métalloïdes", "he": "מטלואידים"], ["B", "Si", "Ge", "As", "Sb", "Te"], ["Al", "C", "Fe", "Pb", "Sn", "S"], .medium),
            fam("efam_m_transition", "d-Block", ["en": "Transition Metals", "pl": "Metale przejściowe", "de": "Übergangsmetalle", "es": "Metales de transición", "fr": "Métaux de transition", "he": "מתכות מעבר"], ["Sc", "Ti", "V", "Cr", "Mn", "Fe", "Co", "Ni", "Cu", "Zn", "Ag", "Pt", "Au", "Hg", "W"], ["Na", "Ca", "Al", "Pb", "Sn", "C"], .medium),
            fam("efam_m_post_trans", "Post-Trans.", ["en": "Post-Transition Metals", "pl": "Metale bloku p", "de": "Nachübergangsmetalle", "es": "Metales postransicionales", "fr": "Métaux pauvres", "he": "מתכות לאחר מעבר"], ["Al", "Ga", "In", "Sn", "Tl", "Pb", "Bi"], ["Fe", "Cu", "Zn", "Si", "Ge", "Na"], .medium),
            fam("efam_m_platinum", "Pt Group", ["en": "Platinum-Group Metals", "pl": "Platynowce", "de": "Platinmetalle", "es": "Grupo del platino", "fr": "Métaux du platine", "he": "קבוצת הפלטינה"], ["Ru", "Rh", "Pd", "Os", "Ir", "Pt"], ["Au", "Ag", "Cu", "Fe", "Ni"], .medium),
            fam("efam_m_1_row_trans", "3d Metals", ["en": "Period 4 Transition Metals", "pl": "Metale przejściowe 4. okresu", "de": "3d-Übergangsmetalle", "es": "Metales 3d (Período 4)", "fr": "Métaux 3d (Période 4)", "he": "מתכות מעבר בשורה 4"], ["Sc", "Ti", "V", "Cr", "Mn", "Fe", "Co", "Ni", "Cu", "Zn"], ["Ag", "Au", "Pt", "Hg", "Mo"], .medium),
            fam("efam_m_colored_flame", "Fireworks", ["en": "Firework Colorants", "pl": "Barwiące płomień", "de": "Flammenfärbung (Feuerwerk)", "es": "Colorantes en pirotecnia", "fr": "Colorants de feux d'artifice", "he": "צובעי להבה בזיקוקים"], ["Sr", "Ba", "Cu", "Na", "K"], ["He", "Ne", "N", "Ar", "Kr"], .medium),
            fam("efam_m_toxic_heavy", "Hg / Pb / Cd", ["en": "Toxic Heavy Metals", "pl": "Toksyczne metale ciężkie", "de": "Toxische Schwermetalle", "es": "Metales pesados tóxicos", "fr": "Métaux lourds toxiques", "he": "מתכות כבדות רעילות"], ["Hg", "Pb", "Cd", "Tl"], ["Ca", "Mg", "Zn", "Fe", "K"], .medium),
            fam("efam_m_allotropes", "C / S / P", ["en": "Famous Allotrope Formers", "pl": "Tworzące znane alotropy", "de": "Bekannte Allotrope (C, S, P)", "es": "Famosos por alótropos", "fr": "Allotropes célèbres", "he": "יוצרי אלוטרופים מוכרים"], ["C", "P", "S", "O", "Sn"], ["He", "Ne", "Ar", "Na", "K"], .medium),
            fam("efam_m_superconduct", "Nb / Ti", ["en": "Cryo & MRI Alloys", "pl": "Nadprzewodniki (MRI)", "de": "Supraleiter-Legierungen", "es": "Aleaciones superconductoras", "fr": "Alliages supraconducteurs", "he": "מוליכי-על במגנטים"], ["Nb", "Ti", "He"], ["Na", "Cl", "Br", "K", "Rb"], .medium),
            fam("efam_m_high_melt", "High Melt", ["en": "Ultra-High Melting Point", "pl": "Bardzo wysoka temp. topnienia", "de": "Extrem hoher Schmelzpunkt", "es": "Punto de fusión extremo", "fr": "Point de fusion très élevé", "he": "נקודת התכה גבוהה מאוד"], ["W", "Re", "Os", "Ta", "Mo", "C"], ["Hg", "Ga", "Cs", "Na", "K"], .medium),
            fam("efam_m_low_melt", "Melts < 40°C", ["en": "Melts near hand warmth", "pl": "Topi się w dłoni (< 40°C)", "de": "Schmilzt nahe Handwärme", "es": "Se funde cerca de 30°C", "fr": "Fond vers 30°C", "he": "ניתך בקרבת חום הגוף"], ["Ga", "Cs", "Fr", "Hg", "Rb"], ["W", "Fe", "Ti", "Pt", "Cu"], .medium),
            fam("efam_m_soft_cut", "Knife Cut", ["en": "Soft enough to cut with knife", "pl": "Miękkie (kroją się nożem)", "de": "Mit Messer schneidbar", "es": "Cortables con cuchillo", "fr": "Coupables au couteau", "he": "מתכות רכות הנחתכות בסכין"], ["Li", "Na", "K", "Rb", "Cs"], ["W", "Ti", "Cr", "Fe", "Os"], .medium),
            fam("efam_m_s_block", "s-Block", ["en": "s-Block Elements", "pl": "Blok s", "de": "s-Block-Elemente", "es": "Elementos del bloque s", "fr": "Éléments du bloc s", "he": "בלוק s"], ["H", "He", "Li", "Be", "Na", "Mg", "K", "Ca", "Rb", "Sr", "Cs", "Ba"], ["C", "N", "O", "Fe", "Al", "Si"], .medium),
            fam("efam_m_p_block", "p-Block", ["en": "p-Block Elements", "pl": "Blok p", "de": "p-Block-Elemente", "es": "Elementos del bloque p", "fr": "Éléments du bloc p", "he": "בלוק p"], ["B", "C", "N", "O", "F", "Ne", "Al", "Si", "P", "S", "Cl", "Ar", "Pb"], ["Fe", "Cu", "Na", "Ca", "Ti", "U"], .medium),
            fam("efam_m_z_1_10", "Z = 1..10", ["en": "Atomic numbers 1–10", "pl": "Liczba atomowa 1–10", "de": "Ordnungszahl 1–10", "es": "Número atómico 1–10", "fr": "Numéro atomique 1–10", "he": "מספר אטומי 1–10"], ["H", "He", "Li", "Be", "B", "C", "N", "O", "F", "Ne"], ["Na", "Mg", "Al", "Si", "Cl", "Ar"], .medium),
            fam("efam_m_z_11_20", "Z = 11..20", ["en": "Atomic numbers 11–20", "pl": "Liczba atomowa 11–20", "de": "Ordnungszahl 11–20", "es": "Número atómico 11–20", "fr": "Numéro atomique 11–20", "he": "מספר אטומי 11–20"], ["Na", "Mg", "Al", "Si", "P", "S", "Cl", "Ar", "K", "Ca"], ["Li", "C", "Fe", "Cu", "Zn", "Br"], .medium),

            // MARK: Hard (16): Radioactive, Lanthanides, Actinides, Nuclear
            fam("efam_h_radioactive", "Radioactive", ["en": "All isotopes Radioactive", "pl": "Wszystkie izotopy promieniotw.", "de": "Alle Isotope radioaktiv", "es": "Todos isótopos radiactivos", "fr": "Tous isotopes radioactifs", "he": "רדיואקטיביים לחלוטין"], ["Tc", "Pm", "Po", "At", "Rn", "Fr", "Ra", "Ac", "Th", "Pa", "U", "Pu"], ["Fe", "Au", "Pb", "Ag", "Cu", "Bi"], .hard),
            fam("efam_h_lanthanides", "Lanthanides", ["en": "Lanthanides (Rare Earths)", "pl": "Lantanowce", "de": "Lanthanoide", "es": "Lantánidos", "fr": "Lanthanides", "he": "לנתנידים"], ["La", "Ce", "Pr", "Nd", "Pm", "Sm", "Eu", "Gd", "Tb", "Dy", "Ho", "Er", "Tm", "Yb", "Lu"], ["U", "Th", "Pu", "Ti", "Zr", "Hf"], .hard),
            fam("efam_h_actinides", "Actinides", ["en": "Actinides", "pl": "Aktynowce", "de": "Actinoide", "es": "Actínidos", "fr": "Actinides", "he": "אקטינידים"], ["Ac", "Th", "Pa", "U", "Np", "Pu", "Am", "Cm", "Bk", "Cf", "Es", "Fm", "Md", "No", "Lr"], ["La", "Nd", "Sm", "Eu", "Gd", "Pb"], .hard),
            fam("efam_h_transuranic", "Z > 92", ["en": "Transuranic Elements (Z > 92)", "pl": "Pierwiastki transuranowe", "de": "Transurane (Z > 92)", "es": "Transuránidos (Z > 92)", "fr": "Transuraniens (Z > 92)", "he": "יסודות טרנס-אורניים"], ["Np", "Pu", "Am", "Cm", "Bk", "Cf", "Es", "Fm", "Md", "No", "Lr"], ["U", "Th", "Ra", "Rn", "Pb", "Au"], .hard),
            fam("efam_h_no_stable_light", "Z < 83 Radio", ["en": "Radioactive below Bismuth", "pl": "Promieniotwórcze przed Bi", "de": "Radioaktiv vor Bismut", "es": "Radiactivos con Z < 83", "fr": "Radioactifs sous Bi", "he": "רדיואקטיביים מתחת לביסמוט"], ["Tc", "Pm"], ["Mo", "Ru", "Nd", "Sm", "Pb", "W"], .hard),
            fam("efam_h_nuclear_fuel", "U / Pu / Th", ["en": "Nuclear Fission Fuels", "pl": "Paliwa jądrowe", "de": "Kernbrennstoffe", "es": "Combustibles nucleares", "fr": "Combustibles nucléaires", "he": "דלקים גרעיניים"], ["U", "Pu", "Th"], ["Fe", "Li", "C", "Pb", "Au"], .hard),
            fam("efam_h_mag_rare_earth", "Nd / Sm / Dy", ["en": "Strongest Magnet Rare Earths", "pl": "Metale magnesów (REE)", "de": "Seltene Erden in Magneten", "es": "Tierras raras en imanes", "fr": "Terres rares des aimants", "he": "עפרות נדירות במגנטים"], ["Nd", "Sm", "Dy", "Pr"], ["He", "Ne", "Na", "Ca", "Mg"], .hard),
            fam("efam_h_4d_metals", "4d Metals", ["en": "Period 5 Transition Metals", "pl": "Metale przejściowe 5. okresu", "de": "4d-Übergangsmetalle", "es": "Metales 4d (Período 5)", "fr": "Métaux 4d (Période 5)", "he": "מתכות מעבר בשורה 5"], ["Y", "Zr", "Nb", "Mo", "Tc", "Ru", "Rh", "Pd", "Ag", "Cd"], ["Fe", "Cu", "Zn", "Au", "Pt", "W"], .hard),
            fam("efam_h_5d_metals", "5d Metals", ["en": "Period 6 Transition Metals", "pl": "Metale przejściowe 6. okresu", "de": "5d-Übergangsmetalle", "es": "Metales 5d (Período 6)", "fr": "Métaux 5d (Période 6)", "he": "מתכות מעבר בשורה 6"], ["Hf", "Ta", "W", "Re", "Os", "Ir", "Pt", "Au", "Hg"], ["Fe", "Ni", "Ag", "Mo", "Zr", "Pd"], .hard),
            fam("efam_h_group4", "Group 4", ["en": "Titanium Group (Group 4)", "pl": "Tytanowce (Grupa 4)", "de": "Titangruppe (Gruppe 4)", "es": "Grupo del titanio (Grupo 4)", "fr": "Groupe 4 (Titane)", "he": "קבוצה 4 (טיטניום)"], ["Ti", "Zr", "Hf", "Rf"], ["V", "Cr", "Fe", "Sn", "Pb"], .hard),
            fam("efam_h_group6", "Group 6", ["en": "Chromium Group (Group 6)", "pl": "Chromowce (Grupa 6)", "de": "Chromgruppe (Gruppe 6)", "es": "Grupo del cromo (Grupo 6)", "fr": "Groupe 6 (Chrome)", "he": "קבוצה 6 (כרום)"], ["Cr", "Mo", "W", "Sg"], ["Mn", "Fe", "Ti", "V", "Co"], .hard),
            fam("efam_h_group10", "Group 10", ["en": "Nickel Group (Group 10)", "pl": "Niklowce (Grupa 10)", "de": "Nickelgruppe (Gruppe 10)", "es": "Grupo del níquel (Grupo 10)", "fr": "Groupe 10 (Nickel)", "he": "קבוצה 10 (ניקל)"], ["Ni", "Pd", "Pt", "Ds"], ["Co", "Rh", "Ir", "Cu", "Ag"], .hard),
            fam("efam_h_group12", "Group 12", ["en": "Zinc Group (Group 12)", "pl": "Cynkowce (Grupa 12)", "de": "Zinkgruppe (Gruppe 12)", "es": "Grupo del zinc (Grupo 12)", "fr": "Groupe 12 (Zinc)", "he": "קבוצה 12 (אבץ)"], ["Zn", "Cd", "Hg", "Cn"], ["Cu", "Ag", "Au", "Pb", "Sn"], .hard),
            fam("efam_h_catalysts", "Cat. Conv.", ["en": "Catalytic Converter Metals", "pl": "Metale w katalizatorach", "de": "Katalysator-Metalle", "es": "Metales en catalizadores", "fr": "Métaux des catalyseurs", "he": "מתכות בממיר קטליטי"], ["Pt", "Pd", "Rh"], ["Pb", "Hg", "Na", "Ca", "K"], .hard),
            fam("efam_h_solar_cell", "Solar Panels", ["en": "Photovoltaic Absorbers", "pl": "W ogniwach fotowoltaicznych", "de": "In Solarzellen", "es": "En células solares", "fr": "Dans panneaux solaires", "he": "בתאים סולאריים"], ["Si", "Cd", "Te", "Ga", "In"], ["Ar", "Ne", "Xe", "Fr", "Ra"], .hard),
            fam("efam_h_semimetals_p5", "Sb / Te", ["en": "Period 5 Metalloids", "pl": "Półmetale 5. okresu", "de": "Halbmetalle der 5. Periode", "es": "Metaloides del período 5", "fr": "Métalloïdes de période 5", "he": "מטלואידים בשורה 5"], ["Sb", "Te"], ["Sn", "In", "I", "Xe", "Ge", "As"], .hard),

            // MARK: Ultimate (16): Latin symbols, Scientists, Places, Astronomy, Synthetic
            fam("efam_u_latin", "Latin Sym.", ["en": "Non-English Symbol Roots", "pl": "Symbole z łaciny/niem.", "de": "Lateinische/Alt-Symbole", "es": "Símbolos de raíz latina", "fr": "Symboles d'origine latine", "he": "סמלים ממקור לטיני"], ["Na", "K", "Fe", "Cu", "Ag", "Sn", "Sb", "W", "Au", "Hg", "Pb"], ["Al", "Ca", "Zn", "Mg", "Ni", "Co"], .ultimate),
            fam("efam_u_scientists", "Scientists", ["en": "Named after Scientists", "pl": "Nazwane od naukowców", "de": "Nach Forschern benannt", "es": "En honor a científicos", "fr": "Nommés d'après des savants", "he": "על שם מדענים"], ["Cm", "Es", "Fm", "Md", "No", "Lr", "Rf", "Bh", "Mt", "Rg", "Cn"], ["Am", "Eu", "Fr", "Ge", "Ru", "Th"], .ultimate),
            fam("efam_u_places", "Places", ["en": "Named after Places", "pl": "Nazwane od miejsc/krajów", "de": "Nach Orten benannt", "es": "Nombrados por lugares", "fr": "Nommés d'après des lieux", "he": "על שם מקומות וארצות"], ["Fr", "Ga", "Ge", "Po", "Ru", "Am", "Eu", "Cf", "Bk", "Db", "Hs", "Ds"], ["Es", "Fm", "Cm", "Md", "U", "Hg"], .ultimate),
            fam("efam_u_astronomy", "Planets/Sun", ["en": "Named after Celestial Bodies", "pl": "Nazwy planet i gwiazd", "de": "Nach Himmelskörpern", "es": "Nombres astronómicos", "fr": "Noms d'astres célestes", "he": "על שם גרמי שמיים"], ["He", "Se", "Te", "Ce", "U", "Np", "Pu", "Pd"], ["Fe", "Au", "Cu", "Na", "Cl", "Si"], .ultimate),
            fam("efam_u_myth", "Mythology", ["en": "Named from Mythology", "pl": "Nazwy z mitologii", "de": "Aus der Mythologie", "es": "De la mitología", "fr": "De la mythologie", "he": "מהמיתולוגיה"], ["Ti", "V", "Pm", "Ta", "Nb", "Th", "Ir"], ["C", "H", "O", "N", "Fe", "Zn"], .ultimate),
            fam("efam_u_superheavy", "Z ≥ 104", ["en": "Superheavy (Z ≥ 104)", "pl": "Superciężkie (Z ≥ 104)", "de": "Superschwere (Z ≥ 104)", "es": "Superpesados (Z ≥ 104)", "fr": "Superlourds (Z ≥ 104)", "he": "על-כבדים (Z ≥ 104)"], ["Rf", "Db", "Sg", "Bh", "Hs", "Mt", "Ds", "Rg", "Cn"], ["U", "Pu", "Th", "Ra", "Bi", "Pb"], .ultimate),
            fam("efam_u_curie_marie", "Disc. Curie", ["en": "Discovered by M. & P. Curie", "pl": "Odkryte przez Marię Curie", "de": "Entdeckt von M. & P. Curie", "es": "Descubiertos por los Curie", "fr": "Découverts par les Curie", "he": "התגלו בידי מארי ופייר קירי"], ["Po", "Ra"], ["U", "Th", "Pu", "Ac", "Rn", "At"], .ultimate),
            fam("efam_u_synthesized", "First Synth.", ["en": "Synthesized before Nature", "pl": "Najpierw stworzone w lab.", "de": "Zuerst künstlich erzeugt", "es": "Sintetizados en laboratorio", "fr": "Synthétisés d'abord", "he": "סונתזו לראשונה במעבדה"], ["Tc", "Pm", "At", "Np", "Pu", "Am", "Cm", "Es", "Fm"], ["Au", "Ag", "Cu", "Fe", "Pb", "S"], .ultimate),
            fam("efam_u_ytterby", "Ytterby", ["en": "Named after Ytterby mine", "pl": "Od kopalni Ytterby", "de": "Nach Grube Ytterby", "es": "Por la mina Ytterby", "fr": "De la mine d'Ytterby", "he": "על שם המכרה איטרבי"], ["Y", "Yb", "Tb", "Er"], ["La", "Ce", "Pr", "Nd", "Sm", "Eu"], .ultimate),
            fam("efam_u_colors_greek", "Color Names", ["en": "Named after Colors", "pl": "Nazwy pochodzące od barw", "de": "Nach Farben benannt", "es": "Nombrados por colores", "fr": "Nommés par des couleurs", "he": "שמקור שמם בצבעים"], ["Cr", "Cl", "I", "In", "Tl", "Rb", "Cs", "Rh"], ["H", "O", "N", "Fe", "Ag", "Li"], .ultimate),
            fam("efam_u_single_stable", "Mononuclidic", ["en": "Only 1 stable isotope", "pl": "Jeden trwały izotop", "de": "Reinelemente (1 stabil)", "es": "Un solo isótopo estable", "fr": "Un seul isotope stable", "he": "איזוטופ יציב יחיד"], ["Be", "F", "Na", "Al", "P", "Sc", "Mn", "Co", "As", "Y", "Nb", "Rh", "I", "Cs", "Au", "Bi"], ["C", "H", "O", "Fe", "Cl", "Cu"], .ultimate),
            fam("efam_u_noble_7", "Period 7 End", ["en": "Period 7 (Z = 87..118)", "pl": "Pierwiastki 7. okresu", "de": "Elemente der 7. Periode", "es": "Elementos del período 7", "fr": "Éléments de période 7", "he": "שורה 7 בטבלה"], ["Fr", "Ra", "Ac", "Th", "U", "Pu", "Rf", "Cn"], ["Cs", "Ba", "La", "Bi", "Po", "Rn"], .ultimate),
            fam("efam_u_period6", "Period 6", ["en": "Period 6 Elements", "pl": "Pierwiastki 6. okresu", "de": "Elemente der 6. Periode", "es": "Elementos del período 6", "fr": "Éléments de période 6", "he": "שורה 6 בטבלה"], ["Cs", "Ba", "W", "Pt", "Au", "Hg", "Pb", "Bi", "Rn"], ["Ag", "Sn", "I", "U", "Th", "Ra"], .ultimate),
            fam("efam_u_halogens_solid", "Solid Hal.", ["en": "Solid Halogens (25°C)", "pl": "Stałe halogeny (25°C)", "de": "Feste Halogene (25°C)", "es": "Halógenos sólidos (25°C)", "fr": "Halogènes solides (25°C)", "he": "הלוגנים מוצקים בטמפ׳ החדר"], ["I", "At"], ["F", "Cl", "Br", "He", "Ne"], .ultimate),
            fam("efam_u_period1_6_alk", "Flame Violet", ["en": "Alkali above Z > 30", "pl": "Ciężkie alkaliczne (Z > 30)", "de": "Schwere Alkalimetalle", "es": "Alcalinos pesados (Z > 30)", "fr": "Alcalins lourds (Z > 30)", "he": "אלקליות כבדות (Z > 30)"], ["Rb", "Cs", "Fr"], ["Li", "Na", "K", "Ba", "Sr"], .ultimate),
            fam("efam_u_scandium", "Group 3", ["en": "Group 3 Elements", "pl": "Skandowce (Grupa 3)", "de": "Scandiumgruppe (Gruppe 3)", "es": "Grupo del escandio", "fr": "Groupe 3 (Scandium)", "he": "קבוצה 3 (סקנדיום)"], ["Sc", "Y", "La", "Ac"], ["Ti", "Zr", "V", "Nb", "Al"], .ultimate),

            // MARK: Godlike (16): Symbol-Only Identification + Period/Group Logic
            fam("efam_g_sym_alkali", "Grp 1 Sym.", ["en": "Alkali Metals (Symbols)", "pl": "Metale alkaliczne (Symbole)", "de": "Alkalimetalle (Symbole)", "es": "Metales alcalinos (Símbolos)", "fr": "Métaux alcalins (Symboles)", "he": "מתכות אלקליות (סמלים)"], ["Li", "Na", "K", "Rb", "Cs", "Fr"], ["Be", "Mg", "Ca", "Ga", "Ag"], symOnly: true, .godlike),
            fam("efam_g_sym_alkaline", "Grp 2 Sym.", ["en": "Alkaline Earth (Symbols)", "pl": "Berylowce (Symbole)", "de": "Erdalkalimetalle (Symbole)", "es": "Alcalinotérreos (Símbolos)", "fr": "Alcalino-terreux (Symboles)", "he": "אלקליות עפרוריות (סמלים)"], ["Be", "Mg", "Ca", "Sr", "Ba", "Ra"], ["Li", "K", "B", "Al", "Zn"], symOnly: true, .godlike),
            fam("efam_g_sym_halogens", "Grp 17 Sym.", ["en": "Halogens (Symbols)", "pl": "Halogeny (Symbole)", "de": "Halogene (Symbole)", "es": "Halógenos (Símbolos)", "fr": "Halogènes (Symboles)", "he": "הלוגנים (סמלים)"], ["F", "Cl", "Br", "I", "At"], ["He", "Ne", "S", "P", "Se"], symOnly: true, .godlike),
            fam("efam_g_sym_noble", "Grp 18 Sym.", ["en": "Noble Gases (Symbols)", "pl": "Gazy szlachetne (Symbole)", "de": "Edelgase (Symbole)", "es": "Gases nobles (Símbolos)", "fr": "Gaz nobles (Symboles)", "he": "גזים אצילים (סמלים)"], ["He", "Ne", "Ar", "Kr", "Xe", "Rn"], ["H", "F", "Cl", "N", "O", "As"], symOnly: true, .godlike),
            fam("efam_g_sym_metalloids", "Semi Sym.", ["en": "Metalloids (Symbols)", "pl": "Półmetale (Symbole)", "de": "Halbmetalle (Symbole)", "es": "Metaloides (Símbolos)", "fr": "Métalloïdes (Symboles)", "he": "מטלואידים (סמלים)"], ["B", "Si", "Ge", "As", "Sb", "Te"], ["Al", "Ga", "Sn", "Bi", "Se"], symOnly: true, .godlike),
            fam("efam_g_sym_chalcogen", "Grp 16 Sym.", ["en": "Chalcogens (Symbols)", "pl": "Tlenowce (Symbole)", "de": "Chalkogene (Symbole)", "es": "Anfígenos (Símbolos)", "fr": "Chalcogènes (Symboles)", "he": "משפחת החמצן (סמלים)"], ["O", "S", "Se", "Te", "Po"], ["N", "P", "As", "Br", "F"], symOnly: true, .godlike),
            fam("efam_g_sym_pnictogen", "Grp 15 Sym.", ["en": "Nitrogen Group (Symbols)", "pl": "Azotowce (Symbole)", "de": "Stickstoffgruppe (Symbole)", "es": "Grupo del N (Símbolos)", "fr": "Pnictogènes (Symboles)", "he": "משפחת החנקן (סמלים)"], ["N", "P", "As", "Sb", "Bi"], ["C", "Si", "S", "Se", "Pb"], symOnly: true, .godlike),
            fam("efam_g_sym_carbon", "Grp 14 Sym.", ["en": "Carbon Group (Symbols)", "pl": "Węglowce (Symbole)", "de": "Kohlenstoffgr. (Symbole)", "es": "Grupo del C (Símbolos)", "fr": "Groupe du C (Symboles)", "he": "משפחת הפחמן (סמלים)"], ["C", "Si", "Ge", "Sn", "Pb"], ["N", "B", "Al", "Sb", "Bi"], symOnly: true, .godlike),
            fam("efam_g_sym_lanth", "4f Sym.", ["en": "Lanthanides (Symbols)", "pl": "Lantanowce (Symbole)", "de": "Lanthanoide (Symbole)", "es": "Lantánidos (Símbolos)", "fr": "Lanthanides (Symboles)", "he": "לנתנידים (סמלים)"], ["La", "Ce", "Pr", "Nd", "Pm", "Sm", "Eu", "Gd", "Tb", "Dy", "Ho", "Er", "Tm", "Yb", "Lu"], ["Ac", "Th", "Pa", "U", "Pu", "Am"], symOnly: true, .godlike),
            fam("efam_g_sym_actin", "5f Sym.", ["en": "Actinides (Symbols)", "pl": "Aktynowce (Symbole)", "de": "Actinoide (Symbole)", "es": "Actínidos (Símbolos)", "fr": "Actinides (Symboles)", "he": "אקטינידים (סמלים)"], ["Ac", "Th", "Pa", "U", "Np", "Pu", "Am", "Cm", "Bk", "Cf", "Es", "Fm", "Md", "No", "Lr"], ["La", "Ce", "Nd", "Eu", "Gd", "Yb"], symOnly: true, .godlike),
            fam("efam_g_sym_transuran", "Z > 92 Sym.", ["en": "Transuranic (Symbols)", "pl": "Transuranowce (Symbole)", "de": "Transurane (Symbole)", "es": "Transuránidos (Símbolos)", "fr": "Transuraniens (Symboles)", "he": "טרנס-אורניים (סמלים)"], ["Np", "Pu", "Am", "Cm", "Bk", "Cf", "Rf", "Db", "Sg", "Bh"], ["U", "Th", "Pa", "Ra", "Ac", "Rn"], symOnly: true, .godlike),
            fam("efam_g_sym_latin", "Latin Sym.", ["en": "Latin-Root Symbols", "pl": "Symbole łacińskie", "de": "Lateinische Symbole", "es": "Símbolos latinos", "fr": "Symboles latins", "he": "סמלים לטיניים"], ["Na", "K", "Fe", "Cu", "Ag", "Sn", "Sb", "Au", "Hg", "Pb", "W"], ["Al", "Mg", "Ca", "Zn", "Cr", "Pt"], symOnly: true, .godlike),
            fam("efam_g_sym_pt_grp", "Pt-Grp Sym.", ["en": "Platinum Group (Symbols)", "pl": "Platynowce (Symbole)", "de": "Platinmetalle (Symbole)", "es": "Grupo del Pt (Símbolos)", "fr": "Groupe du Pt (Symboles)", "he": "קבוצת הפלטינה (סמלים)"], ["Ru", "Rh", "Pd", "Os", "Ir", "Pt"], ["Au", "Ag", "Cu", "Mo", "W", "Ta"], symOnly: true, .godlike),
            fam("efam_g_sym_post_tr", "p-Metal Sym.", ["en": "Post-Transition (Symbols)", "pl": "Metale bloku p (Symbole)", "de": "Nachübergang (Symbole)", "es": "Postransicionales (Símb.)", "fr": "Métaux pauvres (Symboles)", "he": "מתכות בלוק p (סמלים)"], ["Al", "Ga", "In", "Sn", "Tl", "Pb", "Bi"], ["Ge", "As", "Sb", "Zn", "Cd", "Hg"], symOnly: true, .godlike),
            fam("efam_g_sym_nonmetals", "Nonm. Sym.", ["en": "Nonmetals (Symbols)", "pl": "Niemetale (Symbole)", "de": "Nichtmetalle (Symbole)", "es": "No metales (Símbolos)", "fr": "Non-métaux (Symboles)", "he": "אל-מתכות (סמלים)"], ["H", "C", "N", "O", "P", "S", "Se", "F", "Cl", "Br", "I"], ["Si", "Ge", "As", "Te", "Li", "Mg"], symOnly: true, .godlike),
            fam("efam_g_sym_coinage", "Grp 11 Sym.", ["en": "Group 11 (Symbols)", "pl": "Grupa 11 (Symbole)", "de": "Gruppe 11 (Symbole)", "es": "Grupo 11 (Símbolos)", "fr": "Groupe 11 (Symboles)", "he": "קבוצה 11 (סמלים)"], ["Cu", "Ag", "Au", "Rg"], ["Ni", "Pd", "Pt", "Zn", "Cd", "Hg"], symOnly: true, .godlike)
        ]
    }()

    func localizedElementFamilyTitle(for item: ElementFamilyItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.titles[lang] ?? item.titles["en"] ?? item.expression
    }

    func elementFamilyPool(for level: GameLevel) -> [ElementFamilyItem] {
        Self.elementFamilyStorage.filter { $0.level == level }
    }

    func generateElementFamilies(level: GameLevel, maxTime: Double) -> Question {
        let pool = elementFamilyPool(for: level)
        let item = pool.randomElement() ?? Self.elementFamilyStorage[0]
        return makeElementFamilyQuestion(from: item, maxTime: maxTime)
    }

    func makeElementFamilyQuestion(from item: ElementFamilyItem, maxTime: Double) -> Question {
        let validElements = allElements.filter { item.matchingSymbols.contains($0.symbol) }
        let nonMatchingElements = allElements.filter { !item.matchingSymbols.contains($0.symbol) }

        let maxGood = min(3, validElements.count)
        let desiredGood = maxGood >= 2 ? Int.random(in: 2...maxGood) : 1
        let chosenGood = Array(validElements.shuffled().prefix(desiredGood))

        let neededBad = 4 - chosenGood.count
        let preferredDecoys = nonMatchingElements.filter { item.decoySymbols.contains($0.symbol) }.shuffled()
        let extraDecoys = nonMatchingElements.filter { !item.decoySymbols.contains($0.symbol) }.shuffled()
        let chosenBad = Array((preferredDecoys + extraDecoys).prefix(neededBad))

        var combined: [(ElementInfo, Bool)] = chosenGood.map { ($0, true) } + chosenBad.map { ($0, false) }
        combined.shuffle()

        let options = combined.map { entry in
            item.useSymbolsOnly ? entry.0.symbol : localizedElementName(for: entry.0.name)
        }
        var correctIndices = Set<Int>()
        for (idx, entry) in combined.enumerated() where entry.1 {
            correctIndices.insert(idx)
        }

        return Question(
            itemKey: item.key,
            text: localizedElementFamilyTitle(for: item),
            subtext: NSLocalizedString("prompt_select_elements", comment: "Select all matching elements"),
            options: options,
            correctIndex: correctIndices.sorted().first ?? 0,
            maxTime: maxTime * 1.25,
            interactionMode: .multiSelect(correctIndices: correctIndices)
        )
    }
}
