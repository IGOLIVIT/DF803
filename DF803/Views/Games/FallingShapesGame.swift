//
//  FallingShapesGame.swift
//  DF803
//

import SwiftUI
import Combine

struct FallingShapesGame: View {
    let level: Int
    let difficulty: Difficulty
    let onComplete: (Int, Bool) -> Void
    let onFail: () -> Void
    
    @State private var shapes: [FallingShape] = []
    @State private var barriers: [Barrier] = []
    @State private var targetZones: [TargetZone] = []
    @State private var score = 0
    @State private var shapesRemaining = 0
    @State private var shapesCollected = 0
    @State private var shapesMissed = 0
    @State private var isPaused = false
    @State private var gameStarted = false
    @State private var showExitConfirm = false
    @State private var gameSize: CGSize = .zero
    
    @Environment(\.presentationMode) private var presentationMode
    
    private let timer = Timer.publish(every: 0.016, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background
                gameBackground
                
                // Target zones at bottom
                ForEach(targetZones) { zone in
                    TargetZoneView(zone: zone)
                }
                
                // Barriers
                ForEach(barriers) { barrier in
                    BarrierView(barrier: barrier)
                }
                
                // Falling shapes
                ForEach(shapes) { shape in
                    FallingShapeView(shape: shape)
                }
                
                // UI Overlay
                VStack {
                    // Top bar
                    gameTopBar
                    
                    Spacer()
                    
                    // Instructions (shown briefly)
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
            .onReceive(timer) { _ in
                if gameStarted && !isPaused && gameSize != .zero {
                    updateGame(in: gameSize)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if gameStarted && !isPaused {
                            handleDrag(at: value.location, in: gameSize)
                        }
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
            
            // Gravity field visualization
            GeometryReader { geo in
                ForEach(0..<5, id: \.self) { i in
                    Path { path in
                        let y = geo.size.height * CGFloat(i + 1) / 6
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geo.size.width, y: y))
                    }
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)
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
            
            // Score
            VStack(spacing: 2) {
                Text("Score")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                Text("\(score)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            // Progress
            VStack(spacing: 2) {
                Text("Collected")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                Text("\(shapesCollected)/\(totalShapesToCollect)")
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
            Text("Guide the shapes to matching zones")
                .font(.headline)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            Text("Tap and drag to rotate barriers")
                .font(.subheadline)
                .foregroundColor(AppColors.textSecondary)
            
            PrimaryButton(title: "Start") {
                withAnimation {
                    gameStarted = true
                    if gameSize != .zero {
                        spawnShape(in: gameSize)
                    }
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
    private var totalShapesToCollect: Int {
        return 5 + level * 2
    }
    
    private var maxMissedShapes: Int {
        switch difficulty {
        case .easy: return 5
        case .medium: return 3
        case .hard: return 1
        }
    }
    
    private var gravitySpeed: CGFloat {
        switch difficulty {
        case .easy: return 1.5
        case .medium: return 2.5
        case .hard: return 3.5
        }
    }
    
    private func setupGame(in size: CGSize) {
        guard size.width > 0 && size.height > 0 else { return }
        
        // Create target zones
        let zoneCount = min(3 + level / 2, 5)
        let zoneWidth = size.width / CGFloat(zoneCount + 1)
        let totalWidth = zoneWidth * CGFloat(zoneCount)
        let startX = (size.width - totalWidth) / 2 + zoneWidth / 2
        
        let shapeTypes: [ShapeType] = [.circle, .square, .triangle, .diamond, .hexagon]
        
        targetZones = (0..<zoneCount).map { i in
            TargetZone(
                id: UUID(),
                position: CGPoint(x: startX + CGFloat(i) * zoneWidth, y: size.height - 80),
                shapeType: shapeTypes[i % shapeTypes.count],
                size: min(zoneWidth * 0.7, 80)
            )
        }
        
        // Create barriers based on level
        let barrierCount = min(2 + level, 6)
        barriers = (0..<barrierCount).map { i in
            let y = size.height * 0.25 + CGFloat(i) * (size.height * 0.4 / CGFloat(barrierCount))
            let x = size.width * (0.2 + CGFloat(i % 3) * 0.3)
            return Barrier(
                id: UUID(),
                position: CGPoint(x: x, y: y),
                angle: Double.random(in: -45...45),
                width: min(80 + CGFloat(level) * 10, 120)
            )
        }
        
        shapesRemaining = totalShapesToCollect
    }
    
    private func spawnShape(in size: CGSize) {
        guard shapesRemaining > 0, !targetZones.isEmpty else { return }
        
        let availableTypes = targetZones.map { $0.shapeType }
        let shapeType = availableTypes.randomElement() ?? .circle
        
        let shape = FallingShape(
            id: UUID(),
            position: CGPoint(x: CGFloat.random(in: size.width * 0.2...size.width * 0.8), y: -30),
            velocity: CGPoint(x: 0, y: gravitySpeed),
            shapeType: shapeType,
            size: 40
        )
        
        shapes.append(shape)
        shapesRemaining -= 1
    }
    
    private func updateGame(in size: CGSize) {
        guard !shapes.isEmpty || shapesRemaining > 0 else {
            // Game complete check
            if shapesCollected >= totalShapesToCollect {
                let isPerfect = shapesMissed == 0
                onComplete(score, isPerfect)
            }
            return
        }
        
        // Process shapes in reverse to safely remove
        var indicesToRemove: [Int] = []
        
        for i in shapes.indices {
            // Apply gravity
            shapes[i].velocity.y += 0.05
            shapes[i].position.x += shapes[i].velocity.x
            shapes[i].position.y += shapes[i].velocity.y
            
            // Check barrier collisions
            for barrier in barriers {
                if checkBarrierCollision(shape: shapes[i], barrier: barrier) {
                    // Reflect velocity based on barrier angle
                    let angleRad = barrier.angle * .pi / 180
                    let normal = CGPoint(x: -sin(angleRad), y: cos(angleRad))
                    
                    let dot = shapes[i].velocity.x * normal.x + shapes[i].velocity.y * normal.y
                    shapes[i].velocity.x = shapes[i].velocity.x - 2 * dot * normal.x
                    shapes[i].velocity.y = shapes[i].velocity.y - 2 * dot * normal.y
                    
                    // Add some friction
                    shapes[i].velocity.x *= 0.8
                    shapes[i].velocity.y *= 0.8
                    
                    // Move shape out of barrier
                    shapes[i].position.y -= 5
                }
            }
            
            // Check target zone collection
            var collected = false
            for zone in targetZones {
                if shapes[i].shapeType == zone.shapeType &&
                   distance(shapes[i].position, zone.position) < zone.size / 2 + shapes[i].size / 2 {
                    indicesToRemove.append(i)
                    shapesCollected += 1
                    score += 100
                    collected = true
                    
                    // Haptic feedback
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                    break
                }
            }
            
            if collected { continue }
            
            // Check if shape fell off screen
            if shapes[i].position.y > size.height + 50 {
                indicesToRemove.append(i)
                shapesMissed += 1
                
                if shapesMissed >= maxMissedShapes {
                    DispatchQueue.main.async {
                        onFail()
                    }
                    return
                }
                continue
            }
            
            // Keep shape in bounds horizontally
            if shapes[i].position.x < 20 {
                shapes[i].position.x = 20
                shapes[i].velocity.x = abs(shapes[i].velocity.x) * 0.7
            } else if shapes[i].position.x > size.width - 20 {
                shapes[i].position.x = size.width - 20
                shapes[i].velocity.x = -abs(shapes[i].velocity.x) * 0.7
            }
        }
        
        // Remove collected/missed shapes
        for index in indicesToRemove.sorted().reversed() {
            if index < shapes.count {
                shapes.remove(at: index)
            }
        }
        
        // Check win condition
        if shapesCollected >= totalShapesToCollect {
            let isPerfect = shapesMissed == 0
            onComplete(score, isPerfect)
            return
        }
        
        // Spawn new shapes
        if shapes.count < 2 && shapesRemaining > 0 && Int.random(in: 0...40) == 0 {
            spawnShape(in: size)
        }
    }
    
    private func handleDrag(at point: CGPoint, in size: CGSize) {
        // Find nearest barrier and rotate it
        for i in barriers.indices {
            if distance(point, barriers[i].position) < barriers[i].width {
                let dx = point.x - barriers[i].position.x
                barriers[i].angle = Double(atan2(1, dx / 50)) * 180 / .pi - 90
                barriers[i].angle = max(-60, min(60, barriers[i].angle))
            }
        }
    }
    
    private func checkBarrierCollision(shape: FallingShape, barrier: Barrier) -> Bool {
        let dx = shape.position.x - barrier.position.x
        let dy = shape.position.y - barrier.position.y
        let dist = sqrt(dx * dx + dy * dy)
        return dist < barrier.width / 2 && abs(dy) < 20
    }
    
    private func distance(_ p1: CGPoint, _ p2: CGPoint) -> CGFloat {
        let dx = p1.x - p2.x
        let dy = p1.y - p2.y
        return sqrt(dx * dx + dy * dy)
    }
}

// MARK: - Models
enum ShapeType: CaseIterable {
    case circle, square, triangle, diamond, hexagon
    
    var color: Color {
        switch self {
        case .circle: return AppColors.neonGreen
        case .square: return AppColors.warmGold
        case .triangle: return Color.cyan
        case .diamond: return Color.pink
        case .hexagon: return Color.purple
        }
    }
}

struct FallingShape: Identifiable {
    let id: UUID
    var position: CGPoint
    var velocity: CGPoint
    let shapeType: ShapeType
    let size: CGFloat
}

struct Barrier: Identifiable {
    let id: UUID
    var position: CGPoint
    var angle: Double
    let width: CGFloat
}

struct TargetZone: Identifiable {
    let id: UUID
    let position: CGPoint
    let shapeType: ShapeType
    let size: CGFloat
}

// MARK: - Views
struct FallingShapeView: View {
    let shape: FallingShape
    
    var body: some View {
        Group {
            switch shape.shapeType {
            case .circle:
                Circle()
                    .fill(shape.shapeType.color)
            case .square:
                Rectangle()
                    .fill(shape.shapeType.color)
            case .triangle:
                RegularPolygon(sides: 3)
                    .fill(shape.shapeType.color)
            case .diamond:
                Rectangle()
                    .fill(shape.shapeType.color)
                    .rotationEffect(.degrees(45))
            case .hexagon:
                RegularPolygon(sides: 6)
                    .fill(shape.shapeType.color)
            }
        }
        .frame(width: shape.size, height: shape.size)
        .shadow(color: shape.shapeType.color.opacity(0.5), radius: 10)
        .position(shape.position)
    }
}

struct BarrierView: View {
    let barrier: Barrier
    
    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(
                LinearGradient(
                    colors: [Color.white.opacity(0.4), Color.white.opacity(0.2)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: barrier.width, height: 10)
            .rotationEffect(.degrees(barrier.angle))
            .position(barrier.position)
            .shadow(color: Color.white.opacity(0.3), radius: 5)
    }
}

struct TargetZoneView: View {
    let zone: TargetZone
    
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // Glow effect
            Circle()
                .fill(zone.shapeType.color.opacity(0.2))
                .frame(width: zone.size * 1.3, height: zone.size * 1.3)
                .scaleEffect(pulseScale)
            
            // Zone outline
            Circle()
                .stroke(zone.shapeType.color.opacity(0.5), lineWidth: 2)
                .frame(width: zone.size, height: zone.size)
            
            // Shape indicator
            Group {
                switch zone.shapeType {
                case .circle:
                    Circle()
                        .stroke(zone.shapeType.color, lineWidth: 2)
                case .square:
                    Rectangle()
                        .stroke(zone.shapeType.color, lineWidth: 2)
                case .triangle:
                    RegularPolygon(sides: 3)
                        .stroke(zone.shapeType.color, lineWidth: 2)
                case .diamond:
                    Rectangle()
                        .stroke(zone.shapeType.color, lineWidth: 2)
                        .rotationEffect(.degrees(45))
                case .hexagon:
                    RegularPolygon(sides: 6)
                        .stroke(zone.shapeType.color, lineWidth: 2)
                }
            }
            .frame(width: zone.size * 0.4, height: zone.size * 0.4)
        }
        .position(zone.position)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulseScale = 1.1
            }
        }
    }
}
