import Foundation
import Combine

@MainActor
class GameListViewModel: ObservableObject {
    @Published var games: [GameItem] = []
    @Published var expandedGameId: String? = nil
    @Published var expandedGameType: GameType? = nil
    @Published var selectedLevel: GameLevel? = nil
    @Published var selectedCategory: GameCategory? = nil
    @Published var collapsedCategories: Set<GameCategory> = []
    
    @Published var rawGoldStars: Int = 0
    @Published var totalGoldStars: Int = 0
    @Published var isStarLimitReached: Bool = false
    @Published var totalSilverStars: Int = 0
    @Published var totalScore: Double = 0.0
    
    private var gamesPerPage: Int { GameType.availableCases.count }
    private var cancellables = Set<AnyCancellable>()

    init() {
        populateGameList()
        loadUserScores()

        NotificationCenter.default.publisher(for: NSNotification.Name("iFunSchoolScoreUpdated"))
            .sink { [weak self] _ in
                DispatchQueue.main.async {
                    self?.populateGameList()
                    self?.loadUserScores()
                }
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: NSNotification.Name("iFunSchoolStreakUpdated"))
            .sink { [weak self] _ in
                DispatchQueue.main.async {
                    self?.loadUserScores()
                }
            }
            .store(in: &cancellables)
    }

    var availableLevels: [GameLevel] {
        return GameLevel.allCases
    }

    func populateGameList() {
        var items: [GameItem] = []
        let levels: [GameLevel] = [.beginner, .easy, .medium, .hard, .ultimate, .godlike]
        let maxDays = GameCategory.totalStreakDays

        var categoryGamesMap: [GameCategory: [GameType]] = [:]
        for category in GameCategory.allCases {
            categoryGamesMap[category] = category.availableGames
        }

        for level in levels {
            for gameType in GameType.availableCases {
                let catGames = categoryGamesMap[gameType.category] ?? [gameType]
                let catIdx = catGames.firstIndex(of: gameType) ?? 0
                let catCount = max(1, catGames.count)

                let reqGold: Int
                switch level {
                case .beginner, .godlike:
                    reqGold = 0
                case .easy:
                    reqGold = catIdx
                case .medium:
                    reqGold = catCount + catIdx
                case .hard:
                    reqGold = (2 * catCount) + catIdx
                case .ultimate:
                    reqGold = (3 * catCount) + catIdx
                }

                let reqDay = (level == .medium)
                    ? GameCategory.requiredDayForMedium(gameIndexInCategory: catIdx, categoryCount: catCount, maxDays: maxDays)
                    : 0

                let id = "\(gameType.rawValue)_\(level.rawValue)"
                let item = GameItem(
                    id: id,
                    gameType: gameType,
                    level: level,
                    requiredGoldStars: reqGold,
                    requiredSilverStars: 0,
                    requiredStreakDay: reqDay
                )
                items.append(item)
            }
        }
        self.games = items
    }

    func loadUserScores() {
        ScoreStorage.shared.loadAllScores()

        let scoresDict = ScoreStorage.shared.scoresDict
        let rawGoldCount = ScoreStorage.shared.totalGoldStars
        let silverCount = ScoreStorage.shared.totalSilverStars
        let scoreSum = ScoreStorage.shared.totalScore

        let isSubscriptionActive = StoreKitService.shared.isSubscriptionActive
        let isGodlikeUnlocked = StoreKitService.shared.isGodlikeUnlocked
        let isStarLimitUnlocked = StoreKitService.shared.isStarLimitUnlocked
        let streakCount = StreakTracker.shared.streakCount

        var categoryGoldCounts: [GameCategory: Int] = [:]
        for category in GameCategory.allCases {
            categoryGoldCounts[category] = ScoreStorage.shared.goldStars(for: category)
        }

        self.rawGoldStars = rawGoldCount
        self.totalGoldStars = rawGoldCount
        self.isStarLimitReached = false
        self.totalSilverStars = silverCount
        self.totalScore = scoreSum

        // Update games with status, stars, and lock reason
        for i in 0..<games.count {
            let keyStr = "\(games[i].gameType.rawValue)_\(games[i].level.rawValue)"
            let level = games[i].level
            let reqGold = games[i].requiredGoldStars
            let reqDay = games[i].requiredStreakDay
            let catGold = categoryGoldCounts[games[i].gameType.category] ?? 0
            let hasSavedProgress = (scoresDict[keyStr] != nil)

            games[i].categoryGoldStars = catGold
            games[i].currentStreakDay = streakCount

            let isUnlockedForUser: Bool
            let lockReasonForUser: LockReason?

            if isSubscriptionActive {
                isUnlockedForUser = true
                lockReasonForUser = nil
            } else {
                switch level {
                case .beginner:
                    isUnlockedForUser = true
                    lockReasonForUser = nil
                case .easy:
                    if hasSavedProgress || catGold >= reqGold {
                        isUnlockedForUser = true
                        lockReasonForUser = nil
                    } else {
                        isUnlockedForUser = false
                        lockReasonForUser = .notEnoughStars
                    }
                case .medium:
                    let dayAllowed = isStarLimitUnlocked || (streakCount >= reqDay)
                    let starsAllowed = (catGold >= reqGold)
                    if hasSavedProgress || (dayAllowed && starsAllowed) {
                        isUnlockedForUser = true
                        lockReasonForUser = nil
                    } else if !starsAllowed {
                        isUnlockedForUser = false
                        lockReasonForUser = .notEnoughStars
                    } else {
                        isUnlockedForUser = false
                        lockReasonForUser = .requiresStreakDay
                    }
                case .hard, .ultimate:
                    if isStarLimitUnlocked {
                        if catGold >= reqGold {
                            isUnlockedForUser = true
                            lockReasonForUser = nil
                        } else {
                            isUnlockedForUser = false
                            lockReasonForUser = .notEnoughStars
                        }
                    } else {
                        isUnlockedForUser = false
                        lockReasonForUser = .requiresSubscription
                    }
                case .godlike:
                    if isGodlikeUnlocked {
                        isUnlockedForUser = true
                        lockReasonForUser = nil
                    } else {
                        isUnlockedForUser = false
                        lockReasonForUser = .requiresSubscription
                    }
                }
            }

            if isUnlockedForUser {
                games[i].lockReason = nil
                if let record = scoresDict[keyStr] {
                    games[i].highScore = Int(record.topScore)
                    games[i].perfectTime = record.topTime
                    games[i].levelStars = record.topStars

                    if record.topStars == 0 {
                        games[i].gameStatus = .unplayed
                    } else if record.topStars >= 5 {
                        games[i].gameStatus = .perfect
                    } else {
                        games[i].gameStatus = .standard
                    }
                } else {
                    games[i].highScore = 0
                    games[i].perfectTime = 0
                    games[i].levelStars = 0
                    games[i].gameStatus = .unplayed
                }
            } else {
                games[i].gameStatus = .locked
                games[i].lockReason = lockReasonForUser
                games[i].highScore = 0
                games[i].perfectTime = 0
                games[i].levelStars = 0
            }
        }

        objectWillChange.send()
    }

