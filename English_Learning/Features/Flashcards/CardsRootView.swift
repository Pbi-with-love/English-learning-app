import SwiftUI

/// Root view for the Cards (Flashcards + FSRS) tab displaying Today's queue, My decks, and Recommended decks.
struct CardsRootView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.openSettings) private var openSettings
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var model: DeckListModel
    @State private var isCreateDeckPresented = false
    @State private var selectedDeckID: String?
    @State private var isReviewAllPresented = false

    @MainActor
    init(model: DeckListModel? = nil) {
        _model = State(initialValue: model ?? DeckListModel())
    }

    private enum Metrics {
        static let headerButtonSpacing: CGFloat = AppSpacing.sm
        static let badgeSize: CGFloat = 44
        static let boltBadgeSize: CGFloat = 40
        static let emptyIconSize: CGFloat = 64
        static let pillDotSize: CGFloat = 8
        static let recommendedWidth: CGFloat = 224
        static let recommendedBannerHeight: CGFloat = 64
        static let minTouchHeight: CGFloat = 44
        static let borderWidth: CGFloat = 1
    }

    private var isDeckDetailPresented: Binding<Bool> {
        Binding(
            get: { selectedDeckID != nil },
            set: { if !$0 { selectedDeckID = nil } }
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
                .overlay(AppColors.outlineVariant.opacity(0.6))

            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    if model.isEmpty {
                        emptyStateView
                    } else {
                        queueHeroCard
                        myDecksSection
                        recommendedDecksSection
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.lg)
                .padding(.bottom, AppSpacing.xxl)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.surface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("root.cards")
        .sheet(isPresented: $isCreateDeckPresented) {
            CreateDeckSheet { name, icon in
                model.addDeck(name: name, systemImage: icon, pair: settings.pair)
            }
        }
        .navigationDestination(isPresented: isDeckDetailPresented) {
            if let selectedDeckID, let deck = model.deck(withId: selectedDeckID) {
                DeckDetailView(
                    deck: deck,
                    allDecks: model.decks,
                    onDeckChange: { updatedDeck in
                        model.updateDeck(updatedDeck)
                    },
                    onMoveCard: { card, createReverse, targetDeckId in
                        moveCard(card, createReverse: createReverse, to: targetDeckId)
                    },
                    onReturnToDecks: {
                        self.selectedDeckID = nil
                    }
                )
            }
        }
        .navigationDestination(isPresented: $isReviewAllPresented) {
            ReviewSessionView(
                deckName: "Today's queue",
                cards: model.allReviewCards(),
                onDone: {
                    isReviewAllPresented = false
                }
            )
        }
        .animation(AppMotion.sheetEnter(reduceMotion: reduceMotion), value: isCreateDeckPresented)
    }

    private var header: some View {
        HStack(spacing: Metrics.headerButtonSpacing) {
            Text("Cards")
                .font(AppTypography.displayLgMobile)
                .foregroundStyle(AppColors.onSurface)

            Spacer()

            IconButton(
                systemImage: "gearshape",
                accessibilityLabel: "Settings",
                action: openSettings
            )
            .accessibilityIdentifier("cards.settingsButton")

            IconButton(
                systemImage: "plus",
                accessibilityLabel: "Create new deck"
            ) {
                isCreateDeckPresented = true
            }
            .accessibilityIdentifier("cards.newDeckButton")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
        .background(colorScheme == .dark ? AppColors.surface : AppColors.surfaceContainerLow)
    }

    private var emptyStateView: some View {
        CardContainer {
            VStack(spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(AppColors.primaryContainer)
                        .frame(width: Metrics.emptyIconSize, height: Metrics.emptyIconSize)

                    Image(systemName: "rectangle.on.rectangle")
                        .font(AppTypography.headlineLg)
                        .foregroundStyle(AppColors.onPrimaryContainer)
                }
                .accessibilityHidden(true)

                Text("No decks yet")
                    .font(AppTypography.headlineMd)
                    .foregroundStyle(AppColors.onSurface)

                Text("Create your first deck to start building Finnish and English flashcards with FSRS spaced repetition.")
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .multilineTextAlignment(.center)

                PrimaryButton(title: "Create deck", systemImage: "plus") {
                    isCreateDeckPresented = true
                }
                .accessibilityIdentifier("cards.createDeckButton")
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppSpacing.lg)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("cards.emptyState")
    }

    private var queueHeroCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(alignment: .top, spacing: AppSpacing.sm) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Today's FSRS queue")
                        .font(AppTypography.labelMd)
                        .foregroundStyle(heroSubtitleColor)

                    Text("Due today: \(model.totalDueCount) cards")
                        .font(AppTypography.headlineLg)
                        .foregroundStyle(heroTitleColor)
                        .monospacedDigit()
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(AppColors.warmYellow)
                        .frame(width: Metrics.boltBadgeSize, height: Metrics.boltBadgeSize)

                    Image(systemName: "bolt.fill")
                        .font(AppTypography.titleMd)
                        .foregroundStyle(boltIconColor)
                }
                .accessibilityHidden(true)
            }

            HStack(spacing: AppSpacing.sm) {
                queueBreakdownPill(
                    label: "New \(model.newCount)",
                    dotColor: AppColors.nordicSky,
                    textColor: AppColors.primary,
                    background: AppColors.surfaceContainerLowest
                )
                queueBreakdownPill(
                    label: "Learning \(model.learningCount)",
                    dotColor: AppColors.warmAmber,
                    textColor: AppColors.onSecondaryContainer,
                    background: AppColors.secondaryContainer
                )
                queueBreakdownPill(
                    label: "Review \(model.reviewCount)",
                    dotColor: AppColors.successGreen,
                    textColor: AppColors.onSuccessContainer,
                    background: AppColors.successContainer
                )
            }

            Button {
                isReviewAllPresented = true
            } label: {
                Text("Review all")
                    .font(AppTypography.labelLg)
                    .foregroundStyle(AppColors.primary)
                    .frame(maxWidth: .infinity, minHeight: Metrics.minTouchHeight)
                    .padding(.vertical, AppSpacing.xs)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(AppColors.surfaceContainerLowest)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
            }
            .buttonStyle(TactileButtonStyle())
            .disabled(model.allReviewCards().isEmpty)
            .accessibilityIdentifier("cards.reviewAllButton")
        }
        .padding(AppSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(heroGradient)
                .cardShadow()
        )
    }

    private func queueBreakdownPill(
        label: String,
        dotColor: Color,
        textColor: Color,
        background: Color
    ) -> some View {
        HStack(spacing: AppSpacing.xs) {
            Circle()
                .fill(dotColor)
                .frame(width: Metrics.pillDotSize, height: Metrics.pillDotSize)
                .accessibilityHidden(true)

            Text(label)
                .font(AppTypography.labelSm)
                .foregroundStyle(textColor)
                .monospacedDigit()
                .lineLimit(1)
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.xs)
        .background(
            Capsule()
                .fill(background)
        )
    }

    private var myDecksSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.sm) {
                Text("My decks")
                    .font(AppTypography.titleMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer()

                Text("\(model.decks.count) decks")
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .monospacedDigit()
            }

            VStack(spacing: AppSpacing.sm) {
                ForEach(model.decks) { deck in
                    deckRow(deck)
                }
            }
        }
    }

    private func deckRow(_ deck: FlashcardDeck) -> some View {
        Button {
            selectedDeckID = deck.id
        } label: {
            CardContainer(padding: AppSpacing.md) {
                HStack(spacing: AppSpacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(deckTileBackground(for: deck.accent))
                            .frame(width: Metrics.badgeSize, height: Metrics.badgeSize)

                        Image(systemName: deck.systemImage)
                            .font(AppTypography.titleMd)
                            .foregroundStyle(deckTileForeground(for: deck.accent))
                    }
                    .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text(deck.name)
                            .font(AppTypography.titleMd)
                            .foregroundStyle(AppColors.onSurface)
                            .lineLimit(1)

                        HStack(spacing: AppSpacing.sm) {
                            Text("\(deck.displayCardCount) cards")
                                .font(AppTypography.bodySm)
                                .foregroundStyle(AppColors.onSurfaceVariant)
                                .monospacedDigit()

                            Text(deck.pair.shortLabel)
                                .font(AppTypography.monoSm)
                                .foregroundStyle(deckPairColor(for: deck.accent))
                        }
                    }

                    Spacer(minLength: AppSpacing.sm)

                    Chip(text: "\(deck.dueCount) due", style: .warning)
                }
                .frame(minHeight: Metrics.minTouchHeight)
                .contentShape(Rectangle())
            }
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityIdentifier("cards.deckRow.\(deck.id)")
    }

    private var recommendedDecksSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Recommended decks")
                .font(AppTypography.titleMd)
                .foregroundStyle(AppColors.onSurface)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: AppSpacing.md) {
                    ForEach(model.recommendedDecks) { rec in
                        recommendedDeckCard(rec)
                    }
                }
                .padding(.vertical, AppSpacing.xs)
            }
        }
    }

    private func recommendedDeckCard(_ rec: RecommendedDeck) -> some View {
        let isAdded = model.addedRecommendedIDs.contains(rec.id)

        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image(systemName: rec.systemImage)
                    .font(AppTypography.headlineMd)
                    .foregroundStyle(deckPairColor(for: rec.accent))
                    .accessibilityHidden(true)

                Spacer()

                Chip(text: rec.level.code, style: .level)
            }
            .padding(.horizontal, AppSpacing.md)
            .frame(height: Metrics.recommendedBannerHeight)
            .background(recommendedBannerGradient(for: rec.accent))

            VStack(alignment: .leading, spacing: AppSpacing.md) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(rec.name)
                        .font(AppTypography.titleMd)
                        .foregroundStyle(AppColors.onSurface)
                        .lineLimit(1)

                    Text(rec.subtitle)
                        .font(AppTypography.bodySm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Button {
                    model.addRecommendedDeck(rec, pair: settings.pair)
                } label: {
                    Text(isAdded ? "Added" : "+ Add deck")
                        .font(AppTypography.labelMd)
                        .foregroundStyle(recommendedButtonForeground(for: rec.accent))
                        .frame(maxWidth: .infinity, minHeight: Metrics.minTouchHeight)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.md)
                                .fill(recommendedButtonBackground(for: rec.accent))
                        )
                        .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
                }
                .buttonStyle(TactileButtonStyle())
                .disabled(isAdded)
                .opacity(isAdded ? 0.6 : 1)
                .accessibilityIdentifier("cards.addRecommended.\(rec.id)")
            }
            .padding(AppSpacing.md)
        }
        .frame(width: Metrics.recommendedWidth)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surfaceContainerLowest)
                .cardShadow()
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .stroke(AppColors.outlineVariant.opacity(0.6), lineWidth: Metrics.borderWidth)
        )
    }

    private func moveCard(_ card: FlashcardItem, createReverse: Bool, to targetDeckId: String) {
        guard let targetDeck = model.deck(withId: targetDeckId) else { return }
        let targetModel = DeckDetailModel(deck: targetDeck)
        targetModel.saveCard(card, createReverse: createReverse)
        model.updateDeck(targetModel.deck)
    }

    private var heroGradient: LinearGradient {
        if colorScheme == .dark {
            LinearGradient(
                colors: [AppColors.primaryContainer, AppColors.nordicBlue, AppColors.nordicTeal],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            LinearGradient(
                colors: [AppColors.primary, AppColors.nordicSky, AppColors.nordicTeal],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var heroSubtitleColor: Color {
        colorScheme == .dark ? AppColors.onPrimaryContainer : AppColors.primaryContainer
    }

    private var heroTitleColor: Color {
        colorScheme == .dark ? AppColors.onPrimaryContainer : AppColors.onPrimary
    }

    private var boltIconColor: Color {
        colorScheme == .dark ? AppColors.surfaceContainerLowest : AppColors.onSecondaryContainer
    }

    private func deckTileBackground(for accent: DeckAccent) -> Color {
        switch accent {
        case .blue:
            AppColors.primaryContainer
        case .teal:
            colorScheme == .dark ? AppColors.nordicTeal.opacity(0.32) : AppColors.tealTint
        case .terracotta:
            AppColors.tertiaryContainer
        }
    }

    private func deckTileForeground(for accent: DeckAccent) -> Color {
        switch accent {
        case .blue:
            AppColors.onPrimaryContainer
        case .teal:
            colorScheme == .dark ? AppColors.tealTint : AppColors.nordicTeal
        case .terracotta:
            AppColors.onTertiaryContainer
        }
    }

    private func deckPairColor(for accent: DeckAccent) -> Color {
        switch accent {
        case .blue:
            AppColors.primary
        case .teal:
            colorScheme == .dark ? AppColors.tealTint : AppColors.nordicTeal
        case .terracotta:
            AppColors.tertiary
        }
    }

    private func recommendedBannerGradient(for accent: DeckAccent) -> LinearGradient {
        switch accent {
        case .teal:
            LinearGradient(
                colors: [
                    colorScheme == .dark ? AppColors.nordicTeal.opacity(0.35) : AppColors.tealTint,
                    colorScheme == .dark ? AppColors.surfaceContainerHigh : AppColors.iceBlue
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .terracotta:
            LinearGradient(
                colors: [AppColors.secondaryContainer, AppColors.tertiaryContainer],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .blue:
            LinearGradient(
                colors: [
                    AppColors.primaryContainer,
                    colorScheme == .dark ? AppColors.surfaceContainerHigh : AppColors.iceBlue
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private func recommendedButtonBackground(for accent: DeckAccent) -> Color {
        switch accent {
        case .teal:
            colorScheme == .dark ? AppColors.nordicTeal.opacity(0.35) : AppColors.tealTint
        case .terracotta:
            AppColors.secondaryContainer
        case .blue:
            AppColors.primaryContainer
        }
    }

    private func recommendedButtonForeground(for accent: DeckAccent) -> Color {
        switch accent {
        case .teal:
            colorScheme == .dark ? AppColors.tealTint : AppColors.nordicTeal
        case .terracotta:
            AppColors.onSecondaryContainer
        case .blue:
            AppColors.onPrimaryContainer
        }
    }
}

#Preview("Light") {
    NavigationStack {
        CardsRootView()
    }
    .environment(AppSettings())
    .frame(width: 393, height: 760)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    NavigationStack {
        CardsRootView()
    }
    .environment(AppSettings())
    .frame(width: 393, height: 760)
    .preferredColorScheme(.dark)
}
