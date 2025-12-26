//
//  ReflexDashGame.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI
import Combine

// MARK: - Reflex Dash Data Models

enum TargetShape: CaseIterable {
    case circle
    case square
    case star
    
    var systemImage: String {
        switch self {
        case .circle: return "circle.fill"
        case .square: return "square.fill"
        case .star: return "star.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .circle: return Color.appContrast
        case .square: return Color.appAccent
        case .star: return Color.purple
        }
    }
}

struct GameTarget: Identifiable {
    let id = UUID()
    let shape: TargetShape
    let isCorrect: Bool
    var position: CGPoint
    var scale: CGFloat = 0
    var opacity: Double = 0
    var isTapped: Bool = false
}

// MARK: - Reflex Dash Game Logic

class ReflexDashGameLogic: ObservableObject {
    @Published var targets: [GameTarget] = []
    @Published var score: Int = 0
    @Published var mistakes: Int = 0
    @Published var maxMistakes: Int = 5
    @Published var targetShape: TargetShape = .circle
    @Published var timeRemaining: TimeInterval = 60
    @Published var isGameActive: Bool = false
    @Published var isCompleted: Bool = false
    @Published var isFailed: Bool = false
    @Published var targetsHit: Int = 0
    @Published var targetsRequired: Int = 5
    @Published var startTime: Date = Date()
    
    let level: Int
    let difficulty: GameDifficulty
    let screenSize: CGSize
    
    private var spawnTimer: Timer?
    private var gameTimer: Timer?
    private var spawnInterval: TimeInterval = 2.0
    private var targetLifetime: TimeInterval = 5.0
    private var correctTargetCounter: Int = 0
    
    init(level: Int, difficulty: GameDifficulty, screenSize: CGSize) {
        self.level = level
        self.difficulty = difficulty
        self.screenSize = screenSize
        
        // Very generous settings - easy to win
        switch difficulty {
        case .easy:
            self.targetsRequired = 5
            self.spawnInterval = 2.0
            self.targetLifetime = 6.0
            self.maxMistakes = 10
            self.timeRemaining = 90
        case .normal:
            self.targetsRequired = 7 + min(level, 3)
            self.spawnInterval = 1.5
            self.targetLifetime = 5.0
            self.maxMistakes = 7
            self.timeRemaining = 75
        case .hard:
            self.targetsRequired = 10 + min(level, 5)
            self.spawnInterval = 1.2
            self.targetLifetime = 4.0
            self.maxMistakes = 5
            self.timeRemaining = 60
        }
        
        // Pick target shape for this level
        targetShape = TargetShape.allCases[level % TargetShape.allCases.count]
    }
    
