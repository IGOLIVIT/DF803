//
//  GameState.swift
//  DF803
//

import SwiftUI
import Combine

class GameState: ObservableObject {
    static let shared = GameState()
    
    // MARK: - Published Properties
    @Published var hasCompletedOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        }
    }
    
    @Published var statistics: PlayerStatistics {
        didSet {
            saveStatistics()
        }
    }
    
    @Published var achievements: [Achievement] {
        didSet {
            saveAchievements()
        }
    }
    
    @Published var levelProgress: [String: LevelProgress] {
        didSet {
            saveLevelProgress()
        }
    }
    
    @Published var selectedDifficulty: Difficulty = .medium
    @Published var currentGameType: MiniGameType?
    @Published var currentLevel: Int = 1
    
    // MARK: - Initialization
    private init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        self.statistics = GameState.loadStatistics()
        self.achievements = GameState.loadAchievements()
        self.levelProgress = GameState.loadLevelProgress()
    }
    
    // MARK: - Progress Management
    func progressKey(for gameType: MiniGameType, level: Int, difficulty: Difficulty) -> String {
        return "\(gameType.rawValue)_\(level)_\(difficulty.rawValue)"
    }
    
    func isLevelUnlocked(gameType: MiniGameType, level: Int) -> Bool {
        if level == 1 { return true }
        // Check if previous level is completed on any difficulty
        for difficulty in Difficulty.allCases {
            let key = progressKey(for: gameType, level: level - 1, difficulty: difficulty)
            if levelProgress[key]?.isCompleted == true {
                return true
            }
        }
        return false
    }
    
    func isLevelCompleted(gameType: MiniGameType, level: Int, difficulty: Difficulty) -> Bool {
        let key = progressKey(for: gameType, level: level, difficulty: difficulty)
        return levelProgress[key]?.isCompleted ?? false
    }
    
    func completeLevel(gameType: MiniGameType, level: Int, difficulty: Difficulty, score: Int, isPerfect: Bool) {
        let key = progressKey(for: gameType, level: level, difficulty: difficulty)
        let crystals = calculateCrystals(score: score, difficulty: difficulty, isPerfect: isPerfect)
        
        let existingProgress = levelProgress[key]
        let bestScore = max(existingProgress?.bestScore ?? 0, score)
        let totalCrystals = max(existingProgress?.crystalsEarned ?? 0, crystals)
        
        levelProgress[key] = LevelProgress(
            gameType: gameType,
            level: level,
            difficulty: difficulty,
            isCompleted: true,
            bestScore: bestScore,
            crystalsEarned: totalCrystals
        )
        
        statistics.recordLevelCompleted(crystals: crystals, isPerfect: isPerfect)
        checkAchievements(gameType: gameType, level: level, difficulty: difficulty)
    }
    
    func recordGamePlayed() {
        statistics.recordGamePlayed()
        checkPlayCountAchievement()
    }
    
    private func calculateCrystals(score: Int, difficulty: Difficulty, isPerfect: Bool) -> Int {
        let base = score / 10
        let difficultyBonus = Int(Double(base) * (difficulty.multiplier - 1.0))
        let perfectBonus = isPerfect ? base / 2 : 0
        return base + difficultyBonus + perfectBonus
    }
    
    // MARK: - Achievement Checking
    private func checkAchievements(gameType: MiniGameType, level: Int, difficulty: Difficulty) {
        // First Victory
        unlockAchievement(id: "first_win")
        
        // Hard Mode
        if difficulty == .hard {
            unlockAchievement(id: "hard_mode")
        }
        
        // Perfectionist
        if statistics.currentStreak >= 10 {
            unlockAchievement(id: "perfectionist")
        }
        
        // Crystal Collector
        if statistics.totalCrystals >= 100 {
            unlockAchievement(id: "collector")
        }
        
        // Game-specific achievements
        checkGameCompletionAchievements(gameType: gameType)
    }
    
    private func checkGameCompletionAchievements(gameType: MiniGameType) {
        let allLevelsCompleted = (1...gameType.levelCount).allSatisfy { level in
            Difficulty.allCases.contains { difficulty in
                isLevelCompleted(gameType: gameType, level: level, difficulty: difficulty)
            }
        }
        
        if allLevelsCompleted {
            switch gameType {
            case .fallingShapes:
                unlockAchievement(id: "shape_master")
            case .trailMatch:
                unlockAchievement(id: "trail_blazer")
            case .precisionBounce:
                unlockAchievement(id: "bounce_expert")
            }
        }
    }
    
    private func checkPlayCountAchievement() {
        if statistics.gamesPlayed >= 50 {
            unlockAchievement(id: "dedicated")
        }
    }
    
    private func unlockAchievement(id: String) {
        if let index = achievements.firstIndex(where: { $0.id == id && !$0.isUnlocked }) {
            achievements[index].isUnlocked = true
        }
    }
    
    // MARK: - Reset Progress
    func resetAllProgress() {
        hasCompletedOnboarding = false
        statistics.reset()
        achievements = Achievement.allAchievements
        levelProgress = [:]
        
        UserDefaults.standard.removeObject(forKey: "statistics")
        UserDefaults.standard.removeObject(forKey: "achievements")
        UserDefaults.standard.removeObject(forKey: "levelProgress")
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
    }
    
    // MARK: - Persistence
    private func saveStatistics() {
        if let data = try? JSONEncoder().encode(statistics) {
            UserDefaults.standard.set(data, forKey: "statistics")
        }
    }
    
    private static func loadStatistics() -> PlayerStatistics {
        guard let data = UserDefaults.standard.data(forKey: "statistics"),
              let stats = try? JSONDecoder().decode(PlayerStatistics.self, from: data) else {
            return PlayerStatistics()
        }
        return stats
    }
    
    private func saveAchievements() {
        if let data = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(data, forKey: "achievements")
        }
    }
    
    private static func loadAchievements() -> [Achievement] {
        guard let data = UserDefaults.standard.data(forKey: "achievements"),
              let loaded = try? JSONDecoder().decode([Achievement].self, from: data) else {
            return Achievement.allAchievements
        }
        return loaded
    }
    
    private func saveLevelProgress() {
        if let data = try? JSONEncoder().encode(levelProgress) {
            UserDefaults.standard.set(data, forKey: "levelProgress")
        }
    }
    
    private static func loadLevelProgress() -> [String: LevelProgress] {
        guard let data = UserDefaults.standard.data(forKey: "levelProgress"),
              let loaded = try? JSONDecoder().decode([String: LevelProgress].self, from: data) else {
            return [:]
        }
        return loaded
    }
    
    // MARK: - Computed Properties
    var unlockedAchievementsCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    func completedLevelsCount(for gameType: MiniGameType) -> Int {
        var count = 0
        for level in 1...gameType.levelCount {
            for difficulty in Difficulty.allCases {
                if isLevelCompleted(gameType: gameType, level: level, difficulty: difficulty) {
                    count += 1
                    break
                }
            }
        }
        return count
    }
}


