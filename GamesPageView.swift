import SwiftUI

struct GamesPageView: View {
    @Environment(ThemeManager.self) private var theme
    @Environment(AppSettings.self) private var settings
    
    @State private var selectedGame: GameInfo? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.backgroundColor.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Learn Through")
                                    .font(AppFont.rounded(14, weight: .medium))
                                    .foregroundColor(theme.secondaryText)
                                Text("Interactive Games")
                                    .font(AppFont.rounded(28, weight: .bold))
                                    .foregroundColor(theme.primaryText)
                            }
                            Spacer()
                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(colors: [theme.accentOrange, theme.accentPink], startPoint: .top, endPoint: .bottom)
                                )
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        
                        
                        // Game cards
                        ForEach(Array(allGames.enumerated()), id: \.element.id) { index, game in
                            GameCard(game: game) {
                                if game.isAvailable {
                                    selectedGame = game
                                }
                            }
                            .slideUp(delay: Double(index) * 0.1)
                        }
                        .padding(.horizontal, 16)
                        
                        Spacer().frame(height: 100)
                    }
                }
                
                // Buddy guide (draggable)
                if settings.showBuddyGuide {
                    BuddyGuideView(message: "play to learn")
                        .allowsHitTesting(true)
                }
            }
            .fullScreenCover(item: $selectedGame) { game in
                if game.type == .breakfast {
                    DiabetesGameView()
                } else if game.type == .quiz {
                    QuizGameView()
                }
            }
        }
    }
}

// MARK: - Game Card
struct GameCard: View {
    let game: GameInfo
    let onTap: () -> Void
    @Environment(ThemeManager.self) private var theme
    @State private var isPressed = false
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Icon
                Text(game.icon)
                    .font(.system(size: 36))
                    .frame(width: 60, height: 60)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(game.color.opacity(0.15))
                    )
                    .grayscale(game.isAvailable ? 0 : 1.0)
                    .opacity(game.isAvailable ? 1.0 : 0.6)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(game.name)
                            .font(AppFont.rounded(18, weight: .bold))
                            .foregroundColor(theme.primaryText)
                        
                        if !game.isAvailable {
                            Text("Soon")
                                .font(AppFont.rounded(10, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.gray.opacity(0.5)))
                        }
                    }
                    
                    Text(game.description)
                        .font(AppFont.rounded(13, weight: .regular))
                        .foregroundColor(theme.secondaryText)
                        .lineLimit(2)
                }
                
                Spacer()
                
                if game.isAvailable {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(game.color)
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 14))
                        .foregroundColor(theme.secondaryText.opacity(0.3))
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(theme.cardBackground)
                    .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(game.color.opacity(game.isAvailable ? 0.1 : 0.05), lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .opacity(game.isAvailable ? 1.0 : 0.8)
        }
        .buttonStyle(.plain)
        .disabled(!game.isAvailable)
    }
}

#Preview {
    GamesPageView()
        .environment(ThemeManager())
}
