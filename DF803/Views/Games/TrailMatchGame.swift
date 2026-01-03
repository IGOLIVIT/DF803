//
//  TrailMatchGame.swift
//  DF803
//

import SwiftUI
import Combine

struct TrailMatchGame: View {
    let level: Int
    let difficulty: Difficulty
    let onComplete: (Int, Bool) -> Void
    let onFail: () -> Void
    
    @State private var points: [TrailPoint] = []
    @State private var connections: [Connection] = []
    @State private var currentPath: [CGPoint] = []
    @State private var selectedPoint: TrailPoint?
    @State private var score = 0
    @State private var timeRemaining: Double = 60
    @State private var isPaused = false
    @State private var gameStarted = false
    @State private var showExitConfirm = false
    @State private var connectionsMade = 0
    @State private var obstacles: [Obstacle] = []
    @State private var gameSize: CGSize = .zero
    @State private var gameEnded = false
    
    @Environment(\.presentationMode) private var presentationMode
    
    private let gameTimer = Timer.publish(every: 0.016, on: .main, in: .common).autoconnect()
    private let countdownTimer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background
                gameBackground
                
                // Draw existing connections
                ForEach(connections) { connection in
                    ConnectionLine(connection: connection)
                }
                
                // Draw current path
                if !currentPath.isEmpty {
                    CurrentPathLine(path: currentPath)
                }
                
                // Obstacles
                ForEach(obstacles) { obstacle in
                    ObstacleView(obstacle: obstacle)
                }
                
