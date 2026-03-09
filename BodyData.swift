import SwiftUI

// MARK: - Body Layer Types
enum BodyLayerType: Int, CaseIterable {
    case epidermis = 0
    case dermis
    case hypodermis
    case muscles
    case boneOrgan
    case skeletal
    case organ
    
    var frontImage: String { "\(imagePrefix)_front" }
    var backImage: String { "\(imagePrefix)_back" }
    
    private var imagePrefix: String {
        switch self {
        case .epidermis: return "epidermis"
        case .dermis: return "dermis"
        case .hypodermis: return "hypodermis"
        case .muscles: return "muscles"
        case .boneOrgan: return "organbone"
        case .skeletal: return "skeletal"
        case .organ: return "organ"
        }
    }
    
    var hasClickableOrgans: Bool {
        self == .organ
    }
    
    var color: Color {
        switch self {
        case .epidermis: return Color(red: 1.0, green: 0.85, blue: 0.72)
        case .dermis: return Color(red: 0.95, green: 0.7, blue: 0.6)
        case .hypodermis: return Color(red: 1.0, green: 0.8, blue: 0.5)
        case .muscles: return Color(red: 0.9, green: 0.35, blue: 0.35)
        case .boneOrgan: return Color(red: 0.85, green: 0.85, blue: 0.8)
        case .skeletal: return Color(red: 0.95, green: 0.95, blue: 0.9)
        case .organ: return Color(red: 1.0, green: 0.55, blue: 0.4)
        }
    }
    
    var icon: String {
        switch self {
        case .epidermis: return "hand.raised.fill"
        case .dermis: return "circle.grid.cross.fill"
        case .hypodermis: return "drop.fill"
        case .muscles: return "figure.strengthtraining.traditional"
        case .boneOrgan: return "figure.stand"
        case .skeletal: return "figure.stand"
        case .organ: return "heart.fill"
        }
    }
}

// MARK: - Organ Data
struct OrganInfo: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let description: String
    let foodTip: String
    let exerciseTip: String
    let position: CGPoint // Relative position (0-1 range)
    var foods: [FoodItem]
    var exercises: [ExerciseItem]
}

