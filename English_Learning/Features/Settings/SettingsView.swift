import SwiftUI

/// Modal settings sheet for editing language direction, CEFR level, audio, reminders, appearance, and reset state.
struct SettingsView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var storedViewModel: SettingsViewModel?

    private enum Metrics {
        static let sheetWidth: CGFloat = 393
        static let sheetMinHeight: CGFloat = 680
    }

    var body: some View {
        let viewModel = storedViewModel ?? SettingsViewModel(settings: settings)
        settingsBody(viewModel: viewModel)
            .onAppear {
                if storedViewModel == nil {
                    storedViewModel = viewModel
                }
            }
    }

    @ViewBuilder
    private func settingsBody(viewModel: SettingsViewModel) -> some View {
        @Bindable var bindableVM = viewModel

        VStack(spacing: 0) {
            SettingsHeaderView {
                dismiss()
            }

            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    learningSection(viewModel: viewModel)
                    audioSection(viewModel: bindableVM)
                    preferencesSection(viewModel: bindableVM)
                    dataAndAboutSection(viewModel: viewModel)
                }
                .padding(AppSpacing.lg)
            }
            .scrollIndicators(.hidden)
        }
        .frame(width: Metrics.sheetWidth)
        .frame(minHeight: Metrics.sheetMinHeight, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [AppColors.surfaceContainerLow, AppColors.surface],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .hidesTabBar(true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("settings.root")
        .sheet(isPresented: $bindableVM.isLanguagePickerPresented) {
            SettingsPickerSheet(title: "Language pair") {
                LanguageDirectionSelectionList(
                    selectedPair: viewModel.pair,
                    identifierPrefix: "settings.direction"
                ) { pair in
                    viewModel.updatePair(pair)
                    viewModel.isLanguagePickerPresented = false
                }
            }
        }
        .sheet(isPresented: $bindableVM.isLevelPickerPresented) {
            SettingsPickerSheet(title: "Level") {
                CEFRLevelSelectionList(
                    selectedLevel: viewModel.level,
                    identifierPrefix: "settings.level"
                ) { level in
                    viewModel.updateLevel(level)
                    viewModel.isLevelPickerPresented = false
                }
            }
        }
        .confirmationDialog(
            "Reset all progress?",
            isPresented: $bindableVM.isResetConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button("Reset progress", role: .destructive) {
                viewModel.confirmResetProgress()
                dismiss()
            }
            .accessibilityIdentifier("settings.confirmResetButton")

            Button("Cancel", role: .cancel) {
                viewModel.cancelResetProgress()
            }
        } message: {
            Text("This resets your onboarding state so you can choose your language pair and level again.")
        }
    }

    private func learningSection(viewModel: SettingsViewModel) -> some View {
        SettingsSectionGroup(title: "Learning") {
            navigationRow(
                title: "Language pair",
                identifier: "settings.languagePairRow",
                action: { viewModel.isLanguagePickerPresented = true }
            ) {
                Text(viewModel.pairBadgeText)
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.onPrimaryContainer)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.xs)
                    .background(Capsule().fill(AppColors.primaryContainer))
            }

            rowDivider

            navigationRow(
                title: "Level",
                identifier: "settings.levelRow",
                action: { viewModel.isLevelPickerPresented = true }
            ) {
                Chip(text: viewModel.level.code, style: .level)
            }

            rowDivider

            SettingsStepperRow(
                title: "Daily new cards",
                value: viewModel.dailyNewCards,
                canDecrement: viewModel.canDecrementDailyNewCards,
                canIncrement: viewModel.canIncrementDailyNewCards,
                identifierPrefix: "settings.dailyNewCards",
                onDecrement: { viewModel.decrementDailyNewCards() },
                onIncrement: { viewModel.incrementDailyNewCards() }
            )

            rowDivider

            SettingsStepperRow(
                title: "Daily review limit",
                value: viewModel.dailyReviewLimit,
                canDecrement: viewModel.canDecrementDailyReviewLimit,
                canIncrement: viewModel.canIncrementDailyReviewLimit,
                identifierPrefix: "settings.dailyReviewLimit",
                onDecrement: { viewModel.decrementDailyReviewLimit() },
                onIncrement: { viewModel.incrementDailyReviewLimit() }
            )
        }
    }

    private func audioSection(viewModel: SettingsViewModel) -> some View {
        @Bindable var bindableVM = viewModel
        return SettingsSectionGroup(title: "Audio") {
            HStack(spacing: AppSpacing.sm) {
                Text("Auto-play audio")
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer(minLength: AppSpacing.sm)

                Toggle("Auto-play audio", isOn: $bindableVM.autoPlayAudio)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .tint(AppColors.success)
                    .accessibilityIdentifier("settings.autoPlayToggle")
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.sm)
            .frame(minHeight: 48)

            rowDivider

            HStack(spacing: AppSpacing.sm) {
                Text("Speech speed")
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer(minLength: AppSpacing.sm)

                SettingsSegmentedControl(
                    options: SpeechSpeed.allCases,
                    selection: viewModel.speechSpeed,
                    labelForOption: { $0.label },
                    identifierForOption: { "settings.speechSpeed.\($0.rawValue)" }
                ) { speed in
                    withTapAnimation {
                        viewModel.updateSpeechSpeed(speed)
                    }
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.sm)
            .frame(minHeight: 52)
        }
    }

    private func preferencesSection(viewModel: SettingsViewModel) -> some View {
        @Bindable var bindableVM = viewModel
        return SettingsSectionGroup(title: "Preferences") {
            HStack(spacing: AppSpacing.sm) {
                Text("Daily reminder")
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer(minLength: AppSpacing.sm)

                DatePicker(
                    "Daily reminder",
                    selection: $bindableVM.dailyReminderTime,
                    displayedComponents: .hourAndMinute
                )
                .labelsHidden()
                .datePickerStyle(.compact)
                .accessibilityIdentifier("settings.dailyReminderPicker")
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.sm)
            .frame(minHeight: 48)

            rowDivider

            HStack(spacing: AppSpacing.sm) {
                Text("Appearance")
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer(minLength: AppSpacing.sm)

                SettingsSegmentedControl(
                    options: AppAppearance.allCases,
                    selection: viewModel.appearance,
                    labelForOption: { $0.label },
                    identifierForOption: { "settings.appearance.\($0.rawValue)" }
                ) { appearance in
                    withTapAnimation {
                        viewModel.updateAppearance(appearance)
                    }
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.sm)
            .frame(minHeight: 52)
        }
    }

    private func dataAndAboutSection(viewModel: SettingsViewModel) -> some View {
        SettingsSectionGroup(title: "Data & About") {
            Button {
                viewModel.requestResetProgress()
            } label: {
                HStack(spacing: AppSpacing.sm) {
                    Text("Reset all progress")
                        .font(AppTypography.labelLg)
                        .foregroundStyle(AppColors.error)

                    Spacer()

                    Image(systemName: "trash")
                        .font(AppTypography.titleMd)
                        .foregroundStyle(AppColors.error)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.md)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(TactileButtonStyle())
            .accessibilityIdentifier("settings.resetProgressButton")

            rowDivider

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                HStack {
                    Text("Version")
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurface)

                    Spacer()

                    Text(viewModel.appVersion)
                        .font(AppTypography.monoSm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }

                Text("This is a student learning project · Open-source licenses")
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
        }
    }

    private func navigationRow<Badge: View>(
        title: String,
        identifier: String,
        action: @escaping () -> Void,
        @ViewBuilder badge: () -> Badge
    ) -> some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.sm) {
                Text(title)
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer(minLength: AppSpacing.sm)

                badge()

                Image(systemName: "chevron.right")
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityIdentifier(identifier)
    }

    private var rowDivider: some View {
        Divider()
            .overlay(AppColors.outlineVariant.opacity(0.45))
    }

    private func withTapAnimation(_ body: () -> Void) {
        withAnimation(AppMotion.tapFeedback(reduceMotion: reduceMotion)) {
            body()
        }
    }
}

/// Top modal sheet header with title and Done control meeting 44pt target sizing.
private struct SettingsHeaderView: View {
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Settings")
                    .font(AppTypography.headlineMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer()

                Button(action: onDone) {
                    Text("Done")
                        .font(AppTypography.labelLg)
                        .foregroundStyle(AppColors.primary)
                        .padding(.horizontal, AppSpacing.sm)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityIdentifier("settings.doneButton")
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.xs)
            .background(AppColors.surfaceContainerLow)

            Divider()
                .overlay(AppColors.outlineVariant.opacity(0.6))
        }
    }
}

