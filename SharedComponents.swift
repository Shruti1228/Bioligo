import SwiftUI

// MARK: - Frosted Card
struct FrostedCard<Content: View>: View {
    var cornerRadius: CGFloat = 20
    @ViewBuilder var content: () -> Content
    
    var body: some View {
        content()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

// MARK: - Pulse Button
struct PulseButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    @State private var isPulsing = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                Text(title)
                    .font(AppFont.rounded(18, weight: .bold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(
                Capsule()
                    .fill(color.gradient)
                    .shadow(color: color.opacity(0.5), radius: isPulsing ? 16 : 8, x: 0, y: 4)
            )
            .scaleEffect(isPulsing ? 1.04 : 1.0)
            .animation(
                .easeInOut(duration: 1.3).repeatForever(autoreverses: true),
                value: isPulsing
            )
        }
        .onAppear { isPulsing = true }
    }
}

// MARK: - Speech Bubble
struct SpeechBubble: View {
    let text: String
    @Environment(ThemeManager.self) private var theme
    
    var body: some View {
        VStack(spacing: 0) {
            Text(text)
                .font(AppFont.rounded(20, weight: .medium))
                .foregroundColor(theme.primaryText)
                .multilineTextAlignment(.center)
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(theme.cardBackground)
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
            
            // Triangle pointer
            Triangle()
                .fill(theme.cardBackground)
                .frame(width: 24, height: 14)
                .offset(y: -1)
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.closeSubpath()
        }
    }
}

// MARK: - Buddy Guide Character (Image-Based)
struct BuddyCharacter: View {
    var size: CGFloat = 80
    var isWaving: Bool = false
    var buddyType: BuddyType = .bunny
    @State private var bodyBounce: CGFloat = 0
    @State private var waveRotation: Double = 0
    
    var body: some View {
        ZStack {
            // Background glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [buddyType.color.opacity(0.3), .clear],
                        center: .center,
                        startRadius: size * 0.2,
                        endRadius: size * 0.55
                    )
                )
                .frame(width: size * 1.3, height: size * 1.3)
            
            // Buddy image
            Image(buddyType.imageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: size * 0.85, height: size * 0.85)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(buddyType.color.opacity(0.4), lineWidth: 2)
                )
                .shadow(color: buddyType.color.opacity(0.3), radius: 6, y: 2)
                .rotationEffect(.degrees(isWaving ? waveRotation : 0))
        }
        .frame(width: size, height: size)
        .offset(y: bodyBounce)
        .onAppear {
            if isWaving {
                withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                    waveRotation = -8
                }
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                bodyBounce = -4
            }
        }
    }
}

struct Arc: Shape {
    var startAngle: Angle
    var endAngle: Angle
    
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addArc(
                center: CGPoint(x: rect.midX, y: rect.midY),
                radius: rect.width / 2,
                startAngle: startAngle,
                endAngle: endAngle,
                clockwise: false
            )
        }
    }
}

// MARK: - Floating Buddy Guide (Draggable)
struct BuddyGuideView: View {
    let message: AttributedString
    var autoPopup: Bool = false
    @Environment(AppSettings.self) private var settings
    @Environment(ThemeManager.self) private var theme
    
    @State private var offset: CGSize = .zero
    @State private var dragStartOffset: CGSize = .zero
    @State private var showPopup = false
    @State private var floatY: CGFloat = 0
    @State private var isDragging = false
    @State private var dragDistance: CGFloat = 0
    
    private let buddySize: CGFloat = 56
    
    var body: some View {
        GeometryReader { geo in
            // Buddy button (draggable)
            BuddyCharacter(size: buddySize, buddyType: settings.selectedBuddy)
                .shadow(
                    color: settings.selectedBuddy.color.opacity(showPopup ? 0.7 : 0.25),
                    radius: showPopup ? 16 : 6
                )
                .scaleEffect(isDragging ? 1.15 : 1.0)
                .offset(y: isDragging ? 0 : floatY)
                .animation(.spring(response: 0.3), value: isDragging)
                .position(
                    x: min(max(buddySize / 2, geo.size.width - 80 + offset.width), geo.size.width - buddySize / 2),
                    y: min(max(buddySize / 2, geo.size.height - 140 + offset.height), geo.size.height - buddySize / 2)
                )
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { val in
                            let dist = sqrt(val.translation.width * val.translation.width + val.translation.height * val.translation.height)
                            dragDistance = dist
                            if dist > 8 {
                                isDragging = true
                                offset = CGSize(
                                    width: dragStartOffset.width + val.translation.width,
                                    height: dragStartOffset.height + val.translation.height
                                )
                            }
                        }
                        .onEnded { _ in
                            dragStartOffset = offset
                            if dragDistance <= 8 {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
                                    showPopup = true
                                }
                            }
                            isDragging = false
                            dragDistance = 0
                        }
                )
            
