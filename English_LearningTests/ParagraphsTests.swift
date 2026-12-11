import Testing
@testable import English_Learning

struct ParagraphsTests {

    @MainActor
    @Test func levelFilterReturnsExpectedParagraphs() {
        let store = ParagraphsStore()

        store.selectFilter(.all)
        #expect(store.filteredParagraphs.count == 4)

        store.selectFilter(.level(.a2))
        #expect(store.filteredParagraphs.count == 4)
        #expect(store.filteredParagraphs.allSatisfy { $0.level == .a2 })

        store.selectFilter(.level(.c1))
        #expect(store.filteredParagraphs.isEmpty)

        store.selectFilter(.level(.a1))
        #expect(store.filteredParagraphs.isEmpty)
    }

    @Test func tokenizerKeepsPunctuationOutOfTappableWord() {
        let sentence = "Lauantaina illalla lämmitämme saunan kotona. Syömme tuoreita karjalanpiirakoita."
        let tokens = ParagraphTokenizer.tokenize(paragraph: sentence)

        #expect(tokens.count == 8)

        let saunan = tokens.first { $0.word == "saunan" }
        #expect(saunan != nil)
        #expect(saunan?.leadingPunctuation.isEmpty == true)
        #expect(saunan?.trailingPunctuation.isEmpty == true)
        #expect(saunan?.sentence == "Lauantaina illalla lämmitämme saunan kotona.")

        let kotona = tokens.first { $0.word == "kotona" }
        #expect(kotona != nil)
        #expect(kotona?.trailingPunctuation == ".")

        let pastries = tokens.first { $0.word == "karjalanpiirakoita" }
        #expect(pastries != nil)
        #expect(pastries?.trailingPunctuation == ".")
        #expect(pastries?.sentence == "Syömme tuoreita karjalanpiirakoita.")
    }

    @MainActor
    @Test func readerLooksUpGlossForSaunan() throws {
        let sauna = try #require(ParagraphMockData.paragraphs.first { $0.id == "sauna" })
        let reader = ReaderModel(paragraph: sauna)

        let gloss = reader.lookupGloss(for: "saunan")
        #expect(gloss.lemma == "sauna")
        #expect(gloss.meaning == "the sauna")

        let capitalizedGloss = reader.lookupGloss(for: "Saunan")
        #expect(capitalizedGloss.lemma == "sauna")
    }

    @MainActor
    @Test func readerCyclesTextSizeAndCreatesPrefilledDraft() throws {
        let sauna = try #require(ParagraphMockData.paragraphs.first { $0.id == "sauna" })
        let reader = ReaderModel(paragraph: sauna)

        #expect(reader.textSizeStep == .regular)
        reader.cycleTextSize()
        #expect(reader.textSizeStep == .large)
        reader.cycleTextSize()
        #expect(reader.textSizeStep == .extraLarge)
        reader.cycleTextSize()
        #expect(reader.textSizeStep == .regular)

        let tokens = ParagraphTokenizer.tokenize(paragraph: sauna.paragraphs[0])
        let saunanToken = try #require(tokens.first { $0.word == "saunan" })
        reader.selectWord(saunanToken)

        let draft = try #require(reader.makeCardDraft(defaultDeckId: "deck-store"))
        #expect(draft.front == "saunan")
        #expect(draft.back == "the sauna")
        #expect(draft.lemma == "sauna")
        #expect(draft.example == "Lauantaina illalla lämmitämme saunan kotona.")
        #expect(draft.deckId == "deck-store")
    }

    @MainActor
    @Test func quizNextStaysDisabledUntilOptionChosenAndScoresCorrectly() throws {
        let sauna = try #require(ParagraphMockData.paragraphs.first { $0.id == "sauna" })
        let quiz = QuizModel(paragraph: sauna)

        #expect(quiz.totalQuestions == 3)
        #expect(quiz.currentIndex == 0)
        #expect(quiz.canAdvance == false)
        #expect(quiz.isFinished == false)

        // Calling advance before selecting an option does nothing
        quiz.advance()
        #expect(quiz.currentIndex == 0)

        // Q1: choose correct option
        let q1Correct = quiz.currentQuestion.correctIndex
        quiz.selectOption(q1Correct)
        #expect(quiz.canAdvance == true)
        #expect(quiz.isCurrentAnswerCorrect == true)
        #expect(quiz.correctCount == 1)

        // Selecting another option after answering does not change the answer or score
        quiz.selectOption((q1Correct + 1) % 3)
        #expect(quiz.correctCount == 1)
        #expect(quiz.selectedOptionIndex == q1Correct)

        quiz.advance()
        #expect(quiz.currentIndex == 1)
        #expect(quiz.canAdvance == false)

        // Q2: choose wrong option
        let q2Wrong = (quiz.currentQuestion.correctIndex + 1) % 3
        quiz.selectOption(q2Wrong)
        #expect(quiz.canAdvance == true)
        #expect(quiz.isCurrentAnswerCorrect == false)
        #expect(quiz.correctCount == 1)

        quiz.advance()
        #expect(quiz.currentIndex == 2)
        #expect(quiz.isLastQuestion == true)
        #expect(quiz.primaryButtonTitle == "See result")
        #expect(quiz.canAdvance == false)

        // Q3: choose correct option
        quiz.selectOption(quiz.currentQuestion.correctIndex)
        #expect(quiz.correctCount == 2)
        #expect(quiz.canAdvance == true)

        quiz.advance()
        #expect(quiz.isFinished == true)
        #expect(quiz.correctCount == 2)
    }

    @MainActor
    @Test func storeRecordsQuizScoreForParagraph() {
        let store = ParagraphsStore()
        #expect(store.score(for: "sauna") == nil)

        store.recordScore(3, for: "sauna")
        #expect(store.score(for: "sauna") == 3)
    }
}
