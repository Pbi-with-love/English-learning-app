import Foundation

/// ViewModel managing interactive word lookup, text sizing, audio playback state, and flashcard drafting.
@MainActor
@Observable
final class ReaderModel {
    let paragraph: ParagraphItem
    let paragraphTokens: [[WordToken]]

    private(set) var textSizeStep: TextSizeStep = .regular
    private(set) var selectedToken: WordToken?
    private(set) var isTranslationVisible = false
    private(set) var isPlayingAudio = false
    private(set) var audioElapsedSeconds = 14
    private(set) var isPlayingWordAudio = false

    init(paragraph: ParagraphItem) {
        self.paragraph = paragraph
        self.paragraphTokens = paragraph.paragraphs.enumerated().map { index, text in
            ParagraphTokenizer.tokenize(paragraph: text, paragraphIndex: index)
        }
    }

    var selectedGloss: WordGloss? {
        guard let selectedToken else { return nil }
        return lookupGloss(for: selectedToken.word)
    }

    var audioProgress: Double {
        guard paragraph.audioDurationSeconds > 0 else { return 0 }
        return Double(audioElapsedSeconds) / Double(paragraph.audioDurationSeconds)
    }

    var audioTimeText: String {
        "\(formatTime(audioElapsedSeconds)) / \(formatTime(paragraph.audioDurationSeconds))"
    }

    func lookupGloss(for word: String) -> WordGloss {
        let normalized = word.lowercased()
        if let entry = paragraph.glossary[normalized] {
            return entry
        }
        return WordGloss(lemma: normalized, meaning: "Meaning in context")
    }

    func selectWord(_ token: WordToken) {
        selectedToken = token
        isPlayingWordAudio = false
    }

    func cycleTextSize() {
        textSizeStep = textSizeStep.next
    }

    func toggleTranslation() {
        isTranslationVisible.toggle()
    }

    func toggleAudio() {
        isPlayingAudio.toggle()
    }

    func advanceAudioTick() {
        guard isPlayingAudio else { return }
        if audioElapsedSeconds >= paragraph.audioDurationSeconds {
            audioElapsedSeconds = 0
            isPlayingAudio = false
        } else {
            audioElapsedSeconds += 1
        }
    }

    func triggerWordAudioFeedback() {
        isPlayingWordAudio.toggle()
    }

    func makeCardDraft(defaultDeckId: String) -> CardDraft? {
        guard let selectedToken else { return nil }
        let gloss = lookupGloss(for: selectedToken.word)
        return CardDraft(
            front: selectedToken.word,
            back: gloss.meaning,
            lemma: gloss.lemma,
            example: selectedToken.sentence,
            deckId: defaultDeckId,
            createReverse: true
        )
    }

    private func formatTime(_ totalSeconds: Int) -> String {
        let clamped = max(0, totalSeconds)
        let minutes = clamped / 60
        let seconds = clamped % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
