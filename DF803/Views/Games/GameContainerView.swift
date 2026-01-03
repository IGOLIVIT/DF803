//
//  GameContainerView.swift
//  DF803
//

import SwiftUI

struct GameContainerView: View {
    @ObservedObject var gameState: GameState
    @Environment(\.presentationMode) private var presentationMode
    
    @State private var showGameOver = false
    @State private var showLevelComplete = false
    @State private var finalScore = 0
    @State private var isPerfect = false
    @State private var gameId = UUID() // For forcing game reset
    
    var body: some View {
        ZStack {
            // Game content
            if let gameType = gameState.currentGameType {
                Group {
                    switch gameType {
                    case .fallingShapes:
                        FallingShapesGame(
                            level: gameState.currentLevel,
                            difficulty: gameState.selectedDifficulty,
                            onComplete: handleGameComplete,
                            onFail: handleGameOver
                        )
                    case .trailMatch:
                        TrailMatchGame(
                            level: gameState.currentLevel,
                            difficulty: gameState.selectedDifficulty,
                            onComplete: handleGameComplete,
                            onFail: handleGameOver
                        )
                    case .precisionBounce:
                        PrecisionBounceGame(
                            level: gameState.currentLevel,
                            difficulty: gameState.selectedDifficulty,
                            onComplete: handleGameComplete,
                            onFail: handleGameOver
                        )
                    }
                }
                .id(gameId) // Force recreation when gameId changes
            }
            
            // Game Over overlay
            if showGameOver {
                GameOverOverlay(
                    onRetry: resetGame,
                    onExit: exitGame
                )
            }
            
            // Level Complete overlay
            if showLevelComplete {
                LevelCompleteOverlay(
                    score: finalScore,
                    isPerfect: isPerfect,
                    crystalsEarned: calculateCrystals(),
                    hasNextLevel: hasNextLevel(),
                    onNextLevel: goToNextLevel,
                    onRetry: resetGame,
                    onExit: exitGame
                )
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            gameState.recordGamePlayed()
        }
    }
    
    private func exitGame() {
        presentationMode.wrappedValue.dismiss()
    }
    
    private func handleGameComplete(score: Int, perfect: Bool) {
        finalScore = score
        isPerfect = perfect
        
        if let gameType = gameState.currentGameType {
            gameState.completeLevel(
                gameType: gameType,
                level: gameState.currentLevel,
                difficulty: gameState.selectedDifficulty,
                score: score,
                isPerfect: perfect
            )
        }
        
        withAnimation(.spring()) {
            showLevelComplete = true
        }
    }
    
    private func handleGameOver() {
        withAnimation(.spring()) {
            showGameOver = true
        }
    }
    
    private func resetGame() {
        showGameOver = false
        showLevelComplete = false
        finalScore = 0
        isPerfect = false
        gameId = UUID() // Force game to recreate
        gameState.recordGamePlayed()
    }
    
    private func hasNextLevel() -> Bool {
        guard let gameType = gameState.currentGameType else { return false }
        return gameState.currentLevel < gameType.levelCount
    }
    
    private func goToNextLevel() {
        gameState.currentLevel += 1
        showLevelComplete = false
        finalScore = 0
        isPerfect = false
        gameId = UUID() // Force game to recreate
        gameState.recordGamePlayed()
    }
    
    private func calculateCrystals() -> Int {
        let base = finalScore / 10
        let difficultyBonus = Int(Double(base) * (gameState.selectedDifficulty.multiplier - 1.0))
        let perfectBonus = isPerfect ? base / 2 : 0
        return base + difficultyBonus + perfectBonus
    }
}

// MARK: - Game Over Overlay
struct GameOverOverlay: View {
    let onRetry: () -> Void
    let onExit: () -> Void
    
    @State private var showContent = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture { } // Block touches
            
            VStack(spacing: 24) {
                // Icon
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.2))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.red)
                }
                
                Text("Challenge Failed")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Don't give up! Try again and master the flow.")
                    .font(.subheadline)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                
                VStack(spacing: 12) {
                    PrimaryButton(title: "Try Again") {
                        onRetry()
                    }
                    
                    SecondaryButton(title: "Exit") {
                        onExit()
                    }
                }
                .padding(.horizontal, 40)
                .padding(.top, 10)
            }
            .padding(30)
            .scaleEffect(showContent ? 1 : 0.8)
            .opacity(showContent ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                showContent = true
            }
        }
    }
}

// MARK: - Level Complete Overlay
struct LevelCompleteOverlay: View {
    let score: Int
    let isPerfect: Bool
    let crystalsEarned: Int
    let hasNextLevel: Bool
    let onNextLevel: () -> Void
    let onRetry: () -> Void
    let onExit: () -> Void
    
    @State private var showContent = false
    @State private var crystalBounce = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture { } // Block touches
            
            VStack(spacing: 24) {
                // Success icon
                ZStack {
                    Circle()
                        .fill(AppColors.neonGreen.opacity(0.2))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: isPerfect ? "star.fill" : "checkmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(isPerfect ? AppColors.warmGold : AppColors.neonGreen)
                }
                
                VStack(spacing: 8) {
                    Text(isPerfect ? "Perfect!" : "Level Complete!")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    if isPerfect {
                        Text("Flawless execution!")
                            .font(.subheadline)
                            .foregroundColor(AppColors.warmGold)
                    }
                }
                
                // Stats
                HStack(spacing: 30) {
                    VStack(spacing: 4) {
                        Text("\(score)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Score")
                            .font(.caption)
                            .foregroundColor(AppColors.textSecondary)
                    }
                    
                    VStack(spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: "hexagon.fill")
                                .foregroundColor(AppColors.warmGold)
                                .scaleEffect(crystalBounce ? 1.2 : 1.0)
                            
                            Text("+\(crystalsEarned)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.warmGold)
                        }
                        
                        Text("Crystals")
                            .font(.caption)
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                .padding(.vertical, 20)
                .padding(.horizontal, 40)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.1))
                )
                
                VStack(spacing: 12) {
                    if hasNextLevel {
                        PrimaryButton(title: "Next Level") {
                            onNextLevel()
                        }
                    }
                    
                    SecondaryButton(title: "Play Again") {
                        onRetry()
                    }
                    
                    Button("Exit") {
                        onExit()
                    }
                    .font(.subheadline)
                    .foregroundColor(AppColors.textSecondary)
                    .padding(.top, 8)
                }
                .padding(.horizontal, 40)
            }
            .padding(30)
            .scaleEffect(showContent ? 1 : 0.8)
            .opacity(showContent ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                showContent = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.3).repeatCount(3, autoreverses: true)) {
                    crystalBounce = true
                }
            }
        }
    }
}