let organs: [OrganInfo] = [
    OrganInfo(
        name: "Brain",
        icon: "brain.head.profile",
        color: Color(red: 0.95, green: 0.6, blue: 0.75),
        description: "Your brain is the boss! It tells your body what to do, helps you think, dream, and remember!",
        foodTip: "Brain says: Thanks for the healthy fish! Omega-3 makes me super smart!",
        exerciseTip: "Brain says: Exercise sends more oxygen to me. I love thinking clearly!",
        position: CGPoint(x: 0.5, y: 0.1),
        foods: [
            FoodItem(name: "Blueberries", icon: "🫐", color: Color(red: 0.3, green: 0.3, blue: 0.8), funFact: "Blueberries are called brain berries! They boost your memory power.", animationEmoji: "🧠"),
            FoodItem(name: "Walnuts", icon: "🥜", color: Color(red: 0.6, green: 0.45, blue: 0.25), funFact: "Walnuts even look like a tiny brain! They're packed with omega-3.", animationEmoji: "✨"),
            FoodItem(name: "Fish", icon: "🐟", color: Color(red: 0.3, green: 0.6, blue: 0.9), funFact: "Fish gives your brain superpowers! The omega-3 helps you think better.", animationEmoji: "💡"),
            FoodItem(name: "Avocado", icon: "🥑", color: Color(red: 0.4, green: 0.7, blue: 0.3), funFact: "Avocados have healthy fats that help your brain cells communicate!", animationEmoji: "🧠"),
            FoodItem(name: "Eggs", icon: "🥚", color: Color(red: 1.0, green: 0.9, blue: 0.7), funFact: "Eggs have choline which helps build memory centres in your brain!", animationEmoji: "⭐"),
            FoodItem(name: "Dark Chocolate", icon: "🍫", color: Color(red: 0.4, green: 0.25, blue: 0.15), funFact: "A little dark chocolate boosts focus and makes your brain happy!", animationEmoji: "😊")
        ],
        exercises: [
            ExerciseItem(name: "Puzzle Games", icon: "🧩", color: Color(red: 0.6, green: 0.4, blue: 0.9), funFact: "Puzzles are gym workouts for your brain! They build new brain connections.", animationEmoji: "🧠"),
            ExerciseItem(name: "Yoga", icon: "🧘", color: Color(red: 0.5, green: 0.75, blue: 0.95), funFact: "Yoga calms your mind and helps your brain focus much better!", animationEmoji: "🌸"),
            ExerciseItem(name: "Dancing", icon: "💃", color: Color(red: 1.0, green: 0.7, blue: 0.2), funFact: "Dancing uses both sides of your brain — rhythm and movement together!", animationEmoji: "🎵"),
            ExerciseItem(name: "Reading", icon: "📖", color: Color(red: 0.3, green: 0.65, blue: 0.5), funFact: "Reading creates new pathways in your brain and boosts imagination!", animationEmoji: "✨"),
            ExerciseItem(name: "Deep Breathing", icon: "🌬️", color: Color(red: 0.5, green: 0.8, blue: 0.9), funFact: "Deep breathing sends extra oxygen to your brain, making it sharper!", animationEmoji: "💨"),
            ExerciseItem(name: "Walking", icon: "🚶", color: Color(red: 0.4, green: 0.8, blue: 0.5), funFact: "A 20-min walk boosts creativity and clears your mind!", animationEmoji: "🌿")
        ]
    ),
    OrganInfo(
        name: "Heart",
        icon: "heart.fill",
        color: Color(red: 0.9, green: 0.25, blue: 0.3),
        description: "Your heart is a super pump! It beats about 100,000 times a day to send blood everywhere!",
        foodTip: "Heart says: Thanks for that healthy apple! It gives me energy to pump!",
        exerciseTip: "Heart says: When you run, I get stronger! Keep those legs moving!",
        position: CGPoint(x: 0.45, y: 0.35),
        foods: [
            FoodItem(name: "Strawberries", icon: "🍓", color: Color(red: 0.9, green: 0.2, blue: 0.3), funFact: "Strawberries are heart-shaped and heart-healthy! Full of antioxidants.", animationEmoji: "❤️"),
            FoodItem(name: "Banana", icon: "🍌", color: Color(red: 1.0, green: 0.85, blue: 0.2), funFact: "Bananas have potassium that keeps your heartbeat nice and steady!", animationEmoji: "💛"),
            FoodItem(name: "Oats", icon: "🥣", color: Color(red: 0.85, green: 0.75, blue: 0.55), funFact: "Oats lower bad cholesterol and keep your heart's pipes clean!", animationEmoji: "💪"),
            FoodItem(name: "Oranges", icon: "🍊", color: Color(red: 1.0, green: 0.6, blue: 0.1), funFact: "Oranges are packed with vitamin C that strengthens your heart!", animationEmoji: "🧡"),
            FoodItem(name: "Spinach", icon: "🥬", color: Color(red: 0.2, green: 0.6, blue: 0.3), funFact: "Spinach has nitrates that help your blood flow smoothly!", animationEmoji: "💚"),
            FoodItem(name: "Almonds", icon: "🌰", color: Color(red: 0.7, green: 0.5, blue: 0.3), funFact: "A handful of almonds a day keeps your heart strong and healthy!", animationEmoji: "⭐")
        ],
        exercises: [
            ExerciseItem(name: "Running", icon: "🏃", color: Color(red: 1.0, green: 0.45, blue: 0.3), funFact: "Running makes your heart pump faster and grow stronger over time!", animationEmoji: "💨"),
            ExerciseItem(name: "Cycling", icon: "🚴", color: Color(red: 0.3, green: 0.8, blue: 0.5), funFact: "Cycling is amazing cardio — your heart loves a good bike ride!", animationEmoji: "🚲"),
            ExerciseItem(name: "Swimming", icon: "🏊", color: Color(red: 0.3, green: 0.6, blue: 0.95), funFact: "Swimming is a full-body workout that's super gentle on your heart!", animationEmoji: "🌊"),
            ExerciseItem(name: "Skipping Rope", icon: "🤸", color: Color(red: 0.9, green: 0.35, blue: 0.55), funFact: "10 minutes of skipping = 30 minutes of jogging for your heart!", animationEmoji: "⭐"),
            ExerciseItem(name: "Dancing", icon: "💃", color: Color(red: 1.0, green: 0.7, blue: 0.2), funFact: "Dancing gets your heart pumping and makes exercise super fun!", animationEmoji: "🎵"),
            ExerciseItem(name: "Jumping Jacks", icon: "🧍", color: Color(red: 0.85, green: 0.4, blue: 0.4), funFact: "Jumping jacks are a quick way to get your heart rate up anywhere!", animationEmoji: "🔥")
        ]
    ),
    OrganInfo(
        name: "Lungs",
        icon: "lungs.fill",
        color: Color(red: 0.55, green: 0.75, blue: 0.95),
        description: "Your lungs help you breathe! They fill up with air like balloons, about 20,000 times a day!",
        foodTip: "Lungs say: Broccoli has vitamins that keep us healthy and strong!",
        exerciseTip: "Lungs say: Deep breaths during yoga make us really happy!",
        position: CGPoint(x: 0.55, y: 0.35),
        foods: [
            FoodItem(name: "Apple", icon: "🍎", color: Color(red: 0.9, green: 0.25, blue: 0.25), funFact: "An apple a day supports lung health! Rich in antioxidants.", animationEmoji: "🍏"),
            FoodItem(name: "Broccoli", icon: "🥦", color: Color(red: 0.2, green: 0.7, blue: 0.3), funFact: "Broccoli has special compounds that protect your lung cells!", animationEmoji: "🌳"),
            FoodItem(name: "Ginger", icon: "🫚", color: Color(red: 0.9, green: 0.75, blue: 0.4), funFact: "Ginger helps clear your airways and makes breathing easier!", animationEmoji: "🌬️"),
            FoodItem(name: "Grapes", icon: "🍇", color: Color(red: 0.5, green: 0.2, blue: 0.6), funFact: "Grapes have resveratrol that reduces inflammation in your lungs!", animationEmoji: "💜"),
            FoodItem(name: "Turmeric", icon: "🟡", color: Color(red: 0.95, green: 0.8, blue: 0.2), funFact: "Turmeric is a golden spice that cleans and heals your lungs!", animationEmoji: "✨"),
            FoodItem(name: "Carrot", icon: "🥕", color: Color(red: 1.0, green: 0.6, blue: 0.15), funFact: "Carrots have beta-carotene that helps protect your lung tissue!", animationEmoji: "🧡")
        ],
        exercises: [
            ExerciseItem(name: "Deep Breathing", icon: "🌬️", color: Color(red: 0.5, green: 0.8, blue: 0.9), funFact: "Deep breathing expands your lungs fully — try breathing in for 4 counts!", animationEmoji: "💨"),
            ExerciseItem(name: "Yoga", icon: "🧘", color: Color(red: 0.5, green: 0.75, blue: 0.95), funFact: "Yoga breathing exercises increase your lung capacity beautifully!", animationEmoji: "🌸"),
            ExerciseItem(name: "Swimming", icon: "🏊", color: Color(red: 0.3, green: 0.6, blue: 0.95), funFact: "Swimmers develop incredible lung capacity from controlled breathing!", animationEmoji: "🌊"),
            ExerciseItem(name: "Singing", icon: "🎤", color: Color(red: 0.9, green: 0.5, blue: 0.7), funFact: "Singing strengthens your diaphragm and exercises your lungs!", animationEmoji: "🎶"),
            ExerciseItem(name: "Running", icon: "🏃", color: Color(red: 1.0, green: 0.45, blue: 0.3), funFact: "Running trains your lungs to take in more air with each breath!", animationEmoji: "💨"),
            ExerciseItem(name: "Blowing Balloons", icon: "🎈", color: Color(red: 0.9, green: 0.3, blue: 0.4), funFact: "Blowing up balloons is a fun lung exercise that builds breath power!", animationEmoji: "🎉")
        ]
    ),
    OrganInfo(
        name: "Stomach",
        icon: "takeoutbag.and.cup.and.straw.fill",
        color: Color(red: 0.45, green: 0.85, blue: 0.55),
        description: "Your stomach is like a food mixer! It squishes and mashes food so your body can use it!",
        foodTip: "Stomach says: Bananas are so easy and yummy for me to digest!",
        exerciseTip: "Stomach says: A walk after eating helps me do my job better!",
        position: CGPoint(x: 0.48, y: 0.48),
        foods: [
            FoodItem(name: "Banana", icon: "🍌", color: Color(red: 1.0, green: 0.85, blue: 0.2), funFact: "Bananas coat your stomach lining and are super easy to digest!", animationEmoji: "⚡"),
            FoodItem(name: "Papaya", icon: "🥭", color: Color(red: 1.0, green: 0.65, blue: 0.2), funFact: "Papaya has papain enzyme that helps your stomach break down food!", animationEmoji: "🧡"),
            FoodItem(name: "Yogurt", icon: "🥛", color: Color(red: 0.9, green: 0.9, blue: 0.95), funFact: "Yogurt has good bacteria that keep your stomach happy and healthy!", animationEmoji: "😊"),
            FoodItem(name: "Cucumber", icon: "🥒", color: Color(red: 0.3, green: 0.7, blue: 0.3), funFact: "Cucumbers are full of water and fibre — your stomach loves them!", animationEmoji: "💚"),
            FoodItem(name: "Rice", icon: "🍚", color: Color(red: 0.95, green: 0.95, blue: 0.9), funFact: "Plain rice is gentle on your tummy and easy to digest!", animationEmoji: "🌾"),
            FoodItem(name: "Watermelon", icon: "🍉", color: Color(red: 0.9, green: 0.3, blue: 0.35), funFact: "Watermelon is 92% water — it keeps your stomach hydrated and cool!", animationEmoji: "💧")
        ],
        exercises: [
            ExerciseItem(name: "Walking", icon: "🚶", color: Color(red: 0.4, green: 0.8, blue: 0.5), funFact: "A gentle walk after meals helps your stomach digest food faster!", animationEmoji: "🌿"),
            ExerciseItem(name: "Stretching", icon: "🙆", color: Color(red: 0.8, green: 0.55, blue: 0.95), funFact: "Side stretches massage your tummy and help with digestion!", animationEmoji: "✨"),
            ExerciseItem(name: "Yoga", icon: "🧘", color: Color(red: 0.5, green: 0.75, blue: 0.95), funFact: "Yoga poses like child's pose gently compress and soothe your stomach!", animationEmoji: "🌸"),
            ExerciseItem(name: "Cycling", icon: "🚴", color: Color(red: 0.3, green: 0.8, blue: 0.5), funFact: "Light cycling keeps your digestive system moving smoothly!", animationEmoji: "🚲"),
            ExerciseItem(name: "Belly Breathing", icon: "🫁", color: Color(red: 0.6, green: 0.8, blue: 0.9), funFact: "Breathing deeply into your belly massages your stomach from inside!", animationEmoji: "💨"),
            ExerciseItem(name: "Twisting", icon: "🔄", color: Color(red: 0.7, green: 0.5, blue: 0.8), funFact: "Gentle twists wring out tension and help your stomach stay healthy!", animationEmoji: "🌀")
        ]
    )
]

