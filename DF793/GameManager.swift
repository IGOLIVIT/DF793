//
//  GameManager.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI
import Combine

// MARK: - Data Models

enum GameDifficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var multiplier: Double {
        switch self {
        case .easy: return 1.0
        case .normal: return 1.5
        case .hard: return 2.0
        }
    }
    
    var color: Color {
        switch self {
        case .easy: return .green
        case .normal: return Color("AccentPrimary")
        case .hard: return .red
        }
    }
}

enum GameType: String, CaseIterable, Codable {
    case pathPuzzle = "Path Puzzle"
    case reflexDash = "Reflex Dash"
    
    var description: String {
        switch self {
        case .pathPuzzle:
            return "Plan and slide tiles to create a continuous path from start to finish."
        case .reflexDash:
            return "Tap only the correct targets under time pressure. Stay focused!"
        }
    }
    
    var icon: String {
        switch self {
        case .pathPuzzle: return "puzzlepiece.fill"
        case .reflexDash: return "bolt.fill"
        }
    }
    
    var levelCount: Int {
        return 10
    }
}

struct Badge: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let color: String
    var isUnlocked: Bool
    var unlockedDate: Date?
    
    static let allBadges: [Badge] = [
        Badge(id: "first_step", name: "First Step", description: "Complete your first level", icon: "star.fill", color: "AccentPrimary", isUnlocked: false),
        Badge(id: "path_master", name: "Path Master", description: "Complete 5 Path Puzzle levels", icon: "map.fill", color: "ContrastPrimary", isUnlocked: false),
        Badge(id: "reflex_champion", name: "Reflex Champion", description: "Complete 5 Reflex Dash levels", icon: "bolt.circle.fill", color: "AccentPrimary", isUnlocked: false),
        Badge(id: "perfectionist", name: "Perfectionist", description: "Complete a level without mistakes", icon: "checkmark.seal.fill", color: "ContrastPrimary", isUnlocked: false),
        Badge(id: "speed_demon", name: "Speed Demon", description: "Complete a level in under 10 seconds", icon: "hare.fill", color: "AccentPrimary", isUnlocked: false),
        Badge(id: "streak_starter", name: "Streak Starter", description: "Complete 3 levels in a row", icon: "flame.fill", color: "AccentPrimary", isUnlocked: false),
        Badge(id: "dedicated", name: "Dedicated", description: "Complete 10 levels total", icon: "trophy.fill", color: "ContrastPrimary", isUnlocked: false),
        Badge(id: "explorer", name: "Explorer", description: "Try all game types", icon: "safari.fill", color: "AccentPrimary", isUnlocked: false),
        Badge(id: "hard_mode", name: "Challenge Seeker", description: "Complete a level on Hard difficulty", icon: "crown.fill", color: "ContrastPrimary", isUnlocked: false),
        Badge(id: "collector", name: "Collector", description: "Unlock 5 badges", icon: "gift.fill", color: "AccentPrimary", isUnlocked: false),
        Badge(id: "journey_complete", name: "Journey Complete", description: "Complete all levels in any game", icon: "flag.checkered", color: "ContrastPrimary", isUnlocked: false),
        Badge(id: "grand_master", name: "Grand Master", description: "Unlock all other badges", icon: "sparkles", color: "AccentPrimary", isUnlocked: false)
    ]
}

struct LevelProgress: Codable, Identifiable {
    var id: String { "\(gameType.rawValue)_\(level)_\(difficulty.rawValue)" }
    let gameType: GameType
    let level: Int
    let difficulty: GameDifficulty
    var isCompleted: Bool
    var bestTime: TimeInterval?
    var mistakesFree: Bool
    var completedDate: Date?
}

struct GameStats: Codable {
    var totalLevelsPlayed: Int = 0
    var levelsCompleted: Int = 0
    var currentStreak: Int = 0
    var bestStreak: Int = 0
    var pathPuzzleLevelsCompleted: Int = 0
    var reflexDashLevelsCompleted: Int = 0
    var gamesPlayed: Set<String> = []
}

// MARK: - Game Manager

class GameManager: ObservableObject {
    static let shared = GameManager()
    
    @Published var hasCompletedOnboarding: Bool {
        didSet { saveData() }
    }
    @Published var badges: [Badge] {
        didSet { saveData() }
    }
    @Published var levelProgress: [LevelProgress] {
        didSet { saveData() }
    }
    @Published var stats: GameStats {
        didSet { saveData() }
    }
    
    private let defaults = UserDefaults.standard
    private let onboardingKey = "hasCompletedOnboarding"
    private let badgesKey = "badges"
    private let progressKey = "levelProgress"
    private let statsKey = "gameStats"
    
    init() {
        self.hasCompletedOnboarding = defaults.bool(forKey: onboardingKey)
        
        if let badgesData = defaults.data(forKey: badgesKey),
           let decoded = try? JSONDecoder().decode([Badge].self, from: badgesData) {
            self.badges = decoded
        } else {
            self.badges = Badge.allBadges
        }
        
        if let progressData = defaults.data(forKey: progressKey),
           let decoded = try? JSONDecoder().decode([LevelProgress].self, from: progressData) {
            self.levelProgress = decoded
        } else {
            self.levelProgress = []
        }
        
        if let statsData = defaults.data(forKey: statsKey),
           let decoded = try? JSONDecoder().decode(GameStats.self, from: statsData) {
            self.stats = decoded
        } else {
            self.stats = GameStats()
        }
    }
    
