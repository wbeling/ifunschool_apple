//
//  QuestionGeneratorTests.swift
//  iFunSchool v2UITests
//
//  Unit tests for QuestionGenerator:
//  - Verifies mental math step generation
//  - Ensures consecutive operations never repeat after each other
//  - Ensures intermediate values never drop below 0
//  - Ensures correct mathematical calculation matching displayed steps
//

import XCTest
import SwiftUI
import Foundation

final class QuestionGeneratorTests: XCTestCase {

    // MARK: - 1. Mental Addition Tests
    func testMemoryAddNoConsecutiveDuplicates() throws {
        for level in GameLevel.allCases {
            for iteration in 0..<50 {
                let q = QuestionGenerator.shared.generateQuestion(gameType: .memoryAdd, level: level)
                guard let steps = q.memorySteps, steps.count >= 2 else {
                    XCTFail("memoryAdd question missing steps for level \(level) at iteration \(iteration)")
                    return
                }

                // Verify consecutive operations do not repeat
                for i in 2..<steps.count {
                    XCTAssertNotEqual(steps[i], steps[i-1], "Consecutive step repeated at index \(i): \(steps[i]) == \(steps[i-1]) for level \(level)")
                }

                // Verify starting number + sum of steps matches correct answer
                let firstVal = Int(steps[0]) ?? 0
                var sum = firstVal
                for i in 1..<steps.count {
                    let step = steps[i]
                    XCTAssertTrue(step.hasPrefix("+"), "Memory add step must start with +: \(step)")
                    let valStr = String(step.dropFirst())
                    let val = Int(valStr) ?? 0
                    sum += val
                }

                let expectedOptions = q.options[q.correctIndex]
                XCTAssertEqual("\(sum)", expectedOptions, "Correct answer \(expectedOptions) does not match computed sum \(sum) for steps \(steps)")
            }
        }
    }

    // MARK: - 2. Mental Addition & Subtraction Tests
    func testMemoryAddSubNoDuplicatesAndNoBelowZero() throws {
        for level in GameLevel.allCases {
            for iteration in 0..<50 {
                let q = QuestionGenerator.shared.generateQuestion(gameType: .memoryAddSub, level: level)
                guard let steps = q.memorySteps, steps.count >= 2 else {
                    XCTFail("memoryAddSub question missing steps for level \(level) at iteration \(iteration)")
                    return
                }

                // Verify consecutive operations do not repeat
                for i in 2..<steps.count {
                    XCTAssertNotEqual(steps[i], steps[i-1], "Consecutive step repeated at index \(i): \(steps[i]) == \(steps[i-1]) for level \(level)")
                }

                // Verify intermediate calculations never drop below 0
                let firstVal = Int(steps[0]) ?? 0
                var current = firstVal
                XCTAssertGreaterThanOrEqual(current, 0, "Initial value is below 0: \(current)")

                for i in 1..<steps.count {
                    let step = steps[i]
                    if step.hasPrefix("+") {
                        let val = Int(String(step.dropFirst())) ?? 0
                        current += val
                    } else if step.hasPrefix("-") {
                        let val = Int(String(step.dropFirst())) ?? 0
                        current -= val
                    } else {
                        XCTFail("Unexpected step format in memoryAddSub: \(step)")
                    }

                    XCTAssertGreaterThanOrEqual(current, 0, "Intermediate result dropped below 0 at step \(i) (\(step)): current = \(current), steps = \(steps)")
                }

                let expectedOptions = q.options[q.correctIndex]
                XCTAssertEqual("\(current)", expectedOptions, "Correct answer \(expectedOptions) does not match computed math \(current) for steps \(steps)")
            }
        }
    }

