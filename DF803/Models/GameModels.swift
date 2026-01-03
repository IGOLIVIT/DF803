//
//  GameModels.swift
//  DF803
//

import SwiftUI

// MARK: - Difficulty Levels
enum Difficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var multiplier: Double {
        switch self {
        case .easy: return 1.0
        case .medium: return 1.5
        case .hard: return 2.0
        }
    }
    
    var icon: String {
        switch self {
        case .easy: return "leaf.fill"
        case .medium: return "flame.fill"
        case .hard: return "bolt.fill"
        }
    }
    
    var description: String {
        switch self {
        case .easy: return "Relaxed pace, forgiving mechanics"
        case .medium: return "Balanced challenge for focused play"
        case .hard: return "Maximum precision required"
        }
    }
}

// MARK: - Mini Game Types
enum MiniGameType: String, CaseIterable, Codable, Identifiable {
    case fallingShapes = "Path of Falling Shapes"
    case trailMatch = "Trail Match Flow"
    case precisionBounce = "Precision Bounce"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .fallingShapes: return "arrow.down.circle.fill"
        case .trailMatch: return "point.topleft.down.curvedto.point.bottomright.up.fill"
        case .precisionBounce: return "arrow.triangle.branch"
        }
    }
    
    var description: String {
        switch self {
        case .fallingShapes: return "Guide falling objects through gravity fields to reach target zones"
        case .trailMatch: return "Connect glowing points along flowing trajectories under time pressure"
        case .precisionBounce: return "Master bounce angles to reach targets with minimal attempts"
        }
    }
    
    var levelCount: Int {
        return 5
    }
    
    var gradient: [Color] {
        switch self {
        case .fallingShapes:
            return [Color("NeonGreen").opacity(0.3), Color("DeepBlue")]
        case .trailMatch:
            return [Color("WarmGold").opacity(0.3), Color("DeepBlue")]
        case .precisionBounce:
            return [Color("NeonGreen").opacity(0.2), Color("WarmGold").opacity(0.2), Color("DeepBlue")]
        }
    }
}

// MARK: - Achievement
struct Achievement: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let description: String
    let icon: String
    var isUnlocked: Bool
    
    static let allAchievements: [Achievement] = [
        Achievement(id: "first_win", title: "First Victory", description: "Complete your first level", icon: "star.fill", isUnlocked: false),
        Achievement(id: "shape_master", title: "Shape Master", description: "Complete all Falling Shapes levels", icon: "diamond.fill", isUnlocked: false),
        Achievement(id: "trail_blazer", title: "Trail Blazer", description: "Complete all Trail Match levels", icon: "wand.and.stars", isUnlocked: false),
        Achievement(id: "bounce_expert", title: "Bounce Expert", description: "Complete all Precision Bounce levels", icon: "arrow.triangle.branch", isUnlocked: false),
        Achievement(id: "perfectionist", title: "Perfectionist", description: "Complete 10 levels without failing", icon: "crown.fill", isUnlocked: false),
        Achievement(id: "dedicated", title: "Dedicated Player", description: "Play 50 games total", icon: "flame.fill", isUnlocked: false),
        Achievement(id: "hard_mode", title: "Challenge Accepted", description: "Complete any level on Hard difficulty", icon: "bolt.fill", isUnlocked: false),
        Achievement(id: "collector", title: "Crystal Collector", description: "Earn 100 crystals", icon: "hexagon.fill", isUnlocked: false)
    ]
}

// MARK: - Level Progress
struct LevelProgress: Codable, Equatable {
    let gameType: MiniGameType
    let level: Int
    let difficulty: Difficulty
    var isCompleted: Bool
    var bestScore: Int
    var crystalsEarned: Int
}

// MARK: - Player Statistics
struct PlayerStatistics: Codable {
    var gamesPlayed: Int = 0
    var levelsCompleted: Int = 0
    var totalCrystals: Int = 0
    var perfectRuns: Int = 0
    var currentStreak: Int = 0
    var bestStreak: Int = 0
    
    mutating func recordGamePlayed() {
        gamesPlayed += 1
    }
    
    mutating func recordLevelCompleted(crystals: Int, isPerfect: Bool) {
        levelsCompleted += 1
        totalCrystals += crystals
        if isPerfect {
            perfectRuns += 1
            currentStreak += 1
            bestStreak = max(bestStreak, currentStreak)
        } else {
            currentStreak = 0
        }
    }
    
    mutating func reset() {
        gamesPlayed = 0
        levelsCompleted = 0
        totalCrystals = 0
        perfectRuns = 0
        currentStreak = 0
        bestStreak = 0
    }
}


