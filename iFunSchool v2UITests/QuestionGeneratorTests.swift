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
                    let hasPrompt = !q.text.isEmpty || q.promptSymbolName != nil || q.flagImageName != nil || q.audioPrompt != nil
                    XCTAssertTrue(hasPrompt, "Question prompt empty for \(gameType) level \(level)")
                    XCTAssertTrue([2, 4, 6].contains(q.options.count), "Options count should be 2, 4, or 6 for \(gameType) level \(level)")
                    XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < q.options.count, "Invalid correctIndex for \(gameType) level \(level)")
                    if let visuals = q.optionVisuals {
                        XCTAssertEqual(visuals.count, q.options.count, "Visuals count mismatch for \(gameType) level \(level)")
                    }
                    XCTAssertGreaterThan(q.maxTime, 0, "Invalid maxTime for \(gameType) level \(level)")

                    let uniqueOptions = Set(q.options)
                    XCTAssertEqual(uniqueOptions.count, q.options.count, "Duplicate options generated in \(gameType) level \(level): \(q.options)")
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
        XCTAssertEqual(GameType.allCases.count, 48)
        if #available(iOS 16.0, macOS 13.0, tvOS 16.0, *) {
            XCTAssertEqual(GameType.availableCases.count, 48)
            XCTAssertTrue(GameType.astronomy.isAvailableOnCurrentOS)
        } else {
            XCTAssertEqual(GameType.availableCases.count, 47)
            XCTAssertFalse(GameType.astronomy.isAvailableOnCurrentOS)
        }
        let ios15NewGames: [GameType] = [
            .geometry, .analogClock, .musicNotation, .trafficSigns, .countrySilhouettes,
            .countryBorders, .primeSieve, .elementFamilies,
            .reverseFlags, .trueFalseBlitz, .colorMatching,
            .sortNumbers, .scienceSequences, .historicalTimelines,
            .earTraining, .audioMorse, .spokenMath,
            .irregularVerbs, .worldRivers, .riverShapes
        ]
        for game in ios15NewGames {
            XCTAssertTrue(game.isAvailableOnCurrentOS, "\(game) must be available on iOS 15.6+")
            XCTAssertFalse(game.requiresIOS16, "\(game) must not require iOS 16")
            if let cat = game.progressCategory {
                XCTAssertFalse(cat.requiresIOS16)
            }
        }
        XCTAssertTrue(GameType.earTraining.suppressesBackgroundMusic)
        XCTAssertTrue(GameType.audioMorse.suppressesBackgroundMusic)
        XCTAssertTrue(GameType.spokenMath.suppressesBackgroundMusic)
        XCTAssertFalse(GameType.addition.suppressesBackgroundMusic)
        XCTAssertEqual(StreakTracker.shared.maxStreakDays, GameCategory.totalStreakDays)
        XCTAssertGreaterThanOrEqual(GameCategory.totalStreakDays, GameCategory.minimumStreakDays)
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
        for region in TrafficSignRegion.allCases {
            let items = gen.trafficSignItems(for: region)
            XCTAssertEqual(items.count, 96, "Expected 96 signs for \(region)")
            XCTAssertEqual(Set(items.map { $0.key }).count, 96, "Expected 96 unique keys for \(region)")
            verifyGeneratedAssetFiles(folder: region.assetFolderName, assetNames: items.map { $0.assetName })

            for level in GameLevel.allCases {
                let pool = gen.trafficSignPool(for: level, region: region)
                XCTAssertEqual(pool.count, 16, "Expected 16 signs in \(region) \(level)")
                for _ in 0..<15 {
                    let q = gen.generateTrafficSigns(level: level, maxTime: 15, region: region)
                    XCTAssertNotNil(q.flagImageName)
                    XCTAssertEqual(q.options.count, 4)
                    XCTAssertEqual(Set(q.options).count, 4)
                    XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
                }
            }
        }
        for level in GameLevel.allCases {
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

    // MARK: - 27. Multi-Select Country Borders (B2) Tests
    func testCountryBordersAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allCountryBorderItems.count, 96)
        XCTAssertEqual(Set(gen.allCountryBorderItems.map { $0.key }).count, 96)

        // Verify dataset integrity and border symmetry
        let allSet = Set(gen.allCountries)
        var borderMap: [String: Set<String>] = [:]
        for item in gen.allCountryBorderItems {
            XCTAssertTrue(allSet.contains(item.country), "Unknown border country \(item.country)")
            XCTAssertGreaterThanOrEqual(item.neighbors.count, 1)
            for n in item.neighbors {
                XCTAssertTrue(allSet.contains(n), "Unknown neighbor \(n) of \(item.country)")
                XCTAssertNotEqual(n, item.country)
            }
            borderMap[item.country] = Set(item.neighbors)
        }
        for (c, ns) in borderMap {
            for n in ns {
                if let reverseSet = borderMap[n] {
                    XCTAssertTrue(reverseSet.contains(c), "Asymmetric border: \(c) lists \(n) but \(n) does not list \(c)")
                }
            }
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .countryBorders, level: level).count, 16)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .countryBorders, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                guard case .multiSelect(let correctIndices) = q.interactionMode else {
                    XCTFail("Expected .multiSelect for Country Borders")
                    continue
                }
                XCTAssertGreaterThanOrEqual(correctIndices.count, 1)
                XCTAssertLessThanOrEqual(correctIndices.count, 3)
                for idx in correctIndices {
                    XCTAssertTrue(idx >= 0 && idx < 4)
                }
            }
            let session = gen.generateGameQuestions(gameType: .countryBorders, level: level, playerID: "test_borders", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Country Borders \(level)")
        }
    }

    // MARK: - 28. Multi-Select Prime & Factor Sieve (B2) Tests
    func testPrimeSieveAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allPrimeSieveItems.count, 96)
        XCTAssertEqual(Set(gen.allPrimeSieveItems.map { $0.key }).count, 96)

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .primeSieve, level: level).count, 16)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .primeSieve, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                guard case .multiSelect(let correctIndices) = q.interactionMode else {
                    XCTFail("Expected .multiSelect for Prime Sieve")
                    continue
                }
                XCTAssertGreaterThanOrEqual(correctIndices.count, 1)
                XCTAssertLessThanOrEqual(correctIndices.count, 3)
                for idx in correctIndices {
                    XCTAssertTrue(idx >= 0 && idx < 4)
                }
            }
            let session = gen.generateGameQuestions(gameType: .primeSieve, level: level, playerID: "test_sieve", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Prime Sieve \(level)")
        }
    }

    // MARK: - 29. Multi-Select Element Families (B2) & ViewModel Tests
    func testElementFamiliesAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allElementFamilyItems.count, 96)
        XCTAssertEqual(Set(gen.allElementFamilyItems.map { $0.key }).count, 96)

        let validSymbols = Set(gen.allElements.map { $0.symbol })
        for item in gen.allElementFamilyItems {
            XCTAssertGreaterThanOrEqual(item.matchingSymbols.count, 2)
            for sym in item.matchingSymbols {
                XCTAssertTrue(validSymbols.contains(sym), "Unknown element symbol \(sym) in \(item.key)")
            }
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .elementFamilies, level: level).count, 16)
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .elementFamilies, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                guard case .multiSelect(let correctIndices) = q.interactionMode else {
                    XCTFail("Expected .multiSelect for Element Families")
                    continue
                }
                XCTAssertGreaterThanOrEqual(correctIndices.count, 1)
                XCTAssertLessThanOrEqual(correctIndices.count, 3)
                for idx in correctIndices {
                    XCTAssertTrue(idx >= 0 && idx < 4)
                }
            }
            let session = gen.generateGameQuestions(gameType: .elementFamilies, level: level, playerID: "test_elemfam", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Session questions should be unique for Element Families \(level)")
        }
    }

    // MARK: - 30. Reverse Flags (B3 - 37) Visual Tiles & Shared Flag Progress
    func testReverseFlagsAllLevelsAndVisualOptions() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(GameType.reverseFlags.progressCategory, .flags)
        XCTAssertFalse(GameType.reverseFlags.requiresIOS16)

        for level in GameLevel.allCases {
            XCTAssertEqual(
                gen.itemKeysForLevel(gameType: .reverseFlags, level: level),
                gen.itemKeysForLevel(gameType: .flags, level: level)
            )
            let expectedOptions = (level == .ultimate || level == .godlike) ? 6 : 4
            for _ in 0..<15 {
                let q = gen.generateQuestion(gameType: .reverseFlags, level: level)
                XCTAssertNil(q.flagImageName)
                XCTAssertEqual(q.options.count, expectedOptions)
                XCTAssertEqual(Set(q.options).count, expectedOptions)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < expectedOptions)
                XCTAssertTrue(q.itemKey.hasPrefix("country_"))
                guard let visuals = q.optionVisuals, visuals.count == expectedOptions else {
                    XCTFail("Expected \(expectedOptions) visual options for Reverse Flags at \(level)")
                    continue
                }
                for visual in visuals {
                    if case .image(let name, let isTemplate) = visual {
                        XCTAssertFalse(name.isEmpty)
                        XCTAssertFalse(isTemplate)
                    } else {
                        XCTFail("Expected .image visual for Reverse Flags")
                    }
                }
            }
            let session = gen.generateGameQuestions(gameType: .reverseFlags, level: level, playerID: "test_rev_flags", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 31. True / False Blitz (B3 - 38) 2-Option Speed Mode
    func testTrueFalseBlitzAllLevels() throws {
        let gen = QuestionGenerator.shared
        XCTAssertNil(GameType.trueFalseBlitz.progressCategory)
        XCTAssertFalse(GameType.trueFalseBlitz.requiresIOS16)

        for level in GameLevel.allCases {
            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .trueFalseBlitz, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 2)
                XCTAssertEqual(Set(q.options).count, 2)
                XCTAssertTrue(q.correctIndex == 0 || q.correctIndex == 1)
                XCTAssertGreaterThanOrEqual(q.maxTime, 6.5)
            }
            let session = gen.generateGameQuestions(gameType: .trueFalseBlitz, level: level, playerID: "test_tf_blitz", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.text }).count, 15, "True/False Blitz statements should stay distinct in one session")
        }
    }

    // MARK: - 32. Color Matching (B3 - 39) Swatch Tiles & 96 Items
    func testColorMatchingAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allColorMatchingItems.count, 96)
        XCTAssertEqual(Set(gen.allColorMatchingItems.map { $0.key }).count, 96)
        XCTAssertEqual(GameType.colorMatching.progressCategory, .colorMatching)
        XCTAssertFalse(GameType.colorMatching.requiresIOS16)

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .colorMatching, level: level).count, 16)
            let expectedOptions = (level == .ultimate || level == .godlike) ? 6 : 4
            for _ in 0..<20 {
                let q = gen.generateQuestion(gameType: .colorMatching, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, expectedOptions)
                XCTAssertEqual(Set(q.options).count, expectedOptions)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < expectedOptions)
                guard let visuals = q.optionVisuals, visuals.count == expectedOptions else {
                    XCTFail("Expected \(expectedOptions) color swatches for Color Matching at \(level)")
                    continue
                }
                var swatchHexes = Set<String>()
                for visual in visuals {
                    if case .colorSwatch(let hex, _) = visual {
                        XCTAssertTrue(hex.hasPrefix("#") && hex.count == 7)
                        swatchHexes.insert(hex.uppercased())
                    } else {
                        XCTFail("Expected .colorSwatch visual for Color Matching")
                    }
                }
                XCTAssertEqual(swatchHexes.count, expectedOptions, "All color swatches in one question must be distinct")
            }
            let session = gen.generateGameQuestions(gameType: .colorMatching, level: level, playerID: "test_colors", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Color Matching session items should be unique")
        }
    }

    // MARK: - 33. Sort Values (B4 - 40) Tap-to-Order & Strict Value Monotonicity
    func testSortNumbersAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allSortNumberItems.count, 96)
        XCTAssertEqual(Set(gen.allSortNumberItems.map { $0.key }).count, 96)
        XCTAssertEqual(GameType.sortNumbers.progressCategory, .sortNumbers)
        XCTAssertFalse(GameType.sortNumbers.requiresIOS16)

        for item in gen.allSortNumberItems {
            XCTAssertEqual(item.entries.count, 4, "Expected 4 entries for \(item.key)")
            for i in 0..<3 {
                XCTAssertLessThan(item.entries[i].value + 1e-6, item.entries[i + 1].value, "Non-monotonic values in \(item.key): \(item.entries.map { $0.value })")
            }
            XCTAssertEqual(Set(item.entries.map { $0.label }).count, 4, "Duplicate labels in \(item.key)")
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .sortNumbers, level: level).count, 16)
            for _ in 0..<15 {
                let q = gen.generateQuestion(gameType: .sortNumbers, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                guard case .tapToOrder(let correctOrder) = q.interactionMode else {
                    XCTFail("Expected .tapToOrder for Sort Numbers")
                    continue
                }
                XCTAssertEqual(correctOrder.count, 4)
                XCTAssertEqual(Set(correctOrder), Set([0, 1, 2, 3]))
            }
            let session = gen.generateGameQuestions(gameType: .sortNumbers, level: level, playerID: "test_sort", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }

        if let sampleItem = gen.allSortNumberItems.first {
            var uniqueSets = Set<Set<String>>()
            var hints = Set<String>()
            for _ in 0..<20 {
                let q = gen.makeSortNumberQuestion(from: sampleItem, maxTime: 25)
                XCTAssertEqual(Set(q.options).count, 4)
                uniqueSets.insert(Set(q.options))
                if let sub = q.subtext { hints.insert(sub) }
            }
            XCTAssertGreaterThan(uniqueSets.count, 6, "Expected procedural value sets across repeated plays of the same sort key")
            XCTAssertEqual(hints.count, 2, "Expected both ascending and descending directions")
        }
    }

    // MARK: - 34. Science & Solar Sequences (B4 - 41) Tap-to-Order & 6-Lang Distinction
    func testScienceSequencesAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allScienceSequenceItems.count, 96)
        XCTAssertEqual(Set(gen.allScienceSequenceItems.map { $0.key }).count, 96)
        XCTAssertEqual(GameType.scienceSequences.progressCategory, .scienceSequences)
        XCTAssertFalse(GameType.scienceSequences.requiresIOS16)

        let langs = ["de", "en", "es", "fr", "he", "pl"]
        for item in gen.allScienceSequenceItems {
            XCTAssertEqual(item.steps.count, 4, "Expected 4 steps for \(item.key)")
            for lang in langs {
                XCTAssertFalse((item.titles[lang] ?? "").isEmpty, "Missing title for \(item.key) in \(lang)")
                let localizedSteps = item.steps.map { $0[lang] ?? "" }
                XCTAssertTrue(localizedSteps.allSatisfy { !$0.isEmpty }, "Empty step in \(item.key) for \(lang)")
                XCTAssertEqual(Set(localizedSteps).count, 4, "Duplicate step labels in \(item.key) for \(lang): \(localizedSteps)")
            }
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .scienceSequences, level: level).count, 16)
            for _ in 0..<15 {
                let q = gen.generateQuestion(gameType: .scienceSequences, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                guard case .tapToOrder(let correctOrder) = q.interactionMode else {
                    XCTFail("Expected .tapToOrder for Science Sequences")
                    continue
                }
                XCTAssertEqual(correctOrder.count, 4)
                XCTAssertEqual(Set(correctOrder), Set([0, 1, 2, 3]))
            }
            let session = gen.generateGameQuestions(gameType: .scienceSequences, level: level, playerID: "test_sciseq", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 35. Historical Timelines (B4 - 42) Tap-to-Order & Strict Year Monotonicity
    func testHistoricalTimelinesAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allHistoricalTimelineItems.count, 96)
        XCTAssertEqual(Set(gen.allHistoricalTimelineItems.map { $0.key }).count, 96)
        XCTAssertEqual(GameType.historicalTimelines.progressCategory, .historicalTimelines)
        XCTAssertFalse(GameType.historicalTimelines.requiresIOS16)

        let langs = ["de", "en", "es", "fr", "he", "pl"]
        for item in gen.allHistoricalTimelineItems {
            XCTAssertEqual(item.events.count, 4, "Expected 4 events for \(item.key)")
            for i in 0..<3 {
                XCTAssertLessThan(item.events[i].year, item.events[i + 1].year, "Non-increasing years in \(item.key): \(item.events.map { $0.year })")
            }
            for lang in langs {
                XCTAssertFalse((item.titles[lang] ?? "").isEmpty, "Missing title for \(item.key) in \(lang)")
                let localizedEvents = item.events.map { $0.titles[lang] ?? "" }
                XCTAssertTrue(localizedEvents.allSatisfy { !$0.isEmpty }, "Empty event in \(item.key) for \(lang)")
                XCTAssertEqual(Set(localizedEvents).count, 4, "Duplicate event titles in \(item.key) for \(lang): \(localizedEvents)")
            }
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .historicalTimelines, level: level).count, 16)
            for _ in 0..<15 {
                let q = gen.generateQuestion(gameType: .historicalTimelines, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                guard case .tapToOrder(let correctOrder) = q.interactionMode else {
                    XCTFail("Expected .tapToOrder for Historical Timelines")
                    continue
                }
                XCTAssertEqual(correctOrder.count, 4)
                XCTAssertEqual(Set(correctOrder), Set([0, 1, 2, 3]))
            }
            let session = gen.generateGameQuestions(gameType: .historicalTimelines, level: level, playerID: "test_hist", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 36. Ear Training (B1 - 43) Synthesized Audio Prompts & 96 Items
    func testEarTrainingAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allEarTrainingItems.count, 96)
        XCTAssertEqual(Set(gen.allEarTrainingItems.map { $0.key }).count, 96)
        XCTAssertEqual(GameType.earTraining.progressCategory, .earTraining)
        XCTAssertFalse(GameType.earTraining.requiresIOS16)
        XCTAssertTrue(GameType.earTraining.suppressesBackgroundMusic)

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .earTraining, level: level).count, 16)
            for _ in 0..<15 {
                let q = gen.generateQuestion(gameType: .earTraining, level: level)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
                if case .toneSequence(let events, _) = q.audioPrompt {
                    XCTAssertFalse(events.isEmpty)
                    for event in events {
                        XCTAssertFalse(event.frequencies.isEmpty)
                        XCTAssertTrue(event.frequencies.allSatisfy { $0 > 20.0 && $0 < 5000.0 })
                        XCTAssertGreaterThan(event.duration, 0)
                    }
                    XCTAssertGreaterThan(q.audioPrompt?.estimatedDuration ?? 0, 0.3)
                } else {
                    XCTFail("Expected .toneSequence audioPrompt for Ear Training")
                }
            }
            let session = gen.generateGameQuestions(gameType: .earTraining, level: level, playerID: "test_ear", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 37. Audio Morse Code (B1 - 44) Pure Tone Oscillator & 96 Items
    func testAudioMorseAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allAudioMorseItems.count, 96)
        XCTAssertEqual(Set(gen.allAudioMorseItems.map { $0.key }).count, 96)
        XCTAssertEqual(GameType.audioMorse.progressCategory, .audioMorse)
        XCTAssertFalse(GameType.audioMorse.requiresIOS16)
        XCTAssertTrue(GameType.audioMorse.suppressesBackgroundMusic)

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .audioMorse, level: level).count, 16)
            for _ in 0..<15 {
                let q = gen.generateQuestion(gameType: .audioMorse, level: level)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
                XCTAssertNotNil(q.promptImageCaption)
                if case .morse(let code, let unit, let freq) = q.audioPrompt {
                    XCTAssertFalse(code.isEmpty)
                    XCTAssertGreaterThan(unit, 0.05)
                    XCTAssertGreaterThan(freq, 200.0)
                    XCTAssertGreaterThan(q.audioPrompt?.estimatedDuration ?? 0, 0.2)
                } else {
                    XCTFail("Expected .morse audioPrompt for Audio Morse")
                }
            }
            let session = gen.generateGameQuestions(gameType: .audioMorse, level: level, playerID: "test_morse", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 38. Spoken Mental Math (B1 - 45) Speech Synthesis & Distinct Sessions
    func testSpokenMathAllLevels() throws {
        let gen = QuestionGenerator.shared
        XCTAssertNil(GameType.spokenMath.progressCategory)
        XCTAssertFalse(GameType.spokenMath.requiresIOS16)
        XCTAssertTrue(GameType.spokenMath.suppressesBackgroundMusic)

        for level in GameLevel.allCases {
            for _ in 0..<15 {
                let q = gen.generateQuestion(gameType: .spokenMath, level: level)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
                XCTAssertNotNil(q.promptImageCaption)
                if case .speech(let text, let lang, let rate) = q.audioPrompt {
                    XCTAssertFalse(text.isEmpty)
                    XCTAssertFalse(lang.isEmpty)
                    XCTAssertGreaterThan(rate, 0.3)
                    XCTAssertLessThan(rate, 0.7)
                    XCTAssertGreaterThan(q.audioPrompt?.estimatedDuration ?? 0, 0.5)
                } else {
                    XCTFail("Expected .speech audioPrompt for Spoken Math")
                }
            }
            let session = gen.generateGameQuestions(gameType: .spokenMath, level: level, playerID: "test_spoken", count: 15)
            XCTAssertEqual(session.count, 15)
            let spokenTexts = session.compactMap { $0.promptImageCaption }
            XCTAssertEqual(Set(spokenTexts).count, 15, "Spoken Math session equations should stay distinct at \(level)")
        }
    }

    // MARK: - 39. English Irregular Verbs (46) 162 Verbs × Semi-Random Context Sentences
    func testIrregularVerbsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(gen.allIrregularVerbItems.count, 162)
        XCTAssertEqual(Set(gen.allIrregularVerbItems.map { $0.key }).count, 162)
        XCTAssertEqual(Set(gen.allIrregularVerbItems.map { $0.v1.lowercased() }).count, 162)
        XCTAssertEqual(GameType.irregularVerbs.progressCategory, .irregularVerbs)
        XCTAssertFalse(GameType.irregularVerbs.requiresIOS16)
        XCTAssertFalse(GameType.irregularVerbs.suppressesBackgroundMusic)

        for item in gen.allIrregularVerbItems {
            XCTAssertFalse(item.v1.isEmpty)
            XCTAssertFalse(item.v2.isEmpty)
            XCTAssertFalse(item.v3.isEmpty)
            XCTAssertFalse(item.displayForms.isEmpty)
            XCTAssertFalse(item.complements.isEmpty)
            for lvl in GameLevel.allCases {
                let q = gen.makeIrregularVerbQuestion(from: item, level: lvl, maxTime: gen.getMaxTime(for: lvl))
                XCTAssertTrue(q.text.contains("___"), "Expected blank in \(item.key) at \(lvl): \(q.text)")
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(item.key) at \(lvl)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options in \(item.key): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
                let altsLower = Set(item.acceptedAlternates.map { $0.lowercased() })
                for (idx, opt) in q.options.enumerated() where idx != q.correctIndex {
                    XCTAssertFalse(altsLower.contains(opt.lowercased()), "Accepted alternate '\(opt)' used as wrong distractor for \(item.key)")
                }
            }
        }

        if let swimItem = gen.allIrregularVerbItems.first(where: { $0.v1 == "swim" }) {
            let sentences = Set((0..<40).map { _ in
                gen.makeIrregularVerbQuestion(from: swimItem, level: .beginner, maxTime: 25).text
            })
            XCTAssertGreaterThan(sentences.count, 4, "Expected multiple semi-random sentences for swim")
        } else {
            XCTFail("Expected swim verb item")
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .irregularVerbs, level: level).count, 27)
            let session = gen.generateGameQuestions(gameType: .irregularVerbs, level: level, playerID: "test_irreg", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Irregular verbs session should have 15 distinct verbs at \(level)")
        }
    }

    // MARK: - 40. World Rivers (47) & River Shapes (48)
    func testWorldRiversAndRiverShapesAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let rivers = gen.allRiverItems
        XCTAssertEqual(rivers.count, 96)
        XCTAssertEqual(Set(rivers.map { $0.key }).count, 96)
        XCTAssertEqual(Set(rivers.map { $0.shapeKey }).count, 96)
        XCTAssertEqual(Set(rivers.map { $0.shapeAssetName }).count, 96)

        XCTAssertEqual(GameType.worldRivers.progressCategory, .worldRivers)
        XCTAssertEqual(GameType.riverShapes.progressCategory, .riverShapes)
        XCTAssertFalse(GameType.worldRivers.requiresIOS16)
        XCTAssertFalse(GameType.riverShapes.requiresIOS16)
        XCTAssertEqual(GameType.worldRivers.categoryColor, GameType.flags.categoryColor)
        XCTAssertEqual(GameType.worldRivers.categoryColor, GameType.capitals.categoryColor)
        XCTAssertEqual(GameType.riverShapes.categoryColor, GameType.flags.categoryColor)

        let allCountriesSet = Set(gen.allCountries)
        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        let riverKeySet = Set(rivers.map { $0.key })

        for body in WaterBody.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((body.names[lang] ?? "").isEmpty, "Missing \(lang) name for WaterBody.\(body.rawValue)")
            }
        }

        for river in rivers {
            XCTAssertTrue(allCountriesSet.contains(river.sourceCountry), "Source country '\(river.sourceCountry)' missing in allCountries for \(river.key)")
            XCTAssertFalse(river.countries.isEmpty, "Empty countries list for \(river.key)")
            for c in river.countries {
                XCTAssertTrue(allCountriesSet.contains(c), "Country '\(c)' missing in allCountries for \(river.key)")
            }
            for lang in requiredLangs {
                XCTAssertFalse((river.names[lang] ?? "").isEmpty, "Missing \(lang) name for \(river.key)")
            }
            if case .river(let parentKey) = river.mouth {
                XCTAssertTrue(riverKeySet.contains(parentKey), "Parent river '\(parentKey)' missing for \(river.key)")
                XCTAssertNotEqual(parentKey, river.key, "River \(river.key) cannot flow into itself")
            }
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .worldRivers, level: level).count, 16)
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .riverShapes, level: level).count, 16)

            for _ in 0..<45 {
                let q = gen.generateQuestion(gameType: .worldRivers, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for worldRivers at \(level)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })
                if case .multiSelect(let correctIndices) = q.interactionMode {
                    XCTAssertTrue((1...4).contains(correctIndices.count), "Expected 1..4 correct indices for \(q.itemKey)")
                    XCTAssertTrue(correctIndices.allSatisfy { (0..<4).contains($0) })
                    if let river = gen.riverByKey(q.itemKey),
                       q.subtext == NSLocalizedString("prompt_river_select_countries", comment: "") {
                        let validNames = Set(river.countries.map { gen.localizedCountryName(for: $0).lowercased() })
                        for idx in 0..<4 {
                            let optLower = q.options[idx].lowercased()
                            XCTAssertEqual(correctIndices.contains(idx), validNames.contains(optLower), "Mismatch for \(river.key) option \(q.options[idx])")
                        }
                    } else if let river = gen.riverByKey(q.itemKey),
                              q.subtext == NSLocalizedString("prompt_river_select_tributaries", comment: "") {
                        let validTribs = Set(gen.localizedTributaryNames(for: river).map { $0.lowercased() })
                        for idx in 0..<4 {
                            let optLower = q.options[idx].lowercased()
                            if !correctIndices.contains(idx) {
                                XCTAssertFalse(validTribs.contains(optLower), "Tributary \(q.options[idx]) leaked as decoy for \(river.key)")
                            }
                        }
                    }
                } else {
                    XCTAssertTrue((0..<4).contains(q.correctIndex))
                }
            }

            let riversSession = gen.generateGameQuestions(gameType: .worldRivers, level: level, playerID: "test_rivers", count: 15)
            XCTAssertEqual(riversSession.count, 15)
            XCTAssertEqual(Set(riversSession.map { $0.itemKey }).count, 15)

            for _ in 0..<25 {
                let q = gen.generateQuestion(gameType: .riverShapes, level: level)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4)
                XCTAssertTrue((0..<4).contains(q.correctIndex))
                XCTAssertNotNil(q.flagImageName)
                XCTAssertFalse(q.promptImageIsTemplate)
            }

            let shapesSession = gen.generateGameQuestions(gameType: .riverShapes, level: level, playerID: "test_river_shapes", count: 15)
            XCTAssertEqual(shapesSession.count, 15)
            XCTAssertEqual(Set(shapesSession.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 41. Game Categories
    func testGameCategoriesCoverAllGamesAndColors() throws {
        let allGames = GameType.allCases
        let grouped = Dictionary(grouping: allGames, by: \.category)

        XCTAssertEqual(allGames.count, 48, "Expected 48 GameType cases")
        XCTAssertEqual(grouped.values.flatMap { $0 }.count, allGames.count, "All games must map to a single category with no duplicates")
        XCTAssertEqual(Set(grouped.keys), Set(GameCategory.allCases), "Every GameCategory must have at least one game")

        for category in GameCategory.allCases {
            XCTAssertFalse(category.title.isEmpty, "Category title should not be empty for \(category.rawValue)")
            XCTAssertFalse(category.systemIcon.isEmpty, "Category icon should not be empty for \(category.rawValue)")
            XCTAssertGreaterThanOrEqual(grouped[category]?.count ?? 0, 1, "Category \(category.rawValue) should contain at least 1 game")
        }

        for game in allGames {
            XCTAssertEqual(game.categoryColor, game.category.color, "categoryColor should match category.color for \(game)")
        }
    }

    // MARK: - 42. Category Progression & Proportional Day Unlocks
    func testCategoryProgressionAndProportionalDayUnlocks() throws {
        // Exact user example: maxDays = 30
        let days30 = (0..<30).map { GameCategory.requiredDayForMedium(gameIndexInCategory: $0, categoryCount: 30, maxDays: 30) }
        XCTAssertEqual(days30, Array(1...30))

        let days10 = (0..<10).map { GameCategory.requiredDayForMedium(gameIndexInCategory: $0, categoryCount: 10, maxDays: 30) }
        XCTAssertEqual(days10, [3, 6, 9, 12, 15, 18, 21, 24, 27, 30])

        let days2 = (0..<2).map { GameCategory.requiredDayForMedium(gameIndexInCategory: $0, categoryCount: 2, maxDays: 30) }
        XCTAssertEqual(days2, [15, 30])

        // Check unlockedMediumCount consistency against schedule for live categories
        let maxDays = GameCategory.totalStreakDays
        XCTAssertEqual(maxDays, max(30, GameCategory.maxCategoryGameCount))

        for category in GameCategory.allCases {
            let schedule = category.mediumSchedule(maxDays: maxDays)
            XCTAssertFalse(schedule.isEmpty)
            XCTAssertEqual(schedule.last?.requiredDay, maxDays, "Last game in \(category.rawValue) should unlock on day \(maxDays)")

            let days = schedule.map(\.requiredDay)
            for idx in 1..<days.count {
                XCTAssertGreaterThan(days[idx], days[idx - 1], "Unlock days must strictly increase for \(category.rawValue)")
            }

            for d in 0...maxDays {
                let expected = schedule.filter { $0.requiredDay <= d }.count
                XCTAssertEqual(category.unlockedMediumCount(forDay: d, maxDays: maxDays), expected)
            }
        }

        // Mastery tier boundaries
        XCTAssertEqual(CategoryMasteryTier.tier(earned: 0, total: 12), .none)
        XCTAssertEqual(CategoryMasteryTier.tier(earned: 2, total: 12), .none)
        XCTAssertEqual(CategoryMasteryTier.tier(earned: 3, total: 12), .bronze)
        XCTAssertEqual(CategoryMasteryTier.tier(earned: 6, total: 12), .silver)
        XCTAssertEqual(CategoryMasteryTier.tier(earned: 9, total: 12), .gold)
        XCTAssertEqual(CategoryMasteryTier.tier(earned: 12, total: 12), .master)

        // Aggregate schedule checks across all categories
        XCTAssertEqual(GameCategory.totalUnlockedMediumCount(forDay: 0, maxDays: maxDays), 0)
        XCTAssertEqual(GameCategory.totalUnlockedMediumCount(forDay: maxDays, maxDays: maxDays), GameType.availableCases.count)
        let firstUpcoming = GameCategory.nextUpcomingMediumUnlock(afterDay: 0, maxDays: maxDays)
        let expectedFirstDay = GameCategory.requiredDayForMedium(
            gameIndexInCategory: 0,
            categoryCount: GameCategory.maxCategoryGameCount,
            maxDays: maxDays
        )
        XCTAssertEqual(firstUpcoming?.day, expectedFirstDay)
        XCTAssertEqual(firstUpcoming?.games, GameCategory.allMediumUnlocks(onDay: expectedFirstDay, maxDays: maxDays))
        XCTAssertNil(GameCategory.nextUpcomingMediumUnlock(afterDay: maxDays, maxDays: maxDays))

        // GameItem purchase gating for lock reasons
        let dayLocked = GameItem(
            id: "1_2",
            gameType: .addition,
            level: .medium,
            requiredGoldStars: 14,
            requiredSilverStars: 0,
            requiredStreakDay: 3,
            categoryGoldStars: 14,
            currentStreakDay: 1,
            status: .locked,
            lockReason: .requiresStreakDay
        )
        XCTAssertTrue(dayLocked.isPurchaseGated)

        let starLocked = GameItem(
            id: "1_1",
            gameType: .addition,
            level: .easy,
            requiredGoldStars: 3,
            requiredSilverStars: 0,
            requiredStreakDay: 0,
            categoryGoldStars: 1,
            currentStreakDay: 1,
            status: .locked,
            lockReason: .notEnoughStars
        )
        XCTAssertFalse(starLocked.isPurchaseGated)

        let subLocked = GameItem(
            id: "1_3",
            gameType: .addition,
            level: .hard,
            requiredGoldStars: 0,
            requiredSilverStars: 0,
            status: .locked,
            lockReason: .requiresSubscription
        )
        XCTAssertTrue(subLocked.isPurchaseGated)
    }
}

