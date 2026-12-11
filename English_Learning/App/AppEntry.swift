import SwiftUI

/// Main entry point for the NordicLingo application.
@main
struct EnglishLearningApp: App {
    private enum Metrics {
        static let phoneWidth: CGFloat = 393
        static let phoneHeight: CGFloat = 852
    }

    init() {
        // Prevent macOS window-state restoration from reopening with zero windows after UI test termination.
        UserDefaults.standard.set(true, forKey: "ApplePersistenceIgnoreState")
    }

    var body: some Scene {
        WindowGroup {
            rootContent
        }
        .defaultSize(width: Metrics.phoneWidth, height: Metrics.phoneHeight)
        .windowResizability(.contentSize)
        // Unit tests only need the host process, not a window: skip it to save CPU.
        .defaultLaunchBehavior(Self.isUnitTestHost ? .suppressed : .automatic)
    }

    private static var isUnitTestHost: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    @ViewBuilder
    private var rootContent: some View {
        if Self.isUnitTestHost {
            EmptyView()
        } else {
            appContent
        }
    }

    @ViewBuilder
    private var appContent: some View {
        #if DEBUG
        if CommandLine.arguments.contains("-componentGallery") {
            ComponentGalleryView()
                .preferredColorScheme(forcedColorScheme)
        } else {
            RootView()
                .preferredColorScheme(forcedColorScheme)
        }
        #else
        RootView()
        #endif
    }

    private var forcedColorScheme: ColorScheme? {
        guard let flagIndex = CommandLine.arguments.firstIndex(of: "-AppleInterfaceStyle"),
              flagIndex + 1 < CommandLine.arguments.count else {
            return nil
        }

        switch CommandLine.arguments[flagIndex + 1] {
        case "Dark":
            return .dark
        case "Light":
            return .light
        default:
            return nil
        }
    }
}
