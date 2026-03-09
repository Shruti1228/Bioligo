import SwiftUI

struct AboutView: View {
    @Environment(ThemeManager.self) private var theme
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Background image
            Image("aboutbg")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .ignoresSafeArea()
            
            // Overlay to ensure readability
            theme.backgroundColor
                .opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(theme.primaryText)
                            .padding(12)
                            .background(theme.surfaceColor, in: Circle())
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 16)
                
                ScrollView {
                    VStack(spacing: 28) {
                        // App Logo
                        VStack(spacing: 16) {
                            Image("logo")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 120, height: 120)
                                .clipShape(Circle())
                                .shadow(color: theme.accentBlue.opacity(0.3), radius: 15, y: 8)
                            
                            Text("Bioligo")
                                .font(AppFont.rounded(32, weight: .black))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [theme.accentBlue, theme.accentPurple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            Text("Explore • Learn • Discover")
                                .font(AppFont.rounded(16, weight: .semibold))
                                .foregroundColor(theme.accentOrange)
                        }
                        .padding(.top, 12)
                        
                        // Sections
                        VStack(spacing: 20) {
                            aboutCard(
                                title: "About This App",
                                icon: "info.circle.fill",
                                color: theme.accentBlue,
                                content: "Bioligo is a highly interactive educational experience designed to make biology fun and accessible. Dive deep into the wonders of the human body and transform the way you interact with science through beautiful interfaces and guided learning!"
                            )
                            
                            aboutCard(
                                title: "Who is this for?",
                                icon: "person.2.fill",
                                color: theme.accentTeal,
                                content: "This app is specially crafted for school-going students! Whether you want to boost your biology knowledge, understand complex concepts interactively, or just have fun learning about how the human body works, Bioligo is built entirely for you."
                            )
                            
                            aboutCard(
                                title: "App Features",
                                icon: "star.fill",
                                color: theme.accentOrange,
                                content: "• High-Quality Interactive Body Exploration\n• Detailed Disease & Health Information\n• Fun and Engaging Mini-Games\n• Customizable AI Buddy Guides to help you navigate\n• Custom Light and Dark Modes"
                            )
                            
                            aboutCard(
                                title: "What's Next?",
                                icon: "sparkles",
                                color: theme.accentPink,
                                content: "We're just getting started! Keep an eye out—many more exciting features, new organs to explore, real-time quizzes, deeper AI integration, and brand new learning modes are about to come!"
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
        }
    }
    
    // MARK: - Reusable Card Style
    private func aboutCard(title: String, icon: String, color: Color, content: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.gradient)
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Text(title)
                    .font(AppFont.rounded(18, weight: .bold))
                    .foregroundColor(theme.primaryText)
            }
            
            Text(content)
                .font(AppFont.rounded(15, weight: .medium))
                .foregroundColor(theme.secondaryText)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.04), radius: 15, y: 8)
    }
}