    // MARK: - 3. Mental Math Operations (Add, Sub, Mult) Tests
    func testMemoryAddSubMultNoDuplicatesAndNoBelowZero() throws {
        for level in GameLevel.allCases {
            for iteration in 0..<50 {
                let q = QuestionGenerator.shared.generateQuestion(gameType: .memoryAddSubMult, level: level)
                guard let steps = q.memorySteps, steps.count >= 2 else {
                    XCTFail("memoryAddSubMult question missing steps for level \(level) at iteration \(iteration)")
                    return
                }

                // Verify consecutive operations do not repeat
                for i in 2..<steps.count {
                    XCTAssertNotEqual(steps[i], steps[i-1], "Consecutive step repeated at index \(i): \(steps[i]) == \(steps[i-1]) for level \(level)")
                }

                // Verify intermediate calculations never drop below 0
                let firstVal = Int(steps[0]) ?? 0
                var current = firstVal
                XCTAssertGreaterThanOrEqual(current, 0, "Initial value is below 0: \(current)")

                for i in 1..<steps.count {
                    let step = steps[i]
                    if step.hasPrefix("+") {
                        let val = Int(String(step.dropFirst())) ?? 0
                        current += val
                    } else if step.hasPrefix("-") {
                        let val = Int(String(step.dropFirst())) ?? 0
                        current -= val
                    } else if step.hasPrefix("×") {
                        let val = Int(String(step.dropFirst())) ?? 0
                        current *= val
                    } else {
                        XCTFail("Unexpected step format in memoryAddSubMult: \(step)")
                    }

                    XCTAssertGreaterThanOrEqual(current, 0, "Intermediate result dropped below 0 at step \(i) (\(step)): current = \(current), steps = \(steps)")
                }

                let expectedOptions = q.options[q.correctIndex]
                XCTAssertEqual("\(current)", expectedOptions, "Correct answer \(expectedOptions) does not match computed math \(current) for steps \(steps)")
            }
        }
    }

