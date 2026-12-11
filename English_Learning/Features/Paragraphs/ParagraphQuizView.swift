import SwiftUI

/// Full-screen comprehension quiz for a reading passage with immediate evidence-quote feedback and score summary.
struct ParagraphQuizView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model: QuizModel

    private let onClose: () -> Void
    private let onBackToTexts: (Int) -> Void

    private enum Metrics {
        static let optionMinHeight: CGFloat = 54
        static let defaultBorderWidth: CGFloat = 1
        static let selectedBorderWidth: CGFloat = 2
    }

    init(
        paragraph: ParagraphItem,
        onClose: @escaping () -> Void = {},
        onBackToTexts: @escaping (Int) -> Void = { _ in }
    ) {
        self.init(model: QuizModel(paragraph: paragraph), onClose: onClose, onBackToTexts: onBackToTexts)
    }

    init(
        model: QuizModel,
        onClose: @escaping () -> Void = {},
        onBackToTexts: @escaping (Int) -> Void = { _ in }
    ) {
        _model = State(initialValue: model)
        self.onClose = onClose
        self.onBackToTexts = onBackToTexts
    }

    var body: some View {
        Group {
            if model.isFinished {
                ParagraphQuizResultView(
                    paragraphTitle: model.paragraph.targetTitle,
                    correctCount: model.correctCount,
                    totalQuestions: model.totalQuestions,
                    onBackToTexts: { onBackToTexts(model.correctCount) }
                )
            } else {
                quizContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.surface)
        .hidesTabBar()
        .navigationBarBackButtonHidden(true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("quiz.root")
    }

    private var quizContent: some View {
        VStack(spacing: 0) {
            VStack(spacing: AppSpacing.xs) {
                ProgressHeader(
                    onClose: onClose,
                    current: model.currentIndex + 1,
                    total: model.totalQuestions
                )

                HStack {
                    Text("Question \(model.currentIndex + 1) of \(model.totalQuestions)")
                        .font(AppTypography.labelMd)
                        .foregroundStyle(AppColors.onSurfaceVariant)

                    Spacer()

                    Text(model.paragraph.targetTitle)
                        .font(AppTypography.monoSm)
                        .foregroundStyle(AppColors.primary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.md)
            .padding(.bottom, AppSpacing.sm)

            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        Chip(text: "Comprehension · \(model.paragraph.level.code)", style: .level)

                        Text(model.currentQuestion.prompt)
                            .font(AppTypography.headlineLg)
                            .foregroundStyle(AppColors.onSurface)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    VStack(spacing: AppSpacing.sm) {
                        ForEach(Array(model.currentQuestion.options.enumerated()), id: \.offset) { index, option in
                            optionButton(index: index, text: option)
                        }
                    }

                    if model.selectedOptionIndex != nil {
                        feedbackCard
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.lg)
            }

            PrimaryButton(title: model.primaryButtonTitle) {
                withAnimation(AppMotion.tapFeedback(reduceMotion: reduceMotion)) {
                    model.advance()
                }
            }
            .disabled(!model.canAdvance)
            .accessibilityIdentifier("quiz.nextButton")
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.sm)
            .padding(.bottom, AppSpacing.xl)
        }
    }

    private func optionButton(index: Int, text: String) -> some View {
        let style = optionVisualStyle(for: index)

        return Button {
            withAnimation(AppMotion.tapFeedback(reduceMotion: reduceMotion)) {
                model.selectOption(index)
            }
        } label: {
            HStack(spacing: AppSpacing.sm) {
                Text(text)
                    .font(AppTypography.bodyLg)
                    .foregroundStyle(style.textColor)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: AppSpacing.xs)

                if let iconName = style.iconName {
                    Image(systemName: iconName)
                        .font(AppTypography.titleMd)
                        .foregroundStyle(style.iconColor)
                        .accessibilityHidden(true)
                }
            }
            .padding(AppSpacing.lg)
            .frame(maxWidth: .infinity, minHeight: Metrics.optionMinHeight, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(style.backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .stroke(style.borderColor, lineWidth: style.borderWidth)
            )
            .contentShape(RoundedRectangle(cornerRadius: AppRadius.lg))
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityIdentifier("quiz.option.\(index)")
    }

    private var feedbackCard: some View {
        let isCorrect = model.isCurrentAnswerCorrect
        let headerColor = isCorrect ? AppColors.success : AppColors.error
        let headerTitle = isCorrect ? "Correct! From the text:" : "Not quite. From the text:"

        return VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "lightbulb.fill")
                    .font(AppTypography.labelMd)
                    .accessibilityHidden(true)

                Text(headerTitle)
                    .font(AppTypography.labelMd)
            }
            .foregroundStyle(headerColor)

            Text(model.currentQuestion.evidenceQuote)
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSecondaryContainer)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, AppSpacing.xs)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.sm)
                        .fill(AppColors.secondaryContainer)
                )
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
                .stroke(headerColor.opacity(0.5), lineWidth: Metrics.defaultBorderWidth)
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("quiz.feedbackCard")
    }

    private struct OptionVisualStyle {
        let backgroundColor: Color
        let borderColor: Color
        let borderWidth: CGFloat
        let textColor: Color
        let iconName: String?
        let iconColor: Color
    }

    private func optionVisualStyle(for index: Int) -> OptionVisualStyle {
        guard let selected = model.selectedOptionIndex else {
            return OptionVisualStyle(
                backgroundColor: AppColors.surfaceContainerLowest,
                borderColor: AppColors.outlineVariant,
                borderWidth: Metrics.defaultBorderWidth,
                textColor: AppColors.onSurface,
                iconName: nil,
                iconColor: AppColors.onSurface
            )
        }

        if index == model.currentQuestion.correctIndex {
            return OptionVisualStyle(
                backgroundColor: AppColors.successContainer,
                borderColor: AppColors.success,
                borderWidth: Metrics.selectedBorderWidth,
                textColor: AppColors.onSuccessContainer,
                iconName: "checkmark.circle.fill",
                iconColor: AppColors.success
            )
        }

        if index == selected {
            return OptionVisualStyle(
                backgroundColor: AppColors.errorContainer,
                borderColor: AppColors.error,
                borderWidth: Metrics.selectedBorderWidth,
                textColor: AppColors.onErrorContainer,
                iconName: "xmark.circle.fill",
                iconColor: AppColors.error
            )
        }

        return OptionVisualStyle(
            backgroundColor: AppColors.surfaceContainerLowest,
            borderColor: AppColors.outlineVariant.opacity(0.6),
            borderWidth: Metrics.defaultBorderWidth,
            textColor: AppColors.onSurfaceVariant,
            iconName: nil,
            iconColor: AppColors.onSurfaceVariant
        )
    }
}

