//
//  AppColors.swift
//  DF803
//

import SwiftUI

struct AppColors {
    static let deepBlue = Color("DeepBlue")
    static let neonGreen = Color("NeonGreen")
    static let warmGold = Color("WarmGold")
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    
    static let backgroundGradient = LinearGradient(
        colors: [deepBlue, deepBlue.opacity(0.9)],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let cardGradient = LinearGradient(
        colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let accentGradient = LinearGradient(
        colors: [neonGreen, neonGreen.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let goldGradient = LinearGradient(
        colors: [warmGold, warmGold.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - View Extensions
extension View {
    func appBackground() -> some View {
        self.background(
            ZStack {
                AppColors.deepBlue
                    .ignoresSafeArea()
                
                // Subtle geometric pattern
                GeometryReader { geo in
                    ForEach(0..<6, id: \.self) { i in
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        AppColors.neonGreen.opacity(0.05),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: geo.size.width * 0.4
                                )
                            )
                            .frame(width: geo.size.width * 0.6, height: geo.size.width * 0.6)
                            .offset(
                                x: CGFloat.random(in: -100...geo.size.width),
                                y: CGFloat(i) * geo.size.height / 5
                            )
                    }
                }
            }
        )
    }
    
    func cardStyle() -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(AppColors.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
            .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
    
    func primaryButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(AppColors.deepBlue)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppColors.accentGradient)
            )
            .shadow(color: AppColors.neonGreen.opacity(0.3), radius: 10, x: 0, y: 5)
    }
    
    func secondaryButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(AppColors.warmGold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppColors.warmGold, lineWidth: 2)
            )
    }
}


