import SwiftUI

/// Root view for the Read tab listing CEFR-filterable reading passages and quiz completion badges.
struct ReadRootView: View {
    @Environment(AppSettings.self) private var settings
    @State private var store: ParagraphsStore
    @State private var selectedParagraph: ParagraphItem?

    @MainActor
    init(store: ParagraphsStore? = nil) {
        _store = State(initialValue: store ?? ParagraphsStore())
    }

    private enum Metrics {
        static let filterMinHeight: CGFloat = 44
        static let emptyIconSize: CGFloat = 36
        static let borderWidth: CGFloat = 1
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.md)
                .padding(.bottom, AppSpacing.sm)
                .background(AppColors.surfaceContainerLow)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(AppColors.outlineVariant.opacity(0.6))
                        .frame(height: Metrics.borderWidth)
                }

            ScrollView {
                VStack(spacing: AppSpacing.md) {
                    if store.filteredParagraphs.isEmpty {
                        emptyState
                            .padding(.top, AppSpacing.lg)
                    } else {
                        ForEach(store.filteredParagraphs) { item in
                            paragraphCard(for: item)
                        }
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
        .accessibilityIdentifier("root.read")
        .navigationDestination(item: $selectedParagraph) { paragraph in
            ParagraphReaderView(paragraph: paragraph) { score in
                store.recordScore(score, for: paragraph.id)
                selectedParagraph = nil
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.sm) {
                Text("Read")
                    .font(AppTypography.displayLgMobile)
                    .foregroundStyle(AppColors.onSurface)

                Spacer()

                Text("\(settings.pair.source.code) → \(settings.pair.target.code)")
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.nordicTeal)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.xs)
                    .background(
                        Capsule()
                            .fill(AppColors.tealTint)
                    )
                    .accessibilityLabel("Learning \(settings.pair.sourceLabel) to \(settings.pair.targetLabel)")
            }

            levelFilterBar
        }
    }

    private var levelFilterBar: some View {
        HStack(spacing: AppSpacing.xs) {
            ForEach(ParagraphLevelFilter.allFilters, id: \.self) { filter in
                let isSelected = store.selectedFilter == filter
                Button {
                    store.selectFilter(filter)
                } label: {
                    Text(filter.title)
                        .font(AppTypography.labelSm)
                        .foregroundStyle(isSelected ? AppColors.primary : AppColors.onSurfaceVariant)
                        .frame(maxWidth: .infinity, minHeight: Metrics.filterMinHeight)
                        .background {
                            if isSelected {
                                RoundedRectangle(cornerRadius: AppRadius.sm)
                                    .fill(AppColors.surfaceContainerLowest)
                                    .cardShadow()
                            }
                        }
                        .contentShape(RoundedRectangle(cornerRadius: AppRadius.sm))
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityLabel(filter == .all ? "All levels" : filter.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier(filter.accessibilityIdentifier)
            }
        }
        .padding(AppSpacing.xs)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(AppColors.surfaceContainer)
        )
    }

    private func paragraphCard(for item: ParagraphItem) -> some View {
        let score = store.score(for: item.id)

        return ZStack(alignment: .topTrailing) {
            Button {
                selectedParagraph = item
            } label: {
                CardContainer {
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        HStack(spacing: AppSpacing.sm) {
                            HStack(spacing: AppSpacing.xs) {
                                TopicBadge(topic: item.topic)
                                Chip(text: item.level.code, style: .level)
                            }

                            Spacer()

                            if let score {
                                ScoreBadge(score: score, total: item.questions.count)
                                    .opacity(0)
                                    .accessibilityHidden(true)
                            } else {
                                Text(item.readTime)
                                    .font(AppTypography.bodySm)
                                    .foregroundStyle(AppColors.onSurfaceVariant)
                            }
                        }

                        VStack(alignment: .leading, spacing: AppSpacing.xs) {
                            Text(item.targetTitle)
                                .font(AppTypography.targetLg)
                                .foregroundStyle(AppColors.onSurface)
                                .multilineTextAlignment(.leading)

                            Text(item.translatedTitle)
                                .font(AppTypography.bodySm)
                                .foregroundStyle(AppColors.onSurfaceVariant)
                                .multilineTextAlignment(.leading)
                        }
                    }
                }
            }
            .buttonStyle(TactileButtonStyle())
            .accessibilityIdentifier("read.card.\(item.id)")

            if let score {
                ScoreBadge(score: score, total: item.questions.count)
                    .padding(.top, AppSpacing.lg)
                    .padding(.trailing, AppSpacing.lg)
                    .allowsHitTesting(false)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(score)/\(item.questions.count)")
                    .accessibilityIdentifier("read.card.score.\(item.id)")
            }
        }
    }

    private var emptyState: some View {
        CardContainer(padding: AppSpacing.xl) {
            VStack(spacing: AppSpacing.sm) {
                Image(systemName: "book")
                    .font(.system(size: Metrics.emptyIconSize))
                    .foregroundStyle(AppColors.nordicTeal)
                    .accessibilityHidden(true)

                Text("More texts coming soon")
                    .font(AppTypography.titleMd)
                    .foregroundStyle(AppColors.onSurface)

                Text("We are preparing new \(settings.pair.targetLabel) stories for this level.")
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("read.emptyState")
    }
}

/// Topic badge styled to match the Read list mockup categories.
struct TopicBadge: View {
    let topic: ParagraphTopic

    var body: some View {
        Text(topic.rawValue)
            .font(AppTypography.labelSm)
            .foregroundStyle(foregroundColor)
            .lineLimit(1)
            .padding(.horizontal, AppSpacing.sm)
            .padding(.vertical, AppSpacing.xs)
            .background(
                Capsule()
                    .fill(backgroundColor)
            )
    }

    private var backgroundColor: Color {
        switch topic {
        case .dailyLife:
            AppColors.tealTint
        case .culture:
            AppColors.tertiaryContainer
        case .nature:
            AppColors.successContainer
        case .work:
            AppColors.secondaryContainer
        }
    }

    private var foregroundColor: Color {
        switch topic {
        case .dailyLife:
            AppColors.nordicTeal
        case .culture:
            AppColors.onTertiaryContainer
        case .nature:
            AppColors.onSuccessContainer
        case .work:
            AppColors.onSecondaryContainer
        }
    }
}

private struct ScoreBadge: View {
    let score: Int
    let total: Int

    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            Image(systemName: "checkmark.circle.fill")
                .font(AppTypography.labelSm)
                .accessibilityHidden(true)

            Text("\(score)/\(total)")
                .font(AppTypography.monoSm)
        }
        .foregroundStyle(AppColors.onSuccessContainer)
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.xs)
        .background(
            Capsule()
                .fill(AppColors.successContainer)
        )
    }
}

#Preview("Light") {
    NavigationStack {
        ReadRootView()
    }
    .environment(AppSettings())
    .frame(width: 393, height: 760)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    NavigationStack {
        ReadRootView()
    }
    .environment(AppSettings())
    .frame(width: 393, height: 760)
    .preferredColorScheme(.dark)
}
