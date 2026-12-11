import SwiftUI

/// Phone-sized application shell hosting the active tab's NavigationStack and the persistent BottomTabBar.
struct RootView: View {
    @State private var selectedTab: AppTab = .learn
    @State private var isSettingsPresented = false
    @State private var settings = AppSettings()
    @State private var isTabBarHidden = false

    private enum Metrics {
        static let phoneWidth: CGFloat = 393
        static let phoneHeight: CGFloat = 852
    }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case .learn:
                    NavigationStack {
                        LearnRootView()
                    }
                case .cards:
                    NavigationStack {
                        CardsRootView()
                    }
                case .read:
                    NavigationStack {
                        ReadRootView()
                    }
                case .speak:
                    NavigationStack {
                        SpeakRootView()
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onPreferenceChange(TabBarHiddenKey.self) { isTabBarHidden = $0 }

            if !isTabBarHidden {
                BottomTabBar(selection: $selectedTab)
            }
        }
        .frame(width: Metrics.phoneWidth, height: Metrics.phoneHeight)
        .background(AppColors.surface)
        .environment(settings)
        .environment(\.openSettings) {
            isSettingsPresented = true
        }
        .sheet(isPresented: $isSettingsPresented) {
            SettingsPlaceholderView()
                .environment(settings)
        }
    }
}

#Preview("Light") {
    RootView()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    RootView()
        .preferredColorScheme(.dark)
}
