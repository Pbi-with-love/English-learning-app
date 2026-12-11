import SwiftUI

/// Reusable selectable list of CEFR proficiency levels (A1–C1) shared across Onboarding and Settings.
struct CEFRLevelSelectionList: View {
    let selectedLevel: CEFRLevel?
    var identifierPrefix: String = "onboarding.level"
    let onSelect: (CEFRLevel) -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            ForEach(CEFRLevel.allCases, id: \.self) { level in
                levelRow(for: level)
            }
        }
    }

    @ViewBuilder
    private func levelRow(for level: CEFRLevel) -> some View {
        let isSelected = selectedLevel == level
        Button {
            onSelect(level)
        } label: {
            HStack(spacing: AppSpacing.md) {
                levelBadge(for: level)

                Text(description(for: level))
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurface)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: AppSpacing.sm)

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(AppTypography.headlineMd)
                        .foregroundStyle(AppColors.primary)
                        .accessibilityHidden(true)
                }
            }
            .padding(AppSpacing.md)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(rowBackground(isSelected: isSelected))
                    .cardShadow()
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .stroke(
                        isSelected ? AppColors.primary : AppColors.outlineVariant,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: AppRadius.lg))
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .accessibilityIdentifier("\(identifierPrefix).\(level.rawValue)")
    }

    private func levelBadge(for level: CEFRLevel) -> some View {
        let colors = badgeColors(for: level)
        return Text(level.code)
            .font(AppTypography.monoSm)
            .foregroundStyle(colors.foreground)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.xs)
            .background(
                Capsule()
                    .fill(colors.background)
            )
    }

    private func badgeColors(for level: CEFRLevel) -> (background: Color, foreground: Color) {
        switch level {
        case .a1:
            return (AppColors.primaryContainer, AppColors.onPrimaryContainer)
        case .a2:
            return (AppColors.surfaceContainerHighest, AppColors.primary)
        case .b1:
            return (AppColors.successContainer, AppColors.onSuccessContainer)
        case .b2:
            return (AppColors.secondaryContainer, AppColors.onSecondaryContainer)
        case .c1:
            return (AppColors.tertiaryContainer, AppColors.onTertiaryContainer)
        }
    }

    private func description(for level: CEFRLevel) -> String {
        switch level {
        case .a1: "I'm a complete beginner"
        case .a2: "I know basic words and phrases"
        case .b1: "I can handle everyday conversations"
        case .b2: "I can talk about most topics"
        case .c1: "I'm advanced and want to polish"
        }
    }

    private func rowBackground(isSelected: Bool) -> Color {
        if isSelected {
            return colorScheme == .dark
                ? AppColors.primaryContainer.opacity(0.32)
                : AppColors.surfaceContainerLow
        }
        return AppColors.surfaceContainerLowest
    }
}

#Preview("Light") {
    CEFRLevelSelectionList(selectedLevel: .a2) { _ in }
        .padding(AppSpacing.lg)
        .background(AppColors.surface)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CEFRLevelSelectionList(selectedLevel: .b1) { _ in }
        .padding(AppSpacing.lg)
        .background(AppColors.surface)
        .preferredColorScheme(.dark)
}
