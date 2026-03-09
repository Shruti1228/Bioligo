import SwiftUI

struct DiseaseDetailView: View {
    let disease: DiseaseInfo
    @Environment(ThemeManager.self) private var theme
    @State private var isAnimating = false
    @State private var showExplanation = false
    @State private var showPrevention = false
    @State private var animationPhase: CGFloat = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Hero section
                VStack(spacing: 16) {
                    Text(disease.icon)
                        .font(.system(size: 72))
                        .scaleEffect(isAnimating ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isAnimating)
                    
                    Text(disease.name)
                        .font(AppFont.rounded(30, weight: .bold))
                        .foregroundColor(theme.primaryText)
                    
                    Text(disease.shortDescription)
                        .font(AppFont.rounded(16, weight: .medium))
                        .foregroundColor(theme.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 16)
                .bounceIn()
                
                // Animated diagram area
                animatedDiagram
                    .frame(height: 200)
                    .padding(.horizontal, 20)
                    .bounceIn(delay: 0.2)
                
                // Explanation
                VStack(alignment: .leading, spacing: 12) {
                    Button {
                        withAnimation(.spring(response: 0.4)) {
                            showExplanation.toggle()
                        }
                    } label: {
                        HStack {
                            Image(systemName: "book.fill")
                                .foregroundColor(disease.color)
                            Text("What happens?")
                                .font(AppFont.rounded(18, weight: .bold))
                                .foregroundColor(theme.primaryText)
                            Spacer()
                            Image(systemName: showExplanation ? "chevron.up" : "chevron.down")
                                .foregroundColor(theme.secondaryText)
                        }
                    }
                    
                    if showExplanation {
                        Text(disease.fullExplanation)
                            .font(AppFont.rounded(15, weight: .regular))
                            .foregroundColor(theme.secondaryText)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(theme.cardBackground)
                )
                .padding(.horizontal, 16)
                .slideUp(delay: 0.3)
                
                // Prevention
                VStack(alignment: .leading, spacing: 12) {
                    Button {
                        withAnimation(.spring(response: 0.4)) {
                            showPrevention.toggle()
                        }
                    } label: {
                        HStack {
                            Image(systemName: "shield.fill")
                                .foregroundColor(theme.accentGreen)
                            Text("How to stay safe!")
                                .font(AppFont.rounded(18, weight: .bold))
                                .foregroundColor(theme.primaryText)
                            Spacer()
                            Image(systemName: showPrevention ? "chevron.up" : "chevron.down")
                                .foregroundColor(theme.secondaryText)
                        }
                    }
                    
                    if showPrevention {
                        Text(disease.prevention)
                            .font(AppFont.rounded(15, weight: .regular))
                            .foregroundColor(theme.secondaryText)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(theme.cardBackground)
                )
                .padding(.horizontal, 16)
                .slideUp(delay: 0.4)
                
                Spacer().frame(height: 40)
            }
        }
        .background(theme.backgroundColor.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            isAnimating = true
            showExplanation = true
            withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
                animationPhase = 1.0
            }
        }
    }
    
    // MARK: - Animated Diagram
    @ViewBuilder
    private var animatedDiagram: some View {
        switch disease.name {
        case "Common Cold":
            coldAnimation
        case "Diabetes":
            diabetesAnimation
        case "Asthma":
            asthmaAnimation
        case "A Scraped Knee":
            scrapedKneeAnimation
        case "The Hiccups!":
            hiccupsAnimation
        default:
            genericAnimation
        }
    }
    
    private var coldAnimation: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(disease.color.opacity(0.1))
            
            HStack(spacing: 20) {
                // Virus particles
                ForEach(0..<3, id: \.self) { i in
                    VStack(spacing: 4) {
                        Text("🦠")
                            .font(.system(size: 30))
                            .offset(y: animationPhase * CGFloat(i % 2 == 0 ? -10 : 10))
                            .animation(.easeInOut(duration: 1.0 + Double(i) * 0.3).repeatForever(autoreverses: true), value: animationPhase)
                    }
                }
                
                Image(systemName: "arrow.right")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.secondaryText)
                
                // Nose sneezing
                VStack(spacing: 4) {
                    Text("🤧")
                        .font(.system(size: 44))
                        .scaleEffect(isAnimating ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: isAnimating)
                    Text("Achoo!")
                        .font(AppFont.rounded(14, weight: .bold))
                        .foregroundColor(disease.color)
                }
                
                Image(systemName: "arrow.right")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.secondaryText)
                
                // Shield
                VStack(spacing: 4) {
                    Text("🛡️")
                        .font(.system(size: 36))
                    Text("Fight!")
                        .font(AppFont.rounded(14, weight: .bold))
                        .foregroundColor(theme.accentGreen)
                }
            }
        }
    }
    
    private var diabetesAnimation: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(disease.color.opacity(0.1))
            
            HStack(spacing: 12) {
                // Sugar cubes
                VStack(spacing: 4) {
                    Text("🍬")
                        .font(.system(size: 28))
                    Text("🍬")
                        .font(.system(size: 28))
                        .offset(y: animationPhase * -5)
                        .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: animationPhase)
                    Text("Sugar")
                        .font(AppFont.rounded(12, weight: .bold))
                        .foregroundColor(disease.color)
                }
                
                Image(systemName: "arrow.right")
                    .foregroundColor(theme.secondaryText)
                
                // Cell with locked door
                VStack(spacing: 4) {
                    ZStack {
                        Circle()
                            .stroke(theme.accentPurple, lineWidth: 3)
                            .frame(width: 50, height: 50)
                        Text("🔒")
                            .font(.system(size: 22))
                    }
                    Text("Locked Cell")
                        .font(AppFont.rounded(11, weight: .bold))
                        .foregroundColor(theme.accentPurple)
                }
                
                Image(systemName: "arrow.right")
                    .foregroundColor(theme.secondaryText)
                
                // Sugar piling up
                VStack(spacing: 2) {
                    Text("🍬🍬🍬")
                        .font(.system(size: 20))
                        .scaleEffect(isAnimating ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isAnimating)
                    Text("Piling up!")
                        .font(AppFont.rounded(11, weight: .bold))
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    private var asthmaAnimation: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(disease.color.opacity(0.1))
            
            VStack(spacing: 12) {
                HStack(spacing: 20) {
                    // Normal airway
                    VStack(spacing: 4) {
                        ZStack {
                            Capsule()
                                .stroke(theme.accentBlue, lineWidth: 2)
                                .frame(width: 50, height: 20)
                            Text("😊")
                                .font(.system(size: 14))
                        }
                        Text("Normal")
                            .font(AppFont.rounded(12, weight: .bold))
                            .foregroundColor(theme.accentGreen)
                    }
                    
                    Image(systemName: "arrow.right")
                        .foregroundColor(theme.secondaryText)
                    
                    // Narrow airway
                    VStack(spacing: 4) {
                        ZStack {
                            Capsule()
                                .stroke(.red, lineWidth: 3)
                                .frame(width: 50, height: 8)
                                .scaleEffect(x: isAnimating ? 0.9 : 1.0)
                                .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isAnimating)
                            Text("😤")
                                .font(.system(size: 14))
                                .offset(y: -16)
                        }
                        Text("Narrow")
                            .font(AppFont.rounded(12, weight: .bold))
                            .foregroundColor(.red)
                    }
                    
                    Image(systemName: "arrow.right")
                        .foregroundColor(theme.secondaryText)
                    
                    // Inhaler help
                    VStack(spacing: 4) {
                        Text("💨")
                            .font(.system(size: 30))
                            .opacity(isAnimating ? 1.0 : 0.5)
                            .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isAnimating)
                        Text("Inhaler!")
                            .font(AppFont.rounded(12, weight: .bold))
                            .foregroundColor(theme.accentBlue)
                    }
                }
            }
        }
    }
    
    private var scrapedKneeAnimation: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(disease.color.opacity(0.1))
            
            HStack(spacing: 16) {
                VStack(spacing: 4) {
                    Text("🤕")
                        .font(.system(size: 36))
                    Text("Ouch!")
                        .font(AppFont.rounded(12, weight: .bold))
                        .foregroundColor(disease.color)
                }
                
                Image(systemName: "arrow.right")
                    .foregroundColor(theme.secondaryText)
                
                VStack(spacing: 4) {
                    Text("🩸")
                        .font(.system(size: 30))
                        .scaleEffect(isAnimating ? 1.1 : 0.9)
                        .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: isAnimating)
                    Text("Platelets!")
                        .font(AppFont.rounded(12, weight: .bold))
                        .foregroundColor(theme.accentOrange)
                }
                
                Image(systemName: "arrow.right")
                    .foregroundColor(theme.secondaryText)
                
                VStack(spacing: 4) {
                    Text("🩹")
                        .font(.system(size: 36))
                    Text("All better!")
                        .font(AppFont.rounded(12, weight: .bold))
                        .foregroundColor(theme.accentGreen)
                }
            }
        }
    }
    
    private var hiccupsAnimation: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(disease.color.opacity(0.1))
            
            VStack(spacing: 8) {
                Text("😮")
                    .font(.system(size: 50))
                    .offset(y: isAnimating ? -8 : 0)
                    .animation(.interpolatingSpring(stiffness: 200, damping: 5).repeatForever(autoreverses: true), value: isAnimating)
                
                HStack(spacing: 8) {
                    ForEach(0..<4, id: \.self) { i in
                        Text("Hic!")
                            .font(AppFont.rounded(16, weight: .bold))
                            .foregroundColor(disease.color)
                            .opacity(animationPhase > Double(i) * 0.25 ? 1.0 : 0.3)
                            .scaleEffect(animationPhase > Double(i) * 0.25 ? 1.1 : 0.8)
                            .animation(.easeInOut(duration: 0.5).delay(Double(i) * 0.3).repeatForever(autoreverses: true), value: animationPhase)
                    }
                }
                
                Text("💧 Water helps!")
                    .font(AppFont.rounded(13, weight: .medium))
                    .foregroundColor(theme.accentBlue)
            }
        }
    }
    
    private var genericAnimation: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(disease.color.opacity(0.1))
            
            Text(disease.icon)
                .font(.system(size: 60))
                .scaleEffect(isAnimating ? 1.1 : 1.0)
                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isAnimating)
        }
    }
}
