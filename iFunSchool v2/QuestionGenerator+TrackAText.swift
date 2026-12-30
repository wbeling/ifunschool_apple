import Foundation

// MARK: - Track A (Pure Text & Memory) Data Structures

struct BinaryNumberItem {
    let key: String
    let expression: String
    let questionText: String
    let subtextKey: String
    let answer: String
    let distractors: [String]
    let level: GameLevel
}

struct CurrencyInfo {
    let iso: String
    let symbol: String
    let country: String
    let names: [String: String]
    let unitNames: [String: String]
    let unitGroup: String
    let level: GameLevel
    let cluster: String
}

struct GreekSymbolItem {
    let key: String
    let symbol: String
    let names: [String: String]
    let level: GameLevel
    let askForSymbol: Bool
    let promptKey: String
    let symbolDistractors: [String]
}

struct PhysicsItem {
    let key: String
    let expression: String
    let questionText: String
    let subtextKey: String
    let answer: String
    let localizedAnswers: [String: String]?
    let distractors: [String]
    let localizedDistractors: [String: [String]]?
    let level: GameLevel
}

struct PrimeDivisibilityItem {
    let key: String
    let expression: String
    let questionText: String
    let subtextKey: String
    let subtextArg: Int?
    let answer: String
    let distractors: [String]
    let level: GameLevel
}

extension QuestionGenerator {

    fileprivate func ltr(_ s: String) -> String {
        "\u{2066}\(s)\u{2069}"
    }

    // MARK: - 22. Binary & Hex Numbers (A1)

    var allBinaryNumberItems: [BinaryNumberItem] {
        Self.binaryNumberItemsStorage
    }

    private static let binaryNumberItemsStorage: [BinaryNumberItem] = {
        var items: [BinaryNumberItem] = []

        // Beginner (20): 4-bit binary -> decimal (0...15, curated 20 unique prompts)
        let beginnerValues = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]
        for (idx, val) in beginnerValues.enumerated() {
            let bin = String(val, radix: 2)
            let padded = String(repeating: "0", count: max(0, 4 - bin.count)) + bin
            let d1 = val ^ 1
            let d2 = val ^ 2
            let d3 = val ^ 4
            let d4 = min(15, val + 3)
            items.append(BinaryNumberItem(
                key: "bin_b_\(idx)",
                expression: "\(padded)₂",
                questionText: "\u{2066}\(padded)₂ = ?\u{2069}",
                subtextKey: "prompt_binary_to_dec",
                answer: "\(val)",
                distractors: ["\(d1)", "\(d2)", "\(d3)", "\(d4)", "\(max(0, val - 1))"],
                level: .beginner
            ))
        }
        // 4 extra common powers/patterns with explicit leading zeros / 5-bit intro
        let beginnerExtra = [16, 17, 18, 20]
        for (offset, val) in beginnerExtra.enumerated() {
            let bin = String(val, radix: 2)
            items.append(BinaryNumberItem(
                key: "bin_b_\(16 + offset)",
                expression: "\(bin)₂",
                questionText: "\u{2066}\(bin)₂ = ?\u{2069}",
                subtextKey: "prompt_binary_to_dec",
                answer: "\(val)",
                distractors: ["\(val ^ 1)", "\(val ^ 2)", "\(val - 4)", "\(val + 2)"],
                level: .beginner
            ))
        }

        // Easy (20): Decimal -> 4/5-bit binary & 5-bit binary -> decimal
        let easyDecToBin = [5, 6, 7, 9, 10, 11, 12, 13, 14, 15]
        for (idx, val) in easyDecToBin.enumerated() {
            let bin = String(val, radix: 2)
            let padded = String(repeating: "0", count: max(0, 4 - bin.count)) + bin
            let flip1 = String(val ^ 1, radix: 2)
            let flip2 = String(val ^ 2, radix: 2)
            let flip4 = String(val ^ 4, radix: 2)
            let pad = { (s: String) in String(repeating: "0", count: max(0, 4 - s.count)) + s }
            items.append(BinaryNumberItem(
                key: "bin_e_\(idx)",
                expression: "\(val) → ₂",
                questionText: "\u{2066}\(val) = ?₂\u{2069}",
                subtextKey: "prompt_dec_to_binary",
                answer: padded,
                distractors: [pad(flip1), pad(flip2), pad(flip4), String(padded.reversed())],
                level: .easy
            ))
        }
        let easyBinToDec = [19, 21, 22, 23, 24, 25, 26, 27, 29, 31]
        for (idx, val) in easyBinToDec.enumerated() {
            let bin = String(val, radix: 2)
            items.append(BinaryNumberItem(
                key: "bin_e_\(10 + idx)",
                expression: "\(bin)₂",
                questionText: "\u{2066}\(bin)₂ = ?\u{2069}",
                subtextKey: "prompt_binary_to_dec",
                answer: "\(val)",
                distractors: ["\(val ^ 1)", "\(val ^ 2)", "\(val ^ 8)", "\(val - 3)"],
                level: .easy
            ))
        }

        // Medium (20): 6-8 bit binary <-> decimal
        let mediumValues = [33, 37, 42, 45, 51, 58, 63, 64, 73, 85, 96, 100, 117, 128, 144, 170, 192, 205, 240, 255]
        for (idx, val) in mediumValues.enumerated() {
            let bin = String(val, radix: 2)
            if idx % 2 == 0 {
                items.append(BinaryNumberItem(
                    key: "bin_m_\(idx)",
                    expression: "\(bin)₂",
                    questionText: "\u{2066}\(bin)₂ = ?\u{2069}",
                    subtextKey: "prompt_binary_to_dec",
                    answer: "\(val)",
                    distractors: ["\(val ^ 1)", "\(val ^ 4)", "\(val ^ 16)", "\(val > 128 ? val / 2 : val * 2)"],
                    level: .medium
                ))
            } else {
                let flip1 = String(val ^ 1, radix: 2)
                let flip2 = String(val ^ 4, radix: 2)
                let flip3 = String(val ^ 8, radix: 2)
                let rev = String(bin.reversed())
                items.append(BinaryNumberItem(
                    key: "bin_m_\(idx)",
                    expression: "\(val) → ₂",
                    questionText: "\u{2066}\(val) = ?₂\u{2069}",
                    subtextKey: "prompt_dec_to_binary",
                    answer: bin,
                    distractors: [flip1, flip2, flip3, rev],
                    level: .medium
                ))
            }
        }

        // Hard (20): Hexadecimal <-> decimal
        let hardValues = [10, 15, 16, 26, 31, 42, 48, 58, 64, 79, 95, 106, 127, 128, 160, 175, 192, 200, 240, 255]
        for (idx, val) in hardValues.enumerated() {
            let hex = String(val, radix: 16).uppercased()
            if idx % 2 == 0 {
                items.append(BinaryNumberItem(
                    key: "bin_h_\(idx)",
                    expression: "0x\(hex)",
                    questionText: "\u{2066}0x\(hex) = ?\u{2069}",
                    subtextKey: "prompt_hex_convert",
                    answer: "\(val)",
                    distractors: ["\(val + 16)", "\(max(1, val - 16))", "\(val + 6)", "\(val - 2)"],
                    level: .hard
                ))
            } else {
                let d1 = "0x" + String(max(1, val - 16), radix: 16).uppercased()
                let d2 = "0x" + String(val + 16, radix: 16).uppercased()
                let d3 = "0x" + String(val ^ 1, radix: 16).uppercased()
                let d4 = "0x\(val)"
                items.append(BinaryNumberItem(
                    key: "bin_h_\(idx)",
                    expression: "\(val) → hex",
                    questionText: "\u{2066}\(val) = 0x?\u{2069}",
                    subtextKey: "prompt_hex_convert",
                    answer: "0x\(hex)",
                    distractors: [d1, d2, d3, d4],
                    level: .hard
                ))
            }
        }

        // Ultimate (20): Direct Binary <-> Hexadecimal & Octal
        let ultimateValues = [0x1A, 0x2F, 0x3C, 0x4E, 0x5A, 0x69, 0x7D, 0x8B, 0x94, 0xA5, 0xB3, 0xC7, 0xD2, 0xE8, 0xF5, 0x3A, 0x6F, 0x9E, 0xC4, 0xFE]
        for (idx, val) in ultimateValues.enumerated() {
            let bin = String(val, radix: 2)
            let paddedBin = String(repeating: "0", count: max(0, 8 - bin.count)) + bin
            let groupedBin = "\(paddedBin.prefix(4)) \(paddedBin.suffix(4))"
            let hex = String(val, radix: 16).uppercased()
            let oct = String(val, radix: 8)
            if idx % 3 == 0 {
                items.append(BinaryNumberItem(
                    key: "bin_u_\(idx)",
                    expression: "\(groupedBin)₂ → hex",
                    questionText: "\u{2066}\(groupedBin)₂ = 0x?\u{2069}",
                    subtextKey: "prompt_hex_convert",
                    answer: "0x\(hex)",
                    distractors: [
                        "0x" + String(val ^ 0x10, radix: 16).uppercased(),
                        "0x" + String(val ^ 0x01, radix: 16).uppercased(),
                        "0x" + String(hex.reversed()),
                        "0x" + String(val ^ 0x04, radix: 16).uppercased()
                    ],
                    level: .ultimate
                ))
            } else if idx % 3 == 1 {
                let d1Bin = String(val ^ 0x10, radix: 2)
                let d2Bin = String(val ^ 0x04, radix: 2)
                let d3Bin = String(val ^ 0x20, radix: 2)
                let fmt = { (s: String) -> String in
                    let p = String(repeating: "0", count: max(0, 8 - s.count)) + s
                    return "\(p.prefix(4)) \(p.suffix(4))"
                }
                items.append(BinaryNumberItem(
                    key: "bin_u_\(idx)",
                    expression: "0x\(hex) → ₂",
                    questionText: "\u{2066}0x\(hex) = ?₂\u{2069}",
                    subtextKey: "prompt_dec_to_binary",
                    answer: groupedBin,
                    distractors: [fmt(d1Bin), fmt(d2Bin), fmt(d3Bin), "\(paddedBin.suffix(4)) \(paddedBin.prefix(4))"],
                    level: .ultimate
                ))
            } else {
                items.append(BinaryNumberItem(
                    key: "bin_u_\(idx)",
                    expression: "\(oct)₈ → dec",
                    questionText: "\u{2066}\(oct)₈ = ?\u{2069}",
                    subtextKey: "prompt_binary_to_dec",
                    answer: "\(val)",
                    distractors: ["\(val + 8)", "\(max(1, val - 8))", "\(val + 2)", "\(Int(oct) ?? val + 10)"],
                    level: .ultimate
                ))
            }
        }

