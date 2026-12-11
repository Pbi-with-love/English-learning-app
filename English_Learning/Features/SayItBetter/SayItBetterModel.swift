import Foundation
import Observation

/// Abstraction over async sleeping so recording ticks and processing timers are deterministic in tests.
protocol SayItBetterClock: Sendable {
    func sleep(for duration: Duration) async throws
}

/// Production clock backed by `Task.sleep`.
struct SystemSayItBetterClock: SayItBetterClock {
    func sleep(for duration: Duration) async throws {
        try await Task.sleep(for: duration)
    }
}

/// Ordered steps shown while polishing a spoken or typed response.
enum SayItBetterProcessingStep: Int, CaseIterable, Hashable, Sendable {
    case transcribing
    case findingBetterWays
    case preparingAudio

    var title: String {
        switch self {
        case .transcribing:
            "Transcribing your speech…"
        case .findingBetterWays:
            "Finding better ways to say it…"
        case .preparingAudio:
            "Preparing audio…"
        }
    }

    var systemImage: String {
        switch self {
        case .transcribing:
            "waveform"
        case .findingBetterWays:
            "sparkles"
        case .preparingAudio:
            "speaker.wave.2"
        }
    }
}

/// A single prompt with sample transcript and feedback for the UI-only demo.
struct SayItBetterPrompt: Hashable, Identifiable, Sendable {
    let id: String
    let target: String
    let translation: String
    let transcriptSample: String
    let response: SayItBetterResponse
}

/// A single learner correction matching AGENTS.md §7.
struct SayItBetterCorrection: Codable, Hashable, Identifiable, Sendable {
    let original: String
    let better: String
    let explanation: String
    let lemma: String?
    let meaning: String?

    var id: String {
        "\(original)|\(better)"
    }

    init(
        original: String,
        better: String,
        explanation: String,
        lemma: String? = nil,
        meaning: String? = nil
    ) {
        self.original = original
        self.better = better
        self.explanation = explanation
        self.lemma = lemma
        self.meaning = meaning
    }

    /// Creates a prefilled flashcard draft for `AddToFlashcardsSheet`.
    func makeCardDraft(defaultDeckId: String, exampleSentence: String) -> CardDraft {
        CardDraft(
            front: better,
            back: meaning ?? explanation,
            lemma: lemma ?? better,
            example: exampleSentence,
            deckId: defaultDeckId,
            createReverse: true
        )
    }
}

/// Structured LLM feedback payload matching AGENTS.md §7 (`natural_version`, `corrections`).
struct SayItBetterResponse: Codable, Hashable, Sendable {
    let naturalVersion: String
    let corrections: [SayItBetterCorrection]

    enum CodingKeys: String, CodingKey {
        case naturalVersion = "natural_version"
        case corrections
    }
}

/// Complete feedback payload rendered on `SayItBetterResultView`.
struct SayItBetterResult: Hashable, Sendable {
    let prompt: SayItBetterPrompt
    let transcript: String
    let response: SayItBetterResponse

    var naturalVersion: String {
        response.naturalVersion
    }

    var corrections: [SayItBetterCorrection] {
        response.corrections
    }
}

/// State machine driving the Say it better flow.
enum SayItBetterState: Equatable, Sendable {
    case idle
    case recording(elapsedSeconds: Int)
    case processing(step: SayItBetterProcessingStep, skippedTranscribing: Bool)
    case result(SayItBetterResult)
    case failed(String)
}

/// Observable view model managing prompts, recording timer, simulated processing, and error states.
@MainActor
@Observable
final class SayItBetterModel {
    static let minimumRecordingSeconds = 3
    static let maximumRecordingSeconds = 60

    private(set) var state: SayItBetterState = .idle
    private(set) var pair: LanguagePair
    private(set) var currentPromptIndex: Int = 0

    var typedText: String = ""
    var isTranslationVisible: Bool = true
    var isTypingExpanded: Bool = false
    var isMicPermissionDenied: Bool
    var demoFail: Bool
    var fastDemo: Bool
    var holdProcessing: Bool

    private let clock: any SayItBetterClock
    private var activeTask: Task<Void, Never>?
    private var lastSubmissionWasTyped: Bool = false
    private var lastSubmittedTranscript: String = ""

