import SwiftUI

// MARK: - Theme Manager
@Observable
final class ThemeManager {
    var isDarkMode: Bool {
        didSet { UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode") }
    }
    
    init() {
        self.isDarkMode = UserDefaults.standard.bool(forKey: "isDarkMode")
    }
    
    // MARK: - Background Colors
    var backgroundColor: Color {
        isDarkMode ? Color(red: 0.08, green: 0.08, blue: 0.14) : Color(red: 0.96, green: 0.97, blue: 1.0)
    }
    
    var cardBackground: Color {
        isDarkMode ? Color(red: 0.14, green: 0.14, blue: 0.22) : .white
    }
    
    var surfaceColor: Color {
        isDarkMode ? Color(red: 0.18, green: 0.18, blue: 0.28) : Color(red: 0.94, green: 0.95, blue: 0.98)
    }
    
    // MARK: - Text Colors
    var primaryText: Color {
        isDarkMode ? .white : Color(red: 0.15, green: 0.15, blue: 0.25)
    }
    
    var secondaryText: Color {
        isDarkMode ? Color(red: 0.7, green: 0.7, blue: 0.8) : Color(red: 0.45, green: 0.45, blue: 0.55)
    }
    
    // MARK: - Accent Colors
    var accentOrange: Color { Color(red: 1.0, green: 0.58, blue: 0.2) }
    var accentBlue: Color { Color(red: 0.35, green: 0.55, blue: 1.0) }
    var accentPink: Color { Color(red: 1.0, green: 0.4, blue: 0.6) }
    var accentGreen: Color { Color(red: 0.3, green: 0.85, blue: 0.55) }
    var accentPurple: Color { Color(red: 0.6, green: 0.4, blue: 1.0) }
    var accentTeal: Color { Color(red: 0.2, green: 0.8, blue: 0.8) }
    var accentYellow: Color { Color(red: 1.0, green: 0.82, blue: 0.2) }
    
    // MARK: - Gradients
    var splashGradient: LinearGradient {
        LinearGradient(
            colors: isDarkMode
                ? [Color(red: 0.1, green: 0.05, blue: 0.25), Color(red: 0.05, green: 0.1, blue: 0.2)]
                : [Color(red: 0.85, green: 0.9, blue: 1.0), Color(red: 0.95, green: 0.85, blue: 0.95)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var bodyGradient: LinearGradient {
        LinearGradient(
            colors: isDarkMode
                ? [Color(red: 0.08, green: 0.08, blue: 0.16), Color(red: 0.12, green: 0.08, blue: 0.18)]
                : [Color(red: 0.95, green: 0.97, blue: 1.0), Color(red: 1.0, green: 0.95, blue: 0.97)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    var tabBarGradient: LinearGradient {
        LinearGradient(
            colors: isDarkMode
                ? [Color.white.opacity(0.08), Color.white.opacity(0.04)]
                : [Color.white.opacity(0.9), Color.white.opacity(0.7)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

// MARK: - Custom Modifiers
struct FrostedGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

struct GlowModifier: ViewModifier {
    var color: Color
    var radius: CGFloat = 12
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.5), radius: radius, x: 0, y: 0)
            .shadow(color: color.opacity(0.25), radius: radius * 2, x: 0, y: 0)
    }
}

struct PulseAnimationModifier: ViewModifier {
    @State private var isPulsing = false
    var scale: CGFloat = 1.06
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? scale : 1.0)
            .animation(
                .easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                value: isPulsing
            )
            .onAppear { isPulsing = true }
    }
}

struct BounceInModifier: ViewModifier {
    @State private var appeared = false
    var delay: Double = 0
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(appeared ? 1.0 : 0.3)
            .opacity(appeared ? 1.0 : 0.0)
            .animation(
                .spring(response: 0.6, dampingFraction: 0.6).delay(delay),
                value: appeared
            )
            .onAppear { appeared = true }
    }
}

struct SlideUpModifier: ViewModifier {
    @State private var appeared = false
    var delay: Double = 0
    
    func body(content: Content) -> some View {
        content
            .offset(y: appeared ? 0 : 40)
            .opacity(appeared ? 1.0 : 0.0)
            .animation(
                .spring(response: 0.7, dampingFraction: 0.8).delay(delay),
                value: appeared
            )
            .onAppear { appeared = true }
    }
}

// MARK: - View Extensions
extension View {
    func frostedGlass(cornerRadius: CGFloat = 20) -> some View {
        modifier(FrostedGlassModifier(cornerRadius: cornerRadius))
    }
    
    func glowEffect(color: Color, radius: CGFloat = 12) -> some View {
        modifier(GlowModifier(color: color, radius: radius))
    }
    
    func pulseAnimation(scale: CGFloat = 1.06) -> some View {
        modifier(PulseAnimationModifier(scale: scale))
    }
    
    func bounceIn(delay: Double = 0) -> some View {
        modifier(BounceInModifier(delay: delay))
    }
    
    func slideUp(delay: Double = 0) -> some View {
        modifier(SlideUpModifier(delay: delay))
    }
}

// MARK: - Typography
struct AppFont {
    static func rounded(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
    
    static var largeTitle: Font { rounded(34, weight: .bold) }
    static var title: Font { rounded(28, weight: .bold) }
    static var title2: Font { rounded(22, weight: .semibold) }
    static var title3: Font { rounded(20, weight: .semibold) }
    static var headline: Font { rounded(17, weight: .semibold) }
    static var body: Font { rounded(17, weight: .regular) }
    static var callout: Font { rounded(16, weight: .regular) }
    static var subheadline: Font { rounded(15, weight: .regular) }
    static var footnote: Font { rounded(13, weight: .regular) }
    static var caption: Font { rounded(12, weight: .regular) }
}