    private func saveData() {
        defaults.set(hasCompletedOnboarding, forKey: onboardingKey)
        
        if let encoded = try? JSONEncoder().encode(badges) {
            defaults.set(encoded, forKey: badgesKey)
        }
        if let encoded = try? JSONEncoder().encode(levelProgress) {
            defaults.set(encoded, forKey: progressKey)
        }
        if let encoded = try? JSONEncoder().encode(stats) {
            defaults.set(encoded, forKey: statsKey)
        }
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
    }
    
    func getLevelProgress(gameType: GameType, level: Int, difficulty: GameDifficulty) -> LevelProgress? {
        return levelProgress.first { $0.gameType == gameType && $0.level == level && $0.difficulty == difficulty }
    }
    
    func isLevelCompleted(gameType: GameType, level: Int, difficulty: GameDifficulty) -> Bool {
        return getLevelProgress(gameType: gameType, level: level, difficulty: difficulty)?.isCompleted ?? false
    }
    
    func getCompletedLevelsCount(for gameType: GameType) -> Int {
        return levelProgress.filter { $0.gameType == gameType && $0.isCompleted }.count
    }
    
    func completeLevel(gameType: GameType, level: Int, difficulty: GameDifficulty, time: TimeInterval, mistakesFree: Bool) {
        stats.totalLevelsPlayed += 1
        
        let existingIndex = levelProgress.firstIndex { 
            $0.gameType == gameType && $0.level == level && $0.difficulty == difficulty 
        }
        
        var isNewCompletion = false
        
        if let index = existingIndex {
            if !levelProgress[index].isCompleted {
                isNewCompletion = true
            }
            levelProgress[index].isCompleted = true
            if let bestTime = levelProgress[index].bestTime {
                levelProgress[index].bestTime = min(bestTime, time)
            } else {
                levelProgress[index].bestTime = time
            }
            if mistakesFree {
                levelProgress[index].mistakesFree = true
            }
            levelProgress[index].completedDate = Date()
        } else {
            let newProgress = LevelProgress(
                gameType: gameType,
                level: level,
                difficulty: difficulty,
                isCompleted: true,
                bestTime: time,
                mistakesFree: mistakesFree,
                completedDate: Date()
            )
            levelProgress.append(newProgress)
            isNewCompletion = true
        }
        
        if isNewCompletion {
            stats.levelsCompleted += 1
            stats.currentStreak += 1
            stats.bestStreak = max(stats.bestStreak, stats.currentStreak)
            
            switch gameType {
            case .pathPuzzle:
                stats.pathPuzzleLevelsCompleted += 1
            case .reflexDash:
                stats.reflexDashLevelsCompleted += 1
            }
        }
        
        stats.gamesPlayed.insert(gameType.rawValue)
        
        checkAndUnlockBadges(time: time, mistakesFree: mistakesFree, difficulty: difficulty)
    }
    
    func recordFailedAttempt() {
        stats.totalLevelsPlayed += 1
        stats.currentStreak = 0
    }
    
    private func checkAndUnlockBadges(time: TimeInterval, mistakesFree: Bool, difficulty: GameDifficulty) {
        // First Step
        if stats.levelsCompleted >= 1 {
            unlockBadge(id: "first_step")
        }
        
        // Path Master
        if stats.pathPuzzleLevelsCompleted >= 5 {
            unlockBadge(id: "path_master")
        }
        
        // Reflex Champion
        if stats.reflexDashLevelsCompleted >= 5 {
            unlockBadge(id: "reflex_champion")
        }
        
        // Perfectionist
        if mistakesFree {
            unlockBadge(id: "perfectionist")
        }
        
        // Speed Demon
        if time < 10 {
            unlockBadge(id: "speed_demon")
        }
        
        // Streak Starter
        if stats.currentStreak >= 3 {
            unlockBadge(id: "streak_starter")
        }
        
        // Dedicated
        if stats.levelsCompleted >= 10 {
            unlockBadge(id: "dedicated")
        }
        
        // Explorer
        if stats.gamesPlayed.count >= GameType.allCases.count {
            unlockBadge(id: "explorer")
        }
        
        // Challenge Seeker
        if difficulty == .hard {
            unlockBadge(id: "hard_mode")
        }
        
        // Collector
        let unlockedCount = badges.filter { $0.isUnlocked }.count
        if unlockedCount >= 5 {
            unlockBadge(id: "collector")
        }
        
        // Journey Complete
        for gameType in GameType.allCases {
            let completedForGame = levelProgress.filter { $0.gameType == gameType && $0.isCompleted }
            let uniqueLevels = Set(completedForGame.map { $0.level })
            if uniqueLevels.count >= gameType.levelCount {
                unlockBadge(id: "journey_complete")
                break
            }
        }
        
        // Grand Master
        let totalBadges = badges.count
        let unlockedBadges = badges.filter { $0.isUnlocked && $0.id != "grand_master" }.count
        if unlockedBadges >= totalBadges - 1 {
            unlockBadge(id: "grand_master")
        }
    }
    
    func unlockBadge(id: String) {
        if let index = badges.firstIndex(where: { $0.id == id && !$0.isUnlocked }) {
            badges[index].isUnlocked = true
            badges[index].unlockedDate = Date()
        }
    }
    
    var unlockedBadgesCount: Int {
        badges.filter { $0.isUnlocked }.count
    }
    
    var totalBadgesCount: Int {
        badges.count
    }
    
    func resetProgress() {
        hasCompletedOnboarding = false
        badges = Badge.allBadges
        levelProgress = []
        stats = GameStats()
        saveData()
    }
}

