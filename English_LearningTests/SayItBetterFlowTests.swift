import Foundation
import Testing
@testable import English_Learning

private struct FlowImmediateClock: SayItBetterClock {
    func sleep(for duration: Duration) async throws {
        try Task.checkCancellation()
        await Task.yield()
    }
}

private actor FlowManualClock: SayItBetterClock {
    private var continuations: [CheckedContinuation<Void, any Error>] = []
    private var pendingAdvances = 0

    func sleep(for duration: Duration) async throws {
        try Task.checkCancellation()
        if pendingAdvances > 0 {
            pendingAdvances -= 1
            return
        }
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                continuations.append(continuation)
            }
        } onCancel: {
            Task { await self.cancelAll() }
        }
    }

    func advance(times: Int = 1) async {
        for _ in 0..<times {
            for _ in 0..<20 where continuations.isEmpty {
                await Task.yield()
            }
            if !continuations.isEmpty {
                continuations.removeFirst().resume()
            } else {
                pendingAdvances += 1
            }
            await Task.yield()
        }
    }

    private func cancelAll() {
        let waiting = continuations
        continuations.removeAll()
        for continuation in waiting {
            continuation.resume(throwing: CancellationError())
        }
    }
}

@MainActor
private func waitForCondition(
    maxYields: Int = 500,
    condition: @MainActor () -> Bool
) async -> Bool {
    for _ in 0..<maxYields {
        if condition() { return true }
        await Task.yield()
    }
    return condition()
}

@MainActor
struct SayItBetterFlowTests {

    @Test func voiceRecordStopResultAndTryAnotherQuestion() async {
        let clock = FlowManualClock()
        let model = SayItBetterModel(fastDemo: true, clock: clock)
        let initialPrompt = model.currentPrompt.target

        model.startRecording()
        #expect(model.isRecording)
        #expect(!model.canStopRecording)

        await clock.advance(times: 3)
        let readyToStop = await waitForCondition { model.canStopRecording }
        #expect(readyToStop)

        model.stopRecording()
        #expect(model.state == .processing(step: .transcribing, skippedTranscribing: false))

        await clock.advance(times: 3)
        let finished = await waitForCondition {
            if case .result = model.state { return true }
            return false
        }
        #expect(finished)

        guard case .result(let result) = model.state else {
            Issue.record("Expected .result after voice flow")
            return
        }
        #expect(result.corrections.count == 3)
        #expect(!result.naturalVersion.isEmpty)

        model.tryAnotherQuestion()
        #expect(model.state == .idle)
        #expect(model.currentPrompt.target != initialPrompt)
    }

    @Test func typedPathShowsResultAndReturnsDone() async {
        let model = SayItBetterModel(fastDemo: true, clock: FlowImmediateClock())

        model.toggleTyping()
        #expect(model.isTypingExpanded)
        #expect(!model.canSubmitTypedText)

        let sentence = "Eilen minä menen kahvilaan ja ostan yksi kahvi."
        model.typedText = sentence
        #expect(model.canSubmitTypedText)

        model.submitTypedText()
        #expect(model.state == .processing(step: .findingBetterWays, skippedTranscribing: true))

        let finished = await waitForCondition {
            if case .result = model.state { return true }
            return false
        }
        #expect(finished)

        guard case .result(let result) = model.state else {
            Issue.record("Expected .result after typed flow")
            return
        }
        #expect(result.transcript == sentence)
        #expect(result.corrections.count == 3)

        model.done()
        #expect(model.state == .idle)
        #expect(model.typedText.isEmpty)
    }

    @Test func micDeniedOpensTypingFallback() async {
        let model = SayItBetterModel(fastDemo: true, demoMicDenied: true, clock: FlowImmediateClock())

        model.startRecording()
        #expect(model.state == .idle)
        #expect(!model.isTypingExpanded)

        model.openTypingFromMicDenied()
        #expect(model.isTypingExpanded)

        model.typedText = "Tänään sataa lunta."
        model.submitTypedText()

        let finished = await waitForCondition {
            if case .result = model.state { return true }
            return false
        }
        #expect(finished)
    }

    @Test func correctionsBuildValidFlashcardDrafts() async {
        let model = SayItBetterModel(fastDemo: true, clock: FlowImmediateClock())
        model.typedText = model.currentPrompt.transcriptSample
        model.submitTypedText()

        let finished = await waitForCondition {
            if case .result = model.state { return true }
            return false
        }
        #expect(finished)

        guard case .result(let result) = model.state else {
            Issue.record("Expected .result")
            return
        }

        let deckId = MockData.decks[0].id
        for correction in result.corrections {
            let draft = correction.makeCardDraft(
                defaultDeckId: deckId,
                exampleSentence: result.naturalVersion
            )
            #expect(draft.isValid)
            #expect(draft.front == correction.better)
            #expect(draft.example == result.naturalVersion)
            #expect(draft.deckId == deckId)
        }
    }

    @Test func languagePairSwitchesPromptsAndTranslations() {
        let model = SayItBetterModel(pair: LanguagePair(source: .en, target: .fi))
        let finnishPrompt = model.currentPrompt.target

        model.updatePair(LanguagePair(source: .fi, target: .en))
        #expect(model.pair == LanguagePair(source: .fi, target: .en))
        #expect(model.currentPrompt.target != finnishPrompt)
        #expect(model.currentPrompt.translation == finnishPrompt)
    }
}