/// Completion summary shown after answering all comprehension questions in a passage quiz.
struct ParagraphQuizResultView: View {
    let paragraphTitle: String
    let correctCount: Int
    let totalQuestions: Int
    let onBackToTexts: () -> Void

    private enum Metrics {
        static let badgeSize: CGFloat = 72
        static let iconSize: CGFloat = 34
    }

    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer()

            VStack(spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(isPerfect ? AppColors.successContainer : AppColors.primaryContainer)
                        .frame(width: Metrics.badgeSize, height: Metrics.badgeSize)

                    Image(systemName: isPerfect ? "checkmark.seal.fill" : "book.closed.fill")
                        .font(.system(size: Metrics.iconSize))
                        .foregroundStyle(isPerfect ? AppColors.success : AppColors.primary)
                }
                .accessibilityHidden(true)

                Text(headlineText)
                    .font(AppTypography.headlineLg)
                    .foregroundStyle(AppColors.onSurface)
                    .multilineTextAlignment(.center)

                Text(paragraphTitle)
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }

            CardContainer(padding: AppSpacing.xl) {
                VStack(spacing: AppSpacing.xs) {
                    Text("\(correctCount)/\(totalQuestions)")
                        .font(AppTypography.displayLg)
                        .monospacedDigit()
                        .foregroundStyle(AppColors.primary)
                        .accessibilityIdentifier("quiz.result.score")

                    Text("questions answered correctly")
                        .font(AppTypography.bodySm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }
                .frame(maxWidth: .infinity)
            }

            Text(encouragementText)
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .multilineTextAlignment(.center)

            Spacer()

            PrimaryButton(title: "Back to texts", action: onBackToTexts)
                .accessibilityIdentifier("quiz.result.backButton")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.surface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("quiz.result.root")
    }

    private var isPerfect: Bool {
        correctCount == totalQuestions
    }

    private var headlineText: String {
        isPerfect ? "Hyvä! Great reading" : "Good effort!"
    }

    private var encouragementText: String {
        isPerfect
            ? "You understood the passage well. Your score has been saved to this story."
            : "Review any tricky words in the reader and try again whenever you're ready."
    }
}

#Preview("Quiz Light") {
    NavigationStack {
        ParagraphQuizView(paragraph: ParagraphMockData.paragraphs[0])
    }
    .frame(width: 393, height: 852)
    .preferredColorScheme(.light)
}

#Preview("Quiz Dark") {
    NavigationStack {
        ParagraphQuizView(paragraph: ParagraphMockData.paragraphs[0])
    }
    .frame(width: 393, height: 852)
    .preferredColorScheme(.dark)
}

#Preview("Result Light") {
    ParagraphQuizResultView(
        paragraphTitle: "Lauantai saunassa",
        correctCount: 3,
        totalQuestions: 3,
        onBackToTexts: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.light)
}

#Preview("Result Dark") {
    ParagraphQuizResultView(
        paragraphTitle: "Lauantai saunassa",
        correctCount: 2,
        totalQuestions: 3,
        onBackToTexts: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.dark)
}
