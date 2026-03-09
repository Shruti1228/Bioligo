import SwiftUI

struct GameInfo: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let description: String
    let isAvailable: Bool
    let type: GameType
}

enum GameType {
    case breakfast
    case quiz
    case puzzle
}

let allGames: [GameInfo] = [
    GameInfo(
        name: "Breakfast Quest",
        icon: "🍳",
        color: Color.orange,
        description: "Help Grandpa Joe pick a healthy breakfast to keep his sugar levels steady!",
        isAvailable: true,
        type: .breakfast
    ),
    GameInfo(
        name: "Classic Play",
        icon: "🧠",
        color: Color.blue,
        description: "Endless quiz with 3 lives! Test your anatomy & disease knowledge for a high score!",
        isAvailable: true,
        type: .quiz
    ),
    GameInfo(
        name: "Anatomy Puzzle",
        icon: "🧩",
        color: Color.purple,
        description: "Put the organs in their correct places in this fun puzzle game!",
        isAvailable: false,
        type: .puzzle
    )
]
