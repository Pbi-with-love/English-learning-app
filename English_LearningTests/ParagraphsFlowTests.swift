import Testing
@testable import English_Learning

/// End-to-end ViewModel integration tests covering the Read list -> Reader -> Word lookup -> Add to flashcards -> Quiz -> Result -> List score flow.
struct ParagraphsFlowTests {

    @MainActor
    @Test func endToEndReadLookupAddCardAndQuizFlowUpdatesStoreScore() throws {
        // 1. List: filter by A2 and pick "Lauantai saunassa"
        let store = ParagraphsStore()
        store.selectFilter(.level(.a2))
        #expect(store.filteredParagraphs.count == 4)

        let sauna = try #require(store.filteredParagraphs.first { $0.id == "sauna" })
        #expect(store.score(for: sauna.id) == nil)

        // 2. Reader: tokenize, tap "saunan", verify meaning panel gloss & base form
        let reader = ReaderModel(paragraph: sauna)
        let firstParagraphTokens = ParagraphTokenizer.tokenize(paragraph: sauna.paragraphs[0])
        let saunanToken = try #require(firstParagraphTokens.first { $0.word == "saunan" })

        reader.selectWord(saunanToken)
        #expect(reader.selectedToken == saunanToken)
        #expect(reader.selectedGloss?.lemma == "sauna")
        #expect(reader.selectedGloss?.meaning == "the sauna")

        // 3. Add to flashcards: draft is prefilled with form, meaning, lemma, and containing sentence
        let draft = try #require(reader.makeCardDraft(defaultDeckId: MockData.decks[0].id))
        #expect(draft.isValid)
        #expect(draft.front == "saunan")
        #expect(draft.back == "the sauna")
        #expect(draft.lemma == "sauna")
        #expect(draft.example == "Lauantaina illalla lämmitämme saunan kotona.")

        // 4. Toggle translation & cycle text size
        #expect(reader.isTranslationVisible == false)
        reader.toggleTranslation()
        #expect(reader.isTranslationVisible == true)

        reader.cycleTextSize()
        #expect(reader.textSizeStep == .large)

        // 5. Quiz: answer all 3 questions accurately (Q1: 0, Q2: 1, Q3: 0)
        let quiz = QuizModel(paragraph: sauna)
        #expect(quiz.totalQuestions == 3)
        #expect(quiz.canAdvance == false)

        // Question 1
        quiz.selectOption(0)
        #expect(quiz.isCurrentAnswerCorrect == true)
        #expect(quiz.canAdvance == true)
        quiz.advance()

        // Question 2
        #expect(quiz.currentIndex == 1)
        #expect(quiz.canAdvance == false)
        quiz.selectOption(1)
        #expect(quiz.isCurrentAnswerCorrect == true)
        quiz.advance()

        // Question 3
        #expect(quiz.currentIndex == 2)
        #expect(quiz.isLastQuestion == true)
        #expect(quiz.primaryButtonTitle == "See result")
        quiz.selectOption(0)
        #expect(quiz.isCurrentAnswerCorrect == true)
        quiz.advance()

        // 6. Result -> Back to texts records 3/3 in store
        #expect(quiz.isFinished == true)
        #expect(quiz.correctCount == 3)

        store.recordScore(quiz.correctCount, for: sauna.id)
        #expect(store.score(for: sauna.id) == 3)
    }

    @MainActor
    @Test func emptyFilterFlowSwitchesCleanlyBetweenC1AndAll() {
        let store = ParagraphsStore()

        store.selectFilter(.level(.c1))
        #expect(store.filteredParagraphs.isEmpty)

        store.selectFilter(.all)
        #expect(store.filteredParagraphs.count == 4)
    }
}
