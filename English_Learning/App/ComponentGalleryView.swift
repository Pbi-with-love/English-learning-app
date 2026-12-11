import SwiftUI

#if DEBUG
/// Debug-only gallery showcasing every Spec 001 shared component in a 393×852 mobile frame.
struct ComponentGalleryView: View {
    @State private var selectedTab: AppTab = .cards
    @State private var step: Int = 3
    @State private var isAddSheetPresented = false

    private enum Metrics {
        static let phoneWidth: CGFloat = 393
        static let phoneHeight: CGFloat = 852
    }

    private var sampleCard: CardItem {
        MockData.cards[0]
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text("Component gallery")
                        .font(AppTypography.headlineLg)
                        .foregroundStyle(AppColors.onSurface)

                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        sectionHeader("Progress header")
                        ProgressHeader(
                            onClose: { step = step == 3 ? 1 : 3 },
                            current: step,
                            total: 8
                        )
                    }

                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        sectionHeader("Buttons & icons")
                        PrimaryButton(title: "Start lesson", systemImage: "play.fill") {}
                            .accessibilityIdentifier("gallery.primaryButton")

                        PrimaryButton(title: "Continue") {}
                            .disabled(true)
                            .accessibilityIdentifier("gallery.disabledButton")

                        SecondaryButton(title: "Cancel") {}
                            .accessibilityIdentifier("gallery.secondaryButton")

                        HStack(spacing: AppSpacing.sm) {
                            IconButton(systemImage: "gearshape", accessibilityLabel: "Settings") {}
                            IconButton(systemImage: "speaker.wave.2", accessibilityLabel: "Play audio") {}
                            IconButton(systemImage: "plus", accessibilityLabel: "Add") {}
                            Spacer()
                        }
                    }

                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        sectionHeader("Chips")
                        HStack(spacing: AppSpacing.sm) {
                            Chip(text: "A2", style: .level)
                            Chip(text: "EN ↔ FI", style: .neutral)
                            Chip(text: "Mastered", style: .success)
                            Chip(text: "12 due", style: .warning)
                        }
                    }

                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        sectionHeader("Stat tiles")
                        HStack(spacing: AppSpacing.md) {
                            StatTile(value: "24", label: "Due today")
                            StatTile(value: "5 days", label: "Streak")
                        }
                    }

                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        sectionHeader("Card container")
                        CardContainer(padding: AppSpacing.md) {
                            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                                HStack(spacing: AppSpacing.sm) {
                                    Text(sampleCard.front)
                                        .font(AppTypography.targetLg)
                                        .foregroundStyle(AppColors.onSurface)

                                    Spacer()

                                    Chip(text: "New", style: .level)
                                }

                                Text(sampleCard.back)
                                    .font(AppTypography.bodyMd)
                                    .foregroundStyle(AppColors.onSurfaceVariant)

                                if let example = sampleCard.example {
                                    Text(example)
                                        .font(AppTypography.bodySm)
                                        .foregroundStyle(AppColors.onSurfaceVariant)
                                }
                            }
                        }
                    }

                    SecondaryButton(title: "Preview Add to flashcards") {
                        isAddSheetPresented = true
                    }
                    .accessibilityIdentifier("gallery.openAddSheet")
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.md)
                .padding(.bottom, AppSpacing.lg)
            }

            BottomTabBar(selection: $selectedTab)
        }
        .frame(width: Metrics.phoneWidth, height: Metrics.phoneHeight)
        .background(AppColors.surface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("gallery.root")
        .sheet(isPresented: $isAddSheetPresented) {
            AddToFlashcardsSheet(
                draft: MockData.sampleDraft,
                decks: MockData.decks,
                onClose: { isAddSheetPresented = false },
                onAdd: { _ in isAddSheetPresented = false }
            )
            .frame(width: Metrics.phoneWidth)
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(AppTypography.labelMd)
            .foregroundStyle(AppColors.onSurfaceVariant)
    }
}

#Preview("Light") {
    ComponentGalleryView()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ComponentGalleryView()
        .preferredColorScheme(.dark)
}
#endif
