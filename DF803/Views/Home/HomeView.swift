//
//  HomeView.swift
//  DF803
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var gameState: GameState
    @State private var selectedGame: MiniGameType?
    @State private var showSettings = false
    @State private var showContent = false
    @State private var crystalPulse = false
    @State private var navigateToGame = false
    
    var body: some View {
        NavigationView {
            ZStack {
                GeometricBackground()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header
                        headerSection
                        
                        // Stats bar
                        statsBar
                        
                        // Games section
                        gamesSection
                        
                        // Achievements preview
                        achievementsPreview
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 100)
                }
                
                // Navigation link
                NavigationLink(
                    destination: Group {
                        if let game = selectedGame {
                            DifficultySelectionView(gameState: gameState, gameType: game)
                        }
                    },
                    isActive: $navigateToGame
                ) {
                    EmptyView()
                }
                .hidden()
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showSettings) {
                SettingsView(gameState: gameState)
            }
            .opacity(showContent ? 1 : 0)
            .onAppear {
                withAnimation(.easeIn(duration: 0.4)) {
                    showContent = true
                }
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    crystalPulse = true
                }
            }
        }
        .navigationViewStyle(.stack)
    }
    
    // MARK: - Header
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome Back")
                    .font(.subheadline)
                    .foregroundColor(AppColors.textSecondary)
                
                Text("Ready to Train?")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            IconButton(icon: "gearshape.fill") {
                showSettings = true
            }
        }
        .padding(.top, 10)
    }
    
    // MARK: - Stats Bar
    private var statsBar: some View {
        HStack(spacing: 16) {
            // Crystals
            HStack(spacing: 8) {
                Image(systemName: "hexagon.fill")
                    .foregroundColor(AppColors.warmGold)
                    .scaleEffect(crystalPulse ? 1.1 : 1.0)
                
                Text("\(gameState.statistics.totalCrystals)")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.1))
            )
            
            // Achievements
            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .foregroundColor(AppColors.neonGreen)
                
                Text("\(gameState.unlockedAchievementsCount)/\(gameState.achievements.count)")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.1))
            )
            
            Spacer()
        }
    }
    
    // MARK: - Games Section
    private var gamesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Gravity Challenges")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            ForEach(MiniGameType.allCases) { game in
                GameCardButton(
                    gameType: game,
                    completedLevels: gameState.completedLevelsCount(for: game)
                ) {
                    selectedGame = game
                    navigateToGame = true
                }
            }
        }
    }
    
    // MARK: - Achievements Preview
    private var achievementsPreview: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Achievements")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            let unlockedAchievements = gameState.achievements.filter { $0.isUnlocked }
            
            if unlockedAchievements.isEmpty {
                // No achievements yet
                VStack(spacing: 12) {
                    Image(systemName: "trophy")
                        .font(.system(size: 40))
                        .foregroundColor(AppColors.textSecondary)
                    
                    Text("Complete levels to unlock achievements")
                        .font(.subheadline)
                        .foregroundColor(AppColors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
                .cardStyle()
            } else {
                // Show recent achievements
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(unlockedAchievements.prefix(5)) { achievement in
                            AchievementBadge(achievement: achievement)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Achievement Badge
struct AchievementBadge: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.warmGold, AppColors.warmGold.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                
                Image(systemName: achievement.icon)
                    .font(.title2)
                    .foregroundColor(.white)
            }
            
            Text(achievement.title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(width: 80)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.08))
        )
    }
}
