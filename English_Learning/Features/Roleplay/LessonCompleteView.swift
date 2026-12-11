import SwiftUI

/// Post-lesson summary screen with stats, vocabulary saving, and Continue / Retry actions.
struct LessonCompleteView: View {
    @Environment(\.dismiss) private var dismiss

    let model: LessonPlayerModel
    let onComplete: () -> Void

    private enum Metrics {
        static let badgeSize: CGFloat = 80
        static let badgeBorderWidth: CGFloat = 4
        static let confettiWidth: CGFloat = 160
        static let confettiHeight: CGFloat = 112
        static let wordButtonSize: CGFloat = 44
        static let pillMinHeight: CGFloat = 44
        static let borderWidth: CGFloat = 1
        static let confettiDotLarge: CGFloat = 10
        static let confettiDotMedium: CGFloat = 8
        static let confettiDotSmall: CGFloat = 6
    }

    private var lesson: RoleplayLesson {
        model.lesson
    }

    private var allVocabAdded: Bool {
        !lesson.vocabulary.isEmpty && lesson.vocabulary.allSatisfy { model.addedVocabIds.contains($0.id) }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: AppSpacing.xl) {
                    celebrationHeader
                    statsRow
                    vocabularySection
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.xl)
                .padding(.bottom, AppSpacing.lg)
            }

            bottomActions
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.sm)
                .padding(.bottom, AppSpacing.lg)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [AppColors.surfaceContainerLow, AppColors.surface],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("lessonComplete.root")
    }

    private var celebrationHeader: some View {
        VStack(spacing: AppSpacing.md) {
            ZStack {
                confettiAccents

                ZStack {
                    Circle()
                        .fill(AppColors.primary)
                        .frame(width: Metrics.badgeSize, height: Metrics.badgeSize)
                        .cardShadow()

                    Circle()
                        .stroke(AppColors.surfaceContainerLowest, lineWidth: Metrics.badgeBorderWidth)
                        .frame(width: Metrics.badgeSize, height: Metrics.badgeSize)

                    Image(systemName: "trophy.fill")
                        .font(AppTypography.displayLg)
                        .foregroundStyle(AppColors.onPrimary)
                }
            }
            .frame(width: Metrics.confettiWidth, height: Metrics.confettiHeight)
            .accessibilityHidden(true)

            VStack(spacing: AppSpacing.xs) {
                Text("Lesson complete!")
                    .font(AppTypography.displayLgMobile)
                    .foregroundStyle(AppColors.onSurface)

                Text("\(lesson.title) · \(lesson.unit)")
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var confettiAccents: some View {
        ZStack {
            Circle()
                .fill(AppColors.warmYellow)
                .frame(width: Metrics.confettiDotLarge, height: Metrics.confettiDotLarge)
                .offset(x: -56, y: -28)

            Circle()
                .fill(AppColors.nordicSky)
                .frame(width: Metrics.confettiDotMedium, height: Metrics.confettiDotMedium)
                .offset(x: 56, y: -32)

            RoundedRectangle(cornerRadius: AppRadius.sm)
                .fill(AppColors.successGreen)
                .frame(width: Metrics.confettiDotMedium, height: Metrics.confettiDotMedium)
                .rotationEffect(.degrees(20))
                .offset(x: -58, y: 24)

            RoundedRectangle(cornerRadius: AppRadius.sm)
                .fill(AppColors.warmYellow)
                .frame(width: Metrics.confettiDotMedium, height: Metrics.confettiDotMedium)
                .rotationEffect(.degrees(-18))
                .offset(x: 56, y: 20)

            Circle()
                .fill(AppColors.nordicSky.opacity(0.6))
                .frame(width: Metrics.confettiDotSmall, height: Metrics.confettiDotSmall)
                .offset(x: -36, y: -42)

            Circle()
                .fill(AppColors.successGreen.opacity(0.7))
                .frame(width: Metrics.confettiDotSmall, height: Metrics.confettiDotSmall)
                .offset(x: 36, y: 36)
        }
    }

    private var statsRow: some View {
        HStack(spacing: AppSpacing.sm) {
            StatTile(value: "\(model.accuracyPercent)%", label: "Accuracy")
            StatTile(value: model.elapsedFormatted, label: "Time")
            StatTile(value: "\(lesson.vocabulary.count)", label: "New words")
        }
    }

    private var vocabularySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.sm) {
                Text("Words from this lesson")
                    .font(AppTypography.titleMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer(minLength: 0)

                Button {
                    model.markAllVocabAdded()
                } label: {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: allVocabAdded ? "checkmark" : "text.badge.plus")
                            .font(AppTypography.labelMd)
                            .accessibilityHidden(true)

                        Text(allVocabAdded ? "Added all" : "Add all")
                            .font(AppTypography.labelMd)
                            .lineLimit(1)
                    }
                    .foregroundStyle(allVocabAdded ? AppColors.onSuccessContainer : AppColors.onPrimaryContainer)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.xs)
                    .background(
                        Capsule()
                            .fill(allVocabAdded ? AppColors.successContainer : AppColors.primaryContainer)
                    )
                    .frame(minHeight: Metrics.pillMinHeight)
                    .contentShape(Capsule())
                }
                .buttonStyle(TactileButtonStyle())
                .disabled(allVocabAdded)
                .accessibilityIdentifier("lessonComplete.addAll")
            }

            CardContainer(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(Array(lesson.vocabulary.enumerated()), id: \.element.id) { index, item in
                        vocabularyRow(item)

                        if index < lesson.vocabulary.count - 1 {
                            Divider()
                                .overlay(AppColors.outlineVariant.opacity(0.4))
                        }
                    }
                }
            }
        }
    }

    private func vocabularyRow(_ item: VocabItem) -> some View {
        let isAdded = model.addedVocabIds.contains(item.id)
        return HStack(spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(item.term)
                    .font(AppTypography.targetLg)
                    .foregroundStyle(AppColors.onSurface)

                Text(item.translation)
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }

            Spacer(minLength: 0)

            Button {
                model.markVocabAdded(item.id)
            } label: {
                Image(systemName: isAdded ? "checkmark" : "plus")
                    .font(AppTypography.titleMd)
                    .foregroundStyle(isAdded ? AppColors.success : AppColors.primary)
                    .frame(width: Metrics.wordButtonSize, height: Metrics.wordButtonSize)
                    .background(
                        Circle()
                            .fill(isAdded ? AppColors.successContainer : AppColors.primaryContainer)
                    )
                    .contentShape(Circle())
                    .accessibilityHidden(true)
            }
            .buttonStyle(TactileButtonStyle())
            .disabled(isAdded)
            .accessibilityLabel(isAdded ? "\(item.term) added" : "Add \(item.term) to flashcards")
            .accessibilityIdentifier("lessonComplete.addWord.\(item.id)")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
    }

    private var bottomActions: some View {
        VStack(spacing: AppSpacing.sm) {
            PrimaryButton(title: "Continue") {
                onComplete()
                dismiss()
            }
            .accessibilityIdentifier("lessonComplete.continue")

            SecondaryButton(title: "Retry lesson") {
                model.restart()
            }
            .accessibilityIdentifier("lessonComplete.retry")
        }
    }
}

#Preview("Light") {
    let model = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
    LessonCompleteView(model: model, onComplete: {})
        .frame(width: 393, height: 852)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    let model = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
    LessonCompleteView(model: model, onComplete: {})
        .frame(width: 393, height: 852)
        .preferredColorScheme(.dark)
}
