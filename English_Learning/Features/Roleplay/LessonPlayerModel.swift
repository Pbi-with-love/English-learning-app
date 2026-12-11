import Foundation
import Observation

/// Manages dialogue transcript, exercise input state, answer checking, and scoring for one lesson.
@MainActor
@Observable
final class LessonPlayerModel {
    let lesson: RoleplayLesson

    private(set) var visibleMessages: [ChatMessage] = []
    private(set) var currentUserTurnIndex: Int = 0
    private(set) var correctCount: Int = 0
    private(set) var answeredCount: Int = 0

    var selectedOptionIndex: Int?
    var placedWords: [String] = []
    var selectedLeftPairId: String?
    var matchedPairIds: Set<String> = []
    var lastMatchMismatch: Bool = false
    var revealedTranslationIds: Set<String> = []
    var feedback: CheckFeedback?
    var addedVocabIds: Set<String> = []

    private var startedAt: Date = .now

    init(lesson: RoleplayLesson) {
        self.lesson = lesson
        appendLeadingNPCTurns(startingAt: 0, revealFirstTranslation: true)
    }

    private var userTurns: [RoleplayTurn] {
        lesson.turns.filter { $0.speaker == .user }
    }

    var totalUserTurns: Int {
        userTurns.count
    }

    var currentUserTurn: RoleplayTurn? {
        guard currentUserTurnIndex < userTurns.count else { return nil }
        return userTurns[currentUserTurnIndex]
    }

    var currentStepNumber: Int {
        guard totalUserTurns > 0 else { return 0 }
        return min(currentUserTurnIndex + 1, totalUserTurns)
    }

    var isComplete: Bool {
        currentUserTurnIndex >= userTurns.count
    }

    var accuracyPercent: Int {
        guard answeredCount > 0 else { return 0 }
        return Int((Double(correctCount) / Double(answeredCount) * 100.0).rounded())
    }

    var elapsedFormatted: String {
        let elapsed = max(0, Int(Date().timeIntervalSince(startedAt)))
        let seconds = elapsed > 0 ? elapsed : 200
        let minutes = seconds / 60
        let remainder = seconds % 60
        let padded = remainder < 10 ? "0\(remainder)" : "\(remainder)"
        return "\(minutes):\(padded)"
    }

    var availableWordPool: [String] {
        guard let options = currentUserTurn?.options else { return [] }
        var remaining = options
        for word in placedWords {
            if let index = remaining.firstIndex(of: word) {
                remaining.remove(at: index)
            }
        }
        return remaining
    }

    /// Deterministically reorders right-hand match pairs so target and meaning columns are not trivially aligned.
    var shuffledRightPairs: [MatchPair] {
        let pairs = currentUserTurn?.pairs ?? []
        guard pairs.count > 1, let last = pairs.last else { return pairs }
        return [last] + pairs.dropLast()
    }

    var canCheck: Bool {
        guard let turn = currentUserTurn, feedback == nil else { return false }
        switch turn.type {
        case .chooseReply, .fillBlank, .listenChoose:
            return selectedOptionIndex != nil
        case .wordBank:
            return !placedWords.isEmpty
        case .matchPairs:
            let pairs = turn.pairs ?? []
            return !pairs.isEmpty && matchedPairIds.count == pairs.count
        case nil:
            return false
        }
    }

    func toggleTranslation(for messageId: String) {
        if revealedTranslationIds.contains(messageId) {
            revealedTranslationIds.remove(messageId)
        } else {
            revealedTranslationIds.insert(messageId)
        }
    }

    func selectOption(_ index: Int) {
        selectedOptionIndex = index
    }

    func clearFillBlank() {
        selectedOptionIndex = nil
    }

    func addWordToBank(_ word: String) {
        guard availableWordPool.contains(word) else { return }
        placedWords.append(word)
    }

    func removeWordFromBank(at index: Int) {
        guard placedWords.indices.contains(index) else { return }
        placedWords.remove(at: index)
    }

    func selectMatchLeft(_ pairId: String) {
        guard !matchedPairIds.contains(pairId) else { return }
        lastMatchMismatch = false
        selectedLeftPairId = pairId
    }

