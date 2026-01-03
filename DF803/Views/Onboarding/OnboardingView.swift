//
//  OnboardingView.swift
//  DF803
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var gameState: GameState
    @State private var currentPage = 0
    @State private var showContent = false
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Master the Flow",
            description: "Train your focus and reaction through carefully designed gravity challenges",
            icon: "waveform.path.ecg",
            accentColor: AppColors.neonGreen
        ),
        OnboardingPage(
            title: "Control Trajectories",
            description: "Guide objects through gravitational fields, predict paths, and reach your targets",
            icon: "arrow.triangle.branch",
            accentColor: AppColors.warmGold
        ),
        OnboardingPage(
            title: "Unlock Achievements",
            description: "Progress through levels, earn crystals, and collect badges as you improve",
            icon: "hexagon.fill",
            accentColor: AppColors.neonGreen
        )
    ]
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    if currentPage < pages.count - 1 {
                        Button("Skip") {
                            completeOnboarding()
                        }
                        .font(.subheadline)
                        .foregroundColor(AppColors.textSecondary)
                        .padding()
                    }
                }
                .frame(height: 50)
                
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index], isActive: currentPage == index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
                
                // Page indicators
                HStack(spacing: 10) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? AppColors.neonGreen : Color.white.opacity(0.3))
                            .frame(width: index == currentPage ? 10 : 8, height: index == currentPage ? 10 : 8)
                            .animation(.spring(), value: currentPage)
                    }
                }
                .padding(.bottom, 30)
                
                // Action button
                VStack(spacing: 16) {
                    if currentPage == pages.count - 1 {
                        PrimaryButton(title: "Get Started") {
                            completeOnboarding()
                        }
                    } else {
                        PrimaryButton(title: "Continue") {
                            withAnimation {
                                currentPage += 1
                            }
                        }
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .opacity(showContent ? 1 : 0)
        .onAppear {
            withAnimation(.easeIn(duration: 0.5)) {
                showContent = true
            }
        }
    }
    
    private func completeOnboarding() {
        withAnimation(.easeOut(duration: 0.3)) {
            showContent = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            gameState.hasCompletedOnboarding = true
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let icon: String
    let accentColor: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let isActive: Bool
    
    @State private var iconScale: CGFloat = 0.5
    @State private var iconRotation: Double = -30
    @State private var textOpacity: Double = 0
    @State private var orbsVisible = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated icon container
            ZStack {
                // Glowing orbs
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [page.accentColor.opacity(0.4), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)
                        .offset(
                            x: orbsVisible ? CGFloat(cos(Double(i) * 2.1)) * 40 : 0,
                            y: orbsVisible ? CGFloat(sin(Double(i) * 2.1)) * 40 : 0
                        )
                        .blur(radius: 20)
                }
                
                // Main icon circle
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [page.accentColor.opacity(0.3), page.accentColor.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 140, height: 140)
                    
                    Circle()
                        .stroke(page.accentColor.opacity(0.5), lineWidth: 2)
                        .frame(width: 140, height: 140)
                    
                    Image(systemName: page.icon)
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                }
                .scaleEffect(iconScale)
                .rotationEffect(.degrees(iconRotation))
            }
            .frame(height: 200)
            
            // Text content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.body)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(textOpacity)
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 30)
        .onChange(of: isActive) { active in
            if active {
                animateIn()
            } else {
                resetAnimation()
            }
        }
        .onAppear {
            if isActive {
                animateIn()
            }
        }
    }
    
    private func animateIn() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
            iconScale = 1.0
            iconRotation = 0
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
            textOpacity = 1.0
        }
        withAnimation(.easeInOut(duration: 1.5).delay(0.3)) {
            orbsVisible = true
        }
    }
    
    private func resetAnimation() {
        iconScale = 0.5
        iconRotation = -30
        textOpacity = 0
        orbsVisible = false
    }
}

