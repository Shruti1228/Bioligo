import SwiftUI

enum GameState: Equatable {
    case playing
    case feedback(isCorrect: Bool, option: BreakfastOption)
}

struct BreakfastOption: Identifiable, Equatable {
    let id: UUID
    let name: String
    let icon: String // Emoji
    let isHealthy: Bool
    let explanation: String
    
    init(id: UUID = UUID(), name: String, icon: String, isHealthy: Bool, explanation: String) {
        self.id = id
        self.name = name
        self.icon = icon
        self.isHealthy = isHealthy
        self.explanation = explanation
    }
}

@Observable
final class DiabetesGameViewModel {
    var gameState: GameState = .playing
    var selectedOption: BreakfastOption? = nil
    var healthPoints: Int = 0
    var knowledgeBadges: Int = 0
    
    let options: [BreakfastOption] = [
        BreakfastOption(
            name: "Oatmeal with Nuts",
            icon: "🥣",
            isHealthy: true,
            explanation: "Great choice! Oatmeal is rich in fiber and helps control blood sugar levels. It is a healthy option for diabetic patients."
        ),
        BreakfastOption(
            name: "Pancakes with Syrup",
            icon: "🥞",
            isHealthy: false,
            explanation: "Pancakes and syrup contain high sugar and refined carbs, which can spike blood sugar levels quickly."
        ),
        BreakfastOption(
            name: "Donut",
            icon: "🍩",
            isHealthy: false,
            explanation: "Donuts contain high sugar and refined carbs, which can spike blood sugar levels."
        ),
        BreakfastOption(
            name: "Apple Slices",
            icon: "🍎",
            isHealthy: true,
            explanation: "Nice! Apples have fiber and natural sugars that are absorbed slowly, making them a good snack or part of breakfast."
        ),
        BreakfastOption(
            name: "Boiled Eggs",
            icon: "🥚",
            isHealthy: true,
            explanation: "Perfect! Eggs are a great source of protein and don't cause spikes in blood sugar."
        ),
        BreakfastOption(
            name: "Sugary Juice",
            icon: "🥤",
            isHealthy: false,
            explanation: "Fruit juices often have added sugars and lack fiber, leading to rapid blood sugar increases."
        )
    ]
    
    func selectOption(_ option: BreakfastOption) {
        selectedOption = option
    }
    
    func submit() {
        guard let option = selectedOption else { return }
        if option.isHealthy {
            healthPoints += 10
            knowledgeBadges += 1
            gameState = .feedback(isCorrect: true, option: option)
        } else {
            gameState = .feedback(isCorrect: false, option: option)
        }
    }
    
    func resetGame() {
        selectedOption = nil
        gameState = .playing
    }
}
