---
name: swiftui-implement
description: >-
  Implementer (Antigravity Hydrogen subagent, or a Claude worker in the SwiftUI
  role). Builds SwiftUI screens from a mockup to mobile-grade UI/UX on the macOS
  target, making the lead's committed failing tests pass with the smallest clean
  change, inside the assigned files only.
---

# SwiftUI implement

## Rules
- The tests from the lead's `test(NNN)` commit are READ-ONLY. Edit only your `May edit` paths. Never touch `project.pbxproj`, the entitlements or build settings.
- Use the tokens in `English_Learning/Shared/Theme/` and the views in `Shared/Components/`. No raw hex, font sizes or magic spacing inside feature views.
- The mockup is a visual reference: rebuild it natively in SwiftUI. Use SF Symbols in place of Material Symbols, and the system font (SF Pro) in place of Instrument Sans. Use `.monospacedDigit()` where the mockup uses Spline Sans Mono.
- Activate `ui-ux-pro-max` and query `--stack swiftui` for the components you build. Where the mockup is unclear or breaks a UX rule, redesign that part and report why.
- Code must compile for iOS later: no AppKit, no UIKit.
- Smallest change that passes. Use mock data from `Core/Mock/`. No SwiftData, networking or audio (UI-only phase).

## Steps
1. Run the assigned tests and read why they fail.
2. Build the view to match the mockup: layout, spacing, type and color tokens.
3. Go through the checklist below, then run the full `Commands.Test`.
4. Add a `#Preview` for each state the spec lists (and dark).

## Mobile UI/UX checklist (report each item)
- [ ] Layout matches the mockup in the 393×852 window, with no clipping or truncated key text
- [ ] Targets are at least 44×44pt with 8pt+ between them; the primary action sits at the bottom
- [ ] Clear hierarchy: target-language text is primary and semibold, translations are secondary and muted
- [ ] Dark mode uses the dark palette, with contrast ≥ 4.5:1 for body text
- [ ] Accessibility: icon-only buttons have `accessibilityLabel`s, decorative images are hidden, the order is logical; `accessibilityIdentifier` on every interactive element
- [ ] States: selected, disabled, loading, empty and error exist where the spec needs them
- [ ] Feedback: a pressed state on every tappable element (tap-feedback 120ms); sheets use sheet-enter 240ms; Reduce Motion is respected
- [ ] Navigation: back and close always work; the tab bar is hidden inside full-screen flows (review, lesson, quiz)

## Output to the lead
The files you changed, the exact test command with its pass/fail counts, the ticked checklist, redesign decisions, and any assumptions.
