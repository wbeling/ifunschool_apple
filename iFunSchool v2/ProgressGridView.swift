import SwiftUI

enum ProgressFilter: String, CaseIterable, Identifiable {
    case all = "Wszystkie"
    case correct = "Poprawne"
    case incorrect = "Błędne"
    case notAsked = "Nieodpytane"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return NSLocalizedString("progress_filter_all", comment: "All")
        case .correct: return NSLocalizedString("progress_filter_correct", comment: "Correct")
        case .incorrect: return NSLocalizedString("progress_filter_incorrect", comment: "Incorrect")
        case .notAsked: return NSLocalizedString("progress_filter_not_asked", comment: "Not asked")
        }
    }

    var systemIcon: String {
        switch self {
        case .all: return "square.grid.2x2.fill"
        case .correct: return "checkmark.circle.fill"
        case .incorrect: return "xmark.circle.fill"
        case .notAsked: return "questionmark.circle.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .all: return .blue
        case .correct: return .green
        case .incorrect: return .red
        case .notAsked: return .gray
        }
    }
}

private struct ProgressStatusCounts {
    let total: Int
    let correct: Int
    let wrong: Int
    let notAsked: Int

    func count(for filter: ProgressFilter) -> Int {
        switch filter {
        case .all: return total
        case .correct: return correct
        case .incorrect: return wrong
        case .notAsked: return notAsked
        }
    }
}

// MARK: - Focusable Grid Cell Button Style (tvOS Focus & Navigation Support)
#if os(tvOS)
struct ProgressGridCellButtonStyle: ButtonStyle {
    let status: ItemStatus
    @Environment(\.isFocused) private var isFocused
    @Environment(\.colorScheme) private var colorScheme

    func makeBody(configuration: Configuration) -> some View {
        let borderColor: Color = isFocused ? (colorScheme == .dark ? .white : .black) : Color.gray.opacity(0.35)
        configuration.label
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 1.0)
            )
            .scaleEffect(isFocused ? 1.04 : (configuration.isPressed ? 0.95 : 1.0))
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
#else
struct ProgressGridCellButtonStyle: ButtonStyle {
    let status: ItemStatus

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(cardBorderColor(for: status), lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }

    private func cardBorderColor(for status: ItemStatus) -> Color {
        switch status {
        case .correct: return Color.green.opacity(0.4)
        case .incorrect: return Color.red.opacity(0.4)
        case .notAsked: return Color.gray.opacity(0.2)
        }
    }
}
#endif

struct ProgressDetailItem: Identifiable {
    let id: String
    let categoryTitle: String
    let status: ItemStatus
    let primaryText: String
    let secondaryText: String
    let badgeText: String?
    let imageAssetName: String?
    let imageIsTemplate: Bool
    let symbolName: String?
    let symbolColor: Color?
    let swatchHex: String?
    let audioPrompt: AudioPrompt?
    var detailItems: [String]? = nil
    var isTrafficSign: Bool = false
}

struct ProgressGridView: View {
    @Binding var selectedCategory: ProgressCategory
    @Binding var selectedFilter: ProgressFilter
    @ObservedObject private var signPackManager = TrafficSignPackManager.shared
    @State private var refreshTrigger: Bool = false
    @State private var selectedDetailItem: ProgressDetailItem? = nil

    private let generator = QuestionGenerator.shared

    #if os(tvOS)
    private let columns = [GridItem(.adaptive(minimum: 160, maximum: 200), spacing: 18)]
    #else
    private let columns = [GridItem(.adaptive(minimum: 120, maximum: 160), spacing: 14)]
    #endif

    init(
        selectedCategory: Binding<ProgressCategory>,
        selectedFilter: Binding<ProgressFilter> = .constant(.all)
    ) {
        self._selectedCategory = selectedCategory
        self._selectedFilter = selectedFilter
    }

