import SwiftUI

/// Full-screen processing state showing the calm emblem, 3-step checklist, and Cancel button.
struct SayItBetterProcessingView: View {
    let pair: LanguagePair
    let currentStep: SayItBetterProcessingStep
    let skippedTranscribing: Bool
    let onCancel: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isSpinning = false

    private enum Metrics {
        static let emblemSize: CGFloat = 96
        static let emblemBorder: CGFloat = 4
        static let ringLineWidth: CGFloat = 4
        static let ringInset: CGFloat = 14
        static let stepIconSize: CGFloat = 28
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.lg)
                .padding(.bottom, AppSpacing.sm)

            ScrollView {
                VStack(spacing: AppSpacing.xl) {
                    emblem

                    VStack(spacing: AppSpacing.xs) {
                        Text("Polishing your \(pair.targetLabel)…")
                            .font(AppTypography.headlineMd)
                            .foregroundStyle(AppColors.onSurface)
                            .multilineTextAlignment(.center)

                        Text("This takes just a few seconds")
                            .font(AppTypography.bodySm)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                            .multilineTextAlignment(.center)
                    }

                    checklistCard
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.xl)
                .frame(maxWidth: .infinity)
            }

            SecondaryButton(title: "Cancel", action: onCancel)
                .accessibilityIdentifier("speak.processing.cancel")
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
        .accessibilityIdentifier("speak.processing")
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                isSpinning = true
            }
        }
    }

    private var header: some View {
        HStack(spacing: AppSpacing.sm) {
            Text("Say it better")
                .font(AppTypography.headlineLg)
                .foregroundStyle(AppColors.onSurface)

            Chip(text: "Demo", style: .warning)

            Spacer()
        }
    }

    private var emblem: some View {
        ZStack {
            Circle()
                .fill(AppColors.primaryContainer)
                .frame(width: Metrics.emblemSize, height: Metrics.emblemSize)
                .overlay(
                    Circle()
                        .stroke(AppColors.surfaceContainerLowest, lineWidth: Metrics.emblemBorder)
                )
                .cardShadow()

            Circle()
                .stroke(AppColors.outlineVariant.opacity(0.45), lineWidth: Metrics.ringLineWidth)
                .padding(Metrics.ringInset)
                .frame(width: Metrics.emblemSize, height: Metrics.emblemSize)

            Circle()
                .trim(from: 0, to: 0.28)
                .stroke(
                    AppColors.primary,
                    style: StrokeStyle(lineWidth: Metrics.ringLineWidth, lineCap: .round)
                )
                .padding(Metrics.ringInset)
                .frame(width: Metrics.emblemSize, height: Metrics.emblemSize)
                .rotationEffect(.degrees(isSpinning && !reduceMotion ? 360 : 0))

            Image(systemName: "sparkles")
                .font(AppTypography.headlineMd)
                .foregroundStyle(AppColors.primary)
        }
        .accessibilityHidden(true)
    }

    private var checklistCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                ForEach(SayItBetterProcessingStep.allCases, id: \.self) { step in
                    stepRow(for: step)
                }
            }
        }
    }

    private func stepRow(for step: SayItBetterProcessingStep) -> some View {
        let status = rowStatus(for: step)

        return HStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(badgeBackground(for: status))
                    .frame(width: Metrics.stepIconSize, height: Metrics.stepIconSize)

                Image(systemName: badgeIcon(for: step, status: status))
                    .font(AppTypography.labelMd)
                    .foregroundStyle(badgeForeground(for: status))
            }
            .accessibilityHidden(true)

            Text(step.title)
                .font(status == .active ? AppTypography.labelLg : AppTypography.bodyMd)
                .foregroundStyle(labelColor(for: status))

            Spacer(minLength: AppSpacing.xs)

            if status == .skipped {
                Text("Skipped")
                    .font(AppTypography.labelSm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private enum StepStatus {
        case completed
        case skipped
        case active
        case pending
    }

    private func rowStatus(for step: SayItBetterProcessingStep) -> StepStatus {
        if step == .transcribing && skippedTranscribing {
            return .skipped
        }
        if step.rawValue < currentStep.rawValue {
            return .completed
        }
        if step == currentStep {
            return .active
        }
        return .pending
    }

    private func badgeBackground(for status: StepStatus) -> Color {
        switch status {
        case .completed, .skipped:
            AppColors.successContainer
        case .active:
            AppColors.primaryContainer
        case .pending:
            AppColors.surfaceContainer
        }
    }

    private func badgeForeground(for status: StepStatus) -> Color {
        switch status {
        case .completed, .skipped:
            AppColors.success
        case .active:
            AppColors.primary
        case .pending:
            AppColors.onSurfaceVariant
        }
    }

    private func badgeIcon(for step: SayItBetterProcessingStep, status: StepStatus) -> String {
        switch status {
        case .completed, .skipped:
            "checkmark"
        case .active, .pending:
            step.systemImage
        }
    }

    private func labelColor(for status: StepStatus) -> Color {
        switch status {
        case .completed, .skipped:
            AppColors.onSurface
        case .active:
            AppColors.primary
        case .pending:
            AppColors.onSurfaceVariant
        }
    }
}

/// Full-screen calm error state when simulated processing fails.
struct SayItBetterFailedView: View {
    let message: String
    let onRetry: () -> Void
    let onCancel: () -> Void

    private enum Metrics {
        static let emblemSize: CGFloat = 80
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: AppSpacing.sm) {
                Text("Say it better")
                    .font(AppTypography.headlineLg)
                    .foregroundStyle(AppColors.onSurface)

                Chip(text: "Demo", style: .warning)

                Spacer()
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.lg)

            Spacer()

            VStack(spacing: AppSpacing.lg) {
                ZStack {
                    Circle()
                        .fill(AppColors.errorContainer)
                        .frame(width: Metrics.emblemSize, height: Metrics.emblemSize)

                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(AppTypography.headlineLg)
                        .foregroundStyle(AppColors.onErrorContainer)
                }
                .accessibilityHidden(true)

                VStack(spacing: AppSpacing.sm) {
                    Text("Something went wrong")
                        .font(AppTypography.headlineMd)
                        .foregroundStyle(AppColors.onSurface)
                        .multilineTextAlignment(.center)

                    Text(message)
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, AppSpacing.xl)

            Spacer()

            VStack(spacing: AppSpacing.sm) {
                PrimaryButton(title: "Try again", systemImage: "arrow.clockwise", action: onRetry)
                    .accessibilityIdentifier("speak.tryAgain")

                SecondaryButton(title: "Cancel", action: onCancel)
                    .accessibilityIdentifier("speak.failed.cancel")
            }
            .padding(.horizontal, AppSpacing.lg)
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
        .accessibilityIdentifier("speak.failed")
    }
}

#Preview("Processing - Light") {
    SayItBetterProcessingView(
        pair: MockData.defaultPair,
        currentStep: .findingBetterWays,
        skippedTranscribing: false,
        onCancel: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.light)
}

#Preview("Processing - Dark") {
    SayItBetterProcessingView(
        pair: MockData.defaultPair,
        currentStep: .findingBetterWays,
        skippedTranscribing: false,
        onCancel: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.dark)
}

#Preview("Failed - Light") {
    SayItBetterFailedView(
        message: "We couldn't polish your response right now. Please check your connection and try again.",
        onRetry: {},
        onCancel: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.light)
}

#Preview("Failed - Dark") {
    SayItBetterFailedView(
        message: "We couldn't polish your response right now. Please check your connection and try again.",
        onRetry: {},
        onCancel: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.dark)
}