    // MARK: - 4. All 15 Games × 6 Levels Smoke & Correctness Test
    func testAll15GamesGenerateValidQuestionsForAll6Levels() throws {
        for gameType in GameType.allCases {
            for level in GameLevel.allCases {
                for qIndex in [0, 7, 14] {
                    let q = QuestionGenerator.shared.generateQuestion(gameType: gameType, level: level, questionIndex: qIndex)
                    let hasPrompt = !q.text.isEmpty || q.promptSymbolName != nil || q.flagImageName != nil
                    XCTAssertTrue(hasPrompt, "Question prompt empty for \(gameType) level \(level)")
                    XCTAssertEqual(q.options.count, 4, "Options count should be 4 for \(gameType) level \(level)")
                    XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4, "Invalid correctIndex for \(gameType) level \(level)")
                    XCTAssertGreaterThan(q.maxTime, 0, "Invalid maxTime for \(gameType) level \(level)")

                    let uniqueOptions = Set(q.options)
                    XCTAssertEqual(uniqueOptions.count, 4, "Duplicate options generated in \(gameType) level \(level): \(q.options)")
                }
            }
        }
    }

    // MARK: - 5. Godlike Memory Escalation (8 steps at q1 -> 23 steps at q15)
    func testGodlikeMemoryProgressionFrom8To23Steps() throws {
        let memoryGames: [GameType] = [.memoryAdd, .memoryAddSub, .memoryAddSubMult]
        for game in memoryGames {
            let qFirst = QuestionGenerator.shared.generateQuestion(gameType: game, level: .godlike, questionIndex: 0)
            XCTAssertEqual(qFirst.memorySteps?.count, 8, "\(game) at Godlike question 0 must have exactly 8 steps")

            let qMid = QuestionGenerator.shared.generateQuestion(gameType: game, level: .godlike, questionIndex: 7)
            XCTAssertEqual(qMid.memorySteps?.count, 16, "\(game) at Godlike question 7 must have 16 steps")

            let qLast = QuestionGenerator.shared.generateQuestion(gameType: game, level: .godlike, questionIndex: 14)
            XCTAssertEqual(qLast.memorySteps?.count, 23, "\(game) at Godlike question 14 must have exactly 23 steps")
        }
    }

    // MARK: - 6. Full Game Session Question Generation Test
    func testFullGameQuestionsGenerationFor15Questions() throws {
        for game in GameType.allCases {
            for level in [GameLevel.beginner, GameLevel.hard, GameLevel.godlike] {
                let questions = QuestionGenerator.shared.generateGameQuestions(
                    gameType: game,
                    level: level,
                    playerID: "test_player",
                    count: 15
                )
                XCTAssertEqual(questions.count, 15, "Expected 15 questions for \(game) at \(level)")
            }
        }
    }

    // MARK: - 7. Distractor Diversity & Anti-Meta-Gaming Test
    func testDistractorDiversityAndMultiStrategyPools() throws {
        var sawSameLastDigitInMult = false
        var sawSameLastDigitInAdd = false

        for qIdx in 0..<30 {
            let qMult = QuestionGenerator.shared.generateQuestion(gameType: .multiplication, level: .godlike, questionIndex: qIdx % 15)
            let correctMultStr = qMult.options[qMult.correctIndex]
            if let correctLast = correctMultStr.last {
                for (idx, opt) in qMult.options.enumerated() where idx != qMult.correctIndex {
                    if opt.last == correctLast {
                        sawSameLastDigitInMult = true
                        break
                    }
                }
            }

            let qAdd = QuestionGenerator.shared.generateQuestion(gameType: .addition, level: .godlike, questionIndex: qIdx % 15)
            let correctAddStr = qAdd.options[qAdd.correctIndex]
            if let correctLast = correctAddStr.last {
                for (idx, opt) in qAdd.options.enumerated() where idx != qAdd.correctIndex {
                    if opt.last == correctLast {
                        sawSameLastDigitInAdd = true
                        break
                    }
                }
            }
        }

        XCTAssertTrue(sawSameLastDigitInMult, "Multi-strategy generator should produce same-last-digit distractors in multiplication to prevent last-digit exploit")
        XCTAssertTrue(sawSameLastDigitInAdd, "Multi-strategy generator should produce same-last-digit distractors in addition to prevent last-digit exploit")
    }

    // MARK: - 8. Capitals (Państwa - miasta) Tests
    func testCapitalsAllCountriesCoveredAndPoolsCorrect() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allCountries.count, 203, "Expected 203 total countries")

        var seenCapitals = Set<String>()
        for country in gen.allCountries {
            let capital = gen.capitalCity(for: country)
            XCTAssertFalse(capital.isEmpty, "Missing capital for country \(country)")
            XCTAssertFalse(seenCapitals.contains(capital), "Duplicate capital \(capital) for country \(country)")
            seenCapitals.insert(capital)

            let cities = gen.cities(for: country)
            XCTAssertGreaterThanOrEqual(cities.count, 1, "Country \(country) must have at least 1 city")
            XCTAssertEqual(cities[0], capital, "First city for \(country) must be its capital")
            for city in cities {
                let localized = gen.localizedCityName(for: city)
                XCTAssertFalse(localized.isEmpty, "Localized name for city \(city) should not be empty")
                XCTAssertFalse(localized.hasPrefix("city_"), "City \(city) is missing translation in Localizable.xcstrings (got \(localized))")
            }
        }

        // Verify level pools
        XCTAssertEqual(gen.capitalsPool(for: .beginner).count, 46, "Beginner (Europe) should have 46 countries")
        XCTAssertTrue(gen.capitalsPool(for: .beginner).contains("Poland"))
        XCTAssertEqual(gen.capitalsPool(for: .easy).count, 35, "Easy (Americas) should have 35 countries")
        XCTAssertTrue(gen.capitalsPool(for: .easy).contains("United States"))
        XCTAssertEqual(gen.capitalsPool(for: .medium).count, 48, "Medium (Asia) should have 48 countries")
        XCTAssertTrue(gen.capitalsPool(for: .medium).contains("Japan"))
        XCTAssertEqual(gen.capitalsPool(for: .hard).count, 54, "Hard (Africa) should have 54 countries")
        XCTAssertTrue(gen.capitalsPool(for: .hard).contains("Egypt"))
        XCTAssertEqual(gen.capitalsPool(for: .ultimate).count, 64, "Ultimate (World Hard) should have 64 countries")
        XCTAssertTrue(gen.capitalsPool(for: .ultimate).contains("Australia"))
        XCTAssertEqual(gen.capitalsPool(for: .godlike), gen.allCountries)

        // Verify both directions and same-country distractors for Poland
        let qAskCapital = gen.makeCapitalQuestion(
            targetCountry: "Poland",
            level: .beginner,
            maxTime: 10.0,
            askForCapital: true
        )
        XCTAssertEqual(qAskCapital.itemKey, "city_Warsaw")
        XCTAssertEqual(qAskCapital.options.count, 4)
        XCTAssertEqual(Set(qAskCapital.options).count, 4)
        XCTAssertEqual(qAskCapital.options[qAskCapital.correctIndex], gen.localizedCityName(for: "Warsaw"))
        // Since Poland has 4 cities (Warsaw, Krakow, Lodz, Wroclaw), all 3 distractors should be Polish cities
        let expectedPolishCities = Set(["Warsaw", "Krakow", "Lodz", "Wroclaw"].map { gen.localizedCityName(for: $0) })
        XCTAssertEqual(Set(qAskCapital.options), expectedPolishCities, "When a country has 4 cities, asking for its capital should use its 3 other largest cities as distractors")

        let qAskCountry = gen.makeCapitalQuestion(
            targetCountry: "Poland",
            level: .beginner,
            maxTime: 10.0,
            askForCapital: false
        )
        XCTAssertEqual(qAskCountry.itemKey, "city_Warsaw")
        XCTAssertEqual(qAskCountry.options.count, 4)
        XCTAssertEqual(Set(qAskCountry.options).count, 4)
        XCTAssertEqual(qAskCountry.options[qAskCountry.correctIndex], gen.localizedCountryName(for: "Poland"))
    }

    // MARK: - 9. Roman Numerals Tests
    func testRomanNumeralsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.toRoman(4), "IV")
        XCTAssertEqual(gen.toRoman(49), "XLIX")
        XCTAssertEqual(gen.toRoman(1999), "MCMXCIX")
        XCTAssertEqual(gen.toRoman(3999), "MMMCMXCIX")

        XCTAssertEqual(gen.itemKeysForLevel(gameType: .romanNumerals, level: .beginner).count, 20)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .romanNumerals, level: .easy).count, 50)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .romanNumerals, level: .medium).count, 100)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .romanNumerals, level: .hard).count, 40)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .romanNumerals, level: .ultimate).count, 40)
        XCTAssertTrue(gen.itemKeysForLevel(gameType: .romanNumerals, level: .godlike).isEmpty)

        for level in GameLevel.allCases {
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .romanNumerals, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .romanNumerals, level: level, playerID: "test_roman", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Roman Numerals \(level)")
        }
    }

    // MARK: - 10. Powers & Roots Tests
    func testPowersRootsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .powersRoots, level: .beginner).count, 25)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .powersRoots, level: .easy).count, 40)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .powersRoots, level: .medium).count, 31)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .powersRoots, level: .hard).count, 39)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .powersRoots, level: .ultimate).count, 26)
        XCTAssertTrue(gen.itemKeysForLevel(gameType: .powersRoots, level: .godlike).isEmpty)

        for level in GameLevel.allCases {
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .powersRoots, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .powersRoots, level: level, playerID: "test_powers", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Powers & Roots \(level)")
        }
    }

    // MARK: - 11. Fractions, Decimals & Percentages Tests
    func testFractionsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .fractions, level: .beginner).count, 25)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .fractions, level: .easy).count, 30)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .fractions, level: .medium).count, 30)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .fractions, level: .hard).count, 30)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .fractions, level: .ultimate).count, 30)
        XCTAssertTrue(gen.itemKeysForLevel(gameType: .fractions, level: .godlike).isEmpty)

        for level in GameLevel.allCases {
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .fractions, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .fractions, level: level, playerID: "test_frac", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Fractions \(level)")
        }
    }

    // MARK: - 12. Unit Conversions & SI Prefixes Tests
    func testUnitConversionsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allUnitConversionItems.count, 150)
        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .unitConversions, level: level).count, 25)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .unitConversions, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .unitConversions, level: level, playerID: "test_units", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Unit Conversions \(level)")
        }
    }

    // MARK: - 13. Chemical Compounds & Formulas Tests
    func testChemCompoundsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allCompounds.count, 100)
        XCTAssertEqual(Set(gen.allCompounds.map { $0.formula }).count, 100)
        XCTAssertEqual(Set(gen.allCompounds.map { $0.key }).count, 100)

        XCTAssertEqual(gen.itemKeysForLevel(gameType: .chemCompounds, level: .beginner).count, 20)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .chemCompounds, level: .easy).count, 40)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .chemCompounds, level: .medium).count, 40)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .chemCompounds, level: .hard).count, 40)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .chemCompounds, level: .ultimate).count, 35)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .chemCompounds, level: .godlike).count, 30)

        for level in GameLevel.allCases {
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .chemCompounds, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .chemCompounds, level: level, playerID: "test_compounds", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Chemical Compounds \(level)")
        }
    }

    // MARK: - 14. Binary & Hex Numbers Tests
    func testBinaryNumbersAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allBinaryNumberItems.count, 100)
        XCTAssertEqual(Set(gen.allBinaryNumberItems.map { $0.key }).count, 100)

        for level in [GameLevel.beginner, .easy, .medium, .hard, .ultimate] {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .binaryNumbers, level: level).count, 20)
        }
        XCTAssertTrue(gen.itemKeysForLevel(gameType: .binaryNumbers, level: .godlike).isEmpty)

        for level in GameLevel.allCases {
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .binaryNumbers, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .binaryNumbers, level: level, playerID: "test_binary", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Binary & Hex \(level)")
        }
    }

    // MARK: - 15. World Currencies Tests
    func testWorldCurrenciesAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allCurrencies.count, 100)
        XCTAssertEqual(Set(gen.allCurrencies.map { $0.iso }).count, 100)

        // Progress view keeps full descriptive names (e.g. Turkish Lira) while quiz uses short unit names (e.g. Lira)
        let tryCurrency = try XCTUnwrap(gen.allCurrencies.first { $0.iso == "TRY" })
        XCTAssertNotEqual(gen.localizedCurrencyName(for: tryCurrency), gen.localizedCurrencyUnitName(for: tryCurrency))
        for iso in ["TRY", "PLN", "USD", "JPY", "CHF"] {
            let c = try XCTUnwrap(gen.allCurrencies.first { $0.iso == iso })
            XCTAssertNotEqual(gen.localizedCurrencyName(for: c), gen.localizedCurrencyUnitName(for: c))
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .worldCurrencies, level: level).count, 20)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .worldCurrencies, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
                XCTAssertFalse(q.text.contains("Eurozone"))
                for opt in q.options {
                    XCTAssertFalse(opt.contains("Eurozone"))
                }
            }
            let session = gen.generateGameQuestions(gameType: .worldCurrencies, level: level, playerID: "test_currencies", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for World Currencies \(level)")
        }

        // Verify across all 100 currencies that ISO codes, adjectives, and ambiguous same-unit distractors never leak
        let bannedSubstrings = ["(TRY)", "(USD)", "(EUR)", "(GBP)", "(PLN)", "(JPY)", "Eurozone", "Turkish Lira", "Lira turecka"]
        for currency in gen.allCurrencies {
            for _ in 0..<6 {
                let q = gen.makeCurrencyQuestion(target: currency, level: currency.level, maxTime: 20)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertFalse(q.text.contains("(\(currency.iso))"))
                for banned in bannedSubstrings {
                    XCTAssertFalse(q.text.contains(banned), "Leaked \(banned) in prompt \(q.text)")
                    for opt in q.options {
                        XCTAssertFalse(opt.contains(banned), "Leaked \(banned) in option \(opt)")
                    }
                }
                if currency.iso == "TRY" {
                    for opt in q.options {
                        XCTAssertFalse(opt.localizedCaseInsensitiveContains("turkish"))
                        XCTAssertFalse(opt.localizedCaseInsensitiveContains("tureck"))
                    }
                }
                // In reverse mode (text == target unit name), distractors must not share target's unitGroup
                let targetUnit = gen.localizedCurrencyUnitName(for: currency)
                if q.text == targetUnit {
                    let sameGroupCountries = Set(
                        gen.allCurrencies
                            .filter { $0.iso != currency.iso && ($0.unitGroup == currency.unitGroup || gen.localizedCurrencyUnitName(for: $0).lowercased() == targetUnit.lowercased()) }
                            .map { gen.localizedCountryName(for: $0.country) }
                    )
                    for (idx, opt) in q.options.enumerated() where idx != q.correctIndex {
                        XCTAssertFalse(sameGroupCountries.contains(opt), "Ambiguous same-unit country \(opt) for \(currency.iso) (\(targetUnit))")
                    }
                }
            }
        }
    }

    // MARK: - 16. Greek Alphabet & Science Symbols Tests
    func testGreekAlphabetAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allGreekSymbolItems.count, 130)
        XCTAssertEqual(Set(gen.allGreekSymbolItems.map { $0.key }).count, 130)

        XCTAssertEqual(gen.itemKeysForLevel(gameType: .greekAlphabet, level: .beginner).count, 18)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .greekAlphabet, level: .easy).count, 24)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .greekAlphabet, level: .medium).count, 24)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .greekAlphabet, level: .hard).count, 24)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .greekAlphabet, level: .ultimate).count, 20)
        XCTAssertEqual(gen.itemKeysForLevel(gameType: .greekAlphabet, level: .godlike).count, 20)

        for level in GameLevel.allCases {
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .greekAlphabet, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .greekAlphabet, level: level, playerID: "test_greek", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Greek Alphabet \(level)")
        }
    }

    // MARK: - 17. Physics Units & Formulas Tests
    func testPhysicsFormulasAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allPhysicsItems.count, 108)
        XCTAssertEqual(Set(gen.allPhysicsItems.map { $0.key }).count, 108)

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .physicsFormulas, level: level).count, 18)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .physicsFormulas, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .physicsFormulas, level: level, playerID: "test_physics", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Physics \(level)")
        }
    }

    // MARK: - 18. Primes, Divisibility & GCD/LCM Tests
    func testPrimesDivisibilityAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allPrimeDivisibilityItems.count, 90)
        XCTAssertEqual(Set(gen.allPrimeDivisibilityItems.map { $0.key }).count, 90)

        for level in [GameLevel.beginner, .easy, .medium, .hard, .ultimate] {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .primesDivisibility, level: level).count, 18)
        }
        XCTAssertTrue(gen.itemKeysForLevel(gameType: .primesDivisibility, level: .godlike).isEmpty)

        for level in GameLevel.allCases {
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .primesDivisibility, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .primesDivisibility, level: level, playerID: "test_primes", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Primes & Divisibility \(level)")
        }
    }

    // MARK: - 19. Memory Sequence & Reverse Tests
    func testMemorySequenceAllLevels() throws {
        let gen = QuestionGenerator.shared
        for level in GameLevel.allCases {
            for qIndex in [0, 7, 14] {
                let q = gen.generateQuestion(gameType: .memorySequence, level: level, questionIndex: qIndex)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
                guard let steps = q.memorySteps else {
                    XCTFail("Memory sequence must include memorySteps for level \(level)")
                    continue
                }
                XCTAssertEqual(Set(steps).count, steps.count, "Memory sequence steps should be unique within a question")
                switch level {
                case .beginner: XCTAssertEqual(steps.count, 3)
                case .easy: XCTAssertEqual(steps.count, 4)
                case .medium, .hard: XCTAssertEqual(steps.count, 5)
                case .ultimate: XCTAssertEqual(steps.count, 7)
                case .godlike:
                    if qIndex == 0 { XCTAssertEqual(steps.count, 8) }
                    if qIndex == 14 { XCTAssertEqual(steps.count, 10) }
                }
            }
            let session = gen.generateGameQuestions(gameType: .memorySequence, level: level, playerID: "test_memseq", count: 15)
            XCTAssertEqual(session.count, 15)
        }
    }

    // MARK: - 20. Dynamic Game Count Scaling Tests
    @MainActor
    func testDynamicGameCountScaling() throws {
        XCTAssertEqual(GameType.allCases.count, 33)
        if #available(iOS 16.0, macOS 13.0, tvOS 16.0, *) {
            XCTAssertEqual(GameType.availableCases.count, 33)
            XCTAssertTrue(GameType.astronomy.isAvailableOnCurrentOS)
        } else {
            XCTAssertEqual(GameType.availableCases.count, 32)
            XCTAssertFalse(GameType.astronomy.isAvailableOnCurrentOS)
        }
        let ios15Phase3Games: [GameType] = [.geometry, .analogClock, .musicNotation, .trafficSigns, .countrySilhouettes]
        for game in ios15Phase3Games {
            XCTAssertTrue(game.isAvailableOnCurrentOS, "\(game) must be available on iOS 15.6+")
            XCTAssertFalse(game.requiresIOS16, "\(game) must not require iOS 16")
            if let cat = game.progressCategory {
                XCTAssertFalse(cat.requiresIOS16)
            }
        }
        XCTAssertEqual(StreakTracker.shared.maxStreakDays, GameType.availableCases.count)
        XCTAssertEqual(StoreKitService.shared.goldStarsLimit, GameType.availableCases.count * 6)
    }

    // MARK: - 21. Geometry (A7) Tests & iOS 15.6 Symbol Safety
    func testGeometryAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allGeometryItems.count, 108)
        XCTAssertEqual(Set(gen.allGeometryItems.map { $0.key }).count, 108)
        XCTAssertFalse(GameType.geometry.requiresIOS16)
        XCTAssertFalse(ProgressCategory.geometry.requiresIOS16)

        for sym in QuestionGenerator.verifiedIOS15GeometrySymbols {
            XCTAssertNotNil(
                GeometryShapeKind(symbolName: sym),
                "Geometry symbol \(sym) must map to a custom sharp-cornered GeometryShapeKind"
            )
        }

        for item in gen.allGeometryItems {
            if let sym = item.symbolName {
                XCTAssertTrue(
                    QuestionGenerator.verifiedIOS15GeometrySymbols.contains(sym),
                    "Geometry symbol \(sym) must be iOS 15.6 compatible"
                )
                XCTAssertNotNil(
                    GeometryShapeKind(symbolName: sym),
                    "Geometry item \(item.key) symbol \(sym) must render with sharp-cornered GeometryShapeView"
                )
            }
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .geometry, level: level).count, 18)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .geometry, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .geometry, level: level, playerID: "test_geometry", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Geometry \(level)")
        }
    }

    // MARK: - 22. Astronomy (A10) Tests & Pre-iOS 16 Gating
    func testAstronomyAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allAstronomyItems.count, 108)
        XCTAssertEqual(Set(gen.allAstronomyItems.map { $0.key }).count, 108)
        XCTAssertTrue(GameType.astronomy.requiresIOS16)
        XCTAssertTrue(ProgressCategory.astronomy.requiresIOS16)

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .astronomy, level: level).count, 18)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .astronomy, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .astronomy, level: level, playerID: "test_astronomy", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Astronomy \(level)")
        }
    }

    private func verifyGeneratedAssetFiles(folder: String, assetNames: [String]) {
        let repoRoot = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let folderURL = repoRoot.appendingPathComponent("Imagea/AssetsV2.xcassets/\(folder)")
        let fm = FileManager.default
        guard fm.fileExists(atPath: folderURL.path) else {
            XCTFail("Expected asset folder missing at \(folderURL.path)")
            return
        }
        for name in assetNames {
            let imageset = folderURL.appendingPathComponent("\(name).imageset")
            XCTAssertTrue(fm.fileExists(atPath: imageset.appendingPathComponent("\(name)@2x.png").path), "Missing @2x asset for \(name)")
            XCTAssertTrue(fm.fileExists(atPath: imageset.appendingPathComponent("\(name)@3x.png").path), "Missing @3x asset for \(name)")
        }
    }

    // MARK: - 23. Analog Clock (A2) Tests
    func testAnalogClockAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allAnalogClockItems.count, 108)
        XCTAssertEqual(Set(gen.allAnalogClockItems.map { $0.key }).count, 108)
        verifyGeneratedAssetFiles(folder: "Clocks", assetNames: gen.allAnalogClockItems.map { $0.assetName })

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .analogClock, level: level).count, 18)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .analogClock, level: level)
                XCTAssertNotNil(q.flagImageName)
                if level == .godlike {
                    XCTAssertNotNil(q.promptImageCaption)
                }
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .analogClock, level: level, playerID: "test_clock", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Analog Clock \(level)")
        }
    }

    // MARK: - 24. Music Notation (A9) Tests
    func testMusicNotationAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allMusicNotationItems.count, 108)
        XCTAssertEqual(Set(gen.allMusicNotationItems.map { $0.key }).count, 108)
        verifyGeneratedAssetFiles(folder: "Music", assetNames: gen.allMusicNotationItems.map { $0.assetName })

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .musicNotation, level: level).count, 18)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .musicNotation, level: level)
                XCTAssertNotNil(q.flagImageName)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .musicNotation, level: level, playerID: "test_music", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Music \(level)")
        }
    }

    // MARK: - 25. Road & Traffic Signs (A11) Tests
    func testTrafficSignsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allTrafficSignItems.count, 96)
        XCTAssertEqual(Set(gen.allTrafficSignItems.map { $0.key }).count, 96)
        verifyGeneratedAssetFiles(folder: "TrafficSigns", assetNames: gen.allTrafficSignItems.map { $0.assetName })

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .trafficSigns, level: level).count, 16)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .trafficSigns, level: level)
                XCTAssertNotNil(q.flagImageName)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .trafficSigns, level: level, playerID: "test_signs", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Traffic Signs \(level)")
        }
    }

    // MARK: - 26. Country Silhouettes (A3) Tests
    func testCountrySilhouettesAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allCountrySilhouetteItems.count, 203)
        XCTAssertEqual(Set(gen.allCountrySilhouetteItems.map { $0.countryName }), Set(gen.allCountries))
        verifyGeneratedAssetFiles(folder: "Silhouettes", assetNames: gen.allCountrySilhouetteItems.map { $0.assetName })

        for level in GameLevel.allCases {
            let levelKeys = gen.itemKeysForLevel(gameType: .countrySilhouettes, level: level)
            XCTAssertGreaterThanOrEqual(levelKeys.count, 25, "Expected >= 25 countries in Country Silhouettes \(level)")
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .countrySilhouettes, level: level)
                XCTAssertNotNil(q.flagImageName)
                XCTAssertTrue(q.promptImageIsTemplate)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
            }
            let session = gen.generateGameQuestions(gameType: .countrySilhouettes, level: level, playerID: "test_silhouettes", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Country Silhouettes \(level)")
        }
    }
}