            // Full-screen creative popup overlay
            if showPopup {
                BuddyPopupCard(
                    message: message,
                    buddy: settings.selectedBuddy,
                    onDismiss: {
                        withAnimation(.spring(response: 0.35)) { showPopup = false }
                    }
                )
                .transition(.opacity)
                .zIndex(999)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                floatY = -5
            }
            if autoPopup {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    if !showPopup {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
                            showPopup = true
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Buddy Popup Card
private struct BuddyPopupCard: View {
    let message: AttributedString
    let buddy: BuddyType
    let onDismiss: () -> Void
    
    @State private var cardOffset: CGFloat = 80
    @State private var cardOpacity: Double = 0
    @State private var sparkle = false
    
    var body: some View {
        ZStack {
            // Blurred backdrop
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            // Sparkles in background
            ForEach(0..<8, id: \.self) { i in
                Image(systemName: "sparkle")
                    .font(.system(size: CGFloat([10, 14, 9, 12, 16, 8, 13, 11][i])))
                    .foregroundColor(buddy.color.opacity(sparkle ? 0.7 : 0.2))
                    .scaleEffect(sparkle ? 1.2 : 0.8)
                    .offset(
                        x: CGFloat([-90, 100, -70, 80, -110, 95, -60, 75][i]),
                        y: CGFloat([-120, -80, 60, 100, 20, -140, -40, 80][i])
                    )
                    .animation(
                        .easeInOut(duration: 1.2 + Double(i) * 0.15).repeatForever(autoreverses: true),
                        value: sparkle
                    )
            }
            
            // Card
            VStack(spacing: 0) {
                // Header with dismiss button
                HStack {
                    Spacer()
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Buddy image (large, centered)
                ZStack {
                    // Glow ring
                    Circle()
                        .fill(buddy.color.opacity(0.2))
                        .frame(width: 80, height: 80)
                        .blur(radius: 10)
                    
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [buddy.color, buddy.color.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                        .frame(width: 70, height: 70)
                    
                    Image(buddy.imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                }
                .padding(.top, 4)
                
                // Message speech bubble
                VStack(spacing: 0) {
                    // Tail pointing up
                    Triangle()
                        .fill(buddy.color.opacity(0.15))
                        .frame(width: 20, height: 12)
                        .rotationEffect(.degrees(180))
                        .padding(.leading, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(message)
                        .font(AppFont.rounded(14, weight: .medium))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(buddy.color.opacity(0.1))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(buddy.color.opacity(0.2), lineWidth: 1)
                                )
                        )
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                // CTA
                Button(action: onDismiss) {
                    Text("GOT IT !")
                        .font(AppFont.rounded(13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(buddy.color.gradient)
                                .shadow(color: buddy.color.opacity(0.4), radius: 6, y: 3)
                        )
                }
                .padding(.top, 16)
                .padding(.bottom, 20)
            }
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 32)
                            .stroke(buddy.color.opacity(0.2), lineWidth: 1)
                    )
                    .shadow(color: buddy.color.opacity(0.2), radius: 20, y: 8)
            )
            .padding(.horizontal, 56)
            .offset(y: cardOffset)
            .opacity(cardOpacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                cardOffset = 0
                cardOpacity = 1
            }
            withAnimation(.easeInOut(duration: 0.8).delay(0.2)) {
                sparkle = true
            }
        }
    }
}

// MARK: - Glowing Dot
struct GlowingDot: View {
    var color: Color = .blue
    var size: CGFloat = 8
    @State private var glowing = false
    var delay: Double = 0
    
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .shadow(color: color.opacity(glowing ? 0.8 : 0.3), radius: glowing ? 8 : 3)
            .scaleEffect(glowing ? 1.3 : 0.9)
            .animation(
                .easeInOut(duration: 1.0 + Double.random(in: 0...0.5))
                .repeatForever(autoreverses: true)
                .delay(delay),
                value: glowing
            )
            .onAppear { glowing = true }
    }
}

// MARK: - Layer Info Card
struct LayerInfoCard: View {
    let layerName: String
    let description: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 32, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 56, height: 56)
                .background(color.opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
            
            VStack(alignment: .leading, spacing: 6) {
                Text(layerName)
                    .font(AppFont.rounded(20, weight: .bold))
                Text(description)
                    .font(AppFont.rounded(15, weight: .regular))
                    .opacity(0.7)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .frostedGlass(cornerRadius: 18)
    }
}

// MARK: - Animated Background Circles
struct FloatingCircles: View {
    let count: Int
    let colors: [Color]
    
    var body: some View {
        GeometryReader { geo in
            ForEach(0..<count, id: \.self) { i in
                FloatingCircle(
                    color: colors[i % colors.count],
                    size: CGFloat.random(in: 40...120),
                    position: CGPoint(
                        x: CGFloat.random(in: 0...geo.size.width),
                        y: CGFloat.random(in: 0...geo.size.height)
                    )
                )
            }
        }
    }
}

struct FloatingCircle: View {
    let color: Color
    let size: CGFloat
    let position: CGPoint
    @State private var offset: CGFloat = 0
    
    var body: some View {
        Circle()
            .fill(color.opacity(0.1))
            .frame(width: size, height: size)
            .blur(radius: 10)
            .position(position)
            .offset(y: offset)
            .onAppear {
                withAnimation(.easeInOut(duration: Double.random(in: 3...6)).repeatForever(autoreverses: true)) {
                    offset = CGFloat.random(in: -20...20)
                }
            }
    }
}
