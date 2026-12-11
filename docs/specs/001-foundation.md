---
area: swiftui
depends_on: []
parallel_with: []
reads: [AGENTS.md, design/stitch_text_note_handler/nordiclingo_design_system.md]
mockups: [design/stitch_text_note_handler/cards_deck_list/code.html, design/stitch_text_note_handler/shared_add_to_flashcards/code.html, design/stitch_text_note_handler/speak_processing/code.html]
---

# Spec 001: Foundation (theme, shared components, app shell, mock data)

## Goal
Build the base every feature spec (002–006) builds on: design tokens, shared components, core value types, mock data, and a phone-sized app shell with a 4-tab bottom bar. Each tab shows a placeholder root view that its feature spec will replace.

## Acceptance criteria
- [ ] **Theme** (`Shared/Theme/`): every color role from the design system (`light.*` and `dark.*`, plus the brand colors) as a `Color` that switches with the color scheme; type styles `displayLg, headlineLg, headlineMd, titleMd, targetLg, bodyLg, bodyMd, bodySm, labelLg, labelMd, labelSm, monoSm` (SF Pro, the design's sizes and weights; `monoSm` uses `.monospacedDigit()`); spacing `xs…section`; radius `sm…xl, full`; motion `tapFeedback, sheetEnter, nodePulse` returning `nil`-equivalent (no animation) when Reduce Motion is on; card shadow `0 2 10 rgba(26,28,32,0.05)`.
- [ ] **Components** (`Shared/Components/`), each with a `#Preview` in light and dark:
  - `PrimaryButton(title, systemImage?, action)`: full width, radius md, primary fill, pressed scale 0.98 over tapFeedback, disabled state
  - `SecondaryButton(title, action)`: as in the speak_processing Cancel button
  - `IconButton(systemImage, accessibilityLabel, action)`: 44×44 target
  - `CardContainer { content }`: surface-container-lowest, radius lg, card shadow
  - `Chip(text, style: .level | .neutral | .success | .warning)`: pill; `.level` shows a CEFR code in `monoSm`
  - `StatTile(value, label)`: as in the review_summary and lesson_complete stats
  - `ProgressHeader(onClose, current, total)`: close button, progress bar and `current / total` count, as in the review_session and lesson_player headers
  - `AddToFlashcardsSheet(draft: CardDraft, decks: [DeckSummary], onAdd)`: the shared_add_to_flashcards sheet (front, back, base form, example sentence, deck picker, "Also create reverse card" toggle, primary "Add to <deck>"). Field labels come from the `LanguagePair` ("Front (Finnish)"). Add is disabled while front or back is empty.
  - `BottomTabBar(selection)`: custom bottom bar with 4 tabs: Learn `point.topleft.down.to.point.bottomright.curvepath`, Cards `rectangle.on.rectangle`, Read `book`, Speak `mic`. The selected tab uses the primary color and a filled icon. It replaces the system `TabView` chrome, which renders as top tabs on macOS.
- [ ] **Core** (`Core/Models/`): `Language`, `LanguagePair`, `CEFRLevel` exactly as in AGENTS.md §5, plus the plain `Sendable` structs the UI needs now: `DeckSummary`, `CardItem` (front, back, lemma?, example?, status text), `CardDraft`. No SwiftData yet.
- [ ] **Mock** (`Core/Mock/MockData.swift`): an en→fi sample set taken from the mockups (decks At the store / Everyday Finnish / Café & food; the cards kauramaito, kuitti, muovikassi, korttimaksu, alennus).
- [ ] **App shell** (`App/`): `AppEntry.swift` is the `@main` app; `RootView` holds the `BottomTabBar` and one `NavigationStack` per tab; the window opens at 393×852 (`.defaultSize` + `.windowResizability(.contentSize)`), with the content fixed to that size; `AppSettings` (`@Observable`) holds `pair` (default en→fi) and `level` (default a2). Settings opens as a sheet through an environment action `openSettings` provided by `RootView`, showing `SettingsPlaceholderView` (spec 002 replaces it).
- [ ] Placeholder roots, one file each (each feature spec replaces its own file): `Features/Flashcards/CardsRootView.swift`, `Features/Paragraphs/ReadRootView.swift`, `Features/Roleplay/LearnRootView.swift`, `Features/SayItBetter/SpeakRootView.swift`, `Features/Settings/SettingsPlaceholderView.swift`, `Features/Onboarding/OnboardingRootView.swift` (not shown yet).
- [ ] The template `ContentView.swift` and `English_LearningApp.swift` are deleted (their `@main` moves to `App/AppEntry.swift`).

## Decisions (Opus's call, override if wrong)
- **SF Pro, not Instrument Sans.** The design system says Instrument Sans is only a web substitute for SF Pro. Bundling no fonts also avoids a project change.
- **SF Symbols replace Material Symbols** (closest match). The Learn tab icon is a path symbol, because "route" has no SF equivalent.
- **Custom bottom tab bar:** on macOS, SwiftUI `TabView` draws top tabs, which breaks the mobile design.
- **Plain structs now, SwiftData later:** UI-only phase. The names match AGENTS.md §5 so they can become `@Model` types later.
- **Light/dark follow the system now;** spec 002 wires the Settings appearance switch.
- The design system lists two values for `nordic-sky` (#3B7BC8 in the prose, #2B6CB0 in the YAML). **Use the YAML value #2B6CB0** (it matches every mockup's Tailwind config).
- The design system's `components/*.html` sticker sheets do not exist; build the components from the screen mockups instead.

## Scope
- May edit: `English_Learning/App/**`, `English_Learning/Core/**`, `English_Learning/Shared/**`, `English_Learning/Features/**` (placeholders only), delete `English_Learning/ContentView.swift` and `English_Learning/English_LearningApp.swift`, `English_LearningTests/**`, `English_LearningUITests/**`, `artifacts/screenshots/001-foundation/**`
- Must not touch: project.pbxproj, entitlements, build settings, `Assets.xcassets` (except adding color sets if you choose asset colors over code colors), docs/, design/, AGENTS.md, CLAUDE.md, GEMINI.md

## Tests (written test-first by the lead)
- Every UI and screenshot test launches the app with `-skipOnboarding` (spec 002 honours it; until then it is ignored).
- Unit (Swift Testing) `English_LearningTests/ThemeTests.swift`: spacing and radius values equal the design system; `LanguagePair(source: .en, target: .fi)` gives the label "Finnish" for the target field
- Unit `English_LearningTests/AddToFlashcardsTests.swift`: the draft is invalid with an empty front or back and valid when both are filled
- UI (XCUITest) `English_LearningUITests/ShellUITests.swift`: the app launches into the Learn tab; tapping each of `tab.learn`, `tab.cards`, `tab.read`, `tab.speak` shows that tab's placeholder (`root.<tab>`)
- Screenshot `English_LearningUITests/ShellScreenshotTests.swift`: the shell, light and dark. Plus a debug-only launch argument `-componentGallery` that shows a gallery of all components, screenshotted light and dark.

## Screenshots
`artifacts/screenshots/001-foundation/`: shell-light, shell-dark, gallery-light, gallery-dark

## Boundaries
- Always: run the tests before reporting, smallest diff that passes, `ui-ux-pro-max --stack swiftui` for component decisions
- Ask first: new dependencies, any project or build-setting change, edits outside scope
- Never: edit tests after the red commit, write docs/ or design/, push or merge

## Open questions
- None blocking.

## Commands
- Test: see `docs/agents/swiftui.md` → Commands

## Failure semantics
A non-zero test exit, or a test changed after the red commit, means the Task failed.
