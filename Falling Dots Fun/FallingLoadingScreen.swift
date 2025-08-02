import SwiftUI

// MARK: - Protocols for extensibility

protocol FallingProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol FallingBackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Enhanced loading structure

struct FallingLoadingOverlay<Background: View>: View, FallingProgressDisplayable {
    let progress: Double
    let backgroundView: Background
    
    var progressPercentage: Int { Int(progress * 100) }
    
    init(progress: Double, @ViewBuilder background: () -> Background) {
        self.progress = progress
        self.backgroundView = background()
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                backgroundView
                content(in: geo)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
    
    private func content(in geometry: GeometryProxy) -> some View {
        let isLandscape = geometry.size.width > geometry.size.height
        
        return Group {
            if isLandscape {
                horizontalLayout(in: geometry)
            } else {
                verticalLayout(in: geometry)
            }
        }
    }
    
    private func verticalLayout(in geometry: GeometryProxy) -> some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Main title
            VStack(spacing: 16) {
                Text("FALLING DOTS")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "#1BD8FD"), Color(hex: "#0FC9FA")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color(hex: "#1BD8FD").opacity(0.3), radius: 10, x: 0, y: 5)
                
                Text("FUN")
                    .font(.system(size: 32, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                    .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)
            }
            
            // Progress section
            progressSection(width: geometry.size.width * 0.7)
            
            Spacer()
        }
        .padding(.horizontal, 20)
    }
    
    private func horizontalLayout(in geometry: GeometryProxy) -> some View {
        HStack {
            Spacer()
            
            VStack(spacing: 30) {
                // Main title
                VStack(spacing: 12) {
                    Text("FALLING DOTS")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#1BD8FD"), Color(hex: "#0FC9FA")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color(hex: "#1BD8FD").opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    Text("FUN")
                        .font(.system(size: 24, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                }
                
                // Progress section
                progressSection(width: geometry.size.width * 0.3)
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
    }
    
    private func progressSection(width: CGFloat) -> some View {
        VStack(spacing: 20) {
            // Loading text with animation
            HStack(spacing: 8) {
                Text("Loading")
                    .font(.system(size: 20, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                
                Text("\(progressPercentage)%")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#1BD8FD"))
                    .shadow(color: Color(hex: "#1BD8FD").opacity(0.5), radius: 3, x: 0, y: 1)
            }
            .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
            
            // Progress bar
            FallingProgressBar(value: progress)
                .frame(width: width, height: 12)
            
            // Animated dots
            HStack(spacing: 8) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color(hex: "#1BD8FD"))
                        .frame(width: 8, height: 8)
                        .scaleEffect(progress > Double(index) * 0.3 ? 1.2 : 0.8)
                        .animation(
                            .easeInOut(duration: 0.6)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.2),
                            value: progress
                        )
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "#1BD8FD").opacity(0.15),
                            Color(hex: "#0FC9FA").opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#1BD8FD").opacity(0.3),
                                    Color(hex: "#0FC9FA").opacity(0.2)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: Color(hex: "#1BD8FD").opacity(0.2), radius: 15, x: 0, y: 8)
    }
}

// MARK: - Background views

extension FallingLoadingOverlay where Background == FallingBackground {
    init(progress: Double) {
        self.init(progress: progress) { FallingBackground() }
    }
}

struct FallingBackground: View, FallingBackgroundProviding {
    func makeBackground() -> some View {
        ZStack {
            // Main gradient background
            LinearGradient(
                colors: [
                    Color(hex: "#0A1A2A"),
                    Color(hex: "#1A2A3A"),
                    Color(hex: "#0A1A2A")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Animated background elements
            GeometryReader { geometry in
                ZStack {
                    // Floating circles
                    ForEach(0..<6) { index in
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(hex: "#1BD8FD").opacity(0.1),
                                        Color(hex: "#1BD8FD").opacity(0.05),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 20,
                                    endRadius: 100
                                )
                            )
                            .frame(width: 200, height: 200)
                            .position(
                                x: CGFloat.random(in: 0...geometry.size.width),
                                y: CGFloat.random(in: 0...geometry.size.height)
                            )
                            .animation(
                                .easeInOut(duration: Double.random(in: 3...6))
                                .repeatForever(autoreverses: true),
                                value: UUID()
                            )
                    }
                }
            }
        }
    }
    
    var body: some View {
        makeBackground()
    }
}

// MARK: - Animated progress bar

struct FallingProgressBar: View {
    let value: Double
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background track
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white.opacity(0.1))
                    .frame(height: geometry.size.height)
                
                // Progress track
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "#1BD8FD"),
                                Color(hex: "#0FC9FA"),
                                Color(hex: "#1BD8FD")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: CGFloat(value) * geometry.size.width, height: geometry.size.height)
                    .animation(.easeInOut(duration: 0.3), value: value)
                    .overlay(
                        // Shimmer effect
                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.3),
                                        Color.white.opacity(0.1),
                                        Color.white.opacity(0.3)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: CGFloat(value) * geometry.size.width, height: geometry.size.height)
                            .mask(
                                RoundedRectangle(cornerRadius: 6)
                                    .frame(width: CGFloat(value) * geometry.size.width, height: geometry.size.height)
                            )
                            .animation(
                                .linear(duration: 2)
                                .repeatForever(autoreverses: false),
                                value: value
                            )
                    )
            }
        }
    }
}

// MARK: - Preview

#Preview("Vertical") {
    FallingLoadingOverlay(progress: 0.65)
}

#Preview("Horizontal") {
    FallingLoadingOverlay(progress: 0.65)
        .previewInterfaceOrientation(.landscapeRight)
}

