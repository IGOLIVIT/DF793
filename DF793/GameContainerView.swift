//
//  GameContainerView.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI

struct GameContainerView: View {
    @ObservedObject var gameManager: GameManager
    let gameType: GameType
    let difficulty: GameDifficulty
    let level: Int
    @Binding var navigationPath: NavigationPath
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingExitAlert = false
    @State private var showResult = false
    @State private var isSuccess = false
    @State private var completionTime: TimeInterval = 0
    @State private var wasPerfect = false
    @State private var newBadges: [Badge] = []
    @State private var viewID = UUID()
    
    var body: some View {
        ZStack {
            // Background
            if gameType == .pathPuzzle {
                BackgroundView1()
            } else {
                BackgroundView4()
            }
            
            VStack(spacing: 0) {
                gameHeader
                
                // Game content with stable ID
                Group {
                    switch gameType {
                    case .pathPuzzle:
                        PathPuzzleWrapper(
                            level: level,
                            difficulty: difficulty,
                            onComplete: handleComplete,
                            onFail: handleFail
                        )
                    case .reflexDash:
                        ReflexDashWrapper(
                            level: level,
                            difficulty: difficulty,
                            onComplete: handleComplete,
                            onFail: handleFail
                        )
                    }
                }
                .id(viewID)
            }
            
            // Result overlay
            if showResult {
                resultOverlay
            }
        }
        .navigationBarHidden(true)
        .alert("Exit Game?", isPresented: $showingExitAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Exit", role: .destructive) {
                navigationPath = NavigationPath()
            }
        } message: {
            Text("Your progress will be lost.")
        }
    }
    
    private var gameHeader: some View {
        HStack {
            Button(action: { showingExitAlert = true }) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Exit")
                        .font(.system(size: 17, weight: .medium))
                }
                .foregroundColor(Color.appContrast)
                .padding(8)
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(gameType.rawValue)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color.appContrast)
                
                HStack(spacing: 8) {
                    Text("Level \(level)")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(Color.appContrast.opacity(0.7))
                    
                    Text("•")
                        .foregroundColor(Color.appContrast.opacity(0.5))
                    
                    Text(difficulty.rawValue)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(difficulty.color)
                }
            }
            
            Spacer()
            
            Color.clear.frame(width: 60, height: 44)
        }
        .padding(.horizontal)
        .padding(.top, 10)
    }
    
    private var resultOverlay: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Icon
                ZStack {
                    Circle()
                        .fill(isSuccess ? Color.appContrast.opacity(0.15) : Color.red.opacity(0.15))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: isSuccess ? "trophy.fill" : "arrow.counterclockwise")
                        .font(.system(size: 48))
                        .foregroundColor(isSuccess ? Color.appContrast : .red)
                }
                
                Text(isSuccess ? "Level Complete!" : "Try Again")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(Color.appContrast)
                
                if isSuccess {
                    HStack(spacing: 30) {
                        VStack(spacing: 4) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: 20))
                                .foregroundColor(Color.appAccent)
                            Text(formatTime(completionTime))
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(Color.appContrast)
                            Text("Time")
                                .font(.system(size: 12))
                                .foregroundColor(Color.gray)
                        }
                        
                        VStack(spacing: 4) {
                            Image(systemName: wasPerfect ? "checkmark.seal.fill" : "xmark.seal")
                                .font(.system(size: 20))
                                .foregroundColor(Color.appAccent)
                            Text(wasPerfect ? "Yes" : "No")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(Color.appContrast)
                            Text("Perfect")
                                .font(.system(size: 12))
                                .foregroundColor(Color.gray)
                        }
                    }
                }
                
                if !newBadges.isEmpty {
                    VStack(spacing: 8) {
                        Text("New Badge!")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color.appAccent)
                        
                        HStack(spacing: 12) {
                            ForEach(newBadges.prefix(3)) { badge in
                                Image(systemName: badge.icon)
                                    .font(.system(size: 28))
                                    .foregroundColor(Color(badge.color))
                            }
                        }
                    }
                    .padding(12)
                    .background(Color.appBackground.opacity(0.3))
                    .cornerRadius(12)
                }
                
                // Buttons
                VStack(spacing: 10) {
                    if isSuccess && level < gameType.levelCount {
                        Button(action: goToNextLevel) {
                            HStack {
                                Text("Next Level")
                                Image(systemName: "arrow.right")
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle(gradient: AppGradients.greenButton, minWidth: 200))
                    }
                    
                    HStack(spacing: 12) {
                        Button(action: retryLevel) {
                            HStack {
                                Image(systemName: "arrow.counterclockwise")
                                Text("Retry")
                            }
                        }
                        .buttonStyle(SecondaryButtonStyle(minWidth: 110))
                        
                        Button(action: goHome) {
                            HStack {
                                Image(systemName: "house.fill")
                                Text("Home")
                            }
                        }
                        .buttonStyle(SecondaryButtonStyle(minWidth: 110))
                    }
                }
                .padding(.top, 8)
            }
            .padding(32)
            .background(Color.white)
            .cornerRadius(28)
            .shadow(color: Color.black.opacity(0.25), radius: 30)
            .padding(.horizontal, 24)
        }
    }
    
    private func handleComplete(time: TimeInterval, perfect: Bool) {
        let previousBadges = gameManager.badges.filter { $0.isUnlocked }
        
        gameManager.completeLevel(
            gameType: gameType,
            level: level,
            difficulty: difficulty,
            time: time,
            mistakesFree: perfect
        )
        
        let currentBadges = gameManager.badges.filter { $0.isUnlocked }
        newBadges = currentBadges.filter { badge in
            !previousBadges.contains(where: { $0.id == badge.id })
        }
        
        isSuccess = true
        completionTime = time
        wasPerfect = perfect
        
        withAnimation(.easeInOut(duration: 0.3)) {
            showResult = true
        }
    }
    
    private func handleFail() {
        gameManager.recordFailedAttempt()
        isSuccess = false
        
        withAnimation(.easeInOut(duration: 0.3)) {
            showResult = true
        }
    }
    
    private func goToNextLevel() {
        showResult = false
        
        // Navigate to next level
        let nextLevel = level + 1
        if nextLevel <= gameType.levelCount {
            // Pop and push new game
            if !navigationPath.isEmpty {
                navigationPath.removeLast()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                navigationPath.append(NavigationDestination.game(gameType, difficulty, nextLevel))
            }
        }
    }
    
    private func retryLevel() {
        showResult = false
        newBadges = []
        viewID = UUID() // Recreate game view
    }
    
    private func goHome() {
        navigationPath = NavigationPath()
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        if minutes > 0 {
            return String(format: "%d:%02d", minutes, seconds)
        } else {
            return String(format: "%ds", seconds)
        }
    }
}

