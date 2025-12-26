//
//  Theme.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI

// MARK: - Color Extensions

extension Color {
    static let appBackground = Color("BackgroundPrimary")
    static let appAccent = Color("AccentPrimary")
    static let appContrast = Color("ContrastPrimary")
    
    static let cardBackground = Color.white.opacity(0.95)
    static let shadowColor = Color.black.opacity(0.1)
}

// MARK: - Gradient Definitions

struct AppGradients {
    static let background = LinearGradient(
        colors: [Color.appBackground, Color.appBackground.opacity(0.85)],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let warmSunset = LinearGradient(
        colors: [Color.appBackground, Color.appAccent.opacity(0.6)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let forestPath = LinearGradient(
        colors: [Color.appContrast.opacity(0.3), Color.appBackground],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let goldenHour = LinearGradient(
        colors: [Color.appAccent.opacity(0.4), Color.appBackground, Color.appContrast.opacity(0.2)],
        startPoint: .topTrailing,
        endPoint: .bottomLeading
    )
    
    static let meadow = LinearGradient(
        colors: [Color.appBackground.opacity(0.9), Color.appContrast.opacity(0.15), Color.appBackground],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let button = LinearGradient(
        colors: [Color.appAccent, Color.appAccent.opacity(0.85)],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let greenButton = LinearGradient(
        colors: [Color.appContrast, Color.appContrast.opacity(0.85)],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Button Styles

struct PrimaryButtonStyle: ButtonStyle {
    var gradient: LinearGradient = AppGradients.button
    var minWidth: CGFloat = 140
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .foregroundColor(.white)
            .frame(minWidth: minWidth)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(gradient)
            .cornerRadius(14)
            .shadow(color: Color.black.opacity(0.15), radius: 4, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    var minWidth: CGFloat = 140
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .foregroundColor(Color.appContrast)
            .frame(minWidth: minWidth)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.9))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.appContrast.opacity(0.3), lineWidth: 1.5)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 3, x: 0, y: 1)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct GameCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Card View Modifier

struct CardModifier: ViewModifier {
    var padding: CGFloat = 20
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.cardBackground)
            .cornerRadius(20)
            .shadow(color: Color.shadowColor, radius: 8, x: 0, y: 4)
    }
}

extension View {
    func cardStyle(padding: CGFloat = 20) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

// MARK: - Animated Background Views

struct BackgroundView1: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            AppGradients.warmSunset
            
            // Decorative circles
            Circle()
                .fill(Color.appAccent.opacity(0.15))
                .frame(width: 300, height: 300)
                .offset(x: -100, y: animate ? -200 : -180)
                .blur(radius: 40)
            
            Circle()
                .fill(Color.appContrast.opacity(0.1))
                .frame(width: 250, height: 250)
                .offset(x: 120, y: animate ? 300 : 280)
                .blur(radius: 30)
            
            // Path decoration
            WavyPath()
                .stroke(Color.white.opacity(0.2), lineWidth: 3)
                .frame(height: 200)
                .offset(y: 150)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

struct BackgroundView2: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            AppGradients.forestPath
            
            // Mountains
            MountainShape()
                .fill(Color.appContrast.opacity(0.15))
                .offset(y: 200)
            
            MountainShape()
                .fill(Color.appContrast.opacity(0.1))
                .scaleEffect(x: -1)
                .offset(x: 50, y: 250)
            
            // Sun
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.appAccent.opacity(0.6), Color.appAccent.opacity(0)],
                        center: .center,
                        startRadius: 20,
                        endRadius: 80
                    )
                )
                .frame(width: 160, height: 160)
                .offset(x: 100, y: animate ? -280 : -290)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

struct BackgroundView3: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            AppGradients.goldenHour
            
            // Floating shapes
            ForEach(0..<5, id: \.self) { i in
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 100 + CGFloat(i * 20), height: 100 + CGFloat(i * 20))
                    .rotationEffect(.degrees(Double(i * 15) + (animate ? 10 : 0)))
                    .offset(
                        x: CGFloat(i * 40 - 80),
                        y: CGFloat(i * 60 - 150) + (animate ? 10 : 0)
                    )
            }
            
            // Road
            RoadPath()
                .stroke(Color.appContrast.opacity(0.2), lineWidth: 8)
                .offset(y: 200)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

struct BackgroundView4: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            AppGradients.meadow
            
