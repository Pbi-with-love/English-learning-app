import SwiftUI

/// Modal sheet for creating or editing a flashcard with inline validation and edit-mode actions.
struct CardEditorSheet: View {
    private let pair: LanguagePair
    private let decks: [FlashcardDeck]
    private let onSave: (FlashcardItem, Bool, String) -> Void
    private let onResetProgress: () -> Void
    private let onDelete: () -> Void

    @State private var model: CardEditorModel
    @State private var showDeleteConfirmation = false
    @FocusState private var focusedField: Field?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private enum Field: Hashable {
        case front
        case back
        case lemma
        case example
    }

    private enum Metrics {
        static let sheetWidth: CGFloat = 393
        static let sheetHeight: CGFloat = 680
        static let controlMinSize: CGFloat = 44
        static let borderWidth: CGFloat = 1
    }

    init(
        pair: LanguagePair,
        decks: [FlashcardDeck],
        selectedDeckId: String,
        editingCard: FlashcardItem? = nil,
        onSave: @escaping (FlashcardItem, Bool, String) -> Void,
        onResetProgress: @escaping () -> Void = {},
        onDelete: @escaping () -> Void = {}
    ) {
        self.pair = pair
        self.decks = decks
        self.onSave = onSave
        self.onResetProgress = onResetProgress
        self.onDelete = onDelete
        if let editingCard {
            _model = State(initialValue: CardEditorModel(editing: editingCard, deckId: selectedDeckId))
        } else {
            _model = State(initialValue: CardEditorModel(selectedDeckId: selectedDeckId))
        }
    }

