//
//  StatisticsView.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI

struct StatisticsView: View {
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            BackgroundView3()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Your Statistics")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(Color.appContrast)
                        
                        Text("Track your journey progress")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(Color.appContrast.opacity(0.7))
                    }
                    .padding(.top, 20)
                    .slideUp(delay: 0.1)
                    
                    // Main Stats Grid
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                        StatCard(
                            icon: "gamecontroller.fill",
                            value: "\(gameManager.stats.totalLevelsPlayed)",
                            label: "Levels Played",
                            color: Color.appAccent
                        )
                        
                        StatCard(
                            icon: "checkmark.circle.fill",
                            value: "\(gameManager.stats.levelsCompleted)",
                            label: "Completed",
                            color: Color.appContrast
                        )
                        
                        StatCard(
                            icon: "flame.fill",
                            value: "\(gameManager.stats.bestStreak)",
                            label: "Best Streak",
                            color: Color.appAccent
                        )
                        
                        StatCard(
                            icon: "trophy.fill",
                            value: "\(gameManager.unlockedBadgesCount)",
                            label: "Badges",
                            color: Color.appContrast
                        )
                    }
                    .padding(.horizontal, 20)
                    .slideUp(delay: 0.2)
                    
                    // Game-specific stats
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Games Progress")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color.appContrast)
                        
                        ForEach(GameType.allCases, id: \.self) { gameType in
                            GameProgressCard(
                                gameType: gameType,
                                completedLevels: gameManager.getCompletedLevelsCount(for: gameType)
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .slideUp(delay: 0.3)
                    
                    // Badges Section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("All Badges")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(Color.appContrast)
                            
                            Spacer()
                            
                            Text("\(gameManager.unlockedBadgesCount)/\(gameManager.totalBadgesCount)")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(Color.appAccent)
                        }
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ], spacing: 12) {
                            ForEach(gameManager.badges) { badge in
                                BadgeCard(badge: badge)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .slideUp(delay: 0.4)
                    
                    Spacer(minLength: 40)
                }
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

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(Color.appContrast)
            
            Text(label)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(Color.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white.opacity(0.95))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

struct GameProgressCard: View {
    let gameType: GameType
    let completedLevels: Int
    
    var progress: Double {
        Double(completedLevels) / Double(gameType.levelCount)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        gameType == .pathPuzzle ?
                        Color.appContrast.opacity(0.1) :
                        Color.appAccent.opacity(0.1)
                    )
                    .frame(width: 50, height: 50)
                
                Image(systemName: gameType.icon)
                    .font(.system(size: 22))
                    .foregroundColor(gameType == .pathPuzzle ? Color.appContrast : Color.appAccent)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(gameType.rawValue)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color.appContrast)
                    
                    Spacer()
                    
                    Text("\(completedLevels)/\(gameType.levelCount)")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.gray)
                }
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                gameType == .pathPuzzle ?
                                Color.appContrast :
                                Color.appAccent
                            )
                            .frame(width: geometry.size.width * CGFloat(progress), height: 8)
                    }
                }
                .frame(height: 8)
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.95))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct BadgeCard: View {
    let badge: Badge
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(
                        badge.isUnlocked ?
                        Color(badge.color).opacity(0.2) :
                        Color.gray.opacity(0.1)
                    )
                    .frame(width: 55, height: 55)
                
                Image(systemName: badge.icon)
                    .font(.system(size: 24))
                    .foregroundColor(
                        badge.isUnlocked ?
                        Color(badge.color) :
                        Color.gray.opacity(0.4)
                    )
                
                if !badge.isUnlocked {
                    Circle()
                        .fill(Color.white.opacity(0.5))
                        .frame(width: 55, height: 55)
                    
                    Image(systemName: "lock.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Color.gray.opacity(0.6))
                }
            }
            
            Text(badge.name)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(badge.isUnlocked ? Color.appContrast : Color.gray)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            Text(badge.description)
                .font(.system(size: 9, weight: .medium, design: .rounded))
                .foregroundColor(Color.gray.opacity(0.8))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(Color.white.opacity(0.95))
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    NavigationStack {
        StatisticsView(gameManager: GameManager())
    }
}

