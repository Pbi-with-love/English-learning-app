import SwiftUI

/// Dispatches the single active exercise view matching the current learner turn.
struct RoleplayExerciseDockContent: View {
    let turn: RoleplayTurn
    let model: LessonPlayerModel

    var body: some View {
        switch turn.type {
        case .chooseReply:
            ChooseReplyExerciseView(
                options: turn.options ?? [],
                selectedIndex: model.selectedOptionIndex,
                onSelect: model.selectOption
            )
        case .fillBlank:
            FillBlankExerciseView(
                prompt: turn.prompt ?? "",
                options: turn.options ?? [],
                selectedIndex: model.selectedOptionIndex,
                onSelect: model.selectOption,
                onClear: model.clearFillBlank
            )
        case .wordBank:
            WordBankExerciseView(
                prompt: turn.prompt ?? "",
                placedWords: model.placedWords,
                availableWords: model.availableWordPool,
                onAddWord: model.addWordToBank,
                onRemoveWord: model.removeWordFromBank
            )
        case .listenChoose:
            ListenChooseExerciseView(
                prompt: turn.prompt ?? "Listen and choose",
                options: turn.options ?? [],
                selectedIndex: model.selectedOptionIndex,
                onSelect: model.selectOption
            )
        case .matchPairs:
            MatchPairsExerciseView(
                prompt: turn.prompt ?? "Match each word with its meaning",
                leftPairs: turn.pairs ?? [],
                rightPairs: model.shuffledRightPairs,
                selectedLeftId: model.selectedLeftPairId,
                matchedIds: model.matchedPairIds,
                hasMismatch: model.lastMatchMismatch,
                onSelectLeft: model.selectMatchLeft,
                onSelectRight: { pairId in _ = model.selectMatchRight(pairId) }
            )
        case nil:
            EmptyView()
        }
    }
}

// MARK: - 1. Choose Reply

private struct ChooseReplyExerciseView: View {
    let options: [String]
    let selectedIndex: Int?
    let onSelect: (Int) -> Void

    private enum Metrics {
        static let minOptionHeight: CGFloat = 44
        static let selectedBorderWidth: CGFloat = 2
        static let defaultBorderWidth: CGFloat = 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("Choose your reply")
                .font(AppTypography.labelMd)
                .foregroundStyle(AppColors.onSurfaceVariant)

            VStack(spacing: AppSpacing.sm) {
                ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                    let isSelected = selectedIndex == index
                    Button {
                        onSelect(index)
                    } label: {
                        HStack(spacing: AppSpacing.sm) {
                            Text(option)
                                .font(AppTypography.targetLg)
                                .foregroundStyle(AppColors.onSurface)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)

                            Spacer(minLength: 0)

                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.primary)
                                    .accessibilityHidden(true)
                            }
                        }
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.md)
                        .frame(maxWidth: .infinity, minHeight: Metrics.minOptionHeight, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.md)
                                .fill(isSelected ? AppColors.primaryContainer.opacity(0.5) : AppColors.surfaceContainerLowest)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.md)
                                .stroke(
                                    isSelected ? AppColors.primary : AppColors.outlineVariant,
                                    lineWidth: isSelected ? Metrics.selectedBorderWidth : Metrics.defaultBorderWidth
                                )
                        )
                        .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
                    }
                    .buttonStyle(TactileButtonStyle())
                    .accessibilityIdentifier("lesson.choose.option.\(index)")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }
}

// MARK: - 2. Fill Blank

private struct FillBlankExerciseView: View {
    let prompt: String
    let options: [String]
    let selectedIndex: Int?
    let onSelect: (Int) -> Void
    let onClear: () -> Void

    private enum Metrics {
        static let slotMinWidth: CGFloat = 96
        static let minTapHeight: CGFloat = 44
        static let selectedBorderWidth: CGFloat = 2
        static let defaultBorderWidth: CGFloat = 1
    }