/// Grouped section container matching the NordicLingo Settings mockup.
private struct SettingsSectionGroup<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text(title)
                .font(AppTypography.labelMd)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .padding(.horizontal, AppSpacing.xs)

            VStack(spacing: 0) {
                content()
            }
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(AppColors.surfaceContainerLowest)
                    .cardShadow()
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .stroke(AppColors.outlineVariant.opacity(0.7), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
        }
    }
}

/// Inline numeric stepper row with 44×44pt minus/plus controls.
private struct SettingsStepperRow: View {
    let title: String
    let value: Int
    let canDecrement: Bool
    let canIncrement: Bool
    let identifierPrefix: String
    let onDecrement: () -> Void
    let onIncrement: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            Text(title)
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurface)

            Spacer(minLength: AppSpacing.sm)

            HStack(spacing: AppSpacing.xs) {
                stepButton(
                    systemImage: "minus",
                    label: "Decrease \(title.lowercased())",
                    enabled: canDecrement,
                    identifier: "\(identifierPrefix).decrement",
                    action: onDecrement
                )

                Text("\(value)")
                    .font(AppTypography.monoSm)
                    .foregroundStyle(AppColors.primary)
                    .frame(minWidth: 32)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("\(identifierPrefix).value")

                stepButton(
                    systemImage: "plus",
                    label: "Increase \(title.lowercased())",
                    enabled: canIncrement,
                    identifier: "\(identifierPrefix).increment",
                    action: onIncrement
                )
            }
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.xs)
        .frame(minHeight: 48)
    }

    private func stepButton(
        systemImage: String,
        label: String,
        enabled: Bool,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(AppTypography.labelMd)
                .foregroundStyle(enabled ? AppColors.primary : AppColors.onSurfaceVariant.opacity(0.45))
                .frame(width: 28, height: 28)
                .background(
                    Circle()
                        .fill(AppColors.surfaceContainer)
                )
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
                .accessibilityHidden(true)
        }
        .buttonStyle(TactileButtonStyle())
        .disabled(!enabled)
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
    }
}

