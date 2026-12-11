import AppKit
import SwiftUI
import XCTest
@testable import English_Learning

/// Renders each Onboarding and Settings screen in light and dark mode (393x852)
/// and attaches PNGs to the xcresult bundle for the lead's visual gate.
@MainActor
final class OnboardingSnapshotTests: XCTestCase {

    private let phoneSize = CGSize(width: 393, height: 852)

    func testWelcomeSnapshots() throws {
        for scheme in [ColorScheme.light, .dark] {
            let viewModel = OnboardingViewModel(step: .welcome)
            let view = OnboardingRootView(viewModel: viewModel)
                .environment(AppSettings.isolated())
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "welcome")
        }
    }

    func testDirectionSnapshots() throws {
        for scheme in [ColorScheme.light, .dark] {
            let viewModel = OnboardingViewModel(
                step: .direction,
                selectedPair: LanguagePair(source: .en, target: .fi)
            )
            let view = OnboardingRootView(viewModel: viewModel)
                .environment(AppSettings.isolated())
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "direction")
        }
    }

    func testLevelSnapshots() throws {
        for scheme in [ColorScheme.light, .dark] {
            let viewModel = OnboardingViewModel(
                step: .level,
                selectedPair: LanguagePair(source: .en, target: .fi),
                selectedLevel: .a2
            )
            let view = OnboardingRootView(viewModel: viewModel)
                .environment(AppSettings.isolated())
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "level")
        }
    }

    func testSettingsSnapshots() throws {
        for scheme in [ColorScheme.light, .dark] {
            let settings = AppSettings.isolated(
                pair: LanguagePair(source: .en, target: .fi),
                level: .a2,
                hasOnboarded: true,
                appearance: scheme == .dark ? .dark : .light
            )
            let view = SettingsView()
                .environment(settings)
            try attachSnapshot(of: view, colorScheme: scheme, baseName: "settings")
        }
    }

    // MARK: - Helper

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
