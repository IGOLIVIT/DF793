//
//  ContentView.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var gameManager = GameManager.shared
    
    var body: some View {
        Group {
            if gameManager.hasCompletedOnboarding {
                MainHubView(gameManager: gameManager)
            } else {
                OnboardingView(gameManager: gameManager)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: gameManager.hasCompletedOnboarding)
    }
}

#Preview {
    ContentView()
}