/// Pill segmented control respecting light/dark tokens and 44pt vertical hit targets.
private struct SettingsSegmentedControl<Option: Hashable & Identifiable>: View {
    let options: [Option]
    let selection: Option
    let labelForOption: (Option) -> String
    let identifierForOption: (Option) -> String
    let onSelect: (Option) -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            ForEach(options) { option in
                let isSelected = option == selection
                Button {
                    onSelect(option)
                } label: {
                    Text(labelForOption(option))
                        .font(AppTypography.labelSm)
                        .foregroundStyle(isSelected ? AppColors.primary : AppColors.onSurfaceVariant)
                        .lineLimit(1)
                        .padding(.horizontal, AppSpacing.sm)
                        .frame(minHeight: 32)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.sm)
                                .fill(isSelected ? activePillColor : Color.clear)
                        )
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                .accessibilityIdentifier(identifierForOption(option))
            }
        }
        .padding(.horizontal, AppSpacing.xs)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.sm)
                .fill(AppColors.surfaceContainer)
                .padding(.vertical, 4)
        )
    }

    private var activePillColor: Color {
        colorScheme == .dark ? AppColors.surfaceContainerHighest : AppColors.surfaceContainerLowest
    }
}

/// Reusable modal picker sheet presenting onboarding selection lists inside Settings.
private struct SettingsPickerSheet<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            HStack {
                Text(title)
                    .font(AppTypography.headlineMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer()

                IconButton(systemImage: "xmark", accessibilityLabel: "Close") {
                    dismiss()
                }
                .accessibilityIdentifier("settings.pickerCloseButton")
            }

            ScrollView {
                content()
            }
            .scrollIndicators(.hidden)
        }
        .padding(AppSpacing.lg)
        .frame(width: 393)
        .frame(minHeight: 420)
        .background(AppColors.surface)
    }
}

#Preview("Light") {
    SettingsView()
        .environment(AppSettings.isolated(hasOnboarded: true, appearance: .light))
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SettingsView()
        .environment(AppSettings.isolated(hasOnboarded: true, appearance: .dark))
        .preferredColorScheme(.dark)
}