// MARK: - Wrapper Views to handle StateObject properly

struct PathPuzzleWrapper: View {
    let level: Int
    let difficulty: GameDifficulty
    let onComplete: (TimeInterval, Bool) -> Void
    let onFail: () -> Void
    
    @StateObject private var gameLogic: PathPuzzleGameLogic
    
    init(level: Int, difficulty: GameDifficulty, onComplete: @escaping (TimeInterval, Bool) -> Void, onFail: @escaping () -> Void) {
        self.level = level
        self.difficulty = difficulty
        self.onComplete = onComplete
        self.onFail = onFail
        _gameLogic = StateObject(wrappedValue: PathPuzzleGameLogic(level: level, difficulty: difficulty))
    }
    
    var body: some View {
        PathPuzzleGameView(
            gameLogic: gameLogic,
            onComplete: onComplete,
            onFail: onFail
        )
    }
}

struct ReflexDashWrapper: View {
    let level: Int
    let difficulty: GameDifficulty
    let onComplete: (TimeInterval, Bool) -> Void
    let onFail: () -> Void
    
    @StateObject private var gameLogic: ReflexDashGameLogic
    
    init(level: Int, difficulty: GameDifficulty, onComplete: @escaping (TimeInterval, Bool) -> Void, onFail: @escaping () -> Void) {
        self.level = level
        self.difficulty = difficulty
        self.onComplete = onComplete
        self.onFail = onFail
        let screenSize = UIScreen.main.bounds.size
        _gameLogic = StateObject(wrappedValue: ReflexDashGameLogic(level: level, difficulty: difficulty, screenSize: screenSize))
    }
    
    var body: some View {
        ReflexDashGameView(
            gameLogic: gameLogic,
            onComplete: onComplete,
            onFail: onFail
        )
        .onDisappear {
            gameLogic.stopGame()
        }
    }
}

#Preview {
    GameContainerView(
        gameManager: GameManager(),
        gameType: .pathPuzzle,
        difficulty: .normal,
        level: 1,
        navigationPath: .constant(NavigationPath())
    )
}
