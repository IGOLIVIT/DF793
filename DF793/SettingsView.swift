//
//  SettingsView.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var navigationPath: NavigationPath
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingResetAlert = false
    
    var body: some View {
        ZStack {
            BackgroundView4()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Settings")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(Color.appContrast)
                        
                        Text("Manage your journey")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(Color.appContrast.opacity(0.7))
                    }
                    .padding(.top, 20)
                    .slideUp(delay: 0.1)
                    
                    // Stats Summary Card
                    VStack(spacing: 16) {
                        HStack {
                            Text("Progress Summary")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(Color.appContrast)
                            Spacer()
                        }
                        
                        VStack(spacing: 14) {
                            SettingsStatRow(
                                icon: "gamecontroller.fill",
                                label: "Total Levels Played",
                                value: "\(gameManager.stats.totalLevelsPlayed)",
                                color: Color.appAccent
                            )
                            
                            Divider()
                            
                            SettingsStatRow(
                                icon: "checkmark.circle.fill",
                                label: "Levels Completed",
                                value: "\(gameManager.stats.levelsCompleted)",
                                color: Color.appContrast
                            )
                            
                            Divider()
                            
                            SettingsStatRow(
                                icon: "flame.fill",
                                label: "Best Streak",
                                value: "\(gameManager.stats.bestStreak)",
                                color: Color.appAccent
                            )
                            
                            Divider()
                            
                            SettingsStatRow(
                                icon: "flame",
                                label: "Current Streak",
                                value: "\(gameManager.stats.currentStreak)",
                                color: Color.appAccent
                            )
                            
                            Divider()
                            
                            SettingsStatRow(
                                icon: "trophy.fill",
                                label: "Badges Unlocked",
                                value: "\(gameManager.unlockedBadgesCount)/\(gameManager.totalBadgesCount)",
                                color: Color.appContrast
                            )
                        }
                    }
                    .cardStyle()
                    .padding(.horizontal, 20)
                    .slideUp(delay: 0.2)
                    
                    // Game Progress
                    VStack(spacing: 16) {
                        HStack {
                            Text("Game Progress")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(Color.appContrast)
                            Spacer()
                        }
                        
                        VStack(spacing: 14) {
                            ForEach(GameType.allCases, id: \.self) { gameType in
                                HStack {
                                    Image(systemName: gameType.icon)
                                        .font(.system(size: 20))
                                        .foregroundColor(gameType == .pathPuzzle ? Color.appContrast : Color.appAccent)
                                        .frame(width: 30)
                                    
                                    Text(gameType.rawValue)
                                        .font(.system(size: 15, weight: .medium, design: .rounded))
                                        .foregroundColor(Color.appContrast)
                                    
                                    Spacer()
                                    
                                    Text("\(gameManager.getCompletedLevelsCount(for: gameType))/\(gameType.levelCount) levels")
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundColor(Color.gray)
                                }
                                
                                if gameType != GameType.allCases.last {
                                    Divider()
                                }
                            }
                        }
                    }
                    .cardStyle()
                    .padding(.horizontal, 20)
                    .slideUp(delay: 0.3)
                    
                    // Reset Progress
                    VStack(spacing: 16) {
                        HStack {
                            Text("Data Management")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(Color.appContrast)
                            Spacer()
                        }
                        
                        Button(action: {
                            showingResetAlert = true
                        }) {
                            HStack {
                                Image(systemName: "trash.fill")
                                    .foregroundColor(.red)
                                
                                Text("Reset All Progress")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.red)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.red.opacity(0.5))
                            }
                            .padding(16)
                            .background(Color.red.opacity(0.08))
                            .cornerRadius(12)
                        }
                        
                        Text("This will delete all your progress, badges, and statistics. This action cannot be undone.")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(Color.gray)
                            .multilineTextAlignment(.center)
                    }
                    .cardStyle()
                    .padding(.horizontal, 20)
                    .slideUp(delay: 0.4)
                    
                    // App Info
                    VStack(spacing: 8) {
                        Text("Version 1.0.0")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(Color.gray)
                        
                        Text("Made with ❤️")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(Color.gray.opacity(0.7))
                    }
                    .padding(.top, 10)
                    .slideUp(delay: 0.5)
                    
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
        .alert("Reset Progress?", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                gameManager.resetProgress()
                navigationPath = NavigationPath()
            }
        } message: {
            Text("This will permanently delete all your progress, badges, and statistics. This cannot be undone.")
        }
    }
}

struct SettingsStatRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 28)
            
            Text(label)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(Color.appContrast)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView(gameManager: GameManager(), navigationPath: .constant(NavigationPath()))
    }
}

