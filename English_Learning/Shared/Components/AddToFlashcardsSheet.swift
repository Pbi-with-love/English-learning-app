import SwiftUI

/// Bottom sheet for saving a word or phrase from any feature into a flashcard deck.
struct AddToFlashcardsSheet: View {
    @State private var draft: CardDraft
    private let decks: [DeckSummary]
    private let pair: LanguagePair
    private let onClose: () -> Void
    private let onAdd: (CardDraft) -> Void

    private enum Metrics {
        static let grabberWidth: CGFloat = 40
        static let grabberHeight: CGFloat = 4
        static let badgeSize: CGFloat = 32
        static let fieldMinHeight: CGFloat = 44
        static let borderWidth: CGFloat = 1
    }

    init(
        draft: CardDraft,
        decks: [DeckSummary],
        pair: LanguagePair = MockData.defaultPair,
        onClose: @escaping () -> Void = {},
        onAdd: @escaping (CardDraft) -> Void
    ) {
        _draft = State(initialValue: draft)
        self.decks = decks
        self.pair = pair
        self.onClose = onClose
        self.onAdd = onAdd
    }

    private var selectedDeckName: String {
        decks.first(where: { $0.id == draft.deckId })?.name
            ?? decks.first?.name
            ?? "deck"
    }

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(AppColors.outlineVariant)
                .frame(width: Metrics.grabberWidth, height: Metrics.grabberHeight)
                .padding(.top, AppSpacing.sm)
                .padding(.bottom, AppSpacing.md)
                .accessibilityHidden(true)

            header
                .padding(.horizontal, AppSpacing.lg)
                .padding(.bottom, AppSpacing.md)

            ScrollView {
                VStack(spacing: AppSpacing.md) {
                    frontAndBackFields
                    baseFormField
                    exampleField
                    deckAndReverseCard
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.bottom, AppSpacing.lg)
            }

            PrimaryButton(title: "Add to \(selectedDeckName)") {
                onAdd(draft)
            }
            .disabled(!draft.isValid)
            .accessibilityIdentifier("addToFlashcards.submitButton")
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.sm)
            .padding(.bottom, AppSpacing.xl)
        }
        .background(AppColors.surfaceContainerLowest)
    }

    private var header: some View {
        HStack(spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(AppColors.tealTint)
                    .frame(width: Metrics.badgeSize, height: Metrics.badgeSize)

                Image(systemName: "rectangle.on.rectangle")
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.nordicTeal)
            }
            .accessibilityHidden(true)

            Text("Add to flashcards")
                .font(AppTypography.titleMd)
                .foregroundStyle(AppColors.onSurface)

            Spacer()

            IconButton(
                systemImage: "xmark",
                accessibilityLabel: "Close",
                action: onClose
            )
            .accessibilityIdentifier("addToFlashcards.closeButton")
        }
    }

    private var frontAndBackFields: some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            labeledField(
                label: pair.frontFieldLabel,
                labelColor: AppColors.primary
            ) {
                TextField(pair.frontFieldLabel, text: $draft.front)
                    .font(AppTypography.targetLg)
                    .foregroundStyle(AppColors.onSurface)
                    .textFieldStyle(.plain)
                    .accessibilityIdentifier("addToFlashcards.frontField")
            }

            labeledField(
                label: pair.backFieldLabel,
                labelColor: AppColors.onSurfaceVariant
            ) {
                TextField(pair.backFieldLabel, text: $draft.back)
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurface)
                    .textFieldStyle(.plain)
                    .accessibilityIdentifier("addToFlashcards.backField")
            }
        }
    }

    private var baseFormField: some View {
        labeledField(
            label: "Base form",
            labelColor: AppColors.onSurfaceVariant
        ) {
            TextField("Base form", text: $draft.lemma)
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurface)
                .textFieldStyle(.plain)
                .accessibilityIdentifier("addToFlashcards.lemmaField")
        }
    }

    private var exampleField: some View {
        labeledField(
            label: "Example sentence",
            labelColor: AppColors.onSurfaceVariant
        ) {
            TextField("Example sentence", text: $draft.example, axis: .vertical)
                .font(AppTypography.bodySm)
                .foregroundStyle(AppColors.onSurface)
                .lineLimit(2...4)
                .textFieldStyle(.plain)
                .accessibilityIdentifier("addToFlashcards.exampleField")
        }
    }

    private var deckAndReverseCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: AppSpacing.sm) {
                Text("Deck")
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer()

                Menu {
                    ForEach(decks) { deck in
                        Button(deck.name) {
                            draft.deckId = deck.id
                        }
                    }
                } label: {
                    HStack(spacing: AppSpacing.xs) {
                        Text(selectedDeckName)
                            .font(AppTypography.labelMd)
                            .lineLimit(1)

                        Image(systemName: "chevron.up.chevron.down")
                            .font(AppTypography.labelSm)
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(AppColors.onPrimaryContainer)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.xs)
                    .background(
                        Capsule()
                            .fill(AppColors.primaryContainer)
                    )
                    .frame(minHeight: Metrics.fieldMinHeight)
                    .contentShape(Rectangle())
                }
                .menuStyle(.borderlessButton)
                .accessibilityLabel("Deck: \(selectedDeckName)")
                .accessibilityIdentifier("addToFlashcards.deckPicker")
            }
            .padding(.horizontal, AppSpacing.md)
            .frame(minHeight: Metrics.fieldMinHeight)

            Divider()
                .overlay(AppColors.outlineVariant.opacity(0.4))

            Toggle("Also create reverse card", isOn: $draft.createReverse)
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurface)
                .tint(AppColors.success)
                .padding(.horizontal, AppSpacing.md)
                .frame(minHeight: Metrics.fieldMinHeight)
                .accessibilityIdentifier("addToFlashcards.reverseToggle")
        }
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(AppColors.surfaceContainerLow)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .stroke(AppColors.outlineVariant.opacity(0.6), lineWidth: Metrics.borderWidth)
        )
    }

    private func labeledField<Field: View>(
        label: String,
        labelColor: Color,
        @ViewBuilder field: () -> Field
    ) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text(label)
                .font(AppTypography.labelSm)
                .foregroundStyle(labelColor)

            field()
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, AppSpacing.sm)
                .frame(maxWidth: .infinity, minHeight: Metrics.fieldMinHeight, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.sm)
                        .fill(AppColors.surface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.sm)
                        .stroke(AppColors.outlineVariant, lineWidth: Metrics.borderWidth)
                )
        }
    }
}

#Preview("Light") {
    AddToFlashcardsSheet(
        draft: MockData.sampleDraft,
        decks: MockData.decks,
        onClose: {},
        onAdd: { _ in }
    )
    .frame(width: 393)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    AddToFlashcardsSheet(
        draft: MockData.sampleDraft,
        decks: MockData.decks,
        onClose: {},
        onAdd: { _ in }
    )
    .frame(width: 393)
    .preferredColorScheme(.dark)
}