// MARK: - Food Data
struct FoodItem: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let funFact: String
    let animationEmoji: String
}

let foodItems: [FoodItem] = [
    FoodItem(name: "Apple", icon: "🍎", color: Color(red: 0.9, green: 0.25, blue: 0.25), funFact: "An apple a day keeps the doctor away! Apples are full of fiber and vitamins.", animationEmoji: "🍏"),
    FoodItem(name: "Broccoli", icon: "🥦", color: Color(red: 0.2, green: 0.7, blue: 0.3), funFact: "Broccoli is like tiny trees you can eat! They're packed with vitamin C.", animationEmoji: "🌳"),
    FoodItem(name: "Fish", icon: "🐟", color: Color(red: 0.3, green: 0.6, blue: 0.9), funFact: "Fish gives your brain superpowers! The omega-3 helps you think better.", animationEmoji: "🧠"),
    FoodItem(name: "Milk", icon: "🥛", color: Color(red: 0.9, green: 0.9, blue: 0.95), funFact: "Milk makes your bones super strong! It's full of calcium.", animationEmoji: "💪"),
    FoodItem(name: "Banana", icon: "🍌", color: Color(red: 1.0, green: 0.85, blue: 0.2), funFact: "Bananas give you instant energy! They're full of potassium too.", animationEmoji: "⚡"),
    FoodItem(name: "Carrot", icon: "🥕", color: Color(red: 1.0, green: 0.6, blue: 0.15), funFact: "Carrots help you see better, especially at night! They have vitamin A.", animationEmoji: "👁️")
]

