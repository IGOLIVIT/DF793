//
//  GameSelectionView.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI

struct GameSelectionView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var navigationPath: NavigationPath
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            BackgroundView3()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Choose Your Challenge")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(Color.appContrast)
                        
                        Text("Select a game and difficulty to begin")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(Color.appContrast.opacity(0.7))
                    }
                    .padding(.top, 20)
                    .slideUp(delay: 0.1)
                    
                    // Game Cards
                    ForEach(Array(GameType.allCases.enumerated()), id: \.element) { index, gameType in
                        GameSelectionCard(
                            gameManager: gameManager,
                            gameType: gameType,
                            navigationPath: $navigationPath
                        )
                        .slideUp(delay: 0.2 + Double(index) * 0.1)
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Back")
                            .font(.system(size: 17, weight: .medium))
                    }
                    .foregroundColor(Color.appContrast)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

struct GameSelectionCard: View {
    @ObservedObject var gameManager: GameManager
    let gameType: GameType
    @Binding var navigationPath: NavigationPath
    
    @State private var selectedDifficulty: GameDifficulty = .normal
    @State private var selectedLevel: Int = 1
    @State private var isExpanded = false
    
    var completedLevels: Int {
        gameManager.getCompletedLevelsCount(for: gameType)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            Button(action: {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: 16) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(
                                gameType == .pathPuzzle ?
                                LinearGradient(colors: [Color.appContrast, Color.appContrast.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                LinearGradient(colors: [Color.appAccent, Color.appAccent.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: gameType.icon)
                            .font(.system(size: 26))
                            .foregroundColor(.white)
                    }
                    
                    // Info
                    VStack(alignment: .leading, spacing: 4) {
                        Text(gameType.rawValue)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(Color.appContrast)
                        
                        Text(gameType.description)
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(Color.gray)
                            .lineLimit(2)
                    }
                    
                    Spacer()
                    
                    // Expand indicator
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.gray)
                }
                .padding(16)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Expanded content
            if isExpanded {
                VStack(spacing: 20) {
                    Divider()
                        .padding(.horizontal, 16)
                    
                    // Difficulty Selector
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Difficulty")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(Color.gray)
                            .padding(.horizontal, 16)
                        
                        HStack(spacing: 10) {
                            ForEach(GameDifficulty.allCases, id: \.self) { difficulty in
                                DifficultyButton(
                                    difficulty: difficulty,
                                    isSelected: selectedDifficulty == difficulty
                                ) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedDifficulty = difficulty
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    
                    // Level Selector
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Level")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(Color.gray)
                            .padding(.horizontal, 16)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(1...gameType.levelCount, id: \.self) { level in
                                    LevelButton(
                                        level: level,
                                        isSelected: selectedLevel == level,
                                        isCompleted: gameManager.isLevelCompleted(
                                            gameType: gameType,
                                            level: level,
                                            difficulty: selectedDifficulty
                                        )
                                    ) {
                                        selectedLevel = level
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    
                    // Progress info
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color.appContrast)
                        Text("\(completedLevels) of \(gameType.levelCount) levels completed")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(Color.gray)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    
                    // Start Button
                    Button(action: {
                        navigationPath.append(NavigationDestination.game(gameType, selectedDifficulty, selectedLevel))
                    }) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Start Level \(selectedLevel)")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle(gradient: AppGradients.greenButton, minWidth: 180))
                    .padding(.bottom, 16)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color.white.opacity(0.95))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 5)
    }
}

struct DifficultyButton: View {
    let difficulty: GameDifficulty
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(difficulty.rawValue)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(isSelected ? .white : difficulty.color)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(
                    isSelected ? 
                    AnyView(difficulty.color) : 
                    AnyView(difficulty.color.opacity(0.15))
                )
                .cornerRadius(10)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct LevelButton: View {
    let level: Int
    let isSelected: Bool
    let isCompleted: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(
                        isSelected ? Color.appContrast :
                        isCompleted ? Color.appContrast.opacity(0.2) :
                        Color.gray.opacity(0.1)
                    )
                    .frame(width: 44, height: 44)
                
                if isCompleted && !isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color.appContrast)
                } else {
                    Text("\(level)")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(isSelected ? .white : Color.appContrast)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    NavigationStack {
        GameSelectionView(gameManager: GameManager(), navigationPath: .constant(NavigationPath()))
    }
}

