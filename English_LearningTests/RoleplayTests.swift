import Testing
@testable import English_Learning

@MainActor
struct RoleplayTests {

    // MARK: - Mock Lesson Schema

    @Test func mockLessonCoversAllFiveExerciseTypes() {
        let lesson = RoleplayMock.buyingCoffeeLesson
        #expect(lesson.title == "Buying coffee")
        #expect(lesson.pair == LanguagePair(source: .en, target: .fi))
        #expect(lesson.userTurnCount >= 5)

        let types = Set(lesson.turns.compactMap(\.type))
        #expect(types == Set(ExerciseType.allCases))
    }

    // MARK: - Check Disabled Without Answer

    @Test func checkDisabledWithoutAnswerOnEachTurnType() {
        let model = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)

        // Turn 1: choose_reply
        #expect(model.currentUserTurn?.type == .chooseReply)
        #expect(!model.canCheck)
        model.selectOption(0)
        #expect(model.canCheck)
        model.checkAnswer()
        model.continueAfterFeedback()

        // Turn 2: fill_blank
        #expect(model.currentUserTurn?.type == .fillBlank)
        #expect(!model.canCheck)
        model.selectOption(0)
        #expect(model.canCheck)
        model.clearFillBlank()
        #expect(!model.canCheck)
        model.selectOption(0)
        model.checkAnswer()
        model.continueAfterFeedback()

        // Turn 3: word_bank
        #expect(model.currentUserTurn?.type == .wordBank)
        #expect(!model.canCheck)
        model.addWordToBank("Haluaisin")
        #expect(model.canCheck)
        model.removeWordFromBank(at: 0)
        #expect(!model.canCheck)
        model.addWordToBank("Haluaisin")
        model.addWordToBank("myös")
        model.addWordToBank("korvapuustin.")
        model.checkAnswer()
        model.continueAfterFeedback()

        // Turn 4: listen_choose
        #expect(model.currentUserTurn?.type == .listenChoose)
        #expect(!model.canCheck)
        model.selectOption(0)
        #expect(model.canCheck)
        model.checkAnswer()
        model.continueAfterFeedback()

