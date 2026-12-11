import SwiftUI

/// Full-screen feedback screen comparing the learner's phrasing, a natural version, and 3 corrections.
struct SayItBetterResultView: View {
    let result: SayItBetterResult
    let pair: LanguagePair
    let onTryAnother: () -> Void
    let onDone: () -> Void

    @State private var selectedCorrection: SayItBetterCorrection?
    @State private var activePlayback: PlaybackMode?

    private enum PlaybackMode {
        case normal
        case slowly
    }

    private enum Metrics {
        static let buttonMinHeight: CGFloat = 44
        static let successBorderWidth: CGFloat = 2
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.md)
                .background(AppColors.surfaceContainerLow)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(AppColors.outlineVariant.opacity(0.6))
                        .frame(height: 1)
                }

            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    whatYouSaidCard
                    naturalWayCard
                    correctionsSection
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.lg)
            }

            bottomActions
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.sm)
                .padding(.bottom, AppSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [AppColors.surfaceContainerLow, AppColors.surface],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("speak.result")
        .sheet(item: $selectedCorrection) { correction in
            AddToFlashcardsSheet(
                draft: correction.makeCardDraft(
                    defaultDeckId: MockData.decks.first?.id ?? "deck-store",
                    exampleSentence: result.naturalVersion
                ),
                decks: MockData.decks,
                pair: pair,
                onClose: { selectedCorrection = nil },
                onAdd: { _ in selectedCorrection = nil }
            )
        }
    }

    private var header: some View {
        HStack(spacing: AppSpacing.sm) {
            Text("Feedback")
                .font(AppTypography.headlineMd)
                .foregroundStyle(AppColors.onSurface)

            Chip(text: "Demo", style: .warning)

            Spacer(minLength: AppSpacing.sm)

            Text(result.prompt.target)
                .font(AppTypography.bodySm)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }

    private var whatYouSaidCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "quote.bubble")
                        .font(AppTypography.labelMd)
                        .accessibilityHidden(true)

                    Text("What you said")
                        .font(AppTypography.labelMd)
                }
                .foregroundStyle(AppColors.onSurfaceVariant)

                Text(
                    highlightedText(
                        result.transcript,
                        phrases: result.corrections.map(\.original),
                        foreground: AppColors.onErrorContainer,
                        background: AppColors.errorContainer,
                        underline: true
                    )
                )
                .font(AppTypography.bodyLg)
                .foregroundStyle(AppColors.onSurface)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var naturalWayCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "sparkles")
                    .font(AppTypography.labelMd)
                    .accessibilityHidden(true)

                Text("A more natural way")
                    .font(AppTypography.labelMd)
            }
            .foregroundStyle(AppColors.success)

            Text(
                highlightedText(
                    result.naturalVersion,
                    phrases: result.corrections.map(\.better),
                    foreground: AppColors.onSuccessContainer,
                    background: AppColors.successContainer,
                    underline: false
                )
            )
            .font(AppTypography.targetLg)
            .foregroundStyle(AppColors.onSurface)
            .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: AppSpacing.sm) {
                Button {
                    activePlayback = activePlayback == .normal ? nil : .normal
                } label: {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: activePlayback == .normal ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                            .font(AppTypography.labelMd)
                            .accessibilityHidden(true)

                        Text(activePlayback == .normal ? "Playing…" : "Play audio")
                            .font(AppTypography.labelMd)
                            .lineLimit(1)
                    }
                    .foregroundStyle(AppColors.onPrimary)
                    .padding(.horizontal, AppSpacing.md)
                    .frame(maxWidth: .infinity, minHeight: Metrics.buttonMinHeight)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(AppColors.primary)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityIdentifier("speak.playAudio")

                Button {
                    activePlayback = activePlayback == .slowly ? nil : .slowly
                } label: {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: "tortoise.fill")
                            .font(AppTypography.labelMd)
                            .accessibilityHidden(true)

                        Text(activePlayback == .slowly ? "Playing…" : "Slowly")
                            .font(AppTypography.labelMd)
                            .lineLimit(1)
                    }
                    .foregroundStyle(AppColors.primary)
                    .padding(.horizontal, AppSpacing.md)
                    .frame(minHeight: Metrics.buttonMinHeight)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(AppColors.surfaceContainer)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityIdentifier("speak.playSlowly")
            }
        }
        .padding(AppSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surfaceContainerLowest)
                .cardShadow()
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .stroke(AppColors.success.opacity(0.5), lineWidth: Metrics.successBorderWidth)
        )
    }

    private var correctionsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("\(result.corrections.count) things to learn")
                .font(AppTypography.titleMd)
                .foregroundStyle(AppColors.onSurface)

            ForEach(Array(result.corrections.enumerated()), id: \.offset) { index, correction in
                correctionRow(correction: correction, index: index)
            }
        }
    }

    private func correctionRow(correction: SayItBetterCorrection, index: Int) -> some View {
        CardContainer(padding: AppSpacing.md) {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                HStack(alignment: .center, spacing: AppSpacing.sm) {
                    HStack(spacing: AppSpacing.xs) {
                        Text(correction.original)
                            .font(AppTypography.bodyMd)
                            .strikethrough()
                            .foregroundStyle(AppColors.error)

                        Image(systemName: "arrow.right")
                            .font(AppTypography.bodySm)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                            .accessibilityHidden(true)

                        Text(correction.better)
                            .font(AppTypography.labelLg)
                            .foregroundStyle(AppColors.success)
                    }

                    Spacer(minLength: AppSpacing.xs)

                    Button {
                        selectedCorrection = correction
                    } label: {
                        HStack(spacing: AppSpacing.xs) {
                            Image(systemName: "plus")
                                .font(AppTypography.labelSm)
                                .accessibilityHidden(true)

                            Text("Cards")
                                .font(AppTypography.labelSm)
                                .lineLimit(1)
                        }
                        .foregroundStyle(AppColors.onPrimaryContainer)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.xs)
                        .background(
                            Capsule()
                                .fill(AppColors.primaryContainer)
                        )
                        .frame(minHeight: Metrics.buttonMinHeight)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(TactileButtonStyle())
                    .accessibilityLabel("Add \(correction.better) to flashcards")
                    .accessibilityIdentifier("speak.correction.addCard.\(index)")
                }

                Text(correction.explanation)
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("speak.correction.\(index)")
    }

    private var bottomActions: some View {
        VStack(spacing: AppSpacing.sm) {
            PrimaryButton(title: "Try another question", action: onTryAnother)
                .accessibilityIdentifier("speak.tryAnother")

            SecondaryButton(title: "Done", action: onDone)
                .accessibilityIdentifier("speak.done")
        }
    }

    private func highlightedText(
        _ source: String,
        phrases: [String],
        foreground: Color,
        background: Color,
        underline: Bool
    ) -> AttributedString {
        var attributed = AttributedString(source)
        for phrase in phrases where !phrase.isEmpty {
            var searchStart = source.startIndex
            while searchStart < source.endIndex,
                  let range = source.range(of: phrase, options: [.caseInsensitive], range: searchStart..<source.endIndex) {
                if let attrRange = Range(range, in: attributed) {
                    attributed[attrRange].foregroundColor = foreground
                    attributed[attrRange].backgroundColor = background
                    if underline {
                        attributed[attrRange].underlineStyle = .single
                    }
                }
                searchStart = range.upperBound
            }
        }
        return attributed
    }
}

#Preview("Light") {
    let model = SayItBetterModel()
    let sample = SayItBetterResult(
        prompt: model.currentPrompt,
        transcript: model.currentPrompt.transcriptSample,
        response: model.currentPrompt.response
    )
    SayItBetterResultView(
        result: sample,
        pair: MockData.defaultPair,
        onTryAnother: {},
        onDone: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    let model = SayItBetterModel()
    let sample = SayItBetterResult(
        prompt: model.currentPrompt,
        transcript: model.currentPrompt.transcriptSample,
        response: model.currentPrompt.response
    )
    SayItBetterResultView(
        result: sample,
        pair: MockData.defaultPair,
        onTryAnother: {},
        onDone: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.dark)
}
