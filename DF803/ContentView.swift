//
//  ContentView.swift
//  DF803
//
//  Created by IGOR on 30/12/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var gameState = GameState.shared
    @State private var isLoading = true
    
    var body: some View {
        ZStack {
            if isLoading {
                // Splash screen
                SplashView()
            } else if !gameState.hasCompletedOnboarding {
                // Onboarding
                OnboardingView(gameState: gameState)
                    .transition(.opacity)
            } else {
                // Main app
                HomeView(gameState: gameState)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isLoading)
        .animation(.easeInOut(duration: 0.5), value: gameState.hasCompletedOnboarding)
        .onAppear {
            // Simulate brief loading
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation {
                    isLoading = false
                }
            }
        }
    }
}

// MARK: - Splash View
struct SplashView: View {
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var orbsVisible = false
    
    var body: some View {
        ZStack {
            AppColors.deepBlue
                .ignoresSafeArea()
            
            // Animated orbs
            GeometryReader { geo in
                ForEach(0..<4, id: \.self) { i in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    (i % 2 == 0 ? AppColors.neonGreen : AppColors.warmGold).opacity(0.2),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geo.size.width * 0.4
                            )
                        )
                        .frame(width: geo.size.width * 0.6, height: geo.size.width * 0.6)
                        .offset(
                            x: orbsVisible ? orbPosition(for: i, in: geo.size).x : geo.size.width / 2,
                            y: orbsVisible ? orbPosition(for: i, in: geo.size).y : geo.size.height / 2
                        )
                        .blur(radius: 30)
                }
            }
            
            // Logo
            VStack(spacing: 20) {
                ZStack {
                    // Outer ring
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [AppColors.neonGreen, AppColors.warmGold],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 4
                        )
                        .frame(width: 100, height: 100)
                    
                    // Inner icon
                    Image(systemName: "arrow.triangle.branch")
                        .font(.system(size: 40))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.neonGreen, AppColors.warmGold],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)
                
                // Loading indicator
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.neonGreen))
                    .scaleEffect(1.2)
                    .opacity(logoOpacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            withAnimation(.easeOut(duration: 1.0).delay(0.2)) {
                orbsVisible = true
            }
        }
    }
    
    private func orbPosition(for index: Int, in size: CGSize) -> CGPoint {
        let positions: [CGPoint] = [
            CGPoint(x: size.width * 0.2, y: size.height * 0.3),
            CGPoint(x: size.width * 0.7, y: size.height * 0.2),
            CGPoint(x: size.width * 0.1, y: size.height * 0.7),
            CGPoint(x: size.width * 0.8, y: size.height * 0.6)
        ]
        return positions[index % positions.count]
    }
}

#Preview {
    ContentView()
}
