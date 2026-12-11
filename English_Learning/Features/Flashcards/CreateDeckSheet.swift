import SwiftUI

/// Modal sheet for creating a new flashcard deck with a name and SF Symbol icon.
struct CreateDeckSheet: View {
    private let onCreate: (String, String) -> Void

    @State private var name: String = ""
    @State private var selectedIcon: String = FlashcardsMock.deckIconOptions.first ?? "bag"
    @Environment(\.dismiss) private var dismiss

    private enum Metrics {
        static let sheetWidth: CGFloat = 393
        static let sheetMinHeight: CGFloat = 360
        static let controlMinSize: CGFloat = 44
        static let iconTileHeight: CGFloat = 52
        static let borderWidth: CGFloat = 1
        static let selectedBorderWidth: CGFloat = 2
    }

    init(onCreate: @escaping (String, String) -> Void) {
        self.onCreate = onCreate
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider()
                .overlay(AppColors.outlineVariant.opacity(0.6))

            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    nameCard
                    iconPickerCard
                }
                .padding(AppSpacing.lg)
            }
        }
        .frame(width: Metrics.sheetWidth)
        .frame(minHeight: Metrics.sheetMinHeight)
        .background(AppColors.surface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("createDeck.root")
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
            .accessibilityIdentifier("createDeck.cancelButton")

            Spacer()

            Text("New deck")
                .font(AppTypography.titleMd)
                .foregroundStyle(AppColors.onSurface)

            Spacer()

            Button("Save") {
                onCreate(name, selectedIcon)
                dismiss()
            }
            .font(AppTypography.labelLg)
            .foregroundStyle(AppColors.primary)
            .opacity(canSave ? 1 : 0.45)
            .disabled(!canSave)
            .frame(minWidth: Metrics.controlMinSize, minHeight: Metrics.controlMinSize, alignment: .trailing)
            .buttonStyle(TactileButtonStyle())
            .accessibilityIdentifier("createDeck.saveButton")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColors.surfaceContainerLow)
    }

    private var nameCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text("Deck name")
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.primary)

                TextField("e.g. Travel Finnish", text: $name)
                    .font(AppTypography.bodyLg)
                    .foregroundStyle(AppColors.onSurface)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.sm)
                    .frame(minHeight: Metrics.controlMinSize)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.sm)
                            .fill(AppColors.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.sm)
                            .stroke(AppColors.outlineVariant, lineWidth: Metrics.borderWidth)
                    )
                    .accessibilityIdentifier("createDeck.nameField")
            }
        }
    }

    private var iconPickerCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text("Icon")
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.onSurfaceVariant)

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.sm), count: 4),
                    spacing: AppSpacing.sm
                ) {
                    ForEach(FlashcardsMock.deckIconOptions, id: \.self) { icon in
                        iconOptionButton(icon)
                    }
                }
            }
        }
    }

    private func iconOptionButton(_ icon: String) -> some View {
        let isSelected = selectedIcon == icon
        return Button {
            selectedIcon = icon
        } label: {
            Image(systemName: icon)
                .font(AppTypography.headlineMd)
                .foregroundStyle(isSelected ? AppColors.onPrimaryContainer : AppColors.onSurfaceVariant)
                .frame(maxWidth: .infinity, minHeight: Metrics.iconTileHeight)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .fill(isSelected ? AppColors.primaryContainer : AppColors.surfaceContainerLow)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .stroke(
                            isSelected ? AppColors.primary : AppColors.outlineVariant.opacity(0.6),
                            lineWidth: isSelected ? Metrics.selectedBorderWidth : Metrics.borderWidth
                        )
                )
                .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
                .accessibilityHidden(true)
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityLabel(iconAccessibilityLabel(for: icon))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("createDeck.icon.\(icon)")
    }

    private func iconAccessibilityLabel(for systemImage: String) -> String {
        switch systemImage {
        case "bag": "Shopping bag icon"
        case "book": "Book icon"
        case "cup.and.saucer": "Coffee cup icon"
        case "bubble.left.and.bubble.right": "Conversation icon"
        case "briefcase": "Briefcase icon"
        case "airplane": "Airplane icon"
        case "heart": "Heart icon"
        case "star": "Star icon"
        default: "\(systemImage) icon"
        }
    }
}

#Preview("Light") {
    CreateDeckSheet { _, _ in }
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CreateDeckSheet { _, _ in }
        .preferredColorScheme(.dark)
}