// MARK: - Exercise Data
struct ExerciseItem: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let funFact: String
    let animationEmoji: String
}

let exerciseItems: [ExerciseItem] = [
    ExerciseItem(name: "Running", icon: "🏃", color: Color(red: 1.0, green: 0.45, blue: 0.3), funFact: "Running makes your heart and lungs stronger! Start slow and zoom faster!", animationEmoji: "💨"),
    ExerciseItem(name: "Skipping Rope", icon: "🤸", color: Color(red: 0.9, green: 0.35, blue: 0.55), funFact: "Skipping rope is a full-body workout! It builds strong legs and great balance.", animationEmoji: "⭐"),
    ExerciseItem(name: "Yoga", icon: "🧘", color: Color(red: 0.5, green: 0.75, blue: 0.95), funFact: "Yoga makes you flexible and calm! Animals do yoga poses too, like the cat and cobra!", animationEmoji: "🐱"),
    ExerciseItem(name: "Cycling", icon: "🚴", color: Color(red: 0.3, green: 0.8, blue: 0.5), funFact: "Cycling is an adventure for your legs! It strengthens your muscles while you explore.", animationEmoji: "🌄"),
    ExerciseItem(name: "Stretching", icon: "🙆", color: Color(red: 0.8, green: 0.55, blue: 0.95), funFact: "Stretching keeps your muscles happy and loose! Try reaching for the stars!", animationEmoji: "✨"),
    ExerciseItem(name: "Dancing", icon: "💃", color: Color(red: 1.0, green: 0.7, blue: 0.2), funFact: "Dancing makes exercise so fun! Your whole body grooves and gets stronger.", animationEmoji: "🎵")
]

