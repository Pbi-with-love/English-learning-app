import SwiftUI

/// Full-screen roleplay dialogue player with scrollable transcript, single-turn exercise dock, and feedback sheet.
struct LessonPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var model: LessonPlayerModel
    @State private var playingAudioId: String?
    @State private var presentedVocabItem: VocabItem?

    private let onComplete: () -> Void

    private enum Metrics {
        static let avatarSize: CGFloat = 40
        static let audioButtonSize: CGFloat = 44
        static let translationButtonMinHeight: CGFloat = 44
        static let borderWidth: CGFloat = 1
        static let sheetWidth: CGFloat = 393
    }

    init(lesson: RoleplayLesson, onComplete: @escaping () -> Void) {
        self.onComplete = onComplete
        _model = State(initialValue: LessonPlayerModel(lesson: lesson))
    }

    init(model: LessonPlayerModel, onComplete: @escaping () -> Void = {}) {
        self.onComplete = onComplete
        _model = State(initialValue: model)
    }

    var body: some View {
        Group {
            if model.isComplete {
                LessonCompleteView(model: model, onComplete: onComplete)
            } else {
                playerContent
            }
        }
        .hidesTabBar()
        .navigationBarBackButtonHidden(true)
    }

    private var playerContent: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                header
                dialogueScrollView

                if let currentTurn = model.currentUserTurn {
                    exerciseDock(for: currentTurn)
                        .accessibilityHidden(model.feedback != nil)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                LinearGradient(
                    colors: [AppColors.surfaceContainerLow, AppColors.surface],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )

            if let feedback = model.feedback {
                Color.black.opacity(0.22)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .accessibilityHidden(true)

                LessonFeedbackSheet(
                    feedback: feedback,
                    onAddToFlashcards: { item in
                        presentedVocabItem = item
                    },
                    onContinue: {
                        model.continueAfterFeedback()
                    }
                )
                .transition(
                    reduceMotion
                        ? .opacity
                        : .move(edge: .bottom).combined(with: .opacity)
                )
            }
        }
        .animation(AppMotion.sheetEnter(reduceMotion: reduceMotion), value: model.feedback != nil)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("lesson.root")
        .sheet(item: $presentedVocabItem) { item in
            AddToFlashcardsSheet(
                draft: CardDraft(
                    front: item.term,
                    back: item.translation,
                    lemma: item.lemma ?? item.term,
                    example: item.example ?? model.feedback?.correctAnswer ?? "",
                    deckId: MockData.decks.first?.id ?? "",
                    createReverse: true
                ),
                decks: MockData.decks,
                pair: model.lesson.pair,
                onClose: { presentedVocabItem = nil },
                onAdd: { _ in
                    model.markVocabAdded(item.id)
                    presentedVocabItem = nil
                }
            )
            .frame(width: Metrics.sheetWidth)
        }
    }

    private var header: some View {
        VStack(spacing: 0) {
            ProgressHeader(
                onClose: { dismiss() },
                current: model.currentStepNumber,
                total: model.totalUserTurns
            )
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)

            Divider()
                .overlay(AppColors.outlineVariant.opacity(0.6))
        }
        .background(AppColors.surfaceContainerLow)
    }

    private var dialogueScrollView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: AppSpacing.lg) {
                    contextPill

                    ForEach(model.visibleMessages) { message in
                        messageRow(message)
                            .id(message.id)
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.lg)
                .padding(.bottom, AppSpacing.xl)
            }
            .onChange(of: model.visibleMessages.count) { _, _ in
                scrollToLatest(proxy: proxy)
            }
            .onChange(of: model.currentUserTurnIndex) { _, _ in
                scrollToLatest(proxy: proxy)
            }
        }
    }

    private var contextPill: some View {
        Text("\(model.lesson.subtitle) · \(model.lesson.title)")
            .font(AppTypography.labelMd)
            .foregroundStyle(AppColors.onSurfaceVariant)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.xs)
            .background(
                Capsule()
                    .fill(AppColors.surfaceContainer)
            )
            .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func messageRow(_ message: ChatMessage) -> some View {
        if message.speaker == .npc {
            npcBubble(message)
        } else {
            userBubble(message)
        }
    }

    private func npcBubble(_ message: ChatMessage) -> some View {
        let isTranslationVisible = model.revealedTranslationIds.contains(message.id)
        let isPlaying = playingAudioId == message.id

        return HStack(alignment: .top, spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(AppColors.primaryContainer)
                    .frame(width: Metrics.avatarSize, height: Metrics.avatarSize)

                Circle()
                    .stroke(AppColors.outlineVariant.opacity(0.7), lineWidth: Metrics.borderWidth)
                    .frame(width: Metrics.avatarSize, height: Metrics.avatarSize)

                Image(systemName: "cup.and.saucer.fill")
                    .font(AppTypography.titleMd)
                    .foregroundStyle(AppColors.primary)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    HStack(alignment: .top, spacing: AppSpacing.sm) {
                        Text(message.text)
                            .font(AppTypography.targetLg)
                            .foregroundStyle(AppColors.onSurface)
                            .fixedSize(horizontal: false, vertical: true)

                        Spacer(minLength: 0)

                        Button {
                            triggerMockAudio(for: message.id)
                        } label: {
                            Image(systemName: isPlaying ? "waveform" : "speaker.wave.2.fill")
                                .font(AppTypography.labelLg)
                                .foregroundStyle(AppColors.primary)
                                .frame(width: Metrics.audioButtonSize, height: Metrics.audioButtonSize)
                                .background(
                                    Circle()
                                        .fill(isPlaying ? AppColors.primaryContainer : AppColors.surfaceContainerLow)
                                )
                                .contentShape(Circle())
                                .accessibilityHidden(true)
                        }
                        .buttonStyle(TactileButtonStyle())
                        .accessibilityLabel("Replay audio")
                        .accessibilityIdentifier("lesson.audioReplay.\(message.id)")
                    }

                    if isTranslationVisible, let translation = message.translation {
                        Text(translation)
                            .font(AppTypography.bodySm)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(AppSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .fill(AppColors.surfaceContainerLowest)
                        .cardShadow()
                )
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .stroke(AppColors.outlineVariant.opacity(0.6), lineWidth: Metrics.borderWidth)
                )

                if message.translation != nil {
                    Button {
                        model.toggleTranslation(for: message.id)
                    } label: {
                        Text(isTranslationVisible ? "Hide translation" : "Show translation")
                            .font(AppTypography.labelMd)
                            .foregroundStyle(AppColors.primary)
                            .padding(.horizontal, AppSpacing.xs)
                            .frame(minHeight: Metrics.translationButtonMinHeight, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(TactileButtonStyle())
                    .accessibilityIdentifier("lesson.translationToggle.\(message.id)")
                }
            }

            Spacer(minLength: AppSpacing.xl)
        }
    }

    private func userBubble(_ message: ChatMessage) -> some View {
        HStack {
            Spacer(minLength: AppSpacing.xxl)

            Text(message.text)
                .font(AppTypography.targetLg)
                .foregroundStyle(AppColors.onPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .fill(AppColors.primary)
                        .cardShadow()
                )
        }
    }

    private func exerciseDock(for turn: RoleplayTurn) -> some View {
        let dockShape = UnevenRoundedRectangle(
            topLeadingRadius: AppRadius.xl,
            bottomLeadingRadius: 0,
            bottomTrailingRadius: 0,
            topTrailingRadius: AppRadius.xl
        )

        return VStack(alignment: .leading, spacing: AppSpacing.md) {
            RoleplayExerciseDockContent(turn: turn, model: model)

            PrimaryButton(title: "Check") {
                model.checkAnswer()
            }
            .disabled(!model.canCheck)
            .accessibilityIdentifier("lesson.checkButton")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.top, AppSpacing.md)
        .padding(.bottom, AppSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            dockShape
                .fill(AppColors.surfaceContainerLowest)
                .cardShadow()
        )
        .overlay(
            dockShape
                .stroke(AppColors.outlineVariant.opacity(0.7), lineWidth: Metrics.borderWidth)
                .padding(.bottom, -Metrics.borderWidth)
        )
        .clipShape(dockShape)
    }

    private func scrollToLatest(proxy: ScrollViewProxy) {
        guard let lastId = model.visibleMessages.last?.id else { return }
        if reduceMotion {
            proxy.scrollTo(lastId, anchor: .bottom)
        } else {
            withAnimation(AppMotion.sheetEnter(reduceMotion: false)) {
                proxy.scrollTo(lastId, anchor: .bottom)
            }
        }
    }

    private func triggerMockAudio(for messageId: String) {
        playingAudioId = messageId
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))
            if playingAudioId == messageId {
                playingAudioId = nil
            }
        }
    }
}

#Preview("Light") {
    NavigationStack {
        LessonPlayerView(lesson: RoleplayMock.buyingCoffeeLesson, onComplete: {})
    }
    .frame(width: 393, height: 852)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    NavigationStack {
        LessonPlayerView(lesson: RoleplayMock.buyingCoffeeLesson, onComplete: {})
    }
    .frame(width: 393, height: 852)
    .preferredColorScheme(.dark)
}
