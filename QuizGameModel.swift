import SwiftUI

// MARK: - Quiz Game View Model

@Observable
class QuizGameViewModel {
    // Game State
    var currentQuestion: QuizQuestion?
    var lives: Int = 3
    var score: Int = 0
    var streak: Int = 0
    var bestStreak: Int = 0
    var questionsAnswered: Int = 0
    var correctAnswers: Int = 0
    var anatomyCorrect: Int = 0
    var pathologyCorrect: Int = 0
    
    // UI State
    var selectedIndex: Int? = nil
    var isAnswerRevealed: Bool = false
    var isCorrect: Bool = false
    var showFeedbackText: Bool = false
    var isGameOver: Bool = false
    var showBadgePopup: Bool = false
    var newlyUnlockedBadge: QuizBadge? = nil
    
    // Internal
    private var usedQuestionIDs: Set<UUID> = []
    var badges: [QuizBadge] = quizBadgeDefinitions
    
    init() {
        nextQuestion()
    }
    
    var feedbackText: String {
        guard let question = currentQuestion else { return "" }
        if isCorrect {
            return question.funFact
        } else {
            return question.correction
        }
    }
    
    var streakBonus: Int {
        if streak >= 5 { return 15 }
        if streak >= 3 { return 10 }
        if streak >= 2 { return 5 }
        return 0
    }
    
    // MARK: - Actions
    
    func selectAnswer(_ index: Int) {
        guard !isAnswerRevealed, let question = currentQuestion else { return }
        selectedIndex = index
        isAnswerRevealed = true
        isCorrect = (index == question.correctIndex)
        
        if isCorrect {
            streak += 1
            if streak > bestStreak { bestStreak = streak }
            let points = question.difficulty.pointValue + streakBonus
            score += points
            correctAnswers += 1
            
            if question.category == .anatomy { anatomyCorrect += 1 }
            else { pathologyCorrect += 1 }
        } else {
            streak = 0
            lives -= 1
        }
        
        questionsAnswered += 1
        
        // Check badges
        withAnimation(.spring(response: 0.4)) {
            showFeedbackText = true
        }
        checkBadges()
    }
    
    func advance() {
        if lives <= 0 {
            withAnimation(.spring(response: 0.5)) {
                isGameOver = true
            }
        } else {
            withAnimation(.easeInOut(duration: 0.3)) {
                selectedIndex = nil
                isAnswerRevealed = false
                isCorrect = false
                showFeedbackText = false
                nextQuestion()
            }
        }
    }
    
    func restartGame() {
        lives = 3
        score = 0
        streak = 0
        bestStreak = 0
        questionsAnswered = 0
        correctAnswers = 0
        anatomyCorrect = 0
        pathologyCorrect = 0
        usedQuestionIDs.removeAll()
        selectedIndex = nil
        isAnswerRevealed = false
        isCorrect = false
        showFeedbackText = false
        isGameOver = false
        badges = quizBadgeDefinitions
        nextQuestion()
    }
    
    // MARK: - Internal
    
    private func nextQuestion() {
        let available = quizQuestionBank.filter { !usedQuestionIDs.contains($0.id) }
        if available.isEmpty {
            usedQuestionIDs.removeAll()
            let refreshed = quizQuestionBank
            currentQuestion = refreshed.randomElement()
        } else {
            currentQuestion = available.randomElement()
        }
        if let q = currentQuestion {
            usedQuestionIDs.insert(q.id)
        }
    }
    
    private func checkBadges() {
        for i in 0..<badges.count {
            guard !badges[i].isUnlocked else { continue }
            var shouldUnlock = false
            
            let req = badges[i].requirement
            if req == "1 correct answer" && correctAnswers >= 1 { shouldUnlock = true }
            if req == "50 points" && score >= 50 { shouldUnlock = true }
            if req == "5 streak" && bestStreak >= 5 { shouldUnlock = true }
            if req == "10 anatomy" && anatomyCorrect >= 10 { shouldUnlock = true }
            if req == "10 pathology" && pathologyCorrect >= 10 { shouldUnlock = true }
            if req == "100 points" && score >= 100 { shouldUnlock = true }
            if req == "15 questions" && questionsAnswered >= 15 { shouldUnlock = true }
            if req == "200 points" && score >= 200 { shouldUnlock = true }
            
            if shouldUnlock {
                badges[i].isUnlocked = true
                newlyUnlockedBadge = badges[i]
                withAnimation(.spring(response: 0.4)) {
                    showBadgePopup = true
                }
            }
        }
    }
}