        return items
    }()

    func binaryNumberPool(for level: GameLevel) -> [BinaryNumberItem] {
        allBinaryNumberItems.filter { $0.level == level }
    }

    func makeBinaryNumberQuestion(from item: BinaryNumberItem, maxTime: Double) -> Question {
        let options = makeStringOptions(correct: item.answer, distractors: item.distractors)
        let correctIdx = options.firstIndex(of: item.answer) ?? 0
        return Question(
            itemKey: item.key,
            text: item.questionText,
            subtext: NSLocalizedString(item.subtextKey, comment: ""),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    func generateBinaryNumbers(level: GameLevel, maxTime: Double) -> Question {
        if level == .godlike {
            let mode = Int.random(in: 0...2)
            if mode == 0 {
                // Binary addition
                let a = Int.random(in: 5...25)
                let b = Int.random(in: 5...25)
                let sum = a + b
                let aBin = String(a, radix: 2)
                let bBin = String(b, radix: 2)
                let sumBin = String(sum, radix: 2)
                let distractors = [
                    String(sum ^ 1, radix: 2),
                    String(sum ^ 2, radix: 2),
                    String(sum + 2, radix: 2),
                    String(max(1, sum - 2), radix: 2)
                ]
                let options = makeStringOptions(correct: sumBin, distractors: distractors)
                let correctIdx = options.firstIndex(of: sumBin) ?? 0
                return Question(
                    itemKey: "bin_g_add_\(a)_\(b)",
                    text: ltr("\(aBin)₂ + \(bBin)₂"),
                    subtext: NSLocalizedString("prompt_binary_calc", comment: "Calculate:"),
                    options: options,
                    correctIndex: correctIdx,
                    maxTime: maxTime
                )
            } else if mode == 1 {
                // Bitwise XOR
                let a = Int.random(in: 8...31)
                var b = Int.random(in: 8...31)
                if b == a { b = a ^ 5 }
                let res = a ^ b
                let pad5 = { (n: Int) -> String in
                    let s = String(n, radix: 2)
                    return String(repeating: "0", count: max(0, 5 - s.count)) + s
                }
                let ans = pad5(res)
                let distractors = [
                    pad5(a & b),
                    pad5(a | b),
                    pad5(res ^ 1),
                    pad5(res ^ 4)
                ]
                let options = makeStringOptions(correct: ans, distractors: distractors)
                let correctIdx = options.firstIndex(of: ans) ?? 0
                return Question(
                    itemKey: "bin_g_xor_\(a)_\(b)",
                    text: ltr("\(pad5(a))₂ XOR \(pad5(b))₂"),
                    subtext: NSLocalizedString("prompt_binary_calc", comment: "Calculate:"),
                    options: options,
                    correctIndex: correctIdx,
                    maxTime: maxTime
                )
            } else {
                // Hex addition -> hex
                let a = Int.random(in: 0x12...0x6F)
                let b = Int.random(in: 0x11...0x5F)
                let sum = a + b
                let aHex = String(a, radix: 16).uppercased()
                let bHex = String(b, radix: 16).uppercased()
                let ans = "0x" + String(sum, radix: 16).uppercased()
                let distractors = [
                    "0x" + String(sum + 16, radix: 16).uppercased(),
                    "0x" + String(max(1, sum - 16), radix: 16).uppercased(),
                    "0x" + String(sum ^ 1, radix: 16).uppercased(),
                    "0x" + String(sum + 6, radix: 16).uppercased()
                ]
                let options = makeStringOptions(correct: ans, distractors: distractors)
                let correctIdx = options.firstIndex(of: ans) ?? 0
                return Question(
                    itemKey: "bin_g_hex_\(a)_\(b)",
                    text: ltr("0x\(aHex) + 0x\(bHex)"),
                    subtext: NSLocalizedString("prompt_hex_convert", comment: "Calculate:"),
                    options: options,
                    correctIndex: correctIdx,
                    maxTime: maxTime
                )
            }
        } else {
            let pool = binaryNumberPool(for: level)
            guard let item = pool.randomElement() else {
                return Question(text: "0101₂ = ?", options: ["3", "4", "5", "6"], correctIndex: 2, maxTime: maxTime)
            }
            return makeBinaryNumberQuestion(from: item, maxTime: maxTime)
        }
    }

    // MARK: - 23. World Currencies (A4)

    var allCurrencies: [CurrencyInfo] {
        Self.currenciesStorage
    }

    private static let eurozoneQuizCountries: [String] = [
        "Germany", "France", "Italy", "Spain", "Netherlands", "Belgium", "Austria", "Portugal", "Greece", "Ireland", "Finland"
    ]

    private static let currenciesStorage: [CurrencyInfo] = [
        // Beginner (20): Major global currencies
        CurrencyInfo(iso: "USD", symbol: "$", country: "United States", names: ["en": "US Dollar", "pl": "Dolar amerykański", "de": "US-Dollar", "es": "Dólar estadounidense", "fr": "Dollar américain", "he": "דולר אמריקאי"], unitNames: ["en": "Dollar", "pl": "Dolar", "de": "Dollar", "es": "Dólar", "fr": "Dollar", "he": "דולר"], unitGroup: "dollar", level: .beginner, cluster: "americas"),
        CurrencyInfo(iso: "EUR", symbol: "€", country: "Eurozone", names: ["en": "Euro", "pl": "Euro", "de": "Euro", "es": "Euro", "fr": "Euro", "he": "אירו"], unitNames: ["en": "Euro", "pl": "Euro", "de": "Euro", "es": "Euro", "fr": "Euro", "he": "אירו"], unitGroup: "euro", level: .beginner, cluster: "europe"),
        CurrencyInfo(iso: "GBP", symbol: "£", country: "United Kingdom", names: ["en": "Pound Sterling", "pl": "Funt szterling", "de": "Pfund Sterling", "es": "Libra esterlina", "fr": "Livre sterling", "he": "לירה שטרלינג"], unitNames: ["en": "Pound", "pl": "Funt", "de": "Pfund", "es": "Libra", "fr": "Livre", "he": "לירה"], unitGroup: "pound", level: .beginner, cluster: "europe"),
        CurrencyInfo(iso: "JPY", symbol: "¥", country: "Japan", names: ["en": "Japanese Yen", "pl": "Jen japoński", "de": "Japanischer Yen", "es": "Yen japonés", "fr": "Yen japonais", "he": "ין יפני"], unitNames: ["en": "Yen", "pl": "Jen", "de": "Yen", "es": "Yen", "fr": "Yen", "he": "ין"], unitGroup: "yen", level: .beginner, cluster: "asia_east"),
        CurrencyInfo(iso: "PLN", symbol: "zł", country: "Poland", names: ["en": "Polish Zloty", "pl": "Polski złoty", "de": "Polnischer Złoty", "es": "Złoty polaco", "fr": "Złoty polonais", "he": "זלוטי פולני"], unitNames: ["en": "Zloty", "pl": "Złoty", "de": "Złoty", "es": "Złoty", "fr": "Złoty", "he": "זלוטי"], unitGroup: "zloty", level: .beginner, cluster: "europe"),
        CurrencyInfo(iso: "CHF", symbol: "CHF", country: "Switzerland", names: ["en": "Swiss Franc", "pl": "Frank szwajcarski", "de": "Schweizer Franken", "es": "Franco suizo", "fr": "Franc suisse", "he": "פרנק שווייצרי"], unitNames: ["en": "Franc", "pl": "Frank", "de": "Franken", "es": "Franco", "fr": "Franc", "he": "פרנק"], unitGroup: "franc", level: .beginner, cluster: "europe"),
        CurrencyInfo(iso: "CNY", symbol: "¥", country: "People's Republic of China", names: ["en": "Chinese Yuan", "pl": "Juan chiński", "de": "Chinesischer Yuan", "es": "Yuan chino", "fr": "Yuan chinois", "he": "יואן סיני"], unitNames: ["en": "Yuan", "pl": "Juan", "de": "Yuan", "es": "Yuan", "fr": "Yuan", "he": "יואן"], unitGroup: "yuan", level: .beginner, cluster: "asia_east"),
        CurrencyInfo(iso: "CAD", symbol: "C$", country: "Canada", names: ["en": "Canadian Dollar", "pl": "Dolar kanadyjski", "de": "Kanadischer Dollar", "es": "Dólar canadiense", "fr": "Dollar canadien", "he": "דולר קנדי"], unitNames: ["en": "Dollar", "pl": "Dolar", "de": "Dollar", "es": "Dólar", "fr": "Dollar", "he": "דולר"], unitGroup: "dollar", level: .beginner, cluster: "americas"),
        CurrencyInfo(iso: "AUD", symbol: "A$", country: "Australia", names: ["en": "Australian Dollar", "pl": "Dolar australijski", "de": "Australischer Dollar", "es": "Dólar australiano", "fr": "Dollar australien", "he": "דולר אוסטרלי"], unitNames: ["en": "Dollar", "pl": "Dolar", "de": "Dollar", "es": "Dólar", "fr": "Dollar", "he": "דולר"], unitGroup: "dollar", level: .beginner, cluster: "oceania"),
        CurrencyInfo(iso: "SEK", symbol: "kr", country: "Sweden", names: ["en": "Swedish Krona", "pl": "Korona szwedzka", "de": "Schwedische Krone", "es": "Corona sueca", "fr": "Couronne suédoise", "he": "כתר שוודי"], unitNames: ["en": "Krona", "pl": "Korona", "de": "Krone", "es": "Corona", "fr": "Couronne", "he": "כתר"], unitGroup: "crown", level: .beginner, cluster: "europe"),
        CurrencyInfo(iso: "NOK", symbol: "kr", country: "Norway", names: ["en": "Norwegian Krone", "pl": "Korona norweska", "de": "Norwegische Krone", "es": "Corona noruega", "fr": "Couronne norvégienne", "he": "כתר נורווגי"], unitNames: ["en": "Krone", "pl": "Korona", "de": "Krone", "es": "Corona", "fr": "Couronne", "he": "כתר"], unitGroup: "crown", level: .beginner, cluster: "europe"),
        CurrencyInfo(iso: "DKK", symbol: "kr", country: "Denmark", names: ["en": "Danish Krone", "pl": "Korona duńska", "de": "Dänische Krone", "es": "Corona danesa", "fr": "Couronne danoise", "he": "כתר דני"], unitNames: ["en": "Krone", "pl": "Korona", "de": "Krone", "es": "Corona", "fr": "Couronne", "he": "כתר"], unitGroup: "crown", level: .beginner, cluster: "europe"),
        CurrencyInfo(iso: "CZK", symbol: "Kč", country: "Czech Republic", names: ["en": "Czech Koruna", "pl": "Korona czeska", "de": "Tschechische Krone", "es": "Corona checa", "fr": "Couronne tchèque", "he": "קורונה צ'כית"], unitNames: ["en": "Koruna", "pl": "Korona", "de": "Krone", "es": "Corona", "fr": "Couronne", "he": "קורונה"], unitGroup: "crown", level: .beginner, cluster: "europe"),
        CurrencyInfo(iso: "RUB", symbol: "₽", country: "Russia", names: ["en": "Russian Ruble", "pl": "Rubel rosyjski", "de": "Russischer Rubel", "es": "Rublo ruso", "fr": "Rouble russe", "he": "רובל רוסי"], unitNames: ["en": "Ruble", "pl": "Rubel", "de": "Rubel", "es": "Rublo", "fr": "Rouble", "he": "רובל"], unitGroup: "ruble", level: .beginner, cluster: "europe"),
        CurrencyInfo(iso: "INR", symbol: "₹", country: "India", names: ["en": "Indian Rupee", "pl": "Rupia indyjska", "de": "Indische Rupie", "es": "Rupia india", "fr": "Roupie indienne", "he": "רופי הודי"], unitNames: ["en": "Rupee", "pl": "Rupia", "de": "Rupie", "es": "Rupia", "fr": "Roupie", "he": "רופי"], unitGroup: "rupee", level: .beginner, cluster: "asia_south"),
        CurrencyInfo(iso: "BRL", symbol: "R$", country: "Brazil", names: ["en": "Brazilian Real", "pl": "Real brazylijski", "de": "Brasilianischer Real", "es": "Real brasileño", "fr": "Real brésilien", "he": "ריאל ברזילאי"], unitNames: ["en": "Real", "pl": "Real", "de": "Real", "es": "Real", "fr": "Real", "he": "ריאל"], unitGroup: "real", level: .beginner, cluster: "americas"),
        CurrencyInfo(iso: "MXN", symbol: "Mex$", country: "Mexico", names: ["en": "Mexican Peso", "pl": "Peso meksykańskie", "de": "Mexikanischer Peso", "es": "Peso mexicano", "fr": "Peso mexicain", "he": "פסו מקסיקני"], unitNames: ["en": "Peso", "pl": "Peso", "de": "Peso", "es": "Peso", "fr": "Peso", "he": "פסו"], unitGroup: "peso", level: .beginner, cluster: "americas"),
        CurrencyInfo(iso: "KRW", symbol: "₩", country: "South Korea", names: ["en": "South Korean Won", "pl": "Won południowokoreański", "de": "Südkoreanischer Won", "es": "Won surcoreano", "fr": "Won sud-coréen", "he": "וון דרום קוריאני"], unitNames: ["en": "Won", "pl": "Won", "de": "Won", "es": "Won", "fr": "Won", "he": "וון"], unitGroup: "won", level: .beginner, cluster: "asia_east"),
        CurrencyInfo(iso: "TRY", symbol: "₺", country: "Turkey", names: ["en": "Turkish Lira", "pl": "Lira turecka", "de": "Türkische Lira", "es": "Lira turca", "fr": "Livre turque", "he": "לירה טורקית"], unitNames: ["en": "Lira", "pl": "Lira", "de": "Lira", "es": "Lira", "fr": "Livre", "he": "לירה"], unitGroup: "lira", level: .beginner, cluster: "mideast"),
        CurrencyInfo(iso: "NZD", symbol: "NZ$", country: "New Zealand", names: ["en": "New Zealand Dollar", "pl": "Dolar nowozelandzki", "de": "Neuseeland-Dollar", "es": "Dólar neozelandés", "fr": "Dollar néo-zélandais", "he": "דולר ניו זילנדי"], unitNames: ["en": "Dollar", "pl": "Dolar", "de": "Dollar", "es": "Dólar", "fr": "Dollar", "he": "דולר"], unitGroup: "dollar", level: .beginner, cluster: "oceania"),

        // Easy (20): Europe & Popular Travel Destinations
        CurrencyInfo(iso: "HUF", symbol: "Ft", country: "Hungary", names: ["en": "Hungarian Forint", "pl": "Forint węgierski", "de": "Ungarischer Forint", "es": "Forinto húngaro", "fr": "Forint hongrois", "he": "פורינט הונגרי"], unitNames: ["en": "Forint", "pl": "Forint", "de": "Forint", "es": "Forinto", "fr": "Forint", "he": "פורינט"], unitGroup: "forint", level: .easy, cluster: "europe"),
        CurrencyInfo(iso: "RON", symbol: "lei", country: "Romania", names: ["en": "Romanian Leu", "pl": "Lej rumuński", "de": "Rumänischer Leu", "es": "Leu rumano", "fr": "Leu roumain", "he": "לאו רומני"], unitNames: ["en": "Leu", "pl": "Lej", "de": "Leu", "es": "Leu", "fr": "Leu", "he": "לאו"], unitGroup: "leu", level: .easy, cluster: "europe"),
        CurrencyInfo(iso: "BGN", symbol: "лв", country: "Bulgaria", names: ["en": "Bulgarian Lev", "pl": "Lew bułgarski", "de": "Bulgarischer Lew", "es": "Lev búlgaro", "fr": "Lev bulgare", "he": "לב בולגרי"], unitNames: ["en": "Lev", "pl": "Lew", "de": "Lew", "es": "Lev", "fr": "Lev", "he": "לב"], unitGroup: "lev", level: .easy, cluster: "europe"),
        CurrencyInfo(iso: "RSD", symbol: "дин.", country: "Serbia", names: ["en": "Serbian Dinar", "pl": "Dinar serbski", "de": "Serbischer Dinar", "es": "Dinar serbio", "fr": "Dinar serbe", "he": "דינר סרבי"], unitNames: ["en": "Dinar", "pl": "Dinar", "de": "Dinar", "es": "Dinar", "fr": "Dinar", "he": "דינר"], unitGroup: "dinar", level: .easy, cluster: "europe"),
        CurrencyInfo(iso: "UAH", symbol: "₴", country: "Ukraine", names: ["en": "Ukrainian Hryvnia", "pl": "Hrywna ukraińska", "de": "Ukrainische Hrywnja", "es": "Grivna ucraniana", "fr": "Hryvnia ukrainienne", "he": "הריבניה אוקראינית"], unitNames: ["en": "Hryvnia", "pl": "Hrywna", "de": "Hrywnja", "es": "Grivna", "fr": "Hryvnia", "he": "הריבניה"], unitGroup: "hryvnia", level: .easy, cluster: "europe"),
        CurrencyInfo(iso: "ISK", symbol: "kr", country: "Iceland", names: ["en": "Icelandic Króna", "pl": "Korona islandzka", "de": "Isländische Krone", "es": "Corona islandesa", "fr": "Couronne islandaise", "he": "כתר איסלנדי"], unitNames: ["en": "Krona", "pl": "Korona", "de": "Krone", "es": "Corona", "fr": "Couronne", "he": "כתר"], unitGroup: "crown", level: .easy, cluster: "europe"),
        CurrencyInfo(iso: "ILS", symbol: "₪", country: "Israel", names: ["en": "Israeli New Shekel", "pl": "Nowy szekel izraelski", "de": "Israelischer Schekel", "es": "Nuevo séquel israelí", "fr": "Nouveau shekel israélien", "he": "שקל חדש"], unitNames: ["en": "Shekel", "pl": "Szekel", "de": "Schekel", "es": "Séquel", "fr": "Shekel", "he": "שקל"], unitGroup: "shekel", level: .easy, cluster: "mideast"),
        CurrencyInfo(iso: "EGP", symbol: "E£", country: "Egypt", names: ["en": "Egyptian Pound", "pl": "Funt egipski", "de": "Ägyptisches Pfund", "es": "Libra egipcia", "fr": "Livre égyptienne", "he": "לירה מצרית"], unitNames: ["en": "Pound", "pl": "Funt", "de": "Pfund", "es": "Libra", "fr": "Livre", "he": "לירה"], unitGroup: "pound", level: .easy, cluster: "mideast"),
        CurrencyInfo(iso: "THB", symbol: "฿", country: "Thailand", names: ["en": "Thai Baht", "pl": "Baht tajski", "de": "Thailändischer Baht", "es": "Baht tailandés", "fr": "Baht thaïlandais", "he": "באט תאילנדי"], unitNames: ["en": "Baht", "pl": "Baht", "de": "Baht", "es": "Baht", "fr": "Baht", "he": "באט"], unitGroup: "baht", level: .easy, cluster: "asia_se"),
        CurrencyInfo(iso: "SGD", symbol: "S$", country: "Singapore", names: ["en": "Singapore Dollar", "pl": "Dolar singapurski", "de": "Singapur-Dollar", "es": "Dólar de Singapur", "fr": "Dollar de Singapour", "he": "דולר סינגפורי"], unitNames: ["en": "Dollar", "pl": "Dolar", "de": "Dollar", "es": "Dólar", "fr": "Dollar", "he": "דולר"], unitGroup: "dollar", level: .easy, cluster: "asia_se"),
        CurrencyInfo(iso: "AED", symbol: "د.إ", country: "United Arab Emirates", names: ["en": "UAE Dirham", "pl": "Dirham ZEA", "de": "VAE-Dirham", "es": "Dírham de los EAU", "fr": "Dirham des ÉAU", "he": "דירהם איחוד האמירויות"], unitNames: ["en": "Dirham", "pl": "Dirham", "de": "Dirham", "es": "Dírham", "fr": "Dirham", "he": "דירהם"], unitGroup: "dirham", level: .easy, cluster: "mideast"),
        CurrencyInfo(iso: "SAR", symbol: "﷼", country: "Saudi Arabia", names: ["en": "Saudi Riyal", "pl": "Rial saudyjski", "de": "Saudi-Riyal", "es": "Riyal saudí", "fr": "Riyal saoudien", "he": "ריאל סעודי"], unitNames: ["en": "Riyal", "pl": "Rial", "de": "Riyal", "es": "Riyal", "fr": "Riyal", "he": "ריאל"], unitGroup: "riyal", level: .easy, cluster: "mideast"),
        CurrencyInfo(iso: "ZAR", symbol: "R", country: "South Africa", names: ["en": "South African Rand", "pl": "Rand południowoafrykański", "de": "Südafrikanischer Rand", "es": "Rand sudafricano", "fr": "Rand sud-africain", "he": "ראנד דרום אפריקאי"], unitNames: ["en": "Rand", "pl": "Rand", "de": "Rand", "es": "Rand", "fr": "Rand", "he": "ראנד"], unitGroup: "rand", level: .easy, cluster: "africa"),
        CurrencyInfo(iso: "MAD", symbol: "DH", country: "Morocco", names: ["en": "Moroccan Dirham", "pl": "Dirham marokański", "de": "Marokkanischer Dirham", "es": "Dírham marroquí", "fr": "Dirham marocain", "he": "דירהם מרוקאי"], unitNames: ["en": "Dirham", "pl": "Dirham", "de": "Dirham", "es": "Dírham", "fr": "Dirham", "he": "דירהם"], unitGroup: "dirham", level: .easy, cluster: "africa"),
        CurrencyInfo(iso: "TND", symbol: "DT", country: "Tunisia", names: ["en": "Tunisian Dinar", "pl": "Dinar tunezyjski", "de": "Tunesischer Dinar", "es": "Dinar tunecino", "fr": "Dinar tunisien", "he": "דינר תוניסאי"], unitNames: ["en": "Dinar", "pl": "Dinar", "de": "Dinar", "es": "Dinar", "fr": "Dinar", "he": "דינר"], unitGroup: "dinar", level: .easy, cluster: "africa"),
        CurrencyInfo(iso: "ALL", symbol: "L", country: "Albania", names: ["en": "Albanian Lek", "pl": "Lek albański", "de": "Albanischer Lek", "es": "Lek albanés", "fr": "Lek albanais", "he": "לק אלבני"], unitNames: ["en": "Lek", "pl": "Lek", "de": "Lek", "es": "Lek", "fr": "Lek", "he": "לק"], unitGroup: "lek", level: .easy, cluster: "europe"),
        CurrencyInfo(iso: "BAM", symbol: "KM", country: "Bosnia and Herzegovina", names: ["en": "Convertible Mark", "pl": "Marka zamienna", "de": "Konvertible Mark", "es": "Marco convertible", "fr": "Mark convertible", "he": "מרק בר-המרה"], unitNames: ["en": "Convertible Mark", "pl": "Marka zamienna", "de": "Konvertible Mark", "es": "Marco convertible", "fr": "Mark convertible", "he": "מרק בר-המרה"], unitGroup: "mark", level: .easy, cluster: "europe"),
        CurrencyInfo(iso: "MDL", symbol: "L", country: "Moldova", names: ["en": "Moldovan Leu", "pl": "Lej mołdawski", "de": "Moldauischer Leu", "es": "Leu moldavo", "fr": "Leu moldave", "he": "לאו מולדובי"], unitNames: ["en": "Leu", "pl": "Lej", "de": "Leu", "es": "Leu", "fr": "Leu", "he": "לאו"], unitGroup: "leu", level: .easy, cluster: "europe"),
        CurrencyInfo(iso: "BYN", symbol: "Br", country: "Belarus", names: ["en": "Belarusian Ruble", "pl": "Rubel białoruski", "de": "Weißrussischer Rubel", "es": "Rublo bielorruso", "fr": "Rouble biélorusse", "he": "רובל בלארוסי"], unitNames: ["en": "Ruble", "pl": "Rubel", "de": "Rubel", "es": "Rublo", "fr": "Rouble", "he": "רובל"], unitGroup: "ruble", level: .easy, cluster: "europe"),
        CurrencyInfo(iso: "MKD", symbol: "ден", country: "Macedonia", names: ["en": "Macedonian Denar", "pl": "Denar macedoński", "de": "Mazedonischer Denar", "es": "Denar macedonio", "fr": "Denar macédonien", "he": "דינר מקדוני"], unitNames: ["en": "Denar", "pl": "Denar", "de": "Denar", "es": "Denar", "fr": "Denar", "he": "דינר"], unitGroup: "dinar", level: .easy, cluster: "europe"),

        // Medium (20): Americas & Asia
        CurrencyInfo(iso: "ARS", symbol: "AR$", country: "Argentina", names: ["en": "Argentine Peso", "pl": "Peso argentyńskie", "de": "Argentinischer Peso", "es": "Peso argentino", "fr": "Peso argentin", "he": "פסו ארגנטינאי"], unitNames: ["en": "Peso", "pl": "Peso", "de": "Peso", "es": "Peso", "fr": "Peso", "he": "פסו"], unitGroup: "peso", level: .medium, cluster: "americas"),
        CurrencyInfo(iso: "CLP", symbol: "CL$", country: "Chile", names: ["en": "Chilean Peso", "pl": "Peso chilijskie", "de": "Chilenischer Peso", "es": "Peso chileno", "fr": "Peso chilien", "he": "פסו צ'יליאני"], unitNames: ["en": "Peso", "pl": "Peso", "de": "Peso", "es": "Peso", "fr": "Peso", "he": "פסו"], unitGroup: "peso", level: .medium, cluster: "americas"),
        CurrencyInfo(iso: "COP", symbol: "CO$", country: "Colombia", names: ["en": "Colombian Peso", "pl": "Peso kolumbijskie", "de": "Kolumbianischer Peso", "es": "Peso colombiano", "fr": "Peso colombien", "he": "פסו קולומביאני"], unitNames: ["en": "Peso", "pl": "Peso", "de": "Peso", "es": "Peso", "fr": "Peso", "he": "פסו"], unitGroup: "peso", level: .medium, cluster: "americas"),
        CurrencyInfo(iso: "PEN", symbol: "S/", country: "Peru", names: ["en": "Peruvian Sol", "pl": "Sol peruwiański", "de": "Peruanischer Sol", "es": "Sol peruano", "fr": "Sol péruvien", "he": "סול פרואני"], unitNames: ["en": "Sol", "pl": "Sol", "de": "Sol", "es": "Sol", "fr": "Sol", "he": "סול"], unitGroup: "sol", level: .medium, cluster: "americas"),
        CurrencyInfo(iso: "UYU", symbol: "$U", country: "Uruguay", names: ["en": "Uruguayan Peso", "pl": "Peso urugwajskie", "de": "Uruguayischer Peso", "es": "Peso uruguayo", "fr": "Peso uruguayen", "he": "פסו אורוגוואי"], unitNames: ["en": "Peso", "pl": "Peso", "de": "Peso", "es": "Peso", "fr": "Peso", "he": "פסו"], unitGroup: "peso", level: .medium, cluster: "americas"),
        CurrencyInfo(iso: "PYG", symbol: "₲", country: "Paraguay", names: ["en": "Paraguayan Guaraní", "pl": "Guarani paragwajskie", "de": "Paraguayischer Guaraní", "es": "Guaraní paraguayo", "fr": "Guaraní paraguayen", "he": "גוארני פרגוואי"], unitNames: ["en": "Guaraní", "pl": "Guarani", "de": "Guaraní", "es": "Guaraní", "fr": "Guaraní", "he": "גוארני"], unitGroup: "guarani", level: .medium, cluster: "americas"),
        CurrencyInfo(iso: "BOB", symbol: "Bs", country: "Bolivia", names: ["en": "Boliviano", "pl": "Boliviano", "de": "Boliviano", "es": "Boliviano", "fr": "Boliviano", "he": "בוליביאנו"], unitNames: ["en": "Boliviano", "pl": "Boliviano", "de": "Boliviano", "es": "Boliviano", "fr": "Boliviano", "he": "בוליביאנו"], unitGroup: "boliviano", level: .medium, cluster: "americas"),
        CurrencyInfo(iso: "CRC", symbol: "₡", country: "Costa Rica", names: ["en": "Costa Rican Colón", "pl": "Colón kostarykański", "de": "Costa-Rica-Colón", "es": "Colón costarricense", "fr": "Colón costaricain", "he": "קולון קוסטה ריקני"], unitNames: ["en": "Colón", "pl": "Colón", "de": "Colón", "es": "Colón", "fr": "Colón", "he": "קולון"], unitGroup: "colon", level: .medium, cluster: "americas"),
        CurrencyInfo(iso: "DOP", symbol: "RD$", country: "Dominican Republic", names: ["en": "Dominican Peso", "pl": "Peso dominikańskie", "de": "Dominikanischer Peso", "es": "Peso dominicano", "fr": "Peso dominicain", "he": "פסו דומיניקני"], unitNames: ["en": "Peso", "pl": "Peso", "de": "Peso", "es": "Peso", "fr": "Peso", "he": "פסו"], unitGroup: "peso", level: .medium, cluster: "americas"),
        CurrencyInfo(iso: "CUP", symbol: "₱", country: "Cuba", names: ["en": "Cuban Peso", "pl": "Peso kubańskie", "de": "Kubanischer Peso", "es": "Peso cubano", "fr": "Peso cubain", "he": "פסו קובני"], unitNames: ["en": "Peso", "pl": "Peso", "de": "Peso", "es": "Peso", "fr": "Peso", "he": "פסו"], unitGroup: "peso", level: .medium, cluster: "americas"),
        CurrencyInfo(iso: "IDR", symbol: "Rp", country: "Indonesia", names: ["en": "Indonesian Rupiah", "pl": "Rupia indonezyjska", "de": "Indonesische Rupiah", "es": "Rupia indonesia", "fr": "Roupie indonésienne", "he": "רופיה אינדונזית"], unitNames: ["en": "Rupiah", "pl": "Rupia", "de": "Rupiah", "es": "Rupia", "fr": "Roupie", "he": "רופיה"], unitGroup: "rupee", level: .medium, cluster: "asia_se"),
        CurrencyInfo(iso: "MYR", symbol: "RM", country: "Malaysia", names: ["en": "Malaysian Ringgit", "pl": "Ringgit malezyjski", "de": "Malaysischer Ringgit", "es": "Ringgit malasio", "fr": "Ringgit malaisien", "he": "רינגיט מלזי"], unitNames: ["en": "Ringgit", "pl": "Ringgit", "de": "Ringgit", "es": "Ringgit", "fr": "Ringgit", "he": "רינגיט"], unitGroup: "ringgit", level: .medium, cluster: "asia_se"),
        CurrencyInfo(iso: "PHP", symbol: "₱", country: "Philippines", names: ["en": "Philippine Peso", "pl": "Peso filipińskie", "de": "Philippinischer Peso", "es": "Peso filipino", "fr": "Peso philippin", "he": "פסו פיליפיני"], unitNames: ["en": "Peso", "pl": "Peso", "de": "Peso", "es": "Peso", "fr": "Peso", "he": "פסו"], unitGroup: "peso", level: .medium, cluster: "asia_se"),
        CurrencyInfo(iso: "VND", symbol: "₫", country: "Vietnam", names: ["en": "Vietnamese Dong", "pl": "Dong wietnamski", "de": "Vietnamesischer Đồng", "es": "Đồng vietnamita", "fr": "Đồng vietnamien", "he": "דונג וייטנאמי"], unitNames: ["en": "Dong", "pl": "Dong", "de": "Đồng", "es": "Đồng", "fr": "Đồng", "he": "דונג"], unitGroup: "dong", level: .medium, cluster: "asia_se"),
        CurrencyInfo(iso: "TWD", symbol: "NT$", country: "Republic of China", names: ["en": "New Taiwan Dollar", "pl": "Dolar tajwański", "de": "Neuer Taiwan-Dollar", "es": "Nuevo dólar taiwanés", "fr": "Nouveau dollar taïwanais", "he": "דולר טייוואני חדש"], unitNames: ["en": "Dollar", "pl": "Dolar", "de": "Dollar", "es": "Dólar", "fr": "Dollar", "he": "דולר"], unitGroup: "dollar", level: .medium, cluster: "asia_east"),
        CurrencyInfo(iso: "PKR", symbol: "₨", country: "Pakistan", names: ["en": "Pakistani Rupee", "pl": "Rupia pakistańska", "de": "Pakistanische Rupie", "es": "Rupia pakistaní", "fr": "Roupie pakistanaise", "he": "רופי פקיסטני"], unitNames: ["en": "Rupee", "pl": "Rupia", "de": "Rupie", "es": "Rupia", "fr": "Roupie", "he": "רופי"], unitGroup: "rupee", level: .medium, cluster: "asia_south"),
        CurrencyInfo(iso: "BDT", symbol: "৳", country: "Bangladesh", names: ["en": "Bangladeshi Taka", "pl": "Taka bangladeska", "de": "Bangladeschischer Taka", "es": "Taka bangladesí", "fr": "Taka bangladais", "he": "טאקה בנגלדשית"], unitNames: ["en": "Taka", "pl": "Taka", "de": "Taka", "es": "Taka", "fr": "Taka", "he": "טאקה"], unitGroup: "taka", level: .medium, cluster: "asia_south"),
        CurrencyInfo(iso: "LKR", symbol: "Rs", country: "Sri Lanka", names: ["en": "Sri Lankan Rupee", "pl": "Rupia lankijska", "de": "Sri-Lanka-Rupie", "es": "Rupia de Sri Lanka", "fr": "Roupie srilankaise", "he": "רופי סרי לנקי"], unitNames: ["en": "Rupee", "pl": "Rupia", "de": "Rupie", "es": "Rupia", "fr": "Roupie", "he": "רופי"], unitGroup: "rupee", level: .medium, cluster: "asia_south"),
        CurrencyInfo(iso: "NPR", symbol: "रू", country: "Nepal", names: ["en": "Nepalese Rupee", "pl": "Rupia nepalska", "de": "Nepalesische Rupie", "es": "Rupia nepalí", "fr": "Roupie népalaise", "he": "רופי נפאלי"], unitNames: ["en": "Rupee", "pl": "Rupia", "de": "Rupie", "es": "Rupia", "fr": "Roupie", "he": "רופי"], unitGroup: "rupee", level: .medium, cluster: "asia_south"),
        CurrencyInfo(iso: "JMD", symbol: "J$", country: "Jamaica", names: ["en": "Jamaican Dollar", "pl": "Dolar jamajski", "de": "Jamaika-Dollar", "es": "Dólar jamaiquino", "fr": "Dollar jamaïcain", "he": "דולר ג'מייקני"], unitNames: ["en": "Dollar", "pl": "Dolar", "de": "Dollar", "es": "Dólar", "fr": "Dollar", "he": "דולר"], unitGroup: "dollar", level: .medium, cluster: "americas"),

        // Hard (20): Middle East & Africa
        CurrencyInfo(iso: "QAR", symbol: "QR", country: "Qatar", names: ["en": "Qatari Riyal", "pl": "Rial katarski", "de": "Katar-Riyal", "es": "Riyal catarí", "fr": "Riyal qatari", "he": "ריאל קטארי"], unitNames: ["en": "Riyal", "pl": "Rial", "de": "Riyal", "es": "Riyal", "fr": "Riyal", "he": "ריאל"], unitGroup: "riyal", level: .hard, cluster: "mideast"),
        CurrencyInfo(iso: "KWD", symbol: "KD", country: "Kuwait", names: ["en": "Kuwaiti Dinar", "pl": "Dinar kuwejcki", "de": "Kuwait-Dinar", "es": "Dinar kuwaití", "fr": "Dinar koweïtien", "he": "דינר כוויתי"], unitNames: ["en": "Dinar", "pl": "Dinar", "de": "Dinar", "es": "Dinar", "fr": "Dinar", "he": "דינר"], unitGroup: "dinar", level: .hard, cluster: "mideast"),
        CurrencyInfo(iso: "BHD", symbol: "BD", country: "Bahrain", names: ["en": "Bahraini Dinar", "pl": "Dinar bahrajski", "de": "Bahrain-Dinar", "es": "Dinar bareiní", "fr": "Dinar bahreïni", "he": "דינר בחרייני"], unitNames: ["en": "Dinar", "pl": "Dinar", "de": "Dinar", "es": "Dinar", "fr": "Dinar", "he": "דינר"], unitGroup: "dinar", level: .hard, cluster: "mideast"),
        CurrencyInfo(iso: "OMR", symbol: "RO", country: "Oman", names: ["en": "Omani Rial", "pl": "Rial omański", "de": "Omanischer Rial", "es": "Rial omaní", "fr": "Rial omanais", "he": "ריאל עומאני"], unitNames: ["en": "Rial", "pl": "Rial", "de": "Rial", "es": "Rial", "fr": "Rial", "he": "ריאל"], unitGroup: "riyal", level: .hard, cluster: "mideast"),
        CurrencyInfo(iso: "JOD", symbol: "JD", country: "Jordan", names: ["en": "Jordanian Dinar", "pl": "Dinar jordański", "de": "Jordanischer Dinar", "es": "Dinar jordano", "fr": "Dinar jordanien", "he": "דינר ירדני"], unitNames: ["en": "Dinar", "pl": "Dinar", "de": "Dinar", "es": "Dinar", "fr": "Dinar", "he": "דינר"], unitGroup: "dinar", level: .hard, cluster: "mideast"),
        CurrencyInfo(iso: "IQD", symbol: "ع.د", country: "Iraq", names: ["en": "Iraqi Dinar", "pl": "Dinar iracki", "de": "Irakischer Dinar", "es": "Dinar iraquí", "fr": "Dinar irakien", "he": "דינר עיראקי"], unitNames: ["en": "Dinar", "pl": "Dinar", "de": "Dinar", "es": "Dinar", "fr": "Dinar", "he": "דינר"], unitGroup: "dinar", level: .hard, cluster: "mideast"),
        CurrencyInfo(iso: "IRR", symbol: "﷼", country: "Iran", names: ["en": "Iranian Rial", "pl": "Rial irański", "de": "Iranischer Rial", "es": "Rial iraní", "fr": "Rial iranien", "he": "ריאל איראני"], unitNames: ["en": "Rial", "pl": "Rial", "de": "Rial", "es": "Rial", "fr": "Rial", "he": "ריאל"], unitGroup: "riyal", level: .hard, cluster: "mideast"),
        CurrencyInfo(iso: "LBP", symbol: "L£", country: "Lebanon", names: ["en": "Lebanese Pound", "pl": "Funt libański", "de": "Libanesisches Pfund", "es": "Libra libanesa", "fr": "Livre libanaise", "he": "לירה לבנונית"], unitNames: ["en": "Pound", "pl": "Funt", "de": "Pfund", "es": "Libra", "fr": "Livre", "he": "לירה"], unitGroup: "pound", level: .hard, cluster: "mideast"),
        CurrencyInfo(iso: "NGN", symbol: "₦", country: "Nigeria", names: ["en": "Nigerian Naira", "pl": "Naira nigeryjska", "de": "Nigerianischer Naira", "es": "Naira nigeriano", "fr": "Naira nigérian", "he": "נאירה ניגרית"], unitNames: ["en": "Naira", "pl": "Naira", "de": "Naira", "es": "Naira", "fr": "Naira", "he": "נאירה"], unitGroup: "naira", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "KES", symbol: "KSh", country: "Kenya", names: ["en": "Kenyan Shilling", "pl": "Szyling kenijski", "de": "Kenia-Schilling", "es": "Chelín keniano", "fr": "Shilling kényan", "he": "שילינג קנייתי"], unitNames: ["en": "Shilling", "pl": "Szyling", "de": "Schilling", "es": "Chelín", "fr": "Shilling", "he": "שילינג"], unitGroup: "shilling", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "TZS", symbol: "TSh", country: "Tanzania", names: ["en": "Tanzanian Shilling", "pl": "Szyling tanzański", "de": "Tansania-Schilling", "es": "Chelín tanzano", "fr": "Shilling tanzanien", "he": "שילינג טנזני"], unitNames: ["en": "Shilling", "pl": "Szyling", "de": "Schilling", "es": "Chelín", "fr": "Shilling", "he": "שילינג"], unitGroup: "shilling", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "UGX", symbol: "USh", country: "Uganda", names: ["en": "Ugandan Shilling", "pl": "Szyling ugandyjski", "de": "Uganda-Schilling", "es": "Chelín ugandés", "fr": "Shilling ougandais", "he": "שילינג אוגנדי"], unitNames: ["en": "Shilling", "pl": "Szyling", "de": "Schilling", "es": "Chelín", "fr": "Shilling", "he": "שילינג"], unitGroup: "shilling", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "GHS", symbol: "₵", country: "Ghana", names: ["en": "Ghanaian Cedi", "pl": "Cedi ghańskie", "de": "Ghanaischer Cedi", "es": "Cedi ghanés", "fr": "Cedi ghanéen", "he": "סדי גנאי"], unitNames: ["en": "Cedi", "pl": "Cedi", "de": "Cedi", "es": "Cedi", "fr": "Cedi", "he": "סדי"], unitGroup: "cedi", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "ETB", symbol: "Br", country: "Ethiopia", names: ["en": "Ethiopian Birr", "pl": "Birr etiopski", "de": "Äthiopischer Birr", "es": "Birr etíope", "fr": "Birr éthiopien", "he": "ביר אתיופי"], unitNames: ["en": "Birr", "pl": "Birr", "de": "Birr", "es": "Birr", "fr": "Birr", "he": "ביר"], unitGroup: "birr", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "DZD", symbol: "DA", country: "Algeria", names: ["en": "Algerian Dinar", "pl": "Dinar algierski", "de": "Algerischer Dinar", "es": "Dinar argelino", "fr": "Dinar algérien", "he": "דינר אלג'יראי"], unitNames: ["en": "Dinar", "pl": "Dinar", "de": "Dinar", "es": "Dinar", "fr": "Dinar", "he": "דינר"], unitGroup: "dinar", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "AOA", symbol: "Kz", country: "Angola", names: ["en": "Angolan Kwanza", "pl": "Kwanza angolska", "de": "Angolanischer Kwanza", "es": "Kwanza angoleño", "fr": "Kwanza angolais", "he": "קואנזה אנגולית"], unitNames: ["en": "Kwanza", "pl": "Kwanza", "de": "Kwanza", "es": "Kwanza", "fr": "Kwanza", "he": "קואנזה"], unitGroup: "kwanza", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "ZMW", symbol: "ZK", country: "Zambia", names: ["en": "Zambian Kwacha", "pl": "Kwacha zambijska", "de": "Sambischer Kwacha", "es": "Kwacha zambiano", "fr": "Kwacha zambien", "he": "קואצ'ה זמבית"], unitNames: ["en": "Kwacha", "pl": "Kwacha", "de": "Kwacha", "es": "Kwacha", "fr": "Kwacha", "he": "קואצ'ה"], unitGroup: "kwacha", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "BWP", symbol: "P", country: "Botswana", names: ["en": "Botswana Pula", "pl": "Pula botswańska", "de": "Botswanischer Pula", "es": "Pula botsuano", "fr": "Pula botswanais", "he": "פולה בוטסואנית"], unitNames: ["en": "Pula", "pl": "Pula", "de": "Pula", "es": "Pula", "fr": "Pula", "he": "פולה"], unitGroup: "pula", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "NAD", symbol: "N$", country: "Namibia", names: ["en": "Namibian Dollar", "pl": "Dolar namibijski", "de": "Namibia-Dollar", "es": "Dólar namibio", "fr": "Dollar namibien", "he": "דולר נמיבי"], unitNames: ["en": "Dollar", "pl": "Dolar", "de": "Dollar", "es": "Dólar", "fr": "Dollar", "he": "דולר"], unitGroup: "dollar", level: .hard, cluster: "africa"),
        CurrencyInfo(iso: "MUR", symbol: "₨", country: "Mauritius", names: ["en": "Mauritian Rupee", "pl": "Rupia maurytyjska", "de": "Mauritius-Rupie", "es": "Rupia mauriciana", "fr": "Roupie mauricienne", "he": "רופי מאוריציאני"], unitNames: ["en": "Rupee", "pl": "Rupia", "de": "Rupie", "es": "Rupia", "fr": "Roupie", "he": "רופי"], unitGroup: "rupee", level: .hard, cluster: "africa"),

        // Ultimate (20): Tricky / Central Asia, Caucasus, Oceania, Caribbean & Less Common
        CurrencyInfo(iso: "KZT", symbol: "₸", country: "Kazakhstan", names: ["en": "Kazakhstani Tenge", "pl": "Tenge kazachskie", "de": "Kasachischer Tenge", "es": "Tenge kazajo", "fr": "Tenge kazakh", "he": "טנגה קזחי"], unitNames: ["en": "Tenge", "pl": "Tenge", "de": "Tenge", "es": "Tenge", "fr": "Tenge", "he": "טנגה"], unitGroup: "tenge", level: .ultimate, cluster: "caucasus_ca"),
        CurrencyInfo(iso: "UZS", symbol: "soʻm", country: "Uzbekistan", names: ["en": "Uzbekistani Som", "pl": "Sum uzbecki", "de": "Usbekischer Soʻm", "es": "Som uzbeko", "fr": "Sum ouzbek", "he": "סום אוזבקי"], unitNames: ["en": "Som", "pl": "Sum", "de": "Soʻm", "es": "Som", "fr": "Sum", "he": "סום"], unitGroup: "som", level: .ultimate, cluster: "caucasus_ca"),
        CurrencyInfo(iso: "GEL", symbol: "₾", country: "Georgia", names: ["en": "Georgian Lari", "pl": "Lari gruzińskie", "de": "Georgischer Lari", "es": "Lari georgiano", "fr": "Lari géorgien", "he": "לארי גיאורגי"], unitNames: ["en": "Lari", "pl": "Lari", "de": "Lari", "es": "Lari", "fr": "Lari", "he": "לארי"], unitGroup: "lari", level: .ultimate, cluster: "caucasus_ca"),
        CurrencyInfo(iso: "AMD", symbol: "֏", country: "Armenia", names: ["en": "Armenian Dram", "pl": "Dram armeński", "de": "Armenischer Dram", "es": "Dram armenio", "fr": "Dram arménien", "he": "דראם ארמני"], unitNames: ["en": "Dram", "pl": "Dram", "de": "Dram", "es": "Dram", "fr": "Dram", "he": "דראם"], unitGroup: "dram", level: .ultimate, cluster: "caucasus_ca"),
        CurrencyInfo(iso: "AZN", symbol: "₼", country: "Azerbaijan", names: ["en": "Azerbaijani Manat", "pl": "Manat azerbejdżański", "de": "Aserbaidschan-Manat", "es": "Manat azerbaiyano", "fr": "Manat azerbaïdjanais", "he": "מאנאט אזרי"], unitNames: ["en": "Manat", "pl": "Manat", "de": "Manat", "es": "Manat", "fr": "Manat", "he": "מאנאט"], unitGroup: "manat", level: .ultimate, cluster: "caucasus_ca"),
        CurrencyInfo(iso: "KGS", symbol: "с", country: "Kyrgyzstan", names: ["en": "Kyrgyz Som", "pl": "Som kirgiski", "de": "Kirgisischer Som", "es": "Som kirguís", "fr": "Som kirghiz", "he": "סום קירגיזי"], unitNames: ["en": "Som", "pl": "Som", "de": "Som", "es": "Som", "fr": "Som", "he": "סום"], unitGroup: "som", level: .ultimate, cluster: "caucasus_ca"),
        CurrencyInfo(iso: "TJS", symbol: "SM", country: "Tajikistan", names: ["en": "Tajikistani Somoni", "pl": "Somoni tadżyckie", "de": "Tadschikischer Somoni", "es": "Somoni tayiko", "fr": "Somoni tadjik", "he": "סומוני טג'יקי"], unitNames: ["en": "Somoni", "pl": "Somoni", "de": "Somoni", "es": "Somoni", "fr": "Somoni", "he": "סומוני"], unitGroup: "somoni", level: .ultimate, cluster: "caucasus_ca"),
        CurrencyInfo(iso: "TMT", symbol: "m", country: "Turkmenistan", names: ["en": "Turkmen Manat", "pl": "Manat turkmeński", "de": "Turkmenistan-Manat", "es": "Manat turcomano", "fr": "Manat turkmène", "he": "מאנאט טורקמני"], unitNames: ["en": "Manat", "pl": "Manat", "de": "Manat", "es": "Manat", "fr": "Manat", "he": "מאנאט"], unitGroup: "manat", level: .ultimate, cluster: "caucasus_ca"),
        CurrencyInfo(iso: "MNT", symbol: "₮", country: "Mongolia", names: ["en": "Mongolian Tögrög", "pl": "Tugrik mongolski", "de": "Mongolischer Tögrög", "es": "Tugrik mongol", "fr": "Tugrik mongol", "he": "טוגרוג מונגולי"], unitNames: ["en": "Tögrög", "pl": "Tugrik", "de": "Tögrög", "es": "Tugrik", "fr": "Tugrik", "he": "טוגרוג"], unitGroup: "togrog", level: .ultimate, cluster: "asia_east"),
        CurrencyInfo(iso: "MMK", symbol: "K", country: "Myanmar", names: ["en": "Myanmar Kyat", "pl": "Kiat birmański", "de": "Myanmarischer Kyat", "es": "Kyat birmano", "fr": "Kyat birman", "he": "קיאט מיאנמרי"], unitNames: ["en": "Kyat", "pl": "Kiat", "de": "Kyat", "es": "Kyat", "fr": "Kyat", "he": "קיאט"], unitGroup: "kyat", level: .ultimate, cluster: "asia_se"),
        CurrencyInfo(iso: "KHR", symbol: "៛", country: "Cambodia", names: ["en": "Cambodian Riel", "pl": "Riel kambodżański", "de": "Kambodschanischer Riel", "es": "Riel camboyano", "fr": "Riel cambodgien", "he": "ריאל קמבודי"], unitNames: ["en": "Riel", "pl": "Riel", "de": "Riel", "es": "Riel", "fr": "Riel", "he": "ריאל"], unitGroup: "riel", level: .ultimate, cluster: "asia_se"),
        CurrencyInfo(iso: "LAK", symbol: "₭", country: "Laos", names: ["en": "Lao Kip", "pl": "Kip laotański", "de": "Laotischer Kip", "es": "Kip laosiano", "fr": "Kip laotien", "he": "קיפ לאי"], unitNames: ["en": "Kip", "pl": "Kip", "de": "Kip", "es": "Kip", "fr": "Kip", "he": "קיפ"], unitGroup: "kip", level: .ultimate, cluster: "asia_se"),
        CurrencyInfo(iso: "GTQ", symbol: "Q", country: "Guatemala", names: ["en": "Guatemalan Quetzal", "pl": "Quetzal gwatemalski", "de": "Guatemaltekischer Quetzal", "es": "Quetzal guatemalteco", "fr": "Quetzal guatémaltèque", "he": "קצאל גואטמלי"], unitNames: ["en": "Quetzal", "pl": "Quetzal", "de": "Quetzal", "es": "Quetzal", "fr": "Quetzal", "he": "קצאל"], unitGroup: "quetzal", level: .ultimate, cluster: "americas"),
        CurrencyInfo(iso: "HNL", symbol: "L", country: "Honduras", names: ["en": "Honduran Lempira", "pl": "Lempira honduraska", "de": "Honduranische Lempira", "es": "Lempira hondureño", "fr": "Lempira hondurien", "he": "למפירה הונדורית"], unitNames: ["en": "Lempira", "pl": "Lempira", "de": "Lempira", "es": "Lempira", "fr": "Lempira", "he": "למפירה"], unitGroup: "lempira", level: .ultimate, cluster: "americas"),
        CurrencyInfo(iso: "NIO", symbol: "C$", country: "Nicaragua", names: ["en": "Nicaraguan Córdoba", "pl": "Córdoba nikaraguańska", "de": "Nicaraguanischer Córdoba", "es": "Córdoba nicaragüense", "fr": "Córdoba nicaraguayen", "he": "קורדובה ניקרגואית"], unitNames: ["en": "Córdoba", "pl": "Córdoba", "de": "Córdoba", "es": "Córdoba", "fr": "Córdoba", "he": "קורדובה"], unitGroup: "cordoba", level: .ultimate, cluster: "americas"),
        CurrencyInfo(iso: "FJD", symbol: "FJ$", country: "Fiji", names: ["en": "Fijian Dollar", "pl": "Dolar fidżyjski", "de": "Fidschi-Dollar", "es": "Dólar fiyiano", "fr": "Dollar fidjien", "he": "דולר פיג'י"], unitNames: ["en": "Dollar", "pl": "Dolar", "de": "Dollar", "es": "Dólar", "fr": "Dollar", "he": "דולר"], unitGroup: "dollar", level: .ultimate, cluster: "oceania"),
        CurrencyInfo(iso: "PGK", symbol: "K", country: "Papua New Guinea", names: ["en": "Papua New Guinean Kina", "pl": "Kina papuaska", "de": "Papua-Neuguinea-Kina", "es": "Kina papú", "fr": "Kina papouasien", "he": "קינה פפואנית"], unitNames: ["en": "Kina", "pl": "Kina", "de": "Kina", "es": "Kina", "fr": "Kina", "he": "קינה"], unitGroup: "kina", level: .ultimate, cluster: "oceania"),
        CurrencyInfo(iso: "MGA", symbol: "Ar", country: "Madagascar", names: ["en": "Malagasy Ariary", "pl": "Ariary malgaski", "de": "Madagaskar-Ariary", "es": "Ariary malgache", "fr": "Ariary malgache", "he": "אריארי מלגשי"], unitNames: ["en": "Ariary", "pl": "Ariary", "de": "Ariary", "es": "Ariary", "fr": "Ariary", "he": "אריארי"], unitGroup: "ariary", level: .ultimate, cluster: "africa"),
        CurrencyInfo(iso: "MZN", symbol: "MT", country: "Mozambique", names: ["en": "Mozambican Metical", "pl": "Metical mozambicki", "de": "Mosambikanischer Metical", "es": "Metical mozambiqueño", "fr": "Metical mozambicain", "he": "מטיקל מוזמביקי"], unitNames: ["en": "Metical", "pl": "Metical", "de": "Metical", "es": "Metical", "fr": "Metical", "he": "מטיקל"], unitGroup: "metical", level: .ultimate, cluster: "africa"),
        CurrencyInfo(iso: "RWF", symbol: "FRw", country: "Rwanda", names: ["en": "Rwandan Franc", "pl": "Frank rwandyjski", "de": "Ruanda-Franc", "es": "Franco ruandés", "fr": "Franc rwandais", "he": "פרנק רואנדי"], unitNames: ["en": "Franc", "pl": "Frank", "de": "Franc", "es": "Franco", "fr": "Franc", "he": "פרנק"], unitGroup: "franc", level: .ultimate, cluster: "africa")
    ]

    // 20 distinctive symbols & rare currencies for Godlike level
    private static let godlikeCurrencyISOs: Set<String> = [
        "KRW", "THB", "TRY", "UAH", "NGN", "ILS", "VND", "PHP", "KZT", "GEL",
        "AMD", "AZN", "MNT", "LAK", "KHR", "CRC", "PYG", "GHS", "BDT", "RUB"
    ]

    func localizedCurrencyName(for currency: CurrencyInfo) -> String {
        let key = "currency_\(currency.iso)"
        let localized = NSLocalizedString(key, comment: "")
        if localized != key {
            return localized
        }
        let lang = currentPreferredLanguageCode()
        return currency.names[lang] ?? currency.names["en"] ?? currency.iso
    }

    func localizedCurrencyUnitName(for currency: CurrencyInfo) -> String {
        let lang = currentPreferredLanguageCode()
        return currency.unitNames[lang] ?? currency.unitNames["en"] ?? currency.iso
    }

    private func quizCountryName(for currency: CurrencyInfo) -> String {
        if currency.iso == "EUR" {
            let country = Self.eurozoneQuizCountries.randomElement() ?? "Germany"
            return localizedCountryName(for: country)
        }
        return localizedCountryName(for: currency.country)
    }

    func currenciesPool(for level: GameLevel) -> [CurrencyInfo] {
        if level == .godlike {
            return allCurrencies.filter { Self.godlikeCurrencyISOs.contains($0.iso) }
        }
        return allCurrencies.filter { $0.level == level }
    }

    func makeCurrencyQuestion(target: CurrencyInfo, level: GameLevel, maxTime: Double) -> Question {
        let itemKey = "curr_\(target.iso)"
        let targetUnit = localizedCurrencyUnitName(for: target)

        let sameCluster = allCurrencies.filter { $0.iso != target.iso && $0.cluster == target.cluster }.shuffled()
        let sameLevel = currenciesPool(for: level).filter { $0.iso != target.iso }.shuffled()
        let fallback = allCurrencies.filter { $0.iso != target.iso }.shuffled()

        let askMode: Int
        if level == .godlike {
            askMode = 2 // Symbol recognition!
        } else {
            askMode = Int.random(in: 0...1) // 0: Country -> Currency, 1: Currency -> Country
        }

        if askMode == 1 {
            // Currency Unit -> Country (never include countries sharing the same unitGroup or localized unit name!)
            var selectedCountries: [String] = [quizCountryName(for: target)]
            let targetUnitLower = targetUnit.lowercased()

            for cand in (sameCluster + sameLevel + fallback) {
                if selectedCountries.count >= 4 { break }
                if cand.unitGroup == target.unitGroup { continue }
                if localizedCurrencyUnitName(for: cand).lowercased() == targetUnitLower { continue }

                let candCountry = quizCountryName(for: cand)
                if !selectedCountries.contains(candCountry) {
                    selectedCountries.append(candCountry)
                }
            }
            let correctCountry = selectedCountries[0]
            let options = selectedCountries.shuffled()
            let correctIdx = options.firstIndex(of: correctCountry) ?? 0
            return Question(
                itemKey: itemKey,
                text: targetUnit,
                subtext: NSLocalizedString("prompt_country_of_currency", comment: "Which country uses this currency?"),
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime
            )
        } else {
            // Country -> Currency Unit, or Symbol -> Currency Unit (Godlike)
            // Enforce distinct unitGroups AND distinct localized unitNames across all 4 options
            var selectedOptions: [String] = [targetUnit]
            var seenGroups = Set<String>([target.unitGroup])
            var seenLowerUnits = Set<String>([targetUnit.lowercased()])

            let candidatePool = askMode == 2 ? (sameLevel + sameCluster + fallback) : (sameCluster + sameLevel + fallback)
            for cand in candidatePool {
                if selectedOptions.count >= 4 { break }
                let candUnit = localizedCurrencyUnitName(for: cand)
                let candLower = candUnit.lowercased()
                if seenGroups.contains(cand.unitGroup) || seenLowerUnits.contains(candLower) {
                    continue
                }
                seenGroups.insert(cand.unitGroup)
                seenLowerUnits.insert(candLower)
                selectedOptions.append(candUnit)
            }

            let options = selectedOptions.shuffled()
            let correctIdx = options.firstIndex(of: targetUnit) ?? 0

            if askMode == 2 {
                return Question(
                    itemKey: itemKey,
                    text: target.symbol,
                    subtext: NSLocalizedString("prompt_currency_symbol", comment: "Which currency uses this symbol?"),
                    options: options,
                    correctIndex: correctIdx,
                    maxTime: maxTime
                )
            } else {
                return Question(
                    itemKey: itemKey,
                    text: quizCountryName(for: target),
                    subtext: NSLocalizedString("prompt_currency_of_country", comment: "What is the currency of:"),
                    options: options,
                    correctIndex: correctIdx,
                    maxTime: maxTime
                )
            }
        }
    }

    func generateWorldCurrencies(level: GameLevel, maxTime: Double) -> Question {
        let pool = currenciesPool(for: level)
        guard let target = pool.randomElement() ?? allCurrencies.first else {
            return Question(text: "United States", options: ["USD", "EUR", "GBP", "JPY"], correctIndex: 0, maxTime: maxTime)
        }
        return makeCurrencyQuestion(target: target, level: level, maxTime: maxTime)
    }

    // MARK: - 24. Greek Alphabet & Science Symbols (A5)

    var allGreekSymbolItems: [GreekSymbolItem] {
        Self.greekSymbolItemsStorage
    }

    private static let greekLetterDefs: [(lower: String, upper: String, names: [String: String], traps: [String])] = [
        ("α", "Α", ["en": "Alpha", "pl": "Alfa", "de": "Alpha", "es": "Alfa", "fr": "Alpha", "he": "אלפא"], ["α", "ά", "λ", "ο"]),
        ("β", "Β", ["en": "Beta", "pl": "Beta", "de": "Beta", "es": "Beta", "fr": "Bêta", "he": "בטא"], ["β", "δ", "θ", "ρ"]),
        ("γ", "Γ", ["en": "Gamma", "pl": "Gamma", "de": "Gamma", "es": "Gamma", "fr": "Gamma", "he": "גמא"], ["γ", "ν", "υ", "λ"]),
        ("δ", "Δ", ["en": "Delta", "pl": "Delta", "de": "Delta", "es": "Delta", "fr": "Delta", "he": "דלתא"], ["δ", "σ", "θ", "β"]),
        ("ε", "Ε", ["en": "Epsilon", "pl": "Epsilon", "de": "Epsilon", "es": "Épsilon", "fr": "Epsilon", "he": "אפסילון"], ["ε", "ξ", "ζ", "σ"]),
        ("ζ", "Ζ", ["en": "Zeta", "pl": "Zeta", "de": "Zeta", "es": "Zeta", "fr": "Zêta", "he": "זטא"], ["ζ", "ξ", "ε", "ς"]),
        ("η", "Η", ["en": "Eta", "pl": "Eta", "de": "Eta", "es": "Eta", "fr": "Êta", "he": "אטא"], ["η", "ν", "μ", "π"]),
        ("θ", "Θ", ["en": "Theta", "pl": "Theta", "de": "Theta", "es": "Theta", "fr": "Thêta", "he": "תטא"], ["θ", "φ", "δ", "ο"]),
        ("ι", "Ι", ["en": "Iota", "pl": "Jota", "de": "Iota", "es": "Iota", "fr": "Iota", "he": "יוטא"], ["ι", "γ", "υ", "τ"]),
        ("κ", "Κ", ["en": "Kappa", "pl": "Kappa", "de": "Kappa", "es": "Kappa", "fr": "Kappa", "he": "קפא"], ["κ", "χ", "λ", "μ"]),
        ("λ", "Λ", ["en": "Lambda", "pl": "Lambda", "de": "Lambda", "es": "Lambda", "fr": "Lambda", "he": "למבדא"], ["λ", "μ", "γ", "χ"]),
        ("μ", "Μ", ["en": "Mu", "pl": "Mi", "de": "My", "es": "Mu", "fr": "Mu", "he": "מו"], ["μ", "ν", "η", "υ"]),
        ("ν", "Ν", ["en": "Nu", "pl": "Ni", "de": "Ny", "es": "Nu", "fr": "Nu", "he": "נו"], ["ν", "υ", "η", "γ"]),
        ("ξ", "Ξ", ["en": "Xi", "pl": "Ksi", "de": "Xi", "es": "Xi", "fr": "Xi", "he": "קסי"], ["ξ", "ζ", "ε", "ψ"]),
        ("ο", "Ο", ["en": "Omicron", "pl": "Omikron", "de": "Omikron", "es": "Ómicron", "fr": "Omicron", "he": "אומיקרון"], ["ο", "σ", "ω", "θ"]),
        ("π", "Π", ["en": "Pi", "pl": "Pi", "de": "Pi", "es": "Pi", "fr": "Pi", "he": "פאי"], ["π", "τ", "η", "ω"]),
        ("ρ", "Ρ", ["en": "Rho", "pl": "Ro", "de": "Rho", "es": "Rho", "fr": "Rhô", "he": "רו"], ["ρ", "β", "φ", "σ"]),
        ("σ", "Σ", ["en": "Sigma", "pl": "Sigma", "de": "Sigma", "es": "Sigma", "fr": "Sigma", "he": "סיגמא"], ["σ", "δ", "ο", "ω"]),
        ("τ", "Τ", ["en": "Tau", "pl": "Tau", "de": "Tau", "es": "Tau", "fr": "Tau", "he": "טאו"], ["τ", "π", "γ", "ι"]),
        ("υ", "Υ", ["en": "Upsilon", "pl": "Ypsilon", "de": "Ypsilon", "es": "Ípsilon", "fr": "Upsilon", "he": "אופסילון"], ["υ", "ν", "γ", "μ"]),
        ("φ", "Φ", ["en": "Phi", "pl": "Fi", "de": "Phi", "es": "Fi", "fr": "Phi", "he": "פי"], ["φ", "ψ", "θ", "ρ"]),
        ("χ", "Χ", ["en": "Chi", "pl": "Chi", "de": "Chi", "es": "Ji", "fr": "Khi", "he": "כי"], ["χ", "κ", "λ", "ψ"]),
        ("ψ", "Ψ", ["en": "Psi", "pl": "Psi", "de": "Psi", "es": "Psi", "fr": "Psi", "he": "פסי"], ["ψ", "φ", "ω", "ξ"]),
        ("ω", "Ω", ["en": "Omega", "pl": "Omega", "de": "Omega", "es": "Omega", "fr": "Oméga", "he": "אומגה"], ["ω", "ο", "σ", "ψ"])
    ]

    private static let greekSymbolItemsStorage: [GreekSymbolItem] = {
        var items: [GreekSymbolItem] = []

        // Beginner (18): Most famous Greek & math symbols
        let beginnerIndices = [0, 1, 2, 3, 4, 7, 10, 11, 15, 16, 17, 18, 20, 23] // 14 lowercase
        for idx in beginnerIndices {
            let def = greekLetterDefs[idx]
            items.append(GreekSymbolItem(
                key: "greek_b_\(idx)",
                symbol: def.lower,
                names: def.names,
                level: .beginner,
                askForSymbol: false,
                promptKey: "prompt_greek_symbol_name",
                symbolDistractors: def.traps
            ))
        }
        let beginnerUpper = [(3, "Δ"), (17, "Σ"), (23, "Ω"), (15, "Π")]
        for (idx, sym) in beginnerUpper {
            let def = greekLetterDefs[idx]
            items.append(GreekSymbolItem(
                key: "greek_b_u_\(idx)",
                symbol: sym,
                names: def.names,
                level: .beginner,
                askForSymbol: false,
                promptKey: "prompt_greek_symbol_name",
                symbolDistractors: [def.upper, "Γ", "Λ", "Θ", "Φ"]
            ))
        }

        // Easy (24): All 24 lowercase Greek letters -> name
        for (idx, def) in greekLetterDefs.enumerated() {
            items.append(GreekSymbolItem(
                key: "greek_e_\(idx)",
                symbol: def.lower,
                names: def.names,
                level: .easy,
                askForSymbol: false,
                promptKey: "prompt_greek_symbol_name",
                symbolDistractors: def.traps
            ))
        }

        // Medium (24): All 24 uppercase Greek letters -> name
        let upperTraps = ["Δ", "Σ", "Ω", "Π", "Γ", "Λ", "Θ", "Φ", "Ψ", "Ξ", "Η", "Ν", "Ρ", "Β", "Χ", "Τ"]
        for (idx, def) in greekLetterDefs.enumerated() {
            items.append(GreekSymbolItem(
                key: "greek_m_\(idx)",
                symbol: def.upper,
                names: def.names,
                level: .medium,
                askForSymbol: false,
                promptKey: "prompt_greek_symbol_name",
                symbolDistractors: upperTraps
            ))
        }

        // Hard (24): Name -> lowercase Greek symbol
        for (idx, def) in greekLetterDefs.enumerated() {
            items.append(GreekSymbolItem(
                key: "greek_h_\(idx)",
                symbol: def.lower,
                names: def.names,
                level: .hard,
                askForSymbol: true,
                promptKey: "prompt_greek_name_symbol",
                symbolDistractors: def.traps
            ))
        }

        // Ultimate (20): Math & logic symbols
        let mathSymbols: [(String, [String: String])] = [
            ("∞", ["en": "Infinity", "pl": "Nieskończoność", "de": "Unendlichkeit", "es": "Infinito", "fr": "Infini", "he": "אינסוף"]),
            ("≈", ["en": "Approximately equal", "pl": "W przybliżeniu równe", "de": "Ungefähr gleich", "es": "Aproximadamente igual", "fr": "Environ égal", "he": "שווה בקירוב"]),
            ("≠", ["en": "Not equal", "pl": "Różne od", "de": "Ungleich", "es": "Distinto de", "fr": "Différent de", "he": "לא שווה"]),
            ("≤", ["en": "Less than or equal", "pl": "Mniejsze lub równe", "de": "Kleiner oder gleich", "es": "Menor o igual", "fr": "Inférieur ou égal", "he": "קטן או שווה"]),
            ("≥", ["en": "Greater than or equal", "pl": "Większe lub równe", "de": "Größer oder gleich", "es": "Mayor o igual", "fr": "Supérieur ou égal", "he": "גדול או שווה"]),
            ("∑", ["en": "Summation", "pl": "Suma szeregu", "de": "Summe", "es": "Sumatoria", "fr": "Somme", "he": "סכום"]),
            ("∏", ["en": "Product", "pl": "Iloczyn", "de": "Produkt", "es": "Productoria", "fr": "Produit", "he": "מכפלה"]),
            ("∫", ["en": "Integral", "pl": "Całka", "de": "Integral", "es": "Integral", "fr": "Intégrale", "he": "אינטגרל"]),
            ("∂", ["en": "Partial derivative", "pl": "Pochodna cząstkowa", "de": "Partielle Ableitung", "es": "Derivada parcial", "fr": "Dérivée partielle", "he": "נגזרת חלקית"]),
            ("∇", ["en": "Nabla / Gradient", "pl": "Nabla / Gradient", "de": "Nabla / Gradient", "es": "Nabla / Gradiente", "fr": "Nabla / Gradient", "he": "נבלה / גרדיאנט"]),
            ("∀", ["en": "For all", "pl": "Dla każdego", "de": "Für alle", "es": "Para todo", "fr": "Pour tout", "he": "לכל"]),
            ("∃", ["en": "There exists", "pl": "Istnieje", "de": "Es existiert", "es": "Existe", "fr": "Il existe", "he": "קיים"]),
            ("∈", ["en": "Element of", "pl": "Należy do zbioru", "de": "Element von", "es": "Pertenece a", "fr": "Appartient à", "he": "שייך לקבוצה"]),
            ("∉", ["en": "Not an element of", "pl": "Nie należy do zbioru", "de": "Kein Element von", "es": "No pertenece a", "fr": "N'appartient pas à", "he": "לא שייך לקבוצה"]),
            ("∪", ["en": "Union", "pl": "Suma zbiorów", "de": "Vereinigung", "es": "Unión", "fr": "Union", "he": "איחוד"]),
            ("∩", ["en": "Intersection", "pl": "Część wspólna", "de": "Schnittmenge", "es": "Intersección", "fr": "Intersection", "he": "חיתוך"]),
            ("⊂", ["en": "Subset of", "pl": "Podzbiór", "de": "Teilmenge von", "es": "Subconjunto de", "fr": "Sous-ensemble de", "he": "תת-קבוצה של"]),
            ("⊥", ["en": "Perpendicular", "pl": "Prostopadłe", "de": "Senkrecht", "es": "Perpendicular", "fr": "Perpendiculaire", "he": "מאונך"]),
            ("∥", ["en": "Parallel", "pl": "Równoległe", "de": "Parallel", "es": "Paralelo", "fr": "Parallèle", "he": "מקביל"]),
            ("∝", ["en": "Proportional to", "pl": "Proporcjonalne do", "de": "Proportional zu", "es": "Proporcional a", "fr": "Proportionnel à", "he": "יחסי ל"])
        ]
        for (idx, entry) in mathSymbols.enumerated() {
            items.append(GreekSymbolItem(
                key: "greek_u_\(idx)",
                symbol: entry.0,
                names: entry.1,
                level: .ultimate,
                askForSymbol: false,
                promptKey: "prompt_math_symbol_name",
                symbolDistractors: []
            ))
        }

        // Godlike (20): Standard science meanings
        let scienceMeanings: [(String, [String: String])] = [
            ("λ", ["en": "Wavelength", "pl": "Długość fali", "de": "Wellenlänge", "es": "Longitud de onda", "fr": "Longueur d'onde", "he": "אורך גל"]),
            ("ρ", ["en": "Density", "pl": "Gęstość", "de": "Dichte", "es": "Densidad", "fr": "Masse volumique", "he": "צפיפות"]),
            ("Ω", ["en": "Electrical resistance (Ohm)", "pl": "Opór elektryczny (om)", "de": "Elektrischer Widerstand (Ohm)", "es": "Resistencia eléctrica (ohmio)", "fr": "Résistance électrique (ohm)", "he": "התנגדות חשמלית (אוהם)"]),
            ("η", ["en": "Efficiency", "pl": "Sprawność", "de": "Wirkungsgrad", "es": "Rendimiento", "fr": "Rendement", "he": "נצילות"]),
            ("ω", ["en": "Angular velocity", "pl": "Prędkość kątowa", "de": "Winkelgeschwindigkeit", "es": "Velocidad angular", "fr": "Vitesse angulaire", "he": "מהירות זוויתית"]),
            ("μ", ["en": "Coefficient of friction / Micro", "pl": "Współczynnik tarcia / Mikro", "de": "Reibungskoeffizient / Mikro", "es": "Coeficiente de fricción / Micro", "fr": "Coefficient de frottement / Micro", "he": "מקדם חיכוך / מיקרו"]),
            ("ν", ["en": "Frequency", "pl": "Częstotliwość", "de": "Frequenz", "es": "Frecuencia", "fr": "Fréquence", "he": "תדירות"]),
            ("τ", ["en": "Torque / Half-life constant", "pl": "Moment siły / Stała czasowa", "de": "Drehmoment / Zeitkonstante", "es": "Torque / Constante de tiempo", "fr": "Couple / Constante de temps", "he": "מומנט כוח / קבוע זמן"]),
            ("Φ", ["en": "Magnetic flux", "pl": "Strumień magnetyczny", "de": "Magnetischer Fluss", "es": "Flujo magnético", "fr": "Flux magnétique", "he": "שטף מגנטי"]),
            ("Ψ", ["en": "Wave function", "pl": "Funkcja falowa", "de": "Wellenfunktion", "es": "Función de onda", "fr": "Fonction d'onde", "he": "פונקציית גל"]),
            ("Δ", ["en": "Change / Difference", "pl": "Przyrost / Różnica", "de": "Änderung / Differenz", "es": "Cambio / Diferencia", "fr": "Variation / Différence", "he": "שינוי / הפרש"]),
            ("Σ", ["en": "Total sum", "pl": "Suma całkowita", "de": "Gesamtsumme", "es": "Suma total", "fr": "Somme totale", "he": "סכום כולל"]),
            ("ε₀", ["en": "Vacuum permittivity", "pl": "Przenikalność próżni", "de": "Elektrische Feldkonstante", "es": "Permitividad del vacío", "fr": "Permittivité du vide", "he": "מקדם הדיאלקטריות של הריק"]),
            ("σ", ["en": "Standard deviation / Stress", "pl": "Odchylenie standardowe / Naprężenie", "de": "Standardabweichung / Spannung", "es": "Desviación estándar / Tensión", "fr": "Écart-type / Contrainte", "he": "סטיית תקן / מאמץ"]),
            ("α", ["en": "Angular acceleration / Alpha decay", "pl": "Przyspieszenie kątowe / Rozpad alfa", "de": "Winkelbeschleunigung / Alphazerfall", "es": "Aceleración angular / Desintegración alfa", "fr": "Accélération angulaire / Désintégration alpha", "he": "תאוצה זוויתית / דעיכת אלפא"]),
            ("β", ["en": "Beta particle / Electron", "pl": "Cząstka beta / Elektron", "de": "Betateilchen / Elektron", "es": "Partícula beta / Electrón", "fr": "Particule bêta / Électron", "he": "חלקיק בטא / אלקטרון"]),
            ("γ", ["en": "Gamma ray / Lorentz factor", "pl": "Promieniowanie gamma / Czynnik Lorentza", "de": "Gammastrahlung / Lorentzfaktor", "es": "Rayos gamma / Factor de Lorentz", "fr": "Rayon gamma / Facteur de Lorentz", "he": "קרינת גמא / פקטור לורנץ"]),
            ("θ", ["en": "Angle", "pl": "Kąt", "de": "Winkel", "es": "Ángulo", "fr": "Angle", "he": "זווית"]),
            ("κ", ["en": "Thermal conductivity", "pl": "Przewodność cieplna", "de": "Wärmeleitfähigkeit", "es": "Conductividad térmica", "fr": "Conductivité thermique", "he": "מוליכות תרמית"]),
            ("π", ["en": "Ratio of circumference to diameter", "pl": "Stosunek obwodu do średnicy", "de": "Verhältnis Umfang zu Durchmesser", "es": "Razón circunferencia-diámetro", "fr": "Rapport circonférence-diamètre", "he": "יחס היקף לקוטר"])
        ]
        for (idx, entry) in scienceMeanings.enumerated() {
            items.append(GreekSymbolItem(
                key: "greek_g_\(idx)",
                symbol: entry.0,
                names: entry.1,
                level: .godlike,
                askForSymbol: false,
                promptKey: "prompt_science_symbol_meaning",
                symbolDistractors: []
            ))
        }

        return items
    }()

    func localizedGreekName(for item: GreekSymbolItem) -> String {
        let lang = currentPreferredLanguageCode()
        return item.names[lang] ?? item.names["en"] ?? item.symbol
    }

    func greekPool(for level: GameLevel) -> [GreekSymbolItem] {
        allGreekSymbolItems.filter { $0.level == level }
    }

    func makeGreekQuestion(from item: GreekSymbolItem, level: GameLevel, maxTime: Double) -> Question {
        let pool = greekPool(for: level)
        if item.askForSymbol {
            let promptText = localizedGreekName(for: item)
            let fallbackSymbols = allGreekSymbolItems.filter { $0.level == .easy && $0.symbol != item.symbol }.map { $0.symbol }
            let distractors = item.symbolDistractors.filter { $0 != item.symbol } + fallbackSymbols
            let options = makeStringOptions(correct: item.symbol, distractors: distractors)
            let correctIdx = options.firstIndex(of: item.symbol) ?? 0
            return Question(
                itemKey: item.key,
                text: promptText,
                subtext: NSLocalizedString(item.promptKey, comment: ""),
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime
            )
        } else {
            let correctName = localizedGreekName(for: item)
            let sameLevelNames = pool.filter { $0.key != item.key }.map { localizedGreekName(for: $0) }
            let allNames = allGreekSymbolItems.filter { $0.key != item.key }.map { localizedGreekName(for: $0) }
            let options = makeStringOptions(correct: correctName, distractors: sameLevelNames + allNames)
            let correctIdx = options.firstIndex(of: correctName) ?? 0
            return Question(
                itemKey: item.key,
                text: item.symbol,
                subtext: NSLocalizedString(item.promptKey, comment: ""),
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime
            )
        }
    }

    func generateGreekAlphabet(level: GameLevel, maxTime: Double) -> Question {
        let pool = greekPool(for: level)
        guard let item = pool.randomElement() ?? allGreekSymbolItems.first else {
            return Question(text: "α", options: ["Alpha", "Beta", "Gamma", "Delta"], correctIndex: 0, maxTime: maxTime)
        }
        return makeGreekQuestion(from: item, level: level, maxTime: maxTime)
    }

    // MARK: - 25. Physics Units & Formulas (A6)

    var allPhysicsItems: [PhysicsItem] {
        Self.physicsItemsStorage
    }

    private static let physicsItemsStorage: [PhysicsItem] = [
        // Beginner (18): SI Base Units & Everyday Units -> Physical Quantity
        PhysicsItem(key: "phys_b_0", expression: "m", questionText: "m", subtextKey: "prompt_physics_unit_quantity", answer: "Length", localizedAnswers: ["en": "Length", "pl": "Długość", "de": "Länge", "es": "Longitud", "fr": "Longueur", "he": "אורך"], distractors: ["Mass", "Time", "Temperature", "Speed"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_1", expression: "kg", questionText: "kg", subtextKey: "prompt_physics_unit_quantity", answer: "Mass", localizedAnswers: ["en": "Mass", "pl": "Masa", "de": "Masse", "es": "Masa", "fr": "Masse", "he": "מסה"], distractors: ["Force", "Length", "Volume", "Density"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_2", expression: "s", questionText: "s", subtextKey: "prompt_physics_unit_quantity", answer: "Time", localizedAnswers: ["en": "Time", "pl": "Czas", "de": "Zeit", "es": "Tiempo", "fr": "Temps", "he": "זמן"], distractors: ["Speed", "Length", "Frequency", "Mass"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_3", expression: "K", questionText: "K", subtextKey: "prompt_physics_unit_quantity", answer: "Temperature", localizedAnswers: ["en": "Temperature", "pl": "Temperatura", "de": "Temperatur", "es": "Temperatura", "fr": "Température", "he": "טמפרטורה"], distractors: ["Energy", "Mass", "Pressure", "Current"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_4", expression: "A", questionText: "A", subtextKey: "prompt_physics_unit_quantity", answer: "Electric current", localizedAnswers: ["en": "Electric current", "pl": "Natężenie prądu", "de": "Elektrische Stromstärke", "es": "Corriente eléctrica", "fr": "Courant électrique", "he": "זרם חשמלי"], distractors: ["Voltage", "Resistance", "Power", "Charge"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_5", expression: "mol", questionText: "mol", subtextKey: "prompt_physics_unit_quantity", answer: "Amount of substance", localizedAnswers: ["en": "Amount of substance", "pl": "Liczność materii", "de": "Stoffmenge", "es": "Cantidad de sustancia", "fr": "Quantité de matière", "he": "כמות חומר"], distractors: ["Mass", "Volume", "Density", "Temperature"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_6", expression: "cd", questionText: "cd", subtextKey: "prompt_physics_unit_quantity", answer: "Luminous intensity", localizedAnswers: ["en": "Luminous intensity", "pl": "Światłość", "de": "Lichtstärke", "es": "Intensidad luminosa", "fr": "Intensité lumineuse", "he": "עוצמת הארה"], distractors: ["Electric current", "Frequency", "Power", "Pressure"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_7", expression: "N", questionText: "N", subtextKey: "prompt_physics_unit_quantity", answer: "Force", localizedAnswers: ["en": "Force", "pl": "Siła", "de": "Kraft", "es": "Fuerza", "fr": "Force", "he": "כוח"], distractors: ["Energy", "Power", "Mass", "Pressure"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_8", expression: "°C", questionText: "°C", subtextKey: "prompt_physics_unit_quantity", answer: "Temperature", localizedAnswers: ["en": "Temperature", "pl": "Temperatura", "de": "Temperatur", "es": "Temperatura", "fr": "Température", "he": "טמפרטורה"], distractors: ["Heat", "Pressure", "Angle", "Charge"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_9", expression: "m/s", questionText: "\u{2066}m/s\u{2069}", subtextKey: "prompt_physics_unit_quantity", answer: "Speed", localizedAnswers: ["en": "Speed", "pl": "Prędkość", "de": "Geschwindigkeit", "es": "Velocidad", "fr": "Vitesse", "he": "מהירות"], distractors: ["Acceleration", "Distance", "Force", "Frequency"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_10", expression: "m²", questionText: "\u{2066}m²\u{2069}", subtextKey: "prompt_physics_unit_quantity", answer: "Area", localizedAnswers: ["en": "Area", "pl": "Pole powierzchni", "de": "Fläche", "es": "Área", "fr": "Surface", "he": "שטח"], distractors: ["Volume", "Length", "Perimeter", "Density"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_11", expression: "m³", questionText: "\u{2066}m³\u{2069}", subtextKey: "prompt_physics_unit_quantity", answer: "Volume", localizedAnswers: ["en": "Volume", "pl": "Objętość", "de": "Volumen", "es": "Volumen", "fr": "Volume", "he": "נפח"], distractors: ["Area", "Mass", "Density", "Length"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_12", expression: "m/s²", questionText: "\u{2066}m/s²\u{2069}", subtextKey: "prompt_physics_unit_quantity", answer: "Acceleration", localizedAnswers: ["en": "Acceleration", "pl": "Przyspieszenie", "de": "Beschleunigung", "es": "Aceleración", "fr": "Accélération", "he": "תאוצה"], distractors: ["Speed", "Force", "Momentum", "Power"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_13", expression: "kg/m³", questionText: "\u{2066}kg/m³\u{2069}", subtextKey: "prompt_physics_unit_quantity", answer: "Density", localizedAnswers: ["en": "Density", "pl": "Gęstość", "de": "Dichte", "es": "Densidad", "fr": "Masse volumique", "he": "צפיפות"], distractors: ["Mass", "Volume", "Pressure", "Force"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_14", expression: "L", questionText: "L", subtextKey: "prompt_physics_unit_quantity", answer: "Volume", localizedAnswers: ["en": "Volume", "pl": "Objętość", "de": "Volumen", "es": "Volumen", "fr": "Volume", "he": "נפח"], distractors: ["Length", "Mass", "Area", "Density"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_15", expression: "g", questionText: "g", subtextKey: "prompt_physics_unit_quantity", answer: "Mass", localizedAnswers: ["en": "Mass", "pl": "Masa", "de": "Masse", "es": "Masa", "fr": "Masse", "he": "מסה"], distractors: ["Gravity", "Force", "Length", "Time"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_16", expression: "km/h", questionText: "\u{2066}km/h\u{2069}", subtextKey: "prompt_physics_unit_quantity", answer: "Speed", localizedAnswers: ["en": "Speed", "pl": "Prędkość", "de": "Geschwindigkeit", "es": "Velocidad", "fr": "Vitesse", "he": "מהירות"], distractors: ["Distance", "Acceleration", "Time", "Power"], localizedDistractors: nil, level: .beginner),
        PhysicsItem(key: "phys_b_17", expression: "h", questionText: "h", subtextKey: "prompt_physics_unit_quantity", answer: "Time", localizedAnswers: ["en": "Time", "pl": "Czas", "de": "Zeit", "es": "Tiempo", "fr": "Temps", "he": "זמן"], distractors: ["Height", "Frequency", "Length", "Speed"], localizedDistractors: nil, level: .beginner),

        // Easy (18): Derived SI Units -> Physical Quantity
        PhysicsItem(key: "phys_e_0", expression: "J", questionText: "J", subtextKey: "prompt_physics_unit_quantity", answer: "Energy / Work", localizedAnswers: ["en": "Energy / Work", "pl": "Energia / Praca", "de": "Energie / Arbeit", "es": "Energía / Trabajo", "fr": "Énergie / Travail", "he": "אנרגיה / עבודה"], distractors: ["Power", "Force", "Pressure", "Charge"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_1", expression: "W", questionText: "W", subtextKey: "prompt_physics_unit_quantity", answer: "Power", localizedAnswers: ["en": "Power", "pl": "Moc", "de": "Leistung", "es": "Potencia", "fr": "Puissance", "he": "הספק"], distractors: ["Energy / Work", "Voltage", "Force", "Current"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_2", expression: "Pa", questionText: "Pa", subtextKey: "prompt_physics_unit_quantity", answer: "Pressure", localizedAnswers: ["en": "Pressure", "pl": "Ciśnienie", "de": "Druck", "es": "Presión", "fr": "Pression", "he": "לחץ"], distractors: ["Force", "Power", "Density", "Energy / Work"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_3", expression: "Hz", questionText: "Hz", subtextKey: "prompt_physics_unit_quantity", answer: "Frequency", localizedAnswers: ["en": "Frequency", "pl": "Częstotliwość", "de": "Frequenz", "es": "Frecuencia", "fr": "Fréquence", "he": "תדירות"], distractors: ["Period", "Speed", "Power", "Resistance"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_4", expression: "V", questionText: "V", subtextKey: "prompt_physics_unit_quantity", answer: "Voltage", localizedAnswers: ["en": "Voltage", "pl": "Napięcie elektryczne", "de": "Elektrische Spannung", "es": "Voltaje / Tensión", "fr": "Tension électrique", "he": "מתח חשמלי"], distractors: ["Electric current", "Power", "Resistance", "Charge"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_5", expression: "Ω", questionText: "Ω", subtextKey: "prompt_physics_unit_quantity", answer: "Resistance", localizedAnswers: ["en": "Resistance", "pl": "Opór elektryczny", "de": "Elektrischer Widerstand", "es": "Resistencia eléctrica", "fr": "Résistance électrique", "he": "התנגדות חשמלית"], distractors: ["Voltage", "Capacitance", "Power", "Frequency"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_6", expression: "C", questionText: "C", subtextKey: "prompt_physics_unit_quantity", answer: "Electric charge", localizedAnswers: ["en": "Electric charge", "pl": "Ładunek elektryczny", "de": "Elektrische Ladung", "es": "Carga eléctrica", "fr": "Charge électrique", "he": "מטען חשמלי"], distractors: ["Capacitance", "Electric current", "Temperature", "Voltage"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_7", expression: "T", questionText: "T", subtextKey: "prompt_physics_unit_quantity", answer: "Magnetic flux density", localizedAnswers: ["en": "Magnetic flux density", "pl": "Indukcja magnetyczna", "de": "Magnetische Flussdichte", "es": "Densidad de flujo magnético", "fr": "Densité de flux magnétique", "he": "צפיפות שטף מגנטי"], distractors: ["Temperature", "Time", "Pressure", "Torque"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_8", expression: "Wb", questionText: "Wb", subtextKey: "prompt_physics_unit_quantity", answer: "Magnetic flux", localizedAnswers: ["en": "Magnetic flux", "pl": "Strumień magnetyczny", "de": "Magnetischer Fluss", "es": "Flujo magnético", "fr": "Flux magnétique", "he": "שטף מגנטי"], distractors: ["Power", "Voltage", "Resistance", "Inductance"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_9", expression: "F", questionText: "F", subtextKey: "prompt_physics_unit_quantity", answer: "Capacitance", localizedAnswers: ["en": "Capacitance", "pl": "Pojemność elektryczna", "de": "Elektrische Kapazität", "es": "Capacitancia", "fr": "Capacité électrique", "he": "קיבול חשמלי"], distractors: ["Force", "Frequency", "Resistance", "Inductance"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_10", expression: "H", questionText: "H", subtextKey: "prompt_physics_unit_quantity", answer: "Inductance", localizedAnswers: ["en": "Inductance", "pl": "Indukcyjność", "de": "Induktivität", "es": "Inductancia", "fr": "Inductance", "he": "השראות"], distractors: ["Capacitance", "Resistance", "Power", "Frequency"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_11", expression: "lx", questionText: "lx", subtextKey: "prompt_physics_unit_quantity", answer: "Illuminance", localizedAnswers: ["en": "Illuminance", "pl": "Natężenie oświetlenia", "de": "Beleuchtungsstärke", "es": "Iluminancia", "fr": "Éclairement lumineux", "he": "עוצמת הארה (לוקס)"], distractors: ["Frequency", "Pressure", "Power", "Radiation"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_12", expression: "lm", questionText: "lm", subtextKey: "prompt_physics_unit_quantity", answer: "Luminous flux", localizedAnswers: ["en": "Luminous flux", "pl": "Strumień świetlny", "de": "Lichtstrom", "es": "Flujo luminoso", "fr": "Flux lumineux", "he": "שטף אור"], distractors: ["Magnetic flux", "Power", "Illuminance", "Frequency"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_13", expression: "Bq", questionText: "Bq", subtextKey: "prompt_physics_unit_quantity", answer: "Radioactivity", localizedAnswers: ["en": "Radioactivity", "pl": "Aktywność promieniotwórcza", "de": "Radioaktivität", "es": "Radiactividad", "fr": "Radioactivité", "he": "רדיואקטיביות"], distractors: ["Pressure", "Frequency", "Capacitance", "Illuminance"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_14", expression: "Gy", questionText: "Gy", subtextKey: "prompt_physics_unit_quantity", answer: "Absorbed dose", localizedAnswers: ["en": "Absorbed dose", "pl": "Dawka pochłonięta", "de": "Energiedosis", "es": "Dosis absorbida", "fr": "Dose absorbée", "he": "מנת קרינה נספגת"], distractors: ["Radioactivity", "Pressure", "Power", "Capacitance"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_15", expression: "rad", questionText: "rad", subtextKey: "prompt_physics_unit_quantity", answer: "Plane angle", localizedAnswers: ["en": "Plane angle", "pl": "Kąt płaski", "de": "Ebener Winkel", "es": "Ángulo plano", "fr": "Angle plan", "he": "זווית מישורית"], distractors: ["Radioactivity", "Frequency", "Length", "Area"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_16", expression: "kWh", questionText: "kWh", subtextKey: "prompt_physics_unit_quantity", answer: "Energy / Work", localizedAnswers: ["en": "Energy / Work", "pl": "Energia / Praca", "de": "Energie / Arbeit", "es": "Energía / Trabajo", "fr": "Énergie / Travail", "he": "אנרגיה / עבודה"], distractors: ["Power", "Voltage", "Electric current", "Frequency"], localizedDistractors: nil, level: .easy),
        PhysicsItem(key: "phys_e_17", expression: "N·m", questionText: "\u{2066}N·m\u{2069}", subtextKey: "prompt_physics_unit_quantity", answer: "Torque / Work", localizedAnswers: ["en": "Torque / Work", "pl": "Moment siły / Praca", "de": "Drehmoment / Arbeit", "es": "Torque / Trabajo", "fr": "Couple / Travail", "he": "מומנט כוח / עבודה"], distractors: ["Pressure", "Power", "Force", "Momentum"], localizedDistractors: nil, level: .easy),

        // Medium (18): Mechanics Formulas
        PhysicsItem(key: "phys_m_0", expression: "v =", questionText: "\u{2066}v = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "s / t", localizedAnswers: nil, distractors: ["s · t", "t / s", "a · t²", "m · a"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_1", expression: "s =", questionText: "\u{2066}s = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "v · t", localizedAnswers: nil, distractors: ["v / t", "t / v", "F · a", "m / V"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_2", expression: "a =", questionText: "\u{2066}a = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "Δv / t", localizedAnswers: nil, distractors: ["v · t", "s / t", "m · F", "t / Δv"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_3", expression: "F =", questionText: "\u{2066}F = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "m · a", localizedAnswers: nil, distractors: ["m / a", "a / m", "m · v", "p · A"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_4", expression: "ρ =", questionText: "\u{2066}ρ = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "m / V", localizedAnswers: nil, distractors: ["m · V", "V / m", "F / A", "m · g"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_5", expression: "m (ρ,V) =", questionText: "\u{2066}m = ? (ρ, V)\u{2069}", subtextKey: "prompt_physics_formula", answer: "ρ · V", localizedAnswers: nil, distractors: ["ρ / V", "V / ρ", "F · a", "p · V"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_6", expression: "p (F,A) =", questionText: "\u{2066}p = ? (F, A)\u{2069}", subtextKey: "prompt_physics_formula", answer: "F / A", localizedAnswers: nil, distractors: ["F · A", "A / F", "m / V", "F · s"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_7", expression: "W =", questionText: "\u{2066}W = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "F · s", localizedAnswers: nil, distractors: ["F / s", "s / F", "m · a", "P · v"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_8", expression: "P (W,t) =", questionText: "\u{2066}P = ? (W, t)\u{2069}", subtextKey: "prompt_physics_formula", answer: "W / t", localizedAnswers: nil, distractors: ["W · t", "t / W", "F · t", "E · t"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_9", expression: "p (m,v) =", questionText: "\u{2066}p = ? (m, v)\u{2069}", subtextKey: "prompt_physics_formula", answer: "m · v", localizedAnswers: nil, distractors: ["m / v", "½ m v²", "m · a", "v / m"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_10", expression: "Fg =", questionText: "\u{2066}Fg = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "m · g", localizedAnswers: nil, distractors: ["m / g", "g / m", "m · g · h", "½ m g²"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_11", expression: "f (T) =", questionText: "\u{2066}f = ? (T)\u{2069}", subtextKey: "prompt_physics_formula", answer: "1 / T", localizedAnswers: nil, distractors: ["T²", "2π · T", "1 / T²", "T / 2"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_12", expression: "Ep =", questionText: "\u{2066}Ep = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "m · g · h", localizedAnswers: nil, distractors: ["½ m v²", "m · g / h", "m · a · t", "g · h"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_13", expression: "Ek =", questionText: "\u{2066}Ek = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "½ m v²", localizedAnswers: nil, distractors: ["m v²", "½ m v", "m g h", "2 m v²"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_14", expression: "M (F,r) =", questionText: "\u{2066}M = ? (F, r)\u{2069}", subtextKey: "prompt_physics_formula", answer: "F · r", localizedAnswers: nil, distractors: ["F / r", "r / F", "F · r²", "½ F r"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_15", expression: "p_hydro =", questionText: "\u{2066}p = ? (ρ, g, h)\u{2069}", subtextKey: "prompt_physics_formula", answer: "ρ · g · h", localizedAnswers: nil, distractors: ["ρ · g / h", "m · g · h", "ρ / (g · h)", "½ ρ g h"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_16", expression: "F_arch =", questionText: "\u{2066}Fb = ? (ρ, g, V)\u{2069}", subtextKey: "prompt_physics_formula", answer: "ρ · g · V", localizedAnswers: nil, distractors: ["ρ · V / g", "m · V · g", "g · V / ρ", "ρ / V"], localizedDistractors: nil, level: .medium),
        PhysicsItem(key: "phys_m_17", expression: "F_hooke =", questionText: "\u{2066}F = ? (k, x)\u{2069}", subtextKey: "prompt_physics_formula", answer: "k · x", localizedAnswers: nil, distractors: ["k / x", "½ k x²", "x / k", "k · x²"], localizedDistractors: nil, level: .medium),

        // Hard (18): Electricity, Waves, Optics & Thermodynamics
        PhysicsItem(key: "phys_h_0", expression: "U (I,R) =", questionText: "\u{2066}U = ? (I, R)\u{2069}", subtextKey: "prompt_physics_formula", answer: "I · R", localizedAnswers: nil, distractors: ["I / R", "R / I", "I² · R", "P / R"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_1", expression: "I (U,R) =", questionText: "\u{2066}I = ? (U, R)\u{2069}", subtextKey: "prompt_physics_formula", answer: "U / R", localizedAnswers: nil, distractors: ["U · R", "R / U", "U² / R", "P · U"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_2", expression: "P (U,I) =", questionText: "\u{2066}P = ? (U, I)\u{2069}", subtextKey: "prompt_physics_formula", answer: "U · I", localizedAnswers: nil, distractors: ["U / I", "I / U", "U² · I", "U · I²"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_3", expression: "P (I,R) =", questionText: "\u{2066}P = ? (I, R)\u{2069}", subtextKey: "prompt_physics_formula", answer: "I² · R", localizedAnswers: nil, distractors: ["I · R", "I · R²", "R / I²", "I² / R"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_4", expression: "q (I,t) =", questionText: "\u{2066}q = ? (I, t)\u{2069}", subtextKey: "prompt_physics_formula", answer: "I · t", localizedAnswers: nil, distractors: ["I / t", "t / I", "U · t", "I² · t"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_5", expression: "v (λ,f) =", questionText: "\u{2066}v = ? (λ, f)\u{2069}", subtextKey: "prompt_physics_formula", answer: "λ · f", localizedAnswers: nil, distractors: ["λ / f", "f / λ", "λ · f²", "1 / (λ · f)"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_6", expression: "λ (v,f) =", questionText: "\u{2066}λ = ? (v, f)\u{2069}", subtextKey: "prompt_physics_formula", answer: "v / f", localizedAnswers: nil, distractors: ["v · f", "f / v", "v / f²", "v · T²"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_7", expression: "Q (m,c,ΔT) =", questionText: "\u{2066}Q = ? (m, c, ΔT)\u{2069}", subtextKey: "prompt_physics_formula", answer: "m · c · ΔT", localizedAnswers: nil, distractors: ["m · c / ΔT", "c · ΔT / m", "½ m c ΔT²", "m · ΔT"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_8", expression: "pV =", questionText: "\u{2066}p · V = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "n · R · T", localizedAnswers: nil, distractors: ["n · R / T", "m · R · T²", "R · T / n", "½ n R T"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_9", expression: "E =", questionText: "\u{2066}E = ? (m, c)\u{2069}", subtextKey: "prompt_physics_formula", answer: "m · c²", localizedAnswers: nil, distractors: ["½ m c²", "m · c", "m / c²", "2 m c²"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_10", expression: "E_photon =", questionText: "\u{2066}E = ? (h, f)\u{2069}", subtextKey: "prompt_physics_formula", answer: "h · f", localizedAnswers: nil, distractors: ["h / f", "f / h", "h · f²", "½ h f"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_11", expression: "C (Q,U) =", questionText: "\u{2066}C = ? (Q, U)\u{2069}", subtextKey: "prompt_physics_formula", answer: "Q / U", localizedAnswers: nil, distractors: ["Q · U", "U / Q", "½ Q U²", "Q² / U"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_12", expression: "R_series =", questionText: "\u{2066}R_series(R₁, R₂) = ?\u{2069}", subtextKey: "prompt_physics_formula", answer: "R₁ + R₂", localizedAnswers: nil, distractors: ["R₁ · R₂", "(R₁·R₂)/(R₁+R₂)", "|R₁ - R₂|", "2(R₁ + R₂)"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_13", expression: "n (c,v) =", questionText: "\u{2066}n = ? (c, v)\u{2069}", subtextKey: "prompt_physics_formula", answer: "c / v", localizedAnswers: nil, distractors: ["v / c", "c · v", "c² / v", "1 / (c · v)"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_14", expression: "D (f) =", questionText: "\u{2066}D = ? (f)\u{2069}", subtextKey: "prompt_physics_formula", answer: "1 / f", localizedAnswers: nil, distractors: ["2 · f", "f²", "1 / f²", "π · f"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_15", expression: "Fc =", questionText: "\u{2066}Fc = ? (m, v, r)\u{2069}", subtextKey: "prompt_physics_formula", answer: "m · v² / r", localizedAnswers: nil, distractors: ["m · v / r", "m · r / v²", "½ m v² / r", "m · v² · r"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_16", expression: "E_el =", questionText: "\u{2066}E_spring = ? (k, x)\u{2069}", subtextKey: "prompt_physics_formula", answer: "½ k x²", localizedAnswers: nil, distractors: ["k · x", "k · x²", "2 k x²", "½ k / x"], localizedDistractors: nil, level: .hard),
        PhysicsItem(key: "phys_h_17", expression: "R (U,I) =", questionText: "\u{2066}R = ? (U, I)\u{2069}", subtextKey: "prompt_physics_formula", answer: "U / I", localizedAnswers: nil, distractors: ["U · I", "I / U", "U² · I", "I² / U"], localizedDistractors: nil, level: .hard),

        // Ultimate (18): SI Base Unit Equivalences
        PhysicsItem(key: "phys_u_0", expression: "1 N =", questionText: "\u{2066}1 N = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "kg·m/s²", localizedAnswers: nil, distractors: ["kg·m²/s²", "kg·m/s", "kg/m·s²", "g·m/s²"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_1", expression: "1 J =", questionText: "\u{2066}1 J = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "N·m", localizedAnswers: nil, distractors: ["N/m", "N·s", "W·s²", "Pa·m"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_2", expression: "1 J (SI) =", questionText: "\u{2066}1 J = ? (SI)\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "kg·m²/s²", localizedAnswers: nil, distractors: ["kg·m/s²", "kg·m²/s³", "kg·m²/s", "kg/m·s²"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_3", expression: "1 W =", questionText: "\u{2066}1 W = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "J/s", localizedAnswers: nil, distractors: ["J·s", "N/s", "V/A", "J/s²"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_4", expression: "1 W (SI) =", questionText: "\u{2066}1 W = ? (SI)\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "kg·m²/s³", localizedAnswers: nil, distractors: ["kg·m²/s²", "kg·m/s³", "kg·m/s²", "kg·m³/s²"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_5", expression: "1 Pa =", questionText: "\u{2066}1 Pa = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "N/m²", localizedAnswers: nil, distractors: ["N·m²", "N/m", "J/m²", "N/m³"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_6", expression: "1 Pa (SI) =", questionText: "\u{2066}1 Pa = ? (SI)\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "kg/(m·s²)", localizedAnswers: nil, distractors: ["kg·m/s²", "kg/(m²·s²)", "kg/(m·s)", "kg·m²/s²"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_7", expression: "1 Hz =", questionText: "\u{2066}1 Hz = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "1/s", localizedAnswers: nil, distractors: ["s", "1/s²", "m/s", "2π/s"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_8", expression: "1 C =", questionText: "\u{2066}1 C = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "A·s", localizedAnswers: nil, distractors: ["A/s", "V·s", "V/A", "W·s"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_9", expression: "1 V =", questionText: "\u{2066}1 V = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "J/C", localizedAnswers: nil, distractors: ["J·C", "W/C", "A/Ω", "C/J"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_10", expression: "1 V (W,A) =", questionText: "\u{2066}1 V = ? (W, A)\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "W/A", localizedAnswers: nil, distractors: ["W·A", "A/W", "J·A", "W/A²"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_11", expression: "1 Ω =", questionText: "\u{2066}1 Ω = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "V/A", localizedAnswers: nil, distractors: ["V·A", "A/V", "W/V", "V²/A"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_12", expression: "1 F =", questionText: "\u{2066}1 F = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "C/V", localizedAnswers: nil, distractors: ["C·V", "V/C", "A/V", "J/V"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_13", expression: "1 Wb =", questionText: "\u{2066}1 Wb = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "T·m²", localizedAnswers: nil, distractors: ["T/m²", "T·m", "V/s", "A·m²"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_14", expression: "1 T =", questionText: "\u{2066}1 T = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "Wb/m²", localizedAnswers: nil, distractors: ["Wb·m²", "Wb/m", "N/(A·m²)", "V·m²"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_15", expression: "1 H =", questionText: "\u{2066}1 H = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "Wb/A", localizedAnswers: nil, distractors: ["Wb·A", "A/Wb", "V·A", "Ω/s"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_16", expression: "1 kWh =", questionText: "\u{2066}1 kWh = ?\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "3.6 MJ", localizedAnswers: nil, distractors: ["3.6 kJ", "360 kJ", "36 MJ", "1000 J"], localizedDistractors: nil, level: .ultimate),
        PhysicsItem(key: "phys_u_17", expression: "0 °C (K) =", questionText: "\u{2066}0 °C = ? K\u{2069}", subtextKey: "prompt_physics_unit_equiv", answer: "273.15 K", localizedAnswers: nil, distractors: ["0 K", "100 K", "373.15 K", "212 K"], localizedDistractors: nil, level: .ultimate),

        // Godlike (18): Physical Constants & Quick Mental Calculations
        PhysicsItem(key: "phys_g_0", expression: "g ≈", questionText: "\u{2066}g ≈ ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "9.81 m/s²", localizedAnswers: nil, distractors: ["6.67 m/s²", "8.31 m/s²", "3.00 m/s²", "1.62 m/s²"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_1", expression: "c ≈", questionText: "\u{2066}c ≈ ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "3×10⁸ m/s", localizedAnswers: nil, distractors: ["3×10⁶ m/s", "340 m/s", "3×10¹⁰ m/s", "1.5×10⁸ m/s"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_2", expression: "v_sound (20°C) ≈", questionText: "\u{2066}v_sound ≈ ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "343 m/s", localizedAnswers: nil, distractors: ["34.3 m/s", "1500 m/s", "3×10⁸ m/s", "120 m/s"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_3", expression: "F = 6kg × 3m/s²", questionText: "\u{2066}m=6 kg, a=3 m/s² → F = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "18 N", localizedAnswers: nil, distractors: ["2 N", "9 N", "18 J", "36 N"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_4", expression: "U = 2A × 5Ω", questionText: "\u{2066}I=2 A, R=5 Ω → U = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "10 V", localizedAnswers: nil, distractors: ["2.5 V", "7 V", "20 V", "10 W"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_5", expression: "P = 230V × 2A", questionText: "\u{2066}U=230 V, I=2 A → P = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "460 W", localizedAnswers: nil, distractors: ["115 W", "232 W", "920 W", "460 J"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_6", expression: "Ek (4kg, 3m/s)", questionText: "\u{2066}m=4 kg, v=3 m/s → Ek = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "18 J", localizedAnswers: nil, distractors: ["36 J", "12 J", "6 J", "24 J"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_7", expression: "Ep (2kg, 5m)", questionText: "\u{2066}m=2 kg, h=5 m, g=10 → Ep = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "100 J", localizedAnswers: nil, distractors: ["50 J", "20 J", "10 J", "200 J"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_8", expression: "ρ (200g, 50cm³)", questionText: "\u{2066}m=200 g, V=50 cm³ → ρ = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "4 g/cm³", localizedAnswers: nil, distractors: ["0.25 g/cm³", "150 g/cm³", "10 g/cm³", "2 g/cm³"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_9", expression: "p (500N, 2m²)", questionText: "\u{2066}F=500 N, A=2 m² → p = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "250 Pa", localizedAnswers: nil, distractors: ["1000 Pa", "502 Pa", "125 Pa", "250 N"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_10", expression: "W (40N, 5m)", questionText: "\u{2066}F=40 N, s=5 m → W = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "200 J", localizedAnswers: nil, distractors: ["8 J", "45 J", "100 J", "200 W"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_11", expression: "P (600J, 10s)", questionText: "\u{2066}W=600 J, t=10 s → P = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "60 W", localizedAnswers: nil, distractors: ["6000 W", "6 W", "60 J", "30 W"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_12", expression: "f (T=0.25s)", questionText: "\u{2066}T = 0.25 s → f = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "4 Hz", localizedAnswers: nil, distractors: ["0.25 Hz", "2.5 Hz", "25 Hz", "2 Hz"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_13", expression: "v (λ=2m, f=5Hz)", questionText: "\u{2066}λ=2 m, f=5 Hz → v = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "10 m/s", localizedAnswers: nil, distractors: ["2.5 m/s", "0.4 m/s", "7 m/s", "20 m/s"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_14", expression: "R_parallel(6Ω, 6Ω)", questionText: "\u{2066}6 Ω ∥ 6 Ω → R = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "3 Ω", localizedAnswers: nil, distractors: ["12 Ω", "6 Ω", "1.5 Ω", "36 Ω"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_15", expression: "R_parallel(4Ω, 12Ω)", questionText: "\u{2066}4 Ω ∥ 12 Ω → R = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "3 Ω", localizedAnswers: nil, distractors: ["16 Ω", "8 Ω", "4 Ω", "6 Ω"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_16", expression: "N_A ≈", questionText: "\u{2066}N_A ≈ ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "6.02×10²³", localizedAnswers: nil, distractors: ["6.67×10⁻¹¹", "1.38×10⁻²³", "8.31", "9.81"], localizedDistractors: nil, level: .godlike),
        PhysicsItem(key: "phys_g_17", expression: "q (3A, 4s)", questionText: "\u{2066}I=3 A, t=4 s → q = ?\u{2069}", subtextKey: "prompt_physics_calc", answer: "12 C", localizedAnswers: nil, distractors: ["0.75 C", "7 C", "12 V", "16 C"], localizedDistractors: nil, level: .godlike)
    ]

    func physicsPool(for level: GameLevel) -> [PhysicsItem] {
        allPhysicsItems.filter { $0.level == level }
    }

    func localizedPhysicsAnswer(for item: PhysicsItem) -> String {
        if let map = item.localizedAnswers {
            let lang = currentPreferredLanguageCode()
            return map[lang] ?? map["en"] ?? item.answer
        }
        return item.answer
    }

    func makePhysicsQuestion(from item: PhysicsItem, level: GameLevel, maxTime: Double) -> Question {
        let correctStr = localizedPhysicsAnswer(for: item)
        var distractorStrings: [String] = []
        if item.localizedAnswers != nil {
            // Pull localized distractors from same-level/other items with localizedAnswers
            let sameLevel = physicsPool(for: level).filter { $0.key != item.key && $0.localizedAnswers != nil }.map { localizedPhysicsAnswer(for: $0) }
            let others = allPhysicsItems.filter { $0.key != item.key && $0.localizedAnswers != nil }.map { localizedPhysicsAnswer(for: $0) }
            distractorStrings = sameLevel + others
        } else {
            distractorStrings = item.distractors
        }
        let options = makeStringOptions(correct: correctStr, distractors: distractorStrings)
        let correctIdx = options.firstIndex(of: correctStr) ?? 0
        return Question(
            itemKey: item.key,
            text: item.questionText,
            subtext: NSLocalizedString(item.subtextKey, comment: ""),
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    func generatePhysicsFormulas(level: GameLevel, maxTime: Double) -> Question {
        let pool = physicsPool(for: level)
        guard let item = pool.randomElement() ?? allPhysicsItems.first else {
            return Question(text: "F = ?", options: ["m·a", "m/a", "s/t", "U/I"], correctIndex: 0, maxTime: maxTime)
        }
        return makePhysicsQuestion(from: item, level: level, maxTime: maxTime)
    }

    // MARK: - 26. Primes, Divisibility & GCD/LCM (A8)

    var allPrimeDivisibilityItems: [PrimeDivisibilityItem] {
        Self.primeDivisibilityStorage
    }

    private static let primeDivisibilityStorage: [PrimeDivisibilityItem] = [
        // Beginner (18): Divisibility rules (2, 3, 5, 9, 10)
        PrimeDivisibilityItem(key: "prime_b_0", expression: "÷ 3: 18", questionText: "? ÷ 3", subtextKey: "prompt_divisible_by_format", subtextArg: 3, answer: "18", distractors: ["14", "22", "25", "31"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_1", expression: "÷ 3: 27", questionText: "? ÷ 3", subtextKey: "prompt_divisible_by_format", subtextArg: 3, answer: "27", distractors: ["23", "28", "34", "41"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_2", expression: "÷ 3: 42", questionText: "? ÷ 3", subtextKey: "prompt_divisible_by_format", subtextArg: 3, answer: "42", distractors: ["41", "44", "46", "52"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_3", expression: "÷ 3: 57", questionText: "? ÷ 3", subtextKey: "prompt_divisible_by_format", subtextArg: 3, answer: "57", distractors: ["52", "55", "58", "61"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_4", expression: "÷ 3: 72", questionText: "? ÷ 3", subtextKey: "prompt_divisible_by_format", subtextArg: 3, answer: "72", distractors: ["71", "73", "74", "82"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_5", expression: "÷ 3: 84", questionText: "? ÷ 3", subtextKey: "prompt_divisible_by_format", subtextArg: 3, answer: "84", distractors: ["82", "85", "86", "91"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_6", expression: "÷ 5: 65", questionText: "? ÷ 5", subtextKey: "prompt_divisible_by_format", subtextArg: 5, answer: "65", distractors: ["52", "54", "63", "71"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_7", expression: "÷ 5: 85", questionText: "? ÷ 5", subtextKey: "prompt_divisible_by_format", subtextArg: 5, answer: "85", distractors: ["51", "58", "82", "94"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_8", expression: "÷ 5: 135", questionText: "? ÷ 5", subtextKey: "prompt_divisible_by_format", subtextArg: 5, answer: "135", distractors: ["153", "154", "132", "141"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_9", expression: "÷ 9: 63", questionText: "? ÷ 9", subtextKey: "prompt_divisible_by_format", subtextArg: 9, answer: "63", distractors: ["61", "66", "69", "73"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_10", expression: "÷ 9: 81", questionText: "? ÷ 9", subtextKey: "prompt_divisible_by_format", subtextArg: 9, answer: "81", distractors: ["84", "87", "93", "78"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_11", expression: "÷ 9: 117", questionText: "? ÷ 9", subtextKey: "prompt_divisible_by_format", subtextArg: 9, answer: "117", distractors: ["114", "123", "129", "111"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_12", expression: "÷ 9: 144", questionText: "? ÷ 9", subtextKey: "prompt_divisible_by_format", subtextArg: 9, answer: "144", distractors: ["142", "147", "156", "138"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_13", expression: "÷ 4: 48", questionText: "? ÷ 4", subtextKey: "prompt_divisible_by_format", subtextArg: 4, answer: "48", distractors: ["42", "46", "54", "58"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_14", expression: "÷ 4: 76", questionText: "? ÷ 4", subtextKey: "prompt_divisible_by_format", subtextArg: 4, answer: "76", distractors: ["74", "78", "82", "86"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_15", expression: "÷ 4: 112", questionText: "? ÷ 4", subtextKey: "prompt_divisible_by_format", subtextArg: 4, answer: "112", distractors: ["114", "118", "122", "106"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_16", expression: "÷ 6: 54", questionText: "? ÷ 6", subtextKey: "prompt_divisible_by_format", subtextArg: 6, answer: "54", distractors: ["52", "56", "57", "63"], level: .beginner),
        PrimeDivisibilityItem(key: "prime_b_17", expression: "÷ 6: 78", questionText: "? ÷ 6", subtextKey: "prompt_divisible_by_format", subtextArg: 6, answer: "78", distractors: ["74", "75", "81", "82"], level: .beginner),

        // Easy (18): Identify prime number <= 50
        PrimeDivisibilityItem(key: "prime_e_0", expression: "prime: 2", questionText: "2", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "2", distractors: ["1", "4", "6", "9"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_1", expression: "prime: 3", questionText: "3", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "3", distractors: ["1", "9", "12", "15"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_2", expression: "prime: 5", questionText: "5", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "5", distractors: ["9", "15", "21", "25"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_3", expression: "prime: 7", questionText: "7", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "7", distractors: ["9", "14", "21", "27"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_4", expression: "prime: 11", questionText: "11", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "11", distractors: ["9", "15", "21", "27"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_5", expression: "prime: 13", questionText: "13", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "13", distractors: ["15", "21", "25", "27"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_6", expression: "prime: 17", questionText: "17", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "17", distractors: ["15", "21", "27", "33"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_7", expression: "prime: 19", questionText: "19", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "19", distractors: ["21", "27", "33", "39"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_8", expression: "prime: 23", questionText: "23", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "23", distractors: ["21", "25", "27", "33"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_9", expression: "prime: 29", questionText: "29", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "29", distractors: ["27", "33", "35", "39"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_10", expression: "prime: 31", questionText: "31", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "31", distractors: ["27", "33", "35", "39"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_11", expression: "prime: 37", questionText: "37", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "37", distractors: ["33", "35", "39", "45"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_12", expression: "prime: 41", questionText: "41", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "41", distractors: ["39", "42", "45", "49"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_13", expression: "prime: 43", questionText: "43", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "43", distractors: ["39", "45", "49", "51"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_14", expression: "prime: 47", questionText: "47", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "47", distractors: ["45", "49", "51", "57"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_15", expression: "prime: 53", questionText: "53", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "53", distractors: ["51", "55", "57", "63"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_16", expression: "prime: 59", questionText: "59", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "59", distractors: ["51", "57", "63", "65"], level: .easy),
        PrimeDivisibilityItem(key: "prime_e_17", expression: "prime: 61", questionText: "61", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "61", distractors: ["57", "63", "65", "69"], level: .easy),

        // Medium (18): Prime factorization
        PrimeDivisibilityItem(key: "prime_m_0", expression: "12 =", questionText: "12 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2² × 3", distractors: ["2 × 3²", "2 × 6", "3 × 4", "2³ × 3"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_1", expression: "18 =", questionText: "18 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2 × 3²", distractors: ["2² × 3", "2 × 9", "3 × 6", "2² × 3²"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_2", expression: "24 =", questionText: "24 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2³ × 3", distractors: ["2² × 3", "2 × 3²", "2² × 3²", "3 × 8"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_3", expression: "28 =", questionText: "28 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2² × 7", distractors: ["2 × 7²", "4 × 7", "2³ × 7", "2 × 14"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_4", expression: "36 =", questionText: "36 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2² × 3²", distractors: ["2³ × 3", "2 × 3³", "4 × 9", "2² × 3"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_5", expression: "40 =", questionText: "40 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2³ × 5", distractors: ["2² × 5", "2 × 5²", "5 × 8", "2⁴ × 5"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_6", expression: "45 =", questionText: "45 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "3² × 5", distractors: ["3 × 5²", "5 × 9", "3³ × 5", "2 × 3 × 5"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_7", expression: "48 =", questionText: "48 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2⁴ × 3", distractors: ["2³ × 3", "2² × 3²", "2³ × 3²", "3 × 16"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_8", expression: "50 =", questionText: "50 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2 × 5²", distractors: ["2² × 5", "2 × 25", "5 × 10", "2² × 5²"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_9", expression: "54 =", questionText: "54 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2 × 3³", distractors: ["2² × 3²", "2³ × 3", "2 × 27", "3² × 6"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_10", expression: "60 =", questionText: "60 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2² × 3 × 5", distractors: ["2 × 3² × 5", "2 × 3 × 5", "4 × 3 × 5", "2³ × 3 × 5"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_11", expression: "72 =", questionText: "72 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2³ × 3²", distractors: ["2² × 3³", "2² × 3²", "2⁴ × 3", "8 × 9"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_12", expression: "75 =", questionText: "75 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "3 × 5²", distractors: ["3² × 5", "3 × 25", "5 × 15", "3² × 5²"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_13", expression: "84 =", questionText: "84 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2² × 3 × 7", distractors: ["2 × 3² × 7", "4 × 3 × 7", "2 × 3 × 7", "2² × 21"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_14", expression: "90 =", questionText: "90 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2 × 3² × 5", distractors: ["2² × 3 × 5", "2 × 3 × 5²", "9 × 10", "2 × 9 × 5"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_15", expression: "98 =", questionText: "98 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2 × 7²", distractors: ["2² × 7", "2 × 49", "7 × 14", "2² × 7²"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_16", expression: "100 =", questionText: "100 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2² × 5²", distractors: ["2³ × 5", "2 × 5³", "4 × 25", "2² × 5"], level: .medium),
        PrimeDivisibilityItem(key: "prime_m_17", expression: "120 =", questionText: "120 = ?", subtextKey: "prompt_prime_factorization", subtextArg: nil, answer: "2³ × 3 × 5", distractors: ["2² × 3 × 5", "2 × 3² × 5", "2² × 3² × 5", "8 × 15"], level: .medium),

        // Hard (18): GCD & LCM of 2 numbers
        PrimeDivisibilityItem(key: "prime_h_0", expression: "GCD(12, 18)", questionText: "\u{2066}GCD(12, 18) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "6", distractors: ["3", "12", "36", "4"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_1", expression: "GCD(24, 36)", questionText: "\u{2066}GCD(24, 36) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "12", distractors: ["6", "24", "72", "8"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_2", expression: "GCD(28, 42)", questionText: "\u{2066}GCD(28, 42) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "14", distractors: ["7", "21", "84", "6"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_3", expression: "GCD(30, 45)", questionText: "\u{2066}GCD(30, 45) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "15", distractors: ["5", "9", "90", "10"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_4", expression: "GCD(32, 48)", questionText: "\u{2066}GCD(32, 48) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "16", distractors: ["8", "24", "96", "12"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_5", expression: "GCD(36, 54)", questionText: "\u{2066}GCD(36, 54) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "18", distractors: ["9", "6", "108", "12"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_6", expression: "GCD(40, 64)", questionText: "\u{2066}GCD(40, 64) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "8", distractors: ["4", "16", "320", "12"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_7", expression: "GCD(48, 72)", questionText: "\u{2066}GCD(48, 72) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "24", distractors: ["12", "16", "144", "36"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_8", expression: "GCD(56, 84)", questionText: "\u{2066}GCD(56, 84) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "28", distractors: ["14", "7", "168", "21"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_9", expression: "LCM(6, 8)", questionText: "\u{2066}LCM(6, 8) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "24", distractors: ["48", "12", "2", "16"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_10", expression: "LCM(8, 12)", questionText: "\u{2066}LCM(8, 12) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "24", distractors: ["96", "4", "36", "48"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_11", expression: "LCM(9, 12)", questionText: "\u{2066}LCM(9, 12) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "36", distractors: ["108", "3", "24", "72"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_12", expression: "LCM(10, 15)", questionText: "\u{2066}LCM(10, 15) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "30", distractors: ["150", "5", "45", "60"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_13", expression: "LCM(12, 15)", questionText: "\u{2066}LCM(12, 15) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "60", distractors: ["180", "3", "30", "45"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_14", expression: "LCM(12, 16)", questionText: "\u{2066}LCM(12, 16) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "48", distractors: ["192", "4", "32", "96"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_15", expression: "LCM(14, 21)", questionText: "\u{2066}LCM(14, 21) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "42", distractors: ["7", "84", "63", "294"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_16", expression: "LCM(15, 20)", questionText: "\u{2066}LCM(15, 20) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "60", distractors: ["300", "5", "40", "120"], level: .hard),
        PrimeDivisibilityItem(key: "prime_h_17", expression: "LCM(18, 24)", questionText: "\u{2066}LCM(18, 24) = ?\u{2069}", subtextKey: "prompt_gcd_lcm", subtextArg: nil, answer: "72", distractors: ["6", "144", "48", "36"], level: .hard),

        // Ultimate (18): Larger primes up to 200 with tricky composite distractors
        PrimeDivisibilityItem(key: "prime_u_0", expression: "prime: 67", questionText: "67", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "67", distractors: ["63", "65", "69", "91"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_1", expression: "prime: 71", questionText: "71", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "71", distractors: ["69", "77", "81", "91"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_2", expression: "prime: 73", questionText: "73", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "73", distractors: ["75", "77", "87", "91"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_3", expression: "prime: 79", questionText: "79", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "79", distractors: ["77", "81", "87", "91"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_4", expression: "prime: 83", questionText: "83", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "83", distractors: ["81", "85", "87", "91"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_5", expression: "prime: 89", questionText: "89", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "89", distractors: ["87", "91", "93", "99"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_6", expression: "prime: 97", questionText: "97", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "97", distractors: ["91", "93", "95", "99"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_7", expression: "prime: 101", questionText: "101", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "101", distractors: ["91", "105", "111", "119"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_8", expression: "prime: 103", questionText: "103", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "103", distractors: ["111", "117", "119", "121"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_9", expression: "prime: 107", questionText: "107", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "107", distractors: ["111", "119", "121", "133"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_10", expression: "prime: 113", questionText: "113", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "113", distractors: ["111", "119", "121", "143"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_11", expression: "prime: 127", questionText: "127", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "127", distractors: ["119", "121", "129", "143"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_12", expression: "prime: 131", questionText: "131", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "131", distractors: ["119", "133", "143", "161"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_13", expression: "prime: 139", questionText: "139", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "139", distractors: ["133", "141", "143", "161"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_14", expression: "prime: 149", questionText: "149", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "149", distractors: ["143", "147", "161", "169"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_15", expression: "prime: 157", questionText: "157", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "157", distractors: ["143", "159", "161", "187"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_16", expression: "prime: 173", questionText: "173", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "173", distractors: ["161", "169", "171", "187"], level: .ultimate),
        PrimeDivisibilityItem(key: "prime_u_17", expression: "prime: 199", questionText: "199", subtextKey: "prompt_which_is_prime", subtextArg: nil, answer: "199", distractors: ["169", "187", "189", "195"], level: .ultimate)
    ]

    func primeDivisibilityPool(for level: GameLevel) -> [PrimeDivisibilityItem] {
        allPrimeDivisibilityItems.filter { $0.level == level }
    }

    func makePrimeDivisibilityQuestion(from item: PrimeDivisibilityItem, maxTime: Double) -> Question {
        let options = makeStringOptions(correct: item.answer, distractors: item.distractors)
        let correctIdx = options.firstIndex(of: item.answer) ?? 0
        let subtext: String
        if let arg = item.subtextArg {
            subtext = String(format: NSLocalizedString(item.subtextKey, comment: ""), arg)
        } else {
            subtext = NSLocalizedString(item.subtextKey, comment: "")
        }

        // For "which is divisible" / "which is prime", show prompt expression as "?" so the player picks among the 4 numbers
        let displayPrompt: String
        if item.level == .beginner || item.level == .easy || item.level == .ultimate {
            displayPrompt = "?"
        } else {
            displayPrompt = item.questionText
        }

        return Question(
            itemKey: item.key,
            text: displayPrompt,
            subtext: subtext,
            options: options,
            correctIndex: correctIdx,
            maxTime: maxTime
        )
    }

    private func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let t = x % y
            x = y
            y = t
        }
        return max(1, x)
    }

    private func lcm(_ a: Int, _ b: Int) -> Int {
        (a / gcd(a, b)) * b
    }

    func generatePrimesDivisibility(level: GameLevel, maxTime: Double) -> Question {
        if level == .godlike {
            let mode = Int.random(in: 0...2)
            if mode == 0 {
                // Modular arithmetic: a mod b = ?
                let b = Int.random(in: 5...17)
                let rem = Int.random(in: 1..<(b - 1))
                let q = Int.random(in: 4...18)
                let a = b * q + rem
                let options = makeNumericOptions(correct: rem, range: b, minVal: 0, maxVal: b - 1, contextCandidates: [rem + 1, max(0, rem - 1), b - rem])
                let correctIdx = options.firstIndex(of: "\(rem)") ?? 0
                return Question(
                    itemKey: "prime_g_mod_\(a)_\(b)",
                    text: ltr("\(a) mod \(b)"),
                    subtext: NSLocalizedString("prompt_modulo_calc", comment: "Find the remainder:"),
                    options: options,
                    correctIndex: correctIdx,
                    maxTime: maxTime
                )
            } else if mode == 1 {
                // GCD of 3 numbers
                let g = [4, 6, 8, 9, 12, 14, 15, 18].randomElement() ?? 6
                let m1 = Int.random(in: 2...5)
                let m2 = Int.random(in: 2...7)
                let m3 = Int.random(in: 3...8)
                let a = g * m1
                let b = g * m2
                let c = g * m3
                let ans = gcd(gcd(a, b), c)
                let options = makeNumericOptions(correct: ans, range: 20, minVal: 1, contextCandidates: [ans * 2, max(1, ans / 2), gcd(a, b), gcd(b, c)])
                let correctIdx = options.firstIndex(of: "\(ans)") ?? 0
                return Question(
                    itemKey: "prime_g_gcd3_\(a)_\(b)_\(c)",
                    text: ltr("GCD(\(a), \(b), \(c))"),
                    subtext: NSLocalizedString("prompt_gcd_lcm", comment: "Calculate:"),
                    options: options,
                    correctIndex: correctIdx,
                    maxTime: maxTime
                )
            } else {
                // LCM of 3 numbers
                let triples = [
                    (4, 6, 10), (6, 8, 12), (4, 9, 12), (6, 10, 15),
                    (8, 12, 16), (9, 12, 18), (10, 12, 15), (6, 9, 14),
                    (8, 10, 20), (12, 15, 20), (4, 10, 14), (6, 14, 21)
                ]
                let (a, b, c) = triples.randomElement() ?? (4, 6, 10)
                let ans = lcm(lcm(a, b), c)
                let options = makeNumericOptions(correct: ans, range: 40, minVal: 4, contextCandidates: [lcm(a, b), lcm(b, c), ans * 2, max(4, ans / 2)])
                let correctIdx = options.firstIndex(of: "\(ans)") ?? 0
                return Question(
                    itemKey: "prime_g_lcm3_\(a)_\(b)_\(c)",
                    text: ltr("LCM(\(a), \(b), \(c))"),
                    subtext: NSLocalizedString("prompt_gcd_lcm", comment: "Calculate:"),
                    options: options,
                    correctIndex: correctIdx,
                    maxTime: maxTime
                )
            }
        } else {
            let pool = primeDivisibilityPool(for: level)
            guard let item = pool.randomElement() else {
                return Question(text: "?", options: ["2", "4", "6", "9"], correctIndex: 0, maxTime: maxTime)
            }
            return makePrimeDivisibilityQuestion(from: item, maxTime: maxTime)
        }
    }

    // MARK: - 27. Memory: Sequence & Reverse (A12)

    private static let memorySequenceSymbols: [String] = [
        "A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "M", "N",
        "P", "R", "S", "T", "V", "W", "X", "Y", "Z",
        "2", "3", "4", "5", "6", "7", "8", "9"
    ]

    func generateMemorySequence(level: GameLevel, maxTime: Double, questionIndex: Int = 0) -> Question {
        let stepCount: Int
        switch level {
        case .beginner: stepCount = 3
        case .easy: stepCount = 4
        case .medium: stepCount = 5
        case .hard: stepCount = 5
        case .ultimate: stepCount = 7
        case .godlike: stepCount = 8 + Int(round(Double(min(max(questionIndex, 0), 14)) * 2.0 / 14.0)) // 8 -> 10
        }

        let shuffledPool = Self.memorySequenceSymbols.shuffled()
        let steps = Array(shuffledPool.prefix(stepCount))
        let notShown = Array(shuffledPool.dropFirst(stepCount))

        let mode: Int
        switch level {
        case .beginner, .easy:
            mode = 0 // Position recall
        case .medium:
            mode = Bool.random() ? 1 : 0 // Next item after X, or position recall
        case .hard:
            mode = 2 // Full reverse sequence
        case .ultimate:
            mode = Int.random(in: 0...3) // Mix of position, next-after, reverse-4-tail, or not-shown
        case .godlike:
            mode = [0, 1, 3].randomElement() ?? 3
        }

        let subtext = NSLocalizedString("prompt_memory_seq_subtext", comment: "Memorize the sequence:")

        if mode == 2 {
            // Full reverse sequence
            let reversedArr = Array(steps.reversed())
            let correctStr = reversedArr.joined(separator: "-")
            var distractors: [String] = []
            // Adjacent swaps
            if reversedArr.count >= 2 {
                var s1 = reversedArr
                s1.swapAt(0, 1)
                distractors.append(s1.joined(separator: "-"))
                var s2 = reversedArr
                s2.swapAt(reversedArr.count - 2, reversedArr.count - 1)
                distractors.append(s2.joined(separator: "-"))
            }
            if reversedArr.count >= 4 {
                var s3 = reversedArr
                s3.swapAt(1, 2)
                distractors.append(s3.joined(separator: "-"))
            }
            // Forward order trap
            distractors.append(steps.joined(separator: "-"))
            // Single character replacement
            if let rep = notShown.first, !reversedArr.isEmpty {
                var s4 = reversedArr
                s4[reversedArr.count / 2] = rep
                distractors.append(s4.joined(separator: "-"))
            }
            let options = makeStringOptions(correct: correctStr, distractors: distractors)
            let correctIdx = options.firstIndex(of: correctStr) ?? 0
            return Question(
                text: NSLocalizedString("prompt_memory_seq_reverse", comment: "Sequence in reverse:"),
                subtext: subtext,
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime,
                memorySteps: steps
            )
        } else if mode == 1 {
            // What came right after <X>?
            let anchorIdx = Int.random(in: 0..<(steps.count - 1))
            let anchor = steps[anchorIdx]
            let correctAns = steps[anchorIdx + 1]
            let distractors = steps.filter { $0 != correctAns && $0 != anchor } + Array(notShown.prefix(3))
            let options = makeStringOptions(correct: correctAns, distractors: distractors)
            let correctIdx = options.firstIndex(of: correctAns) ?? 0
            let qText = String(format: NSLocalizedString("prompt_memory_seq_after_format", comment: "After %@?"), anchor)
            return Question(
                text: qText,
                subtext: subtext,
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime,
                memorySteps: steps
            )
        } else if mode == 3 {
            // Which item was NOT shown?
            let correctAns = notShown.first ?? "0"
            let distractors = steps.shuffled()
            let options = makeStringOptions(correct: correctAns, distractors: distractors)
            let correctIdx = options.firstIndex(of: correctAns) ?? 0
            return Question(
                text: NSLocalizedString("prompt_memory_seq_missing", comment: "Which was NOT shown?"),
                subtext: subtext,
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime,
                memorySteps: steps
            )
        } else {
            // Position recall (#1 ... #N)
            let posIdx = Int.random(in: 0..<steps.count)
            let correctAns = steps[posIdx]
            let distractors = steps.filter { $0 != correctAns } + Array(notShown.prefix(3))
            let options = makeStringOptions(correct: correctAns, distractors: distractors)
            let correctIdx = options.firstIndex(of: correctAns) ?? 0
            let qText = String(format: NSLocalizedString("prompt_memory_seq_pos_format", comment: "Item #%d?"), posIdx + 1)
            return Question(
                text: qText,
                subtext: subtext,
                options: options,
                correctIndex: correctIdx,
                maxTime: maxTime,
                memorySteps: steps
            )
        }
    }
}
