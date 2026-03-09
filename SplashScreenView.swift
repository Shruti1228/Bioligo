import SwiftUI

struct SplashScreenView: View {
    @Environment(ThemeManager.self) private var theme
    @State private var logoScale: CGFloat = 0.3
    @State private var logoOpacity: Double = 0
    @State private var textOffset: CGFloat = 30
    @State private var textOpacity: Double = 0
    @State private var dotsAppeared = false
    @State private var glowIntensity: Double = 0
    @State private var champOpacity: Double = 0
    @State private var champOffset: CGFloat = 30
    @State private var buttonOpacity: Double = 0
    @State private var buttonOffset: CGFloat = 60
    @State private var contentShiftUp: CGFloat = 40
    
    var onContinue: (() -> Void)?
    
    var body: some View {
        ZStack {
            // Background image
            Image("background")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .ignoresSafeArea()
            
            // Subtle overlay for readability
            theme.splashGradient
                .opacity(0.3)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                // Unified cluster for Logo and App name so they move together
                VStack(spacing: 24) {
                    // App Logo
                    ZStack {
                        Image("logo")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 180, height: 180)
                            .clipShape(Circle())
                    }
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
                    
                    // App name
                    VStack(spacing: 8) {
                        Text("Bioligo")
                            .font(AppFont.rounded(42, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [theme.accentBlue, theme.accentPurple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        
                        Text("Explore • Learn • Discover")
                            .font(AppFont.rounded(16, weight: .medium))
                            .foregroundColor(theme.secondaryText)
                    }
                    .offset(y: textOffset)
                    .opacity(textOpacity)
                }
                .offset(y: contentShiftUp)
                
                Text("Hey Champ! Curious to\nLearn About Your Body?")
                    .font(AppFont.rounded(28, weight: .bold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                    .padding(.top, 32)
                    .opacity(champOpacity)
                    .offset(y: champOffset + contentShiftUp)
                
                Spacer()
                
                PulseButton(
                    title: "Let's Go!",
                    icon: "arrow.right.circle.fill",
                    color: theme.accentBlue
                ) {
                    onContinue?()
                }
                .padding(.bottom, 60)
                .opacity(buttonOpacity)
                .offset(y: buttonOffset)
            }
        }
        .onAppear {
            // Logo bounce in
            withAnimation(.spring(response: 0.7, dampingFraction: 0.5).delay(0.2)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            
            // Dots appear
            withAnimation(.easeOut(duration: 0.8).delay(0.5)) {
                dotsAppeared = true
            }
            
            // Text slide up
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.8)) {
                textOffset = 0
                textOpacity = 1.0
            }
            
            // Glow pulse
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true).delay(1.0)) {
                glowIntensity = 1.0
            }
            
            // Smooth slide up for top content
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7).delay(2.0)) {
                contentShiftUp = -20
            }
            
            // Show new text (fades and slides in seamlessly)
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(2.1)) {
                champOpacity = 1.0
                champOffset = 0
            }
            
            // Slide button gently from bottom
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(2.5)) {
                buttonOpacity = 1.0
                buttonOffset = 0
            }
        }
    }
}

// MARK: - Dot Body Figure
struct DotBodyFigure: View {
    var body: some View {
        Canvas { context, size in
            let cx = size.width / 2
            let cy = size.height / 2
            let scale = min(size.width, size.height) / 200
            
            let bodyPoints: [(CGFloat, CGFloat, CGFloat)] = [
                // Head (circle of dots)
                (0, -70, 5), (8, -72, 4), (-8, -72, 4),
                (14, -68, 4), (-14, -68, 4),
                (16, -62, 4), (-16, -62, 4),
                (14, -56, 4), (-14, -56, 4),
                (8, -52, 4), (-8, -52, 4), (0, -50, 5),
                // Neck
                (0, -44, 4),
                // Shoulders
                (-6, -38, 4), (6, -38, 4),
                (-14, -36, 4), (14, -36, 4),
                (-22, -34, 4), (22, -34, 4),
                (-28, -32, 4), (28, -32, 4),
                // Torso left
                (-28, -24, 4), (-26, -16, 4), (-24, -8, 4),
                (-22, 0, 4), (-20, 8, 4), (-18, 16, 4),
                // Torso right
                (28, -24, 4), (26, -16, 4), (24, -8, 4),
                (22, 0, 4), (20, 8, 4), (18, 16, 4),
                // Hips
                (-16, 22, 4), (16, 22, 4),
                (-10, 26, 4), (10, 26, 4),
                // Left leg
                (-12, 32, 4), (-13, 40, 4), (-14, 48, 4),
                (-15, 56, 4), (-16, 64, 4), (-17, 72, 4),
                // Right leg
                (12, 32, 4), (13, 40, 4), (14, 48, 4),
                (15, 56, 4), (16, 64, 4), (17, 72, 4),
                // Left arm
                (-34, -28, 4), (-38, -22, 4), (-40, -14, 4),
                (-42, -6, 4), (-43, 2, 4), (-44, 10, 4),
                // Right arm
                (34, -28, 4), (38, -22, 4), (40, -14, 4),
                (42, -6, 4), (43, 2, 4), (44, 10, 4),
                // Eyes (smile)
                (-5, -64, 3), (5, -64, 3),
                // Smile
                (-4, -58, 2), (0, -56, 2), (4, -58, 2),
            ]
            
            let colors: [Color] = [
                Color(red: 0.4, green: 0.75, blue: 1.0),
                Color(red: 0.55, green: 0.65, blue: 1.0),
                Color(red: 0.7, green: 0.5, blue: 1.0),
                Color(red: 0.5, green: 0.85, blue: 0.9),
            ]
            
            for (i, point) in bodyPoints.enumerated() {
                let x = cx + point.0 * scale
                let y = cy + point.1 * scale
                let r = point.2 * scale
                let color = colors[i % colors.count]
                
                // Glow
                let glowRect = CGRect(x: x - r * 2, y: y - r * 2, width: r * 4, height: r * 4)
                context.fill(
                    Path(ellipseIn: glowRect),
                    with: .color(color.opacity(0.2))
                )
                
                // Dot
                let dotRect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
                context.fill(
                    Path(ellipseIn: dotRect),
                    with: .color(color)
                )
            }
        }
        .frame(width: 200, height: 200)
    }
}
