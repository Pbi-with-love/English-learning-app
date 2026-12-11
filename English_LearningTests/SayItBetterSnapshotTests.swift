import AppKit
import SwiftUI
import XCTest
@testable import English_Learning

/// Renders each Say it better screen in light and dark mode via SwiftUI ImageRenderer
/// and attaches the 393×852 PNGs to the test result bundle for visual gating.
@MainActor
final class SayItBetterSnapshotTests: XCTestCase {

    private let phoneSize = CGSize(width: 393, height: 852)

    private actor HoldingClock: SayItBetterClock {
        func sleep(for duration: Duration) async throws {
            try await Task.sleep(for: .seconds(600))
        }
    }

    // MARK: - 1. Prompt Idle

    func testPromptIdleSnapshots() throws {
        for scheme in [ColorScheme.light, .dark] {
            let model = SayItBetterModel()
            let view = tabHostedSpeakView(model: model)
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "speak-prompt-idle")
        }
    }

    // MARK: - 2. Recording

    func testRecordingSnapshots() throws {
        for scheme in [ColorScheme.light, .dark] {
            let model = SayItBetterModel(clock: HoldingClock())
            model.startRecording()
            let view = tabHostedSpeakView(model: model)
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "speak-recording")
            model.cancel()
        }
    }

    // MARK: - 3. Typing Open

    func testTypingOpenSnapshots() throws {
        for scheme in [ColorScheme.light, .dark] {
            let model = SayItBetterModel()
            model.isTypingExpanded = true
            model.typedText = "Eilen minä menen kahvilaan ja ostan yksi kahvi."
            let view = tabHostedSpeakView(model: model)
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "speak-typing-open")
        }
    }

    // MARK: - 4. Processing

    func testProcessingSnapshots() throws {
        for scheme in [ColorScheme.light, .dark] {
            let view = SayItBetterProcessingView(
                pair: MockData.defaultPair,
                currentStep: .findingBetterWays,
                skippedTranscribing: false,
                onCancel: {}
            )
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "speak-processing")
        }
    }

    // MARK: - 5. Result

    func testResultSnapshots() throws {
        let model = SayItBetterModel()
        let sample = SayItBetterResult(
            prompt: model.currentPrompt,
            transcript: model.currentPrompt.transcriptSample,
            response: model.currentPrompt.response
        )
        for scheme in [ColorScheme.light, .dark] {
            let view = SayItBetterResultView(
                result: sample,
                pair: MockData.defaultPair,
                onTryAnother: {},
                onDone: {}
            )
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "speak-result")
        }
    }

    // MARK: - 6. Mic Denied

    func testMicDeniedSnapshots() throws {
        for scheme in [ColorScheme.light, .dark] {
            let model = SayItBetterModel(demoMicDenied: true)
            let view = tabHostedSpeakView(model: model)
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "speak-mic-denied")
        }
    }

    // MARK: - 7. Failed

    func testFailedSnapshots() throws {
        for scheme in [ColorScheme.light, .dark] {
            let view = SayItBetterFailedView(
                message: "We couldn't polish your response right now. Please check your connection and try again.",
                onRetry: {},
                onCancel: {}
            )
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "speak-failed")
        }
    }

    // MARK: - Helpers

    private func tabHostedSpeakView(model: SayItBetterModel) -> some View {
        VStack(spacing: 0) {
            SpeakRootView(previewModel: model)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            BottomTabBar(selection: .constant(.speak))
        }
        .environment(AppSettings())
    }

    private func attachSnapshot<V: View>(
        of view: V,
        colorScheme: ColorScheme,
        baseName: String
    ) throws {
        let suffix = colorScheme == .dark ? "dark" : "light"
        let name = "\(baseName)-\(suffix)"

        let hosted = view
            .frame(width: phoneSize.width, height: phoneSize.height)
            .background(AppColors.surface)
            .environment(\.colorScheme, colorScheme)
            .preferredColorScheme(colorScheme)

        let appearanceName: NSAppearance.Name = colorScheme == .dark ? .darkAqua : .aqua
        let appearance = NSAppearance(named: appearanceName)

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: phoneSize),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.appearance = appearance

        let hostingView = NSHostingView(rootView: hosted)
        hostingView.frame = NSRect(origin: .zero, size: phoneSize)
        hostingView.appearance = appearance
        window.contentView = hostingView
        hostingView.layoutSubtreeIfNeeded()

        guard let bitmap = hostingView.bitmapImageRepForCachingDisplay(in: hostingView.bounds) else {
            XCTFail("Failed to create bitmapImageRep for \(name)")
            return
        }
        hostingView.cacheDisplay(in: hostingView.bounds, to: bitmap)

        guard let pngData = bitmap.representation(using: .png, properties: [:]) else {
            XCTFail("Failed to encode PNG for \(name)")
            return
        }

        let attachment = XCTAttachment(data: pngData, uniformTypeIdentifier: "public.png")
        attachment.name = "\(name).png"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
