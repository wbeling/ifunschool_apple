import Foundation
import Combine

@MainActor
class GameListViewModel: ObservableObject {
    @Published var games: [GameItem] = []
    @Published var expandedGameId: String? = nil
    @Published var expandedGameType: GameType? = nil
    @Published var selectedLevel: GameLevel? = nil
    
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

        for level in levels {
            for (idx, gameType) in GameType.availableCases.enumerated() {
                let zl = max(0, idx + ((level.rawValue - 1) * gamesPerPage))
                let reqGold = (level == .godlike) ? 0 : zl
                let reqSilver = 0

                let id = "\(gameType.rawValue)_\(level.rawValue)"
                let item = GameItem(
                    id: id,
                    gameType: gameType,
                    level: level,
                    requiredGoldStars: reqGold,
                    requiredSilverStars: reqSilver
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
        let maxFreeStars = (gamesPerPage - 1) + min(streakCount, gamesPerPage)

        self.rawGoldStars = rawGoldCount
        if isStarLimitUnlocked {
            self.totalGoldStars = rawGoldCount
            self.isStarLimitReached = false
        } else {
            self.totalGoldStars = min(rawGoldCount, maxFreeStars)
            self.isStarLimitReached = (rawGoldCount >= maxFreeStars)
        }

        self.totalSilverStars = silverCount
        self.totalScore = scoreSum

        // Update games with status, stars, and lock reason
        for i in 0..<games.count {
            let keyStr = "\(games[i].gameType.rawValue)_\(games[i].level.rawValue)"
            let level = games[i].level
            let typeIndex = games[i].gameType.availableOrdinal
            let reqGold = games[i].requiredGoldStars

            let isUnlockedForUser: Bool
            let lockReasonForUser: LockReason?

            if isSubscriptionActive {
                isUnlockedForUser = true
                lockReasonForUser = nil
            } else {
                let isTierAllowed: Bool
                switch level {
                case .beginner, .easy:
                    isTierAllowed = true
                case .medium:
                    isTierAllowed = isStarLimitUnlocked || (streakCount >= typeIndex)
                case .hard, .ultimate:
                    isTierAllowed = isStarLimitUnlocked
                case .godlike:
                    isTierAllowed = isGodlikeUnlocked
                }

                let hasEnoughStars = (level == .godlike) || (rawGoldCount >= reqGold)
                isUnlockedForUser = isTierAllowed && hasEnoughStars

                if isUnlockedForUser {
                    lockReasonForUser = nil
                } else if (level == .hard || level == .ultimate || level == .godlike) && !isTierAllowed {
                    lockReasonForUser = .requiresSubscription
                } else if !isTierAllowed && hasEnoughStars {
                    lockReasonForUser = .requiresPurchase
                } else {
                    lockReasonForUser = .notEnoughStars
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
}
