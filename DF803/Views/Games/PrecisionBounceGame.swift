//
//  PrecisionBounceGame.swift
//  DF803
//

import SwiftUI
import Combine

struct PrecisionBounceGame: View {
    let level: Int
    let difficulty: Difficulty
    let onComplete: (Int, Bool) -> Void
    let onFail: () -> Void
    
    @State private var ball: BounceBall?
    @State private var targets: [BounceTarget] = []
    @State private var walls: [BounceWall] = []
    @State private var launchPosition: CGPoint = .zero
    @State private var aimDirection: CGPoint = .zero
    @State private var isAiming = false
    @State private var hasLaunched = false
    @State private var bouncesUsed = 0
    @State private var targetsHit = 0
    @State private var score = 0
    @State private var isPaused = false
    @State private var gameStarted = false
    @State private var showExitConfirm = false
    @State private var trajectoryPoints: [CGPoint] = []
    @State private var gameSize: CGSize = .zero
    @State private var gameEnded = false
    
    @Environment(\.presentationMode) private var presentationMode
    
    private let gameTimer = Timer.publish(every: 0.016, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background
                gameBackground
                
                // Walls
                ForEach(walls) { wall in
                    BounceWallView(wall: wall)
                }
                
                // Targets
                ForEach(targets) { target in
                    BounceTargetView(target: target)
                }
                
                // Trajectory preview
                if isAiming && !hasLaunched {
                    TrajectoryPreview(points: trajectoryPoints)
                }
                
                // Ball
                if let ball = ball {
                    BounceBallView(ball: ball)
                }
                
                // Launch zone
                if !hasLaunched && gameStarted {
                    LaunchZoneView(position: launchPosition)
                }
                
                // UI Overlay
                VStack {
                    gameTopBar
                    
                    Spacer()
                    
                    if !gameStarted {
                        instructionsOverlay
                    }
                }
                
                // Pause overlay
                if isPaused {
                    pauseOverlay
                }
                
                // Exit confirmation
                if showExitConfirm {
                    exitConfirmOverlay
                }
            }
            .onAppear {
                gameSize = geo.size
                setupGame(in: geo.size)
            }
            .onChange(of: geo.size) { newSize in
                gameSize = newSize
            }
            .onReceive(gameTimer) { _ in
                if gameStarted && !isPaused && hasLaunched && !gameEnded && gameSize != .zero {
                    updateBall(in: gameSize)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        handleDrag(at: value.location, in: gameSize)
                    }
                    .onEnded { _ in
                        handleDragEnd(in: gameSize)
                    }
            )
        }
        .ignoresSafeArea()
    }
    
    // MARK: - UI Components
    private var gameBackground: some View {
        ZStack {
            AppColors.deepBlue
                .ignoresSafeArea()
            
            // Grid pattern
            GeometryReader { geo in
                Path { path in
                    for x in stride(from: CGFloat(0), to: geo.size.width, by: 40) {
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: geo.size.height))
                    }
                    for y in stride(from: CGFloat(0), to: geo.size.height, by: 40) {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geo.size.width, y: y))
                    }
                }
                .stroke(Color.white.opacity(0.03), lineWidth: 1)
            }
        }
    }
    
    private var gameTopBar: some View {
        HStack {
            // Back button
            Button {
                if gameStarted {
                    showExitConfirm = true
                } else {
                    presentationMode.wrappedValue.dismiss()
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.white.opacity(0.1)))
            }
            
            Spacer()
            
            // Bounces
            VStack(spacing: 2) {
                Text("Bounces")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                Text("\(bouncesUsed)/\(maxBounces)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(bouncesUsed > maxBounces - 2 ? .red : .white)
            }
            
            Spacer()
            
            // Targets
            VStack(spacing: 2) {
                Text("Targets")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                Text("\(targetsHit)/\(totalTargets)")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.neonGreen)
            }
            
            Spacer()
            
            // Pause button
            Button {
                isPaused.toggle()
            } label: {
                Image(systemName: isPaused ? "play.fill" : "pause.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.white.opacity(0.1)))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
    }
    
    private var instructionsOverlay: some View {
        VStack(spacing: 20) {
            Text("Hit all targets")
                .font(.headline)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            Text("Drag to aim, release to launch")
                .font(.subheadline)
                .foregroundColor(AppColors.textSecondary)
            
            Text("Use bounces wisely!")
                .font(.caption)
                .foregroundColor(AppColors.warmGold)
            
            PrimaryButton(title: "Start") {
                withAnimation {
                    gameStarted = true
                }
            }
            .frame(width: 200)
        }
        .padding(30)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.7))
        )
    }
    
    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture { }
            
            VStack(spacing: 20) {
                Text("Paused")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                VStack(spacing: 12) {
                    PrimaryButton(title: "Resume") {
                        isPaused = false
                    }
                    
                    SecondaryButton(title: "Exit") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .frame(width: 200)
            }
            .padding(30)
        }
    }
    
    private var exitConfirmOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture { }
            
            VStack(spacing: 20) {
                Text("Exit Game?")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Your progress will be lost")
                    .font(.subheadline)
                    .foregroundColor(AppColors.textSecondary)
                
                HStack(spacing: 16) {
                    SecondaryButton(title: "Cancel") {
                        showExitConfirm = false
                    }
                    
                    PrimaryButton(title: "Exit") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .padding(30)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(AppColors.deepBlue)
            )
            .padding(.horizontal, 40)
        }
    }
    
    // MARK: - Game Logic
    private var totalTargets: Int {
        return 2 + level
    }
    
    private var maxBounces: Int {
        switch difficulty {
        case .easy: return 15 + level * 2
        case .medium: return 10 + level
        case .hard: return 5 + level
        }
    }
    
    private var ballSpeed: CGFloat {
        return 8
    }
    
    private func setupGame(in size: CGSize) {
        guard size.width > 0 && size.height > 0 else { return }
        
        // Set launch position
        launchPosition = CGPoint(x: size.width / 2, y: size.height - 120)
        
        // Create walls based on level
        var newWalls: [BounceWall] = []
        
        // Border walls
        let wallThickness: CGFloat = 20
        let topMargin: CGFloat = 140
        
        // Top wall
        newWalls.append(BounceWall(
            id: UUID(),
            position: CGPoint(x: size.width / 2, y: topMargin),
            size: CGSize(width: size.width, height: wallThickness),
            isReflective: true
        ))
        
        // Left wall
        newWalls.append(BounceWall(
            id: UUID(),
            position: CGPoint(x: wallThickness / 2, y: size.height / 2),
            size: CGSize(width: wallThickness, height: size.height),
            isReflective: true
        ))
        
        // Right wall
        newWalls.append(BounceWall(
            id: UUID(),
            position: CGPoint(x: size.width - wallThickness / 2, y: size.height / 2),
            size: CGSize(width: wallThickness, height: size.height),
            isReflective: true
        ))
        
        // Add internal walls for higher levels
        if level >= 2 {
            let internalWallCount = min(level - 1, 3)
            for i in 0..<internalWallCount {
                let y = size.height * (0.3 + CGFloat(i) * 0.2)
                let x = size.width * (i % 2 == 0 ? 0.3 : 0.7)
                let width: CGFloat = 80 + CGFloat(level) * 10
                
                newWalls.append(BounceWall(
                    id: UUID(),
                    position: CGPoint(x: x, y: y),
                    size: CGSize(width: width, height: 15),
                    isReflective: true
                ))
            }
        }
        
        walls = newWalls
        
        // Create targets
        var newTargets: [BounceTarget] = []
        var usedPositions: [CGPoint] = []
        
        for _ in 0..<totalTargets {
            var position: CGPoint
            var attempts = 0
            
            repeat {
                position = CGPoint(
                    x: CGFloat.random(in: 60...(size.width - 60)),
                    y: CGFloat.random(in: (topMargin + 60)...(size.height - 200))
                )
                attempts += 1
            } while (usedPositions.contains { distance($0, position) < 80 } && attempts < 50)
            
            usedPositions.append(position)
            newTargets.append(BounceTarget(
                id: UUID(),
                position: position,
                size: 50,
                isHit: false
            ))
        }
        
        targets = newTargets
    }
    
    private func handleDrag(at point: CGPoint, in size: CGSize) {
        guard gameStarted && !isPaused && !hasLaunched && !gameEnded else { return }
        
        isAiming = true
        
        // Calculate aim direction (opposite to drag for slingshot feel)
        let dx = launchPosition.x - point.x
        let dy = launchPosition.y - point.y
        let length = sqrt(dx * dx + dy * dy)
        
        if length > 10 {
            aimDirection = CGPoint(x: dx / length, y: dy / length)
            // Calculate trajectory preview
            calculateTrajectory(in: size)
        }
    }
    
    private func handleDragEnd(in size: CGSize) {
        guard gameStarted && !isPaused && isAiming && !hasLaunched && !gameEnded else { return }
        
        // Check if we have a valid direction
        let length = sqrt(aimDirection.x * aimDirection.x + aimDirection.y * aimDirection.y)
        guard length > 0.1 else {
            isAiming = false
            return
        }
        
        isAiming = false
        hasLaunched = true
        trajectoryPoints = []
        
        // Create ball with velocity
        ball = BounceBall(
            position: launchPosition,
            velocity: CGPoint(
                x: aimDirection.x * ballSpeed,
                y: aimDirection.y * ballSpeed
            ),
            radius: 15
        )
    }
    
    private func calculateTrajectory(in size: CGSize) {
        var points: [CGPoint] = [launchPosition]
        var pos = launchPosition
        var vel = CGPoint(x: aimDirection.x * ballSpeed, y: aimDirection.y * ballSpeed)
        
        for _ in 0..<100 {
            pos.x += vel.x
            pos.y += vel.y
            
            // Check wall collisions
            for wall in walls {
                if isColliding(pos: pos, radius: 15, wall: wall) {
                    if wall.size.width > wall.size.height {
                        vel.y = -vel.y
                    } else {
                        vel.x = -vel.x
                    }
                }
            }
            
            // Bounds check
            if pos.x < 20 || pos.x > size.width - 20 {
                vel.x = -vel.x
            }
            if pos.y < 140 || pos.y > size.height {
                break
            }
            
            points.append(pos)
        }
        
        trajectoryPoints = points
    }
    
    private func updateBall(in size: CGSize) {
        guard var currentBall = ball else { return }
        
        // Update position
        currentBall.position.x += currentBall.velocity.x
        currentBall.position.y += currentBall.velocity.y
        
        // Check wall collisions
        for wall in walls {
            if isColliding(pos: currentBall.position, radius: currentBall.radius, wall: wall) {
                if wall.size.width > wall.size.height {
                    currentBall.velocity.y = -currentBall.velocity.y
                    // Move ball out of wall
                    if currentBall.velocity.y > 0 {
                        currentBall.position.y = wall.position.y + wall.size.height / 2 + currentBall.radius
                    } else {
                        currentBall.position.y = wall.position.y - wall.size.height / 2 - currentBall.radius
                    }
                } else {
                    currentBall.velocity.x = -currentBall.velocity.x
                    // Move ball out of wall
                    if currentBall.velocity.x > 0 {
                        currentBall.position.x = wall.position.x + wall.size.width / 2 + currentBall.radius
                    } else {
                        currentBall.position.x = wall.position.x - wall.size.width / 2 - currentBall.radius
                    }
                }
                
                bouncesUsed += 1
                
                // Haptic feedback
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
                
                if bouncesUsed > maxBounces && !gameEnded {
                    gameEnded = true
                    onFail()
                    return
                }
            }
        }
        
        // Check target collisions
        for i in targets.indices {
            if !targets[i].isHit {
                if distance(currentBall.position, targets[i].position) < (currentBall.radius + targets[i].size / 2) {
                    targets[i].isHit = true
                    targetsHit += 1
                    score += 100
                    
                    // Haptic feedback
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                    
                    // Check win
                    if targetsHit >= totalTargets && !gameEnded {
                        gameEnded = true
                        let isPerfect = bouncesUsed <= maxBounces / 2
                        ball = currentBall
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onComplete(score + (maxBounces - bouncesUsed) * 10, isPerfect)
                        }
                        return
                    }
                }
            }
        }
        
        // Check if ball fell off screen
        if currentBall.position.y > size.height + 50 {
            // Reset ball for next shot
            ball = nil
            hasLaunched = false
            
            if targetsHit < totalTargets && bouncesUsed >= maxBounces && !gameEnded {
                gameEnded = true
                onFail()
            }
        }
        
        ball = currentBall
    }
    
    private func isColliding(pos: CGPoint, radius: CGFloat, wall: BounceWall) -> Bool {
        let halfWidth = wall.size.width / 2
        let halfHeight = wall.size.height / 2
        
        let closestX = max(wall.position.x - halfWidth, min(pos.x, wall.position.x + halfWidth))
        let closestY = max(wall.position.y - halfHeight, min(pos.y, wall.position.y + halfHeight))
        
        let dx = pos.x - closestX
        let dy = pos.y - closestY
        
        return (dx * dx + dy * dy) < (radius * radius)
    }
    
    private func distance(_ p1: CGPoint, _ p2: CGPoint) -> CGFloat {
        let dx = p1.x - p2.x
        let dy = p1.y - p2.y
        return sqrt(dx * dx + dy * dy)
    }
}