    private var promptParts: (prefix: String, suffix: String) {
        if let range = prompt.range(of: "___") {
            let prefix = String(prompt[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
            let suffix = String(prompt[range.upperBound...]).trimmingCharacters(in: .whitespaces)
            return (prefix, suffix)
        }
        return (prompt, "")
    }

    private var selectedWord: String? {
        guard let selectedIndex, options.indices.contains(selectedIndex) else { return nil }
        return options[selectedIndex]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Complete the sentence")
                .font(AppTypography.labelMd)
                .foregroundStyle(AppColors.onSurfaceVariant)

            FlowLayout(horizontalSpacing: AppSpacing.sm, verticalSpacing: AppSpacing.xs) {
                if !promptParts.prefix.isEmpty {
                    Text(promptParts.prefix)
                        .font(AppTypography.targetLg)
                        .foregroundStyle(AppColors.onSurface)
                }

                Button(action: onClear) {
                    Text(selectedWord ?? "____")
                        .font(AppTypography.targetLg)
                        .foregroundStyle(selectedWord == nil ? AppColors.onSurfaceVariant : AppColors.primary)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.xs)
                        .frame(minWidth: Metrics.slotMinWidth, minHeight: Metrics.minTapHeight)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.sm)
                                .fill(AppColors.surfaceContainerLowest)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.sm)
                                .stroke(
                                    selectedWord == nil ? AppColors.outlineVariant : AppColors.primary,
                                    lineWidth: selectedWord == nil ? Metrics.defaultBorderWidth : Metrics.selectedBorderWidth
                                )
                        )
                        .contentShape(RoundedRectangle(cornerRadius: AppRadius.sm))
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityIdentifier("lesson.fill.slot")
                .accessibilityLabel(selectedWord.map { "Selected word: \($0). Tap to clear" } ?? "Blank slot")

                if !promptParts.suffix.isEmpty {
                    Text(promptParts.suffix)
                        .font(AppTypography.targetLg)
                        .foregroundStyle(AppColors.onSurface)
                }
            }
            .padding(AppSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(AppColors.surfaceContainerLow)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .stroke(AppColors.outlineVariant.opacity(0.6), lineWidth: Metrics.defaultBorderWidth)
            )

            FlowLayout(horizontalSpacing: AppSpacing.sm, verticalSpacing: AppSpacing.sm) {
                ForEach(Array(options.enumerated()), id: \.offset) { index, word in
                    let isSelected = selectedIndex == index
                    Button {
                        onSelect(index)
                    } label: {
                        Text(word)
                            .font(AppTypography.labelLg)
                            .foregroundStyle(isSelected ? AppColors.onPrimaryContainer : AppColors.onSurface)
                            .padding(.horizontal, AppSpacing.md)
                            .padding(.vertical, AppSpacing.sm)
                            .frame(minHeight: Metrics.minTapHeight)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.md)
                                    .fill(isSelected ? AppColors.primaryContainer : AppColors.surfaceContainerLowest)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: AppRadius.md)
                                    .stroke(
                                        isSelected ? AppColors.primary : AppColors.outlineVariant,
                                        lineWidth: isSelected ? Metrics.selectedBorderWidth : Metrics.defaultBorderWidth
                                    )
                            )
                            .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
                    }
                    .buttonStyle(TactileButtonStyle())
                    .accessibilityIdentifier("lesson.fill.chip.\(index)")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }
}

// MARK: - 3. Word Bank

private struct WordBankExerciseView: View {
    let prompt: String
    let placedWords: [String]
    let availableWords: [String]
    let onAddWord: (String) -> Void
    let onRemoveWord: (Int) -> Void

    private enum Metrics {
        static let answerMinHeight: CGFloat = 60
        static let minTapHeight: CGFloat = 44
        static let borderWidth: CGFloat = 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text(prompt)
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurface)
                .fixedSize(horizontal: false, vertical: true)

