import SwiftUI

/// Lets a pushed full-screen flow hide RootView's BottomTabBar.
struct TabBarHiddenKey: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

extension View {
    /// Hides the BottomTabBar while this view is on screen.
    func hidesTabBar(_ hidden: Bool = true) -> some View {
        preference(key: TabBarHiddenKey.self, value: hidden)
    }
}
