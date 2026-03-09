import SwiftUI

struct DiseasesPageView: View {
    @Environment(ThemeManager.self) private var theme
    @Environment(AppSettings.self) private var settings
    @State private var selectedDisease: DiseaseInfo? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                theme.backgroundColor.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Learn About")
                                    .font(AppFont.rounded(14, weight: .medium))
                                    .foregroundColor(theme.secondaryText)
                                Text(L10n(language: settings.language).diseasesTab)
                                    .font(AppFont.rounded(28, weight: .bold))
                                    .foregroundColor(theme.primaryText)
                            }
                            Spacer()
                            Image(systemName: "shield.lefthalf.filled.badge.checkmark")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(colors: [theme.accentBlue, theme.accentTeal], startPoint: .top, endPoint: .bottom)
                                )
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        
                        // Buddy intro card
                        HStack(spacing: 12) {
                            Image(settings.selectedBuddy.imageName)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 44, height: 44)
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .stroke(settings.selectedBuddy.color.opacity(0.3), lineWidth: 2)
                                )
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(settings.selectedBuddy.displayName) says:")
                                    .font(AppFont.rounded(13, weight: .bold))
                                    .foregroundColor(settings.selectedBuddy.color)
                                Text("Learning about these helps you stay healthy and strong!")
                                    .font(AppFont.rounded(13, weight: .medium))
                                    .foregroundColor(theme.secondaryText)
                            }
                        }
                        .padding(16)
                        .frostedGlass(cornerRadius: 16)
                        .padding(.horizontal, 16)
                        
                        // Disease cards
                        ForEach(Array(diseases.enumerated()), id: \.element.id) { index, disease in
                            DiseaseCard(disease: disease) {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                    if selectedDisease?.name == disease.name {
                                        selectedDisease = nil
                                    } else {
                                        selectedDisease = disease
                                    }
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
                    BuddyGuideView(message: "you are learning about diseases")
                        .allowsHitTesting(true)
                }
            }
            .navigationDestination(item: $selectedDisease) { disease in
                DiseaseDetailView(disease: disease)
            }
        }
    }
}

// MARK: - Disease Card
struct DiseaseCard: View {
    let disease: DiseaseInfo
    let onTap: () -> Void
    @Environment(ThemeManager.self) private var theme
    @State private var isPressed = false
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Icon
                Text(disease.icon)
                    .font(.system(size: 36))
                    .frame(width: 60, height: 60)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(disease.color.opacity(0.15))
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(disease.name)
                        .font(AppFont.rounded(18, weight: .bold))
                        .foregroundColor(theme.primaryText)
                    
                    Text(disease.shortDescription)
                        .font(AppFont.rounded(13, weight: .regular))
                        .foregroundColor(theme.secondaryText)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.secondaryText.opacity(0.5))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(theme.cardBackground)
                    .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(disease.color.opacity(0.1), lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isPressed)
    }
}
