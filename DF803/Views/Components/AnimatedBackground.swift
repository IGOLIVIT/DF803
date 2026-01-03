//
//  AnimatedBackground.swift
//  DF803
//

import SwiftUI

struct AnimatedBackground: View {
    @State private var animationPhase: CGFloat = 0
    let colors: [Color]
    
    init(colors: [Color] = [AppColors.neonGreen, AppColors.warmGold]) {
        self.colors = colors
    }
    
    var body: some View {
        ZStack {
            AppColors.deepBlue
                .ignoresSafeArea()
            
            // Animated gradient orbs
            GeometryReader { geo in
                ForEach(0..<4, id: \.self) { index in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    colors[index % colors.count].opacity(0.15),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geo.size.width * 0.5
                            )
                        )
                        .frame(width: geo.size.width * 0.8, height: geo.size.width * 0.8)
                        .offset(
                            x: orbOffset(for: index, in: geo.size).x,
                            y: orbOffset(for: index, in: geo.size).y
                        )
                        .blur(radius: 30)
                }
            }
            
            // Floating particles
            FloatingParticles()
        }
        .onAppear {
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                animationPhase = 1
            }
        }
    }
    
    private func orbOffset(for index: Int, in size: CGSize) -> CGPoint {
        let phase = animationPhase + CGFloat(index) * 0.25
        let x = sin(phase * .pi * 2) * size.width * 0.3 + size.width * 0.3
        let y = cos(phase * .pi * 2) * size.height * 0.2 + size.height * CGFloat(index) / 4
        return CGPoint(x: x, y: y)
    }
}

struct FloatingParticles: View {
    @State private var particles: [Particle] = []
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color.opacity(particle.opacity))
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                }
            }
            .onAppear {
                generateParticles(in: geo.size)
                animateParticles(in: geo.size)
            }
        }
    }
    
    private func generateParticles(in size: CGSize) {
        particles = (0..<20).map { _ in
            Particle(
                position: CGPoint(
                    x: CGFloat.random(in: 0...size.width),
                    y: CGFloat.random(in: 0...size.height)
                ),
                size: CGFloat.random(in: 2...6),
                color: [AppColors.neonGreen, AppColors.warmGold, .white].randomElement()!,
                opacity: Double.random(in: 0.2...0.5),
                velocity: CGPoint(
                    x: CGFloat.random(in: -0.5...0.5),
                    y: CGFloat.random(in: (-1.0)...(-0.3))
                )
            )
        }
    }
    
    private func animateParticles(in size: CGSize) {
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            for i in particles.indices {
                particles[i].position.x += particles[i].velocity.x
                particles[i].position.y += particles[i].velocity.y
                
                if particles[i].position.y < -10 {
                    particles[i].position.y = size.height + 10
                    particles[i].position.x = CGFloat.random(in: 0...size.width)
                }
            }
        }
    }
}

struct Particle: Identifiable {
    let id = UUID()
    var position: CGPoint
    let size: CGFloat
    let color: Color
    let opacity: Double
    let velocity: CGPoint
}

// MARK: - Geometric Shapes Background
struct GeometricBackground: View {
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            AppColors.deepBlue
                .ignoresSafeArea()
            
            GeometryReader { geo in
                // Large rotating hexagon
                RegularPolygon(sides: 6)
                    .stroke(AppColors.neonGreen.opacity(0.1), lineWidth: 2)
                    .frame(width: geo.size.width * 0.8, height: geo.size.width * 0.8)
                    .rotationEffect(.degrees(rotation))
                    .position(x: geo.size.width * 0.5, y: geo.size.height * 0.3)
                
                // Medium triangle
                RegularPolygon(sides: 3)
                    .stroke(AppColors.warmGold.opacity(0.1), lineWidth: 1.5)
                    .frame(width: geo.size.width * 0.5, height: geo.size.width * 0.5)
                    .rotationEffect(.degrees(-rotation * 0.7))
                    .position(x: geo.size.width * 0.7, y: geo.size.height * 0.7)
                
                // Small diamond
                RegularPolygon(sides: 4)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    .frame(width: geo.size.width * 0.3, height: geo.size.width * 0.3)
                    .rotationEffect(.degrees(rotation * 1.2 + 45))
                    .position(x: geo.size.width * 0.2, y: geo.size.height * 0.6)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 60).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

struct RegularPolygon: Shape {
    let sides: Int
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let angle = .pi * 2 / CGFloat(sides)
        
        for i in 0..<sides {
            let x = center.x + radius * cos(angle * CGFloat(i) - .pi / 2)
            let y = center.y + radius * sin(angle * CGFloat(i) - .pi / 2)
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

