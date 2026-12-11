Shared contract: hiding the tab bar for full-screen flows (applies to specs 003, 004, 005 and 006; this overrides "Must not touch App/** and Shared/**" for exactly these two edits).

`fullScreenCover` does not exist on macOS, so a full-screen flow (review session, lesson player, reader, quiz, processing) is **pushed in the tab's NavigationStack** with `.hidesTabBar()` and `.navigationBarBackButtonHidden(true)`, and has its own close/back control. Do not use a .sheet for these flows.

Apply these two edits VERBATIM (all four workers make byte-identical edits, so the merges are clean):

1) NEW file `English_Learning/Shared/Components/TabBarVisibility.swift`:
```swift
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
```

2) In `English_Learning/App/RootView.swift`, make exactly these three changes and nothing else:
- after `@State private var settings = AppSettings()` add the line `    @State private var isTabBarHidden = false`
- after `            .frame(maxWidth: .infinity, maxHeight: .infinity)` add the line `            .onPreferenceChange(TabBarHiddenKey.self) { isTabBarHidden = $0 }`
- replace `            BottomTabBar(selection: $selectedTab)` with:
```swift
            if !isTabBarHidden {
                BottomTabBar(selection: $selectedTab)
            }
```

Commit these two edits on their own as `chore(shared): hidesTabBar hook`, before your feat commit, and list it in worker_done. A test from your red commit that assumed a different mechanism counts as "a test that looks wrong": ask me before you touch it.