            ZStack(alignment: .leading) {
                if placedWords.isEmpty {
                    Text("Tap words below to build your reply")
                        .font(AppTypography.bodySm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .padding(.horizontal, AppSpacing.sm)
                } else {
                    FlowLayout(horizontalSpacing: AppSpacing.sm, verticalSpacing: AppSpacing.sm) {
                        ForEach(Array(placedWords.enumerated()), id: \.offset) { index, word in
                            Button {
                                onRemoveWord(index)
                            } label: {
                                wordChipLabel(word, isPlaced: true)
                            }
                            .buttonStyle(TactileButtonStyle())
                            .accessibilityIdentifier("lesson.bank.placed.\(index)")
                            .accessibilityLabel("\(word), remove")
                        }
                    }
                }
            }
            .padding(AppSpacing.sm)
            .frame(maxWidth: .infinity, minHeight: Metrics.answerMinHeight, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(AppColors.surfaceContainerLow)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .stroke(AppColors.outlineVariant.opacity(0.7), lineWidth: Metrics.borderWidth)
            )

            FlowLayout(horizontalSpacing: AppSpacing.sm, verticalSpacing: AppSpacing.sm) {
                ForEach(Array(availableWords.enumerated()), id: \.offset) { _, word in
                    Button {
                        onAddWord(word)
                    } label: {
                        wordChipLabel(word, isPlaced: false)
                    }
                    .buttonStyle(TactileButtonStyle())
                    .accessibilityIdentifier("lesson.bank.pool.\(word)")
                    .accessibilityLabel("\(word), add")
                }
            }
        }
    }

    private func wordChipLabel(_ word: String, isPlaced: Bool) -> some View {
        Text(word)
            .font(AppTypography.labelLg)
            .foregroundStyle(AppColors.onSurface)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm)
            .frame(minHeight: Metrics.minTapHeight)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(AppColors.surfaceContainerLowest)
                    .cardShadow()
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .stroke(isPlaced ? AppColors.primary : AppColors.outlineVariant, lineWidth: Metrics.borderWidth)
            )
            .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
    }
}

// MARK: - 4. Listen & Choose

private struct ListenChooseExerciseView: View {
    let prompt: String
    let options: [String]
    let selectedIndex: Int?
    let onSelect: (Int) -> Void

    @State private var isPlayingNormal = false
    @State private var isPlayingSlow = false

    private enum Metrics {
        static let playSize: CGFloat = 56
        static let slowSize: CGFloat = 44
        static let minOptionHeight: CGFloat = 44
        static let selectedBorderWidth: CGFloat = 2
        static let defaultBorderWidth: CGFloat = 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text(prompt)
                .font(AppTypography.labelMd)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: AppSpacing.md) {
                Spacer()

                Button {
                    triggerMockPlayback(slow: false)
                } label: {
                    ZStack {
                        Circle()
                            .fill(AppColors.primary)
                            .cardShadow()

                        Text(Image(systemName: isPlayingNormal ? "waveform" : "speaker.wave.2.fill"))
                            .font(AppTypography.headlineMd)
                            .foregroundStyle(AppColors.onPrimary)
                    }
                    .frame(width: Metrics.playSize, height: Metrics.playSize)
                    .contentShape(Circle())
                    .accessibilityHidden(true)
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityLabel("Play audio")
                .accessibilityIdentifier("lesson.listen.play")

                Button {
                    triggerMockPlayback(slow: true)
                } label: {
                    ZStack {
                        Circle()
                            .fill(isPlayingSlow ? AppColors.primaryContainer : AppColors.surfaceContainer)

                        Circle()
                            .stroke(AppColors.outlineVariant, lineWidth: Metrics.defaultBorderWidth)

                        Text(Image(systemName: "tortoise.fill"))
                            .font(AppTypography.titleMd)
                            .foregroundStyle(AppColors.primary)
                    }
                    .frame(width: Metrics.slowSize, height: Metrics.slowSize)
                    .contentShape(Circle())
                    .accessibilityHidden(true)
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityLabel("Play slowly")
                .accessibilityIdentifier("lesson.listen.slow")

                Spacer()
            }

            VStack(spacing: AppSpacing.sm) {
                ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                    let isSelected = selectedIndex == index
                    Button {
                        onSelect(index)
                    } label: {
                        HStack(spacing: AppSpacing.sm) {
                            Text(option)
                                .font(AppTypography.bodyMd.weight(.semibold))
                                .foregroundStyle(AppColors.onSurface)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)

                            Spacer(minLength: 0)

                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.primary)
                                    .accessibilityHidden(true)
                            }
                        }
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.sm)
                        .frame(maxWidth: .infinity, minHeight: Metrics.minOptionHeight, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.md)
                                .fill(isSelected ? AppColors.primaryContainer.opacity(0.5) : AppColors.surfaceContainerLowest)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.md)
                                .stroke(
                                    isSelected ? AppColors.primary : AppColors.outlineVariant,
                                    lineWidth: isSelected ? Metrics.selectedBorderWidth : Metrics.defaultBorderWidth
                                )
                        )
                        .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
                    }
                    .buttonStyle(TactileButtonStyle())
                    .accessibilityIdentifier("lesson.listen.option.\(index)")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }

    private func triggerMockPlayback(slow: Bool) {
        if slow {
            isPlayingSlow = true
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(700))
                isPlayingSlow = false
            }
        } else {
            isPlayingNormal = true
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(700))
                isPlayingNormal = false
            }
        }
    }
}