        // Turn 5: match_pairs
        #expect(model.currentUserTurn?.type == .matchPairs)
        #expect(!model.canCheck)
    }

    // MARK: - Answer Checking (Right and Wrong) for All 5 Types

    @Test func chooseReplyRightAndWrong() {
        let rightModel = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
        rightModel.selectOption(0)
        rightModel.checkAnswer()
        #expect(rightModel.feedback?.isCorrect == true)
        #expect(rightModel.feedback?.explanation == nil)
        #expect(rightModel.correctCount == 1)

        let wrongModel = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
        wrongModel.selectOption(1)
        wrongModel.checkAnswer()
        #expect(wrongModel.feedback?.isCorrect == false)
        #expect(wrongModel.feedback?.explanation != nil)
        #expect(wrongModel.correctCount == 0)
    }

    @Test func fillBlankRightAndWrong() {
        let rightModel = modelAtTurnIndex(1)
        #expect(rightModel.currentUserTurn?.type == .fillBlank)
        rightModel.selectOption(0)
        rightModel.checkAnswer()
        #expect(rightModel.feedback?.isCorrect == true)

        let wrongModel = modelAtTurnIndex(1)
        wrongModel.selectOption(1)
        wrongModel.checkAnswer()
        #expect(wrongModel.feedback?.isCorrect == false)
        #expect(wrongModel.feedback?.explanation != nil)
    }

    @Test func wordBankAddRemoveRightAndWrong() {
        let rightModel = modelAtTurnIndex(2)
        #expect(rightModel.currentUserTurn?.type == .wordBank)

        rightModel.addWordToBank("kahvin")
        #expect(rightModel.placedWords == ["kahvin"])
        #expect(!rightModel.availableWordPool.contains("kahvin"))

        rightModel.removeWordFromBank(at: 0)
        #expect(rightModel.placedWords.isEmpty)
        #expect(rightModel.availableWordPool.contains("kahvin"))

        rightModel.addWordToBank("Haluaisin")
        rightModel.addWordToBank("myös")
        rightModel.addWordToBank("korvapuustin.")
        rightModel.checkAnswer()
        #expect(rightModel.feedback?.isCorrect == true)

        let wrongModel = modelAtTurnIndex(2)
        wrongModel.addWordToBank("minulla")
        wrongModel.addWordToBank("kahvin")
        wrongModel.checkAnswer()
        #expect(wrongModel.feedback?.isCorrect == false)
        #expect(wrongModel.feedback?.explanation != nil)
    }

    @Test func listenChooseRightAndWrong() {
        let rightModel = modelAtTurnIndex(3)
        #expect(rightModel.currentUserTurn?.type == .listenChoose)
        rightModel.selectOption(0)
        rightModel.checkAnswer()
        #expect(rightModel.feedback?.isCorrect == true)

        let wrongModel = modelAtTurnIndex(3)
        wrongModel.selectOption(1)
        wrongModel.checkAnswer()
        #expect(wrongModel.feedback?.isCorrect == false)
        #expect(wrongModel.feedback?.explanation != nil)
    }

    @Test func matchPairsLockingRightAndWrong() {
        let model = modelAtTurnIndex(4)
        #expect(model.currentUserTurn?.type == .matchPairs)
        let pairs = model.currentUserTurn?.pairs ?? []
        #expect(pairs.count == 4)

        // Wrong match does not lock
        model.selectMatchLeft(pairs[0].id)
        let wrongResult = model.selectMatchRight(pairs[1].id)
        #expect(!wrongResult)
        #expect(!model.matchedPairIds.contains(pairs[0].id))
        #expect(!model.canCheck)

        // Right match locks each pair
        for pair in pairs {
            model.selectMatchLeft(pair.id)
            let matched = model.selectMatchRight(pair.id)
            #expect(matched)
            #expect(model.matchedPairIds.contains(pair.id))
        }

        #expect(model.canCheck)
        model.checkAnswer()
        #expect(model.feedback?.isCorrect == true)
    }

    // MARK: - Score, Accuracy, and Path Progression

    @Test func scoreAndAccuracyAfterCompletingLesson() {
        let model = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)

        // Turn 1: wrong
        model.selectOption(1)
        model.checkAnswer()
        model.continueAfterFeedback()

        // Turn 2: right
        model.selectOption(0)
        model.checkAnswer()
        model.continueAfterFeedback()

        // Turn 3: right
        model.addWordToBank("Haluaisin")
        model.addWordToBank("myös")
        model.addWordToBank("korvapuustin.")
        model.checkAnswer()
        model.continueAfterFeedback()

        // Turn 4: right
        model.selectOption(0)
        model.checkAnswer()
        model.continueAfterFeedback()

        // Turn 5: match all pairs (right)
        for pair in model.currentUserTurn?.pairs ?? [] {
            model.selectMatchLeft(pair.id)
            _ = model.selectMatchRight(pair.id)
        }
        model.checkAnswer()
        model.continueAfterFeedback()

        // Turn 6: right
        model.selectOption(0)
        model.checkAnswer()
        model.continueAfterFeedback()

        #expect(model.isComplete)
        #expect(model.answeredCount == 6)
        #expect(model.correctCount == 5)
        #expect(model.accuracyPercent == 83)
    }

    @Test func completingCurrentLessonUnlocksNextNodeOnPath() {
        let pathModel = RoleplayPathModel()
        #expect(pathModel.units[0].completedCount == 3)
        #expect(pathModel.units[0].lessons[3].state == .current)
        #expect(pathModel.units[0].lessons[4].state == .locked)

        pathModel.completeLesson(id: pathModel.units[0].lessons[3].id)

        #expect(pathModel.units[0].completedCount == 4)
        #expect(pathModel.units[0].lessons[3].state == .completed)
        #expect(pathModel.units[0].lessons[4].state == .current)
    }

    // MARK: - Helpers

    private func modelAtTurnIndex(_ targetIndex: Int) -> LessonPlayerModel {
        let model = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
        while model.currentUserTurnIndex < targetIndex {
            switch model.currentUserTurn?.type {
            case .chooseReply, .fillBlank, .listenChoose:
                model.selectOption(model.currentUserTurn?.answer ?? 0)
            case .wordBank:
                for word in model.currentUserTurn?.answerWords ?? [] {
                    model.addWordToBank(word)
                }
            case .matchPairs:
                for pair in model.currentUserTurn?.pairs ?? [] {
                    model.selectMatchLeft(pair.id)
                    _ = model.selectMatchRight(pair.id)
                }
            case nil:
                return model
            }
            model.checkAnswer()
            model.continueAfterFeedback()
        }
        return model
    }
}
