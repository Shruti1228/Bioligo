import SwiftUI

struct OrganDetailView: View {
    let organ: OrganInfo
    @Environment(ThemeManager.self) private var theme
    @State private var appeared = false
    @State private var iconScale: CGFloat = 0.5
    @State private var showButtons = false
    
    var onFoodTap: () -> Void
    var onExerciseTap: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            // Organ icon with pop animation
            Image(systemName: organ.icon)
                .font(.system(size: 64, weight: .bold))
                .foregroundColor(organ.color)
                .scaleEffect(iconScale)
                .shadow(color: organ.color.opacity(0.5), radius: 16)
                .onAppear {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.4)) {
                        iconScale = 1.0
                    }
                }
            
            Text(organ.name)
                .font(AppFont.rounded(28, weight: .bold))
                .foregroundColor(theme.primaryText)
            
            Text(organ.description)
                .font(AppFont.rounded(16, weight: .regular))
                .foregroundColor(theme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            if showButtons {
                HStack(spacing: 20) {
                    actionButton(
                        emoji: "🍎",
                        title: "Yummy Food",
                        color: Color(red: 0.3, green: 0.8, blue: 0.4),
                        action: onFoodTap
                    )
                    .transition(.scale.combined(with: .opacity))
                    
                    actionButton(
                        emoji: "🏃",
                        title: "Fun Exercise",
                        color: Color(red: 1.0, green: 0.55, blue: 0.2),
                        action: onExerciseTap
                    )
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .padding(24)
        .frostedGlass(cornerRadius: 28)
        .bounceIn(delay: 0.1)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.4)) {
                showButtons = true
            }
        }
    }
    
    private func actionButton(emoji: String, title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(emoji)
                    .font(.system(size: 32))
                Text(title)
                    .font(AppFont.rounded(13, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 110, height: 90)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(color.gradient)
                    .shadow(color: color.opacity(0.4), radius: 8, y: 4)
            )
        }
    }
}