// MARK: - Disease Data
struct DiseaseInfo: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let shortDescription: String
    let fullExplanation: String
    let prevention: String
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
    }
    
    static func == (lhs: DiseaseInfo, rhs: DiseaseInfo) -> Bool {
        lhs.name == rhs.name
    }
}

let diseases: [DiseaseInfo] = [
    DiseaseInfo(
        name: "Diabetes",
        icon: "🍬",
        color: Color(red: 0.95, green: 0.65, blue: 0.2),
        shortDescription: "When sugar has trouble getting into cells.",
        fullExplanation: "Imagine your cells have tiny doors that need a special key called insulin to open. In diabetes, the key is missing or doesn't work well. So sugar from your food can't get inside the cells to give energy, and it builds up in your blood instead.",
        prevention: "Eating balanced meals, staying active, and not having too many sugary treats helps keep your sugar doors working!"
    ),
    DiseaseInfo(
        name: "Asthma",
        icon: "💨",
        color: Color(red: 0.55, green: 0.8, blue: 0.9),
        shortDescription: "When breathing tubes get a little grumpy.",
        fullExplanation: "Your airways are like tiny tunnels that carry air to your lungs. With asthma, these tunnels can get puffy and narrow when bothered by things like dust or pollen. It's like trying to breathe through a tiny straw!",
        prevention: "Special medicines called inhalers help open up those airways. Staying away from dusty places and breathing exercises help too!"
    ),
    DiseaseInfo(
        name: "The Hiccups!",
        icon: "😮",
        color: Color(red: 0.7, green: 0.5, blue: 0.9),
        shortDescription: "Hic! Hic! Those funny little jumps!",
        fullExplanation: "Your diaphragm is a big muscle under your lungs that helps you breathe. Sometimes it gets a little surprised and spasms — that's a hiccup! The funny 'hic' sound happens when air rushes in and your vocal cords snap shut.",
        prevention: "Drinking water slowly, breathing calmly, or getting a gentle surprise can help stop them. They always go away on their own!"
    )
]
