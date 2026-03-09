import SwiftUI

struct QuizGameView: View {
    @Environment(ThemeManager.self) private var theme
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = QuizGameViewModel()
    @State private var heartBounce = false
    @State private var scorePopAmount: CGFloat = 0
    
    var body: some View {
        ZStack {
            theme.backgroundColor.ignoresSafeArea()
            FloatingCircles(count: 6, colors: [theme.accentBlue.opacity(0.08), theme.accentPurple.opacity(0.08)])
            
            VStack(spacing: 0) {
                quizHeader
                
                if viewModel.isGameOver {
                    gameOverView
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                } else {
                    questionView
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                }
            }
            
            // Badge popup
            if viewModel.showBadgePopup, let badge = viewModel.newlyUnlockedBadge {
                badgePopup(badge)
                    .transition(.scale(scale: 0.7).combined(with: .opacity))
                    .zIndex(999)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: viewModel.isGameOver)
    }
    
    // MARK: - Header
    private var quizHeader: some View {
        VStack(spacing: 12) {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left.circle.fill")
                        .font(.title)
                        .foregroundColor(theme.primaryText.opacity(0.6))
                }
                
                Spacer()
                
                Text("Classic Play")
                    .font(AppFont.rounded(20, weight: .bold))
                    .foregroundColor(theme.primaryText)
                
                Spacer()
                
                Color.clear.frame(width: 32, height: 32)
            }
            
            HStack(spacing: 24) {
                // Lives
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: i < viewModel.lives ? "heart.fill" : "heart")
                            .foregroundColor(i < viewModel.lives ? .red : .gray.opacity(0.3))
                            .font(.system(size: 18))
                            .scaleEffect(heartBounce && i == viewModel.lives ? 1.3 : 1.0)
                    }
                }
                
                // Score
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(theme.accentYellow)
                        .font(.system(size: 14))
                    Text("\(viewModel.score)")
                        .font(AppFont.rounded(18, weight: .bold))
                        .foregroundColor(theme.primaryText)
                        .scaleEffect(1.0 + scorePopAmount)
                }
                
                // Streak
                if viewModel.streak > 0 {
                    HStack(spacing: 2) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 14))
                        Text("\(viewModel.streak)")
                            .font(AppFont.rounded(16, weight: .bold))
                            .foregroundColor(.orange)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
                
                Spacer()
                
                // Question counter
                Text("Q\(viewModel.questionsAnswered + 1)")
                    .font(AppFont.rounded(14, weight: .semibold))
                    .foregroundColor(theme.secondaryText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(theme.cardBackground))
            }
            .animation(.spring(response: 0.3), value: viewModel.streak)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }
    
    // MARK: - Question View
    private var questionView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                if let question = viewModel.currentQuestion {
                    // Difficulty + Category badge
                    HStack(spacing: 8) {
                        Text(question.difficulty.rawValue)
                            .font(AppFont.rounded(11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(question.difficulty.color))
                        
                        Text(question.category.rawValue)
                            .font(AppFont.rounded(11, weight: .bold))
                            .foregroundColor(theme.secondaryText)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(theme.cardBackground))
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    
                    // Question card
                    Text(question.question)
                        .font(AppFont.rounded(22, weight: .bold))
                        .foregroundColor(theme.primaryText)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(theme.cardBackground)
                                .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(theme.accentBlue.opacity(0.1), lineWidth: 1)
                        )
                        .padding(.horizontal, 16)
                    
                    // Options
                    VStack(spacing: 12) {
                        ForEach(0..<question.options.count, id: \.self) { index in
                            optionButton(index: index, question: question)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Feedback text
                    if viewModel.showFeedbackText {
                        feedbackCard
                            .transition(.scale(scale: 0.9).combined(with: .opacity))
                            .padding(.horizontal, 16)
                    }
                    
                    // Continue / Next button
                    if viewModel.isAnswerRevealed {
                        Button {
                            viewModel.advance()
                        } label: {
                            HStack(spacing: 8) {
                                Text(viewModel.lives <= 0 ? "See Results" : "Next Question")
                                    .font(AppFont.rounded(16, weight: .bold))
                                Image(systemName: viewModel.lives <= 0 ? "chart.bar.fill" : "arrow.right")
                                    .font(.system(size: 14, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(theme.accentBlue.gradient)
                                    .shadow(color: theme.accentBlue.opacity(0.3), radius: 8, y: 4)
                            )
                        }
                        .padding(.horizontal, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                
                Spacer().frame(height: 100)
            }
            .padding(.top, 8)
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.showFeedbackText)
        .animation(.spring(response: 0.4), value: viewModel.isAnswerRevealed)
    }
    
    // MARK: - Option Button
    private func optionButton(index: Int, question: QuizQuestion) -> some View {
        let isSelected = viewModel.selectedIndex == index
        let isRevealed = viewModel.isAnswerRevealed
        let isCorrectOption = index == question.correctIndex
        
        var bgColor: Color {
            if !isRevealed {
                return isSelected ? theme.accentBlue.opacity(0.15) : theme.cardBackground
            }
            if isCorrectOption { return Color.green.opacity(0.2) }
            if isSelected && !viewModel.isCorrect { return Color.red.opacity(0.2) }
            return theme.cardBackground.opacity(0.6)
        }
        
        var borderColor: Color {
            if !isRevealed {
                return isSelected ? theme.accentBlue.opacity(0.4) : Color.clear
            }
            if isCorrectOption { return Color.green.opacity(0.6) }
            if isSelected && !viewModel.isCorrect { return Color.red.opacity(0.6) }
            return Color.clear
        }
        
        var iconName: String {
            if !isRevealed { return isSelected ? "checkmark.circle.fill" : "circle" }
            if isCorrectOption { return "checkmark.circle.fill" }
            if isSelected && !viewModel.isCorrect { return "xmark.circle.fill" }
            return "circle"
        }
        
        var iconColor: Color {
            if !isRevealed { return isSelected ? theme.accentBlue : theme.secondaryText.opacity(0.3) }
            if isCorrectOption { return .green }
            if isSelected && !viewModel.isCorrect { return .red }
            return theme.secondaryText.opacity(0.2)
        }
        
        return Button {
            if !isRevealed {
                viewModel.selectAnswer(index)
                if !viewModel.isCorrect {
                    withAnimation(.easeInOut(duration: 0.15).repeatCount(3)) {
                        heartBounce = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        heartBounce = false
                    }
                } else {
                    withAnimation(.spring(response: 0.2)) {
                        scorePopAmount = 0.15
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        withAnimation { scorePopAmount = 0 }
                    }
                }
            }
        } label: {
            HStack(spacing: 14) {
                // Letter indicator
                Text(["A", "B", "C", "D"][index])
                    .font(AppFont.rounded(14, weight: .bold))
                    .foregroundColor(isRevealed && isCorrectOption ? .green : theme.secondaryText)
                    .frame(width: 28, height: 28)
                    .background(
                        Circle().fill(isRevealed && isCorrectOption ? Color.green.opacity(0.15) : theme.backgroundColor.opacity(0.6))
                    )
                
                Text(question.options[index])
                    .font(AppFont.rounded(16, weight: .medium))
                    .foregroundColor(theme.primaryText)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Image(systemName: iconName)
                    .foregroundColor(iconColor)
                    .font(.system(size: 20))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(bgColor)
                    .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .disabled(isRevealed)
        .sensoryFeedback(isRevealed && isCorrectOption ? .success : .error, trigger: isRevealed && isSelected)
    }
    
    // MARK: - Feedback Card
    private var feedbackCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(viewModel.isCorrect ? "✅" : "💡")
                .font(.system(size: 24))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.isCorrect ? "Correct!" : "Not quite...")
                    .font(AppFont.rounded(15, weight: .bold))
                    .foregroundColor(viewModel.isCorrect ? .green : .orange)
                
                Text(viewModel.feedbackText)
                    .font(AppFont.rounded(14, weight: .medium))
                    .foregroundColor(theme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                
                if viewModel.streakBonus > 0 && viewModel.isCorrect {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 12))
                        Text("Streak bonus: +\(viewModel.streakBonus) pts!")
                            .font(AppFont.rounded(12, weight: .bold))
                            .foregroundColor(.orange)
                    }
                    .padding(.top, 4)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(viewModel.isCorrect ? Color.green.opacity(0.08) : Color.orange.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(viewModel.isCorrect ? Color.green.opacity(0.2) : Color.orange.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Game Over
    private var gameOverView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                Spacer().frame(height: 20)
                
                Text("Game Over")
                    .font(AppFont.rounded(36, weight: .black))
                    .foregroundColor(theme.primaryText)
                
                // Score circle
                ZStack {
                    Circle()
                        .stroke(theme.accentBlue.opacity(0.15), lineWidth: 12)
                        .frame(width: 140, height: 140)
                    
                    Circle()
                        .trim(from: 0, to: min(CGFloat(viewModel.score) / 200.0, 1.0))
                        .stroke(theme.accentBlue.gradient, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(-90))
                    
                    VStack(spacing: 2) {
                        Text("\(viewModel.score)")
                            .font(AppFont.rounded(36, weight: .black))
                            .foregroundColor(theme.primaryText)
                        Text("points")
                            .font(AppFont.rounded(13, weight: .medium))
                            .foregroundColor(theme.secondaryText)
                    }
                }
                
                // Stats grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    statCard(icon: "checkmark.circle.fill", color: .green, label: "Correct", value: "\(viewModel.correctAnswers)")
                    statCard(icon: "questionmark.circle.fill", color: theme.accentBlue, label: "Questions", value: "\(viewModel.questionsAnswered)")
                    statCard(icon: "flame.fill", color: .orange, label: "Best Streak", value: "\(viewModel.bestStreak)")
                    statCard(icon: "percent", color: theme.accentPurple, label: "Accuracy", value: viewModel.questionsAnswered > 0 ? "\(viewModel.correctAnswers * 100 / viewModel.questionsAnswered)%" : "0%")
                }
                .padding(.horizontal, 16)
                
                // Badges earned
                let unlockedBadges = viewModel.badges.filter { $0.isUnlocked }
                if !unlockedBadges.isEmpty {
                    VStack(spacing: 12) {
                        Text("Badges Earned")
                            .font(AppFont.rounded(16, weight: .bold))
                            .foregroundColor(theme.primaryText)
                        
                        HStack(spacing: 16) {
                            ForEach(unlockedBadges) { badge in
                                VStack(spacing: 4) {
                                    Text(badge.icon)
                                        .font(.system(size: 32))
                                    Text(badge.name)
                                        .font(AppFont.rounded(10, weight: .bold))
                                        .foregroundColor(theme.secondaryText)
                                        .multilineTextAlignment(.center)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(theme.cardBackground)
                    )
                    .padding(.horizontal, 16)
                }
                
                // Action buttons
                VStack(spacing: 14) {
                    PulseButton(title: "Play Again", icon: "arrow.clockwise", color: theme.accentBlue) {
                        withAnimation {
                            viewModel.restartGame()
                        }
                    }
                    
                    Button("Exit Game") {
                        dismiss()
                    }
                    .font(AppFont.rounded(16, weight: .bold))
                    .foregroundColor(theme.secondaryText)
                }
                .padding(.top, 8)
                
                Spacer().frame(height: 100)
            }
        }
    }
    
    // MARK: - Stat Card
    private func statCard(icon: String, color: Color, label: String, value: String) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 14))
                Text(label)
                    .font(AppFont.rounded(12, weight: .medium))
                    .foregroundColor(theme.secondaryText)
            }
            
            Text(value)
                .font(AppFont.rounded(24, weight: .black))
                .foregroundColor(theme.primaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.cardBackground)
                .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
        )
    }
    
    // MARK: - Badge Popup
    private func badgePopup(_ badge: QuizBadge) -> some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.3)) {
                        viewModel.showBadgePopup = false
                    }
                }
            
            VStack(spacing: 16) {
                Text("🎉")
                    .font(.system(size: 48))
                
                Text("Badge Unlocked!")
                    .font(AppFont.rounded(22, weight: .black))
                    .foregroundColor(theme.primaryText)
                
                Text(badge.icon)
                    .font(.system(size: 56))
                
                Text(badge.name)
                    .font(AppFont.rounded(18, weight: .bold))
                    .foregroundColor(theme.accentBlue)
                
                Text(badge.description)
                    .font(AppFont.rounded(14, weight: .medium))
                    .foregroundColor(theme.secondaryText)
                    .multilineTextAlignment(.center)
                
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        viewModel.showBadgePopup = false
                    }
                } label: {
                    Text("Awesome!")
                        .font(AppFont.rounded(15, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(theme.accentBlue.gradient))
                }
                .padding(.top, 8)
            }
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(.ultraThinMaterial)
                    .shadow(color: theme.accentBlue.opacity(0.2), radius: 20, y: 8)
            )
            .padding(.horizontal, 48)
        }
    }
}