    var body: some View {
        let counts = currentCounts
        return Group {
            #if os(tvOS)
            ScrollView {
                VStack(spacing: 0) {
                    VStack(spacing: 12) {
                        categoryChipsBar
                            .focusSection()

                        filterButtonsBar(counts: counts)
                            .focusSection()

                        if selectedCategory == .trafficSigns {
                            trafficSignRegionBar
                                .focusSection()
                        }
                    }
                    .padding(.top, 14)
                    .padding(.bottom, 12)

                    VStack(spacing: 16) {
                        summaryHeaderCard(counts: counts)

                        progressItemsGrid
                            .id("\(selectedCategory.id)_\(selectedFilter.id)_\(signPackManager.selectedRegion.rawValue)")
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            #else
            VStack(spacing: 0) {
                // Category & Filter Selectors
                VStack(spacing: 12) {
                    categoryChipsBar

                    filterButtonsBar(counts: counts)

                    if selectedCategory == .trafficSigns {
                        trafficSignRegionBar
                    }
                }
                .padding(.top, 14)
                .padding(.bottom, 12)

                // Main Content Grid
                ScrollView {
                    VStack(spacing: 16) {
                        summaryHeaderCard(counts: counts)

                        progressItemsGrid
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
                .id("\(selectedCategory.id)_\(selectedFilter.id)_\(signPackManager.selectedRegion.rawValue)")
            }
            #endif
        }
        .background(FunColors.bgColor.ignoresSafeArea())
        .onAppear {
            if !selectedCategory.isAvailableOnCurrentOS {
                selectedCategory = .addition
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("iFunSchoolItemProgressUpdated"))) { _ in
            refreshTrigger.toggle()
        }
        .sheet(item: $selectedDetailItem) { detail in
            ProgressDetailSheetView(item: detail)
        }
    }

    private var progressItemsGrid: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            if selectedCategory == .flags {
                ForEach(filteredFlagsItems, id: \.country) { item in
                    flagGridCell(item: item)
                }
            } else if selectedCategory == .capitals {
                ForEach(filteredCapitalsItems, id: \.country) { item in
                    capitalGridCell(item: item)
                }
            } else if selectedCategory == .elements {
                ForEach(filteredElementsItems, id: \.element.symbol) { item in
                    elementGridCell(item: item)
                }
            } else if selectedCategory == .compounds {
                ForEach(filteredCompoundsItems, id: \.compound.formula) { item in
                    compoundGridCell(item: item)
                }
            } else {
                ForEach(filteredMathItems, id: \.key) { item in
                    mathGridCell(item: item)
                }
            }
        }
    }

    // MARK: - Category Chips Bar
    private var categoryChipsBar: some View {
        ScrollViewReader { scrollProxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ProgressCategory.availableCases) { cat in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedCategory = cat
                                scrollProxy.scrollTo(cat, anchor: .center)
                            }
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: categoryIcon(for: cat))
                                    .font(.subheadline)
                                Text(cat.title)
                                    .font(.subheadline.bold())
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(selectedCategory == cat ? FunColors.chalkboardGreen : Color.secondary.opacity(0.12))
                            .foregroundColor(selectedCategory == cat ? .white : .primary)
                            .cornerRadius(20)
                        }
                        .buttonStyle(FunActionButtonStyle())
                        .id(cat)
                        .accessibilityIdentifier("progress_cat_\(cat.rawValue)")
                    }
                }
                .padding(.horizontal, 24)
            }
            .onAppear {
                scrollProxy.scrollTo(selectedCategory, anchor: .center)
                DispatchQueue.main.async {
                    scrollProxy.scrollTo(selectedCategory, anchor: .center)
                }
            }
            .onChange(of: selectedCategory) { newCategory in
                withAnimation(.easeInOut(duration: 0.2)) {
                    scrollProxy.scrollTo(newCategory, anchor: .center)
                }
            }
        }
    }

    private func categoryIcon(for category: ProgressCategory) -> String {
        switch category {
        case .addition: return "plus.circle.fill"
        case .subtraction: return "minus.circle.fill"
        case .multiplication: return "multiply.circle.fill"
        case .division: return "divide.circle.fill"
        case .flags: return "flag.fill"
        case .capitals: return "building.2.fill"
        case .elements: return "atom"
        case .compounds: return "testtube.2"
        case .romanNumerals: return "building.columns.fill"
        case .powersRoots: return "x.squareroot"
        case .fractions: return "percent"
        case .unitConversions: return "ruler.fill"
        case .binaryNumbers: return "cpu.fill"
        case .worldCurrencies: return "banknote.fill"
        case .greekAlphabet: return "sum"
        case .physicsFormulas: return "bolt.fill"
        case .primesDivisibility: return "number.square.fill"
        case .geometry: return "triangle.fill"
        case .astronomy: return "moon.stars.fill"
        case .analogClock: return "clock.fill"
        case .musicNotation: return "music.note"
        case .trafficSigns: return "signpost.right.fill"
        case .countrySilhouettes: return "map.fill"
        case .countryBorders: return "globe"
        case .primeSieve: return "circle.grid.3x3.fill"
        case .elementFamilies: return "circle.hexagongrid.fill"
        case .colorMatching: return "eyedropper.halffull"
        case .sortNumbers: return "arrow.up.arrow.down.circle.fill"
        case .scienceSequences: return "sun.max.fill"
        case .historicalTimelines: return "scroll.fill"
        case .earTraining: return "ear.fill"
        case .audioMorse: return "dot.radiowaves.left.and.right"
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
        case .weatherCompass: return "safari.fill"
        case .safetySymbols: return "exclamationmark.triangle.fill"
        case .csFundamentals: return "server.rack"
        case .worldPeaks:
            if #available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *) {
                return "mountain.2.fill"
            }
            return "globe.americas.fill"
        case .rangesDeserts: return "sun.dust.fill"
        case .musicalInstruments: return "guitars.fill"
        case .englishSpelling: return "textformat.abc"
        case .spokenLanguage: return "quote.bubble.fill"
        case .travelCodes: return "airplane"
        case .colorTheory: return "paintbrush.pointed.fill"
        case .rhythmMeter: return "metronome.fill"
        }
    }

    // MARK: - Data Computations
    struct FlagProgressItem {
        let country: String
        let localizedName: String
        let flagAssetName: String
        let status: ItemStatus
    }

    struct CapitalProgressItem {
        let country: String
        let localizedCountryName: String
        let localizedCapitalName: String
        let status: ItemStatus
    }

    struct ElementProgressItem {
        let element: ElementInfo
        let atomicNumber: Int
        let localizedName: String
        let status: ItemStatus
    }

    struct CompoundProgressItem {
        let compound: CompoundInfo
        let indexNumber: Int
        let localizedName: String
        let status: ItemStatus
    }

    struct MathProgressItem {
        let key: String
        let expression: String
        let resultStr: String
        let status: ItemStatus
        var symbolName: String? = nil
        var symbolColor: Color? = nil
        var imageAssetName: String? = nil
        var imageIsTemplate: Bool = false
        var swatchHex: String? = nil
        var hideEqualsPrefix: Bool = false
        var audioPrompt: AudioPrompt? = nil
        var detailItems: [String]? = nil
        var detailImageAssetName: String? = nil
        var detailSubtitle: String? = nil
    }

    private var allFlagsItems: [FlagProgressItem] {
        _ = refreshTrigger
        return generator.allCountries.map { rawCountry in
            let itemKey = "country_\(rawCountry)"
            let status = ItemProgressTracker.shared.getStatus(for: itemKey)
            let localized = generator.localizedCountryName(for: rawCountry)
            let flagAsset = rawCountry.replacingOccurrences(of: " ", with: "_")
            return FlagProgressItem(country: rawCountry, localizedName: localized, flagAssetName: flagAsset, status: status)
        }
    }

    private var filteredFlagsItems: [FlagProgressItem] {
        switch selectedFilter {
        case .all: return allFlagsItems
        case .correct: return allFlagsItems.filter { $0.status == .correct }
        case .incorrect: return allFlagsItems.filter { $0.status == .incorrect }
        case .notAsked: return allFlagsItems.filter { $0.status == .notAsked }
        }
    }

    private var allCapitalsItems: [CapitalProgressItem] {
        _ = refreshTrigger
        return generator.allCountries.map { rawCountry in
            let capital = generator.capitalCity(for: rawCountry)
            let itemKey = "city_\(capital)"
            let status = ItemProgressTracker.shared.getStatus(for: itemKey)
            let localizedCountry = generator.localizedCountryName(for: rawCountry)
            let localizedCapital = generator.localizedCityName(for: capital)
            return CapitalProgressItem(
                country: rawCountry,
                localizedCountryName: localizedCountry,
                localizedCapitalName: localizedCapital,
                status: status
            )
        }
    }

    private var filteredCapitalsItems: [CapitalProgressItem] {
        switch selectedFilter {
        case .all: return allCapitalsItems
        case .correct: return allCapitalsItems.filter { $0.status == .correct }
        case .incorrect: return allCapitalsItems.filter { $0.status == .incorrect }
        case .notAsked: return allCapitalsItems.filter { $0.status == .notAsked }
        }
    }

    private var allElementsItems: [ElementProgressItem] {
        _ = refreshTrigger
        return generator.allElements.enumerated().map { index, elem in
            let itemKey = "chem_\(elem.symbol)"
            let status = ItemProgressTracker.shared.getStatus(for: itemKey)
            let localized = generator.localizedElementName(for: elem.name)
            return ElementProgressItem(element: elem, atomicNumber: index + 1, localizedName: localized, status: status)
        }
    }

    private var filteredElementsItems: [ElementProgressItem] {
        switch selectedFilter {
        case .all: return allElementsItems
        case .correct: return allElementsItems.filter { $0.status == .correct }
        case .incorrect: return allElementsItems.filter { $0.status == .incorrect }
        case .notAsked: return allElementsItems.filter { $0.status == .notAsked }
        }
    }

    private var allCompoundsItems: [CompoundProgressItem] {
        _ = refreshTrigger
        let dict = ItemProgressTracker.shared.getProgressDict()
        return generator.allCompounds.enumerated().map { index, comp in
            let itemKey = "comp_\(comp.formula)"
            let status = dict[itemKey]?.status ?? .notAsked
            let localized = generator.localizedCompoundName(for: comp)
            return CompoundProgressItem(compound: comp, indexNumber: index + 1, localizedName: localized, status: status)
        }
    }

    private var filteredCompoundsItems: [CompoundProgressItem] {
        switch selectedFilter {
        case .all: return allCompoundsItems
        case .correct: return allCompoundsItems.filter { $0.status == .correct }
        case .incorrect: return allCompoundsItems.filter { $0.status == .incorrect }
        case .notAsked: return allCompoundsItems.filter { $0.status == .notAsked }
        }
    }

    private var currentMathItems: [MathProgressItem] {
        _ = refreshTrigger
        let dict = ItemProgressTracker.shared.getProgressDict()

        if selectedCategory == .romanNumerals {
            return generator.allTrackableRomanNumbers.map { num in
                let key = "roman_\(num)"
                let status = dict[key]?.status ?? .notAsked
                return MathProgressItem(key: key, expression: "\(num)", resultStr: generator.toRoman(num), status: status)
            }
        } else if selectedCategory == .powersRoots {
            return generator.allPowerRootItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(key: item.key, expression: item.expression, resultStr: item.answer, status: status)
            }
        } else if selectedCategory == .fractions {
            return generator.allFractionItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(key: item.key, expression: item.expression, resultStr: item.answer, status: status)
            }
        } else if selectedCategory == .unitConversions {
            return generator.allUnitConversionItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(key: item.key, expression: item.expression, resultStr: item.answer, status: status)
            }
        } else if selectedCategory == .binaryNumbers {
            return generator.allBinaryNumberItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(key: item.key, expression: item.expression, resultStr: item.answer, status: status)
            }
        } else if selectedCategory == .worldCurrencies {
            return generator.allCurrencies.map { item in
                let key = "curr_\(item.iso)"
                let status = dict[key]?.status ?? .notAsked
                return MathProgressItem(key: key, expression: item.iso, resultStr: "\(generator.localizedCurrencyName(for: item)) (\(item.symbol))", status: status)
            }
        } else if selectedCategory == .greekAlphabet {
            return generator.allGreekSymbolItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(key: item.key, expression: item.symbol, resultStr: generator.localizedGreekName(for: item), status: status)
            }
        } else if selectedCategory == .physicsFormulas {
            return generator.allPhysicsItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(key: item.key, expression: item.expression, resultStr: generator.localizedPhysicsAnswer(for: item), status: status)
            }
        } else if selectedCategory == .primesDivisibility {
            return generator.allPrimeDivisibilityItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(key: item.key, expression: item.expression, resultStr: item.answer, status: status)
            }
        } else if selectedCategory == .geometry {
            return generator.allGeometryItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.expression,
                    resultStr: generator.localizedGeometryAnswer(for: item),
                    status: status,
                    symbolName: item.symbolName,
                    symbolColor: item.symbolColorName.map { progressSymbolColor(from: $0) }
                )
            }
        } else if selectedCategory == .astronomy {
            return generator.allAstronomyItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.expression,
                    resultStr: generator.localizedAstronomyAnswer(for: item),
                    status: status,
                    symbolName: item.symbolName,
                    symbolColor: item.symbolColorName.map { progressSymbolColor(from: $0) }
                )
            }
        } else if selectedCategory == .analogClock {
            return generator.allAnalogClockItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                let desc = item.offsetMinutes != 0
                    ? "\(item.formattedShownTime) \(item.caption ?? "")"
                    : item.formattedShownTime
                return MathProgressItem(
                    key: item.key,
                    expression: desc,
                    resultStr: item.formattedAnswer,
                    status: status,
                    imageAssetName: item.assetName
                )
            }
        } else if selectedCategory == .musicNotation {
            return generator.allMusicNotationItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.key,
                    resultStr: generator.localizedMusicAnswer(for: item),
                    status: status,
                    imageAssetName: item.assetName
                )
            }
        } else if selectedCategory == .trafficSigns {
            return generator.trafficSignItems(for: signPackManager.selectedRegion).map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.key,
                    resultStr: generator.localizedTrafficSignAnswer(for: item),
                    status: status,
                    imageAssetName: item.assetName
                )
            }
        } else if selectedCategory == .countrySilhouettes {
            return generator.allCountrySilhouetteItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.countryName,
                    resultStr: generator.localizedCountryName(for: item.countryName),
                    status: status,
                    imageAssetName: item.assetName,
                    imageIsTemplate: true
                )
            }
        } else if selectedCategory == .countryBorders {
            return generator.allCountryBorderItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                let localizedNeighbors = item.neighbors.map { generator.localizedCountryName(for: $0) }
                let preview = localizedNeighbors.prefix(2).joined(separator: ", ")
                let borderSummary = localizedNeighbors.count > 2
                    ? "\(preview) +\(localizedNeighbors.count - 2)"
                    : preview
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedCountryName(for: item.country),
                    resultStr: borderSummary,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: localizedNeighbors
                )
            }
        } else if selectedCategory == .primeSieve {
            return generator.allPrimeSieveItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.expression,
                    resultStr: item.summaryAnswer,
                    status: status
                )
            }
        } else if selectedCategory == .elementFamilies {
            return generator.allElementFamilyItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                let sample = Array(item.matchingSymbols.sorted().prefix(3)).joined(separator: ", ")
                return MathProgressItem(
                    key: item.key,
                    expression: item.expression,
                    resultStr: sample,
                    status: status
                )
            }
        } else if selectedCategory == .colorMatching {
            return generator.allColorMatchingItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.hex,
                    resultStr: generator.localizedColorShortName(for: item),
                    status: status,
                    swatchHex: item.hex
                )
            }
        } else if selectedCategory == .sortNumbers {
            return generator.allSortNumberItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.expression,
                    resultStr: item.summaryAnswer,
                    status: status
                )
            }
        } else if selectedCategory == .scienceSequences {
            let lang = generator.currentPreferredLanguageCode()
            return generator.allScienceSequenceItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                let title = item.titles[lang] ?? item.titles["en"] ?? item.expression
                let localizedSteps = item.steps.map { $0[lang] ?? $0["en"] ?? "" }
                let summary = localizedSteps.count >= 2 ? "\(localizedSteps.first!) → \(localizedSteps.last!)" : item.summaryAnswer
                let numberedSteps = localizedSteps.enumerated().map { "\($0.offset + 1). \($0.element)" }
                return MathProgressItem(
                    key: item.key,
                    expression: title,
                    resultStr: summary,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: numberedSteps
                )
            }
        } else if selectedCategory == .historicalTimelines {
            let lang = generator.currentPreferredLanguageCode()
            return generator.allHistoricalTimelineItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                let title = item.titles[lang] ?? item.titles["en"] ?? item.expression
                let summary: String
                if let firstEvent = item.events.first, let lastEvent = item.events.last {
                    summary = "\(formatEraYear(firstEvent.year, lang: lang)) → \(formatEraYear(lastEvent.year, lang: lang))"
                } else {
                    summary = item.summaryAnswer
                }
                let numberedEvents = item.events.enumerated().map { idx, ev in
                    "\(idx + 1). \(formatEraYear(ev.year, lang: lang)) — \(ev.titles[lang] ?? ev.titles["en"] ?? "")"
                }
                return MathProgressItem(
                    key: item.key,
                    expression: title,
                    resultStr: summary,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: numberedEvents
                )
            }
        } else if selectedCategory == .earTraining {
            return generator.allEarTrainingItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.expression,
                    resultStr: generator.localizedEarAnswer(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    audioPrompt: .toneSequence(events: item.events, visualHint: nil)
                )
            }
        } else if selectedCategory == .audioMorse {
            return generator.allAudioMorseItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.decoded,
                    resultStr: item.morseCode,
                    status: status,
                    hideEqualsPrefix: true,
                    audioPrompt: .morse(code: item.morseCode, unitDuration: item.unitDuration, frequency: 700.0)
                )
            }
        } else if selectedCategory == .irregularVerbs {
            return generator.allIrregularVerbItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.v1,
                    resultStr: item.displayForms,
                    status: status,
                    hideEqualsPrefix: true
                )
            }
        } else if selectedCategory == .worldRivers || selectedCategory == .riverShapes {
            let isShapes = (selectedCategory == .riverShapes)
            return generator.allRiverItems.map { river in
                let itemKey = isShapes ? river.shapeKey : river.key
                let status = dict[itemKey]?.status ?? .notAsked
                let riverName = generator.localizedRiverName(for: river)
                let mouthName = generator.localizedRiverMouth(for: river)
                let regionName = generator.localizedRiverRegion(for: river.region)
                let lengthText = String(format: NSLocalizedString("river_length_format", comment: "~%d km"), river.lengthKm)
                let localizedCountries = river.countries.map { generator.localizedCountryName(for: $0) }
                let tributaries = generator.localizedTributaryNames(for: river)

                var details: [String] = []
                if river.isSourceUnambiguous {
                    details.append(String(
                        format: NSLocalizedString("river_detail_source", comment: "Starts in: %@"),
                        generator.localizedCountryName(for: river.sourceCountry)
                    ))
                } else {
                    details.append(String(
                        format: NSLocalizedString("river_detail_source_approx", comment: "Headwaters: %@"),
                        generator.localizedCountryName(for: river.sourceCountry)
                    ))
                }
                details.append(String(
                    format: NSLocalizedString("river_detail_mouth", comment: "Flows into: %@"),
                    mouthName
                ))
                details.append(String(
                    format: NSLocalizedString("river_detail_countries", comment: "Countries (%d): %@"),
                    river.countries.count,
                    localizedCountries.joined(separator: ", ")
                ))
                if !tributaries.isEmpty {
                    details.append(String(
                        format: NSLocalizedString("river_detail_tributaries", comment: "Major tributaries: %@"),
                        tributaries.joined(separator: ", ")
                    ))
                }

                return MathProgressItem(
                    key: itemKey,
                    expression: riverName,
                    resultStr: isShapes ? riverName : mouthName,
                    status: status,
                    imageAssetName: isShapes ? river.shapeAssetName : nil,
                    imageIsTemplate: false,
                    hideEqualsPrefix: true,
                    detailItems: details,
                    detailImageAssetName: river.shapeAssetName,
                    detailSubtitle: "\(regionName) · \(lengthText)"
                )
            }
        } else if selectedCategory == .seasCountries {
            return generator.allSeaItems.map { sea in
                let status = dict[sea.key]?.status ?? .notAsked
                let seaName = generator.localizedSeaName(for: sea)
                let regionName = generator.localizedSeaRegion(for: sea.region)
                let localizedCountries = sea.coastalCountries.map { generator.localizedCountryName(for: $0) }
                let preview = localizedCountries.prefix(2).joined(separator: ", ")
                let summary = localizedCountries.count > 2
                    ? "\(preview) +\(localizedCountries.count - 2)"
                    : preview
                let details = [
                    String(
                        format: NSLocalizedString("sea_detail_countries", comment: "Coastal countries (%d): %@"),
                        localizedCountries.count,
                        localizedCountries.joined(separator: ", ")
                    )
                ]
                return MathProgressItem(
                    key: sea.key,
                    expression: seaName,
                    resultStr: summary,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: details,
                    detailSubtitle: regionName
                )
            }
        } else if selectedCategory == .animalKingdom {
            return generator.allAnimalItems.map { animal in
                let status = dict[animal.key]?.status ?? .notAsked
                let animalName = generator.localizedAnimalName(for: animal)
                let className = generator.localizedAnimalClass(for: animal.animalClass)
                return MathProgressItem(
                    key: animal.key,
                    expression: animalName,
                    resultStr: className,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedAnimalDetails(for: animal),
                    detailSubtitle: className
                )
            }
        } else if selectedCategory == .humanAnatomy {
            return generator.allAnatomyItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                let name = generator.localizedAnatomyName(for: item)
                let systemName = generator.localizedBodySystem(for: item.system)
                return MathProgressItem(
                    key: item.key,
                    expression: name,
                    resultStr: systemName,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedAnatomyDetails(for: item),
                    detailSubtitle: systemName
                )
            }
        } else if selectedCategory == .foodChains {
            return generator.allFoodChainItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                let title = generator.localizedFoodChainTitle(for: item)
                let steps = generator.localizedFoodChainSteps(for: item)
                let summary = steps.count >= 2 ? "\(steps.first!) → \(steps.last!)" : ""
                let numberedSteps = steps.enumerated().map { "\($0.offset + 1). \($0.element)" }
                return MathProgressItem(
                    key: item.key,
                    expression: title,
                    resultStr: summary,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: numberedSteps,
                    detailSubtitle: generator.localizedBioTag(for: item.tag)
                )
            }
        } else if selectedCategory == .cellGenetics {
            return generator.allCellGeneticsItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                let title = generator.localizedCellExpression(for: item)
                let summary = generator.localizedCellSummary(for: item)
                return MathProgressItem(
                    key: item.key,
                    expression: title,
                    resultStr: summary,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedCellDetails(for: item),
                    detailSubtitle: generator.localizedCellTopic(for: item.topic)
                )
            }
        } else if selectedCategory == .plantsTrees {
            return generator.allPlantItems.map { plant in
                let status = dict[plant.key]?.status ?? .notAsked
                let name = generator.localizedPlantName(for: plant)
                let groupName = generator.localizedPlantGroup(for: plant.group)
                return MathProgressItem(
                    key: plant.key,
                    expression: name,
                    resultStr: groupName,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedPlantDetails(for: plant),
                    detailSubtitle: generator.localizedPlantClade(for: plant.clade)
                )
            }
        } else if selectedCategory == .wordRelations {
            return generator.allWordRelationItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.expression,
                    resultStr: item.summaryAnswer,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedWordRelationDetails(for: item),
                    detailSubtitle: generator.localizedWordRelationKind(for: item.kind)
                )
            }
        } else if selectedCategory == .partsOfSpeech {
            return generator.allGrammarItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.expression,
                    resultStr: generator.localizedGrammarSummary(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedGrammarDetails(for: item),
                    detailSubtitle: generator.localizedGrammarKind(for: item.kind)
                )
            }
        } else if selectedCategory == .wordRoots {
            return generator.allWordRootItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.rootDisplay,
                    resultStr: generator.localizedRootMeaning(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedRootDetails(for: item),
                    detailSubtitle: generator.localizedRootOrigin(for: item.origin)
                )
            }
        } else if selectedCategory == .writingSystems {
            return generator.allWritingSystemItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedWritingExpression(for: item),
                    resultStr: generator.localizedWritingSummary(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedWritingDetails(for: item),
                    detailSubtitle: generator.localizedWritingTopic(for: item.topic)
                )
            }
        } else if selectedCategory == .inventions {
            return generator.allInventionItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedInventionName(for: item),
                    resultStr: item.yearLabel,
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedInventionDetails(for: item),
                    detailSubtitle: generator.localizedInventionField(for: item.field)
                )
            }
        } else if selectedCategory == .worldLandmarks {
            return generator.allLandmarkItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedLandmarkName(for: item),
                    resultStr: generator.localizedCountryName(for: item.country),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedLandmarkDetails(for: item),
                    detailSubtitle: generator.localizedLandmarkKind(for: item.kind)
                )
            }
        } else if selectedCategory == .worldMythology {
            return generator.allMythItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedMythName(for: item),
                    resultStr: generator.localizedMythPantheon(for: item.pantheon),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedMythDetails(for: item),
                    detailSubtitle: generator.localizedMythArchetype(for: item.archetype)
                )
            }
        } else if selectedCategory == .booksArt {
            return generator.allCultureItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedCultureTitle(for: item),
                    resultStr: generator.localizedCultureCreator(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedCultureDetails(for: item),
                    detailSubtitle: generator.localizedCultureMedium(for: item.medium)
                )
            }
        } else if selectedCategory == .weatherCompass {
            return generator.allWeatherNavItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedWeatherNavTerm(for: item),
                    resultStr: generator.localizedWeatherNavClue(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedWeatherNavDetails(for: item),
                    detailSubtitle: generator.localizedWeatherNavTopic(for: item.topic)
                )
            }
        } else if selectedCategory == .safetySymbols {
            return generator.allSafetySymbolItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: "",
                    resultStr: generator.localizedSafetyName(for: item),
                    status: status,
                    symbolName: item.kind.rawValue,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedSafetyDetails(for: item),
                    detailSubtitle: generator.localizedSafetyFamily(item.family)
                )
            }
        } else if selectedCategory == .csFundamentals {
            return generator.allCSFundamentalItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.token,
                    resultStr: generator.localizedCSAnswer(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedCSDetails(for: item),
                    detailSubtitle: generator.localizedCSTopic(item.topic)
                )
            }
        } else if selectedCategory == .worldPeaks {
            return generator.allWorldPeakItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedPeakName(for: item),
                    resultStr: "\(item.elevationM) m",
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedPeakDetails(for: item),
                    detailSubtitle: generator.localizedPeakRegion(for: item)
                )
            }
        } else if selectedCategory == .rangesDeserts {
            return generator.allRangeDesertItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedRangeDesertName(for: item),
                    resultStr: generator.localizedRangeDesertRegion(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedRangeDesertDetails(for: item),
                    detailSubtitle: generator.localizedLandformKind(item.kind)
                )
            }
        } else if selectedCategory == .musicalInstruments {
            return generator.allMusicalInstrumentItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedInstrumentName(for: item),
                    resultStr: generator.localizedInstrumentFamily(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedInstrumentDetails(for: item),
                    detailSubtitle: generator.localizedInstrumentFamily(for: item)
                )
            }
        } else if selectedCategory == .englishSpelling {
            return generator.allEnglishSpellingItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.fullWord,
                    resultStr: item.gappedWord,
                    status: status,
                    hideEqualsPrefix: true,
                    audioPrompt: .speech(text: item.fullWord, languageCode: "en-US", rate: 0.44),
                    detailItems: generator.localizedSpellingDetails(for: item),
                    detailSubtitle: generator.localizedSpellingPattern(item.pattern)
                )
            }
        } else if selectedCategory == .spokenLanguage {
            return generator.allSpokenLanguageItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                let greeting = item.phrases.first?.nativeText ?? ""
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedSpokenLanguageName(for: item),
                    resultStr: greeting,
                    status: status,
                    hideEqualsPrefix: true,
                    audioPrompt: .speech(text: greeting, languageCode: item.bcp47, rate: 0.46),
                    detailItems: generator.localizedSpokenLanguageDetails(for: item),
                    detailSubtitle: generator.localizedSpokenLanguageFamily(item.family)
                )
            }
        } else if selectedCategory == .travelCodes {
            return generator.allTravelCodeItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: item.isolatedCode,
                    resultStr: generator.localizedTravelPlace(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedTravelDetails(for: item),
                    detailSubtitle: generator.localizedTravelKind(item.kind)
                )
            }
        } else if selectedCategory == .colorTheory {
            return generator.allColorTheoryItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                return MathProgressItem(
                    key: item.key,
                    expression: generator.localizedColorTheoryTitle(for: item),
                    resultStr: generator.localizedColorTheoryAnswer(for: item),
                    status: status,
                    swatchHex: item.swatchHex,
                    hideEqualsPrefix: true,
                    detailItems: generator.localizedColorTheoryDetails(for: item),
                    detailSubtitle: generator.localizedColorTheoryTopic(item.topic)
                )
            }
        } else if selectedCategory == .rhythmMeter {
            return generator.allRhythmMeterItems.map { item in
                let status = dict[item.key]?.status ?? .notAsked
                let audio: AudioPrompt? = item.previewEvents.map { .toneSequence(events: $0, visualHint: item.badge) }
                return MathProgressItem(
                    key: item.key,
                    expression: item.badge,
                    resultStr: generator.localizedRhythmSummary(for: item),
                    status: status,
                    hideEqualsPrefix: true,
                    audioPrompt: audio,
                    detailItems: generator.localizedRhythmDetails(for: item),
                    detailSubtitle: generator.localizedRhythmTopic(item.topic)
                )
            }
        }

        let keys: [String]
        switch selectedCategory {
        case .addition:
            keys = generator.itemKeysForLevel(gameType: .addition, level: .easy)
        case .subtraction:
            keys = generator.itemKeysForLevel(gameType: .subtraction, level: .easy)
        case .multiplication:
            keys = generator.itemKeysForLevel(gameType: .multiplication, level: .easy)
        case .division:
            keys = generator.itemKeysForLevel(gameType: .division, level: .easy)
        default:
            keys = []
        }

        return keys.map { key in
            let status = dict[key]?.status ?? .notAsked
            let parts = key.split(separator: "_")
            if parts.count >= 4, let a = Int(parts[2]), let b = Int(parts[3]) {
                let expr: String
                let res: String
                switch selectedCategory {
                case .addition:
                    expr = "\(a) + \(b)"
                    res = "\(a + b)"
                case .subtraction:
                    expr = "\(a) - \(b)"
                    res = "\(a - b)"
                case .multiplication:
                    expr = "\(a) × \(b)"
                    res = "\(a * b)"
                case .division:
                    expr = "\(a) ÷ \(b)"
                    res = "\(a / b)"
                default:
                    expr = "\(a) + \(b)"
                    res = "\(a + b)"
                }
                return MathProgressItem(key: key, expression: expr, resultStr: res, status: status)
            } else {
                return MathProgressItem(key: key, expression: key, resultStr: "", status: status)
            }
        }
    }

    private var filteredMathItems: [MathProgressItem] {
        switch selectedFilter {
        case .all: return currentMathItems
        case .correct: return currentMathItems.filter { $0.status == .correct }
        case .incorrect: return currentMathItems.filter { $0.status == .incorrect }
        case .notAsked: return currentMathItems.filter { $0.status == .notAsked }
        }
    }

    // MARK: - Counts & Filter Bar
    private var currentCounts: ProgressStatusCounts {
        if selectedCategory == .flags {
            let items = allFlagsItems
            return ProgressStatusCounts(
                total: items.count,
                correct: items.filter { $0.status == .correct }.count,
                wrong: items.filter { $0.status == .incorrect }.count,
                notAsked: items.filter { $0.status == .notAsked }.count
            )
        } else if selectedCategory == .capitals {
            let items = allCapitalsItems
            return ProgressStatusCounts(
                total: items.count,
                correct: items.filter { $0.status == .correct }.count,
                wrong: items.filter { $0.status == .incorrect }.count,
                notAsked: items.filter { $0.status == .notAsked }.count
            )
        } else if selectedCategory == .elements {
            let items = allElementsItems
            return ProgressStatusCounts(
                total: items.count,
                correct: items.filter { $0.status == .correct }.count,
                wrong: items.filter { $0.status == .incorrect }.count,
                notAsked: items.filter { $0.status == .notAsked }.count
            )
        } else if selectedCategory == .compounds {
            let items = allCompoundsItems
            return ProgressStatusCounts(
                total: items.count,
                correct: items.filter { $0.status == .correct }.count,
                wrong: items.filter { $0.status == .incorrect }.count,
                notAsked: items.filter { $0.status == .notAsked }.count
            )
        } else {
            let items = currentMathItems
            return ProgressStatusCounts(
                total: items.count,
                correct: items.filter { $0.status == .correct }.count,
                wrong: items.filter { $0.status == .incorrect }.count,
                notAsked: items.filter { $0.status == .notAsked }.count
            )
        }
    }

    private func filterButtonsBar(counts: ProgressStatusCounts) -> some View {
        #if os(tvOS)
        let spacing: CGFloat = 14
        let cornerRadius: CGFloat = 14
        let verticalPadding: CGFloat = 10
        let horizontalPadding: CGFloat = 10
        let iconFont: Font = .callout
        let countFont: Font = .callout.bold()
        let titleFont: Font = .caption.weight(.semibold)
        #else
        let spacing: CGFloat = 8
        let cornerRadius: CGFloat = 12
        let verticalPadding: CGFloat = 8
        let horizontalPadding: CGFloat = 4
        let iconFont: Font = .subheadline
        let countFont: Font = .subheadline.bold()
        let titleFont: Font = .caption2.weight(.semibold)
        #endif

        return HStack(spacing: spacing) {
            ForEach(ProgressFilter.allCases) { filter in
                let isSelected = (selectedFilter == filter)
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedFilter = filter
                    }
                }) {
                    VStack(spacing: 3) {
                        HStack(spacing: 4) {
                            Image(systemName: filter.systemIcon)
                                .font(iconFont)
                                .foregroundColor(isSelected ? .white : filter.accentColor)
                            Text("\(counts.count(for: filter))")
                                .font(countFont)
                                .monospacedDigit()
                                .foregroundColor(isSelected ? .white : .primary)
                        }

                        Text(filter.title)
                            .font(titleFont)
                            .foregroundColor(isSelected ? .white.opacity(0.92) : .secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    .padding(.vertical, verticalPadding)
                    .padding(.horizontal, horizontalPadding)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(isSelected ? filter.accentColor : filter.accentColor.opacity(0.12))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(isSelected ? filter.accentColor : filter.accentColor.opacity(0.28), lineWidth: 1)
                    )
                }
                .buttonStyle(FunActionButtonStyle(cornerRadius: cornerRadius))
                .accessibilityIdentifier("progress_filter_\(filter.rawValue)")
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Summary Card
    private func summaryHeaderCard(counts: ProgressStatusCounts) -> some View {
        let total = counts.total
        let correctCount = counts.correct
        let percent = total > 0 ? Int((Double(correctCount) / Double(total)) * 100.0) : 0

        return VStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(NSLocalizedString("progress_summary_total", comment: "Mastered")): \(correctCount) / \(total) (\(percent)%)")
                    .font(.headline.bold())
                    .foregroundColor(.primary)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.secondary.opacity(0.2))
                        Capsule().fill(Color.green)
                            .frame(width: geo.size.width * CGFloat(correctCount) / CGFloat(max(1, total)))
                    }
                }
                .frame(height: 8)
            }

            HStack(spacing: 4) {
                Image(systemName: "magnifyingglass")
                    .font(.caption2)
                Text(NSLocalizedString("progress_tap_to_zoom", comment: "Tap any item to inspect"))
                    .font(.caption2)
            }
            .foregroundColor(.secondary)
        }
        .padding(14)
        .background(Color.secondary.opacity(0.12))
        .cornerRadius(12)
    }

    // MARK: - Flag Grid Cell
    private func flagGridCell(item: FlagProgressItem) -> some View {
        Button(action: {
            selectedDetailItem = ProgressDetailItem(
                id: "flag_\(item.country)",
                categoryTitle: ProgressCategory.flags.title,
                status: item.status,
                primaryText: item.localizedName,
                secondaryText: "",
                badgeText: nil,
                imageAssetName: item.flagAssetName,
                imageIsTemplate: false,
                symbolName: nil,
                symbolColor: nil,
                swatchHex: nil,
                audioPrompt: nil
            )
        }) {
            VStack(spacing: 6) {
                ZStack(alignment: .topTrailing) {
                    Image(item.flagAssetName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 48)
                        .cornerRadius(6)
                        .shadow(color: .black.opacity(0.15), radius: 3, x: 0, y: 2)

                    statusIndicator(status: item.status)
                        .offset(x: 6, y: -6)
                }

                Text(item.localizedName)
                    .font(.caption.weight(.medium))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                    .frame(height: 32)
            }
            .padding(10)
            .background(cardBackgroundColor(for: item.status))
            .cornerRadius(12)
        }
        .buttonStyle(ProgressGridCellButtonStyle(status: item.status))
    }

    // MARK: - Capital Grid Cell
    private func capitalGridCell(item: CapitalProgressItem) -> some View {
        Button(action: {
            selectedDetailItem = ProgressDetailItem(
                id: "cap_\(item.country)",
                categoryTitle: ProgressCategory.capitals.title,
                status: item.status,
                primaryText: item.localizedCapitalName,
                secondaryText: item.localizedCountryName,
                badgeText: nil,
                imageAssetName: nil,
                imageIsTemplate: false,
                symbolName: "building.2.fill",
                symbolColor: .orange,
                swatchHex: nil,
                audioPrompt: nil
            )
        }) {
            VStack(spacing: 4) {
                HStack {
                    Image(systemName: "building.2.fill")
                        .font(.caption2)
                        .foregroundColor(.orange)
                    Spacer()
                    statusIndicator(status: item.status)
                }

                Text(item.localizedCapitalName)
                    .font(.subheadline.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .foregroundColor(.primary)

                Text(item.localizedCountryName)
                    .font(.caption2.weight(.medium))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .frame(height: 28)
            }
            .padding(10)
            .background(cardBackgroundColor(for: item.status))
            .cornerRadius(12)
        }
        .buttonStyle(ProgressGridCellButtonStyle(status: item.status))
    }

    // MARK: - Element Grid Cell
    private func elementGridCell(item: ElementProgressItem) -> some View {
        Button(action: {
            selectedDetailItem = ProgressDetailItem(
                id: "elem_\(item.element.symbol)",
                categoryTitle: ProgressCategory.elements.title,
                status: item.status,
                primaryText: "\(item.element.symbol) — \(item.localizedName)",
                secondaryText: item.element.name,
                badgeText: "#\(item.atomicNumber)",
                imageAssetName: nil,
                imageIsTemplate: false,
                symbolName: nil,
                symbolColor: nil,
                swatchHex: nil,
                audioPrompt: nil
            )
        }) {
            VStack(spacing: 4) {
                HStack {
                    Text("\(item.atomicNumber)")
                        .font(.caption2.bold())
                        .foregroundColor(.secondary)
                    Spacer()
                    statusIndicator(status: item.status)
                }

                Text(item.element.symbol)
                    .font(.title2.bold())
                    .foregroundColor(.primary)

                Text(item.localizedName)
                    .font(.caption.weight(.medium))
                    .lineLimit(1)
                    .foregroundColor(.secondary)
            }
            .padding(10)
            .background(cardBackgroundColor(for: item.status))
            .cornerRadius(12)
        }
        .buttonStyle(ProgressGridCellButtonStyle(status: item.status))
    }

    // MARK: - Compound Grid Cell
    private func compoundGridCell(item: CompoundProgressItem) -> some View {
        Button(action: {
            selectedDetailItem = ProgressDetailItem(
                id: "comp_\(item.compound.formula)",
                categoryTitle: ProgressCategory.compounds.title,
                status: item.status,
                primaryText: item.compound.formula,
                secondaryText: item.localizedName,
                badgeText: "#\(item.indexNumber)",
                imageAssetName: nil,
                imageIsTemplate: false,
                symbolName: nil,
                symbolColor: nil,
                swatchHex: nil,
                audioPrompt: nil
            )
        }) {
            VStack(spacing: 4) {
                HStack {
                    Text("\(item.indexNumber)")
                        .font(.caption2.bold())
                        .foregroundColor(.secondary)
                    Spacer()
                    statusIndicator(status: item.status)
                }

                Text(item.compound.formula)
                    .font(.title3.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .foregroundColor(.primary)

                Text(item.localizedName)
                    .font(.caption2.weight(.medium))
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .frame(height: 28)
            }
            .padding(10)
            .background(cardBackgroundColor(for: item.status))
            .cornerRadius(12)
        }
        .buttonStyle(ProgressGridCellButtonStyle(status: item.status))
    }

    // MARK: - Math Grid Cell
    private func mathGridCell(item: MathProgressItem) -> some View {
        Button(action: {
            let cleanResult = (item.imageAssetName != nil || item.swatchHex != nil || item.hideEqualsPrefix)
                ? item.resultStr
                : "= \(item.resultStr)"
            let hasDetailItems = !(item.detailItems?.isEmpty ?? true)
            let isRiverCategory = (selectedCategory == .worldRivers || selectedCategory == .riverShapes)
            let isVisualAssetOnly = (item.imageAssetName != nil && selectedCategory != .analogClock && selectedCategory != .countrySilhouettes && !isRiverCategory)
            selectedDetailItem = ProgressDetailItem(
                id: item.key,
                categoryTitle: selectedCategory.title,
                status: item.status,
                primaryText: isVisualAssetOnly ? item.resultStr : item.expression,
                secondaryText: item.detailSubtitle ?? ((isVisualAssetOnly || hasDetailItems) ? "" : cleanResult),
                badgeText: item.swatchHex,
                imageAssetName: item.detailImageAssetName ?? item.imageAssetName,
                imageIsTemplate: item.imageIsTemplate,
                symbolName: item.symbolName,
                symbolColor: item.symbolColor,
                swatchHex: item.swatchHex,
                audioPrompt: item.audioPrompt,
                detailItems: item.detailItems,
                isTrafficSign: selectedCategory == .trafficSigns
            )
        }) {
            VStack(spacing: 4) {
                HStack {
                    Spacer()
                    statusIndicator(status: item.status)
                }

                if let swatchHex = item.swatchHex {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(progressColorFromHex(swatchHex))
                        .frame(height: 30)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.primary.opacity(0.2), lineWidth: 1)
                        )
                } else if let imageAssetName = item.imageAssetName {
                    progressAssetImage(name: imageAssetName, isTemplate: item.imageIsTemplate, maxHeight: 42, isTrafficSign: selectedCategory == .trafficSigns)
                } else if let symbolName = item.symbolName {
                    if let geometryShape = GeometryShapeKind(symbolName: symbolName) {
                        GeometryShapeView(shape: geometryShape, color: item.symbolColor ?? .primary, size: 28)
                            .frame(height: 30)
                    } else if let safetyKind = SafetySymbolKind(rawValue: symbolName) {
                        SafetySymbolView(kind: safetyKind, size: 36)
                            .frame(height: 38)
                    } else {
                        Image(systemName: symbolName)
                            .font(.title2)
                            .foregroundColor(item.symbolColor ?? .primary)
                    }
                } else {
                    Text(item.expression)
                        .font(.title3.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                        .foregroundColor(.primary)
                }

                Text((item.imageAssetName != nil || item.swatchHex != nil || item.hideEqualsPrefix) ? item.resultStr : "= \(item.resultStr)")
                    .font(.caption.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .foregroundColor(.secondary)
            }
            .padding(10)
            .frame(minHeight: 75)
            .background(cardBackgroundColor(for: item.status))
            .cornerRadius(12)
        }
        .buttonStyle(ProgressGridCellButtonStyle(status: item.status))
    }

    private func formatEraYear(_ year: Int, lang: String) -> String {
        guard year < 0 else { return "\(year)" }
        let absYear = -year
        switch lang {
        case "pl": return "\(absYear) p.n.e."
        case "de": return "\(absYear) v. Chr."
        case "es": return "\(absYear) a. C."
        case "fr": return "\(absYear) av. J.-C."
        case "he": return "\(absYear) לפנה״ס"
        default: return "\(absYear) BCE"
        }
    }

    private func progressColorFromHex(_ hex: String) -> Color {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        guard Scanner(string: cleaned).scanHexInt64(&int), cleaned.count == 6 else {
            return .gray
        }
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        return Color(red: r, green: g, blue: b)
    }

    private func progressSymbolColor(from name: String) -> Color {
        switch name.uppercased() {
        case "RED": return .red
        case "BLUE": return .blue
        case "GREEN": return .green
        case "YELLOW": return .yellow
        case "PURPLE": return .purple
        case "ORANGE": return .orange
        case "INDIGO": return .indigo
        case "TEAL": return .teal
        case "CYAN": return .cyan
        case "PRIMARY": return .primary
        default: return .blue
        }
    }

    // MARK: - Status Indicators & Colors
    @ViewBuilder
    private func statusIndicator(status: ItemStatus) -> some View {
        switch status {
        case .correct:
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.caption)
        case .incorrect:
            Image(systemName: "xmark.circle.fill")
                .foregroundColor(.red)
                .font(.caption)
        case .notAsked:
            Image(systemName: "circle.fill")
                .foregroundColor(.gray.opacity(0.4))
                .font(.caption2)
        }
    }

    private func cardBackgroundColor(for status: ItemStatus) -> Color {
        switch status {
        case .correct: return Color.green.opacity(0.08)
        case .incorrect: return Color.red.opacity(0.08)
        case .notAsked: return Color.secondary.opacity(0.06)
        }
    }

    private func cardBorderColor(for status: ItemStatus) -> Color {
        switch status {
        case .correct: return Color.green.opacity(0.4)
        case .incorrect: return Color.red.opacity(0.4)
        case .notAsked: return Color.gray.opacity(0.2)
        }
    }

    private var trafficSignRegionBar: some View {
        VStack(spacing: 8) {
            Picker("", selection: $signPackManager.selectedRegion) {
                ForEach(TrafficSignRegion.allCases) { region in
                    Text("\(region.flagEmoji) \(region.title)").tag(region)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal, 24)

            if signPackManager.supportsOnDemandDownloads {
                let region = signPackManager.selectedRegion
                let status = signPackManager.status(for: region)
                switch status {
                case .downloaded:
                    EmptyView()
                case .downloading(let progress):
                    HStack(spacing: 10) {
                        ProgressView(value: progress)
                        Text("\(Int(progress * 100))%")
                            .font(.caption.monospacedDigit().weight(.semibold))
                            .foregroundColor(.secondary)
                        Button(action: {
                            signPackManager.cancelDownload(region: region)
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                case .notDownloaded:
                    HStack(spacing: 10) {
                        Image(systemName: "icloud.and.arrow.down")
                            .foregroundColor(.blue)
                        Text(String(format: NSLocalizedString("traffic_signs_progress_banner", comment: "Pack not downloaded"), region.title))
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Button(action: {
                            Task {
                                _ = await signPackManager.download(region: region)
                            }
                        }) {
                            Text(LocalizedStringKey("traffic_signs_download_action"))
                                .font(.caption.weight(.semibold))
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue.opacity(0.08))
                    )
                    .padding(.horizontal, 24)
                }
            }
        }
    }

    @ViewBuilder
    private func progressAssetImage(
        name: String,
        isTemplate: Bool,
        maxHeight: CGFloat,
        isTrafficSign: Bool,
        roundedShadow: Bool = false
    ) -> some View {
        let missingTrafficPack = isTrafficSign && signPackManager.supportsOnDemandDownloads && !signPackManager.isAvailable(signPackManager.selectedRegion)
        if missingTrafficPack {
            Image(systemName: "signpost.right.fill")
                .font(.system(size: min(maxHeight * 0.65, 84)))
                .foregroundColor(.red.opacity(0.6))
                .frame(maxHeight: maxHeight)
        } else if isTemplate {
            Image(name)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: roundedShadow ? maxHeight : nil, maxHeight: maxHeight)
                .foregroundColor(.primary)
        } else if roundedShadow {
            Image(name)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: maxHeight, maxHeight: maxHeight)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
        } else {
            Image(name)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: maxHeight)
        }
    }
}

// MARK: - Zoomed Progress Item Detail Sheet

private struct ProgressDetailSheetView: View {
    let item: ProgressDetailItem
    @Environment(\.presentationMode) private var presentationMode
    @ObservedObject private var audioService = AudioService.shared
    @ObservedObject private var signPackManager = TrafficSignPackManager.shared

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text(item.categoryTitle)
                    .font(.headline)
                    .foregroundColor(.secondary)

                Spacer()

                if let badge = item.badgeText, !badge.isEmpty {
                    Text(badge)
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.secondary.opacity(0.15))
                        .cornerRadius(8)
                }

                statusBadge
            }

            Spacer(minLength: 4)

            if let swatchHex = item.swatchHex {
                RoundedRectangle(cornerRadius: 20)
                    .fill(detailColorFromHex(swatchHex))
                    .frame(maxWidth: 260)
                    .frame(height: 150)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.primary.opacity(0.2), lineWidth: 2)
                    )
                    .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
            } else if let imageAssetName = item.imageAssetName {
                #if os(tvOS)
                let maxImg: CGFloat = 280
                #else
                let maxImg: CGFloat = 220
                #endif
                let missingTrafficPack = item.isTrafficSign && signPackManager.supportsOnDemandDownloads && !signPackManager.isAvailable(signPackManager.selectedRegion)
                if missingTrafficPack {
                    Image(systemName: "signpost.right.fill")
                        .font(.system(size: min(maxImg * 0.65, 84)))
                        .foregroundColor(.red.opacity(0.6))
                        .frame(maxHeight: maxImg)
                } else if item.imageIsTemplate {
                    Image(imageAssetName)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: maxImg, maxHeight: maxImg)
                        .foregroundColor(.primary)
                } else {
                    Image(imageAssetName)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: maxImg, maxHeight: maxImg)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
                }
            } else if let symbolName = item.symbolName {
                if let geometryShape = GeometryShapeKind(symbolName: symbolName) {
                    GeometryShapeView(shape: geometryShape, color: item.symbolColor ?? .primary, size: 110)
                        .frame(height: 120)
                } else if let safetyKind = SafetySymbolKind(rawValue: symbolName) {
                    SafetySymbolView(kind: safetyKind, size: 132)
                        .frame(height: 140)
                } else {
                    Image(systemName: symbolName)
                        .font(.system(size: 88, weight: .semibold))
                        .foregroundColor(item.symbolColor ?? .primary)
                }
            }

            if !item.primaryText.isEmpty {
                Text(item.primaryText)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.55)
                    .foregroundColor(.primary)
                    .padding(.horizontal, 12)
            }

            if !item.secondaryText.isEmpty {
                Text(item.secondaryText)
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.65)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 12)
            }

            if let detailItems = item.detailItems, !detailItems.isEmpty {
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(detailItems.enumerated()), id: \.offset) { _, entry in
                            let rowLabel = Text(entry)
                                .font(.body.weight(.medium))
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(Color.secondary.opacity(0.08))
                                .cornerRadius(10)

                            #if os(tvOS)
                            Button(action: {}) {
                                rowLabel
                            }
                            .buttonStyle(FunActionButtonStyle(cornerRadius: 10, scaleOnFocus: false))
                            #else
                            rowLabel
                            #endif
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .frame(maxHeight: 280)
            }

            if let prompt = item.audioPrompt {
                Button(action: {
                    if !audioService.isSoundEnabled {
                        audioService.isSoundEnabled = true
                    }
                    audioService.playAudioPrompt(prompt)
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: audioService.isPromptAudioPlaying ? "waveform" : "play.circle.fill")
                            .font(.title3.bold())
                        Text(NSLocalizedString("audio_replay", comment: "Replay Audio"))
                            .font(.headline.bold())
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.indigo)
                    .cornerRadius(14)
                }
                .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))
            }

            Spacer(minLength: 4)

            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Text(LocalizedStringKey("nav_done"))
                    .font(.headline.bold())
                    .foregroundColor(.white)
                    .frame(maxWidth: 260)
                    .padding(.vertical, 12)
                    .background(FunColors.chalkboardGreen)
                    .cornerRadius(14)
            }
            .buttonStyle(FunActionButtonStyle(cornerRadius: 14, scaleOnFocus: true))
        }
        .padding(28)
        #if os(macOS)
        .frame(minWidth: 440, idealWidth: 500, minHeight: 380)
        #elseif os(tvOS)
        .frame(minWidth: 720, minHeight: 540)
        #endif
        .background(FunColors.bgColor.ignoresSafeArea())
        .onDisappear {
            audioService.stopAudioPrompt()
        }
        #if os(tvOS) || os(macOS)
        .onExitCommand {
            presentationMode.wrappedValue.dismiss()
        }
        #endif
    }

    @ViewBuilder
    private var statusBadge: some View {
        let info: (key: String, icon: String, color: Color) = {
            switch item.status {
            case .correct: return ("progress_filter_correct", "checkmark.circle.fill", .green)
            case .incorrect: return ("progress_filter_incorrect", "xmark.circle.fill", .red)
            case .notAsked: return ("progress_filter_not_asked", "questionmark.circle.fill", .gray)
            }
        }()
        HStack(spacing: 5) {
            Image(systemName: info.icon)
                .foregroundColor(info.color)
            Text(NSLocalizedString(info.key, comment: "Status"))
                .font(.caption.bold())
                .foregroundColor(info.color)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(info.color.opacity(0.14))
        .cornerRadius(10)
    }

    private func detailColorFromHex(_ hex: String) -> Color {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        guard Scanner(string: cleaned).scanHexInt64(&int), cleaned.count == 6 else {
            return .gray
        }
        return Color(
            red: Double((int >> 16) & 0xFF) / 255.0,
            green: Double((int >> 8) & 0xFF) / 255.0,
            blue: Double(int & 0xFF) / 255.0
        )
    }
}