// MARK: - 5. Match Pairs

private struct MatchPairsExerciseView: View {
    let prompt: String
    let leftPairs: [MatchPair]
    let rightPairs: [MatchPair]
    let selectedLeftId: String?
    let matchedIds: Set<String>
    let hasMismatch: Bool
    let onSelectLeft: (String) -> Void
    let onSelectRight: (String) -> Void

    private enum Metrics {
        static let minTileHeight: CGFloat = 44
        static let selectedBorderWidth: CGFloat = 2
        static let matchedBorderWidth: CGFloat = 1.5
        static let defaultBorderWidth: CGFloat = 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text(hasMismatch ? "Not a match — try another pair" : prompt)
                .font(AppTypography.labelMd)
                .foregroundStyle(hasMismatch ? AppColors.error : AppColors.onSurfaceVariant)
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .top, spacing: AppSpacing.sm) {
                VStack(spacing: AppSpacing.sm) {
                    ForEach(leftPairs) { pair in
                        let isMatched = matchedIds.contains(pair.id)
                        let isSelected = selectedLeftId == pair.id
                        Button {
                            onSelectLeft(pair.id)
                        } label: {
                            pairTileContent(
                                text: pair.target,
                                isTargetLanguage: true,
                                isSelected: isSelected,
                                isMatched: isMatched
                            )
                        }
                        .disabled(isMatched)
                        .buttonStyle(TactileButtonStyle())
                        .accessibilityIdentifier("lesson.match.left.\(pair.id)")
                        .accessibilityValue(isMatched ? "Matched" : (isSelected ? "Selected" : "Unmatched"))
                    }
                }

                VStack(spacing: AppSpacing.sm) {
                    ForEach(rightPairs) { pair in
                        let isMatched = matchedIds.contains(pair.id)
                        Button {
                            onSelectRight(pair.id)
                        } label: {
                            pairTileContent(
                                text: pair.meaning,
                                isTargetLanguage: false,
                                isSelected: false,
                                isMatched: isMatched
                            )
                        }
                        .disabled(isMatched)
                        .buttonStyle(TactileButtonStyle())
                        .accessibilityIdentifier("lesson.match.right.\(pair.id)")
                        .accessibilityValue(isMatched ? "Matched" : "Unmatched")
                    }
                }
            }
        }
    }

    private func pairTileContent(
        text: String,
        isTargetLanguage: Bool,
        isSelected: Bool,
        isMatched: Bool
    ) -> some View {
        HStack(spacing: AppSpacing.xs) {
            Text(text)
                .font(isTargetLanguage ? AppTypography.labelLg : AppTypography.bodyMd)
                .foregroundStyle(foregroundColor(isSelected: isSelected, isMatched: isMatched))
                .lineLimit(1)
                .minimumScaleFactor(0.85)

            Spacer(minLength: 0)

            if isMatched {
                Image(systemName: "checkmark.circle.fill")
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.success)
                    .accessibilityHidden(true)
            } else if isSelected {
                Image(systemName: "arrow.right.circle.fill")
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.primary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .frame(maxWidth: .infinity, minHeight: Metrics.minTileHeight, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(backgroundColor(isSelected: isSelected, isMatched: isMatched))
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .stroke(
                    borderColor(isSelected: isSelected, isMatched: isMatched),
                    lineWidth: borderWidth(isSelected: isSelected, isMatched: isMatched)
                )
        )
        .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
    }

    private func foregroundColor(isSelected: Bool, isMatched: Bool) -> Color {
        if isMatched { return AppColors.onSuccessContainer }
        if isSelected { return AppColors.onPrimaryContainer }
        return AppColors.onSurface
    }

    private func backgroundColor(isSelected: Bool, isMatched: Bool) -> Color {
        if isMatched { return AppColors.successContainer.opacity(0.6) }
        if isSelected { return AppColors.primaryContainer.opacity(0.55) }
        return AppColors.surfaceContainerLowest
    }

    private func borderColor(isSelected: Bool, isMatched: Bool) -> Color {
        if isMatched { return AppColors.success }
        if isSelected { return AppColors.primary }
        return AppColors.outlineVariant
    }

    private func borderWidth(isSelected: Bool, isMatched: Bool) -> CGFloat {
        if isSelected { return Metrics.selectedBorderWidth }
        if isMatched { return Metrics.matchedBorderWidth }
        return Metrics.defaultBorderWidth
    }
}

