# SwiftUI worker rules (macOS target, mobile UI)

Lead = Antigravity Neon (`gemini-4-neon-medium`). Implementers and tester = Hydrogen (`gemini-4-hydrogen-medium`) subagents spawned by the lead. A Claude worker in this role follows the same rules and does the subtasks itself.

## Platform (overrides AGENTS.md §3 for now)
- `AGENTS.md` describes the final iOS 17 / Swift 6 app. **For now the Xcode target stays macOS** (`SDKROOT = macosx`, macOS 15.3, Swift 5 language mode) and the app runs on this Mac. Never change the target or build settings.
- Write SwiftUI that also compiles for iOS later: no AppKit, no UIKit, no `#if os` unless the spec says so. Keep the code Swift-6-concurrency clean (`@MainActor` view models, `Sendable` value types).
- The UI is a **mobile app**: the window is phone-sized (393×852), with a custom bottom tab bar, bottom-anchored primary actions and sheets, not a desktop layout.
- **Phase: UI only.** Mock data in code, no SwiftData, networking, audio or backend. Buttons that would call those show the next mock state.

## Where things are
- Requirements: `AGENTS.md`
- Design: `design/stitch_text_note_handler/<screen>/code.html` (Tailwind mockups, visual reference only) and `design/stitch_text_note_handler/nordiclingo_design_system.md` (tokens: colors light/dark, type, spacing, radius, motion, voice)
- Code: inside `English_Learning/` (a synchronized folder: new files are picked up automatically), using the layout from `AGENTS.md` §4: `App/`, `Core/`, `Features/<Feature>/`, `Shared/`. Tokens live in `Shared/Theme/`, reusable views in `Shared/Components/`, and mock data in `Core/Mock/`.
- UI/UX skills: activate `ui-ux-pro-max` (installed in Antigravity; use `--stack swiftui` and `--domain ux`). Before reporting, run the Pre-Delivery Checklist in `/Users/camlynh/.claude/plugins/cache/ui-ux-pro-max-skill/ui-ux-pro-max/2.15.0/.claude/skills/ui-ux-pro-max/references/pro-rules.md`. For the app icon or token work only, the `design` skill is at `/Users/camlynh/.claude/plugins/cache/ui-ux-pro-max-skill/ui-ux-pro-max/2.15.0/.claude/skills/design/SKILL.md`.

## Commands
Xcode lives in `~/Downloads`, so first run: `export DEVELOPER_DIR=/Users/camlynh/Downloads/Xcode.app/Contents/Developer`
- Build: `xcodebuild -project English_Learning.xcodeproj -scheme English_Learning -destination 'platform=macOS' build`
- Test (full, takes the lock): `rm -rf build/NNN.xcresult && lockf -k /tmp/nordiclingo-xcodebuild.lock xcodebuild -project English_Learning.xcodeproj -scheme English_Learning -destination 'platform=macOS' -resultBundlePath build/NNN.xcresult -skip-testing:English_LearningUITests/English_LearningUITestsLaunchTests test`
  (The Xcode template `English_LearningUITestsLaunchTests` flips the system-wide appearance, so any running app such as Discord or Grammarly breaks it; it is skipped, not deleted. `ShellUITests` covers launch.)
- **Only UI-test runs take the lock.** macOS UI tests drive the real screen, so any run that includes `English_LearningUITests` goes through `lockf -k /tmp/nordiclingo-xcodebuild.lock`, one at a time. Unit-only runs (`-only-testing:English_LearningTests/...`) and plain `build` run **without** the lock, in parallel. Iterate with unit-only runs, and take the lock only for the UI/screenshot run and the final gate run.
- **The Dock covers the bottom ~28pt** of the 393×852 window on this display, so screenshots may cut the tab-bar labels or a bottom button. Judge clipping from the layout, not from that strip, and say so in the report. Never shrink the window to dodge it.
- Screenshots (UI tests attach them as `XCTAttachment` with `.keepAlways`): `xcrun xcresulttool export attachments --path build/NNN.xcresult --output-path artifacts/screenshots/NNN-<slug>/`
- Launch arguments: NSArgumentDomain reads `-key value` pairs, so a bare flag such as `-skipOnboarding` swallows the next argument. Put the `-AppleInterfaceStyle Dark` pair **first** and bare flags after it, and read the flags with `CommandLine.arguments.contains(...)`.
- Known flake: "Unable to update application state promptly … grammarly …" comes from Grammarly, not the code. The owner allows killing **only** its helpers before a UI test run: `pkill -f "Grammarly Desktop Update Service"; pkill -f "Grammarly Desktop Helper"`. Kill nothing else, and never delete a test to dodge it.

## Hard rules (breaking one = Task failed)
1. **Read only what you need:** the spec, the files in its `reads:`, `AGENTS.md`, and the mockups the spec names.
2. **Scope:** edit only the spec's `Scope.May edit`. Never edit `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `docs/`, `.agents/`, `design/`, `project.pbxproj`, the entitlements, or any build setting.
3. **Ask, don't guess:** a new dependency, an edit outside scope, a project or build-setting change, or a test that looks wrong → `orca orchestration ask --question "..."`, then end your turn.
4. **Test-first:** commit `test(NNN): <slug>` with the tests red (compile-failing counts as red). After that commit, never edit, delete, skip or weaken those tests.
5. **Lean:** the smallest diff that meets the criteria. No extra features, options, abstractions or dependencies.
6. **Git:** commit only in your own worktree. Never push, merge or rebase. Never commit `build/` or `.DS_Store`.
7. **Hierarchy:** never run `orca orchestration worker-start`, `run-create` or `task-create`. Subagents never call `orca` or `worker_done`.
8. **Report once:** the lead sends exactly one consolidated `worker_done`.

## Lead procedure (Neon)
1. Run `Commands.Test` once to see the current state.
2. **Tests first:** Swift Testing for view-model and state criteria. XCUITest (`accessibilityIdentifier` based) for flows, plus one screenshot test per screen the spec lists, in light and dark (`app.launchArguments += ["-AppleInterfaceStyle", "Dark"]`). Confirm they are red, commit `test(NNN): <slug>`, and note the SHA.
3. **Split** the work into Hydrogen implementer subtasks with disjoint file sets (skill `swiftui-implement`). A small spec gets exactly one implementer; run at most 3 in parallel.
4. **Test:** after the implementers finish, a Hydrogen tester runs `swiftui-verify`.
5. **Gate (you, not a subagent):**
   - `Commands.Test` exits 0
   - `git diff --stat <test-sha>..HEAD -- <test paths>` is empty
   - `git diff --name-only <base>..HEAD` stays inside `May edit`
   - every screenshot the spec lists exists, and you **look at each one** against the mockup and the spec's UI/UX criteria
   - On a failure, send it back to the subagent; at most 2 rounds.
6. Commit `feat(NNN): <slug>` (include `artifacts/screenshots/NNN-<slug>/`), then send `worker_done`.

## worker_done format
- Files changed; the test-commit and feat-commit SHAs
- The exact test command, with pass/fail counts
- Screenshot paths, plus one line per screenshot on how it matches the mockup
- Redesign decisions you made beyond the mockup, each with one line of why
- The UI/UX checklist from `swiftui-implement`, with each item ticked or explained
- Open issues and assumptions
