import SwiftUI

/// Main entry point for the NordicLingo application.
@main
struct EnglishLearningApp: App {
    private enum Metrics {
        static let phoneWidth: CGFloat = 393
        static let phoneHeight: CGFloat = 852
    }

    @AppStorage(AppSettings.hasOnboardedStorageKey) private var hasOnboarded = false
    @State private var settings: AppSettings
    @State private var isLaunchSettingsPresented: Bool

    private let launchOptions: OnboardingLaunchOptions

    init() {
        // Prevent macOS window-state restoration from reopening with zero windows after UI test termination.
        UserDefaults.standard.set(true, forKey: "ApplePersistenceIgnoreState")

        let options = OnboardingLaunchOptions(arguments: CommandLine.arguments)
        let currentStored = UserDefaults.standard.bool(forKey: AppSettings.hasOnboardedStorageKey)
        let resolvedStored = options.resolvedStoredHasOnboarded(current: currentStored)
        if resolvedStored != currentStored {
            UserDefaults.standard.set(resolvedStored, forKey: AppSettings.hasOnboardedStorageKey)
        }

        let sharedSettings = AppSettings()
        sharedSettings.hasOnboarded = resolvedStored

        self.launchOptions = options
        _settings = State(initialValue: sharedSettings)
        _isLaunchSettingsPresented = State(initialValue: options.openSettings)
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
                .preferredColorScheme(forcedColorScheme ?? settings.appearance.colorScheme)
        }
    }

    @ViewBuilder
    private var appContent: some View {
        #if DEBUG
        if CommandLine.arguments.contains("-componentGallery") {
            ComponentGalleryView()
        } else {
            mainFlowContent
        }
        #else
        mainFlowContent
        #endif
    }

    @ViewBuilder
    private var mainFlowContent: some View {
        Group {
            if shouldPresentOnboarding {
                OnboardingRootView()
                    .environment(settings)
            } else {
                RootView()
            }
        }
        .sheet(isPresented: $isLaunchSettingsPresented) {
            SettingsView()
                .environment(settings)
        }
    }

    private var shouldPresentOnboarding: Bool {
        if launchOptions.skipOnboarding {
            return false
        }
        return !hasOnboarded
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
