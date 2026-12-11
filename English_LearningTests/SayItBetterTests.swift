import Foundation
import Testing
@testable import English_Learning

/// Deterministic clock for testing recording ticks, 60s auto-stop, and processing steps.
private actor ManualSayItBetterClock: SayItBetterClock {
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
                let next = continuations.removeFirst()
                next.resume()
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

private struct ImmediateSayItBetterClock: SayItBetterClock {
    func sleep(for duration: Duration) async throws {
        try Task.checkCancellation()
        await Task.yield()
    }
}

@MainActor
private func waitUntil(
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
struct SayItBetterTests {

    @Test func recordStopProcessingResultTransitions() async {
        let clock = ManualSayItBetterClock()
        let model = SayItBetterModel(clock: clock)

        #expect(model.state == .idle)

        model.startRecording()
        #expect(model.state == .recording(elapsedSeconds: 0))
        #expect(model.canStopRecording == false)

        await clock.advance(times: 3)
        let reachedThree = await waitUntil { model.state == .recording(elapsedSeconds: 3) }
        #expect(reachedThree)
        #expect(model.canStopRecording == true)

        model.stopRecording()
        #expect(model.state == .processing(step: .transcribing, skippedTranscribing: false))

        await clock.advance(times: 1)
        let reachedFinding = await waitUntil {
            model.state == .processing(step: .findingBetterWays, skippedTranscribing: false)
        }
        #expect(reachedFinding)

        await clock.advance(times: 1)
        let reachedAudio = await waitUntil {
            model.state == .processing(step: .preparingAudio, skippedTranscribing: false)
        }
        #expect(reachedAudio)

        await clock.advance(times: 1)
        let reachedResult = await waitUntil {
            if case .result = model.state { return true }
            return false
        }
        #expect(reachedResult)

        if case .result(let result) = model.state {
            #expect(!result.naturalVersion.isEmpty)
            #expect(result.corrections.count == 3)
        } else {
            Issue.record("Expected .result state")
        }
    }

    @Test func stopDisabledBeforeThreeSeconds() async {
        let clock = ManualSayItBetterClock()
        let model = SayItBetterModel(clock: clock)

        model.startRecording()
        #expect(model.canStopRecording == false)
        model.stopRecording()
        #expect(model.state == .recording(elapsedSeconds: 0))

        await clock.advance(times: 2)
        let reachedTwo = await waitUntil { model.state == .recording(elapsedSeconds: 2) }
        #expect(reachedTwo)
        #expect(model.canStopRecording == false)

        model.stopRecording()
        #expect(model.state == .recording(elapsedSeconds: 2))

        await clock.advance(times: 1)
        let reachedThree = await waitUntil { model.state == .recording(elapsedSeconds: 3) }
        #expect(reachedThree)
        #expect(model.canStopRecording == true)

        model.stopRecording()
        #expect(model.state == .processing(step: .transcribing, skippedTranscribing: false))

        model.cancel()
    }

    @Test func autoStopsAtSixtySecondsWithInjectedClock() async {
        let clock = ManualSayItBetterClock()
        let model = SayItBetterModel(clock: clock)

        model.startRecording()
        await clock.advance(times: 60)

        let enteredProcessing = await waitUntil {
            model.state == .processing(step: .transcribing, skippedTranscribing: false)
        }
        #expect(enteredProcessing)

        model.cancel()
    }

    @Test func typedPathSkipsTranscribing() async {
        let clock = ManualSayItBetterClock()
        let model = SayItBetterModel(clock: clock)

        model.typedText = "Eilen minä menen kahvilaan ja ostan yksi kahvi."
        #expect(model.canSubmitTypedText == true)

        model.submitTypedText()
        #expect(model.state == .processing(step: .findingBetterWays, skippedTranscribing: true))

        await clock.advance(times: 1)
        let reachedAudio = await waitUntil {
            model.state == .processing(step: .preparingAudio, skippedTranscribing: true)
        }
        #expect(reachedAudio)

        await clock.advance(times: 1)
        let reachedResult = await waitUntil {
            if case .result = model.state { return true }
            return false
        }
        #expect(reachedResult)
    }

    @Test func getFeedbackDisabledWhileTextIsEmpty() {
        let model = SayItBetterModel(clock: ImmediateSayItBetterClock())

        model.typedText = ""
        #expect(model.canSubmitTypedText == false)
        model.submitTypedText()
        #expect(model.state == .idle)

        model.typedText = "   \n  "
        #expect(model.canSubmitTypedText == false)
        model.submitTypedText()
        #expect(model.state == .idle)
    }

    @Test func cancelDuringProcessingReturnsToIdle() async {
        let clock = ManualSayItBetterClock()
        let model = SayItBetterModel(clock: clock)

        model.typedText = "Eilen kävin kahvilassa."
        model.submitTypedText()
        #expect(model.state == .processing(step: .findingBetterWays, skippedTranscribing: true))

        model.cancel()
        #expect(model.state == .idle)
    }

    @Test func failAndRetryTransitions() async {
        let clock = ImmediateSayItBetterClock()
        let model = SayItBetterModel(demoFail: true, clock: clock)

        model.typedText = "Eilen menen kahvilaan."
        model.submitTypedText()

        let reachedFailed = await waitUntil {
            if case .failed = model.state { return true }
            return false
        }
        #expect(reachedFailed)

        model.demoFail = false
        model.retry()

        let reachedResult = await waitUntil {
            if case .result = model.state { return true }
            return false
        }
        #expect(reachedResult)
    }

    @Test func responseDecodesAgentsJSONShape() throws {
        let json = """
        {
          "natural_version": "Eilen kävin kahvilassa ja ostin yhden kahvin.",
          "corrections": [
            { "original": "menen", "better": "kävin", "explanation": "Use past tense when talking about yesterday." },
            { "original": "kahvilaan", "better": "kahvilassa", "explanation": "With käydä, use the -ssa ending." },
            { "original": "yksi kahvi", "better": "yhden kahvin", "explanation": "Completed purchase takes the -n object case." }
          ]
        }
        """
        let data = Data(json.utf8)
        let decoded = try JSONDecoder().decode(SayItBetterResponse.self, from: data)
        #expect(decoded.naturalVersion == "Eilen kävin kahvilassa ja ostin yhden kahvin.")
        #expect(decoded.corrections.count == 3)
        #expect(decoded.corrections[0].original == "menen")
        #expect(decoded.corrections[0].better == "kävin")
    }
}
