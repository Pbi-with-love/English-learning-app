import SwiftUI

/// Compact bottom sheet sliding over the exercise dock after the learner taps Check.
struct LessonFeedbackSheet: View {
    let feedback: CheckFeedback
    let onAddToFlashcards: (VocabItem) -> Void
    let onContinue: () -> Void

    private enum Metrics {
        static let continueMinHeight: CGFloat = 48
        static let flashcardMinHeight: CGFloat = 44
        static let topBorderWidth: CGFloat = 2
    }

    private var accentColor: Color {
        feedback.isCorrect ? AppColors.success : AppColors.error
    }

    private var containerColor: Color {
        feedback.isCorrect ? AppColors.successContainer : AppColors.errorContainer
    }

    private var onContainerColor: Color {
        feedback.isCorrect ? AppColors.onSuccessContainer : AppColors.onErrorContainer
    }

    private var continueForeground: Color {
        feedback.isCorrect ? AppColors.onSuccess : AppColors.onError
    }

    private var sheetShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: AppRadius.xl,
            bottomLeadingRadius: 0,
            bottomTrailingRadius: 0,
            topTrailingRadius: AppRadius.xl
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            headerRow

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(feedback.isCorrect ? feedback.correctAnswer : "Correct answer: \(feedback.correctAnswer)")
                    .font(AppTypography.targetLg)
                    .foregroundStyle(onContainerColor)
                    .fixedSize(horizontal: false, vertical: true)

                if !feedback.isCorrect, let explanation = feedback.explanation {
                    Text(explanation)
                        .font(AppTypography.bodySm)
                        .foregroundStyle(onContainerColor)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Button(action: onContinue) {
                Text("Continue")
                    .font(AppTypography.labelLg)
                    .foregroundStyle(continueForeground)
                    .frame(maxWidth: .infinity, minHeight: Metrics.continueMinHeight)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(accentColor)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
            }
            .buttonStyle(TactileButtonStyle())
            .accessibilityIdentifier("lesson.feedback.continue")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.top, AppSpacing.lg)
        .padding(.bottom, AppSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            sheetShape
                .fill(containerColor)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(accentColor)
                .frame(height: Metrics.topBorderWidth)
        }
        .clipShape(sheetShape)
        .cardShadow()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("lesson.feedback")
    }

    private var headerRow: some View {
        HStack(spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.sm) {
                Image(systemName: feedback.isCorrect ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .font(AppTypography.headlineLg)
                    .foregroundStyle(accentColor)
                    .accessibilityHidden(true)

                Text(feedback.isCorrect ? "Great!" : "Not quite")
                    .font(AppTypography.headlineMd)
                    .foregroundStyle(onContainerColor)
            }

            Spacer(minLength: 0)

            if feedback.isCorrect, let firstItem = feedback.items.first {
                Button {
                    onAddToFlashcards(firstItem)
                } label: {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: "plus")
                            .font(AppTypography.labelMd)
                            .accessibilityHidden(true)

                        Text("Add to flashcards")
                            .font(AppTypography.labelMd)
                            .lineLimit(1)
                    }
                    .foregroundStyle(AppColors.primary)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.xs)
                    .background(
                        Capsule()
                            .fill(AppColors.surfaceContainerLowest)
                    )
                    .frame(minHeight: Metrics.flashcardMinHeight)
                    .contentShape(Capsule())
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityLabel("Add \(firstItem.term) to flashcards")
                .accessibilityIdentifier("lesson.feedback.addToFlashcards")
            }
        }
    }
}

#Preview("Light — Correct") {
    LessonFeedbackSheet(
        feedback: CheckFeedback(
            isCorrect: true,
            correctAnswer: "Onko teillä kauramaitoa?",
            explanation: nil,
            items: [RoleplayMock.vocabulary[1]]
        ),
        onAddToFlashcards: { _ in },
        onContinue: {}
    )
    .frame(width: 393)
    .background(AppColors.surface)
    .preferredColorScheme(.light)
}

#Preview("Dark — Wrong") {
    LessonFeedbackSheet(
        feedback: CheckFeedback(
            isCorrect: false,
            correctAnswer: "Yksi kahvi, kiitos.",
            explanation: "'Minä olen kahvi' means 'I am coffee'.",
            items: []
        ),
        onAddToFlashcards: { _ in },
        onContinue: {}
    )
    .frame(width: 393)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
