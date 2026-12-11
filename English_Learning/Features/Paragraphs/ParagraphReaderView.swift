import SwiftUI

/// Interactive reading view with tap-for-meaning word tokens, audio progress bar, translation toggle, and quiz entry.
struct ParagraphReaderView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppSettings.self) private var settings

    @State private var model: ReaderModel
    @State private var isQuizPresented = false
    @State private var pendingDraft: CardDraft?
    @State private var isAddSheetPresented = false

    private let onRecordScoreAndReturn: (Int) -> Void

    private enum Metrics {
        static let controlMinSize: CGFloat = 44
        static let audioBarHeight: CGFloat = 6
        static let borderWidth: CGFloat = 1
        static let wordUnderlineHeight: CGFloat = 2
    }

    init(
        paragraph: ParagraphItem,
        onRecordScoreAndReturn: @escaping (Int) -> Void = { _ in }
    ) {
        self.init(model: ReaderModel(paragraph: paragraph), onRecordScoreAndReturn: onRecordScoreAndReturn)
    }

    init(
        model: ReaderModel,
        onRecordScoreAndReturn: @escaping (Int) -> Void = { _ in }
    ) {
        _model = State(initialValue: model)
        self.onRecordScoreAndReturn = onRecordScoreAndReturn
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar

            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    metaRow

                    Text(model.paragraph.targetTitle)
                        .font(AppTypography.displayLgMobile)
                        .foregroundStyle(AppColors.onSurface)

                    paragraphBody

                    if let selected = model.selectedToken, let gloss = model.selectedGloss {
                        wordMeaningPanel(token: selected, gloss: gloss)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }

                    translationSection
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.lg)
            }

            bottomQuizFooter
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.surface)
        .hidesTabBar()
        .navigationBarBackButtonHidden(true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("reader.root")
        .task(id: model.isPlayingAudio) {
            guard model.isPlayingAudio else { return }
            while !Task.isCancelled && model.isPlayingAudio {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { break }
                model.advanceAudioTick()
            }
        }
        .sheet(isPresented: $isAddSheetPresented) {
            AddToFlashcardsSheet(
                draft: pendingDraft ?? MockData.sampleDraft,
                decks: MockData.decks,
                pair: settings.pair,
                onClose: { isAddSheetPresented = false },
                onAdd: { _ in isAddSheetPresented = false }
            )
        }
        .navigationDestination(isPresented: $isQuizPresented) {
            ParagraphQuizView(
                paragraph: model.paragraph,
                onClose: { isQuizPresented = false },
                onBackToTexts: { score in
                    onRecordScoreAndReturn(score)
                }
            )
        }
    }

    private var topBar: some View {
        VStack(spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.sm) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: "chevron.left")
                            .font(AppTypography.labelLg)
                            .accessibilityHidden(true)

                        Text("Read")
                            .font(AppTypography.labelLg)
                    }
                    .foregroundStyle(AppColors.primary)
                    .frame(minWidth: Metrics.controlMinSize, minHeight: Metrics.controlMinSize, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityLabel("Back to reading list")
                .accessibilityIdentifier("reader.backButton")

                Spacer()

                HStack(spacing: AppSpacing.sm) {
                    Chip(text: model.paragraph.level.code, style: .level)

                    Button {
                        model.cycleTextSize()
                    } label: {
                        Text("Aa")
                            .font(AppTypography.labelMd)
                            .foregroundStyle(AppColors.onSurface)
                            .frame(minWidth: Metrics.controlMinSize, minHeight: Metrics.controlMinSize)
                            .background(
                                Circle()
                                    .fill(AppColors.surfaceContainerLowest)
                            )
                            .overlay(
                                Circle()
                                    .stroke(AppColors.outlineVariant.opacity(0.7), lineWidth: Metrics.borderWidth)
                            )
                            .contentShape(Circle())
                    }
                    .buttonStyle(TactileButtonStyle())
                    .accessibilityLabel("Text size")
                    .accessibilityValue(model.textSizeStep.accessibilityLabel)
                    .accessibilityIdentifier("reader.textSizeButton")

                    Button {
                        model.toggleAudio()
                    } label: {
                        Image(systemName: model.isPlayingAudio ? "pause.fill" : "play.fill")
                            .font(AppTypography.titleMd)
                            .foregroundStyle(AppColors.onPrimary)
                            .frame(width: Metrics.controlMinSize, height: Metrics.controlMinSize)
                            .background(
                                Circle()
                                    .fill(AppColors.primary)
                            )
                            .contentShape(Circle())
                    }
                    .buttonStyle(TactileButtonStyle())
                    .accessibilityLabel(model.isPlayingAudio ? "Pause paragraph audio" : "Play paragraph audio")
                    .accessibilityIdentifier("reader.audioPlayButton")
                }
            }

            HStack(spacing: AppSpacing.sm) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(AppColors.surfaceContainerHighest)

                        Capsule()
                            .fill(AppColors.primary)
                            .frame(width: max(0, geometry.size.width * model.audioProgress))
                    }
                }
                .frame(height: Metrics.audioBarHeight)
                .accessibilityHidden(true)

                Text(model.audioTimeText)
                    .font(AppTypography.monoSm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
        .background(AppColors.surfaceContainerLow)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(AppColors.outlineVariant.opacity(0.6))
                .frame(height: Metrics.borderWidth)
        }
    }

    private var metaRow: some View {
        HStack(spacing: AppSpacing.sm) {
            TopicBadge(topic: model.paragraph.topic)

            Text("Tap any word for meaning")
                .font(AppTypography.bodySm)
                .foregroundStyle(AppColors.onSurfaceVariant)
        }
    }

    private var paragraphBody: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            ForEach(Array(model.paragraphTokens.enumerated()), id: \.offset) { _, tokens in
                WordFlowLayout {
                    ForEach(tokens) { token in
                        wordItemView(for: token)
                    }
                }
            }
        }
    }

    private func wordItemView(for token: WordToken) -> some View {
        let isSelected = model.selectedToken == token
        let font = model.textSizeStep.readingFont

        return HStack(spacing: 0) {
            if !token.leadingPunctuation.isEmpty {
                Text(token.leadingPunctuation)
                    .font(font)
                    .foregroundStyle(AppColors.onSurface)
            }

            Button {
                withAnimation(AppMotion.sheetEnter(reduceMotion: reduceMotion)) {
                    model.selectWord(token)
                }
            } label: {
                Text(token.word)
                    .font(font)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundStyle(isSelected ? AppColors.nordicTeal : AppColors.onSurface)
                    .padding(.horizontal, isSelected ? AppSpacing.xs : 0)
                    .padding(.vertical, AppSpacing.xs)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: AppRadius.sm)
                                .fill(AppColors.tealTint)
                        }
                    }
                    .overlay(alignment: .bottom) {
                        if isSelected {
                            Rectangle()
                                .fill(AppColors.nordicTeal)
                                .frame(height: Metrics.wordUnderlineHeight)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm))
                    .frame(minHeight: Metrics.controlMinSize)
                    .contentShape(Rectangle())
            }
            .buttonStyle(TactileButtonStyle())
            .accessibilityLabel(token.word)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityIdentifier("reader.word.\(token.word.lowercased())")

            if !token.trailingPunctuation.isEmpty {
                Text(token.trailingPunctuation)
                    .font(font)
                    .foregroundStyle(AppColors.onSurface)
            }
        }
    }

    private func wordMeaningPanel(token: WordToken, gloss: WordGloss) -> some View {
        CardContainer(padding: AppSpacing.md) {
            HStack(spacing: AppSpacing.md) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    HStack(alignment: .firstTextBaseline, spacing: AppSpacing.sm) {
                        Text(token.word)
                            .font(AppTypography.targetLg)
                            .foregroundStyle(AppColors.onSurface)

                        Text("base: \(gloss.lemma)")
                            .font(AppTypography.monoSm)
                            .foregroundStyle(AppColors.primary)
                            .accessibilityIdentifier("reader.wordPanel.lemma")
                    }

                    Text(gloss.meaning)
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }

                Spacer(minLength: AppSpacing.xs)

                HStack(spacing: AppSpacing.sm) {
                    IconButton(
                        systemImage: model.isPlayingWordAudio ? "speaker.wave.3.fill" : "speaker.wave.2.fill",
                        accessibilityLabel: "Listen to word"
                    ) {
                        model.triggerWordAudioFeedback()
                    }
                    .accessibilityIdentifier("reader.wordPanel.listenButton")

                    Button {
                        let defaultDeckId = MockData.decks.first?.id ?? "deck-store"
                        pendingDraft = model.makeCardDraft(defaultDeckId: defaultDeckId)
                        isAddSheetPresented = true
                    } label: {
                        HStack(spacing: AppSpacing.xs) {
                            Image(systemName: "plus")
                                .font(AppTypography.labelMd)
                                .accessibilityHidden(true)

                            Text("Cards")
                                .font(AppTypography.labelMd)
                                .lineLimit(1)
                        }
                        .foregroundStyle(AppColors.nordicTeal)
                        .padding(.horizontal, AppSpacing.md)
                        .frame(minHeight: Metrics.controlMinSize)
                        .background(
                            Capsule()
                                .fill(AppColors.tealTint)
                        )
                        .contentShape(Capsule())
                    }
                    .buttonStyle(TactileButtonStyle())
                    .accessibilityLabel("Add \(token.word) to flashcards")
                    .accessibilityIdentifier("reader.wordPanel.addCardsButton")
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("reader.wordPanel")
    }

    private var translationSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Rectangle()
                .fill(AppColors.outlineVariant.opacity(0.5))
                .frame(height: Metrics.borderWidth)

            Button {
                withAnimation(AppMotion.tapFeedback(reduceMotion: reduceMotion)) {
                    model.toggleTranslation()
                }
            } label: {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "translate")
                        .font(AppTypography.labelMd)
                        .accessibilityHidden(true)

                    Text(model.isTranslationVisible ? "Hide translation" : "Show translation")
                        .font(AppTypography.labelMd)
                }
                .foregroundStyle(AppColors.primary)
                .frame(minHeight: Metrics.controlMinSize, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(TactileButtonStyle())
            .accessibilityIdentifier("reader.translationToggle")

            if model.isTranslationVisible {
                Text(model.paragraph.fullTranslation)
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("reader.fullTranslation")
            }
        }
    }

    private var bottomQuizFooter: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(AppColors.outlineVariant.opacity(0.5))
                .frame(height: Metrics.borderWidth)

            PrimaryButton(title: "Take the quiz (\(model.paragraph.questions.count) questions)") {
                isQuizPresented = true
            }
            .accessibilityIdentifier("reader.takeQuizButton")
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.sm)
            .padding(.bottom, AppSpacing.lg)
        }
        .background(AppColors.surfaceContainerLow)
    }
}

#Preview("Light") {
    NavigationStack {
        ParagraphReaderView(paragraph: ParagraphMockData.paragraphs[0])
    }
    .environment(AppSettings())
    .frame(width: 393, height: 852)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    NavigationStack {
        ParagraphReaderView(paragraph: ParagraphMockData.paragraphs[0])
    }
    .environment(AppSettings())
    .frame(width: 393, height: 852)
    .preferredColorScheme(.dark)
}
