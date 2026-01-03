//
//  SettingsView.swift
//  DF803
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var gameState: GameState
    @Environment(\.presentationMode) private var presentationMode
    @State private var showResetConfirm = false
    @State private var showContent = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AppColors.deepBlue
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Statistics Section
                        statisticsSection
                        
                        // Achievements Section
                        achievementsSection
                        
                        // Reset Section
                        resetSection
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(AppColors.neonGreen)
                }
            }
            .alert(isPresented: $showResetConfirm) {
                Alert(
                    title: Text("Reset All Progress?"),
                    message: Text("This will erase all your progress, achievements, and statistics. This action cannot be undone."),
                    primaryButton: .destructive(Text("Reset")) {
                        gameState.resetAllProgress()
                        presentationMode.wrappedValue.dismiss()
                    },
                    secondaryButton: .cancel()
                )
            }
            .opacity(showContent ? 1 : 0)
            .onAppear {
                withAnimation(.easeIn(duration: 0.3)) {
                    showContent = true
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - Statistics Section
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Progress")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    title: "Games Played",
                    value: "\(gameState.statistics.gamesPlayed)",
                    icon: "gamecontroller.fill",
                    color: AppColors.neonGreen
                )
                
                StatCard(
                    title: "Levels Completed",
                    value: "\(gameState.statistics.levelsCompleted)",
                    icon: "flag.fill",
                    color: AppColors.warmGold
                )
                
                StatCard(
                    title: "Total Crystals",
                    value: "\(gameState.statistics.totalCrystals)",
                    icon: "hexagon.fill",
                    color: AppColors.warmGold
                )
                
                StatCard(
                    title: "Perfect Runs",
                    value: "\(gameState.statistics.perfectRuns)",
                    icon: "star.fill",
                    color: AppColors.neonGreen
                )
                
                StatCard(
                    title: "Best Streak",
                    value: "\(gameState.statistics.bestStreak)",
                    icon: "flame.fill",
                    color: .orange
                )
                
                StatCard(
                    title: "Achievements",
                    value: "\(gameState.unlockedAchievementsCount)",
                    icon: "trophy.fill",
                    color: AppColors.warmGold
                )
            }
        }
    }
    
    // MARK: - Achievements Section
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Achievements")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                ForEach(gameState.achievements) { achievement in
                    AchievementRow(achievement: achievement)
                }
            }
        }
    }
    
    // MARK: - Reset Section
    private var resetSection: some View {
        VStack(spacing: 16) {
            Divider()
                .background(Color.white.opacity(0.2))
            
            Button {
                showResetConfirm = true
            } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Reset All Progress")
                }
                .font(.headline)
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.red.opacity(0.5), lineWidth: 1)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.red.opacity(0.1))
                        )
                )
            }
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                
                Spacer()
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(value)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text(title)
                        .font(.caption)
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Spacer()
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

// MARK: - Achievement Row
struct AchievementRow: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        achievement.isUnlocked ?
                        LinearGradient(colors: [AppColors.warmGold, AppColors.warmGold.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                        LinearGradient(colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 48, height: 48)
                
                Image(systemName: achievement.icon)
                    .font(.title3)
                    .foregroundColor(achievement.isUnlocked ? .white : Color.gray)
            }
            
            // Text
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.headline)
                    .foregroundColor(achievement.isUnlocked ? .white : Color.gray)
                
                Text(achievement.description)
                    .font(.caption)
                    .foregroundColor(achievement.isUnlocked ? AppColors.textSecondary : Color.gray.opacity(0.6))
                    .lineLimit(2)
            }
            
            Spacer()
            
            // Status
            if achievement.isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(AppColors.neonGreen)
            } else {
                Image(systemName: "lock.fill")
                    .font(.title3)
                    .foregroundColor(Color.gray.opacity(0.5))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(achievement.isUnlocked ? 0.08 : 0.04))
        )
    }
}
