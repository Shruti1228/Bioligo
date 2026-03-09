import SwiftUI

struct DiabetesGameView: View {
    @Environment(ThemeManager.self) private var theme
    @State private var viewModel = DiabetesGameViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            theme.backgroundColor.ignoresSafeArea()
            
            // Background Elements
            FloatingCircles(count: 6, colors: [theme.accentOrange.opacity(0.1), theme.accentBlue.opacity(0.1)])
            
            VStack(spacing: 0) {
                // Header
                gameHeader
                
                if case .feedback(let isCorrect, let option) = viewModel.gameState {
                    feedbackView(isCorrect: isCorrect, option: option)
                        .transition(.scale.combined(with: .opacity))
                } else {
                    mainGameView
                        .transition(.asymmetric(insertion: .move(edge: .leading), removal: .move(edge: .trailing)))
                }
            }
            .padding()
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: viewModel.gameState == .playing)
    }
    
    // MARK: - Header
    private var gameHeader: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left.circle.fill")
                    .font(.title)
                    .foregroundColor(theme.primaryText.opacity(0.6))
            }
            
            Spacer()
            
            Text("Breakfast Quest")
                .font(AppFont.rounded(20, weight: .bold))
                .foregroundColor(theme.primaryText)
            
            Spacer()
            
            // Dummy spacer to balance back button
            Color.clear.frame(width: 32, height: 32)
        }
        .padding(.top, 10)
        .padding(.bottom, 20)
    }
    
    // MARK: - Main Game View
    private var mainGameView: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Grandpa + Info Card Row
                    HStack(spacing: 20) {
                        grandpaImage(state: .calm)
                            .frame(width: 140, height: 180)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Grandpa Joe")
                                .font(AppFont.rounded(22, weight: .bold))
                                .foregroundColor(theme.primaryText)
                            
                            VStack(spacing: 8) {
                                InfoRow(icon: "👴", label: "Age:", value: "60")
                                InfoRow(icon: "🩸", label: "Sugar:", value: "120 mg/dL")
                            }
                            .padding(12)
                            .background(.white.opacity(0.5))
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(theme.accentBlue.opacity(0.2), lineWidth: 1))
                        }
                    }
                    .padding(.horizontal)
                    
                    VStack(spacing: 16) {
                        Text("Pick a healthy breakfast!")
                            .font(AppFont.rounded(20, weight: .bold))
                            .foregroundColor(theme.primaryText)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(viewModel.options) { option in
                                foodButton(option)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 100)
            }
            
            // Submit Button
            submitButton
        }
    }
    
    private func foodButton(_ option: BreakfastOption) -> some View {
        let isSelected = viewModel.selectedOption?.id == option.id
        
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                viewModel.selectOption(option)
            }
        } label: {
            VStack(spacing: 8) {
                Text(option.icon)
                    .font(.system(size: 32))
                Text(option.name)
                    .font(AppFont.rounded(13, weight: .bold))
                    .foregroundColor(isSelected ? .white : theme.primaryText)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isSelected ? theme.accentOrange : Color.white.opacity(0.8))
                    .shadow(color: .black.opacity(isSelected ? 0.2 : 0.05), radius: 5, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.clear : theme.accentOrange.opacity(0.2), lineWidth: 1)
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var submitButton: some View {
        Button {
            withAnimation { viewModel.submit() }
        } label: {
            HStack {
                Text("Submit Selection")
                Image(systemName: "checkmark.circle.fill")
            }
            .font(AppFont.rounded(18, weight: .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                Capsule()
                    .fill(viewModel.selectedOption == nil ? Color.gray.gradient : theme.accentOrange.gradient)
                    .shadow(color: theme.accentOrange.opacity(viewModel.selectedOption == nil ? 0 : 0.3), radius: 10, y: 5)
            )
        }
        .disabled(viewModel.selectedOption == nil)
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }
    
    // MARK: - Feedback View
    private func feedbackView(isCorrect: Bool, option: BreakfastOption) -> some View {
        VStack(spacing: 30) {
            Text(isCorrect ? "✅ Great Choice!" : "❌ Not Quite...")
                .font(AppFont.rounded(36, weight: .black))
                .foregroundColor(isCorrect ? .green : .red)
            
            grandpaImage(state: isCorrect ? .happy : .worried)
                .frame(height: 250)
            
            Text(option.explanation)
                .font(AppFont.rounded(18, weight: .medium))
                .foregroundColor(theme.primaryText)
                .multilineTextAlignment(.center)
                .padding(24)
                .background(.ultraThinMaterial)
                .cornerRadius(24)
                .overlay(RoundedRectangle(cornerRadius: 24).stroke(isCorrect ? Color.green.opacity(0.3) : Color.red.opacity(0.3), lineWidth: 2))
            
            VStack(spacing: 16) {
                PulseButton(title: isCorrect ? "Keep Playing" : "Try Again", 
                            icon: isCorrect ? "play.fill" : "arrow.clockwise", 
                            color: isCorrect ? theme.accentGreen : theme.accentOrange) {
                    withAnimation { viewModel.resetGame() }
                }
                
                Button("Exit Game") {
                    dismiss()
                }
                .font(AppFont.rounded(16, weight: .bold))
                .foregroundColor(theme.secondaryText)
            }
        }
        .padding()
    }
    
    // MARK: - Helpers
    enum GrandpaState {
        case calm, happy, worried
    }
    
    private func grandpaImage(state: GrandpaState) -> some View {
        let calmPath = "/Users/student/.gemini/antigravity/brain/676272ba-52f1-43c3-87d1-ea82b7a3a3bd/chibi_grandpa_calm_1772286907027.png"
        let worriedPath = "/Users/student/.gemini/antigravity/brain/676272ba-52f1-43c3-87d1-ea82b7a3a3bd/chibi_grandpa_worried_1772286940031.png"
        
        let path = (state == .worried) ? worriedPath : calmPath
        
        return Group {
            if let uiImage = UIImage(contentsOfFile: path) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .scaleEffect(state == .happy ? 1.1 : 1.0)
                    .animation(state == .happy ? .spring(response: 0.3, dampingFraction: 0.4).repeatCount(3) : .default, value: state)
            } else {
                Text(state == .worried ? "😟" : "👴")
                    .font(.system(size: 100))
            }
        }
    }
}

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(icon)
            Text(label)
                .fontWeight(.medium)
            Spacer()
            Text(value)
                .fontWeight(.bold)
        }
        .font(AppFont.rounded(18, weight: .regular))
    }
}