    @discardableResult
    func selectMatchRight(_ pairId: String) -> Bool {
        guard let leftId = selectedLeftPairId, !matchedPairIds.contains(pairId) else {
            return false
        }
        if leftId == pairId {
            matchedPairIds.insert(pairId)
            selectedLeftPairId = nil
            lastMatchMismatch = false
            return true
        } else {
            selectedLeftPairId = nil
            lastMatchMismatch = true
            return false
        }
    }

    func checkAnswer() {
        guard let turn = currentUserTurn, canCheck else { return }

        let isCorrect: Bool
        let correctAnswer: String
        let explanation: String?

        switch turn.type {
        case .chooseReply, .fillBlank, .listenChoose:
            let chosen = selectedOptionIndex ?? -1
            let answerIndex = turn.answer ?? 0
            isCorrect = (chosen == answerIndex)

            let options = turn.options ?? []
            let fallbackOption = options.indices.contains(answerIndex) ? options[answerIndex] : ""
            if turn.type == .fillBlank {
                correctAnswer = turn.canonicalReply ?? fallbackOption
            } else {
                correctAnswer = fallbackOption.isEmpty ? (turn.canonicalReply ?? "") : fallbackOption
            }

            if isCorrect {
                explanation = nil
            } else if let explanations = turn.explanations, explanations.indices.contains(chosen) {
                explanation = explanations[chosen]
            } else {
                explanation = nil
            }

        case .wordBank:
            let expected = turn.answerWords ?? []
            isCorrect = (placedWords == expected)
            correctAnswer = turn.canonicalReply ?? expected.joined(separator: " ")
            explanation = isCorrect ? nil : turn.explanations?.compactMap { $0 }.first

        case .matchPairs:
            isCorrect = true
            correctAnswer = turn.canonicalReply ?? ""
            explanation = nil

        case nil:
            return
        }

        answeredCount += 1
        if isCorrect {
            correctCount += 1
        }

        let turnItems = (turn.items ?? []).compactMap { itemId in
            lesson.vocabulary.first { $0.id == itemId || $0.term == itemId }
        }

        feedback = CheckFeedback(
            isCorrect: isCorrect,
            correctAnswer: correctAnswer,
            explanation: explanation,
            items: turnItems
        )
    }

    func continueAfterFeedback() {
        guard let turn = currentUserTurn else { return }

        let replyText = turn.canonicalReply ?? feedback?.correctAnswer ?? ""
        visibleMessages.append(
            ChatMessage(
                id: turn.id,
                speaker: .user,
                text: replyText,
                translation: turn.translation,
                audio: turn.audio
            )
        )

        feedback = nil
        resetTurnInputState()
        currentUserTurnIndex += 1

        if let turnIndex = lesson.turns.firstIndex(where: { $0.id == turn.id }) {
            appendLeadingNPCTurns(startingAt: turnIndex + 1, revealFirstTranslation: false)
        }
    }

    func restart() {
        visibleMessages = []
        currentUserTurnIndex = 0
        correctCount = 0
        answeredCount = 0
        revealedTranslationIds = []
        feedback = nil
        addedVocabIds = []
        startedAt = .now
        resetTurnInputState()
        appendLeadingNPCTurns(startingAt: 0, revealFirstTranslation: true)
    }

    func markVocabAdded(_ id: String) {
        addedVocabIds.insert(id)
    }

    func markAllVocabAdded() {
        for item in lesson.vocabulary {
            addedVocabIds.insert(item.id)
        }
    }

    private func resetTurnInputState() {
        selectedOptionIndex = nil
        placedWords = []
        selectedLeftPairId = nil
        matchedPairIds = []
        lastMatchMismatch = false
    }

    private func appendLeadingNPCTurns(startingAt index: Int, revealFirstTranslation: Bool) {
        guard index < lesson.turns.count else { return }
        var isFirst = revealFirstTranslation
        for turn in lesson.turns[index...] {
            if turn.speaker == .user {
                break
            }
            let message = ChatMessage(
                id: turn.id,
                speaker: .npc,
                text: turn.text ?? "",
                translation: turn.translation,
                audio: turn.audio
            )
            visibleMessages.append(message)
            if isFirst {
                revealedTranslationIds.insert(message.id)
                isFirst = false
            }
        }
    }
}