    func startGame() {
        isGameActive = true
        isCompleted = false
        isFailed = false
        score = 0
        mistakes = 0
        targetsHit = 0
        targets = []
        startTime = Date()
        correctTargetCounter = 0
        
        // Spawn first correct target immediately
        spawnCorrectTarget()
        
        // Start spawning targets
        spawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { [weak self] _ in
            self?.spawnTarget()
        }
        
        // Start game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.timeRemaining > 0 {
                self.timeRemaining -= 0.1
            } else {
                // Time's up - check if won
                if self.targetsHit >= self.targetsRequired {
                    self.endGame(success: true)
                } else {
                    self.endGame(success: false)
                }
            }
        }
    }
    
    func stopGame() {
        spawnTimer?.invalidate()
        gameTimer?.invalidate()
        spawnTimer = nil
        gameTimer = nil
        isGameActive = false
    }
    
    private func spawnCorrectTarget() {
        guard isGameActive && !isCompleted && !isFailed else { return }
        
        let padding: CGFloat = 80
        let maxX = max(100, screenSize.width - padding * 2)
        let maxY = max(150, screenSize.height * 0.45)
        
        let position = CGPoint(
            x: padding + CGFloat.random(in: 0...maxX),
            y: 150 + CGFloat.random(in: 0...maxY)
        )
        
        let target = GameTarget(shape: targetShape, isCorrect: true, position: position)
        targets.append(target)
        
        animateTargetIn(target.id)
        scheduleTargetRemoval(target.id, lifetime: targetLifetime)
    }
    
    private func spawnTarget() {
        guard isGameActive && !isCompleted && !isFailed else { return }
        
        correctTargetCounter += 1
        
        // Spawn correct target every 2-3 spawns, or if no correct targets on screen
        let activeCorrectTargets = targets.filter { $0.isCorrect && !$0.isTapped && $0.opacity > 0 }.count
        let shouldSpawnCorrect = activeCorrectTargets == 0 || correctTargetCounter >= 2
        
        if shouldSpawnCorrect {
            correctTargetCounter = 0
            spawnCorrectTarget()
        } else {
            spawnDecoyTarget()
        }
    }
    
    private func spawnDecoyTarget() {
        guard isGameActive && !isCompleted && !isFailed else { return }
        
        let padding: CGFloat = 80
        let maxX = max(100, screenSize.width - padding * 2)
        let maxY = max(150, screenSize.height * 0.45)
        
        let position = CGPoint(
            x: padding + CGFloat.random(in: 0...maxX),
            y: 150 + CGFloat.random(in: 0...maxY)
        )
        
        // Pick a different shape
        let decoyShapes = TargetShape.allCases.filter { $0 != targetShape }
        let shape = decoyShapes.randomElement() ?? .square
        
        let target = GameTarget(shape: shape, isCorrect: false, position: position)
        targets.append(target)
        
        animateTargetIn(target.id)
        scheduleTargetRemoval(target.id, lifetime: targetLifetime * 0.8)
    }
    
    private func animateTargetIn(_ targetId: UUID) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            if let index = self?.targets.firstIndex(where: { $0.id == targetId }) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    self?.targets[index].scale = 1
                    self?.targets[index].opacity = 1
                }
            }
        }
    }
    
    private func scheduleTargetRemoval(_ targetId: UUID, lifetime: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + lifetime) { [weak self] in
            self?.removeTarget(id: targetId)
        }
    }
    
    private func removeTarget(id: UUID) {
        guard let index = targets.firstIndex(where: { $0.id == id && !$0.isTapped }) else { return }
        
        withAnimation(.easeOut(duration: 0.3)) {
            targets[index].opacity = 0
            targets[index].scale = 0.5
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            self?.targets.removeAll { $0.id == id }
        }
    }
    
    func tapTarget(id: UUID) {
        guard isGameActive, let index = targets.firstIndex(where: { $0.id == id && !$0.isTapped }) else { return }
        
        let target = targets[index]
        targets[index].isTapped = true
        
        if target.isCorrect {
            // Correct tap!
            score += 10
            targetsHit += 1
            
            withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
                targets[index].scale = 1.5
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                withAnimation(.easeOut(duration: 0.2)) {
                    if let idx = self?.targets.firstIndex(where: { $0.id == id }) {
                        self?.targets[idx].opacity = 0
                    }
                }
            }
            
            // Check for win
            if targetsHit >= targetsRequired {
                endGame(success: true)
            }
        } else {
            // Wrong tap
            mistakes += 1
            
            // Shake animation
            withAnimation(.spring(response: 0.1, dampingFraction: 0.3)) {
                targets[index].scale = 0.7
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                withAnimation(.spring(response: 0.2)) {
                    if let idx = self?.targets.firstIndex(where: { $0.id == id }) {
                        self?.targets[idx].scale = 1
                        self?.targets[idx].opacity = 0.3
                    }
                }
            }
            
            // Check for loss
            if mistakes >= maxMistakes {
                endGame(success: false)
            }
        }
    }
    
    private func endGame(success: Bool) {
        stopGame()
        
        if success {
            isCompleted = true
        } else {
            isFailed = true
        }
    }
    
    var elapsedTime: TimeInterval {
        Date().timeIntervalSince(startTime)
    }
}

// MARK: - Reflex Dash View

struct ReflexDashGameView: View {
    @ObservedObject var gameLogic: ReflexDashGameLogic
    let onComplete: (TimeInterval, Bool) -> Void
    let onFail: () -> Void
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Game area
                VStack(spacing: 0) {
                    statsBar
                    
                    targetIndicator
                    
                    // Game area
                    ZStack {
                        // Background
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white.opacity(0.5))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(Color.white.opacity(0.8), lineWidth: 2)
                            )
                        
                        // Targets
                        ForEach(gameLogic.targets) { target in
                            TargetView(target: target)
                                .position(target.position)
                                .onTapGesture {
                                    gameLogic.tapTarget(id: target.id)
                                }
                        }
                        
