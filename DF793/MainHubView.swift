//
//  MainHubView.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI

enum NavigationDestination: Hashable {
    case gameSelection
    case statistics
    case settings
    case game(GameType, GameDifficulty, Int)
}

struct MainHubView: View {
    @ObservedObject var gameManager: GameManager
    @State private var navigationPath = NavigationPath()
    @State private var appeared = false
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack {
                BackgroundView2()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Welcome, Traveler")
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .foregroundColor(Color.appContrast)
                                
                                Text("Continue your journey")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(Color.appContrast.opacity(0.7))
                            }
                            
                            Spacer()
                            
                            // Badge count
                            HStack(spacing: 6) {
                                Image(systemName: "trophy.fill")
                                    .foregroundColor(Color.appAccent)
                                Text("\(gameManager.unlockedBadgesCount)")
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                    .foregroundColor(Color.appContrast)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(20)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                        .slideUp(delay: 0.1)
                        
                        // Progress Summary Card
                        ProgressSummaryCard(gameManager: gameManager)
                            .padding(.horizontal, 24)
                            .slideUp(delay: 0.2)
                        
                        // Game Worlds Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Game Worlds")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(Color.appContrast)
                                .padding(.horizontal, 24)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(GameType.allCases, id: \.self) { gameType in
                                        GameWorldCard(
                                            gameType: gameType,
                                            completedLevels: gameManager.getCompletedLevelsCount(for: gameType)
                                        )
                                        .onTapGesture {
                                            navigationPath.append(NavigationDestination.gameSelection)
                                        }
                                    }
                                }
                                .padding(.horizontal, 24)
                            }
                        }
                        .slideUp(delay: 0.3)
                        
                        // Recent Badges
                        RecentBadgesSection(badges: gameManager.badges.filter { $0.isUnlocked }.prefix(3).map { $0 })
                            .padding(.horizontal, 24)
                            .slideUp(delay: 0.4)
                        
                        // Navigation Buttons
                        VStack(spacing: 14) {
                            Button(action: {
                                navigationPath.append(NavigationDestination.gameSelection)
                            }) {
                                HStack {
                                    Image(systemName: "play.fill")
                                    Text("Play")
                                }
                            }
                            .buttonStyle(PrimaryButtonStyle(gradient: AppGradients.greenButton, minWidth: 200))
                            
                            HStack(spacing: 14) {
                                Button(action: {
                                    navigationPath.append(NavigationDestination.statistics)
                                }) {
                                    HStack {
                                        Image(systemName: "chart.bar.fill")
                                        Text("Statistics")
                                    }
                                }
                                .buttonStyle(SecondaryButtonStyle(minWidth: 130))
                                
                                Button(action: {
                                    navigationPath.append(NavigationDestination.settings)
                                }) {
                                    HStack {
                                        Image(systemName: "gearshape.fill")
                                        Text("Settings")
                                    }
                                }
                                .buttonStyle(SecondaryButtonStyle(minWidth: 130))
                            }
                        }
                        .padding(.top, 8)
                        .padding(.horizontal, 24)
                        .slideUp(delay: 0.5)
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationDestination(for: NavigationDestination.self) { destination in
                switch destination {
                case .gameSelection:
                    GameSelectionView(gameManager: gameManager, navigationPath: $navigationPath)
                case .statistics:
                    StatisticsView(gameManager: gameManager)
                case .settings:
                    SettingsView(gameManager: gameManager, navigationPath: $navigationPath)
                case .game(let gameType, let difficulty, let level):
                    GameContainerView(
                        gameManager: gameManager,
                        gameType: gameType,
                        difficulty: difficulty,
                        level: level,
                        navigationPath: $navigationPath
                    )
                }
            }
        }
    }
}

struct ProgressSummaryCard: View {
    @ObservedObject var gameManager: GameManager
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Your Progress")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color.appContrast)
                Spacer()
            }
            
            HStack(spacing: 0) {
                ProgressStatItem(
                    value: "\(gameManager.stats.levelsCompleted)",
                    label: "Completed",
                    icon: "checkmark.circle.fill",
                    color: Color.appContrast
                )
                
                Divider()
                    .frame(height: 40)
                
                ProgressStatItem(
                    value: "\(gameManager.stats.bestStreak)",
                    label: "Best Streak",
                    icon: "flame.fill",
                    color: Color.appAccent
                )
                
                Divider()
                    .frame(height: 40)
                
                ProgressStatItem(
                    value: "\(gameManager.unlockedBadgesCount)/\(gameManager.totalBadgesCount)",
                    label: "Badges",
                    icon: "trophy.fill",
                    color: Color.appAccent
                )
            }
        }
        .cardStyle()
    }
}

struct ProgressStatItem: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(Color.appContrast)
            
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(Color.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

struct GameWorldCard: View {
    let gameType: GameType
    let completedLevels: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(gameType == .pathPuzzle ? 
                          LinearGradient(colors: [Color.appContrast, Color.appContrast.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                          LinearGradient(colors: [Color.appAccent, Color.appAccent.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 160, height: 100)
                
                Image(systemName: gameType.icon)
                    .font(.system(size: 40))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(gameType.rawValue)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color.appContrast)
                
                Text("\(completedLevels)/\(gameType.levelCount) levels")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(Color.gray)
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.95))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

struct RecentBadgesSection: View {
    let badges: [Badge]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Achievements")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Color.appContrast)
            
            if badges.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "trophy")
                            .font(.system(size: 30))
                            .foregroundColor(Color.gray.opacity(0.5))
                        Text("Complete levels to earn badges!")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color.gray)
                    }
                    .padding(.vertical, 20)
                    Spacer()
                }
                .cardStyle()
            } else {
                HStack(spacing: 12) {
                    ForEach(badges) { badge in
                        BadgeMiniCard(badge: badge)
                    }
                    Spacer()
                }
            }
        }
    }
}

struct BadgeMiniCard: View {
    let badge: Badge
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(Color(badge.color).opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: badge.icon)
                    .font(.system(size: 22))
                    .foregroundColor(Color(badge.color))
            }
            
            Text(badge.name)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(Color.appContrast)
                .lineLimit(1)
        }
        .frame(width: 80)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.9))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    MainHubView(gameManager: GameManager())
}

