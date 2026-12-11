import SwiftUI

/// Speak tab root view hosting the prompt card, voice recorder, typing fallback, and NavigationStack flow.
struct SpeakRootView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.openSettings) private var openSettings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var model: SayItBetterModel
    @State private var isPulsing = false

    private enum Metrics {
        static let micButtonSize: CGFloat = 96
        static let micBorderWidth: CGFloat = 4
        static let pulseRingSize: CGFloat = 116
        static let micDeniedBadgeSize: CGFloat = 52
        static let minTouchTarget: CGFloat = 44
        static let typingInputMinHeight: CGFloat = 76
    }

    init(previewModel: SayItBetterModel? = nil) {
        if let previewModel {
            _model = State(initialValue: previewModel)
        } else {
            let args = CommandLine.arguments
            _model = State(
                initialValue: SayItBetterModel(
                    pair: MockData.defaultPair,
                    fastDemo: args.contains("-fastDemo"),
                    demoMicDenied: args.contains("-demoMicDenied"),
                    demoFail: args.contains("-demoFail"),
                    holdProcessing: args.contains("-demoHoldProcessing")
                )
            )
        }
    }

    private var isFlowPresented: Binding<Bool> {
        Binding(
            get: {
                switch model.state {
                case .processing, .result, .failed:
                    true
                case .idle, .recording:
                    false
                }
            },
            set: { isPresented in
                if !isPresented {
                    model.cancel()
                }
            }
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                header
                promptCard
                recorderOrMicDeniedSection
                typingSection
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [AppColors.surfaceContainerLow, AppColors.surface],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("root.speak")
        .onAppear {
            model.updatePair(settings.pair)
        }
        .onChange(of: settings.pair) { _, newPair in
            model.updatePair(newPair)
        }
        .onChange(of: model.isRecording) { _, recording in
            if recording && !reduceMotion {
                withAnimation(AppMotion.nodePulse(reduceMotion: reduceMotion)) {
                    isPulsing = true
                }
            } else {
                isPulsing = false
            }
        }
        .navigationDestination(isPresented: isFlowPresented) {
            SayItBetterFlowDestinationView(model: model, pair: settings.pair)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: AppSpacing.sm) {
            Text("Say it better")
                .font(AppTypography.displayLgMobile)
                .foregroundStyle(AppColors.onSurface)
                .lineLimit(1)
                .minimumScaleFactor(0.85)

            Chip(text: "Demo", style: .warning)

            Spacer(minLength: AppSpacing.xs)

            Chip(text: settings.level.code, style: .level)

            IconButton(
                systemImage: "gearshape",
                accessibilityLabel: "Settings",
                action: openSettings
            )
            .accessibilityIdentifier("speak.settingsButton")
        }
    }

    // MARK: - Prompt Card

    private var promptCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.sm) {
                    Text("Today's question")
                        .font(AppTypography.labelMd)
                        .foregroundStyle(AppColors.primary)

                    Spacer()

                    Button {
                        model.nextPrompt()
                    } label: {
                        HStack(spacing: AppSpacing.xs) {
                            Image(systemName: "shuffle")
                                .font(AppTypography.labelSm)
                                .accessibilityHidden(true)

                            Text("New question")
                                .font(AppTypography.labelSm)
                                .lineLimit(1)
                        }
                        .foregroundStyle(AppColors.primary)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.xs)
                        .background(
                            Capsule()
                                .fill(AppColors.surfaceContainer)
                        )
                        .frame(minHeight: Metrics.minTouchTarget)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(TactileButtonStyle())
                    .accessibilityIdentifier("speak.shuffle")
                }

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(model.currentPrompt.target)
                        .font(AppTypography.headlineLg)
                        .foregroundStyle(AppColors.onSurface)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("speak.promptTarget")

                    if model.isTranslationVisible {
                        Text(model.currentPrompt.translation)
                            .font(AppTypography.bodyMd)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("speak.promptTranslation")
                    }
                }

                Button {
                    model.toggleTranslation()
                } label: {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: model.isTranslationVisible ? "eye.slash" : "eye")
                            .font(AppTypography.labelMd)
                            .accessibilityHidden(true)

                        Text(model.isTranslationVisible ? "Hide translation" : "Show translation")
                            .font(AppTypography.labelMd)
                    }
                    .foregroundStyle(AppColors.primary)
                    .frame(minHeight: Metrics.minTouchTarget)
                    .contentShape(Rectangle())
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityIdentifier("speak.toggleTranslation")
            }
        }
    }

    // MARK: - Recorder / Mic Denied

    @ViewBuilder
    private var recorderOrMicDeniedSection: some View {
        if model.isMicPermissionDenied && !model.isTypingExpanded {
            micDeniedCard
        } else {
            recorderSection
        }
    }

    private var micDeniedCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.md) {
                    ZStack {
                        Circle()
                            .fill(AppColors.errorContainer)
                            .frame(width: Metrics.micDeniedBadgeSize, height: Metrics.micDeniedBadgeSize)

                        Image(systemName: "mic.slash.fill")
                            .font(AppTypography.titleMd)
                            .foregroundStyle(AppColors.onErrorContainer)
                    }
                    .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text("Microphone access is off")
                            .font(AppTypography.titleMd)
                            .foregroundStyle(AppColors.onSurface)

                        Text("Type your answer instead, or enable microphone access in Settings.")
                            .font(AppTypography.bodySm)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                PrimaryButton(title: "Type instead", systemImage: "keyboard") {
                    model.openTypingFromMicDenied()
                }
                .accessibilityIdentifier("speak.typeInstead")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("speak.micDenied")
    }

    private var recorderSection: some View {
        VStack(spacing: AppSpacing.md) {
            Text("Speak for 20–60 seconds. Mistakes are fine!")
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            ZStack {
                if model.isRecording {
                    Circle()
                        .stroke(
                            AppColors.errorRed.opacity(isPulsing ? 0.16 : 0.45),
                            lineWidth: Metrics.micBorderWidth
                        )
                        .frame(width: Metrics.pulseRingSize, height: Metrics.pulseRingSize)
                        .scaleEffect(isPulsing && !reduceMotion ? 1.14 : 1.0)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

                Button {
                    if model.isRecording {
                        model.stopRecording()
                    } else {
                        model.startRecording()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(recordButtonBackground)
                            .frame(width: Metrics.micButtonSize, height: Metrics.micButtonSize)
                            .overlay(
                                Circle()
                                    .stroke(AppColors.surfaceContainerLowest, lineWidth: Metrics.micBorderWidth)
                            )
                            .cardShadow()

                        Image(systemName: model.isRecording ? "stop.fill" : "mic.fill")
                            .font(AppTypography.displayLg)
                            .foregroundStyle(model.isRecording ? AppColors.onError : AppColors.onPrimary)
                            .accessibilityHidden(true)
                    }
                    .frame(width: Metrics.micButtonSize, height: Metrics.micButtonSize)
                    .contentShape(Circle())
                }
                .buttonStyle(TactileButtonStyle())
                .disabled(model.isRecording && !model.canStopRecording)
                .opacity(model.isRecording && !model.canStopRecording ? 0.55 : 1.0)
                .accessibilityLabel(recordButtonAccessibilityLabel)
                .accessibilityIdentifier("speak.record")
            }
            .frame(height: Metrics.pulseRingSize)

            Text(timerLabelText)
                .font(AppTypography.monoSm)
                .foregroundStyle(model.isRecording ? AppColors.error : AppColors.onSurfaceVariant)
                .accessibilityIdentifier("speak.timer")
        }
        .padding(.vertical, AppSpacing.sm)
        .frame(maxWidth: .infinity)
    }

    private var recordButtonBackground: AnyShapeStyle {
        if model.isRecording {
            AnyShapeStyle(AppColors.error)
        } else {
            AnyShapeStyle(
                LinearGradient(
                    colors: [AppColors.primary, AppColors.nordicSky, AppColors.nordicTeal],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }

    private var recordButtonAccessibilityLabel: String {
        if model.isRecording {
            return model.canStopRecording
                ? "Stop recording"
                : "Recording, speak for at least 3 seconds"
        }
        return "Start recording"
    }

    private var timerLabelText: String {
        if model.isRecording {
            let formatted = SayItBetterModel.formatDuration(model.recordedSeconds)
            let suffix = model.canStopRecording ? "Tap to finish" : "Keep speaking"
            return "\(formatted) · \(suffix)"
        }
        return "Tap mic to speak"
    }

    // MARK: - Prefer Typing

    private var typingSection: some View {
        VStack(spacing: AppSpacing.sm) {
            Button {
                model.toggleTyping()
            } label: {
                Text(model.isTypingExpanded ? "Hide typing" : "Prefer typing?")
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.primary)
                    .frame(minHeight: Metrics.minTouchTarget)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(TactileButtonStyle())
            .accessibilityIdentifier("speak.toggleTyping")

            if model.isTypingExpanded {
                CardContainer(padding: AppSpacing.md) {
                    VStack(spacing: AppSpacing.sm) {
                        TextField(
                            "Write your answer in \(settings.pair.targetLabel)…",
                            text: $model.typedText,
                            axis: .vertical
                        )
                        .lineLimit(3...5)
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurface)
                        .textFieldStyle(.plain)
                        .padding(AppSpacing.sm)
                        .frame(maxWidth: .infinity, minHeight: Metrics.typingInputMinHeight, alignment: .topLeading)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.sm)
                                .fill(AppColors.surface)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.sm)
                                .stroke(AppColors.outlineVariant, lineWidth: 1)
                        )
                        .accessibilityIdentifier("speak.typingInput")

                        PrimaryButton(title: "Get feedback") {
                            model.submitTypedText()
                        }
                        .disabled(!model.canSubmitTypedText)
                        .accessibilityIdentifier("speak.getFeedback")
                    }
                }
            }
        }
    }
}

