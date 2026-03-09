import SwiftUI

// MARK: - Mood Model
enum MoodLevel: Int, CaseIterable {
    case bad = 0, notBad, good, excellent
    
    var label: String {
        switch self {
        case .bad: return "BAD"
        case .notBad: return "NOT BAD"
        case .good: return "GOOD"
        case .excellent: return "EXCELLENT"
        }
    }
    
    var sliderLabel: String {
        switch self {
        case .bad: return "Bad"
        case .notBad: return "Not bad"
        case .good: return "Good"
        case .excellent: return "Excellent"
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .bad: return Color(red: 0.99, green: 0.55, blue: 0.5) // Softer Red
        case .notBad: return Color(red: 1.0, green: 0.85, blue: 0.4) // Softer Yellow
        case .good: return Color(red: 0.8, green: 0.95, blue: 0.6) // Softer Green
        case .excellent: return Color(red: 1.0, green: 0.7, blue: 0.85) // Softer Pink
        }
    }
    
    var primaryUIColor: Color {
        switch self {
        case .bad: return Color(red: 0.55, green: 0.2, blue: 0.18)
        case .notBad: return Color(red: 0.55, green: 0.35, blue: 0.1)
        case .good: return Color(red: 0.25, green: 0.45, blue: 0.2)
        case .excellent: return Color(red: 0.55, green: 0.2, blue: 0.35)
        }
    }
    
    var secondaryUIColor: Color {
        primaryUIColor.opacity(0.15)
    }
}

// MARK: - Stylized Face Component
struct StylizedFace: View {
    let mood: MoodLevel
    let size: CGFloat
    
    var body: some View {
        VStack(spacing: size * 0.1) {
            // Eyes
            HStack(spacing: size * 0.15) {
                if mood == .notBad {
                    // Pill eyes for Not Bad
                    Capsule()
                        .fill(mood.primaryUIColor)
                        .frame(width: size * 0.35, height: size * 0.15)
                    Capsule()
                        .fill(mood.primaryUIColor)
                        .frame(width: size * 0.35, height: size * 0.15)
                } else if mood == .excellent {
                    // Bolder Star eyes for Excellent
                    Star(corners: 5, smoothness: 0.65) // Increased smoothness for boldness
                        .fill(mood.primaryUIColor)
                        .frame(width: size * 0.45, height: size * 0.45) // Slightly larger
                    Star(corners: 5, smoothness: 0.65)
                        .fill(mood.primaryUIColor)
                        .frame(width: size * 0.45, height: size * 0.45)
                } else {
                    // Circle eyes for Bad and Good
                    Circle()
                        .fill(mood.primaryUIColor)
                        .frame(width: size * 0.35, height: size * 0.35)
                    Circle()
                        .fill(mood.primaryUIColor)
                        .frame(width: size * 0.35, height: size * 0.35)
                }
            }
            .padding(.top, size * 0.1)
            
            // Mouth
            if mood == .good || mood == .excellent {
                // Smile (Excellent is wider and lower)
                ArcShape(startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
                    .stroke(mood.primaryUIColor, style: StrokeStyle(lineWidth: size * 0.12, lineCap: .round))
                    .frame(width: size * (mood == .excellent ? 0.5 : 0.3), height: size * 0.15)
                    .offset(y: mood == .excellent ? size * 0.05 : -size * 0.05)
            } else {
                // Frown (Bad and Not Bad)
                ArcShape(startAngle: .degrees(0), endAngle: .degrees(180), clockwise: true)
                    .stroke(mood.primaryUIColor, style: StrokeStyle(lineWidth: size * 0.1, lineCap: .round))
                    .frame(width: size * 0.25, height: size * 0.1)
                    .offset(y: size * 0.05)
            }
        }
        .frame(width: size, height: size)
    }
}

struct Star: Shape {
    let corners: Int
    let smoothness: CGFloat