                // Points
                ForEach(points) { point in
                    TrailPointView(
                        point: point,
                        isSelected: selectedPoint?.id == point.id,
                        isConnected: isPointConnected(point)
                    )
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
                if gameStarted && !isPaused && !gameEnded && gameSize != .zero {
                    updatePoints(in: gameSize)
                }
            }
            .onReceive(countdownTimer) { _ in
                if gameStarted && !isPaused && !gameEnded {
                    timeRemaining -= 0.1
                    if timeRemaining <= 0 {
                        gameEnded = true
                        if connectionsMade >= requiredConnections {
                            let isPerfect = connectionsMade >= totalPossibleConnections
                            onComplete(score + Int(max(0, timeRemaining)) * 5, isPerfect)
                        } else {
                            onFail()
                        }
                    }
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        handleDrag(at: value.location, in: gameSize)
                    }
                    .onEnded { _ in
                        handleDragEnd()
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
            
            // Flow lines visualization
            GeometryReader { geo in
                ForEach(0..<8, id: \.self) { i in
                    Path { path in
                        let startY = geo.size.height * CGFloat(i + 1) / 9
                        path.move(to: CGPoint(x: 0, y: startY))
                        
                        for x in stride(from: CGFloat(0), to: geo.size.width, by: 20) {
                            let y = startY + sin(x / 50 + CGFloat(i)) * 10
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                    .stroke(Color.white.opacity(0.03), lineWidth: 1)
                }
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
            
            // Timer
            VStack(spacing: 2) {
                Text("Time")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                Text(String(format: "%.1f", max(0, timeRemaining)))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(timeRemaining < 10 ? .red : .white)
            }
            
            Spacer()
            
            // Connections
            VStack(spacing: 2) {
                Text("Links")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                Text("\(connectionsMade)/\(requiredConnections)")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.warmGold)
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
            Text("Connect matching points")
                .font(.headline)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            Text("Draw lines between points of the same color")
                .font(.subheadline)
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
            
            if level >= 2 {
                Text("Avoid obstacles!")
                    .font(.caption)
                    .foregroundColor(.red)
            }
            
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
    private var requiredConnections: Int {
        // Ensure required connections don't exceed possible connections
        let pairCount = min((3 + level) * 2, 10) / 2
        return min(3 + level, pairCount)
    }
    
    private var totalPossibleConnections: Int {
        return points.count / 2
    }
    
    private var baseTime: Double {
        switch difficulty {
        case .easy: return 90
        case .medium: return 60
        case .hard: return 40
        }
    }
    
    private var pointSpeed: CGFloat {
        switch difficulty {
        case .easy: return 0.3
        case .medium: return 0.6
        case .hard: return 1.0
        }
    }
    
    private func setupGame(in size: CGSize) {
        guard size.width > 0 && size.height > 0 else { return }
        
        timeRemaining = baseTime
        
        let colors: [Color] = [AppColors.neonGreen, AppColors.warmGold, .cyan, .pink, .purple]
        let pointCount = min((3 + level) * 2, 10)
        let pairCount = pointCount / 2
        
        var newPoints: [TrailPoint] = []
        var usedPositions: [CGPoint] = []
        
        // Create pairs of matching points
        for i in 0..<pairCount {
            let color = colors[i % colors.count]
            
            // First point of pair
            let pos1 = randomPosition(in: size, avoiding: usedPositions)
            usedPositions.append(pos1)
            newPoints.append(TrailPoint(
                id: UUID(),
                position: pos1,
                velocity: randomVelocity(),
                color: color,
                pairId: i
            ))
            
            // Second point of pair
            let pos2 = randomPosition(in: size, avoiding: usedPositions)
            usedPositions.append(pos2)
            newPoints.append(TrailPoint(
                id: UUID(),
                position: pos2,
                velocity: randomVelocity(),
                color: color,
                pairId: i
            ))
        }
        
        points = newPoints
        
        // Create obstacles for higher levels
        if level >= 2 {
            let obstacleCount = min(level - 1, 4)
            var obstacleList: [Obstacle] = []
            for _ in 0..<obstacleCount {
                let pos = randomPosition(in: size, avoiding: usedPositions)
                usedPositions.append(pos)
                obstacleList.append(Obstacle(
                    id: UUID(),
                    position: pos,
                    size: CGSize(width: CGFloat.random(in: 60...100), height: CGFloat.random(in: 20...40)),
                    rotation: Double.random(in: -45...45)
                ))
            }
            obstacles = obstacleList
        }
    }
    
    private func randomPosition(in size: CGSize, avoiding: [CGPoint]) -> CGPoint {
        let margin: CGFloat = 80
        let gameAreaTop: CGFloat = 150
        let gameAreaBottom = size.height - 100
        
        for _ in 0..<50 {
            let x = CGFloat.random(in: margin...(size.width - margin))
            let y = CGFloat.random(in: gameAreaTop...(gameAreaBottom - margin))
            let pos = CGPoint(x: x, y: y)
            
            let tooClose = avoiding.contains { existing in
                distance(pos, existing) < 80
            }
            
            if !tooClose {
                return pos
            }
        }
        
        // Fallback position
        return CGPoint(
            x: CGFloat.random(in: margin...(size.width - margin)),
            y: CGFloat.random(in: gameAreaTop...gameAreaBottom)
        )
    }
    
    private func randomVelocity() -> CGPoint {
        return CGPoint(
            x: CGFloat.random(in: -1...1) * pointSpeed,
            y: CGFloat.random(in: -1...1) * pointSpeed
        )
    }
    
    private func updatePoints(in size: CGSize) {
        let margin: CGFloat = 60
        let gameAreaTop: CGFloat = 140
        let gameAreaBottom = size.height - 80
        
        for i in points.indices {
            // Skip connected points - they don't move
            if isPointConnected(points[i]) { continue }
            
            // Update position
            points[i].position.x += points[i].velocity.x
            points[i].position.y += points[i].velocity.y
            
            // Bounce off walls
            if points[i].position.x < margin {
                points[i].position.x = margin
                points[i].velocity.x = abs(points[i].velocity.x)
            } else if points[i].position.x > size.width - margin {
                points[i].position.x = size.width - margin
                points[i].velocity.x = -abs(points[i].velocity.x)
            }
            
            if points[i].position.y < gameAreaTop {
                points[i].position.y = gameAreaTop
                points[i].velocity.y = abs(points[i].velocity.y)
            } else if points[i].position.y > gameAreaBottom {
                points[i].position.y = gameAreaBottom
                points[i].velocity.y = -abs(points[i].velocity.y)
            }
        }
    }
    
    private func handleDrag(at point: CGPoint, in size: CGSize) {
        guard gameStarted && !isPaused && !gameEnded else { return }
        
        // Check if starting a new connection
        if selectedPoint == nil {
            for p in points {
                if distance(point, p.position) < 40 && !isPointConnected(p) {
                    selectedPoint = p
                    currentPath = [p.position]
                    break
                }
            }
        } else {
            // Continue drawing path
            currentPath.append(point)
        }
    }
    
    private func handleDragEnd() {
        guard let start = selectedPoint else { return }
        
        // Check if ended on a matching point
        if let lastPoint = currentPath.last {
            for p in points {
                if p.id != start.id &&
                   p.pairId == start.pairId &&
                   distance(lastPoint, p.position) < 40 &&
                   !isPointConnected(p) {
                    
                    // Check if path crosses any obstacles
                    if !pathCrossesObstacle(currentPath) {
                        // Valid connection!
                        connections.append(Connection(
                            id: UUID(),
                            startPoint: start,
                            endPoint: p,
                            path: currentPath
                        ))
                        
                        connectionsMade += 1
                        score += 50
                        
                        // Haptic feedback
                        let generator = UIImpactFeedbackGenerator(style: .medium)
                        generator.impactOccurred()
                        
                        // Check win condition
                        if connectionsMade >= requiredConnections && !gameEnded {
                            gameEnded = true
                            let isPerfect = connectionsMade >= totalPossibleConnections
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                onComplete(score + Int(max(0, timeRemaining)) * 5, isPerfect)
                            }
                        }
                    }
                    break
                }
            }
        }
        
        selectedPoint = nil
        currentPath = []
    }
    
    private func isPointConnected(_ point: TrailPoint) -> Bool {
        return connections.contains { conn in
            conn.startPoint.id == point.id || conn.endPoint.id == point.id
        }
    }
    
    private func pathCrossesObstacle(_ path: [CGPoint]) -> Bool {
        for obstacle in obstacles {
            for point in path {
                // Simple rectangle check with rotation
                let dx = point.x - obstacle.position.x
                let dy = point.y - obstacle.position.y
                let angle = -obstacle.rotation * .pi / 180
                
                let rotatedX = dx * CGFloat(cos(angle)) - dy * CGFloat(sin(angle))
                let rotatedY = dx * CGFloat(sin(angle)) + dy * CGFloat(cos(angle))
                
                if abs(rotatedX) < obstacle.size.width / 2 &&
                   abs(rotatedY) < obstacle.size.height / 2 {
                    return true
                }
            }
        }
        return false
    }
    
    private func distance(_ p1: CGPoint, _ p2: CGPoint) -> CGFloat {
        let dx = p1.x - p2.x
        let dy = p1.y - p2.y
        return sqrt(dx * dx + dy * dy)
    }
}

// MARK: - Models
struct TrailPoint: Identifiable {
    let id: UUID
    var position: CGPoint
    var velocity: CGPoint
    let color: Color
    let pairId: Int
}

struct Connection: Identifiable {
    let id: UUID
    let startPoint: TrailPoint
    let endPoint: TrailPoint
    let path: [CGPoint]
}

struct Obstacle: Identifiable {
    let id: UUID
    var position: CGPoint
    let size: CGSize
    let rotation: Double
}

// MARK: - Views
struct TrailPointView: View {
    let point: TrailPoint
    let isSelected: Bool
    let isConnected: Bool
    
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // Glow
            Circle()
                .fill(point.color.opacity(0.3))
                .frame(width: 60, height: 60)
                .scaleEffect(pulseScale)
                .blur(radius: 10)
            
            // Main circle
            Circle()
                .fill(
                    LinearGradient(
                        colors: isConnected ? 
                            [point.color.opacity(0.5), point.color.opacity(0.3)] :
                            [point.color, point.color.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 36, height: 36)
            
            Circle()
                .stroke(point.color, lineWidth: isSelected ? 4 : 2)
                .frame(width: 36, height: 36)
            
            if isConnected {
                Image(systemName: "checkmark")
                    .font(.caption.bold())
                    .foregroundColor(.white)
            }
        }
        .position(point.position)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                pulseScale = 1.2
            }
        }
    }
}

struct ConnectionLine: View {
    let connection: Connection
    
    var body: some View {
        Path { path in
            guard !connection.path.isEmpty else { return }
            path.move(to: connection.path[0])
            for point in connection.path.dropFirst() {
                path.addLine(to: point)
            }
        }
        .stroke(
            connection.startPoint.color,
            style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
        )
        .shadow(color: connection.startPoint.color.opacity(0.5), radius: 5)
    }
}

struct CurrentPathLine: View {
    let path: [CGPoint]
    
    var body: some View {
        Path { p in
            guard !path.isEmpty else { return }
            p.move(to: path[0])
            for point in path.dropFirst() {
                p.addLine(to: point)
            }
        }
        .stroke(
            Color.white.opacity(0.6),
            style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round, dash: [8, 4])
        )
    }
}

struct ObstacleView: View {
    let obstacle: Obstacle
    
    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color.red.opacity(0.3))
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.red.opacity(0.6), lineWidth: 2)
            )
            .frame(width: obstacle.size.width, height: obstacle.size.height)
            .rotationEffect(.degrees(obstacle.rotation))
            .position(obstacle.position)
    }
}
