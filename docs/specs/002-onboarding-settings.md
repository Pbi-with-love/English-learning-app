---
area: swiftui
depends_on: [001]
parallel_with: [003, 004, 005, 006]
reads: [AGENTS.md, design/stitch_text_note_handler/nordiclingo_design_system.md]
mockups: [design/stitch_text_note_handler/onboarding_welcome/code.html, design/stitch_text_note_handler/onboarding_language_direction/code.html, design/stitch_text_note_handler/onboarding_choose_level/code.html, design/stitch_text_note_handler/settings/code.html]
---

# Spec 002: Onboarding (3 screens) + Settings

## Goal
On first launch the user picks a language direction and a level, then lands in the app. Settings shows and edits those choices plus the mock preferences.

## Acceptance criteria
- [ ] **Welcome**: "Hei! / Hi!" hero, pitch text, "No account needed", primary "Get started".
- [ ] **Language direction**: two selectable cards ("Finnish · I speak English" → en→fi, "English · I speak Finnish" → fi→en). Selection shows a check and the primary border. "Continue" is disabled until one is chosen. A back button returns to Welcome.
- [ ] **Choose level**: the title uses the chosen target language ("How well do you know Finnish?" / "…English?"). Five level cards A1–C1 with descriptions; one selection; "Start learning" is disabled until one is chosen.
- [ ] "Start learning" writes `pair` and `level` into `AppSettings`, sets `hasOnboarded` (`@AppStorage`) and shows `RootView` on the Learn tab. When `hasOnboarded` is true, onboarding is skipped. The launch argument `-resetOnboarding` clears it, and `-skipOnboarding` skips onboarding without touching the flag (the other specs' UI tests launch with it). `-openSettings` opens the Settings sheet at launch (for tests; spec 004 builds the real gear button).
- [ ] **Settings** (replaces `SettingsPlaceholderView`, opened via `openSettings`): sections Learning (Language pair, Level, Daily new cards 10, Daily review limit 100), Audio (Auto-play toggle, Speech speed Slow/Normal), Preferences (Daily reminder time, Appearance System/Light/Dark), Data & About (Reset all progress, Version, the "student learning project" note). Changing Pair or Level updates `AppSettings`; Appearance applies `preferredColorScheme` app-wide. "Reset all progress" asks for confirmation (destructive style) and only resets the onboarding flag in this phase.
- [ ] Settings has a close/Done control (it is a sheet) and no tab bar.

## Decisions (Opus's call, override if wrong)
- **Appearance gets a System option** (the mockup only shows Light/Dark): following the system is the platform default.
- **The language-pair row opens the same selection list as onboarding** (reuse the views), not a new design.
- Daily reminder is a time picker only; no notifications in the UI-only phase.

## Scope
- May edit: `English_Learning/Features/Onboarding/**`, `English_Learning/Features/Settings/**`, `English_Learning/App/AppEntry.swift` and `App/AppSettings.swift` (the onboarding gate and appearance only), `English_LearningTests/Onboarding*`, `English_LearningUITests/Onboarding*`, `English_LearningUITests/Settings*`, `artifacts/screenshots/002-onboarding-settings/**`
- Must not touch: `Shared/**`, other `Features/*`, project.pbxproj, docs/, design/

## Tests (written test-first by the lead)
Owner policy: no click-through XCUITest; everything lives in `English_LearningTests/`.
- Unit `English_LearningTests/OnboardingTests.swift`: the Continue/Start enabled states; finishing sets pair, level and `hasOnboarded`; the level title follows the target language; `-skipOnboarding` and `-resetOnboarding` handling (parse from an injected argument list)
- Integration `English_LearningTests/OnboardingFlowTests.swift`: welcome → direction → level → finish leaves `AppSettings` at fi→en / B1 (for example) with `hasOnboarded` true; Settings changes the level to B1 and the shared `AppSettings` shows B1; appearance System/Light/Dark maps to the right `ColorScheme?`
- Snapshot `English_LearningTests/OnboardingSnapshotTests.swift` (`ImageRenderer` + `XCTAttachment`): each of the 4 screens, light and dark

## Screenshots
`artifacts/screenshots/002-onboarding-settings/`: welcome, direction, level, settings (×light/dark)

## Boundaries
- Always: tests before report, `Shared/Theme` and `Shared/Components` only, `ui-ux-pro-max`
- Ask first: anything that needs a change in `Shared/` (ask; do not edit it)
- Never: edit tests after the red commit, push or merge

## Commands
- Test: see `docs/agents/swiftui.md` → Commands

## Failure semantics
A non-zero test exit, or a test changed after the red commit, means the Task failed.