/// Pushed full-screen destination hosting Processing, Failed, and Result without the BottomTabBar.
private struct SayItBetterFlowDestinationView: View {
    let model: SayItBetterModel
    let pair: LanguagePair

    var body: some View {
        Group {
            switch model.state {
            case .processing(let step, let skippedTranscribing):
                SayItBetterProcessingView(
                    pair: pair,
                    currentStep: step,
                    skippedTranscribing: skippedTranscribing,
                    onCancel: { model.cancel() }
                )

            case .failed(let message):
                SayItBetterFailedView(
                    message: message,
                    onRetry: { model.retry() },
                    onCancel: { model.cancel() }
                )

            case .result(let result):
                SayItBetterResultView(
                    result: result,
                    pair: pair,
                    onTryAnother: { model.tryAnotherQuestion() },
                    onDone: { model.done() }
                )

            case .idle, .recording:
                Color.clear
            }
        }
        .hidesTabBar()
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .automatic)
    }
}

#Preview("Idle - Light") {
    NavigationStack {
        SpeakRootView(previewModel: SayItBetterModel())
    }
    .environment(AppSettings())
    .frame(width: 393, height: 760)
    .preferredColorScheme(.light)
}

#Preview("Idle - Dark") {
    NavigationStack {
        SpeakRootView(previewModel: SayItBetterModel())
    }
    .environment(AppSettings())
    .frame(width: 393, height: 760)
    .preferredColorScheme(.dark)
}

#Preview("Typing Open - Light") {
    let model = SayItBetterModel()
    model.isTypingExpanded = true
    model.typedText = "Eilen minä menen kahvilaan."
    return NavigationStack {
        SpeakRootView(previewModel: model)
    }
    .environment(AppSettings())
    .frame(width: 393, height: 760)
    .preferredColorScheme(.light)
}

#Preview("Mic Denied - Dark") {
    NavigationStack {
        SpeakRootView(previewModel: SayItBetterModel(demoMicDenied: true))
    }
    .environment(AppSettings())
    .frame(width: 393, height: 760)
    .preferredColorScheme(.dark)
}