                        // Start overlay
                        if !gameLogic.isGameActive && !gameLogic.isCompleted && !gameLogic.isFailed {
                            startOverlay
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
            }
        }
        .onDisappear {
            gameLogic.stopGame()
        }
        .onChange(of: gameLogic.isCompleted) { completed in
            if completed {
                onComplete(gameLogic.elapsedTime, gameLogic.mistakes == 0)
            }
        }
        .onChange(of: gameLogic.isFailed) { failed in
            if failed {
                onFail()
            }
        }
    }
    
    private var statsBar: some View {
        HStack {
            // Progress
            HStack(spacing: 6) {
                Image(systemName: "target")
                    .foregroundColor(Color.appContrast)
                Text("\(gameLogic.targetsHit)/\(gameLogic.targetsRequired)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color.appContrast)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.9))
            .cornerRadius(12)
            
            Spacer()
            
            // Lives
            HStack(spacing: 4) {
                ForEach(0..<gameLogic.maxMistakes, id: \.self) { i in
                    Image(systemName: i < (gameLogic.maxMistakes - gameLogic.mistakes) ? "heart.fill" : "heart")
                        .font(.system(size: 14))
                        .foregroundColor(i < (gameLogic.maxMistakes - gameLogic.mistakes) ? .red : Color.gray.opacity(0.3))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.9))
            .cornerRadius(12)
            
            Spacer()
            
            // Timer
            HStack(spacing: 6) {
                Image(systemName: "clock.fill")
                    .foregroundColor(gameLogic.timeRemaining < 15 ? .red : Color.appAccent)
                Text(String(format: "%.0f", max(0, gameLogic.timeRemaining)))
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(gameLogic.timeRemaining < 15 ? .red : Color.appContrast)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.9))
            .cornerRadius(12)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
    }
    
    private var targetIndicator: some View {
        HStack(spacing: 10) {
            Text("Tap only:")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(Color.appContrast.opacity(0.8))
            
            Image(systemName: gameLogic.targetShape.systemImage)
                .font(.system(size: 32))
                .foregroundColor(gameLogic.targetShape.color)
                .shadow(color: gameLogic.targetShape.color.opacity(0.4), radius: 4)
        }
        .padding(.vertical, 12)
    }
    
    private var startOverlay: some View {
        VStack(spacing: 24) {
            VStack(spacing: 10) {
                Text("Level \(gameLogic.level)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.appContrast)
                
                Text("Tap \(gameLogic.targetsRequired) targets to win!")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Color.appContrast.opacity(0.7))
                
                HStack(spacing: 10) {
                    Text("Tap only:")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(Color.appContrast.opacity(0.7))
                    
                    Image(systemName: gameLogic.targetShape.systemImage)
                        .font(.system(size: 36))
                        .foregroundColor(gameLogic.targetShape.color)
                }
                .padding(.top, 8)
            }
            
            Button(action: {
                gameLogic.startGame()
            }) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Start")
                }
            }
            .buttonStyle(PrimaryButtonStyle(gradient: AppGradients.greenButton, minWidth: 160))
        }
        .padding(36)
        .background(Color.white.opacity(0.98))
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: 10)
    }
}

struct TargetView: View {
    let target: GameTarget
    
    var body: some View {
        ZStack {
            // Glow effect
            Circle()
                .fill(target.shape.color.opacity(0.2))
                .frame(width: 70, height: 70)
                .blur(radius: 8)
            
            Image(systemName: target.shape.systemImage)
                .font(.system(size: 55))
                .foregroundColor(target.shape.color)
        }
        .scaleEffect(target.scale)
        .opacity(target.opacity)
        .shadow(color: target.shape.color.opacity(0.4), radius: 6, x: 0, y: 3)
    }
}

struct ResultOverlay: View {
    let isSuccess: Bool
    let score: Int
    let targetsHit: Int
    let onContinue: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Image(systemName: isSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 70))
                    .foregroundColor(isSuccess ? Color.appContrast : .red)
                
                Text(isSuccess ? "Great Job!" : "Try Again!")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.appContrast)
                
                VStack(spacing: 10) {
                    Text("Targets Hit: \(targetsHit)")
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundColor(Color.gray)
                    
                    Text("Score: \(score)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(Color.appAccent)
                }
                
                Button(action: onContinue) {
                    Text("Continue")
                }
                .buttonStyle(PrimaryButtonStyle(gradient: AppGradients.greenButton, minWidth: 160))
            }
            .padding(44)
            .background(Color.white)
            .cornerRadius(28)
            .shadow(color: Color.black.opacity(0.2), radius: 25)
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                scale = 1
                opacity = 1
            }
        }
    }
}

#Preview {
    ReflexDashGameView(
        gameLogic: ReflexDashGameLogic(level: 1, difficulty: .easy, screenSize: CGSize(width: 390, height: 700)),
        onComplete: { _, _ in },
        onFail: {}
    )
}
