import Testing
@testable import English_Learning

@MainActor
struct RoleplayFlowTests {

    @Test func fullLessonFlowFromPathToCompleteAndBack() {
        let pathModel = RoleplayPathModel()

        // 1. Select current lesson node (Unit 1, Lesson 4: Buying coffee)
        let currentNode = pathModel.units[0].lessons[3]
        #expect(currentNode.id == "u1-l4")
        #expect(currentNode.state == .current)

        pathModel.selectNode(currentNode.id)
        #expect(pathModel.selectedNode?.id == "u1-l4")

        // 2. Start lesson
        pathModel.startLesson(for: currentNode.id)
        #expect(pathModel.selectedNodeId == nil)
        guard let lesson = pathModel.activeLesson else {
            Issue.record("Expected activeLesson to be set after starting current node")
            return
        }
        #expect(lesson.title == "Buying coffee")

        // 3. Play through all 6 turns end-to-end
        let player = LessonPlayerModel(lesson: lesson)
        #expect(player.currentStepNumber == 1)
        #expect(player.totalUserTurns == 6)
        #expect(player.visibleMessages.count == 1)

        // Toggle translation on first NPC bubble
        let firstNpcId = player.visibleMessages[0].id
        #expect(player.revealedTranslationIds.contains(firstNpcId))
        player.toggleTranslation(for: firstNpcId)
        #expect(!player.revealedTranslationIds.contains(firstNpcId))
        player.toggleTranslation(for: firstNpcId)
        #expect(player.revealedTranslationIds.contains(firstNpcId))

        // Turn 1: choose_reply (wrong)
        player.selectOption(1)
        player.checkAnswer()
        #expect(player.feedback?.isCorrect == false)
        #expect(player.feedback?.explanation != nil)
        player.continueAfterFeedback()

        // Turn 2: fill_blank (right)
        #expect(player.currentStepNumber == 2)
        player.selectOption(0)
        player.checkAnswer()
        #expect(player.feedback?.isCorrect == true)
        #expect(!(player.feedback?.items.isEmpty ?? true))
        player.continueAfterFeedback()

        // Turn 3: word_bank (right, after add/remove)
        #expect(player.currentStepNumber == 3)
        player.addWordToBank("kahvin")
        player.removeWordFromBank(at: 0)
        player.addWordToBank("Haluaisin")
        player.addWordToBank("myös")
        player.addWordToBank("korvapuustin.")
        player.checkAnswer()
        #expect(player.feedback?.isCorrect == true)
        player.continueAfterFeedback()

        // Turn 4: listen_choose (right)
        #expect(player.currentStepNumber == 4)
        player.selectOption(0)
        player.checkAnswer()
        #expect(player.feedback?.isCorrect == true)
        player.continueAfterFeedback()

        // Turn 5: match_pairs (wrong attempt then lock all 4)
        #expect(player.currentStepNumber == 5)
        let pairs = player.currentUserTurn?.pairs ?? []
        player.selectMatchLeft(pairs[0].id)
        #expect(!player.selectMatchRight(pairs[1].id))
        for pair in pairs {
            player.selectMatchLeft(pair.id)
            #expect(player.selectMatchRight(pair.id))
        }
        player.checkAnswer()
        #expect(player.feedback?.isCorrect == true)
        player.continueAfterFeedback()

        // Turn 6: choose_reply (right)
        #expect(player.currentStepNumber == 6)
        player.selectOption(0)
        player.checkAnswer()
        #expect(player.feedback?.isCorrect == true)
        player.continueAfterFeedback()

        // 4. Lesson complete summary & vocabulary saving
        #expect(player.isComplete)
        #expect(player.answeredCount == 6)
        #expect(player.correctCount == 5)
        #expect(player.accuracyPercent == 83)

        player.markVocabAdded(lesson.vocabulary[0].id)
        #expect(player.addedVocabIds.contains(lesson.vocabulary[0].id))
        player.markAllVocabAdded()
        #expect(player.addedVocabIds.count == lesson.vocabulary.count)

        // 5. Continue back to path -> next node becomes current
        pathModel.completeLesson(id: lesson.id)
        #expect(pathModel.activeLesson == nil)
        #expect(pathModel.units[0].lessons[3].state == .completed)
        #expect(pathModel.units[0].lessons[4].state == .current)
        #expect(pathModel.units[0].completedCount == 4)
    }

    @Test func retryLessonResetsPlayerState() {
        let player = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
        player.selectOption(0)
        player.checkAnswer()
        player.continueAfterFeedback()

        #expect(player.currentUserTurnIndex == 1)
        #expect(player.answeredCount == 1)

        player.restart()

        #expect(player.currentUserTurnIndex == 0)
        #expect(player.answeredCount == 0)
        #expect(player.correctCount == 0)
        #expect(!player.isComplete)
        #expect(player.feedback == nil)
        #expect(player.visibleMessages.count == 1)
    }

    @Test func lockedNodeCannotStartLesson() {
        let pathModel = RoleplayPathModel()
        let lockedNode = pathModel.units[0].lessons[4]
        #expect(lockedNode.state == .locked)

        pathModel.selectNode(lockedNode.id)
        #expect(pathModel.selectedNode?.state == .locked)

        pathModel.startLesson(for: lockedNode.id)
        #expect(pathModel.activeLesson == nil)
    }
}
