import SwiftUI

struct FoodPageView: View {
    var organContext: OrganInfo?
    @Environment(ThemeManager.self) private var theme
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedFood: FoodItem? = nil
    @State private var animatingFood: String? = nil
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
                            Text("\(organ.name)'s Favorite Foods")
                                .font(AppFont.rounded(22, weight: .bold))
                                .foregroundColor(theme.primaryText)
                        }
                        .padding(.top, 8)
                    } else {
                        Text("Yummy Foods 🍎")
                            .font(AppFont.rounded(26, weight: .bold))
                            .foregroundColor(theme.primaryText)
                            .padding(.top, 8)
                    }
                    
                    // Food grid
                    LazyVGrid(columns: columns, spacing: 16) {
                        let displayFoods = organContext?.foods ?? foodItems
                        ForEach(Array(displayFoods.enumerated()), id: \.element.id) { index, food in
                            FoodCard(
                                food: food,
                                isAnimating: animatingFood == food.name,
                                onTap: {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                                        selectedFood = food
                                        animatingFood = food.name
                                    }
                                    // Reset animation after delay
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                        withAnimation { animatingFood = nil }
                                    }
                                    // Show tip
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
                            Text(organ.foodTip)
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
        .sensoryFeedback(.impact(weight: .light), trigger: animatingFood)
    }
}

// MARK: - Food Card
struct FoodCard: View {
    let food: FoodItem
    var isAnimating: Bool
    var onTap: () -> Void
    
    @State private var biteScale: CGFloat = 1.0
    @State private var showEmoji = false
    @Environment(ThemeManager.self) private var theme
    
    var body: some View {
        Button(action: {
            onTap()
            // Bite animation
            withAnimation(.spring(response: 0.2, dampingFraction: 0.4)) {
                biteScale = 0.85
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    biteScale = 1.0
                    showEmoji = true
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation { showEmoji = false }
            }
        }) {
            VStack(spacing: 12) {
                ZStack {
                    Text(food.icon)
                        .font(.system(size: 52))
                        .scaleEffect(biteScale)
                    
                    if showEmoji {
                        Text(food.animationEmoji)
                            .font(.system(size: 24))
                            .offset(x: 20, y: -20)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(height: 70)
                
                Text(food.name)
                    .font(AppFont.rounded(16, weight: .bold))
                    .foregroundColor(theme.primaryText)
                
                Text(food.funFact)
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
                            .stroke(isAnimating ? food.color.opacity(0.5) : Color.clear, lineWidth: 2)
                    )
                    .shadow(
                        color: isAnimating ? food.color.opacity(0.3) : .black.opacity(0.06),
                        radius: isAnimating ? 12 : 6,
                        y: 4
                    )
            )
        }
    }
}