// MARK: - Wrapping Flow Layout

/// Left-to-right wrapping layout that keeps word chips from clipping horizontally on mobile widths.
struct FlowLayout: Layout {
    var horizontalSpacing: CGFloat = AppSpacing.sm
    var verticalSpacing: CGFloat = AppSpacing.sm

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rows: [[CGSize]] = [[]]
        var currentRowWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let needed = rows[rows.count - 1].isEmpty ? size.width : horizontalSpacing + size.width
            if currentRowWidth + needed > maxWidth, !rows[rows.count - 1].isEmpty {
                rows.append([size])
                currentRowWidth = size.width
            } else {
                rows[rows.count - 1].append(size)
                currentRowWidth += needed
            }
        }

        var totalHeight: CGFloat = 0
        var widestRow: CGFloat = 0

        for (index, row) in rows.enumerated() where !row.isEmpty {
            let rowWidth = row.reduce(0) { $0 + $1.width } + CGFloat(max(row.count - 1, 0)) * horizontalSpacing
            let rowHeight = row.map(\.height).max() ?? 0
            widestRow = max(widestRow, rowWidth)
            totalHeight += rowHeight
            if index < rows.count - 1 {
                totalHeight += verticalSpacing
            }
        }

        let resolvedWidth = proposal.width ?? widestRow
        return CGSize(width: resolvedWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var rows: [(indices: [Int], height: CGFloat)] = [([], 0)]
        var currentRowWidth: CGFloat = 0

        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(.unspecified)
            let needed = rows[rows.count - 1].indices.isEmpty ? size.width : horizontalSpacing + size.width
            if currentRowWidth + needed > bounds.width, !rows[rows.count - 1].indices.isEmpty {
                rows.append(([index], size.height))
                currentRowWidth = size.width
            } else {
                rows[rows.count - 1].indices.append(index)
                rows[rows.count - 1].height = max(rows[rows.count - 1].height, size.height)
                currentRowWidth += needed
            }
        }

        var y = bounds.minY
        for row in rows where !row.indices.isEmpty {
            var x = bounds.minX
            for index in row.indices {
                let subview = subviews[index]
                let size = subview.sizeThatFits(.unspecified)
                let yOffset = (row.height - size.height) / 2
                subview.place(at: CGPoint(x: x, y: y + yOffset), proposal: ProposedViewSize(size))
                x += size.width + horizontalSpacing
            }
            y += row.height + verticalSpacing
        }
    }
}

#Preview("Light — Word Bank") {
    let model = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
    WordBankExerciseView(
        prompt: "Build: 'I would like a cinnamon bun too.'",
        placedWords: ["Haluaisin"],
        availableWords: ["myös", "korvapuustin.", "kahvin", "minulla"],
        onAddWord: { _ in },
        onRemoveWord: { _ in }
    )
    .padding(AppSpacing.lg)
    .background(AppColors.surfaceContainerLowest)
    .frame(width: 393)
    .preferredColorScheme(.light)
    .onAppear { _ = model }
}

#Preview("Dark — Match Pairs") {
    MatchPairsExerciseView(
        prompt: "Match each Finnish word with its English meaning",
        leftPairs: RoleplayMock.buyingCoffeeLesson.turns[9].pairs ?? [],
        rightPairs: Array((RoleplayMock.buyingCoffeeLesson.turns[9].pairs ?? []).reversed()),
        selectedLeftId: "pair-kauramaito",
        matchedIds: ["pair-kahvi"],
        hasMismatch: false,
        onSelectLeft: { _ in },
        onSelectRight: { _ in }
    )
    .padding(AppSpacing.lg)
    .background(AppColors.surfaceContainerLowest)
    .frame(width: 393)
    .preferredColorScheme(.dark)
}
