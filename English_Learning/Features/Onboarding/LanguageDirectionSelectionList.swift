import SwiftUI

/// Reusable selectable list of supported English ↔ Finnish learning directions.
struct LanguageDirectionSelectionList: View {
    let selectedPair: LanguagePair?
    var identifierPrefix: String = "onboarding.direction"
    let onSelect: (LanguagePair) -> Void

    @Environment(\.colorScheme) private var colorScheme

    private struct DirectionOption: Identifiable {
        let pair: LanguagePair
        let code: String
        let title: String
        let subtitle: String
        let accessibilitySuffix: String
        let usesSecondaryTone: Bool

        var id: String { accessibilitySuffix }
    }

    private let options: [DirectionOption] = [
        DirectionOption(
            pair: LanguagePair(source: .en, target: .fi),
            code: "FI",
            title: "Finnish",
            subtitle: "I speak English",
            accessibilitySuffix: "en_fi",
            usesSecondaryTone: false
        ),
        DirectionOption(
            pair: LanguagePair(source: .fi, target: .en),
            code: "EN",
            title: "English",
            subtitle: "I speak Finnish",
            accessibilitySuffix: "fi_en",
            usesSecondaryTone: true
        )
    ]

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            ForEach(options) { option in
                directionCard(for: option)
            }
        }
    }

    @ViewBuilder
    private func directionCard(for option: DirectionOption) -> some View {
        let isSelected = selectedPair == option.pair
        Button {
            onSelect(option.pair)
        } label: {
            HStack(spacing: AppSpacing.md) {
                badge(for: option)

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(option.title)
                        .font(AppTypography.headlineMd)
                        .foregroundStyle(AppColors.onSurface)

                    Text(option.subtitle)
                        .font(AppTypography.bodySm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }

                Spacer(minLength: AppSpacing.sm)

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(AppTypography.headlineMd)
                        .foregroundStyle(AppColors.primary)
                        .accessibilityHidden(true)
                }
            }
            .padding(AppSpacing.lg)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(cardBackground(isSelected: isSelected))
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
        .accessibilityIdentifier("\(identifierPrefix).\(option.accessibilitySuffix)")
    }

    private func badge(for option: DirectionOption) -> some View {
        let fillColor = option.usesSecondaryTone
            ? AppColors.secondaryContainer
            : AppColors.primaryContainer
        let textColor = option.usesSecondaryTone
            ? AppColors.onSecondaryContainer
            : AppColors.onPrimaryContainer

        return Text(option.code)
            .font(AppTypography.titleMd)
            .foregroundStyle(textColor)
            .frame(width: 48, height: 48)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(fillColor)
            )
            .accessibilityHidden(true)
    }

    private func cardBackground(isSelected: Bool) -> Color {
        if isSelected {
            return colorScheme == .dark
                ? AppColors.primaryContainer.opacity(0.32)
                : AppColors.surfaceContainerLow
        }
        return AppColors.surfaceContainerLowest
    }
}

#Preview("Light") {
    LanguageDirectionSelectionList(
        selectedPair: LanguagePair(source: .en, target: .fi)
    ) { _ in }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    LanguageDirectionSelectionList(
        selectedPair: LanguagePair(source: .fi, target: .en)
    ) { _ in }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
