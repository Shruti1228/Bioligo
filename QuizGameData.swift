import SwiftUI

// MARK: - Quiz Enums

enum QuizCategory: String, CaseIterable {
    case anatomy = "Body Parts"
    case pathology = "Diseases"
}

enum QuizDifficulty: String, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var pointValue: Int {
        switch self {
        case .easy: return 10
        case .medium: return 20
        case .hard: return 30
        }
    }
    
    var color: Color {
        switch self {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
    
    var label: String {
        switch self {
        case .easy: return "Recall"
        case .medium: return "Connection"
        case .hard: return "Application"
        }
    }
}

// MARK: - Quiz Question

struct QuizQuestion: Identifiable, Equatable {
    let id = UUID()
    let question: String
    let options: [String]
    let correctIndex: Int
    let funFact: String
    let correction: String
    let category: QuizCategory
    let difficulty: QuizDifficulty
    
    static func == (lhs: QuizQuestion, rhs: QuizQuestion) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Badge

struct QuizBadge: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let icon: String
    let description: String
    let requirement: String
    var isUnlocked: Bool = false
}

// MARK: - Question Bank

let quizQuestionBank: [QuizQuestion] = [
    // ========== EASY (Recall) ==========
    // Anatomy
    QuizQuestion(
        question: "What organ pumps blood throughout your body?",
        options: ["Brain", "Heart", "Liver", "Lungs"],
        correctIndex: 1,
        funFact: "Your heart beats about 100,000 times every day! 💓",
        correction: "The heart is the powerful pump that pushes blood to every part of your body.",
        category: .anatomy,
        difficulty: .easy
    ),
    QuizQuestion(
        question: "Which organ do you use to breathe?",
        options: ["Kidneys", "Stomach", "Lungs", "Skin"],
        correctIndex: 2,
        funFact: "Your lungs take in about 11,000 litres of air each day! 🌬️",
        correction: "Your lungs expand and contract to bring oxygen into your body and push carbon dioxide out.",
        category: .anatomy,
        difficulty: .easy
    ),
    QuizQuestion(
        question: "What is the largest organ in the human body?",
        options: ["Heart", "Liver", "Skin", "Brain"],
        correctIndex: 2,
        funFact: "An adult's skin weighs around 3.6 kilograms and covers about 2 square metres! 🧴",
        correction: "Skin is actually the largest organ — it covers your entire body and protects you from germs.",
        category: .anatomy,
        difficulty: .easy
    ),
    QuizQuestion(
        question: "Where does food go after you swallow it?",
        options: ["Lungs", "Heart", "Stomach", "Brain"],
        correctIndex: 2,
        funFact: "Your stomach uses strong acids to break down food — strong enough to dissolve metal! 🤯",
        correction: "After you swallow, food travels down the oesophagus into the stomach for digestion.",
        category: .anatomy,
        difficulty: .easy
    ),
    QuizQuestion(
        question: "How many bones does an adult human have?",
        options: ["106", "206", "306", "406"],
        correctIndex: 1,
        funFact: "Babies are born with about 270 bones, but many fuse together as they grow! 🦴",
        correction: "An adult has 206 bones that make up the skeletal system.",
        category: .anatomy,
        difficulty: .easy
    ),
    QuizQuestion(
        question: "Which body part helps you think and learn?",
        options: ["Heart", "Brain", "Liver", "Muscle"],
        correctIndex: 1,
        funFact: "Your brain generates about 20 watts of power — enough to light a dim bulb! 💡",
        correction: "The brain is the control centre of your entire body — it handles thoughts, memories, and learning.",
        category: .anatomy,
        difficulty: .easy
    ),
    
    // Pathology Easy
    QuizQuestion(
        question: "What disease causes high blood sugar levels?",
        options: ["Asthma", "Diabetes", "Malaria", "Anaemia"],
        correctIndex: 1,
        funFact: "There are over 400 million people worldwide living with diabetes! 🏥",
        correction: "Diabetes is a condition where the body cannot properly regulate blood sugar (glucose) levels.",
        category: .pathology,
        difficulty: .easy
    ),
    QuizQuestion(
        question: "Which disease makes it hard to breathe and causes wheezing?",
        options: ["Diabetes", "Flu", "Asthma", "Chickenpox"],
        correctIndex: 2,
        funFact: "Asthma affects about 1 in 12 children — but with treatment, most can live active lives! 🏃",
        correction: "Asthma causes the airways to swell and narrow, making breathing difficult.",
        category: .pathology,
        difficulty: .easy
    ),
    QuizQuestion(
        question: "What does a fever tell you about your body?",
        options: ["You ate too much", "Your body is fighting an infection", "You need more sleep", "You are growing taller"],
        correctIndex: 1,
        funFact: "A fever is actually your body's superpower — it heats up to help kill germs! 🦸",
        correction: "When you have a fever, your body raises its temperature to help fight off germs and infections.",
        category: .pathology,
        difficulty: .easy
    ),
    
    // ========== MEDIUM (Connection) ==========
    // Anatomy
    QuizQuestion(
        question: "Diabetes affects which organ the most?",
        options: ["Lungs", "Pancreas", "Brain", "Heart"],
        correctIndex: 1,
        funFact: "The pancreas makes insulin, a hormone that acts like a key to let sugar into your cells! 🔑",
        correction: "Diabetes is directly linked to the pancreas, which produces insulin to regulate blood sugar.",
        category: .anatomy,
        difficulty: .medium
    ),
    QuizQuestion(
        question: "Which system carries oxygen from your lungs to the rest of your body?",
        options: ["Nervous System", "Digestive System", "Circulatory System", "Skeletal System"],
        correctIndex: 2,
        funFact: "If you laid all your blood vessels end to end, they would circle the Earth more than twice! 🌍",
        correction: "The circulatory system (heart + blood vessels) carries oxygen-rich blood from the lungs to every cell.",
        category: .anatomy,
        difficulty: .medium
    ),
    QuizQuestion(
        question: "What connects muscles to bones?",
        options: ["Ligaments", "Tendons", "Nerves", "Cartilage"],
        correctIndex: 1,
        funFact: "The Achilles tendon in your heel is the largest tendon — and it can handle forces of over 1,000 pounds! 💪",
        correction: "Tendons are tough, flexible cords that connect your muscles to your bones so you can move.",
        category: .anatomy,
        difficulty: .medium
    ),
    QuizQuestion(
        question: "Which organ filters waste from your blood?",
        options: ["Heart", "Lungs", "Kidneys", "Stomach"],
        correctIndex: 2,
        funFact: "Your kidneys filter around 180 litres of blood every single day! 🫘",
        correction: "The kidneys are your body's natural filters — they clean your blood and produce urine to remove waste.",
        category: .anatomy,
        difficulty: .medium
    ),
    
    // Pathology Medium
    QuizQuestion(
        question: "Anaemia is caused by a lack of what in the blood?",
        options: ["White blood cells", "Platelets", "Red blood cells / Iron", "Plasma"],
        correctIndex: 2,
        funFact: "Eating spinach and lentils can help boost your iron levels naturally! 🥬",
        correction: "Anaemia happens when you don't have enough healthy red blood cells or iron to carry oxygen effectively.",
        category: .pathology,
        difficulty: .medium
    ),
    QuizQuestion(
        question: "Which vitamin deficiency can cause rickets (weak bones)?",
        options: ["Vitamin A", "Vitamin B", "Vitamin C", "Vitamin D"],
        correctIndex: 3,
        funFact: "Your skin can make Vitamin D naturally when exposed to sunlight! ☀️",
        correction: "Vitamin D helps your body absorb calcium — without it, bones can become soft and weak (rickets).",
        category: .pathology,
        difficulty: .medium
    ),
    QuizQuestion(
        question: "Pneumonia mainly affects which organ?",
        options: ["Liver", "Lungs", "Kidneys", "Heart"],
        correctIndex: 1,
        funFact: "Pneumonia fills the air sacs in lungs with fluid — vaccines can help prevent it! 💉",
        correction: "Pneumonia is an infection that inflames the air sacs in one or both lungs.",
        category: .pathology,
        difficulty: .medium
    ),
    
    // ========== HARD (Application) ==========
    // Anatomy
    QuizQuestion(
        question: "Osteoporosis makes which body part more fragile?",
        options: ["Muscles", "Skin", "Bones", "Nerves"],
        correctIndex: 2,
        funFact: "Weight-bearing exercises like jumping and running can help make your bones stronger! 🏋️",
        correction: "Osteoporosis means 'porous bones' — it weakens bones so much that even a small fall can cause a fracture.",
        category: .anatomy,
        difficulty: .hard
    ),
    QuizQuestion(
        question: "If someone's liver stops working, which process would be most affected?",
        options: ["Breathing", "Filtering toxins from blood", "Hearing sounds", "Moving muscles"],
        correctIndex: 1,
        funFact: "The liver performs over 500 different functions — it's your body's chemical factory! 🏭",
        correction: "The liver is responsible for filtering toxins, producing bile, and processing nutrients from food.",
        category: .anatomy,
        difficulty: .hard
    ),
    QuizQuestion(
        question: "What would happen if your white blood cells stopped working?",
        options: ["You couldn't digest food", "You couldn't fight infections", "You couldn't see", "You couldn't breathe"],
        correctIndex: 1,
        funFact: "White blood cells are like tiny soldiers — some live only hours, others live for years! 🛡️",
        correction: "White blood cells are your immune system's defence force — without them you'd be vulnerable to every germ.",
        category: .anatomy,
        difficulty: .hard
    ),
    QuizQuestion(
        question: "A person with a spinal cord injury might lose the ability to do what?",
        options: ["Digest food", "Move their limbs", "Produce blood cells", "Filter toxins"],
        correctIndex: 1,
        funFact: "The spinal cord is only about 45 cm long but contains millions of nerve fibres! 🧠",
        correction: "The spinal cord carries messages between the brain and body — damage can result in loss of movement or sensation.",
        category: .anatomy,
        difficulty: .hard
    ),
    
    // Pathology Hard
    QuizQuestion(
        question: "A child who is not vaccinated is most at risk of getting which disease?",
        options: ["Diabetes", "Measles", "Osteoporosis", "Anaemia"],
        correctIndex: 1,
        funFact: "The measles vaccine has prevented an estimated 56 million deaths since 2000! 🌟",
        correction: "Measles is highly contagious and can be prevented through vaccination — unvaccinated children are at greatest risk.",
        category: .pathology,
        difficulty: .hard
    ),
    QuizQuestion(
        question: "Why is antibiotic resistance a growing problem?",
        options: ["Antibiotics are too expensive", "Bacteria evolve to survive antibiotics", "Viruses eat antibiotics", "People are allergic to them"],
        correctIndex: 1,
        funFact: "If we don't act, antibiotic-resistant infections could cause 10 million deaths per year by 2050! ⚠️",
        correction: "When antibiotics are overused or misused, bacteria can adapt and become resistant, making infections harder to treat.",
        category: .pathology,
        difficulty: .hard
    ),
    QuizQuestion(
        question: "What happens inside the body during an allergic reaction?",
        options: ["Bones become weaker", "The immune system overreacts to a harmless substance", "The brain shuts down temporarily", "Blood stops flowing"],
        correctIndex: 1,
        funFact: "Allergies are actually your immune system being TOO protective — it mistakes harmless things for threats! 🤧",
        correction: "During an allergic reaction, the immune system releases histamines in response to a substance it mistakenly sees as dangerous.",
        category: .pathology,
        difficulty: .hard
    ),
]

// MARK: - Badges

let quizBadgeDefinitions: [QuizBadge] = [
    QuizBadge(name: "First Steps", icon: "🐣", description: "Answer your first question correctly", requirement: "1 correct answer"),
    QuizBadge(name: "Quick Learner", icon: "📖", description: "Score 50 points in a single game", requirement: "50 points"),
    QuizBadge(name: "Streak Master", icon: "🔥", description: "Get 5 correct answers in a row", requirement: "5 streak"),
    QuizBadge(name: "Anatomy Expert", icon: "🫀", description: "Answer 10 anatomy questions correctly", requirement: "10 anatomy"),
    QuizBadge(name: "Disease Detective", icon: "🔬", description: "Answer 10 disease questions correctly", requirement: "10 pathology"),
    QuizBadge(name: "Century Club", icon: "💯", description: "Score 100 points in a single game", requirement: "100 points"),
    QuizBadge(name: "Survivor", icon: "🛡️", description: "Answer 15 questions in one game", requirement: "15 questions"),
    QuizBadge(name: "Brain Master", icon: "🧠", description: "Score 200 points in a single game", requirement: "200 points"),
]