            // Trees
            ForEach(0..<6, id: \.self) { i in
                TreeShape()
                    .fill(Color.appContrast.opacity(0.12 + Double(i) * 0.02))
                    .frame(width: 60 + CGFloat(i * 10), height: 100 + CGFloat(i * 15))
                    .offset(
                        x: CGFloat(i * 70 - 175),
                        y: 280 + CGFloat(i % 2 == 0 ? 0 : 20)
                    )
            }
            
            // Stars
            ForEach(0..<8, id: \.self) { i in
                Image(systemName: "sparkle")
                    .font(.system(size: 12 + CGFloat(i % 3) * 4))
                    .foregroundColor(Color.appAccent.opacity(animate ? 0.6 : 0.3))
                    .offset(
                        x: CGFloat((i * 47) % 300 - 150),
                        y: CGFloat((i * 31) % 200 - 300)
                    )
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

// MARK: - Custom Shapes

struct WavyPath: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        path.move(to: CGPoint(x: 0, y: height * 0.5))
        
        path.addCurve(
            to: CGPoint(x: width * 0.25, y: height * 0.3),
            control1: CGPoint(x: width * 0.1, y: height * 0.5),
            control2: CGPoint(x: width * 0.15, y: height * 0.3)
        )
        
        path.addCurve(
            to: CGPoint(x: width * 0.5, y: height * 0.5),
            control1: CGPoint(x: width * 0.35, y: height * 0.3),
            control2: CGPoint(x: width * 0.4, y: height * 0.5)
        )
        
        path.addCurve(
            to: CGPoint(x: width * 0.75, y: height * 0.7),
            control1: CGPoint(x: width * 0.6, y: height * 0.5),
            control2: CGPoint(x: width * 0.65, y: height * 0.7)
        )
        
        path.addCurve(
            to: CGPoint(x: width, y: height * 0.5),
            control1: CGPoint(x: width * 0.85, y: height * 0.7),
            control2: CGPoint(x: width * 0.95, y: height * 0.5)
        )
        
        return path
    }
}

struct MountainShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: rect.width * 0.2, y: rect.height * 0.6))
        path.addLine(to: CGPoint(x: rect.width * 0.35, y: rect.height * 0.75))
        path.addLine(to: CGPoint(x: rect.width * 0.5, y: rect.height * 0.3))
        path.addLine(to: CGPoint(x: rect.width * 0.65, y: rect.height * 0.5))
        path.addLine(to: CGPoint(x: rect.width * 0.8, y: rect.height * 0.4))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height * 0.7))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.closeSubpath()
        
        return path
    }
}

struct RoadPath: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        path.move(to: CGPoint(x: rect.width * 0.3, y: 0))
        path.addQuadCurve(
            to: CGPoint(x: rect.width * 0.7, y: rect.height),
            control: CGPoint(x: rect.width * 0.5, y: rect.height * 0.5)
        )
        
        return path
    }
}

struct TreeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        // Triangle tree
        path.move(to: CGPoint(x: rect.width * 0.5, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height * 0.7))
        path.addLine(to: CGPoint(x: rect.width * 0.6, y: rect.height * 0.7))
        path.addLine(to: CGPoint(x: rect.width * 0.6, y: rect.height))
        path.addLine(to: CGPoint(x: rect.width * 0.4, y: rect.height))
        path.addLine(to: CGPoint(x: rect.width * 0.4, y: rect.height * 0.7))
        path.addLine(to: CGPoint(x: 0, y: rect.height * 0.7))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Animation Modifiers

struct FadeInModifier: ViewModifier {
    @State private var opacity: Double = 0
    let delay: Double
    
    func body(content: Content) -> some View {
        content
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeIn(duration: 0.5).delay(delay)) {
                    opacity = 1
                }
            }
    }
}

struct SlideUpModifier: ViewModifier {
    @State private var offset: CGFloat = 30
    @State private var opacity: Double = 0
    let delay: Double
    
    func body(content: Content) -> some View {
        content
            .offset(y: offset)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(delay)) {
                    offset = 0
                    opacity = 1
                }
            }
    }
}

struct ScaleInModifier: ViewModifier {
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    let delay: Double
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(delay)) {
                    scale = 1
                    opacity = 1
                }
            }
    }
}

extension View {
    func fadeIn(delay: Double = 0) -> some View {
        modifier(FadeInModifier(delay: delay))
    }
    
    func slideUp(delay: Double = 0) -> some View {
        modifier(SlideUpModifier(delay: delay))
    }
    
    func scaleIn(delay: Double = 0) -> some View {
        modifier(ScaleInModifier(delay: delay))
    }
}
