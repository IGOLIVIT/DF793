//
//  OnboardingView.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var gameManager: GameManager
    @State private var currentPage = 0
    @State private var isAnimating = false
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "map.fill",
            title: "Begin Your Journey",
            description: "Embark on an adventure through engaging challenges that sharpen your mind and reward your progress.",
            backgroundColor: BackgroundView1()
        ),
        OnboardingPage(
            icon: "puzzlepiece.fill",
            title: "Master Mini-Games",
            description: "Explore unique puzzles and reflex challenges. Each game offers multiple levels that grow progressively harder.",
            backgroundColor: BackgroundView2()
        ),
        OnboardingPage(
            icon: "trophy.fill",
            title: "Earn Achievements",
            description: "Collect badges and trophies as you complete levels, build streaks, and conquer difficult challenges.",
            backgroundColor: BackgroundView3()
        ),
        OnboardingPage(
            icon: "arrow.right.circle.fill",
            title: "Ready to Start?",
            description: "Your path awaits. Track your progress, unlock rewards, and see how far you can go!",
            backgroundColor: BackgroundView4()
        )
    ]
    
    var body: some View {
        ZStack {
            // Background
            pages[currentPage].backgroundView
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.5), value: currentPage)
            
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 60)
                
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentPage)
                
                // Page indicator
                HStack(spacing: 10) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color.appContrast : Color.white.opacity(0.5))
                            .frame(width: currentPage == index ? 12 : 8, height: currentPage == index ? 12 : 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 30)
                
                // Buttons
                HStack(spacing: 16) {
                    if currentPage > 0 {
                        Button(action: {
                            withAnimation {
                                currentPage -= 1
                            }
                        }) {
                            Text("Back")
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        .transition(.opacity.combined(with: .move(edge: .leading)))
                    }
                    
                    Button(action: {
                        if currentPage < pages.count - 1 {
                            withAnimation {
                                currentPage += 1
                            }
                        } else {
                            gameManager.completeOnboarding()
                        }
                    }) {
                        Text(currentPage < pages.count - 1 ? "Next" : "Start")
                    }
                    .buttonStyle(PrimaryButtonStyle(gradient: AppGradients.greenButton))
                }
                .frame(height: 54)
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
                .animation(.easeInOut(duration: 0.2), value: currentPage)
            }
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let backgroundColor: AnyView
    
    init<V: View>(icon: String, title: String, description: String, backgroundColor: V) {
        self.icon = icon
        self.title = title
        self.description = description
        self.backgroundColor = AnyView(backgroundColor)
    }
    
    var backgroundView: some View {
        backgroundColor
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var appeared = false
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Icon with animated container
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 140, height: 140)
                    .shadow(color: Color.black.opacity(0.1), radius: 15, x: 0, y: 8)
                
                Image(systemName: page.icon)
                    .font(.system(size: 60))
                    .foregroundColor(Color.appContrast)
                    .scaleEffect(appeared ? 1 : 0.5)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.2), value: appeared)
            }
            .scaleEffect(appeared ? 1 : 0.8)
            .opacity(appeared ? 1 : 0)
            .animation(.spring(response: 0.6, dampingFraction: 0.7), value: appeared)
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.appContrast)
                    .multilineTextAlignment(.center)
                    .offset(y: appeared ? 0 : 20)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.1), value: appeared)
                
                Text(page.description)
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(Color.appContrast.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
                    .offset(y: appeared ? 0 : 20)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.2), value: appeared)
            }
            
            Spacer()
            Spacer()
        }
        .onAppear {
            appeared = true
        }
        .onDisappear {
            appeared = false
        }
    }
}

#Preview {
    OnboardingView(gameManager: GameManager())
}

