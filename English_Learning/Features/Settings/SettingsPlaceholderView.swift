import SwiftUI

/// Compatibility wrapper so `RootView` presents the full `SettingsView` sheet without modifying `RootView.swift`.
struct SettingsPlaceholderView: View {
    var body: some View {
        SettingsView()
    }
}

#Preview("Light") {
    SettingsPlaceholderView()
        .environment(AppSettings.isolated(hasOnboarded: true, appearance: .light))
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SettingsPlaceholderView()
        .environment(AppSettings.isolated(hasOnboarded: true, appearance: .dark))
        .preferredColorScheme(.dark)
}