    func path(in rect: CGRect) -> Path {
        guard corners >= 2 else { return Path() }

        let center = CGPoint(x: rect.width / 2, y: rect.height / 2)
        var currentAngle = -CGFloat.pi / 2
        let angleAdjustment = .pi * 2 / CGFloat(corners * 2)
        let innerRadius = rect.width / 2 * smoothness
        let outerRadius = rect.width / 2
        var path = Path()

        path.move(to: CGPoint(x: center.x + cos(currentAngle) * outerRadius, y: center.y + sin(currentAngle) * outerRadius))

        for i in 0..<corners * 2 {
            currentAngle += angleAdjustment
            let radius = i % 2 == 0 ? innerRadius : outerRadius
            path.addLine(to: CGPoint(x: center.x + cos(currentAngle) * radius, y: center.y + sin(currentAngle) * radius))
        }

        path.closeSubpath()
        return path
    }
}

struct ArcShape: Shape {
    let startAngle: Angle
    let endAngle: Angle
    let clockwise: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(center: CGPoint(x: rect.midX, y: clockwise ? rect.maxY : rect.minY),
                    radius: rect.width / 2,
                    startAngle: startAngle,
                    endAngle: endAngle,
                    clockwise: clockwise)
        return path
    }
}

// MARK: - Share Experience View
struct ShareExperienceView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(ThemeManager.self) private var theme
    
    @State private var sliderValue: Double = 1.0 // 0=Bad, 1=NotBad, 2=Good
    @State private var showNote = false
    @State private var noteText = ""
    @State private var submitted = false
    @State private var appeared = false
    
    private var currentMood: MoodLevel {
        MoodLevel(rawValue: Int(sliderValue.rounded())) ?? .notBad
    }
    
    var body: some View {
        ZStack {
            // Background
            currentMood.backgroundColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.4), value: currentMood)
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                Spacer()
                
                // Content
                VStack(spacing: 40) {
                    Text("How was your learning\nexperience?")
                        .font(AppFont.rounded(22, weight: .bold))
                        .foregroundColor(currentMood.primaryUIColor)
                        .multilineTextAlignment(.center)
                    
                    StylizedFace(mood: currentMood, size: 240)
                        .id(currentMood)
                        .transition(.scale.combined(with: .opacity))
                        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: currentMood)
                    
                    Text(currentMood.label)
                        .font(AppFont.rounded(48, weight: .heavy))
                        .foregroundColor(currentMood.primaryUIColor)
                        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentMood)
                }
                
                Spacer()
                
                // Controls
                VStack(spacing: 32) {
                    moodSlider
                    
                    bottomActions
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }
            
            // Note Popup Overlay
            if showNote {
                noteOverlay
            }
            
            // Success Overlay
            if submitted {
                successOverlay
            }
        }
        .onAppear { 
            appeared = true
            // Adjust slider to center or default
            sliderValue = 1.0 
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(currentMood.primaryUIColor)
            }
            
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }
    
    // MARK: - Slider
    private var moodSlider: some View {
        VStack(spacing: 12) {
            GeometryReader { geo in
                let trackWidth = geo.size.width
                let thumbX = (sliderValue / 3.0) * trackWidth
                
                ZStack(alignment: .leading) {
                    // Track
                    Rectangle()
                        .fill(currentMood.primaryUIColor.opacity(0.15))
                        .frame(height: 3)
                    
                    // Thumb
                    Circle()
                        .fill(currentMood.primaryUIColor)
                        .frame(width: 54, height: 54)
                        .overlay(
                            StylizedFace(mood: currentMood, size: 36)
                                .scaleEffect(0.6)
                        )
                        .offset(x: thumbX - 27)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { val in
                                    let raw = val.location.x / trackWidth * 3.0
                                    sliderValue = min(max(0, raw), 3.0)
                                }
                                .onEnded { _ in
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        sliderValue = Double(Int(sliderValue.rounded()))
                                    }
                                }
                        )
                }
            }
            .frame(height: 54)
            
            // Labels Row
            HStack {
                Text(MoodLevel.bad.sliderLabel)
                    .font(AppFont.rounded(13, weight: .medium))
                    .foregroundColor(currentMood == .bad ? currentMood.primaryUIColor : currentMood.primaryUIColor.opacity(0.4))
                
                Spacer()
                
                Text(MoodLevel.notBad.sliderLabel)
                    .font(AppFont.rounded(13, weight: .medium))
                    .foregroundColor(currentMood == .notBad ? currentMood.primaryUIColor : currentMood.primaryUIColor.opacity(0.4))
                
                Spacer()
                
                Text(MoodLevel.good.sliderLabel)
                    .font(AppFont.rounded(13, weight: .medium))
                    .foregroundColor(currentMood == .good ? currentMood.primaryUIColor : currentMood.primaryUIColor.opacity(0.4))
                    
                Spacer()
                
                Text(MoodLevel.excellent.sliderLabel)
                    .font(AppFont.rounded(13, weight: .medium))
                    .foregroundColor(currentMood == .excellent ? currentMood.primaryUIColor : currentMood.primaryUIColor.opacity(0.4))
            }
            .padding(.horizontal, 4)
        }
    }
    
    // MARK: - Bottom Actions
    private var bottomActions: some View {
        HStack(spacing: 16) {
            // Add Note
            Button {
                withAnimation { showNote = true }
            } label: {
                Text("Add note")
                    .font(AppFont.rounded(16, weight: .semibold))
                    .foregroundColor(currentMood.primaryUIColor)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        Capsule()
                            .fill(currentMood.primaryUIColor.opacity(0.08))
                    )
            }
            
            // Submit
            Button {
                submitFeedback()
            } label: {
                HStack(spacing: 8) {
                    Text("Submit")
                    Image(systemName: "arrow.right")
                }
                .font(AppFont.rounded(16, weight: .bold))
                .foregroundColor(currentMood.backgroundColor)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    Capsule()
                        .fill(currentMood.primaryUIColor)
                )
            }
        }
    }
    
    // MARK: - Note Overlay
    private var noteOverlay: some View {
        ZStack {
            // High-end background blur focus
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()
                .opacity(showNote ? 1 : 0)
                .onTapGesture { withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { showNote = false } }
            
            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Any suggestions?")
                            .font(AppFont.rounded(20, weight: .bold))
                            .foregroundColor(currentMood.primaryUIColor)
                    }
                    
                    Spacer()
                    
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { showNote = false }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(currentMood.primaryUIColor)
                            .padding(8)
                            .background(currentMood.primaryUIColor.opacity(0.1), in: Circle())
                    }
                }
                
                // Input Area - "Recessed Glass" look
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(currentMood.primaryUIColor.opacity(0.03))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(currentMood.primaryUIColor.opacity(0.1), lineWidth: 1)
                        )
                    
                    if noteText.isEmpty {
                        Text("Tap to type your thoughts...")
                            .font(AppFont.rounded(14))
                            .foregroundColor(currentMood.primaryUIColor.opacity(0.3))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .allowsHitTesting(false)
                    }
                    
                    TextEditor(text: $noteText)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .font(AppFont.rounded(14))
                        .foregroundColor(currentMood.primaryUIColor)
                }
                .frame(height: 120)
                
                // Action Button - Vibrant tactical feel
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { showNote = false }
                } label: {
                    Text("Done")
                        .font(AppFont.rounded(16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [currentMood.primaryUIColor, currentMood.primaryUIColor.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Capsule())
                        .glowEffect(color: currentMood.primaryUIColor, radius: 8)
                }
            }
            .padding(20)
            .background {
                // Premium Glass Card Base
                RoundedRectangle(cornerRadius: 32)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        // Edge highlight / Light leak for glass effect
                        RoundedRectangle(cornerRadius: 38)
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.5), .white.opacity(0.1), .clear, .white.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: .black.opacity(0.12), radius: 30, x: 0, y: 15)
            }
            .padding(24)
            .scaleEffect(showNote ? 1 : 0.85)
            .opacity(showNote ? 1 : 0)
            .offset(y: showNote ? 0 : 20)
        }
        .zIndex(100)
    }
    
    // MARK: - Success Overlay
    private var successOverlay: some View {
        ZStack {
            currentMood.backgroundColor.ignoresSafeArea()
            
            VStack(spacing: 24) {
                StylizedFace(mood: .good, size: 100)
                
                Text("Thank You!")
                    .font(AppFont.rounded(28, weight: .bold))
                    .foregroundColor(currentMood.primaryUIColor)
                
                Text("Your feedback is appreciated.")
                    .font(AppFont.rounded(16, weight: .medium))
                    .foregroundColor(currentMood.primaryUIColor.opacity(0.7))
            }
        }
        .transition(.opacity)
    }
    
    private func submitFeedback() {
        withAnimation(.easeInOut(duration: 0.5)) {
            submitted = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            dismiss()
        }
    }
}
