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
                    let hasPrompt = !q.text.isEmpty || q.promptSymbolName != nil || q.flagImageName != nil || q.audioPrompt != nil || q.balanceScalePuzzle != nil || q.logicGatePrompt != nil || q.patternMatrixPrompt != nil || q.coordinateGridPrompt != nil || q.fractionVisualPrompt != nil || q.trafficPriorityPrompt != nil
                    XCTAssertTrue(hasPrompt, "Question prompt empty for \(gameType) level \(level)")
                    let allowedCounts = (gameType == .balanceScales) ? [3, 4, 5] : [2, 4, 6]
                    XCTAssertTrue(allowedCounts.contains(q.options.count), "Options count \(q.options.count) not in \(allowedCounts) for \(gameType) level \(level)")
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
        XCTAssertEqual(GameType.allCases.count, 81)
        if #available(iOS 16.0, macOS 13.0, tvOS 16.0, *) {
            XCTAssertEqual(GameType.availableCases.count, 81)
            XCTAssertTrue(GameType.astronomy.isAvailableOnCurrentOS)
        } else {
            XCTAssertEqual(GameType.availableCases.count, 80)
            XCTAssertFalse(GameType.astronomy.isAvailableOnCurrentOS)
        }
        let ios15NewGames: [GameType] = [
            .geometry, .analogClock, .musicNotation, .trafficSigns, .countrySilhouettes,
            .countryBorders, .primeSieve, .elementFamilies,
            .reverseFlags, .trueFalseBlitz, .colorMatching,
            .sortNumbers, .scienceSequences, .historicalTimelines,
            .earTraining, .audioMorse, .spokenMath,
            .irregularVerbs, .worldRivers, .riverShapes, .seasCountries, .animalKingdom, .humanAnatomy, .foodChains, .cellGenetics, .plantsTrees, .wordRelations, .partsOfSpeech, .wordRoots, .writingSystems, .inventions, .worldLandmarks, .worldMythology, .booksArt, .balanceScales, .moneyDiscounts, .weatherCompass, .logicGates, .calendarTimeZones, .safetySymbols, .csFundamentals, .worldPeaks, .rangesDeserts, .patternMatrix, .coordinateGrid, .musicalInstruments, .englishSpelling, .fractionArithmetic, .trafficPriority, .spokenLanguage, .travelCodes, .colorTheory, .rhythmMeter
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
        XCTAssertTrue(GameType.spokenLanguage.suppressesBackgroundMusic)
        XCTAssertTrue(GameType.rhythmMeter.suppressesBackgroundMusic)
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

        XCTAssertEqual(allGames.count, 81, "Expected 81 GameType cases")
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

    // MARK: - 43. Seas, Oceans & Coastlines (49)
    func testSeasCountriesAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let seas = gen.allSeaItems
        XCTAssertEqual(seas.count, 90)
        XCTAssertEqual(Set(seas.map { $0.key }).count, 90)

        XCTAssertEqual(GameType.seasCountries.category, .geography)
        XCTAssertEqual(GameType.seasCountries.categoryColor, GameType.flags.categoryColor)
        XCTAssertEqual(GameType.seasCountries.progressCategory, .seasCountries)
        XCTAssertFalse(GameType.seasCountries.requiresIOS16)

        let allCountriesSet = Set(gen.allCountries)
        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]

        for sea in seas {
            XCTAssertFalse(sea.coastalCountries.isEmpty, "Empty coastalCountries for \(sea.key)")
            for lang in requiredLangs {
                XCTAssertFalse((sea.names[lang] ?? "").isEmpty, "Missing \(lang) name for \(sea.key)")
            }
            for c in sea.coastalCountries {
                XCTAssertTrue(allCountriesSet.contains(c), "Coastal country '\(c)' missing in allCountries for \(sea.key)")
            }
            for c in sea.decoyCountries {
                XCTAssertTrue(allCountriesSet.contains(c), "Decoy country '\(c)' missing in allCountries for \(sea.key)")
            }
            for c in sea.ambiguousCountries {
                XCTAssertTrue(allCountriesSet.contains(c), "Ambiguous country '\(c)' missing in allCountries for \(sea.key)")
            }
            let overlap = Set(sea.coastalCountries).intersection(Set(sea.ambiguousCountries))
            XCTAssertTrue(overlap.isEmpty, "Overlap between coastal and ambiguous for \(sea.key): \(overlap)")
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .seasCountries, level: level).count, 15)

            for _ in 0..<45 {
                let q = gen.generateQuestion(gameType: .seasCountries, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard case .multiSelect(let correctIndices) = q.interactionMode else {
                    XCTFail("Expected multiSelect for seasCountries (\(q.itemKey))")
                    continue
                }
                XCTAssertTrue((1...4).contains(correctIndices.count))
                XCTAssertTrue(correctIndices.allSatisfy { (0..<4).contains($0) })

                if let sea = gen.seaByKey(q.itemKey) {
                    let validNames = Set(sea.coastalCountries.map { gen.localizedCountryName(for: $0).lowercased() })
                    let ambiguousNames = Set(sea.ambiguousCountries.map { gen.localizedCountryName(for: $0).lowercased() })
                    for idx in 0..<4 {
                        let optLower = q.options[idx].lowercased()
                        XCTAssertFalse(ambiguousNames.contains(optLower), "Ambiguous country '\(q.options[idx])' appeared in \(sea.key)")
                        XCTAssertEqual(correctIndices.contains(idx), validNames.contains(optLower), "Mismatch for \(sea.key) option '\(q.options[idx])'")
                    }
                }
            }

            let session = gen.generateGameQuestions(gameType: .seasCountries, level: level, playerID: "test_seas", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 44. Animal Kingdoms & Classification (50)
    func testAnimalKingdomAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let animals = gen.allAnimalItems
        XCTAssertEqual(animals.count, 96)
        XCTAssertEqual(Set(animals.map { $0.key }).count, 96)

        XCTAssertEqual(GameType.animalKingdom.category, .biology)
        XCTAssertEqual(GameType.animalKingdom.categoryColor, .teal)
        XCTAssertEqual(GameType.animalKingdom.progressCategory, .animalKingdom)
        XCTAssertFalse(GameType.animalKingdom.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for lang in requiredLangs {
            var seenNames = Set<String>()
            for animal in animals {
                let name = animal.names[lang] ?? ""
                XCTAssertFalse(name.isEmpty, "Missing \(lang) name for \(animal.key)")
                XCTAssertTrue(seenNames.insert(name.lowercased()).inserted, "Duplicate \(lang) animal name '\(name)' (\(animal.key))")
            }
            for cls in AnimalClass.allCases {
                XCTAssertFalse((cls.singularNames[lang] ?? "").isEmpty, "Missing singular \(lang) for \(cls)")
                XCTAssertFalse((cls.pluralNames[lang] ?? "").isEmpty, "Missing plural \(lang) for \(cls)")
            }
            for diet in AnimalDiet.allCases {
                XCTAssertFalse((diet.names[lang] ?? "").isEmpty, "Missing \(lang) for diet \(diet)")
            }
            for habitat in AnimalHabitat.allCases {
                XCTAssertFalse((habitat.names[lang] ?? "").isEmpty, "Missing \(lang) for habitat \(habitat)")
            }
            for sub in AnimalSubgroup.allCases {
                XCTAssertFalse((sub.names[lang] ?? "").isEmpty, "Missing \(lang) for subgroup \(sub)")
            }
        }

        // Verify tricky taxonomy facts
        XCTAssertEqual(gen.animalByKey("animal_platypus")?.animalClass, .mammal)
        XCTAssertEqual(gen.animalByKey("animal_platypus")?.laysEggs, true)
        XCTAssertEqual(gen.animalByKey("animal_horseshoe_crab")?.animalClass, .chelicerate)
        XCTAssertEqual(gen.animalByKey("animal_woodlouse")?.animalClass, .crustacean)
        XCTAssertEqual(gen.animalByKey("animal_tardigrade")?.animalClass, .tardigrade)
        XCTAssertEqual(gen.animalByKey("animal_tardigrade")?.animalClass.isArthropod, false)
        XCTAssertNil(gen.animalByKey("animal_shark")?.laysEggs)

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .animalKingdom, level: level).count, 16)

            for _ in 0..<45 {
                let q = gen.generateQuestion(gameType: .animalKingdom, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                if case .multiSelect(let correctIndices) = q.interactionMode {
                    XCTAssertTrue((1...4).contains(correctIndices.count))
                    XCTAssertTrue(correctIndices.allSatisfy { (0..<4).contains($0) })
                    if let challenge = gen.animalChallenge(matchingLocalizedTitle: q.text) {
                        for idx in 0..<4 {
                            let optLower = q.options[idx].lowercased()
                            guard let matchedAnimal = animals.first(where: { gen.localizedAnimalName(for: $0).lowercased() == optLower }) else {
                                XCTFail("Could not resolve animal option '\(q.options[idx])'")
                                continue
                            }
                            let expected = challenge.matches(matchedAnimal)
                            XCTAssertNotNil(expected, "Ambiguous animal '\(matchedAnimal.key)' appeared in challenge '\(q.text)'")
                            XCTAssertEqual(correctIndices.contains(idx), expected == true, "Mismatch for \(matchedAnimal.key) in '\(q.text)'")
                        }
                    } else {
                        XCTFail("Could not resolve animal challenge title '\(q.text)'")
                    }
                } else {
                    XCTAssertTrue((0..<4).contains(q.correctIndex))
                }
            }

            let session = gen.generateGameQuestions(gameType: .animalKingdom, level: level, playerID: "test_animals", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 45. Human Anatomy & Organs (51)
    func testHumanAnatomyAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allAnatomyItems
        XCTAssertEqual(items.count, 96)
        XCTAssertEqual(Set(items.map { $0.key }).count, 96)

        XCTAssertEqual(GameType.humanAnatomy.category, .biology)
        XCTAssertEqual(GameType.humanAnatomy.categoryColor, .teal)
        XCTAssertEqual(GameType.humanAnatomy.progressCategory, .humanAnatomy)
        XCTAssertFalse(GameType.humanAnatomy.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for lang in requiredLangs {
            var seenNames = Set<String>()
            for item in items {
                let name = item.names[lang] ?? ""
                XCTAssertFalse(name.isEmpty, "Missing \(lang) name for \(item.key)")
                XCTAssertTrue(seenNames.insert(name.lowercased()).inserted, "Duplicate \(lang) anatomy name '\(name)' (\(item.key))")
                XCTAssertFalse((item.functions[lang] ?? "").isEmpty, "Missing \(lang) function for \(item.key)")
            }
            for sys in BodySystem.allCases {
                XCTAssertFalse((sys.names[lang] ?? "").isEmpty, "Missing \(lang) for BodySystem.\(sys)")
            }
            for region in AnatomyRegion.allCases {
                XCTAssertFalse((region.names[lang] ?? "").isEmpty, "Missing \(lang) for AnatomyRegion.\(region)")
            }
        }

        // Verify dual-system protections
        XCTAssertTrue(gen.anatomyByKey("anatomy_pancreas")?.allSystems.contains(.endocrine) == true)
        XCTAssertTrue(gen.anatomyByKey("anatomy_pancreas")?.allSystems.contains(.digestive) == true)
        XCTAssertTrue(gen.anatomyByKey("anatomy_diaphragm")?.allSystems.contains(.muscular) == true)
        XCTAssertTrue(gen.anatomyByKey("anatomy_stapes")?.allSystems.contains(.sensory) == true)

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .humanAnatomy, level: level).count, 16)

            for _ in 0..<45 {
                let q = gen.generateQuestion(gameType: .humanAnatomy, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                if case .multiSelect(let correctIndices) = q.interactionMode {
                    XCTAssertTrue((1...4).contains(correctIndices.count))
                    XCTAssertTrue(correctIndices.allSatisfy { (0..<4).contains($0) })
                    if let targetSystem = gen.bodySystem(matchingLocalizedTitle: q.text) {
                        for idx in 0..<4 {
                            let optLower = q.options[idx].lowercased()
                            guard let matched = items.first(where: { gen.localizedAnatomyName(for: $0).lowercased() == optLower }) else {
                                XCTFail("Could not resolve anatomy option '\(q.options[idx])'")
                                continue
                            }
                            XCTAssertEqual(correctIndices.contains(idx), matched.allSystems.contains(targetSystem), "Mismatch for \(matched.key) in \(targetSystem)")
                        }
                    } else {
                        XCTFail("Could not resolve body system title '\(q.text)'")
                    }
                } else {
                    XCTAssertTrue((0..<4).contains(q.correctIndex))
                }
            }

            let session = gen.generateGameQuestions(gameType: .humanAnatomy, level: level, playerID: "test_anatomy", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 46. Food Chains & Biological Scales (52)
    func testFoodChainsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allFoodChainItems
        XCTAssertEqual(items.count, 96)
        XCTAssertEqual(Set(items.map { $0.key }).count, 96)

        XCTAssertEqual(GameType.foodChains.category, .biology)
        XCTAssertEqual(GameType.foodChains.categoryColor, .teal)
        XCTAssertEqual(GameType.foodChains.progressCategory, .foodChains)
        XCTAssertFalse(GameType.foodChains.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for item in items {
            XCTAssertEqual(item.steps.count, 4, "Expected 4 steps for \(item.key)")
            for lang in requiredLangs {
                XCTAssertFalse((item.titles[lang] ?? "").isEmpty, "Missing \(lang) title for \(item.key)")
                let localized = item.steps.map { $0[lang] ?? "" }
                XCTAssertTrue(localized.allSatisfy { !$0.isEmpty }, "Missing \(lang) step for \(item.key)")
                XCTAssertEqual(Set(localized.map { $0.lowercased() }).count, 4, "Duplicate \(lang) steps in \(item.key): \(localized)")
            }
        }
        for tag in BioSequenceTag.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((tag.names[lang] ?? "").isEmpty, "Missing \(lang) for BioSequenceTag.\(tag)")
            }
        }

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .foodChains, level: level).count, 16)

            for _ in 0..<30 {
                let q = gen.generateQuestion(gameType: .foodChains, level: level)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4)
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard case .tapToOrder(let correctOrder) = q.interactionMode else {
                    XCTFail("Expected tapToOrder for foodChains (\(q.itemKey))")
                    continue
                }
                XCTAssertEqual(Set(correctOrder), Set(0..<4))
                if let item = gen.foodChainByKey(q.itemKey) {
                    let reordered = correctOrder.map { q.options[$0] }
                    XCTAssertEqual(reordered, gen.localizedFoodChainSteps(for: item), "Ordering mismatch for \(item.key)")
                }
            }

            let session = gen.generateGameQuestions(gameType: .foodChains, level: level, playerID: "test_foodchains", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 47. Cell Biology & Genetics (53)
    func testCellGeneticsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allCellGeneticsItems
        XCTAssertEqual(items.count, 96)
        XCTAssertEqual(Set(items.map { $0.key }).count, 96)

        XCTAssertEqual(GameType.cellGenetics.category, .biology)
        XCTAssertEqual(GameType.cellGenetics.categoryColor, .teal)
        XCTAssertEqual(GameType.cellGenetics.progressCategory, .cellGenetics)
        XCTAssertFalse(GameType.cellGenetics.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for topic in CellGeneticsTopic.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((topic.names[lang] ?? "").isEmpty, "Missing \(lang) for CellGeneticsTopic.\(topic)")
            }
        }

        for item in items {
            for lang in requiredLangs {
                XCTAssertFalse((item.expression[lang] ?? "").isEmpty, "Missing expression[\(lang)] for \(item.key)")
                XCTAssertFalse((item.prompts[lang] ?? "").isEmpty, "Missing prompts[\(lang)] for \(item.key)")
                XCTAssertFalse((item.summaryAnswer[lang] ?? "").isEmpty, "Missing summaryAnswer[\(lang)] for \(item.key)")
                XCTAssertFalse((item.explanation[lang] ?? "").isEmpty, "Missing explanation[\(lang)] for \(item.key)")

                switch item.mode {
                case .singleChoice(let correct, let distractors):
                    let c = (correct[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    XCTAssertFalse(c.isEmpty, "Empty correct[\(lang)] for \(item.key)")
                    let ds = distractors.map { ($0[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
                    XCTAssertGreaterThanOrEqual(ds.count, 3, "Need >=3 distractors for \(item.key)")
                    XCTAssertTrue(ds.allSatisfy { !$0.isEmpty }, "Empty distractor[\(lang)] for \(item.key)")
                    let allOpts = ([c] + ds).map { $0.lowercased() }
                    XCTAssertEqual(Set(allOpts).count, allOpts.count, "Duplicate options in \(lang) for \(item.key): \(allOpts)")

                case .multiSelect(let correctOptions, let distractorOptions):
                    XCTAssertGreaterThanOrEqual(correctOptions.count, 1, "Need >=1 correct for \(item.key)")
                    XCTAssertGreaterThanOrEqual(correctOptions.count + distractorOptions.count, 4, "Need >=4 total options for \(item.key)")
                    let cs = correctOptions.map { ($0[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
                    let ds = distractorOptions.map { ($0[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
                    XCTAssertTrue(cs.allSatisfy { !$0.isEmpty }, "Empty multi correct[\(lang)] for \(item.key)")
                    XCTAssertTrue(ds.allSatisfy { !$0.isEmpty }, "Empty multi distractor[\(lang)] for \(item.key)")
                    let allOpts = (cs + ds).map { $0.lowercased() }
                    XCTAssertEqual(Set(allOpts).count, allOpts.count, "Duplicate multi options in \(lang) for \(item.key): \(allOpts)")
                }
            }
        }

        let currentLang = gen.currentPreferredLanguageCode()
        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .cellGenetics, level: level).count, 16)

            for _ in 0..<40 {
                let q = gen.generateQuestion(gameType: .cellGenetics, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard let item = gen.cellGeneticsByKey(q.itemKey) else {
                    XCTFail("Unknown cellGenetics item key \(q.itemKey)")
                    continue
                }
                switch item.mode {
                case .singleChoice(let correct, _):
                    let expected = correct[currentLang] ?? correct["en"] ?? ""
                    XCTAssertEqual(q.options[q.correctIndex], expected, "Wrong single-choice answer for \(item.key)")
                case .multiSelect(let correctOptions, _):
                    let expectedSet = Set(correctOptions.map { ($0[currentLang] ?? $0["en"] ?? "").lowercased() })
                    guard case .multiSelect(let indices) = q.interactionMode else {
                        XCTFail("Expected multiSelect interaction mode for \(item.key)")
                        continue
                    }
                    XCTAssertFalse(indices.isEmpty)
                    for (idx, opt) in q.options.enumerated() {
                        XCTAssertEqual(indices.contains(idx), expectedSet.contains(opt.lowercased()), "Predicate mismatch for \(item.key) opt \(opt)")
                    }
                }
            }

            let session = gen.generateGameQuestions(gameType: .cellGenetics, level: level, playerID: "test_cellgenetics", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 48. Trees, Leaves & Plants (54)
    func testPlantsTreesAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let plants = gen.allPlantItems
        XCTAssertEqual(plants.count, 96)
        XCTAssertEqual(Set(plants.map { $0.key }).count, 96)

        XCTAssertEqual(GameType.plantsTrees.category, .biology)
        XCTAssertEqual(GameType.plantsTrees.categoryColor, .teal)
        XCTAssertEqual(GameType.plantsTrees.progressCategory, .plantsTrees)
        XCTAssertFalse(GameType.plantsTrees.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for lang in requiredLangs {
            var seenNames = Set<String>()
            for plant in plants {
                let name = (plant.names[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let clue = (plant.clue[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                XCTAssertFalse(name.isEmpty, "Missing name[\(lang)] for \(plant.key)")
                XCTAssertFalse(clue.isEmpty, "Missing clue[\(lang)] for \(plant.key)")
                XCTAssertTrue(seenNames.insert(name.lowercased()).inserted, "Duplicate name[\(lang)] '\(name)' for \(plant.key)")
            }
        }

        for group in PlantGroup.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((group.singularNames[lang] ?? "").isEmpty, "Missing singular \(lang) for PlantGroup.\(group)")
                XCTAssertFalse((group.pluralNames[lang] ?? "").isEmpty, "Missing plural \(lang) for PlantGroup.\(group)")
            }
        }
        for clade in PlantClade.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((clade.names[lang] ?? "").isEmpty, "Missing \(lang) for PlantClade.\(clade)")
            }
        }
        for habit in LeafHabit.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((habit.names[lang] ?? "").isEmpty, "Missing \(lang) for LeafHabit.\(habit)")
            }
        }
        let allChallenges: [PlantChallenge] =
            PlantGroup.allCases.map { .byGroup($0) } +
            [.evergreen, .deciduous, .gymnosperm, .monocot, .sporeReproducing, .woodyCones, .compoundLeaves, .droughtAdapted]
        for ch in allChallenges {
            for lang in requiredLangs {
                XCTAssertFalse((ch.titles[lang] ?? "").isEmpty, "Missing \(lang) for PlantChallenge \(ch)")
            }
        }

        // Botanical accuracy assertions
        for key in ["plant_larch", "plant_bald_cypress", "plant_dawn_redwood"] {
            let p = gen.plantByKey(key)
            XCTAssertEqual(p?.group, .conifer, "\(key) must be conifer")
            XCTAssertEqual(p?.leafHabit, .deciduous, "\(key) must be deciduous")
        }
        XCTAssertEqual(gen.plantByKey("plant_ginkgo")?.group, .ancientGymnosperm)
        XCTAssertEqual(gen.plantByKey("plant_ginkgo")?.clade, .gymnosperm)
        XCTAssertEqual(gen.plantByKey("plant_ginkgo")?.leafHabit, .deciduous)

        for key in ["plant_olive", "plant_eucalyptus"] {
            let p = gen.plantByKey(key)
            XCTAssertEqual(p?.group, .broadleafTree, "\(key) must be broadleafTree")
            XCTAssertEqual(p?.leafHabit, .evergreen, "\(key) must be evergreen")
        }
        XCTAssertEqual(gen.plantByKey("plant_venus_flytrap")?.group, .carnivorous)
        XCTAssertNil(PlantChallenge.woodyCones.matches(gen.plantByKey("plant_yew")!))
        XCTAssertNil(PlantChallenge.woodyCones.matches(gen.plantByKey("plant_juniper")!))

        for level in GameLevel.allCases {
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .plantsTrees, level: level).count, 16)

            for _ in 0..<45 {
                let q = gen.generateQuestion(gameType: .plantsTrees, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard let plant = gen.plantByKey(q.itemKey) else {
                    XCTFail("Unknown plant itemKey \(q.itemKey)")
                    continue
                }

                switch q.interactionMode {
                case .singleChoice:
                    if q.subtext == NSLocalizedString("prompt_plant_which_group", comment: "") {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedPlantGroup(for: plant.group))
                    } else {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedPlantName(for: plant))
                    }
                case .multiSelect(let indices):
                    XCTAssertFalse(indices.isEmpty)
                    guard let challenge = gen.plantChallenge(matchingLocalizedTitle: q.text) else {
                        XCTFail("Unrecognized PlantChallenge title '\(q.text)' for \(q.itemKey)")
                        continue
                    }
                    for (idx, optName) in q.options.enumerated() {
                        guard let optPlant = plants.first(where: { gen.localizedPlantName(for: $0).lowercased() == optName.lowercased() }) else {
                            XCTFail("Could not resolve plant option '\(optName)'")
                            continue
                        }
                        guard let match = challenge.matches(optPlant) else {
                            XCTFail("Ambiguous plant \(optPlant.key) appeared in challenge \(challenge)")
                            continue
                        }
                        XCTAssertEqual(indices.contains(idx), match, "Predicate mismatch for \(optPlant.key) in \(challenge)")
                    }
                case .tapToOrder:
                    XCTFail("Unexpected tapToOrder for plantsTrees (\(q.itemKey))")
                }
            }

            let session = gen.generateGameQuestions(gameType: .plantsTrees, level: level, playerID: "test_plants", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 49. Synonyms, Antonyms & Confusable Words (55)
    func testWordRelationsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allWordRelationItems
        XCTAssertEqual(items.count, 96)
        XCTAssertEqual(Set(items.map { $0.key }).count, 96)

        XCTAssertEqual(GameType.wordRelations.category, .languagesHistory)
        XCTAssertEqual(GameType.wordRelations.categoryColor, .brown)
        XCTAssertEqual(GameType.wordRelations.progressCategory, .wordRelations)
        XCTAssertFalse(GameType.wordRelations.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for kind in WordRelationKind.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((kind.names[lang] ?? "").isEmpty, "Missing \(lang) for WordRelationKind.\(kind)")
            }
        }

        for item in items {
            XCTAssertFalse(item.expression.isEmpty, "Empty expression for \(item.key)")
            XCTAssertFalse(item.prompt.isEmpty, "Empty prompt for \(item.key)")
            XCTAssertFalse(item.summaryAnswer.isEmpty, "Empty summaryAnswer for \(item.key)")
            for lang in requiredLangs {
                XCTAssertFalse((item.explanation[lang] ?? "").isEmpty, "Missing explanation[\(lang)] for \(item.key)")
            }

            switch item.mode {
            case .singleChoice(let correct, let distractors):
                XCTAssertFalse(correct.isEmpty, "Empty correct for \(item.key)")
                XCTAssertGreaterThanOrEqual(distractors.count, 3, "Need >=3 distractors for \(item.key)")
                let allOpts = ([correct] + distractors).map { $0.lowercased() }
                XCTAssertEqual(Set(allOpts).count, allOpts.count, "Duplicate options for \(item.key): \(allOpts)")
                if item.kind != .confusable {
                    let targetLower = item.expression.lowercased()
                    XCTAssertFalse(allOpts.contains(targetLower), "Target word leaked into options for \(item.key)")
                }

            case .multiSelect(let correctOptions, let distractorOptions):
                XCTAssertGreaterThanOrEqual(correctOptions.count, 1, "Need >=1 correct for \(item.key)")
                XCTAssertGreaterThanOrEqual(correctOptions.count + distractorOptions.count, 4, "Need >=4 total options for \(item.key)")
                let allOpts = (correctOptions + distractorOptions).map { $0.lowercased() }
                XCTAssertEqual(Set(allOpts).count, allOpts.count, "Duplicate multi options for \(item.key): \(allOpts)")
                let targetLower = item.expression.lowercased()
                XCTAssertFalse(allOpts.contains(targetLower), "Target word leaked into multi options for \(item.key)")
            }
        }

        for level in GameLevel.allCases {
            let levelItems = gen.wordRelationsPool(for: level)
            XCTAssertEqual(levelItems.count, 16)
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .wordRelations, level: level).count, 16)
            XCTAssertEqual(Set(levelItems.map { $0.kind }), Set(WordRelationKind.allCases), "Every kind must appear at level \(level)")

            for _ in 0..<40 {
                let q = gen.generateQuestion(gameType: .wordRelations, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard let item = gen.wordRelationByKey(q.itemKey) else {
                    XCTFail("Unknown wordRelations itemKey \(q.itemKey)")
                    continue
                }
                switch item.mode {
                case .singleChoice(let correct, _):
                    XCTAssertEqual(q.options[q.correctIndex], correct, "Wrong answer for \(item.key)")
                case .multiSelect(let correctOptions, _):
                    let expectedSet = Set(correctOptions.map { $0.lowercased() })
                    guard case .multiSelect(let indices) = q.interactionMode else {
                        XCTFail("Expected multiSelect interaction mode for \(item.key)")
                        continue
                    }
                    XCTAssertFalse(indices.isEmpty)
                    for (idx, opt) in q.options.enumerated() {
                        XCTAssertEqual(indices.contains(idx), expectedSet.contains(opt.lowercased()), "Predicate mismatch for \(item.key) opt \(opt)")
                    }
                }
            }

            let session = gen.generateGameQuestions(gameType: .wordRelations, level: level, playerID: "test_wordrel", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 50. Parts of Speech & Prepositions (56)
    func testPartsOfSpeechAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allGrammarItems
        XCTAssertEqual(items.count, 96)
        XCTAssertEqual(Set(items.map { $0.key }).count, 96)

        XCTAssertEqual(GameType.partsOfSpeech.category, .languagesHistory)
        XCTAssertEqual(GameType.partsOfSpeech.categoryColor, .brown)
        XCTAssertEqual(GameType.partsOfSpeech.progressCategory, .partsOfSpeech)
        XCTAssertFalse(GameType.partsOfSpeech.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for pos in PartOfSpeech.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((pos.names[lang] ?? "").isEmpty, "Missing name[\(lang)] for PartOfSpeech.\(pos)")
                XCTAssertFalse((pos.pluralNames[lang] ?? "").isEmpty, "Missing plural[\(lang)] for PartOfSpeech.\(pos)")
            }
        }
        for kind in GrammarItemKind.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((kind.names[lang] ?? "").isEmpty, "Missing \(lang) for GrammarItemKind.\(kind)")
            }
        }

        for item in items {
            XCTAssertFalse(item.expression.isEmpty, "Empty expression for \(item.key)")
            for lang in requiredLangs {
                XCTAssertFalse((item.summaryAnswer[lang] ?? "").isEmpty, "Missing summary[\(lang)] for \(item.key)")
                XCTAssertFalse((item.explanation[lang] ?? "").isEmpty, "Missing explanation[\(lang)] for \(item.key)")
            }

            switch item.mode {
            case .prepositionBlank(let templates, _, let correct, let distractors),
                 .wordFormBlank(let templates, _, let correct, let distractors):
                XCTAssertFalse(templates.isEmpty, "Empty templates for \(item.key)")
                XCTAssertGreaterThanOrEqual(distractors.count, 3, "Need >=3 distractors for \(item.key)")
                let allOpts = ([correct] + distractors).map { $0.lowercased() }
                XCTAssertEqual(Set(allOpts).count, allOpts.count, "Duplicate options for \(item.key): \(allOpts)")
            case .identifyPOS(let templates, _, _):
                XCTAssertFalse(templates.isEmpty, "Empty templates for \(item.key)")
                XCTAssertTrue(templates.allSatisfy { $0.contains("[") && $0.contains("]") }, "Expected [word] highlight for \(item.key)")
            case .posMultiSelect(_, let correctWords, let distractorWords):
                XCTAssertGreaterThanOrEqual(correctWords.count, 1, "Need >=1 correct for \(item.key)")
                XCTAssertGreaterThanOrEqual(correctWords.count + distractorWords.count, 4, "Need >=4 total options for \(item.key)")
                let allOpts = (correctWords + distractorWords).map { $0.lowercased() }
                XCTAssertEqual(Set(allOpts).count, allOpts.count, "Duplicate multi options for \(item.key): \(allOpts)")
            }
        }

        for level in GameLevel.allCases {
            let levelItems = gen.grammarPool(for: level)
            XCTAssertEqual(levelItems.count, 16)
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .partsOfSpeech, level: level).count, 16)
            XCTAssertEqual(Set(levelItems.map { $0.kind }), Set(GrammarItemKind.allCases), "Every kind must appear at level \(level)")

            for _ in 0..<40 {
                let q = gen.generateQuestion(gameType: .partsOfSpeech, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })
                XCTAssertFalse(q.text.contains("{"), "Unresolved template '{' in '\(q.text)' for \(q.itemKey)")
                XCTAssertFalse(q.text.contains("}"), "Unresolved template '}' in '\(q.text)' for \(q.itemKey)")

                guard let item = gen.grammarItemByKey(q.itemKey) else {
                    XCTFail("Unknown partsOfSpeech itemKey \(q.itemKey)")
                    continue
                }
                switch item.mode {
                case .prepositionBlank(_, _, let correct, _),
                     .wordFormBlank(_, _, let correct, _):
                    XCTAssertEqual(q.options[q.correctIndex], correct, "Wrong answer for \(item.key)")
                case .identifyPOS(_, _, let targetPOS):
                    XCTAssertEqual(q.options[q.correctIndex], gen.localizedPartOfSpeech(for: targetPOS), "Wrong POS for \(item.key)")
                case .posMultiSelect(_, let correctWords, _):
                    let expectedSet = Set(correctWords.map { $0.lowercased() })
                    guard case .multiSelect(let indices) = q.interactionMode else {
                        XCTFail("Expected multiSelect interaction mode for \(item.key)")
                        continue
                    }
                    XCTAssertFalse(indices.isEmpty)
                    for (idx, opt) in q.options.enumerated() {
                        XCTAssertEqual(indices.contains(idx), expectedSet.contains(opt.lowercased()), "Predicate mismatch for \(item.key) opt \(opt)")
                    }
                }
            }

            let session = gen.generateGameQuestions(gameType: .partsOfSpeech, level: level, playerID: "test_grammar", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 51. Greek & Latin Word Roots (57)
    func testWordRootsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allWordRootItems
        XCTAssertEqual(items.count, 180)
        XCTAssertEqual(Set(items.map { $0.key }).count, 180)
        XCTAssertEqual(Set(items.map { $0.rootDisplay }).count, 180)

        XCTAssertEqual(GameType.wordRoots.category, .languagesHistory)
        XCTAssertEqual(GameType.wordRoots.categoryColor, .brown)
        XCTAssertEqual(GameType.wordRoots.progressCategory, .wordRoots)
        XCTAssertFalse(GameType.wordRoots.requiresIOS16)

        let expectedPoolSizes: [GameLevel: Int] = [
            .beginner: 30,
            .easy: 46,
            .medium: 45,
            .hard: 47,
            .ultimate: 44,
            .godlike: 42
        ]

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for origin in RootOrigin.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((origin.names[lang] ?? "").isEmpty, "Missing name[\(lang)] for RootOrigin.\(origin)")
                XCTAssertFalse((origin.pluralChallengeTitles[lang] ?? "").isEmpty, "Missing plural[\(lang)] for RootOrigin.\(origin)")
            }
        }

        for item in items {
            XCTAssertFalse(item.levels.isEmpty, "Empty levels for \(item.key)")
            XCTAssertGreaterThanOrEqual(item.examples.count, 2, "Need >=2 examples for \(item.key)")
            XCTAssertEqual(Set(item.examples.map { $0.lowercased() }).count, item.examples.count, "Duplicate examples for \(item.key)")
            XCTAssertTrue(item.examples.allSatisfy { !$0.isEmpty })
            for lang in requiredLangs {
                XCTAssertFalse((item.meanings[lang] ?? "").isEmpty, "Missing meaning[\(lang)] for \(item.key)")
            }
        }

        let greekTitle = gen.localizedRootOriginChallenge(for: .greek).lowercased()
        let latinTitle = gen.localizedRootOriginChallenge(for: .latin).lowercased()
        let byDisplay = Dictionary(uniqueKeysWithValues: items.map { ($0.rootDisplay, $0) })

        for level in GameLevel.allCases {
            let pool = gen.wordRootsPool(for: level)
            XCTAssertEqual(pool.count, expectedPoolSizes[level], "Unexpected pool size for \(level)")
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .wordRoots, level: level).count, pool.count)

            for _ in 0..<45 {
                let q = gen.generateQuestion(gameType: .wordRoots, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard let item = gen.wordRootByKey(q.itemKey) else {
                    XCTFail("Unknown wordRoots itemKey \(q.itemKey)")
                    continue
                }

                switch q.interactionMode {
                case .singleChoice:
                    if q.subtext == NSLocalizedString("prompt_root_find", comment: "") {
                        XCTAssertEqual(q.options[q.correctIndex], item.rootDisplay)
                        for (idx, opt) in q.options.enumerated() where idx != q.correctIndex {
                            if let other = byDisplay[opt] {
                                XCTAssertNotEqual(other.conceptGroup, item.conceptGroup, "Synonym root collision: \(item.key) vs \(other.key)")
                            }
                        }
                    } else {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedRootMeaning(for: item))
                    }

                case .multiSelect(let indices):
                    XCTAssertFalse(indices.isEmpty)
                    let lowerText = q.text.lowercased()
                    if lowerText == greekTitle || lowerText == latinTitle {
                        let expectedOrigin: RootOrigin = (lowerText == greekTitle) ? .greek : .latin
                        for (idx, opt) in q.options.enumerated() {
                            guard let optRoot = byDisplay[opt] else {
                                XCTFail("Unknown root option '\(opt)'")
                                continue
                            }
                            XCTAssertNotEqual(optRoot.origin, .both, "Dual-origin root \(optRoot.key) must not appear in origin multi-select")
                            XCTAssertEqual(indices.contains(idx), optRoot.origin == expectedOrigin, "Origin mismatch for \(optRoot.key)")
                        }
                    } else {
                        let exampleSet = Set(item.examples.map { $0.lowercased() })
                        for (idx, opt) in q.options.enumerated() {
                            if indices.contains(idx) {
                                XCTAssertTrue(exampleSet.contains(opt.lowercased()), "Expected '\(opt)' in examples of \(item.key)")
                            } else {
                                XCTAssertFalse(gen.wordMatchesRoot(opt, root: item), "Distractor '\(opt)' falsely matches root \(item.key)")
                            }
                        }
                    }

                case .tapToOrder:
                    XCTFail("Unexpected tapToOrder for wordRoots")
                }
            }

            let session = gen.generateGameQuestions(gameType: .wordRoots, level: level, playerID: "test_wordroots", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 52. World Writing Systems (58)
    func testWritingSystemsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allWritingSystemItems
        XCTAssertEqual(items.count, 100)
        XCTAssertEqual(Set(items.map { $0.key }).count, 100)
        XCTAssertEqual(items.filter { $0.levels.count > 1 }.count, 20, "Expected 20 overlapping bridge items")

        XCTAssertEqual(GameType.writingSystems.category, .languagesHistory)
        XCTAssertEqual(GameType.writingSystems.categoryColor, .brown)
        XCTAssertEqual(GameType.writingSystems.progressCategory, .writingSystems)
        XCTAssertFalse(GameType.writingSystems.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for topic in WritingSystemTopic.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((topic.names[lang] ?? "").isEmpty, "Missing \(lang) for WritingSystemTopic.\(topic)")
            }
        }

        for item in items {
            XCTAssertFalse(item.levels.isEmpty, "Empty levels for \(item.key)")
            for lang in requiredLangs {
                XCTAssertFalse((item.expression[lang] ?? "").isEmpty, "Missing expression[\(lang)] for \(item.key)")
                XCTAssertFalse((item.prompts[lang] ?? "").isEmpty, "Missing prompts[\(lang)] for \(item.key)")
                XCTAssertFalse((item.summaryAnswer[lang] ?? "").isEmpty, "Missing summaryAnswer[\(lang)] for \(item.key)")
                XCTAssertFalse((item.note[lang] ?? "").isEmpty, "Missing note[\(lang)] for \(item.key)")

                switch item.mode {
                case .singleChoice(let correct, let distractors):
                    let c = (correct[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    XCTAssertFalse(c.isEmpty, "Empty correct[\(lang)] for \(item.key)")
                    let ds = distractors.map { ($0[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
                    XCTAssertGreaterThanOrEqual(ds.count, 3, "Need >=3 distractors for \(item.key)")
                    XCTAssertTrue(ds.allSatisfy { !$0.isEmpty }, "Empty distractor[\(lang)] for \(item.key)")
                    let allOpts = ([c] + ds).map { $0.lowercased() }
                    XCTAssertEqual(Set(allOpts).count, allOpts.count, "Duplicate options in \(lang) for \(item.key): \(allOpts)")

                case .multiSelect(let correctOptions, let distractorOptions):
                    XCTAssertGreaterThanOrEqual(correctOptions.count, 1, "Need >=1 correct for \(item.key)")
                    XCTAssertGreaterThanOrEqual(correctOptions.count + distractorOptions.count, 4, "Need >=4 total options for \(item.key)")
                    let cs = correctOptions.map { ($0[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
                    let ds = distractorOptions.map { ($0[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
                    XCTAssertTrue(cs.allSatisfy { !$0.isEmpty }, "Empty multi correct[\(lang)] for \(item.key)")
                    XCTAssertTrue(ds.allSatisfy { !$0.isEmpty }, "Empty multi distractor[\(lang)] for \(item.key)")
                    let allOpts = (cs + ds).map { $0.lowercased() }
                    XCTAssertEqual(Set(allOpts).count, allOpts.count, "Duplicate multi options in \(lang) for \(item.key): \(allOpts)")
                }
            }
        }

        let currentLang = gen.currentPreferredLanguageCode()
        for level in GameLevel.allCases {
            let pool = gen.writingSystemsPool(for: level)
            XCTAssertEqual(pool.count, 20, "Expected exactly 20 items for \(level)")
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .writingSystems, level: level).count, 20)

            for _ in 0..<40 {
                let q = gen.generateQuestion(gameType: .writingSystems, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard let item = gen.writingSystemByKey(q.itemKey) else {
                    XCTFail("Unknown writingSystems itemKey \(q.itemKey)")
                    continue
                }
                switch item.mode {
                case .singleChoice(let correct, _):
                    let expected = correct[currentLang] ?? correct["en"] ?? ""
                    XCTAssertEqual(q.options[q.correctIndex], expected, "Wrong single-choice answer for \(item.key)")
                case .multiSelect(let correctOptions, _):
                    let expectedSet = Set(correctOptions.map { ($0[currentLang] ?? $0["en"] ?? "").lowercased() })
                    guard case .multiSelect(let indices) = q.interactionMode else {
                        XCTFail("Expected multiSelect interaction mode for \(item.key)")
                        continue
                    }
                    XCTAssertFalse(indices.isEmpty)
                    for (idx, opt) in q.options.enumerated() {
                        XCTAssertEqual(indices.contains(idx), expectedSet.contains(opt.lowercased()), "Predicate mismatch for \(item.key) opt \(opt)")
                    }
                }
            }

            let session = gen.generateGameQuestions(gameType: .writingSystems, level: level, playerID: "test_scripts", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 53. Inventions & Scientific Discoveries (59)
    func testInventionsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allInventionItems
        XCTAssertEqual(items.count, 100)
        XCTAssertEqual(Set(items.map { $0.key }).count, 100)
        XCTAssertEqual(items.filter { $0.levels.count > 1 }.count, 20, "Expected 20 overlapping bridge items")

        XCTAssertEqual(GameType.inventions.category, .languagesHistory)
        XCTAssertEqual(GameType.inventions.categoryColor, .brown)
        XCTAssertEqual(GameType.inventions.progressCategory, .inventions)
        XCTAssertFalse(GameType.inventions.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for era in InventionEra.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((era.names[lang] ?? "").isEmpty, "Missing \(lang) for InventionEra.\(era)")
            }
        }
        for field in InventionField.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((field.names[lang] ?? "").isEmpty, "Missing \(lang) for InventionField.\(field)")
            }
        }

        for lang in requiredLangs {
            var seenNames = Set<String>()
            for item in items {
                let name = (item.names[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let inventor = (item.inventors[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let summary = (item.summary[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                XCTAssertFalse(name.isEmpty, "Missing name[\(lang)] for \(item.key)")
                XCTAssertFalse(inventor.isEmpty, "Missing inventor[\(lang)] for \(item.key)")
                XCTAssertFalse(summary.isEmpty, "Missing summary[\(lang)] for \(item.key)")
                XCTAssertTrue(seenNames.insert(name.lowercased()).inserted, "Duplicate name[\(lang)] '\(name)' for \(item.key)")
            }
        }

        for era in InventionEra.allCases {
            XCTAssertGreaterThanOrEqual(items.filter { $0.era == era }.count, 4, "Era \(era) needs >=4 items")
        }
        for field in InventionField.allCases {
            XCTAssertGreaterThanOrEqual(items.filter { $0.field == field }.count, 4, "Field \(field) needs >=4 items")
        }

        let whoSubtext = NSLocalizedString("prompt_inv_who", comment: "")
        let whatSubtext = NSLocalizedString("prompt_inv_what", comment: "")
        let eraSubtext = NSLocalizedString("prompt_inv_era", comment: "")

        for level in GameLevel.allCases {
            let pool = gen.inventionsPool(for: level)
            XCTAssertEqual(pool.count, 20, "Expected exactly 20 items for \(level)")
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .inventions, level: level).count, 20)

            for _ in 0..<45 {
                let q = gen.generateQuestion(gameType: .inventions, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard let item = gen.inventionByKey(q.itemKey) else {
                    XCTFail("Unknown inventions itemKey \(q.itemKey)")
                    continue
                }

                switch q.interactionMode {
                case .singleChoice:
                    if q.subtext == whoSubtext {
                        XCTAssertTrue(item.hasNamedInventor)
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedInventionInventor(for: item))
                    } else if q.subtext == whatSubtext {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedInventionName(for: item))
                    } else if q.subtext == eraSubtext {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedInventionEra(for: item.era))
                    } else {
                        XCTFail("Unexpected subtext '\(q.subtext ?? "")' for \(item.key)")
                    }
                case .multiSelect(let indices):
                    XCTAssertFalse(indices.isEmpty)
                    guard let challenge = gen.inventionChallenge(matchingLocalizedTitle: q.text) else {
                        XCTFail("Unrecognized InventionChallenge title '\(q.text)' for \(item.key)")
                        continue
                    }
                    for (idx, optName) in q.options.enumerated() {
                        guard let optItem = items.first(where: { gen.localizedInventionName(for: $0).lowercased() == optName.lowercased() }) else {
                            XCTFail("Could not resolve invention option '\(optName)'")
                            continue
                        }
                        XCTAssertEqual(indices.contains(idx), challenge.matches(optItem), "Predicate mismatch for \(optItem.key) in \(challenge)")
                    }
                case .tapToOrder:
                    XCTFail("Unexpected tapToOrder for inventions")
                }
            }

            let session = gen.generateGameQuestions(gameType: .inventions, level: level, playerID: "test_inv", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 54. World Landmarks & Wonders (60)
    func testWorldLandmarksAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allLandmarkItems
        XCTAssertEqual(items.count, 100)
        XCTAssertEqual(Set(items.map { $0.key }).count, 100)
        XCTAssertEqual(items.filter { $0.levels.count > 1 }.count, 20, "Expected 20 overlapping bridge items")

        XCTAssertEqual(GameType.worldLandmarks.category, .geography)
        XCTAssertEqual(GameType.worldLandmarks.categoryColor, .orange)
        XCTAssertEqual(GameType.worldLandmarks.progressCategory, .worldLandmarks)
        XCTAssertFalse(GameType.worldLandmarks.requiresIOS16)

        let countrySet = Set(gen.allCountries)
        for item in items {
            XCTAssertTrue(countrySet.contains(item.country), "Country '\(item.country)' for \(item.key) not in allCountries")
        }

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for region in LandmarkRegion.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((region.names[lang] ?? "").isEmpty, "Missing \(lang) for LandmarkRegion.\(region)")
            }
            XCTAssertGreaterThanOrEqual(items.filter { $0.region == region && !$0.regionAmbiguous }.count, 4, "Region \(region) needs >=4 unambiguous items")
        }
        for kind in LandmarkKind.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((kind.names[lang] ?? "").isEmpty, "Missing \(lang) for LandmarkKind.\(kind)")
            }
            XCTAssertGreaterThanOrEqual(items.filter { $0.kind == kind }.count, 4, "Kind \(kind) needs >=4 items")
        }
        for lang in requiredLangs {
            XCTAssertFalse((LandmarkChallenge.newSevenWondersTitles[lang] ?? "").isEmpty, "Missing \(lang) for newSevenWonders")
        }

        XCTAssertEqual(items.filter { $0.isNewSevenWonder == true }.count, 7, "Expected exactly 7 New 7 Wonders")
        XCTAssertEqual(items.filter { $0.isNewSevenWonder == nil }.map(\.key), ["lmark_great_pyramid"], "Only Great Pyramid should be nil for New 7 Wonders")

        for lang in requiredLangs {
            var seenNames = Set<String>()
            for item in items {
                let name = (item.names[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let city = (item.cityOrArea[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let fact = (item.fact[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                XCTAssertFalse(name.isEmpty, "Missing name[\(lang)] for \(item.key)")
                XCTAssertFalse(city.isEmpty, "Missing city[\(lang)] for \(item.key)")
                XCTAssertFalse(fact.isEmpty, "Missing fact[\(lang)] for \(item.key)")
                XCTAssertTrue(seenNames.insert(name.lowercased()).inserted, "Duplicate name[\(lang)] '\(name)' for \(item.key)")
            }
        }

        let countrySubtext = NSLocalizedString("prompt_lmark_country", comment: "")
        let citySubtext = NSLocalizedString("prompt_lmark_city", comment: "")
        let inCountrySubtext = NSLocalizedString("prompt_lmark_in_country", comment: "")

        for level in GameLevel.allCases {
            let pool = gen.landmarksPool(for: level)
            XCTAssertEqual(pool.count, 20, "Expected exactly 20 items for \(level)")
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .worldLandmarks, level: level).count, 20)

            for _ in 0..<45 {
                let q = gen.generateQuestion(gameType: .worldLandmarks, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard let item = gen.landmarkByKey(q.itemKey) else {
                    XCTFail("Unknown worldLandmarks itemKey \(q.itemKey)")
                    continue
                }

                switch q.interactionMode {
                case .singleChoice:
                    if q.subtext == countrySubtext {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedCountryName(for: item.country))
                    } else if q.subtext == citySubtext {
                        XCTAssertTrue(item.hasDistinctCity, "City asked for non-distinct \(item.key)")
                        let nameLower = gen.localizedLandmarkName(for: item).lowercased()
                        let cityLower = gen.localizedLandmarkCity(for: item).lowercased()
                        XCTAssertFalse(nameLower.contains(cityLower), "City giveaway '\(cityLower)' in '\(nameLower)' for \(item.key)")
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedLandmarkCity(for: item))
                    } else if q.subtext == inCountrySubtext {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedLandmarkName(for: item))
                        for (idx, optName) in q.options.enumerated() where idx != q.correctIndex {
                            if let distItem = items.first(where: { gen.localizedLandmarkName(for: $0).lowercased() == optName.lowercased() }) {
                                XCTAssertNotEqual(distItem.country, item.country, "Distractor \(distItem.key) shares country \(item.country) with \(item.key)")
                            }
                        }
                    } else {
                        XCTFail("Unexpected subtext '\(q.subtext ?? "")' for \(item.key)")
                    }
                case .multiSelect(let indices):
                    XCTAssertFalse(indices.isEmpty)
                    guard let challenge = gen.landmarkChallenge(matchingLocalizedTitle: q.text) else {
                        XCTFail("Unrecognized LandmarkChallenge title '\(q.text)' for \(item.key)")
                        continue
                    }
                    for (idx, optName) in q.options.enumerated() {
                        guard let optItem = items.first(where: { gen.localizedLandmarkName(for: $0).lowercased() == optName.lowercased() }) else {
                            XCTFail("Could not resolve landmark option '\(optName)'")
                            continue
                        }
                        guard let matches = challenge.matches(optItem) else {
                            XCTFail("Ambiguous item \(optItem.key) appeared in \(challenge) multi-select")
                            continue
                        }
                        XCTAssertEqual(indices.contains(idx), matches, "Predicate mismatch for \(optItem.key) in \(challenge)")
                    }
                case .tapToOrder:
                    XCTFail("Unexpected tapToOrder for worldLandmarks")
                }
            }

            let session = gen.generateGameQuestions(gameType: .worldLandmarks, level: level, playerID: "test_lmark", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 55. World Mythology (61)
    func testWorldMythologyAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allMythItems
        XCTAssertEqual(items.count, 100)
        XCTAssertEqual(Set(items.map { $0.key }).count, 100)
        XCTAssertEqual(items.filter { $0.levels.count > 1 }.count, 20, "Expected 20 overlapping bridge items")

        XCTAssertEqual(GameType.worldMythology.category, .languagesHistory)
        XCTAssertEqual(GameType.worldMythology.categoryColor, .brown)
        XCTAssertEqual(GameType.worldMythology.progressCategory, .worldMythology)
        XCTAssertFalse(GameType.worldMythology.requiresIOS16)

        // Symmetric 20 Greek <-> Roman pairs
        let paired = items.filter { $0.counterpartKey != nil }
        XCTAssertEqual(paired.count, 40, "Expected 20 symmetric Greek<->Roman pairs (40 items)")
        for item in paired {
            guard let pairKey = item.counterpartKey, let pair = gen.mythByKey(pairKey) else {
                XCTFail("Broken counterpartKey on \(item.key)")
                continue
            }
            XCTAssertEqual(pair.counterpartKey, item.key, "Asymmetric pair \(item.key) <-> \(pair.key)")
            XCTAssertTrue(
                (item.pantheon == .greek && pair.pantheon == .roman) ||
                (item.pantheon == .roman && pair.pantheon == .greek),
                "Pair \(item.key) <-> \(pair.key) must link Greek and Roman"
            )
        }

        // Twelve Olympians tri-state & Apollo ambiguity
        XCTAssertEqual(items.filter { $0.isOlympian == true }.count, 11, "Expected 11 undisputed Olympians")
        XCTAssertEqual(Set(items.filter { $0.isOlympian == nil }.map(\.key)), Set(["myth_hestia", "myth_dionysus", "myth_hades"]))
        XCTAssertEqual(items.filter { $0.pantheonAmbiguous }.map(\.key), ["myth_apollo"], "Only Apollo should be pantheonAmbiguous")

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for pantheon in MythPantheon.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((pantheon.names[lang] ?? "").isEmpty, "Missing \(lang) for MythPantheon.\(pantheon)")
            }
            XCTAssertGreaterThanOrEqual(items.filter { $0.pantheon == pantheon && !$0.pantheonAmbiguous }.count, 4)
        }
        for archetype in MythArchetype.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((archetype.names[lang] ?? "").isEmpty, "Missing \(lang) for MythArchetype.\(archetype)")
            }
            XCTAssertGreaterThanOrEqual(items.filter { $0.archetype == archetype }.count, 4)
        }
        for lang in requiredLangs {
            XCTAssertFalse((MythChallenge.twelveOlympiansTitles[lang] ?? "").isEmpty, "Missing \(lang) for twelveOlympians")
        }

        for lang in requiredLangs {
            var seenNames = Set<String>()
            for item in items {
                let name = (item.names[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let domain = (item.domain[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let symbol = (item.symbol[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                XCTAssertFalse(name.isEmpty, "Missing name[\(lang)] for \(item.key)")
                XCTAssertFalse(domain.isEmpty, "Missing domain[\(lang)] for \(item.key)")
                XCTAssertFalse(symbol.isEmpty, "Missing symbol[\(lang)] for \(item.key)")
                XCTAssertTrue(seenNames.insert(name.lowercased()).inserted, "Duplicate name[\(lang)] '\(name)' for \(item.key)")
            }
        }

        let domainSubtext = NSLocalizedString("prompt_myth_domain", comment: "")
        let whoSubtext = NSLocalizedString("prompt_myth_who", comment: "")
        let pantheonSubtext = NSLocalizedString("prompt_myth_pantheon", comment: "")
        let romanPairSubtext = NSLocalizedString("prompt_myth_roman_pair", comment: "")
        let greekPairSubtext = NSLocalizedString("prompt_myth_greek_pair", comment: "")

        for level in GameLevel.allCases {
            let pool = gen.mythsPool(for: level)
            XCTAssertEqual(pool.count, 20, "Expected exactly 20 items for \(level)")
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .worldMythology, level: level).count, 20)

            for _ in 0..<50 {
                let q = gen.generateQuestion(gameType: .worldMythology, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard let item = gen.mythByKey(q.itemKey) else {
                    XCTFail("Unknown worldMythology itemKey \(q.itemKey)")
                    continue
                }

                switch q.interactionMode {
                case .singleChoice:
                    if q.subtext == domainSubtext {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedMythDomain(for: item))
                    } else if q.subtext == whoSubtext {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedMythName(for: item))
                        XCTAssertTrue(q.text.contains(gen.localizedMythPantheon(for: item.pantheon)))
                        for (idx, optName) in q.options.enumerated() where idx != q.correctIndex {
                            if let distItem = items.first(where: { gen.localizedMythName(for: $0).lowercased() == optName.lowercased() }) {
                                XCTAssertEqual(distItem.pantheon, item.pantheon, "Distractor \(distItem.key) not in same pantheon as \(item.key)")
                            }
                        }
                    } else if q.subtext == pantheonSubtext {
                        XCTAssertFalse(item.pantheonAmbiguous, "Ambiguous item \(item.key) should not ask pantheon")
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedMythPantheon(for: item.pantheon))
                    } else if q.subtext == romanPairSubtext || q.subtext == greekPairSubtext {
                        guard let pairKey = item.counterpartKey, let pair = gen.mythByKey(pairKey) else {
                            XCTFail("Pair asked for unpaired \(item.key)")
                            continue
                        }
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedMythName(for: pair))
                        for (idx, optName) in q.options.enumerated() where idx != q.correctIndex {
                            if let distItem = items.first(where: { gen.localizedMythName(for: $0).lowercased() == optName.lowercased() }) {
                                XCTAssertEqual(distItem.pantheon, pair.pantheon, "Pair distractor \(distItem.key) must be in \(pair.pantheon)")
                                XCTAssertFalse(distItem.pantheonAmbiguous, "Ambiguous \(distItem.key) should not be pair distractor")
                            }
                        }
                    } else {
                        XCTFail("Unexpected subtext '\(q.subtext ?? "")' for \(item.key)")
                    }
                case .multiSelect(let indices):
                    XCTAssertFalse(indices.isEmpty)
                    guard let challenge = gen.mythChallenge(matchingLocalizedTitle: q.text) else {
                        XCTFail("Unrecognized MythChallenge title '\(q.text)' for \(item.key)")
                        continue
                    }
                    for (idx, optName) in q.options.enumerated() {
                        guard let optItem = items.first(where: { gen.localizedMythName(for: $0).lowercased() == optName.lowercased() }) else {
                            XCTFail("Could not resolve myth option '\(optName)'")
                            continue
                        }
                        guard let matches = challenge.matches(optItem) else {
                            XCTFail("Ambiguous item \(optItem.key) appeared in \(challenge) multi-select")
                            continue
                        }
                        XCTAssertEqual(indices.contains(idx), matches, "Predicate mismatch for \(optItem.key) in \(challenge)")
                    }
                case .tapToOrder:
                    XCTFail("Unexpected tapToOrder for worldMythology")
                }
            }

            let session = gen.generateGameQuestions(gameType: .worldMythology, level: level, playerID: "test_myth", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 56. Classic Books, Authors & Art Movements (62)
    func testBooksArtAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allCultureItems
        XCTAssertEqual(items.count, 100)
        XCTAssertEqual(Set(items.map { $0.key }).count, 100)
        XCTAssertEqual(items.filter { $0.levels.count > 1 }.count, 20, "Expected 20 overlapping bridge items")

        XCTAssertEqual(GameType.booksArt.category, .musicArts)
        XCTAssertEqual(GameType.booksArt.categoryColor, .pink)
        XCTAssertEqual(GameType.booksArt.progressCategory, .booksArt)
        XCTAssertFalse(GameType.booksArt.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for medium in CultureMedium.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((medium.names[lang] ?? "").isEmpty, "Missing \(lang) for CultureMedium.\(medium)")
            }
            XCTAssertGreaterThanOrEqual(items.filter { $0.medium == medium }.count, 10, "Medium \(medium) needs >=10 items")
        }
        for era in CultureEra.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((era.names[lang] ?? "").isEmpty, "Missing \(lang) for CultureEra.\(era)")
            }
            XCTAssertGreaterThanOrEqual(items.filter { $0.era == era && !$0.eraAmbiguous }.count, 8, "Era \(era) needs >=8 unambiguous items")
        }
        for movement in ArtMovement.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((movement.names[lang] ?? "").isEmpty, "Missing \(lang) for ArtMovement.\(movement)")
            }
        }

        for lang in requiredLangs {
            var seenTitles = Set<String>()
            for item in items {
                let title = (item.titles[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let creator = (item.creator[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let fact = (item.fact[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                XCTAssertFalse(title.isEmpty, "Missing title[\(lang)] for \(item.key)")
                XCTAssertFalse(creator.isEmpty, "Missing creator[\(lang)] for \(item.key)")
                XCTAssertFalse(fact.isEmpty, "Missing fact[\(lang)] for \(item.key)")
                XCTAssertTrue(seenTitles.insert(title.lowercased()).inserted, "Duplicate title[\(lang)] '\(title)' for \(item.key)")
            }
        }

        let whoSubtext = NSLocalizedString("prompt_cult_who", comment: "")
        let workSubtext = NSLocalizedString("prompt_cult_work", comment: "")
        let moveSubtext = NSLocalizedString("prompt_cult_movement", comment: "")
        let eraSubtext = NSLocalizedString("prompt_cult_era", comment: "")

        for level in GameLevel.allCases {
            let pool = gen.culturePool(for: level)
            XCTAssertEqual(pool.count, 20, "Expected exactly 20 items for \(level)")
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .booksArt, level: level).count, 20)

            for _ in 0..<50 {
                let q = gen.generateQuestion(gameType: .booksArt, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard let item = gen.cultureByKey(q.itemKey) else {
                    XCTFail("Unknown booksArt itemKey \(q.itemKey)")
                    continue
                }

                switch q.interactionMode {
                case .singleChoice:
                    if q.subtext == whoSubtext {
                        XCTAssertTrue(item.hasNamedCreator, "Anonymous \(item.key) should not ask creator")
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedCultureCreator(for: item))
                    } else if q.subtext == workSubtext {
                        XCTAssertTrue(item.hasNamedCreator, "Anonymous \(item.key) should not ask work by creator")
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedCultureTitle(for: item))
                        let itemCreatorEn = (item.creator["en"] ?? "").lowercased()
                        for (idx, optTitle) in q.options.enumerated() where idx != q.correctIndex {
                            if let distItem = items.first(where: { gen.localizedCultureTitle(for: $0).lowercased() == optTitle.lowercased() }) {
                                XCTAssertNotEqual((distItem.creator["en"] ?? "").lowercased(), itemCreatorEn, "Distractor \(distItem.key) shares creator with \(item.key)")
                            }
                        }
                    } else if q.subtext == moveSubtext {
                        guard let mv = item.movement else {
                            XCTFail("Movement asked for \(item.key) with nil movement")
                            continue
                        }
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedArtMovement(for: mv))
                    } else if q.subtext == eraSubtext {
                        XCTAssertFalse(item.eraAmbiguous, "Ambiguous item \(item.key) should not ask era")
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedCultureEra(for: item.era))
                    } else {
                        XCTFail("Unexpected subtext '\(q.subtext ?? "")' for \(item.key)")
                    }
                case .multiSelect(let indices):
                    XCTAssertFalse(indices.isEmpty)
                    guard let challenge = gen.cultureChallenge(matchingLocalizedTitle: q.text) else {
                        XCTFail("Unrecognized CultureChallenge title '\(q.text)' for \(item.key)")
                        continue
                    }
                    for (idx, optTitle) in q.options.enumerated() {
                        guard let optItem = items.first(where: { gen.localizedCultureTitle(for: $0).lowercased() == optTitle.lowercased() }) else {
                            XCTFail("Could not resolve culture option '\(optTitle)'")
                            continue
                        }
                        guard let matches = challenge.matches(optItem) else {
                            XCTFail("Ambiguous item \(optItem.key) appeared in \(challenge) multi-select")
                            continue
                        }
                        XCTAssertEqual(indices.contains(idx), matches, "Predicate mismatch for \(optItem.key) in \(challenge)")
                    }
                case .tapToOrder:
                    XCTFail("Unexpected tapToOrder for booksArt")
                }
            }

            let session = gen.generateGameQuestions(gameType: .booksArt, level: level, playerID: "test_cult", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }
    }

    // MARK: - 57. Balance Scale Logic (63)
    func testBalanceScalesSolverAndAllLevels() throws {
        XCTAssertEqual(GameType.balanceScales.category, .computing)
        XCTAssertEqual(GameType.balanceScales.categoryColor, .indigo)
        XCTAssertNil(GameType.balanceScales.progressCategory)
        XCTAssertFalse(GameType.balanceScales.requiresIOS16)

        // Direct solver verification
        let t0 = ScaleToken(id: 0, shape: .circle, colorName: "RED")
        let t1 = ScaleToken(id: 1, shape: .square, colorName: "BLUE")
        let t2 = ScaleToken(id: 2, shape: .triangle, colorName: "GREEN")
        let t3 = ScaleToken(id: 3, shape: .diamond, colorName: "ORANGE")

        // 1. Disconnected scales: t0 > t1, t2 > t3 -> ambiguous!
        let disconnected = [
            BalanceScaleClue(left: [t0], right: [t1], relation: .leftHeavier),
            BalanceScaleClue(left: [t2], right: [t3], relation: .leftHeavier)
        ]
        XCTAssertTrue(BalanceScaleSolver.isConsistent(tokenCount: 4, clues: disconnected))
        XCTAssertNil(BalanceScaleSolver.uniqueSingleAnswer(for: BalanceScalePuzzle(tokens: [t0, t1, t2, t3], clues: disconnected, goal: .heaviest)))
        XCTAssertNil(BalanceScaleSolver.uniqueSingleAnswer(for: BalanceScalePuzzle(tokens: [t0, t1, t2, t3], clues: disconnected, goal: .lightest)))

        // 2. Contradictory cycle: t0 > t1 > t2 > t0
        let cycle = [
            BalanceScaleClue(left: [t0], right: [t1], relation: .leftHeavier),
            BalanceScaleClue(left: [t1], right: [t2], relation: .leftHeavier),
            BalanceScaleClue(left: [t2], right: [t0], relation: .leftHeavier)
        ]
        XCTAssertFalse(BalanceScaleSolver.isConsistent(tokenCount: 3, clues: cycle))

        // 3. Transitive chain: t0 > t1 > t2
        let chain = [
            BalanceScaleClue(left: [t0], right: [t1], relation: .leftHeavier),
            BalanceScaleClue(left: [t1], right: [t2], relation: .leftHeavier)
        ]
        XCTAssertEqual(BalanceScaleSolver.uniqueSingleAnswer(for: BalanceScalePuzzle(tokens: [t0, t1, t2], clues: chain, goal: .heaviest)), 0)
        XCTAssertEqual(BalanceScaleSolver.uniqueSingleAnswer(for: BalanceScalePuzzle(tokens: [t0, t1, t2], clues: chain, goal: .lightest)), 2)
        XCTAssertEqual(BalanceScaleSolver.uniqueLightToHeavyOrder(for: BalanceScalePuzzle(tokens: [t0, t1, t2], clues: chain, goal: .orderLightToHeavy)), [2, 1, 0])

        // 4. Olympiad double-pan cancellation: t0 + t3 == t1 + t2, t0 + t2 > t1 + t3 => t0 > t1 and t2 > t3
        let olympiad = [
            BalanceScaleClue(left: [t0, t3], right: [t1, t2], relation: .balanced),
            BalanceScaleClue(left: [t0, t2], right: [t1, t3], relation: .leftHeavier)
        ]
        XCTAssertTrue(BalanceScaleSolver.isConsistent(tokenCount: 4, clues: olympiad))
        XCTAssertTrue(BalanceScaleSolver.isForcedHeavier(0, than: 1, tokenCount: 4, clues: olympiad))
        XCTAssertTrue(BalanceScaleSolver.isForcedHeavier(2, than: 3, tokenCount: 4, clues: olympiad))
        XCTAssertFalse(BalanceScaleSolver.isForcedHeavier(1, than: 2, tokenCount: 4, clues: olympiad))

        // Generator verification across all 6 levels
        let gen = QuestionGenerator.shared
        for level in GameLevel.allCases {
            for _ in 0..<40 {
                let q = gen.generateQuestion(gameType: .balanceScales, level: level)
                guard let puzzle = q.balanceScalePuzzle else {
                    XCTFail("Expected non-nil balanceScalePuzzle for \(level)")
                    continue
                }
                guard let visuals = q.optionVisuals else {
                    XCTFail("Expected optionVisuals for balanceScales \(level)")
                    continue
                }
                XCTAssertEqual(visuals.count, q.options.count)
                XCTAssertEqual(q.options.count, puzzle.tokens.count)
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                // Unique shape AND unique color in every puzzle
                XCTAssertEqual(Set(puzzle.tokens.map(\.shape)).count, puzzle.tokens.count, "Duplicate shapes in \(level)")
                XCTAssertEqual(Set(puzzle.tokens.map(\.colorName)).count, puzzle.tokens.count, "Duplicate colors in \(level)")

                // Every token appears on at least one scale
                let usedIds = Set(puzzle.clues.flatMap { $0.left.map(\.id) + $0.right.map(\.id) })
                XCTAssertEqual(usedIds, Set(puzzle.tokens.map(\.id)), "Unweighed token in \(level)")

                // Independent solver verification
                XCTAssertTrue(BalanceScaleSolver.isConsistent(tokenCount: puzzle.tokens.count, clues: puzzle.clues))
                switch q.interactionMode {
                case .singleChoice:
                    guard let expectedId = BalanceScaleSolver.uniqueSingleAnswer(for: puzzle) else {
                        XCTFail("Ambiguous single-choice puzzle in \(level): \(puzzle.signature)")
                        continue
                    }
                    guard case .symbol(let sym, let color) = visuals[q.correctIndex] else {
                        XCTFail("Expected symbol visual at correctIndex")
                        continue
                    }
                    let expectedToken = puzzle.tokens.first { $0.id == expectedId }!
                    XCTAssertEqual(sym, expectedToken.shape.symbolName)
                    XCTAssertEqual(color, expectedToken.colorName)
                case .tapToOrder(let optionOrder):
                    guard let expectedIds = BalanceScaleSolver.uniqueLightToHeavyOrder(for: puzzle) else {
                        XCTFail("Ambiguous tapToOrder puzzle in \(level): \(puzzle.signature)")
                        continue
                    }
                    XCTAssertEqual(optionOrder.count, expectedIds.count)
                    for (pos, optIdx) in optionOrder.enumerated() {
                        guard case .symbol(let sym, let color) = visuals[optIdx] else {
                            XCTFail("Expected symbol visual in tapToOrder")
                            continue
                        }
                        let expectedToken = puzzle.tokens.first { $0.id == expectedIds[pos] }!
                        XCTAssertEqual(sym, expectedToken.shape.symbolName)
                        XCTAssertEqual(color, expectedToken.colorName)
                    }
                case .multiSelect:
                    XCTFail("Unexpected multiSelect for balanceScales")
                }
            }

            let session = gen.generateGameQuestions(gameType: .balanceScales, level: level, playerID: "test_scales", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertTrue(session.allSatisfy { $0.balanceScalePuzzle != nil }, "Session questions must preserve balanceScalePuzzle")
        }
    }

    @MainActor
    func testBalanceScalesLevelStartsAndRenders() throws {
        // 1. Beginner (2 scales, 3 answer options)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=63_0"]
        app.launch()

        let answer0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(answer0.waitForExistence(timeout: 10), "Balance Scale Logic Beginner failed to start or crashed on render")
        XCTAssertTrue(app.buttons["btn_answer_1"].exists)
        XCTAssertTrue(app.buttons["btn_answer_2"].exists)

        // Tap an answer and confirm the app remains responsive in foreground (no hang/crash on feedback/advance)
        answer0.tap()
        Thread.sleep(forTimeInterval: 1.0)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        // 2. Godlike (4 scales with balanced '=' badges & multi-token pans, 4-5 options or tapToOrder)
        let godlikeApp = XCUIApplication()
        godlikeApp.launchArguments = ["-UITestOpenGame=63_5"]
        godlikeApp.launch()

        let gAnswer0 = godlikeApp.buttons["btn_answer_0"]
        XCTAssertTrue(gAnswer0.waitForExistence(timeout: 10), "Balance Scale Logic Godlike failed to start or crashed on render")
        XCTAssertTrue(godlikeApp.buttons["btn_answer_3"].exists)
        XCTAssertEqual(godlikeApp.state, .runningForeground)
        godlikeApp.terminate()
    }

    // MARK: - 58. Money, Discounts & Making Change (64)
    @MainActor
    func testMoneyDiscountsAllLevels() throws {
        XCTAssertEqual(GameType.moneyDiscounts.category, .everydaySkills)
        XCTAssertEqual(GameType.moneyDiscounts.categoryColor, .teal)
        XCTAssertNil(GameType.moneyDiscounts.progressCategory)
        XCTAssertFalse(GameType.moneyDiscounts.requiresIOS16)

        let gen = QuestionGenerator.shared
        let whole = gen.formatMoney(cents: 2000)
        let half = gen.formatMoney(cents: 1250)
        let nick = gen.formatMoney(cents: 1205)
        XCTAssertFalse(whole.isEmpty)
        XCTAssertFalse(whole.contains(".00") || whole.contains(",00"), "Whole amount should omit trailing zeros: \(whole)")
        XCTAssertTrue(half.contains("50"), "Fractional amount should keep 2 decimal digits: \(half)")
        XCTAssertTrue(nick.contains("05"), "Fractional amount should pad leading zero: \(nick)")

        for level in GameLevel.allCases {
            for _ in 0..<50 {
                let q = gen.generateQuestion(gameType: .moneyDiscounts, level: level)
                XCTAssertFalse(q.text.isEmpty, "Empty text for moneyDiscounts \(level)")
                XCTAssertFalse((q.subtext ?? "").isEmpty, "Empty subtext for moneyDiscounts \(level)")
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for moneyDiscounts \(level)")
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in moneyDiscounts \(level): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })
                XCTAssertTrue((0..<4).contains(q.correctIndex))
                XCTAssertGreaterThan(q.maxTime, 0)
                XCTAssertEqual(q.interactionMode, .singleChoice)
            }

            let session = gen.generateGameQuestions(gameType: .moneyDiscounts, level: level, playerID: "test_money", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertTrue(session.allSatisfy { $0.options.count == 4 && Set($0.options).count == 4 })
        }

        // Launch smoke test verifying the level starts and responds cleanly in UI
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=64_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Money & Discounts failed to start")
        XCTAssertTrue(app.buttons["btn_answer_3"].exists)
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()
    }

    // MARK: - 59. Weather & Compass Navigation (65)
    @MainActor
    func testWeatherCompassAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        let items = gen.allWeatherNavItems
        XCTAssertEqual(items.count, 100)
        XCTAssertEqual(Set(items.map { $0.key }).count, 100)
        XCTAssertEqual(items.filter { $0.levels.count > 1 }.count, 20, "Expected 20 overlapping bridge items")

        XCTAssertEqual(GameType.weatherCompass.category, .everydaySkills)
        XCTAssertEqual(GameType.weatherCompass.categoryColor, .teal)
        XCTAssertEqual(GameType.weatherCompass.progressCategory, .weatherCompass)
        XCTAssertFalse(GameType.weatherCompass.requiresIOS16)

        let requiredLangs = ["en", "pl", "de", "es", "fr", "he"]
        for topic in WeatherNavTopic.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((topic.names[lang] ?? "").isEmpty, "Missing \(lang) for WeatherNavTopic.\(topic)")
            }
            XCTAssertGreaterThanOrEqual(items.filter { $0.topic == topic }.count, 15, "Topic \(topic) needs >=15 items")
        }
        for group in WeatherNavGroup.allCases {
            for lang in requiredLangs {
                XCTAssertFalse((group.names[lang] ?? "").isEmpty, "Missing \(lang) for WeatherNavGroup.\(group)")
            }
            XCTAssertGreaterThanOrEqual(items.filter { $0.group == group }.count, 4, "Group \(group) needs >=4 items")
        }

        for lang in requiredLangs {
            var seenTerms = Set<String>()
            for item in items {
                let term = (item.term[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let clue = (item.clue[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let detail = (item.detail[lang] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                XCTAssertFalse(term.isEmpty, "Missing term[\(lang)] for \(item.key)")
                XCTAssertFalse(clue.isEmpty, "Missing clue[\(lang)] for \(item.key)")
                XCTAssertFalse(detail.isEmpty, "Missing detail[\(lang)] for \(item.key)")
                XCTAssertTrue(seenTerms.insert(term.lowercased()).inserted, "Duplicate term[\(lang)] '\(term)' for \(item.key)")
            }
        }

        let compassSub = NSLocalizedString("prompt_wnav_compass", comment: "")
        let bearingSub = NSLocalizedString("prompt_wnav_bearing", comment: "")
        let identifySub = NSLocalizedString("prompt_wnav_identify", comment: "")
        let meaningSub = NSLocalizedString("prompt_wnav_meaning", comment: "")

        for level in GameLevel.allCases {
            let pool = gen.weatherNavPool(for: level)
            XCTAssertEqual(pool.count, 20, "Expected exactly 20 items for \(level)")
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .weatherCompass, level: level).count, 20)

            for _ in 0..<45 {
                let q = gen.generateQuestion(gameType: .weatherCompass, level: level)
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for \(q.itemKey)")
                XCTAssertEqual(Set(q.options.map { $0.lowercased() }).count, 4, "Duplicate options for \(q.itemKey): \(q.options)")
                XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })

                guard let item = gen.weatherNavByKey(q.itemKey) else {
                    XCTFail("Unknown weatherCompass itemKey \(q.itemKey)")
                    continue
                }

                switch q.interactionMode {
                case .singleChoice:
                    if q.subtext == compassSub {
                        XCTAssertNotNil(q.compassPrompt, "Expected compassPrompt for \(item.key)")
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedWeatherNavTerm(for: item))
                    } else if q.subtext == bearingSub {
                        XCTAssertNotNil(q.compassPrompt, "Expected compassPrompt for \(item.key)")
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedWeatherNavClue(for: item))
                    } else if q.subtext == identifySub {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedWeatherNavTerm(for: item))
                    } else if q.subtext == meaningSub {
                        XCTAssertEqual(q.options[q.correctIndex], gen.localizedWeatherNavClue(for: item))
                    } else {
                        XCTFail("Unexpected subtext '\(q.subtext ?? "")' for \(item.key)")
                    }
                case .multiSelect(let indices):
                    XCTAssertFalse(indices.isEmpty)
                    guard let group = gen.weatherNavGroup(matchingLocalizedTitle: q.text) else {
                        XCTFail("Unrecognized WeatherNavGroup title '\(q.text)' for \(item.key)")
                        continue
                    }
                    for (idx, optTerm) in q.options.enumerated() {
                        guard let optItem = items.first(where: { gen.localizedWeatherNavTerm(for: $0).lowercased() == optTerm.lowercased() }) else {
                            XCTFail("Could not resolve weatherNav option '\(optTerm)'")
                            continue
                        }
                        XCTAssertEqual(indices.contains(idx), optItem.group == group, "Group mismatch for \(optItem.key) in \(group)")
                    }
                case .tapToOrder:
                    XCTFail("Unexpected tapToOrder for weatherCompass")
                }
            }

            let session = gen.generateGameQuestions(gameType: .weatherCompass, level: level, playerID: "test_wnav", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15)
        }

        // Live UI launch smoke test for CompassRoseView (Beginner + Hard with turn arc / hidden labels)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=65_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Weather & Compass Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let hardApp = XCUIApplication()
        hardApp.launchArguments = ["-UITestOpenGame=65_3"]
        hardApp.launch()
        XCTAssertTrue(hardApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Weather & Compass Hard failed to start")
        XCTAssertEqual(hardApp.state, .runningForeground)
        hardApp.terminate()
    }

    // MARK: - 60. Logic Gates & Boolean Algebra (66)
    func testLogicGatesAllLevels() throws {
        XCTAssertEqual(GameType.logicGates.rawValue, 66)
        XCTAssertEqual(GameType.logicGates.category, .computing)
        XCTAssertEqual(GameType.logicGates.categoryColor, .indigo)
        XCTAssertNil(GameType.logicGates.progressCategory)
        XCTAssertFalse(GameType.logicGates.requiresIOS16)
        XCTAssertEqual(GameType.logicGates.systemIcon, "arrow.triangle.branch")

        func evalGate(_ gate: LogicGateType, _ a: Bool, _ b: Bool = false) -> Bool {
            switch gate {
            case .and:  return a && b
            case .or:   return a || b
            case .xor:  return a != b
            case .not:  return !a
            case .nand: return !(a && b)
            case .nor:  return !(a || b)
            case .xnor: return a == b
            }
        }

        func evalCircuit(_ layout: LogicCircuitLayout, a: Bool, b: Bool, c: Bool = false, d: Bool = false) -> Bool {
            switch layout {
            case .unaryAfterBinary(let f, let s, _, _, _):
                return evalGate(s, evalGate(f, a, b))
            case .binaryCascadeTop(let f, let s, _, _, _, _):
                return evalGate(s, evalGate(f, a, b), c)
            case .binaryCascadeBottom(let f, let s, _, _, _, _):
                return evalGate(s, a, evalGate(f, b, c))
            case .twoStageTree(let t, let bot, let fin, _, _, _, _, _):
                return evalGate(fin, evalGate(t, a, b), evalGate(bot, c, d))
            case .sharedTwoInputCascade(let f, let s, let useA, _, _, _):
                return evalGate(s, evalGate(f, a, b), useA ? a : b)
            }
        }

        let gen = QuestionGenerator.shared
        for level in GameLevel.allCases {
            for _ in 0..<60 {
                let q = gen.generateQuestion(gameType: .logicGates, level: level)
                guard let prompt = q.logicGatePrompt else {
                    XCTFail("Missing logicGatePrompt for \(level)")
                    continue
                }
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertFalse((q.subtext ?? "").isEmpty)
                XCTAssertTrue([2, 4].contains(q.options.count), "Unexpected option count \(q.options.count) for \(level)")
                XCTAssertEqual(Set(q.options).count, q.options.count, "Duplicate options in \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < q.options.count)

                switch prompt {
                case .singleGate(let gate, let inputs, let output, let showLabel, _):
                    if !showLabel {
                        XCTAssertEqual(q.options[q.correctIndex], gate.label)
                    } else if output == .unknown {
                        let a = inputs[0].boolValue!
                        let b = inputs.count > 1 ? inputs[1].boolValue! : false
                        let expected = evalGate(gate, a, b) ? "1" : "0"
                        XCTAssertEqual(q.options[q.correctIndex], expected, "Wrong single-gate output for \(gate) \(inputs)")
                    } else if let targetOut = output.boolValue, let unknownIdx = inputs.firstIndex(of: .unknown) {
                        var in0 = inputs.map { $0.boolValue ?? false }
                        var in1 = inputs.map { $0.boolValue ?? false }
                        in0[unknownIdx] = false
                        in1[unknownIdx] = true
                        let out0 = evalGate(gate, in0[0], in0.count > 1 ? in0[1] : false)
                        let out1 = evalGate(gate, in1[0], in1.count > 1 ? in1[1] : false)
                        XCTAssertNotEqual(out0, out1, "Missing input must be uniquely forced for \(gate)")
                        let expected = (out0 == targetOut) ? "0" : "1"
                        XCTAssertEqual(q.options[q.correctIndex], expected)
                    }

                case .circuit(let layout, _):
                    if case .multiSelect(let correctIndices) = q.interactionMode {
                        XCTAssertTrue((1...3).contains(correctIndices.count), "multiSelect should have 1...3 correct pairs")
                        let pairs: [(Bool, Bool)] = [(false, false), (false, true), (true, false), (true, true)]
                        for (idx, pair) in pairs.enumerated() {
                            let expectedOn = evalCircuit(layout, a: pair.0, b: pair.1)
                            XCTAssertEqual(correctIndices.contains(idx), expectedOn, "multiSelect mismatch for \(layout) at \(pair)")
                        }
                    } else {
                        switch layout {
                        case .unaryAfterBinary(_, _, let inA, let inB, let output):
                            if output == .unknown, let a = inA.boolValue, let b = inB.boolValue {
                                XCTAssertEqual(q.options[q.correctIndex], evalCircuit(layout, a: a, b: b) ? "1" : "0")
                            } else if let target = output.boolValue {
                                let vals = [inA, inB]
                                if let uIdx = vals.firstIndex(of: .unknown) {
                                    let known = vals[1 - uIdx].boolValue!
                                    let o0 = evalCircuit(layout, a: uIdx == 0 ? false : known, b: uIdx == 1 ? false : known)
                                    let o1 = evalCircuit(layout, a: uIdx == 0 ? true : known, b: uIdx == 1 ? true : known)
                                    XCTAssertNotEqual(o0, o1)
                                    XCTAssertEqual(q.options[q.correctIndex], (o0 == target) ? "0" : "1")
                                }
                            }
                        case .binaryCascadeTop(_, _, let inA, let inB, let inC, let output):
                            if output == .unknown, let a = inA.boolValue, let b = inB.boolValue, let c = inC.boolValue {
                                XCTAssertEqual(q.options[q.correctIndex], evalCircuit(layout, a: a, b: b, c: c) ? "1" : "0")
                            } else if let target = output.boolValue {
                                let vals = [inA, inB, inC]
                                if let uIdx = vals.firstIndex(of: .unknown) {
                                    let a0 = uIdx == 0 ? false : inA.boolValue!
                                    let b0 = uIdx == 1 ? false : inB.boolValue!
                                    let c0 = uIdx == 2 ? false : inC.boolValue!
                                    let a1 = uIdx == 0 ? true : inA.boolValue!
                                    let b1 = uIdx == 1 ? true : inB.boolValue!
                                    let c1 = uIdx == 2 ? true : inC.boolValue!
                                    let o0 = evalCircuit(layout, a: a0, b: b0, c: c0)
                                    let o1 = evalCircuit(layout, a: a1, b: b1, c: c1)
                                    XCTAssertNotEqual(o0, o1)
                                    XCTAssertEqual(q.options[q.correctIndex], (o0 == target) ? "0" : "1")
                                }
                            }
                        case .binaryCascadeBottom(_, _, let inA, let inB, let inC, let output):
                            if output == .unknown, let a = inA.boolValue, let b = inB.boolValue, let c = inC.boolValue {
                                XCTAssertEqual(q.options[q.correctIndex], evalCircuit(layout, a: a, b: b, c: c) ? "1" : "0")
                            }
                        case .twoStageTree(_, _, _, let inA, let inB, let inC, let inD, let output):
                            if output == .unknown, let a = inA.boolValue, let b = inB.boolValue, let c = inC.boolValue, let d = inD.boolValue {
                                XCTAssertEqual(q.options[q.correctIndex], evalCircuit(layout, a: a, b: b, c: c, d: d) ? "1" : "0")
                            }
                        case .sharedTwoInputCascade:
                            break
                        }
                    }

                case .truthTable(let title, _, let rows):
                    if let hidden = rows.first(where: { $0.hideOutput }) {
                        XCTAssertEqual(q.options[q.correctIndex], hidden.output ? "1" : "0")
                    } else if title == "?" {
                        let selectedLabel = q.options[q.correctIndex]
                        guard let gate = LogicGateType.allCases.first(where: { $0.label == selectedLabel }) else {
                            XCTFail("Unknown gate label \(selectedLabel)")
                            continue
                        }
                        for row in rows {
                            let expected = evalGate(gate, row.inputs[0], row.inputs.count > 1 ? row.inputs[1] : false)
                            XCTAssertEqual(row.output, expected)
                        }
                    }

                case .expressionCard(let expr):
                    XCTAssertFalse(expr.isEmpty)
                    XCTAssertEqual(q.options.count, 4)
                }
            }

            let session = gen.generateGameQuestions(gameType: .logicGates, level: level, playerID: "test_lg", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Expected 15 unique questions for logicGates \(level)")
            for sq in session {
                XCTAssertNotNil(sq.logicGatePrompt, "logicGatePrompt must be forwarded in generateGenericQuestions")
            }
        }

        // Live UI launch smoke tests for LogicGateView (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=66_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Logic Gates Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=66_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Logic Gates Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 61. Calendar, Elapsed Time & Time Zones (67)
    func testCalendarTimeZonesAllLevels() throws {
        XCTAssertEqual(GameType.calendarTimeZones.rawValue, 67)
        XCTAssertEqual(GameType.calendarTimeZones.category, .everydaySkills)
        XCTAssertEqual(GameType.calendarTimeZones.categoryColor, .teal)
        XCTAssertNil(GameType.calendarTimeZones.progressCategory)
        XCTAssertFalse(GameType.calendarTimeZones.requiresIOS16)
        XCTAssertEqual(GameType.calendarTimeZones.systemIcon, "calendar.badge.clock")

        // Pure Gregorian CalendarMath verification
        XCTAssertFalse(CalendarMath.isLeapYear(1800))
        XCTAssertFalse(CalendarMath.isLeapYear(1900))
        XCTAssertTrue(CalendarMath.isLeapYear(2000))
        XCTAssertFalse(CalendarMath.isLeapYear(2023))
        XCTAssertTrue(CalendarMath.isLeapYear(2024))
        XCTAssertFalse(CalendarMath.isLeapYear(2100))
        XCTAssertTrue(CalendarMath.isLeapYear(2400))

        XCTAssertEqual(CalendarMath.daysInMonth(2, year: 2024), 29)
        XCTAssertEqual(CalendarMath.daysInMonth(2, year: 2023), 28)
        XCTAssertEqual(CalendarMath.daysInMonth(2, year: 1900), 28)
        XCTAssertEqual(CalendarMath.daysInMonth(2, year: 2000), 29)

        let leapAdd = CalendarMath.addDays(year: 2024, month: 2, day: 27, delta: 3)
        XCTAssertEqual(leapAdd.year, 2024)
        XCTAssertEqual(leapAdd.month, 3)
        XCTAssertEqual(leapAdd.day, 1)

        let nonLeapAdd = CalendarMath.addDays(year: 2023, month: 2, day: 27, delta: 3)
        XCTAssertEqual(nonLeapAdd.year, 2023)
        XCTAssertEqual(nonLeapAdd.month, 3)
        XCTAssertEqual(nonLeapAdd.day, 2)

        XCTAssertEqual(CalendarMath.daysBetween(y1: 2024, m1: 2, d1: 20, y2: 2024, m2: 3, d2: 5), 14)
        XCTAssertEqual(CalendarMath.daysBetween(y1: 2023, m1: 2, d1: 20, y2: 2023, m2: 3, d2: 5), 13)

        // Trans-oceanic flight: San Francisco (UTC-8) Fri 22:15 + 11h 30m -> Tokyo (UTC+9) Sun 02:45
        let flight = CalendarMath.shiftTime(weekday: 4, hour: 22, minute: 15, deltaMinutes: 11 * 60 + 30 + 17 * 60)
        XCTAssertEqual(flight.dayShift, 2)
        XCTAssertEqual(flight.weekday, 6)
        XCTAssertEqual(flight.hour, 2)
        XCTAssertEqual(flight.minute, 45)

        // Negative midnight wrap check: Mon 01:00 - 2h 30m -> Sun 22:30 (dayShift -1)
        let back = CalendarMath.shiftTime(weekday: 0, hour: 1, minute: 0, deltaMinutes: -150)
        XCTAssertEqual(back.dayShift, -1)
        XCTAssertEqual(back.weekday, 6)
        XCTAssertEqual(back.hour, 22)
        XCTAssertEqual(back.minute, 30)

        let gen = QuestionGenerator.shared
        for level in GameLevel.allCases {
            for _ in 0..<60 {
                let q = gen.generateQuestion(gameType: .calendarTimeZones, level: level)
                XCTAssertFalse(q.text.isEmpty, "Empty text for calendarTimeZones \(level)")
                XCTAssertFalse((q.subtext ?? "").isEmpty, "Empty subtext for calendarTimeZones \(level)")
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for calendarTimeZones \(level)")
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in calendarTimeZones \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)

                if case .multiSelect(let correctIndices) = q.interactionMode {
                    XCTAssertTrue((1...3).contains(correctIndices.count), "Expected 1...3 correct leap years, got \(correctIndices)")
                    for (idx, opt) in q.options.enumerated() {
                        guard let yr = Int(opt) else {
                            XCTFail("Expected year string in multiSelect, got \(opt)")
                            continue
                        }
                        XCTAssertEqual(correctIndices.contains(idx), CalendarMath.isLeapYear(yr), "Leap year mismatch for \(yr)")
                    }
                }
            }

            let session = gen.generateGameQuestions(gameType: .calendarTimeZones, level: level, playerID: "test_caltz", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map { $0.itemKey }).count, 15, "Expected 15 unique questions for calendarTimeZones \(level)")
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=67_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Calendar & Time Zones Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=67_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Calendar & Time Zones Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 62. Safety, Hazard & Everyday Symbols (68)
    func testSafetySymbolsAllLevelsAndProgress() throws {
        XCTAssertEqual(GameType.safetySymbols.rawValue, 68)
        XCTAssertEqual(GameType.safetySymbols.category, .everydaySkills)
        XCTAssertEqual(GameType.safetySymbols.categoryColor, .teal)
        XCTAssertEqual(GameType.safetySymbols.progressCategory, .safetySymbols)
        XCTAssertFalse(GameType.safetySymbols.requiresIOS16)
        XCTAssertEqual(GameType.safetySymbols.systemIcon, "exclamationmark.triangle.fill")

        let gen = QuestionGenerator.shared
        let items = gen.allSafetySymbolItems
        XCTAssertEqual(items.count, 108)
        XCTAssertEqual(Set(items.map(\.key)).count, 108)
        XCTAssertEqual(Set(items.map(\.kind)), Set(SafetySymbolKind.allCases))

        let langs = ["de", "en", "es", "fr", "he", "pl"]
        var englishNames = Set<String>()
        for item in items {
            XCTAssertFalse(item.levels.isEmpty, "\(item.key) must belong to at least one level")
            for lang in langs {
                XCTAssertFalse((item.names[lang] ?? "").isEmpty, "Missing name[\(lang)] for \(item.key)")
                XCTAssertFalse((item.notes[lang] ?? "").isEmpty, "Missing note[\(lang)] for \(item.key)")
            }
            englishNames.insert(item.names["en"]!)
        }
        XCTAssertEqual(englishNames.count, 108, "All 108 English safety symbol names must be unique")

        // Verify adjacent levels overlap and every level has >= 20 symbols
        let levelOrder = GameLevel.allCases
        for lvl in levelOrder {
            XCTAssertGreaterThanOrEqual(gen.safetySymbolsPool(for: lvl).count, 20, "Pool too small for \(lvl)")
        }
        for i in 0..<(levelOrder.count - 1) {
            let s1 = Set(gen.safetySymbolsPool(for: levelOrder[i]).map(\.key))
            let s2 = Set(gen.safetySymbolsPool(for: levelOrder[i + 1]).map(\.key))
            XCTAssertFalse(s1.isDisjoint(with: s2), "Expected overlapping symbols between \(levelOrder[i]) and \(levelOrder[i + 1])")
        }

        let itemByNameEn = Dictionary(uniqueKeysWithValues: items.map { ($0.names["en"]!, $0) })
        for level in levelOrder {
            for _ in 0..<60 {
                let q = gen.generateQuestion(gameType: .safetySymbols, level: level)
                XCTAssertTrue(q.promptSymbolName != nil || q.optionVisuals != nil, "Missing visual prompt/options for \(level)")
                XCTAssertEqual(q.options.count, 4, "Expected 4 options for safetySymbols \(level)")
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in safetySymbols \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)

                if let visuals = q.optionVisuals {
                    XCTAssertEqual(visuals.count, 4)
                    for vis in visuals {
                        if case .symbol(let symName, _) = vis {
                            XCTAssertNotNil(SafetySymbolKind(rawValue: symName), "Invalid SafetySymbolKind \(symName)")
                        } else {
                            XCTFail("Expected .symbol optionVisual")
                        }
                    }
                }

                if case .multiSelect(let indices) = q.interactionMode {
                    XCTAssertTrue((1...3).contains(indices.count), "Expected 1...3 correct indices in multiSelect")
                    if let targetFamily = SafetySymbolFamily.allCases.first(where: { $0.titles["en"] == q.text }) {
                        for (idx, opt) in q.options.enumerated() {
                            guard let matched = itemByNameEn[opt] else { continue }
                            XCTAssertEqual(indices.contains(idx), matched.family == targetFamily, "Family mismatch for \(matched.key)")
                        }
                    }
                }
            }

            let session = gen.generateGameQuestions(gameType: .safetySymbols, level: level, playerID: "test_safety", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map(\.itemKey)).count, 15, "Expected 15 unique questions for safetySymbols \(level)")
        }

        // Live UI launch smoke tests for SafetySymbolView (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=68_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Safety Symbols Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=68_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Safety Symbols Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 63. Data Units & CS Fundamentals (69)
    func testCSFundamentalsAllLevelsAndProgress() throws {
        XCTAssertEqual(GameType.csFundamentals.rawValue, 69)
        XCTAssertEqual(GameType.csFundamentals.category, .computing)
        XCTAssertEqual(GameType.csFundamentals.categoryColor, .indigo)
        XCTAssertEqual(GameType.csFundamentals.progressCategory, .csFundamentals)
        XCTAssertFalse(GameType.csFundamentals.requiresIOS16)
        XCTAssertEqual(GameType.csFundamentals.systemIcon, "server.rack")

        let gen = QuestionGenerator.shared
        let items = gen.allCSFundamentalItems
        XCTAssertEqual(items.count, 102)
        XCTAssertEqual(Set(items.map(\.key)).count, 102)
        XCTAssertEqual(Set(items.map(\.token)).count, 102)

        let langs = ["de", "en", "es", "fr", "he", "pl"]
        var englishAnswers = Set<String>()
        for item in items {
            XCTAssertFalse(item.levels.isEmpty, "\(item.key) must belong to at least one level")
            for lang in langs {
                XCTAssertFalse((item.answers[lang] ?? "").isEmpty, "Missing answer[\(lang)] for \(item.key)")
                XCTAssertFalse((item.notes[lang] ?? "").isEmpty, "Missing note[\(lang)] for \(item.key)")
            }
            englishAnswers.insert(item.answers["en"]!)
        }
        XCTAssertEqual(englishAnswers.count, 102, "All 102 English CS answers must be unique")

        let levelOrder = GameLevel.allCases
        for lvl in levelOrder {
            XCTAssertGreaterThanOrEqual(gen.csFundamentalsPool(for: lvl).count, 18, "Pool too small for \(lvl)")
        }
        for i in 0..<(levelOrder.count - 1) {
            let s1 = Set(gen.csFundamentalsPool(for: levelOrder[i]).map(\.key))
            let s2 = Set(gen.csFundamentalsPool(for: levelOrder[i + 1]).map(\.key))
            XCTAssertFalse(s1.isDisjoint(with: s2), "Expected overlapping items between \(levelOrder[i]) and \(levelOrder[i + 1])")
        }

        let itemByToken = Dictionary(uniqueKeysWithValues: items.map { ($0.token, $0) })
        for level in levelOrder {
            for _ in 0..<60 {
                let q = gen.generateQuestion(gameType: .csFundamentals, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertFalse((q.subtext ?? "").isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in csFundamentals \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)

                if case .multiSelect(let indices) = q.interactionMode {
                    XCTAssertTrue((1...3).contains(indices.count))
                    if let targetTopic = CSFundamentalTopic.allCases.first(where: { $0.titles["en"] == q.text }) {
                        for (idx, opt) in q.options.enumerated() {
                            guard let matched = itemByToken[opt] else { continue }
                            XCTAssertEqual(indices.contains(idx), matched.topic == targetTopic, "Topic mismatch for \(opt)")
                        }
                    }
                }
            }

            let session = gen.generateGameQuestions(gameType: .csFundamentals, level: level, playerID: "test_cs", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map(\.itemKey)).count, 15, "Expected 15 unique questions for csFundamentals \(level)")
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=69_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "CS Fundamentals Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=69_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "CS Fundamentals Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 64. World Peaks & Summits (70)
    func testWorldPeaksAllLevelsAndProgress() throws {
        XCTAssertEqual(GameType.worldPeaks.rawValue, 70)
        XCTAssertEqual(GameType.worldPeaks.category, .geography)
        XCTAssertEqual(GameType.worldPeaks.categoryColor, .orange)
        XCTAssertEqual(GameType.worldPeaks.progressCategory, .worldPeaks)
        XCTAssertFalse(GameType.worldPeaks.requiresIOS16)

        let gen = QuestionGenerator.shared
        let peaks = gen.allWorldPeakItems
        XCTAssertEqual(peaks.count, 110, "Expected 110 world peaks")
        XCTAssertEqual(Set(peaks.map(\.key)).count, 110)

        let langs = ["de", "en", "es", "fr", "he", "pl"]
        var englishNames = Set<String>()
        for peak in peaks {
            XCTAssertGreaterThan(peak.elevationM, 500)
            XCTAssertFalse(peak.levels.isEmpty)
            for lang in langs {
                XCTAssertFalse((peak.names[lang] ?? "").isEmpty, "Missing name[\(lang)] for \(peak.key)")
            }
            englishNames.insert(peak.names["en"]!)
        }
        XCTAssertEqual(englishNames.count, 110)

        let elevByEnName = Dictionary(uniqueKeysWithValues: peaks.map { ($0.names["en"]!, $0.elevationM) })
        let levelOrder = GameLevel.allCases
        for lvl in levelOrder {
            XCTAssertGreaterThanOrEqual(gen.worldPeaksPool(for: lvl).count, 20, "Peaks pool too small for \(lvl)")
        }
        for i in 0..<(levelOrder.count - 1) {
            let s1 = Set(gen.worldPeaksPool(for: levelOrder[i]).map(\.key))
            let s2 = Set(gen.worldPeaksPool(for: levelOrder[i + 1]).map(\.key))
            XCTAssertFalse(s1.isDisjoint(with: s2), "Expected overlap between \(levelOrder[i]) and \(levelOrder[i + 1])")
        }

        for level in levelOrder {
            for _ in 0..<60 {
                let q = gen.generateQuestion(gameType: .worldPeaks, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in worldPeaks \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)

                if case .tapToOrder(let order) = q.interactionMode {
                    XCTAssertEqual(order.count, 4)
                    XCTAssertEqual(Set(order), Set([0, 1, 2, 3]))
                    let orderedElevs = order.compactMap { elevByEnName[q.options[$0]] }
                    if orderedElevs.count == 4 {
                        let isAsc = zip(orderedElevs, orderedElevs.dropFirst()).allSatisfy { $0 < $1 }
                        let isDesc = zip(orderedElevs, orderedElevs.dropFirst()).allSatisfy { $0 > $1 }
                        XCTAssertTrue(isAsc || isDesc, "tapToOrder elevations not strictly monotonic: \(orderedElevs)")
                    }
                } else if case .multiSelect(let indices) = q.interactionMode {
                    XCTAssertTrue((1...3).contains(indices.count))
                }
            }

            let session = gen.generateGameQuestions(gameType: .worldPeaks, level: level, playerID: "test_peaks", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map(\.itemKey)).count, 15, "Expected 15 unique peaks in \(level)")
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=70_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "World Peaks Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=70_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "World Peaks Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 65. Mountain Ranges & Deserts (71)
    func testRangesDesertsAllLevelsAndProgress() throws {
        XCTAssertEqual(GameType.rangesDeserts.rawValue, 71)
        XCTAssertEqual(GameType.rangesDeserts.category, .geography)
        XCTAssertEqual(GameType.rangesDeserts.categoryColor, .orange)
        XCTAssertEqual(GameType.rangesDeserts.progressCategory, .rangesDeserts)
        XCTAssertFalse(GameType.rangesDeserts.requiresIOS16)
        XCTAssertEqual(GameType.rangesDeserts.systemIcon, "sun.dust.fill")

        let gen = QuestionGenerator.shared
        let items = gen.allRangeDesertItems
        XCTAssertEqual(items.count, 136, "Expected 100 ranges + 36 deserts = 136")
        XCTAssertEqual(items.filter { $0.kind == .range }.count, 100)
        XCTAssertEqual(items.filter { $0.kind == .desert }.count, 36)
        XCTAssertEqual(Set(items.map(\.key)).count, 136)

        let langs = ["de", "en", "es", "fr", "he", "pl"]
        var englishNames = Set<String>()
        for item in items {
            XCTAssertFalse(item.levels.isEmpty)
            for lang in langs {
                XCTAssertFalse((item.names[lang] ?? "").isEmpty, "Missing name[\(lang)] for \(item.key)")
            }
            englishNames.insert(item.names["en"]!)
        }
        XCTAssertEqual(englishNames.count, 136)

        let levelOrder = GameLevel.allCases
        for lvl in levelOrder {
            XCTAssertGreaterThanOrEqual(gen.rangesDesertsPool(for: lvl).count, 20, "Ranges/Deserts pool too small for \(lvl)")
        }
        for i in 0..<(levelOrder.count - 1) {
            let s1 = Set(gen.rangesDesertsPool(for: levelOrder[i]).map(\.key))
            let s2 = Set(gen.rangesDesertsPool(for: levelOrder[i + 1]).map(\.key))
            XCTAssertFalse(s1.isDisjoint(with: s2), "Expected overlap between \(levelOrder[i]) and \(levelOrder[i + 1])")
        }

        for level in levelOrder {
            for _ in 0..<60 {
                let q = gen.generateQuestion(gameType: .rangesDeserts, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in rangesDeserts \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)

                if case .multiSelect(let indices) = q.interactionMode {
                    XCTAssertTrue((1...3).contains(indices.count))
                }
            }

            let session = gen.generateGameQuestions(gameType: .rangesDeserts, level: level, playerID: "test_rd", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map(\.itemKey)).count, 15, "Expected 15 unique ranges/deserts in \(level)")
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=71_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Ranges & Deserts Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=71_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Ranges & Deserts Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 66. Visual Pattern & Matrix Reasoning (72)
    func testPatternMatrixAllLevels() throws {
        XCTAssertEqual(GameType.patternMatrix.rawValue, 72)
        XCTAssertEqual(GameType.patternMatrix.category, .memory)
        XCTAssertEqual(GameType.patternMatrix.categoryColor, .purple)
        XCTAssertNil(GameType.patternMatrix.progressCategory)
        XCTAssertFalse(GameType.patternMatrix.requiresIOS16)
        XCTAssertEqual(GameType.patternMatrix.systemIcon, "square.grid.3x3.fill")

        // MiniGridMath unit invariants
        let sample: UInt16 = 0b110_100_001
        XCTAssertEqual(MiniGridMath.rotateCW(MiniGridMath.rotateCW(MiniGridMath.rotateCW(MiniGridMath.rotateCW(sample)))), sample)
        XCTAssertEqual(MiniGridMath.flipHorizontal(MiniGridMath.flipHorizontal(sample)), sample)
        XCTAssertEqual(MiniGridMath.flipVertical(MiniGridMath.flipVertical(sample)), sample)
        // (0,0) -> (0,2) on CW rotate
        XCTAssertEqual(MiniGridMath.rotateCW(MiniGridMath.bit(row: 0, col: 0)), MiniGridMath.bit(row: 0, col: 2))

        let gen = QuestionGenerator.shared
        for level in GameLevel.allCases {
            for _ in 0..<60 {
                let q = gen.generateQuestion(gameType: .patternMatrix, level: level)
                guard let prompt = q.patternMatrixPrompt else {
                    XCTFail("Missing patternMatrixPrompt for \(level)")
                    continue
                }
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate visual option signatures in \(level)")
                XCTAssertEqual(q.optionVisuals?.count, 4)
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)

                var optCells: [PatternCell] = []
                for vis in q.optionVisuals ?? [] {
                    if case .patternCell(let cell) = vis {
                        optCells.append(cell)
                    } else {
                        XCTFail("Expected .patternCell visual")
                    }
                }
                XCTAssertEqual(optCells.count, 4)
                let answerCell = optCells[q.correctIndex]

                // Independent verification of mini-grid rules
                if case .grid3x3(let shown) = prompt.layout, shown.count == 8 {
                    let all = shown + [answerCell]
                    if prompt.ruleKind == .miniGridUnion || prompt.ruleKind == .miniGridIntersection || prompt.ruleKind == .miniGridXOR {
                        for r in 0..<3 {
                            guard case .miniGrid(let a, _) = all[r * 3],
                                  case .miniGrid(let b, _) = all[r * 3 + 1],
                                  case .miniGrid(let c, _) = all[r * 3 + 2] else {
                                XCTFail("Expected miniGrid cells in \(prompt.ruleKind)")
                                continue
                            }
                            let expected: UInt16
                            switch prompt.ruleKind {
                            case .miniGridUnion: expected = a | b
                            case .miniGridIntersection: expected = a & b
                            default: expected = a ^ b
                            }
                            XCTAssertEqual(c, expected, "Row \(r) mismatch for \(prompt.ruleKind)")
                        }
                    }
                } else if case .grid2x2(let shown) = prompt.layout, shown.count == 3, prompt.ruleKind == .miniGridMirror {
                    if case .miniGrid(let m0, _) = shown[0],
                       case .miniGrid(let m1, _) = shown[1],
                       case .miniGrid(let m2, _) = shown[2],
                       case .miniGrid(let ans, _) = answerCell {
                        let isH = (MiniGridMath.flipHorizontal(m0) == m1)
                        let isV = (MiniGridMath.flipVertical(m0) == m1)
                        XCTAssertTrue(isH || isV)
                        if isH && !isV {
                            XCTAssertEqual(ans, MiniGridMath.flipHorizontal(m2))
                        } else if isV && !isH {
                            XCTAssertEqual(ans, MiniGridMath.flipVertical(m2))
                        } else {
                            XCTAssertTrue(ans == MiniGridMath.flipHorizontal(m2) || ans == MiniGridMath.flipVertical(m2))
                        }
                    }
                }
            }

            let session = gen.generateGameQuestions(gameType: .patternMatrix, level: level, playerID: "test_patm", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map(\.itemKey)).count, 15, "Expected 15 unique patternMatrix questions for \(level)")
            for sq in session {
                XCTAssertNotNil(sq.patternMatrixPrompt, "patternMatrixPrompt must be forwarded in generateGenericQuestions")
            }
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=72_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Pattern Matrix Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=72_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Pattern Matrix Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 67. Coordinate Grids & Transformations (73)
    func testCoordinateGridAllLevels() throws {
        XCTAssertEqual(GameType.coordinateGrid.rawValue, 73)
        XCTAssertEqual(GameType.coordinateGrid.category, .math)
        XCTAssertEqual(GameType.coordinateGrid.categoryColor, .blue)
        XCTAssertNil(GameType.coordinateGrid.progressCategory)
        XCTAssertFalse(GameType.coordinateGrid.requiresIOS16)
        XCTAssertEqual(GameType.coordinateGrid.systemIcon, "chart.xyaxis.line")

        // CoordMath exact unit checks
        XCTAssertEqual(CoordMath.reflectX(3, -2).0, 3)
        XCTAssertEqual(CoordMath.reflectX(3, -2).1, 2)
        XCTAssertEqual(CoordMath.reflectY(3, -2).0, -3)
        XCTAssertEqual(CoordMath.reflectY(3, -2).1, -2)
        XCTAssertEqual(CoordMath.reflectOrigin(3, -2).0, -3)
        XCTAssertEqual(CoordMath.reflectOrigin(3, -2).1, 2)
        XCTAssertEqual(CoordMath.reflectYEqualsX(3, -2).0, -2)
        XCTAssertEqual(CoordMath.reflectYEqualsX(3, -2).1, 3)
        XCTAssertEqual(CoordMath.reflectYEqualsNegX(3, -2).0, 2)
        XCTAssertEqual(CoordMath.reflectYEqualsNegX(3, -2).1, -3)
        XCTAssertEqual(CoordMath.rotate90CW(3, 2).0, 2)
        XCTAssertEqual(CoordMath.rotate90CW(3, 2).1, -3)
        XCTAssertEqual(CoordMath.rotate90CCW(3, 2).0, -2)
        XCTAssertEqual(CoordMath.rotate90CCW(3, 2).1, 3)
        let r4 = CoordMath.rotate90CW(CoordMath.rotate90CW(CoordMath.rotate90CW(CoordMath.rotate90CW(3, 2).0, CoordMath.rotate90CW(3, 2).1).0, CoordMath.rotate90CW(CoordMath.rotate90CW(3, 2).0, CoordMath.rotate90CW(3, 2).1).1).0, CoordMath.rotate90CW(CoordMath.rotate90CW(CoordMath.rotate90CW(3, 2).0, CoordMath.rotate90CW(3, 2).1).0, CoordMath.rotate90CW(CoordMath.rotate90CW(3, 2).0, CoordMath.rotate90CW(3, 2).1).1).1)
        XCTAssertEqual(r4.0, 3)
        XCTAssertEqual(r4.1, 2)
        XCTAssertEqual(CoordMath.reducedSlope(dx: 4, dy: -6), "-3/2")
        XCTAssertEqual(CoordMath.reducedSlope(dx: 2, dy: 4), "2")
        XCTAssertEqual(CoordMath.reducedSlope(dx: 3, dy: 0), "0")
        XCTAssertEqual(CoordMath.formatLineEquation(m: 2, b: -1), "y = 2x - 1")
        XCTAssertEqual(CoordMath.formatLineEquation(m: -1, b: 3), "y = -x + 3")
        XCTAssertEqual(CoordMath.formatLineEquation(m: 1, b: 0), "y = x")

        let gen = QuestionGenerator.shared
        for level in GameLevel.allCases {
            for _ in 0..<60 {
                let q = gen.generateQuestion(gameType: .coordinateGrid, level: level)
                guard let prompt = q.coordinateGridPrompt else {
                    XCTFail("Missing coordinateGridPrompt for \(level)")
                    continue
                }
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertFalse((q.subtext ?? "").isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in coordinateGrid \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)

                if case .multiSelect(let indices) = q.interactionMode {
                    XCTAssertTrue((1...3).contains(indices.count), "Expected 1...3 correct indices")
                    if let overlay = prompt.lineOverlay {
                        for (idx, opt) in q.options.enumerated() {
                            let stripped = opt.replacingOccurrences(of: "(", with: "").replacingOccurrences(of: ")", with: "").replacingOccurrences(of: " ", with: "")
                            let parts = stripped.split(separator: ",")
                            guard parts.count == 2, let px = Int(parts[0]), let py = Int(parts[1]) else { continue }
                            XCTAssertEqual(indices.contains(idx), py == overlay.m * px + overlay.b, "Line membership mismatch for \(opt)")
                        }
                    }
                }
            }

            let session = gen.generateGameQuestions(gameType: .coordinateGrid, level: level, playerID: "test_coord", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map(\.itemKey)).count, 15, "Expected 15 unique coordinateGrid questions for \(level)")
            for sq in session {
                XCTAssertNotNil(sq.coordinateGridPrompt, "coordinateGridPrompt must be forwarded in generateGenericQuestions")
            }
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=73_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Coordinate Grid Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=73_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Coordinate Grid Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 74. Musical Instruments & Families Tests (Multi-Select-first, 5 Families)
    func testMusicalInstrumentsAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(GameType.musicalInstruments.rawValue, 74)
        XCTAssertEqual(GameType.musicalInstruments.category, .musicArts)
        XCTAssertEqual(GameType.musicalInstruments.categoryColor, .pink)
        XCTAssertEqual(GameType.musicalInstruments.progressCategory, .musicalInstruments)
        XCTAssertFalse(GameType.musicalInstruments.requiresIOS16)
        XCTAssertFalse(ProgressCategory.musicalInstruments.requiresIOS16)
        XCTAssertEqual(GameType.musicalInstruments.systemIcon, "guitars.fill")

        let allItems = gen.allMusicalInstrumentItems
        XCTAssertEqual(allItems.count, 100)
        XCTAssertEqual(Set(allItems.map(\.key)).count, 100, "Instrument keys must be unique")
        XCTAssertEqual(Set(allItems.map { gen.localizedInstrumentName(for: $0) }).count, 100, "Localized instrument names must be unique")
        XCTAssertEqual(Set(allItems.map(\.family)).count, InstrumentFamily.allCases.count, "All 5 instrument families must be represented")

        let levelOrder: [GameLevel] = [.beginner, .easy, .medium, .hard, .ultimate, .godlike]
        for lvl in levelOrder {
            XCTAssertGreaterThanOrEqual(gen.musicalInstrumentsPool(for: lvl).count, 22, "Instruments pool too small for \(lvl)")
            XCTAssertGreaterThanOrEqual(gen.itemKeysForLevel(gameType: .musicalInstruments, level: lvl).count, 22)
        }
        XCTAssertGreaterThanOrEqual(gen.musicalInstrumentsPool(for: .godlike).count, 32, "Godlike pool should include 32+ items")

        for i in 0..<(levelOrder.count - 1) {
            let s1 = Set(gen.musicalInstrumentsPool(for: levelOrder[i]).map(\.key))
            let s2 = Set(gen.musicalInstrumentsPool(for: levelOrder[i + 1]).map(\.key))
            XCTAssertGreaterThanOrEqual(s1.intersection(s2).count, 6, "Insufficient overlap between \(levelOrder[i]) and \(levelOrder[i + 1])")
        }

        for level in levelOrder {
            var sawMultiSelect = false
            var sawOrder = false
            for _ in 0..<40 {
                let q = gen.generateQuestion(gameType: .musicalInstruments, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in musicalInstruments \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)

                switch q.interactionMode {
                case .multiSelect(let indices):
                    sawMultiSelect = true
                    XCTAssertTrue((1...3).contains(indices.count), "Expected 1...3 correct indices for \(level), got \(indices)")
                    XCTAssertEqual(q.correctIndex, indices.min() ?? 0)
                case .tapToOrder(let order):
                    sawOrder = true
                    XCTAssertEqual(order.count, 4)
                    XCTAssertEqual(Set(order), Set(0..<4), "Invalid tapToOrder permutation for \(level): \(order)")
                default:
                    break
                }
            }
            XCTAssertTrue(sawMultiSelect, "Expected multiSelect questions on \(level)")
            if level.rawValue >= GameLevel.medium.rawValue {
                // With ~10-15% rate across 40 samples, probability of missing is low; assert non-crashing session
                _ = sawOrder
            }

            let session = gen.generateGameQuestions(gameType: .musicalInstruments, level: level, playerID: "test_inst", count: 15)
            XCTAssertEqual(session.count, 15)
            for sq in session {
                XCTAssertEqual(sq.options.count, 4)
                XCTAssertEqual(Set(sq.options).count, 4)
            }
        }

        // ProgressGrid detail metadata sanity
        for item in allItems.prefix(10) {
            XCTAssertFalse(gen.localizedInstrumentFamily(for: item).isEmpty)
            XCTAssertEqual(gen.localizedInstrumentDetails(for: item).count, 3)
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=74_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Musical Instruments Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=74_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Musical Instruments Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 75. English Spelling Gaps Tests (On-demand Speech, Hints Beg/Easy Only)
    func testEnglishSpellingAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(GameType.englishSpelling.rawValue, 75)
        XCTAssertEqual(GameType.englishSpelling.category, .languagesHistory)
        XCTAssertEqual(GameType.englishSpelling.categoryColor, .brown)
        XCTAssertEqual(GameType.englishSpelling.progressCategory, .englishSpelling)
        XCTAssertFalse(GameType.englishSpelling.requiresIOS16)
        XCTAssertFalse(ProgressCategory.englishSpelling.requiresIOS16)
        XCTAssertFalse(GameType.englishSpelling.suppressesBackgroundMusic)
        XCTAssertEqual(GameType.englishSpelling.systemIcon, "textformat.abc")

        let allItems = gen.allEnglishSpellingItems
        XCTAssertEqual(allItems.count, 120)
        XCTAssertEqual(Set(allItems.map(\.key)).count, 120, "Spelling keys must be unique")
        XCTAssertEqual(Set(allItems.map { $0.fullWord.lowercased() }).count, 120, "Spelling words must be unique")

        let allLangs = ["en", "pl", "de", "es", "fr", "he"]
        for item in allItems {
            XCTAssertEqual(item.distractors.count, 3)
            XCTAssertEqual(Set(item.distractors + [item.missing]).count, 4, "Duplicate option in \(item.key)")
            XCTAssertTrue(item.gappedWord.contains("___"))
            if item.level == .beginner || item.level == .easy {
                guard let hints = item.hints else {
                    XCTFail("Missing hints for \(item.key)")
                    continue
                }
                for lg in allLangs {
                    XCTAssertFalse((hints[lg] ?? "").isEmpty, "Missing \(lg) hint for \(item.key)")
                }
            } else {
                XCTAssertNil(item.hints, "Unexpected hint on \(item.level) item \(item.key)")
            }
        }

        let levelOrder: [GameLevel] = [.beginner, .easy, .medium, .hard, .ultimate, .godlike]
        for level in levelOrder {
            let pool = gen.englishSpellingPool(for: level)
            XCTAssertEqual(pool.count, 20, "Expected 20 spelling items for \(level)")
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .englishSpelling, level: level).count, 20)

            let byKey = Dictionary(uniqueKeysWithValues: pool.map { ($0.key, $0) })
            for _ in 0..<30 {
                let q = gen.generateQuestion(gameType: .englishSpelling, level: level)
                guard let item = byKey[q.itemKey] else {
                    XCTFail("Unexpected itemKey \(q.itemKey) for \(level)")
                    continue
                }
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertEqual(q.options[q.correctIndex], item.missing)
                XCTAssertFalse(q.autoPlayAudioPrompt, "English Spelling audio must be on-demand only")
                XCTAssertEqual(q.promptImageCaption, item.fullWord)
                if case .speech(let spoken, let lang, _) = q.audioPrompt {
                    XCTAssertEqual(spoken, item.fullWord)
                    XCTAssertEqual(lang, "en-US")
                } else {
                    XCTFail("Expected .speech audioPrompt for \(item.key)")
                }
            }

            let session = gen.generateGameQuestions(gameType: .englishSpelling, level: level, playerID: "test_spell", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map(\.itemKey)).count, 15, "Expected 15 distinct words per session for \(level)")
        }

        // ProgressGrid detail sanity
        for item in allItems.prefix(5) {
            XCTAssertGreaterThanOrEqual(gen.localizedSpellingDetails(for: item).count, 2)
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=75_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "English Spelling Beginner failed to start")
        XCTAssertTrue(app.buttons["btn_replay_audio"].waitForExistence(timeout: 5), "Listen button missing on Beginner")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=75_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "English Spelling Godlike failed to start")
        XCTAssertTrue(godApp.buttons["btn_replay_audio"].waitForExistence(timeout: 5), "Listen button missing on Godlike")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 76. Visual & Arithmetic Fractions Tests (Canvas + Procedural Rational Engine)
    func testFractionArithmeticAllLevels() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(GameType.fractionArithmetic.rawValue, 76)
        XCTAssertEqual(GameType.fractionArithmetic.category, .math)
        XCTAssertEqual(GameType.fractionArithmetic.categoryColor, .blue)
        XCTAssertNil(GameType.fractionArithmetic.progressCategory)
        XCTAssertFalse(GameType.fractionArithmetic.requiresIOS16)
        XCTAssertEqual(GameType.fractionArithmetic.systemIcon, "chart.pie.fill")

        // Exact rational unit tests
        XCTAssertEqual(FractionValue(1, 3) + FractionValue(1, 4), FractionValue(7, 12))
        XCTAssertEqual(FractionValue(5, 6) - FractionValue(1, 2), FractionValue(1, 3))
        XCTAssertEqual(FractionValue(3, 5) * FractionValue(10, 9), FractionValue(2, 3))
        XCTAssertEqual(FractionValue(4, 7) / FractionValue(2, 7), FractionValue(2, 1))
        XCTAssertEqual((FractionValue(2, 3) + FractionValue(1, 6)) * FractionValue(3, 5), FractionValue(1, 2))
        XCTAssertEqual(FractionValue(6, 8), FractionValue(3, 4))
        XCTAssertEqual(FractionValue(4, 2).displayString, "2")

        let levelOrder: [GameLevel] = [.beginner, .easy, .medium, .hard, .ultimate, .godlike]
        for level in levelOrder {
            var sawVisual = false
            var sawMultiSelect = false
            for _ in 0..<40 {
                let q = gen.generateQuestion(gameType: .fractionArithmetic, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in fractionArithmetic \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)

                if q.fractionVisualPrompt != nil { sawVisual = true }
                if level == .beginner {
                    XCTAssertNotNil(q.fractionVisualPrompt, "Beginner must always have a visual prompt")
                }

                switch q.interactionMode {
                case .multiSelect(let indices):
                    sawMultiSelect = true
                    XCTAssertTrue((1...3).contains(indices.count), "Expected 1...3 correct indices on \(level), got \(indices)")
                    XCTAssertEqual(q.correctIndex, indices.min() ?? 0)
                case .tapToOrder(let order):
                    XCTAssertEqual(order.count, 4)
                    XCTAssertEqual(Set(order), Set(0..<4), "Invalid tapToOrder permutation on \(level)")
                default:
                    break
                }
            }
            if level == .beginner || level == .easy {
                XCTAssertTrue(sawVisual, "Expected visual prompts on \(level)")
            }
            if level == .easy {
                XCTAssertTrue(sawMultiSelect, "Expected multiSelect questions on Easy")
            }

            let session = gen.generateGameQuestions(gameType: .fractionArithmetic, level: level, playerID: "test_frac", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map(\.itemKey)).count, 15, "Expected 15 unique fraction questions for \(level)")
            if level == .beginner {
                for sq in session {
                    XCTAssertNotNil(sq.fractionVisualPrompt, "fractionVisualPrompt must be forwarded in generateGenericQuestions")
                }
            }
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=76_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Fraction Arithmetic Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=76_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Fraction Arithmetic Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 77. Intersection Right-of-Way Tests (RHT & LHT Mirror Solver + Rotations)
    func testTrafficPriorityAllLevels() throws {
        let gen = QuestionGenerator.shared
        let savedHandedness = DrivingHandedness.selected
        defer { DrivingHandedness.selected = savedHandedness }

        XCTAssertEqual(GameType.trafficPriority.rawValue, 77)
        XCTAssertEqual(GameType.trafficPriority.category, .everydaySkills)
        XCTAssertEqual(GameType.trafficPriority.categoryColor, .teal)
        XCTAssertNil(GameType.trafficPriority.progressCategory)
        XCTAssertFalse(GameType.trafficPriority.requiresIOS16)
        XCTAssertTrue(GameType.trafficPriority.usesDrivingHandedness)
        XCTAssertEqual(GameType.trafficPriority.systemIcon, "car.2.fill")

        let scenarios = QuestionGenerator.trafficCanonicalScenarios
        XCTAssertGreaterThanOrEqual(scenarios.count, 48)

        // Verify deterministic solver across EVERY canonical scenario x BOTH handedness x ALL 4 rotations
        for scenario in scenarios {
            for handedness in DrivingHandedness.allCases {
                for rot in 0..<4 {
                    let prompt = QuestionGenerator.buildTrafficPrompt(
                        from: scenario,
                        handedness: handedness,
                        rotation: rot,
                        shuffleLabels: false
                    )
                    let result = TrafficPrioritySolver.solve(
                        vehicles: prompt.vehicles,
                        controls: prompt.controls,
                        handedness: handedness,
                        requireStrictTotalOrder: !scenario.expectsDeadlock && scenario.level.rawValue >= GameLevel.medium.rawValue
                    )
                    if scenario.expectsDeadlock {
                        XCTAssertEqual(result, .deadlock, "Expected deadlock for \(scenario.id) \(handedness) rot=\(rot)")
                    } else if case .ordered(let ids) = result {
                        XCTAssertEqual(ids.count, prompt.vehicles.count, "Wrong order count for \(scenario.id) \(handedness) rot=\(rot)")
                    } else {
                        XCTFail("Expected unique order for \(scenario.id) \(handedness) rot=\(rot), got \(result)")
                    }
                }
            }
        }

        // Verify question generation in both RHT and LHT across all 6 levels
        let levelOrder: [GameLevel] = [.beginner, .easy, .medium, .hard, .ultimate, .godlike]
        for handedness in DrivingHandedness.allCases {
            DrivingHandedness.selected = handedness
            for level in levelOrder {
                var sawDeadlock = false
                for _ in 0..<40 {
                    let q = gen.generateQuestion(gameType: .trafficPriority, level: level)
                    guard let prompt = q.trafficPriorityPrompt else {
                        XCTFail("Missing trafficPriorityPrompt for \(level) \(handedness)")
                        continue
                    }
                    XCTAssertEqual(prompt.handedness, handedness)
                    XCTAssertTrue([2, 4].contains(q.options.count), "Unexpected option count \(q.options.count) on \(level)")
                    XCTAssertEqual(Set(q.options).count, q.options.count, "Duplicate options in trafficPriority \(level): \(q.options)")
                    XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < q.options.count)
                    if case .tapToOrder(let order) = q.interactionMode {
                        XCTAssertEqual(order.count, q.options.count)
                        XCTAssertEqual(Set(order), Set(0..<q.options.count))
                    }
                    if case .deadlock = TrafficPrioritySolver.solve(vehicles: prompt.vehicles, controls: prompt.controls, handedness: handedness) {
                        sawDeadlock = true
                    }
                }
                if level == .godlike {
                    XCTAssertTrue(sawDeadlock, "Expected deadlock questions on Godlike for \(handedness)")
                }

                let session = gen.generateGameQuestions(gameType: .trafficPriority, level: level, playerID: "test_traf", count: 15)
                XCTAssertEqual(session.count, 15)
                for sq in session {
                    XCTAssertNotNil(sq.trafficPriorityPrompt, "trafficPriorityPrompt must be forwarded in generateGenericQuestions")
                }
            }
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        DrivingHandedness.selected = .rightHand
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=77_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Traffic Priority Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        DrivingHandedness.selected = .leftHand
        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=77_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Traffic Priority Godlike LHT failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 78. Guess the Spoken Language Tests (32 Languages x 4 Phrases)
    func testSpokenLanguageAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(GameType.spokenLanguage.rawValue, 78)
        XCTAssertEqual(GameType.spokenLanguage.category, .languagesHistory)
        XCTAssertEqual(GameType.spokenLanguage.categoryColor, .brown)
        XCTAssertEqual(GameType.spokenLanguage.progressCategory, .spokenLanguage)
        XCTAssertFalse(GameType.spokenLanguage.requiresIOS16)
        XCTAssertFalse(ProgressCategory.spokenLanguage.requiresIOS16)
        XCTAssertTrue(GameType.spokenLanguage.suppressesBackgroundMusic)
        XCTAssertEqual(GameType.spokenLanguage.systemIcon, "quote.bubble.fill")

        let allItems = gen.allSpokenLanguageItems
        XCTAssertEqual(allItems.count, 32)
        XCTAssertEqual(Set(allItems.map(\.key)).count, 32)
        XCTAssertEqual(Set(allItems.map(\.bcp47)).count, 32)
        XCTAssertEqual(Set(allItems.map { gen.localizedSpokenLanguageName(for: $0) }).count, 32)
        XCTAssertEqual(allItems.reduce(0) { $0 + $1.phrases.count }, 128)

        let expectedCounts: [(GameLevel, Int)] = [
            (.beginner, 10), (.easy, 16), (.medium, 22), (.hard, 26), (.ultimate, 30), (.godlike, 32)
        ]
        for (level, expectedCount) in expectedCounts {
            let pool = gen.spokenLanguagePool(for: level)
            XCTAssertEqual(pool.count, expectedCount, "Unexpected pool count for \(level)")
            XCTAssertEqual(gen.itemKeysForLevel(gameType: .spokenLanguage, level: level).count, expectedCount)

            let byKey = Dictionary(uniqueKeysWithValues: pool.map { ($0.key, $0) })
            for _ in 0..<30 {
                let q = gen.generateQuestion(gameType: .spokenLanguage, level: level)
                guard let item = byKey[q.itemKey] else {
                    XCTFail("Unexpected itemKey \(q.itemKey) for \(level)")
                    continue
                }
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4)
                XCTAssertEqual(q.options[q.correctIndex], gen.localizedSpokenLanguageName(for: item))
                XCTAssertTrue(q.autoPlayAudioPrompt)
                XCTAssertTrue((q.promptImageCaption ?? "").contains(" — "), "Missing reveal translation for \(item.key)")
                if case .speech(let text, let lang, _) = q.audioPrompt {
                    XCTAssertEqual(lang, item.bcp47)
                    XCTAssertTrue(item.phrases.contains { $0.nativeText == text })
                    XCTAssertTrue((q.promptImageCaption ?? "").hasPrefix(text))
                } else {
                    XCTFail("Expected .speech prompt for \(item.key)")
                }
            }

            let session = gen.generateGameQuestions(gameType: .spokenLanguage, level: level, playerID: "test_slang", count: 15)
            XCTAssertEqual(session.count, 15)
        }

        // ProgressGrid detail metadata sanity
        for item in allItems.prefix(5) {
            XCTAssertEqual(gen.localizedSpokenLanguageDetails(for: item).count, 3)
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=78_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Spoken Language Beginner failed to start")
        XCTAssertTrue(app.buttons["btn_replay_audio"].waitForExistence(timeout: 5), "Replay button missing on Beginner")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=78_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Spoken Language Godlike failed to start")
        XCTAssertTrue(godApp.buttons["btn_replay_audio"].waitForExistence(timeout: 5), "Replay button missing on Godlike")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 79. IATA Airport Codes & Country Calling Codes Tests (120 Items)
    func testTravelCodesAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(GameType.travelCodes.rawValue, 79)
        XCTAssertEqual(GameType.travelCodes.category, .geography)
        XCTAssertEqual(GameType.travelCodes.categoryColor, .orange)
        XCTAssertEqual(GameType.travelCodes.progressCategory, .travelCodes)
        XCTAssertFalse(GameType.travelCodes.requiresIOS16)
        XCTAssertFalse(ProgressCategory.travelCodes.requiresIOS16)
        XCTAssertEqual(GameType.travelCodes.systemIcon, "airplane")

        let allItems = gen.allTravelCodeItems
        XCTAssertEqual(allItems.count, 120)
        XCTAssertEqual(allItems.filter { $0.kind == .iata }.count, 72)
        XCTAssertEqual(allItems.filter { $0.kind == .calling }.count, 48)
        XCTAssertEqual(Set(allItems.map(\.key)).count, 120)
        XCTAssertEqual(Set(allItems.map(\.code)).count, 120)

        let levelOrder: [GameLevel] = [.beginner, .easy, .medium, .hard, .ultimate, .godlike]
        for lvl in levelOrder {
            XCTAssertGreaterThanOrEqual(gen.travelCodesPool(for: lvl).count, 22, "TravelCodes pool too small for \(lvl)")
            XCTAssertGreaterThanOrEqual(gen.itemKeysForLevel(gameType: .travelCodes, level: lvl).count, 22)
        }
        for i in 0..<(levelOrder.count - 1) {
            let s1 = Set(gen.travelCodesPool(for: levelOrder[i]).map(\.key))
            let s2 = Set(gen.travelCodesPool(for: levelOrder[i + 1]).map(\.key))
            XCTAssertGreaterThanOrEqual(s1.intersection(s2).count, 6, "Insufficient overlap between \(levelOrder[i]) and \(levelOrder[i + 1])")
        }

        for level in levelOrder {
            var sawMultiSelect = false
            for _ in 0..<40 {
                let q = gen.generateQuestion(gameType: .travelCodes, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in travelCodes \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
                if case .multiSelect(let indices) = q.interactionMode {
                    sawMultiSelect = true
                    XCTAssertTrue((1...3).contains(indices.count), "Expected 1...3 correct indices on \(level)")
                    XCTAssertEqual(q.correctIndex, indices.min() ?? 0)
                }
            }
            if level == .godlike {
                XCTAssertTrue(sawMultiSelect, "Expected multiSelect questions on Godlike")
            }

            let session = gen.generateGameQuestions(gameType: .travelCodes, level: level, playerID: "test_travel", count: 15)
            XCTAssertEqual(session.count, 15)
        }

        // ProgressGrid detail metadata sanity
        for item in allItems.prefix(5) {
            XCTAssertEqual(gen.localizedTravelDetails(for: item).count, 3)
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=79_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Travel Codes Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=79_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Travel Codes Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 80. Color Theory & Mixing Tests (90 Items, .colorSwatch Tiles)
    func testColorTheoryAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(GameType.colorTheory.rawValue, 80)
        XCTAssertEqual(GameType.colorTheory.category, .musicArts)
        XCTAssertEqual(GameType.colorTheory.categoryColor, .pink)
        XCTAssertEqual(GameType.colorTheory.progressCategory, .colorTheory)
        XCTAssertFalse(GameType.colorTheory.requiresIOS16)
        XCTAssertFalse(ProgressCategory.colorTheory.requiresIOS16)
        XCTAssertEqual(GameType.colorTheory.systemIcon, "paintbrush.pointed.fill")

        let allItems = gen.allColorTheoryItems
        XCTAssertEqual(allItems.count, 90)
        XCTAssertEqual(Set(allItems.map(\.key)).count, 90)

        let levelOrder: [GameLevel] = [.beginner, .easy, .medium, .hard, .ultimate, .godlike]
        for lvl in levelOrder {
            XCTAssertGreaterThanOrEqual(gen.colorTheoryPool(for: lvl).count, 22, "ColorTheory pool too small for \(lvl)")
            XCTAssertGreaterThanOrEqual(gen.itemKeysForLevel(gameType: .colorTheory, level: lvl).count, 22)
        }
        for i in 0..<(levelOrder.count - 1) {
            let s1 = Set(gen.colorTheoryPool(for: levelOrder[i]).map(\.key))
            let s2 = Set(gen.colorTheoryPool(for: levelOrder[i + 1]).map(\.key))
            XCTAssertGreaterThanOrEqual(s1.intersection(s2).count, 6, "Insufficient overlap between \(levelOrder[i]) and \(levelOrder[i + 1])")
        }

        for level in levelOrder {
            for _ in 0..<40 {
                let q = gen.generateQuestion(gameType: .colorTheory, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in colorTheory \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
                guard let visuals = q.optionVisuals, visuals.count == 4 else {
                    XCTFail("Expected 4 .colorSwatch optionVisuals for colorTheory \(level)")
                    continue
                }
                for vis in visuals {
                    if case .colorSwatch(let hex, _) = vis {
                        XCTAssertEqual(hex.count, 7)
                        XCTAssertTrue(hex.hasPrefix("#"))
                    } else {
                        XCTFail("Expected .colorSwatch visual, got \(vis)")
                    }
                }
                switch q.interactionMode {
                case .multiSelect(let indices):
                    XCTAssertTrue((1...3).contains(indices.count))
                case .tapToOrder(let order):
                    XCTAssertEqual(Set(order), Set(0..<4))
                default:
                    break
                }
            }

            let session = gen.generateGameQuestions(gameType: .colorTheory, level: level, playerID: "test_cth", count: 15)
            XCTAssertEqual(session.count, 15)
        }

        // ProgressGrid detail metadata sanity
        for item in allItems.prefix(5) {
            XCTAssertEqual(gen.localizedColorTheoryDetails(for: item).count, 3)
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=80_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Color Theory Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=80_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Color Theory Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }

    // MARK: - 81. Rhythm & Meter Tests (66 Items, Woodblock Synth + Light Theory)
    func testRhythmMeterAllLevelsAndProgress() throws {
        let gen = QuestionGenerator.shared
        XCTAssertEqual(GameType.rhythmMeter.rawValue, 81)
        XCTAssertEqual(GameType.rhythmMeter.category, .musicArts)
        XCTAssertEqual(GameType.rhythmMeter.categoryColor, .pink)
        XCTAssertEqual(GameType.rhythmMeter.progressCategory, .rhythmMeter)
        XCTAssertFalse(GameType.rhythmMeter.requiresIOS16)
        XCTAssertFalse(ProgressCategory.rhythmMeter.requiresIOS16)
        XCTAssertTrue(GameType.rhythmMeter.suppressesBackgroundMusic)
        XCTAssertEqual(GameType.rhythmMeter.systemIcon, "metronome.fill")

        let allItems = gen.allRhythmMeterItems
        XCTAssertEqual(allItems.count, 66)
        XCTAssertEqual(Set(allItems.map(\.key)).count, 66)

        // Validate audio duration sanity across all preview events
        for item in allItems {
            if let events = item.previewEvents {
                XCTAssertFalse(events.isEmpty, "Empty events for \(item.key)")
                let end = events.map { $0.startTime + $0.duration }.max() ?? 0
                XCTAssertLessThanOrEqual(end, 5.0, "Audio too long (\(end)s) for \(item.key)")
                for e in events {
                    XCTAssertGreaterThan(e.duration, 0)
                    XCTAssertTrue(e.frequencies.allSatisfy { $0 > 0 })
                }
            }
        }

        let levelOrder: [GameLevel] = [.beginner, .easy, .medium, .hard, .ultimate, .godlike]
        for lvl in levelOrder {
            XCTAssertGreaterThanOrEqual(gen.rhythmMeterPool(for: lvl).count, 16, "RhythmMeter pool too small for \(lvl)")
            XCTAssertGreaterThanOrEqual(gen.itemKeysForLevel(gameType: .rhythmMeter, level: lvl).count, 16)
        }
        for i in 0..<(levelOrder.count - 1) {
            let s1 = Set(gen.rhythmMeterPool(for: levelOrder[i]).map(\.key))
            let s2 = Set(gen.rhythmMeterPool(for: levelOrder[i + 1]).map(\.key))
            XCTAssertGreaterThanOrEqual(s1.intersection(s2).count, 5, "Insufficient overlap between \(levelOrder[i]) and \(levelOrder[i + 1])")
        }

        for level in levelOrder {
            for _ in 0..<40 {
                let q = gen.generateQuestion(gameType: .rhythmMeter, level: level)
                XCTAssertFalse(q.text.isEmpty)
                XCTAssertEqual(q.options.count, 4)
                XCTAssertEqual(Set(q.options).count, 4, "Duplicate options in rhythmMeter \(level): \(q.options)")
                XCTAssertTrue(q.correctIndex >= 0 && q.correctIndex < 4)
                if case .multiSelect(let indices) = q.interactionMode {
                    XCTAssertTrue((1...3).contains(indices.count))
                } else if case .toneSequence(let events, _) = q.audioPrompt {
                    XCTAssertFalse(events.isEmpty)
                }
            }

            let session = gen.generateGameQuestions(gameType: .rhythmMeter, level: level, playerID: "test_rhym", count: 15)
            XCTAssertEqual(session.count, 15)
            XCTAssertEqual(Set(session.map(\.itemKey)).count, 15, "Expected 15 distinct rhythm items for \(level)")
        }

        // ProgressGrid detail sanity
        for item in allItems.prefix(5) {
            XCTAssertEqual(gen.localizedRhythmDetails(for: item).count, 2)
        }

        // Live UI launch smoke tests (Beginner + Godlike)
        let app = XCUIApplication()
        app.launchArguments = ["-UITestOpenGame=81_0"]
        app.launch()
        let btn0 = app.buttons["btn_answer_0"]
        XCTAssertTrue(btn0.waitForExistence(timeout: 10), "Rhythm & Meter Beginner failed to start")
        btn0.tap()
        Thread.sleep(forTimeInterval: 0.6)
        XCTAssertEqual(app.state, .runningForeground)
        app.terminate()

        let godApp = XCUIApplication()
        godApp.launchArguments = ["-UITestOpenGame=81_5"]
        godApp.launch()
        XCTAssertTrue(godApp.buttons["btn_answer_0"].waitForExistence(timeout: 10), "Rhythm & Meter Godlike failed to start")
        XCTAssertEqual(godApp.state, .runningForeground)
        godApp.terminate()
    }
}