    init(
        pair: LanguagePair = MockData.defaultPair,
        fastDemo: Bool = false,
        demoMicDenied: Bool = false,
        demoFail: Bool = false,
        holdProcessing: Bool = false,
        clock: any SayItBetterClock = SystemSayItBetterClock()
    ) {
        self.pair = pair
        self.fastDemo = fastDemo
        self.isMicPermissionDenied = demoMicDenied
        self.demoFail = demoFail
        self.holdProcessing = holdProcessing
        self.clock = clock
    }

    var prompts: [SayItBetterPrompt] {
        Self.mockPrompts(for: pair)
    }

    var currentPrompt: SayItBetterPrompt {
        let list = prompts
        guard !list.isEmpty else {
            return Self.finnishPrompts[0]
        }
        return list[currentPromptIndex % list.count]
    }

    var isRecording: Bool {
        if case .recording = state { return true }
        return false
    }

    var recordedSeconds: Int {
        if case .recording(let seconds) = state { return seconds }
        return 0
    }

    var canStopRecording: Bool {
        if case .recording(let elapsed) = state {
            return elapsed >= Self.minimumRecordingSeconds
        }
        return false
    }

    var canSubmitTypedText: Bool {
        !typedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func updatePair(_ newPair: LanguagePair) {
        guard newPair != pair else { return }
        pair = newPair
        currentPromptIndex = 0
        typedText = ""
        if case .idle = state {
            return
        }
        cancel()
    }

    func toggleTranslation() {
        isTranslationVisible.toggle()
    }

    func toggleTyping() {
        isTypingExpanded.toggle()
    }

    func openTypingFromMicDenied() {
        isTypingExpanded = true
    }

    func startRecording() {
        guard !isMicPermissionDenied else { return }
        let previousTask = activeTask
        previousTask?.cancel()
        lastSubmissionWasTyped = false
        lastSubmittedTranscript = currentPrompt.transcriptSample
        state = .recording(elapsedSeconds: 0)

        let tickDuration: Duration = fastDemo ? .milliseconds(150) : .seconds(1)
        let sampleTranscript = currentPrompt.transcriptSample

        activeTask = Task { [weak self] in
            await previousTask?.value
            guard let self, !Task.isCancelled else { return }
            do {
                for elapsed in 1...Self.maximumRecordingSeconds {
                    try await clock.sleep(for: tickDuration)
                    guard !Task.isCancelled else { return }

                    if elapsed < Self.maximumRecordingSeconds {
                        state = .recording(elapsedSeconds: elapsed)
                        await Task.yield()
                        guard !Task.isCancelled else { return }
                    } else {
                        state = .processing(step: .transcribing, skippedTranscribing: false)
                        await runProcessingSteps(
                            startingAt: .transcribing,
                            skippedTranscribing: false,
                            transcript: sampleTranscript
                        )
                    }
                }
            } catch {
                // Cancellation stops the timer cleanly.
            }
        }
    }

    func stopRecording() {
        guard canStopRecording else { return }
        lastSubmissionWasTyped = false
        lastSubmittedTranscript = currentPrompt.transcriptSample
        beginProcessing(skippedTranscribing: false, transcript: currentPrompt.transcriptSample)
    }

    func submitTypedText() {
        guard canSubmitTypedText else { return }
        let trimmed = typedText.trimmingCharacters(in: .whitespacesAndNewlines)
        lastSubmissionWasTyped = true
        lastSubmittedTranscript = trimmed
        beginProcessing(skippedTranscribing: true, transcript: trimmed)
    }

    func cancel() {
        activeTask?.cancel()
        activeTask = nil
        state = .idle
    }

    func retry() {
        let transcript = lastSubmittedTranscript.isEmpty
            ? currentPrompt.transcriptSample
            : lastSubmittedTranscript
        beginProcessing(skippedTranscribing: lastSubmissionWasTyped, transcript: transcript)
    }

    func nextPrompt() {
        activeTask?.cancel()
        activeTask = nil
        let count = max(1, prompts.count)
        currentPromptIndex = (currentPromptIndex + 1) % count
        typedText = ""
        state = .idle
    }

    func tryAnotherQuestion() {
        nextPrompt()
    }

    func done() {
        activeTask?.cancel()
        activeTask = nil
        typedText = ""
        state = .idle
    }

    static func formatDuration(_ seconds: Int) -> String {
        let clamped = max(0, seconds)
        let minutes = clamped / 60
        let remainder = clamped % 60
        return "\(minutes):\(String(format: "%02d", remainder))"
    }

    // MARK: - Private Processing

    private func beginProcessing(skippedTranscribing: Bool, transcript: String) {
        let previousTask = activeTask
        previousTask?.cancel()
        let initialStep: SayItBetterProcessingStep = skippedTranscribing
            ? .findingBetterWays
            : .transcribing
        state = .processing(step: initialStep, skippedTranscribing: skippedTranscribing)

        activeTask = Task { [weak self] in
            await previousTask?.value
            guard let self, !Task.isCancelled else { return }
            await runProcessingSteps(
                startingAt: initialStep,
                skippedTranscribing: skippedTranscribing,
                transcript: transcript
            )
        }
    }

    private func runProcessingSteps(
        startingAt initialStep: SayItBetterProcessingStep,
        skippedTranscribing: Bool,
        transcript: String
    ) async {
        let stepDuration: Duration = fastDemo ? .zero : .milliseconds(800)

        do {
            if initialStep == .transcribing {
                try await clock.sleep(for: stepDuration)
                guard !Task.isCancelled else { return }
                state = .processing(step: .findingBetterWays, skippedTranscribing: skippedTranscribing)
            }

            if holdProcessing {
                return
            }

            try await clock.sleep(for: stepDuration)
            guard !Task.isCancelled else { return }
            state = .processing(step: .preparingAudio, skippedTranscribing: skippedTranscribing)

            try await clock.sleep(for: stepDuration)
            guard !Task.isCancelled else { return }

            if demoFail {
                state = .failed("We couldn't polish your response right now. Please check your connection and try again.")
            } else {
                let result = SayItBetterResult(
                    prompt: currentPrompt,
                    transcript: transcript,
                    response: currentPrompt.response
                )
                state = .result(result)
            }
        } catch {
            // Cancellation leaves state managed by the caller (cancel/done/nextPrompt).
        }
    }

    // MARK: - Language-Pair Mock Content

    private static func mockPrompts(for pair: LanguagePair) -> [SayItBetterPrompt] {
        switch pair.target {
        case .fi:
            finnishPrompts
        case .en:
            englishPrompts
        }
    }

    private static let finnishPrompts: [SayItBetterPrompt] = [
        SayItBetterPrompt(
            id: "fi-yesterday",
            target: "Mitä teit eilen?",
            translation: "What did you do yesterday?",
            transcriptSample: "Eilen minä menen kahvilaan ja ostan yksi kahvi.",
            response: SayItBetterResponse(
                naturalVersion: "Eilen kävin kahvilassa ja ostin yhden kahvin.",
                corrections: [
                    SayItBetterCorrection(
                        original: "menen",
                        better: "kävin",
                        explanation: "Use past tense when talking about yesterday (eilen).",
                        lemma: "käydä",
                        meaning: "went / visited"
                    ),
                    SayItBetterCorrection(
                        original: "kahvilaan",
                        better: "kahvilassa",
                        explanation: "With käydä (\"to visit\"), use the -ssa ending for the place.",
                        lemma: "kahvila",
                        meaning: "at a café"
                    ),
                    SayItBetterCorrection(
                        original: "yksi kahvi",
                        better: "yhden kahvin",
                        explanation: "Completed purchase takes the -n object case.",
                        lemma: "kahvi",
                        meaning: "one coffee (object)"
                    )
                ]
            )
        ),
        SayItBetterPrompt(
            id: "fi-weather",
            target: "Millainen sää on tänään?",
            translation: "What is the weather like today?",
            transcriptSample: "Tänään on tosi kylmä ja ulos tuulee paljon.",
            response: SayItBetterResponse(
                naturalVersion: "Tänään on tosi kylmä, ja ulkona tuulee paljon.",
                corrections: [
                    SayItBetterCorrection(
                        original: "ulos",
                        better: "ulkona",
                        explanation: "Use ulkona for location (\"outside\"), not ulos (\"to outside\").",
                        lemma: "ulkona",
                        meaning: "outside (location)"
                    ),
                    SayItBetterCorrection(
                        original: "kylmä ja",
                        better: "kylmä, ja",
                        explanation: "In Finnish, place a comma before ja when joining two full clauses.",
                        lemma: "kylmä",
                        meaning: "cold"
                    ),
                    SayItBetterCorrection(
                        original: "tosi kylmä",
                        better: "oikein kylmä",
                        explanation: "Oikein sounds slightly softer and very natural in everyday speech.",
                        lemma: "oikein",
                        meaning: "really / quite"
                    )
                ]
            )
        ),
        SayItBetterPrompt(
            id: "fi-weekend",
            target: "Mitä haluaisit tehdä viikonloppuna?",
            translation: "What would you like to do on the weekend?",
            transcriptSample: "Viikonloppuna minä haluan mennä sauna ja tavata minun ystävät.",
            response: SayItBetterResponse(
                naturalVersion: "Viikonloppuna haluaisin mennä saunaan ja tavata ystäviäni.",
                corrections: [
                    SayItBetterCorrection(
                        original: "haluan",
                        better: "haluaisin",
                        explanation: "Use the conditional -isi- form to answer \"would like\" politely.",
                        lemma: "haluta",
                        meaning: "I would like"
                    ),
                    SayItBetterCorrection(
                        original: "mennä sauna",
                        better: "mennä saunaan",
                        explanation: "Going into the sauna uses the illative (-an) direction ending.",
                        lemma: "sauna",
                        meaning: "into the sauna"
                    ),
                    SayItBetterCorrection(
                        original: "minun ystävät",
                        better: "ystäviäni",
                        explanation: "Use partitive plural with the -ni suffix instead of minun + nominative.",
                        lemma: "ystävä",
                        meaning: "my friends (partitive)"
                    )
                ]
            )
        )
    ]

    private static let englishPrompts: [SayItBetterPrompt] = [
        SayItBetterPrompt(
            id: "en-yesterday",
            target: "What did you do yesterday?",
            translation: "Mitä teit eilen?",
            transcriptSample: "Yesterday I go to a café and buyed one coffee.",
            response: SayItBetterResponse(
                naturalVersion: "Yesterday I went to a café and bought a coffee.",
                corrections: [
                    SayItBetterCorrection(
                        original: "go",
                        better: "went",
                        explanation: "Use the irregular past tense \"went\" when talking about yesterday.",
                        lemma: "go",
                        meaning: "mennä (imperfekti)"
                    ),
                    SayItBetterCorrection(
                        original: "buyed",
                        better: "bought",
                        explanation: "\"Buy\" is irregular in the past tense: \"bought\".",
                        lemma: "buy",
                        meaning: "ostaa (imperfekti)"
                    ),
                    SayItBetterCorrection(
                        original: "one coffee",
                        better: "a coffee",
                        explanation: "Use \"a\" instead of \"one\" when ordering casually.",
                        lemma: "coffee",
                        meaning: "kahvi"
                    )
                ]
            )
        ),
        SayItBetterPrompt(
            id: "en-weather",
            target: "What is the weather like today?",
            translation: "Millainen sää on tänään?",
            transcriptSample: "Today it is very wind and little bit cold outside.",
            response: SayItBetterResponse(
                naturalVersion: "Today it is very windy and a little bit cold outside.",
                corrections: [
                    SayItBetterCorrection(
                        original: "wind",
                        better: "windy",
                        explanation: "Use the adjective \"windy\" after \"it is\" to describe the weather.",
                        lemma: "windy",
                        meaning: "tuulinen"
                    ),
                    SayItBetterCorrection(
                        original: "little bit",
                        better: "a little bit",
                        explanation: "Keep the article \"a\" in the everyday phrase \"a little bit\".",
                        lemma: "a little bit",
                        meaning: "vähän"
                    ),
                    SayItBetterCorrection(
                        original: "it is",
                        better: "it's",
                        explanation: "Contractions like \"it's\" sound warmer in spoken English.",
                        lemma: "it's",
                        meaning: "se on"
                    )
                ]
            )
        ),
        SayItBetterPrompt(
            id: "en-weekend",
            target: "What would you like to do this weekend?",
            translation: "Mitä haluaisit tehdä viikonloppuna?",
            transcriptSample: "On weekend I like to go to sauna and meet my friends.",
            response: SayItBetterResponse(
                naturalVersion: "This weekend I would like to go to the sauna and meet my friends.",
                corrections: [
                    SayItBetterCorrection(
                        original: "On weekend",
                        better: "This weekend",
                        explanation: "Say \"this weekend\" or \"on the weekend\" in natural English.",
                        lemma: "weekend",
                        meaning: "viikonloppu"
                    ),
                    SayItBetterCorrection(
                        original: "I like to",
                        better: "I would like to",
                        explanation: "Use \"would like to\" to express a wish or plan.",
                        lemma: "would like",
                        meaning: "haluaisin"
                    ),
                    SayItBetterCorrection(
                        original: "to sauna",
                        better: "to the sauna",
                        explanation: "Add \"the\" before \"sauna\" when talking about going there.",
                        lemma: "sauna",
                        meaning: "saunaan"
                    )
                ]
            )
        )
    ]
}