    func toggleExpand(gameId: String) {
        if expandedGameId == gameId {
            expandedGameId = nil
        } else {
            expandedGameId = gameId
        }
    }

    func toggleGridExpand(gameType: GameType) {
        if expandedGameType == gameType {
            expandedGameType = nil
        } else {
            expandedGameType = gameType
        }
    }

    func selectCategory(_ category: GameCategory?) {
        selectedCategory = category
        if let category = category {
            collapsedCategories.remove(category)
            if let expandedType = expandedGameType, expandedType.category != category {
                expandedGameType = nil
            }
            if let expandedId = expandedGameId,
               let expandedGame = games.first(where: { $0.id == expandedId }),
               expandedGame.gameType.category != category {
                expandedGameId = nil
            }
        }
    }

    func toggleCategoryCollapse(_ category: GameCategory) {
        if collapsedCategories.contains(category) {
            collapsedCategories.remove(category)
        } else {
            collapsedCategories.insert(category)
            if expandedGameType?.category == category {
                expandedGameType = nil
            }
            if let expandedId = expandedGameId,
               let expandedGame = games.first(where: { $0.id == expandedId }),
               expandedGame.gameType.category == category {
                expandedGameId = nil
            }
        }
    }

    func isCategoryCollapsed(_ category: GameCategory) -> Bool {
        selectedCategory == nil && collapsedCategories.contains(category)
    }

    func revealGame(gameType: GameType) {
        collapsedCategories.remove(gameType.category)
        if let current = selectedCategory, current != gameType.category {
            selectedCategory = nil
        }
    }

    var filteredGames: [GameItem] {
        if let level = selectedLevel {
            return games.filter { $0.level == level }
        }
        return games
    }

    var gameGroups: [GameGroup] {
        let grouped = Dictionary(grouping: games, by: \.gameType)
        return GameType.availableCases.compactMap { gameType in
            guard let items = grouped[gameType], !items.isEmpty else { return nil }
            let sortedLevels = items.sorted { $0.level < $1.level }
            return GameGroup(gameType: gameType, levels: sortedLevels)
        }
    }

    var categorizedGameGroups: [GameCategorySection] {
        let groupedByCategory = Dictionary(grouping: gameGroups, by: \.gameType.category)
        let categoriesToShow = selectedCategory.map { [$0] } ?? GameCategory.allCases
        return categoriesToShow.compactMap { category in
            guard let items = groupedByCategory[category], !items.isEmpty else { return nil }
            return GameCategorySection(category: category, groups: items)
        }
    }

    var categorizedFilteredGames: [GameListCategorySection] {
        let source = selectedCategory.map { cat in
            filteredGames.filter { $0.gameType.category == cat }
        } ?? filteredGames
        let groupedByCategory = Dictionary(grouping: source, by: \.gameType.category)
        let allByCategory = Dictionary(grouping: gameGroups, by: \.gameType.category)
        let categoriesToShow = selectedCategory.map { [$0] } ?? GameCategory.allCases
        return categoriesToShow.compactMap { category in
            guard let items = groupedByCategory[category], !items.isEmpty else { return nil }
            let categoryGroups = allByCategory[category] ?? []
            let earned = categoryGroups.reduce(0) { sum, group in
                sum + group.levels.filter { $0.gameStatus == .perfect }.count
            }
            let total = categoryGroups.reduce(0) { $0 + $1.levels.count }
            return GameListCategorySection(
                category: category,
                games: items,
                earnedGoldStars: earned,
                totalPossibleGoldStars: total
            )
        }
    }
}