    private var selectedDeckName: String {
        decks.first(where: { $0.id == model.selectedDeckId })?.name
            ?? decks.first?.name
            ?? "Deck"
    }

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider()
                .overlay(AppColors.outlineVariant.opacity(0.6))

            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    requiredFieldsCard
                    linguisticDetailsCard
                    optionsCard
                    if model.isEditMode {
                        editActionsCard
                    }
                }
                .padding(AppSpacing.lg)
            }
        }
        .frame(width: Metrics.sheetWidth)
        .frame(minHeight: Metrics.sheetHeight, maxHeight: .infinity)
        .background(AppColors.surface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("cardEditor.root")
        .onChange(of: focusedField) { oldValue, _ in
            if oldValue == .front {
                model.touchFront()
            } else if oldValue == .back {
                model.touchBack()
            }
        }
        .confirmationDialog(
            "Delete this card?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete card", role: .destructive) {
                onDelete()
                dismiss()
            }
            .accessibilityIdentifier("cardEditor.confirmDeleteButton")

            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This card will be removed from the deck.")
        }
    }

    private var toolbar: some View {
        HStack(spacing: AppSpacing.sm) {
            Button("Cancel") {
                dismiss()
            }
            .font(AppTypography.bodyLg)
            .foregroundStyle(AppColors.primary)
            .frame(minWidth: Metrics.controlMinSize, minHeight: Metrics.controlMinSize, alignment: .leading)
            .buttonStyle(TactileButtonStyle())
            .accessibilityIdentifier("cardEditor.cancelButton")

            Spacer()

            Text(model.navigationTitle)
                .font(AppTypography.titleMd)
                .foregroundStyle(AppColors.onSurface)

            Spacer()

            Button("Save") {
                let card = model.buildCard()
                onSave(card, model.createReverse, model.selectedDeckId)
                dismiss()
            }
            .font(AppTypography.labelLg)
            .foregroundStyle(AppColors.primary)
            .opacity(model.isValid ? 1 : 0.45)
            .disabled(!model.isValid)
            .frame(minWidth: Metrics.controlMinSize, minHeight: Metrics.controlMinSize, alignment: .trailing)
            .buttonStyle(TactileButtonStyle())
            .accessibilityIdentifier("cardEditor.saveButton")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.sm)
        .background(colorScheme == .dark ? AppColors.surface : AppColors.surfaceContainerLow)
    }

    private var requiredFieldsCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                frontFieldBlock
                backFieldBlock
            }
        }
    }

    private var frontFieldBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("\(pair.frontFieldLabel) *")
                .font(AppTypography.labelMd)
                .foregroundStyle(AppColors.primary)

            TextField(pair.frontFieldLabel, text: $model.front)
                .font(AppTypography.targetLg)
                .foregroundStyle(AppColors.onSurface)
                .textFieldStyle(.plain)
                .focused($focusedField, equals: .front)
                .onChange(of: model.front) { _, _ in
                    model.touchFront()
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
                .frame(minHeight: Metrics.controlMinSize)
                .background(fieldBackground)
                .overlay(fieldBorder(hasError: model.frontError != nil))
                .accessibilityIdentifier("cardEditor.frontField")

            if let frontError = model.frontError {
                Text(frontError)
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.error)
                    .accessibilityIdentifier("cardEditor.frontError")
            }
        }
    }

    private var backFieldBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("\(pair.backFieldLabel) *")
                .font(AppTypography.labelMd)
                .foregroundStyle(AppColors.onSurfaceVariant)

            TextField(pair.backFieldLabel, text: $model.back)
                .font(AppTypography.bodyLg)
                .foregroundStyle(AppColors.onSurface)
                .textFieldStyle(.plain)
                .focused($focusedField, equals: .back)
                .onChange(of: model.back) { _, _ in
                    model.touchBack()
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
                .frame(minHeight: Metrics.controlMinSize)
                .background(fieldBackground)
                .overlay(fieldBorder(hasError: model.backError != nil))
                .accessibilityIdentifier("cardEditor.backField")

            if let backError = model.backError {
                Text(backError)
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.error)
                    .accessibilityIdentifier("cardEditor.backError")
            }
        }
    }

    private var linguisticDetailsCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Base form / lemma")
                        .font(AppTypography.labelMd)
                        .foregroundStyle(AppColors.onSurfaceVariant)

                    TextField("e.g. talo", text: $model.lemma)
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurface)
                        .textFieldStyle(.plain)
                        .focused($focusedField, equals: .lemma)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.sm)
                        .frame(minHeight: Metrics.controlMinSize)
                        .background(fieldBackground)
                        .overlay(fieldBorder(hasError: false))
                        .accessibilityIdentifier("cardEditor.lemmaField")

                    Text("e.g. talo for talossa")
                        .font(AppTypography.bodySm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Example sentence")
                        .font(AppTypography.labelMd)
                        .foregroundStyle(AppColors.onSurfaceVariant)

                    TextField("Example sentence", text: $model.example, axis: .vertical)
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurface)
                        .lineLimit(2...4)
                        .textFieldStyle(.plain)
                        .focused($focusedField, equals: .example)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.sm)
                        .frame(minHeight: Metrics.controlMinSize, alignment: .topLeading)
                        .background(fieldBackground)
                        .overlay(fieldBorder(hasError: false))
                        .accessibilityIdentifier("cardEditor.exampleField")
                }
            }
        }
    }

    private var optionsCard: some View {
        CardContainer(padding: 0) {
            VStack(spacing: 0) {
                HStack(spacing: AppSpacing.sm) {
                    Text("Also create reverse card")
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurface)

                    Spacer()

                    Toggle("Also create reverse card", isOn: $model.createReverse)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .tint(AppColors.success)
                        .accessibilityIdentifier("cardEditor.reverseToggle")
                }
                .padding(.horizontal, AppSpacing.lg)
                .frame(minHeight: Metrics.controlMinSize + AppSpacing.sm)

                Divider()
                    .overlay(AppColors.outlineVariant.opacity(0.4))

                HStack(spacing: AppSpacing.sm) {
                    Text("Deck")
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurface)

                    Spacer()

                    deckMenu
                }
                .padding(.horizontal, AppSpacing.lg)
                .frame(minHeight: Metrics.controlMinSize + AppSpacing.sm)
            }
        }
    }

    private var deckMenu: some View {
        Menu {
            ForEach(decks) { deck in
                Button(deck.name) {
                    model.selectedDeckId = deck.id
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
            .foregroundStyle(colorScheme == .dark ? AppColors.onPrimaryContainer : AppColors.nordicTeal)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.xs)
            .background(
                Capsule()
                    .fill(colorScheme == .dark ? AppColors.primaryContainer : AppColors.tealTint)
            )
            .frame(minHeight: Metrics.controlMinSize)
            .contentShape(Rectangle())
        }
        .menuStyle(.borderlessButton)
        .accessibilityLabel("Deck: \(selectedDeckName)")
        .accessibilityIdentifier("cardEditor.deckPicker")
    }

    private var editActionsCard: some View {
        CardContainer(padding: 0) {
            VStack(spacing: 0) {
                Button {
                    onResetProgress()
                    dismiss()
                } label: {
                    HStack(spacing: AppSpacing.sm) {
                        Text("Reset progress")
                            .font(AppTypography.bodyMd)

                        Spacer()

                        Image(systemName: "arrow.counterclockwise")
                            .font(AppTypography.titleMd)
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(AppColors.primary)
                    .padding(.horizontal, AppSpacing.lg)
                    .frame(maxWidth: .infinity, minHeight: Metrics.controlMinSize + AppSpacing.sm, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityIdentifier("cardEditor.resetProgressButton")

                Divider()
                    .overlay(AppColors.outlineVariant.opacity(0.4))

                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    HStack(spacing: AppSpacing.sm) {
                        Text("Delete card")
                            .font(AppTypography.labelLg)

                        Spacer()

                        Image(systemName: "trash")
                            .font(AppTypography.titleMd)
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(AppColors.error)
                    .padding(.horizontal, AppSpacing.lg)
                    .frame(maxWidth: .infinity, minHeight: Metrics.controlMinSize + AppSpacing.sm, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityIdentifier("cardEditor.deleteCardButton")
            }
        }
    }

    private var fieldBackground: some View {
        RoundedRectangle(cornerRadius: AppRadius.sm)
            .fill(AppColors.surface)
    }

    private func fieldBorder(hasError: Bool) -> some View {
        RoundedRectangle(cornerRadius: AppRadius.sm)
            .stroke(
                hasError ? AppColors.error : AppColors.outlineVariant,
                lineWidth: Metrics.borderWidth
            )
    }
}

#Preview("Light - Edit") {
    CardEditorSheet(
        pair: MockData.defaultPair,
        decks: FlashcardsMock.decks,
        selectedDeckId: FlashcardsMock.storeDeck.id,
        editingCard: FlashcardsMock.storeCards[0],
        onSave: { _, _, _ in }
    )
    .preferredColorScheme(.light)
}

#Preview("Dark - New") {
    CardEditorSheet(
        pair: MockData.defaultPair,
        decks: FlashcardsMock.decks,
        selectedDeckId: FlashcardsMock.storeDeck.id,
        onSave: { _, _, _ in }
    )
    .preferredColorScheme(.dark)
}