// MARK: - Models
struct BounceBall {
    var position: CGPoint
    var velocity: CGPoint
    let radius: CGFloat
}

struct BounceTarget: Identifiable {
    let id: UUID
    let position: CGPoint
    let size: CGFloat
    var isHit: Bool
}

struct BounceWall: Identifiable {
    let id: UUID
    let position: CGPoint
    let size: CGSize
    let isReflective: Bool
}

// MARK: - Views
struct BounceBallView: View {
    let ball: BounceBall
    
    var body: some View {
        ZStack {
            // Glow
            Circle()
                .fill(AppColors.neonGreen.opacity(0.4))
                .frame(width: ball.radius * 3, height: ball.radius * 3)
                .blur(radius: 10)
            
            // Ball
            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppColors.neonGreen, AppColors.neonGreen.opacity(0.7)],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: ball.radius
                    )
                )
                .frame(width: ball.radius * 2, height: ball.radius * 2)
            
            Circle()
                .stroke(Color.white.opacity(0.5), lineWidth: 2)
                .frame(width: ball.radius * 2, height: ball.radius * 2)
        }
        .position(ball.position)
    }
}

struct BounceTargetView: View {
    let target: BounceTarget
    
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            if !target.isHit {
                // Outer glow
                Circle()
                    .fill(AppColors.warmGold.opacity(0.2))
                    .frame(width: target.size * 1.5, height: target.size * 1.5)
                    .scaleEffect(pulseScale)
                    .blur(radius: 8)
                
                // Target ring
                Circle()
                    .stroke(AppColors.warmGold.opacity(0.5), lineWidth: 3)
                    .frame(width: target.size, height: target.size)
                
                Circle()
                    .stroke(AppColors.warmGold, lineWidth: 2)
                    .frame(width: target.size * 0.6, height: target.size * 0.6)
                
                Circle()
                    .fill(AppColors.warmGold)
                    .frame(width: target.size * 0.2, height: target.size * 0.2)
            } else {
                // Hit indicator
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: target.size * 0.6))
                    .foregroundColor(AppColors.neonGreen)
            }
        }
        .position(target.position)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                pulseScale = 1.2
            }
        }
    }
}

