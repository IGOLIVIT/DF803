//
//  DifficultySelectionView.swift
//  DF803
//

import SwiftUI

struct DifficultySelectionView: View {
    @ObservedObject var gameState: GameState
    let gameType: MiniGameType
    
    @Environment(\.presentationMode) private var presentationMode
    @State private var navigateToGame = false
    @State private var showContent = false
    
    var body: some View {
        ZStack {
            // Background with game-specific gradient
            ZStack {
                AppColors.deepBlue
                    .ignoresSafeArea()
                
                GeometryReader { geo in
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        gameType.gradient[i % gameType.gradient.count].opacity(0.2),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: geo.size.width * 0.5
                                )
                            )
                            .frame(width: geo.size.width * 0.8, height: geo.size.width * 0.8)
                            .offset(
                                x: CGFloat(i) * 100 - 50,
                                y: geo.size.height * 0.2 + CGFloat(i) * 150
                            )
                            .blur(radius: 40)
                    }
                }
            }
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 16) {
                        // Game icon
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: gameType.gradient,
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: gameType.icon)
                                .font(.largeTitle)
                                .foregroundColor(.white)
                        }
                        
                        Text(gameType.rawValue)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text(gameType.description)
                            .font(.subheadline)
                            .foregroundColor(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                    .padding(.top, 20)
                    
                    // Difficulty selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Select Difficulty")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 4)
                        
                        ForEach(Difficulty.allCases, id: \.self) { difficulty in
                            DifficultyCard(
                                difficulty: difficulty,
                                isSelected: gameState.selectedDifficulty == difficulty
                            ) {
                                withAnimation(.spring(response: 0.3)) {
                                    gameState.selectedDifficulty = difficulty
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Levels grid
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Select Level")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 4)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(1...gameType.levelCount, id: \.self) { level in
                                LevelButton(
                                    level: level,
                                    isUnlocked: gameState.isLevelUnlocked(gameType: gameType, level: level),
                                    isCompleted: gameState.isLevelCompleted(gameType: gameType, level: level, difficulty: gameState.selectedDifficulty)
                                ) {
                                    gameState.currentGameType = gameType
                                    gameState.currentLevel = level
                                    navigateToGame = true
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 100)
                }
            }
            
            // Navigation link
            NavigationLink(
                destination: GameContainerView(gameState: gameState),
                isActive: $navigateToGame
            ) {
                EmptyView()
            }
            .hidden()
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .opacity(showContent ? 1 : 0)
        .onAppear {
            withAnimation(.easeIn(duration: 0.3)) {
                showContent = true
            }
        }
    }
}

// MARK: - Difficulty Card
struct DifficultyCard: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        PressableButton(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(difficultyColor.opacity(0.2))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: difficulty.icon)
                        .font(.title3)
                        .foregroundColor(difficultyColor)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(difficulty.rawValue)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(difficulty.description)
                        .font(.caption)
                        .foregroundColor(AppColors.textSecondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                // Selection indicator
                ZStack {
                    Circle()
                        .stroke(isSelected ? difficultyColor : Color.white.opacity(0.3), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if isSelected {
                        Circle()
                            .fill(difficultyColor)
                            .frame(width: 14, height: 14)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? difficultyColor.opacity(0.15) : Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? difficultyColor.opacity(0.5) : Color.clear, lineWidth: 1)
                    )
            )
        }
    }
    
    private var difficultyColor: Color {
        switch difficulty {
        case .easy: return AppColors.neonGreen
        case .medium: return AppColors.warmGold
        case .hard: return Color.red
        }
    }
}
