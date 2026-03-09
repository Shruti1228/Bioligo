import SwiftUI

// MARK: - Buddy Character Types
enum BuddyType: String, CaseIterable, Identifiable {
    case bunny, clody, dogo, orinjo, jinny, nova
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .bunny: return "Bunny"
        case .clody: return "Clody"
        case .dogo: return "Dogo"
        case .orinjo: return "Orinjo"
        case .jinny: return "Jinny"
        case .nova: return "Nova"
        }
    }
    
    var imageName: String {
        switch self {
        case .jinny, .nova: return rawValue // These are jpeg: jinny.jpeg, nova.jpeg
        default: return rawValue // These are png: bunny.png, clody.png, dogo.png, orinjo.png
        }
    }
    
    var color: Color {
        switch self {
        case .bunny: return Color(red: 1.0, green: 0.7, blue: 0.75)
        case .clody: return Color(red: 0.6, green: 0.8, blue: 1.0)
        case .dogo: return Color(red: 0.82, green: 0.65, blue: 0.45)
        case .orinjo: return Color(red: 1.0, green: 0.6, blue: 0.3)
        case .jinny: return Color(red: 0.8, green: 0.6, blue: 1.0)
        case .nova: return Color(red: 1.0, green: 0.5, blue: 0.7)
        }
    }
    
    var greeting: String {
        switch self {
        case .bunny: return "Hi there, little explorer! 🐰"
        case .clody: return "Hey friend, let's learn together! ☁️"
        case .dogo: return "Woof! Ready for an adventure? 🐶"
        case .orinjo: return "Let's discover something amazing! 🍊"
        case .jinny: return "Hi! I'm Jinny, let's reach for the stars! ✨"
        case .nova: return "Hello there! I'm Nova, ready to help! 🎀"
        }
    }
}

// MARK: - App Settings
@Observable
final class AppSettings {
    var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "appLanguage") }
    }
    
    var showBuddyGuide: Bool {
        didSet { UserDefaults.standard.set(showBuddyGuide, forKey: "showBuddyGuide") }
    }
    
    var selectedBuddy: BuddyType {
        didSet { UserDefaults.standard.set(selectedBuddy.rawValue, forKey: "selectedBuddy") }
    }
    
    init() {
        let savedLang = UserDefaults.standard.string(forKey: "appLanguage") ?? AppLanguage.enUS.rawValue
        self.language = AppLanguage(rawValue: savedLang) ?? .enUS
        self.showBuddyGuide = UserDefaults.standard.object(forKey: "showBuddyGuide") as? Bool ?? true
        let savedBuddy = UserDefaults.standard.string(forKey: "selectedBuddy") ?? BuddyType.bunny.rawValue
        self.selectedBuddy = BuddyType(rawValue: savedBuddy) ?? .bunny
    }
}

enum AppLanguage: String, CaseIterable {
    case enUS = "en_US"
    case enUK = "en_UK"
    
    var displayName: String {
        switch self {
        case .enUS: return "English (US)"
        case .enUK: return "English (UK)"
        }
    }
    
    var flag: String {
        switch self {
        case .enUS: return "🇺🇸"
        case .enUK: return "🇬🇧"
        }
    }
}

// MARK: - Localized Strings
struct L10n {
    let language: AppLanguage
    
    // Splash & Presentation
    var appName: String { "Bioligo" }
    var curiousText: String {
        "Hey Champ! Curious to Learn About Your Body?"
    }
    var comeAlong: String { "Let's Go!" }
    
    // Tab Bar
    var bodyTab: String { "Body" }
    var diseasesTab: String { language == .enUS ? "Diseases" : "Illnesses" }
    var gamesTab: String { "Games" }
    var settingsTab: String { "Settings" }
    var chooseBuddy: String { "Choose Your Buddy" }
    var buddySection: String { "Buddy Guide" }
    
    // Body Layers
    func layerName(_ layer: BodyLayerType) -> String {
        switch layer {
        case .epidermis: return "Epidermis"
        case .dermis: return "Dermis"
        case .hypodermis: return "Hypodermis"
        case .muscles: return "Muscles"
        case .boneOrgan: return "Bones & Organs"
        case .skeletal: return "Skeleton"
        case .organ: return "Organs"
        }
    }
    
    func layerDescription(_ layer: BodyLayerType) -> String {
        switch layer {
        case .epidermis:
            return language == .enUS
                ? "Your body's outermost layer! The epidermis protects you from the sun and helps you feel things like a soft hug."
                : "Your body's outermost layer! The epidermis protects you from the sun and helps you feel things like a lovely hug."
        case .dermis:
            return language == .enUS
                ? "Just under the skin! The dermis has tiny blood vessels, hair roots, and sweat glands that keep you cool."
                : "Just under the skin! The dermis has tiny blood vessels, hair roots, and sweat glands that keep you cool."
        case .hypodermis:
            return language == .enUS
                ? "The deepest skin layer! It stores fat to keep you warm and cushions your body like a soft pillow."
                : "The deepest skin layer! It stores fat to keep you warm and cushions your body like a soft pillow."
        case .muscles:
            return language == .enUS
                ? "These are your body's movers! Muscles help you run, jump, smile, and even blink your eyes."
                : "These are your body's movers! Muscles help you run, jump, smile, and even blink your eyes."
        case .boneOrgan:
            return language == .enUS
                ? "Bones protect your organs like a suit of armor! Together they form the strongest team in your body."
                : "Bones protect your organs like a suit of armour! Together they form the strongest team in your body."
        case .skeletal:
            return language == .enUS
                ? "Your bones are like a strong frame! They hold your body up and protect your important insides."
                : "Your bones are like a strong frame! They hold your body up and protect your important insides."
        case .organ:
            return language == .enUS
                ? "Meet your amazing organs! Each one has a special job to keep you healthy and happy. Tap them to learn more!"
                : "Meet your brilliant organs! Each one has a special job to keep you healthy and happy. Tap them to learn more!"
        }
    }
    
    // Organs
    var yummyFood: String { "Yummy Food" }
    var funExercise: String { "Fun Exercise" }
    
    // Settings
    var languageTitle: String { "Language" }
    var themeTitle: String { "Theme" }
    var lightMode: String { "Light Mode" }
    var darkMode: String { "Dark Mode" }
    var buddyGuide: String { "Buddy Guide" }
    var buddyGuideDesc: String {
        language == .enUS
            ? "Show the friendly helper character"
            : "Show the friendly helper character"
    }
    
    var aboutApp: String { "About" }
}
