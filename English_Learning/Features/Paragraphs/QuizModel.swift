import Foundation

/// ViewModel managing comprehension quiz progression, immediate answer checking, and scoring.
@MainActor
@Observable
final class QuizModel {
    let paragraph: ParagraphItem

    private(set) var currentIndex = 0
    private(set) var selectedOptionIndex: Int?
    private(set) var correctCount = 0
    private(set) var isFinished = false

    init(paragraph: ParagraphItem) {
        self.paragraph = paragraph
    }

    var totalQuestions: Int {
        paragraph.questions.count
    }

    var currentQuestion: ParagraphQuizQuestion {
        paragraph.questions[currentIndex]
    }

    var canAdvance: Bool {
        selectedOptionIndex != nil
    }

    var isCurrentAnswerCorrect: Bool {
        selectedOptionIndex == currentQuestion.correctIndex
    }

    var isLastQuestion: Bool {
        currentIndex + 1 >= totalQuestions
    }

    var primaryButtonTitle: String {
        isLastQuestion ? "See result" : "Next question"
    }

    func selectOption(_ index: Int) {
        guard selectedOptionIndex == nil else { return }
        guard index >= 0, index < currentQuestion.options.count else { return }
        selectedOptionIndex = index
        if index == currentQuestion.correctIndex {
            correctCount += 1
        }
    }

    func advance() {
        guard canAdvance else { return }
        if isLastQuestion {
            isFinished = true
        } else {
            currentIndex += 1
            selectedOptionIndex = nil
        }
    }
}
