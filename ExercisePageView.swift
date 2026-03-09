import SwiftUI

struct ExercisePageView: View {
    var organContext: OrganInfo?
    @Environment(ThemeManager.self) private var theme
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedExercise: ExerciseItem? = nil
    @State private var animatingExercise: String? = nil
    @State private var showTip = false
    
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        ZStack {
            theme.backgroundColor.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    if let organ = organContext {
                        HStack(spacing: 10) {
                            Image(systemName: organ.icon)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(organ.color)
                            Text("\(organ.name)'s Fun Exercises")
                                .font(AppFont.rounded(22, weight: .bold))
                                .foregroundColor(theme.primaryText)
                        }
                        .padding(.top, 8)
                    } else {
                        Text("Fun Exercises 🏃")
                            .font(AppFont.rounded(26, weight: .bold))
                            .foregroundColor(theme.primaryText)
                            .padding(.top, 8)
                    }
                    
                    // Exercise grid
                    LazyVGrid(columns: columns, spacing: 16) {
                        let displayExercises = organContext?.exercises ?? exerciseItems
                        ForEach(Array(displayExercises.enumerated()), id: \.element.id) { index, exercise in
                            ExerciseCard(
                                exercise: exercise,
                                isAnimating: animatingExercise == exercise.name,
                                onTap: {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                                        selectedExercise = exercise
                                        animatingExercise = exercise.name
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                        withAnimation { animatingExercise = nil }
                                    }
                                    if organContext != nil {
                                        withAnimation(.spring().delay(0.5)) { showTip = true }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                                            withAnimation { showTip = false }
                                        }
                                    }
                                }
                            )
                            .bounceIn(delay: Double(index) * 0.08)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Educational tip from organ
                    if showTip, let organ = organContext {
                        HStack(spacing: 12) {
                            Image(systemName: organ.icon)
                                .font(.system(size: 24))
                                .foregroundColor(organ.color)
                            Text(organ.exerciseTip)
                                .font(AppFont.rounded(14, weight: .medium))
                                .foregroundColor(theme.primaryText)
                        }
                        .padding(16)
                        .frostedGlass(cornerRadius: 16)
                        .padding(.horizontal, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    Spacer().frame(height: 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.impact(weight: .light), trigger: animatingExercise)
    }
}

// MARK: - Exercise Card
struct ExerciseCard: View {
    let exercise: ExerciseItem
    var isAnimating: Bool
    var onTap: () -> Void
    
    @State private var bounceOffset: CGFloat = 0
    @State private var showEmoji = false
    @State private var rotation: Double = 0
    @Environment(ThemeManager.self) private var theme
    
    var body: some View {
        Button(action: {
            onTap()
            // Bounce animation
            withAnimation(.spring(response: 0.3, dampingFraction: 0.3)) {
                bounceOffset = -15
                showEmoji = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                    bounceOffset = 0
                }
            }
            withAnimation(.easeInOut(duration: 0.5)) {
                rotation += 10
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    rotation = 0
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation { showEmoji = false }
            }
        }) {
            VStack(spacing: 12) {
                ZStack {
                    Text(exercise.icon)
                        .font(.system(size: 52))
                        .offset(y: bounceOffset)
                        .rotationEffect(.degrees(rotation))
                    
                    if showEmoji {
                        Text(exercise.animationEmoji)
                            .font(.system(size: 24))
                            .offset(x: 24, y: -24)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(height: 70)
                
                Text(exercise.name)
                    .font(AppFont.rounded(16, weight: .bold))
                    .foregroundColor(theme.primaryText)
                
                Text(exercise.funFact)
                    .font(AppFont.rounded(11, weight: .regular))
                    .foregroundColor(theme.secondaryText)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(theme.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(isAnimating ? exercise.color.opacity(0.5) : Color.clear, lineWidth: 2)
                    )
                    .shadow(
                        color: isAnimating ? exercise.color.opacity(0.3) : .black.opacity(0.06),
                        radius: isAnimating ? 12 : 6,
                        y: 4
                    )
            )
        }
    }
}