struct BounceWallView: View {
    let wall: BounceWall
    
    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(
                LinearGradient(
                    colors: [Color.white.opacity(0.2), Color.white.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: wall.size.width, height: wall.size.height)
            .position(wall.position)
    }
}

struct LaunchZoneView: View {
    let position: CGPoint
    
    @State private var ringScale: CGFloat = 0.8
    
    var body: some View {
        ZStack {
            // Outer ring
            Circle()
                .stroke(AppColors.neonGreen.opacity(0.3), lineWidth: 2)
                .frame(width: 80, height: 80)
                .scaleEffect(ringScale)
            
            // Inner ring
            Circle()
                .stroke(AppColors.neonGreen.opacity(0.6), lineWidth: 3)
                .frame(width: 50, height: 50)
            
            // Center dot
            Circle()
                .fill(AppColors.neonGreen)
                .frame(width: 20, height: 20)
        }
        .position(position)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                ringScale = 1.1
            }
        }
    }
}

struct TrajectoryPreview: View {
    let points: [CGPoint]
    
    var body: some View {
        Path { path in
            guard !points.isEmpty else { return }
            path.move(to: points[0])
            for point in points.dropFirst() {
                path.addLine(to: point)
            }
        }
        .stroke(
            Color.white.opacity(0.3),
            style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 4])
        )
    }
}
