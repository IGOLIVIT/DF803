//
//  PressableButton.swift
//  DF803
//

import SwiftUI

struct PressableButton<Content: View>: View {
    let action: () -> Void
    let content: Content
    
    @State private var isPressed = false
    
    init(action: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.action = action
        self.content = content()
    }
    
    var body: some View {
        content
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPressed {
                            isPressed = true
                            let generator = UIImpactFeedbackGenerator(style: .light)
                            generator.impactOccurred()
                        }
                    }
                    .onEnded { _ in
                        isPressed = false
                        action()
                    }
            )
    }
}

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        PressableButton(action: action) {
            Text(title)
                .primaryButtonStyle()
        }
    }
}

struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        PressableButton(action: action) {
            Text(title)
                .secondaryButtonStyle()
        }
    }
}

struct IconButton: View {
    let icon: String
    let action: () -> Void
    var color: Color = AppColors.textPrimary
    
    var body: some View {
        PressableButton(action: action) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Color.white.opacity(0.1))
                )
        }
    }
}

// MARK: - Game Card Button
struct GameCardButton: View {
    let gameType: MiniGameType
    let completedLevels: Int
    let action: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        PressableButton(action: action) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: gameType.gradient,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 56, height: 56)
                        
                        Image(systemName: gameType.icon)
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    // Progress indicator
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(completedLevels)/\(gameType.levelCount)")
                            .font(.headline)
                            .foregroundColor(AppColors.neonGreen)
                        
                        Text("Levels")
                            .font(.caption)
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                
                // Title
                Text(gameType.rawValue)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                // Description
                Text(gameType.description)
                    .font(.subheadline)
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                
                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 6)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AppColors.neonGreen)
                            .frame(width: geo.size.width * CGFloat(completedLevels) / CGFloat(gameType.levelCount), height: 6)
                    }
                }
                .frame(height: 6)
            }
            .padding(20)
            .cardStyle()
        }
    }
}

// MARK: - Level Button
struct LevelButton: View {
    let level: Int
    let isUnlocked: Bool
    let isCompleted: Bool
    let action: () -> Void
    
    var body: some View {
        PressableButton(action: {
            if isUnlocked {
                action()
            }
        }) {
            ZStack {
                if isUnlocked {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            isCompleted ?
                            LinearGradient(colors: [AppColors.neonGreen, AppColors.neonGreen.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                            LinearGradient(colors: [Color.white.opacity(0.15), Color.white.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                }
                
                VStack(spacing: 4) {
                    if isUnlocked {
                        Text("\(level)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(isCompleted ? AppColors.deepBlue : .white)
                        
                        if isCompleted {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(AppColors.deepBlue)
                        }
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.title3)
                            .foregroundColor(Color.white.opacity(0.3))
                    }
                }
            }
            .frame(height: 80)
        }
        .disabled(!isUnlocked)
    }
}


