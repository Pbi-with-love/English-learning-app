# English Learning (English ↔ Finnish)

A SwiftUI language-learning app for English and Finnish speakers. It has four
features: flashcards, reading paragraphs with a quiz, a roleplay lesson path, and
"Say it better", which shows a corrected version of what the learner said.

## Target platform

- The app has an iPhone-style UI and is built with SwiftUI.
- It is built and run as a **macOS app** that opens in a fixed phone-sized window
  (393×852 pt, iPhone 16 size). No iOS Simulator is needed.
- The app code uses no AppKit or UIKit, so it can be moved to an iOS target later.

## Required tools

| Tool | Version |
|---|---|
| macOS | 15.3 or newer (deployment target 15.3) |
| Xcode | 16.x (tested with 16.4) |
| Swift | Swift 5 language mode (bundled with Xcode) |

There are no third-party dependencies and no Swift packages to install.

## Run the app

**In Xcode:** open `English_Learning.xcodeproj`, select the `English_Learning` scheme and
the `My Mac` destination, then press ⌘R.

**From the terminal:**

```bash
xcodebuild -project English_Learning.xcodeproj -scheme English_Learning \
  -destination 'platform=macOS' -derivedDataPath build build
open build/Build/Products/Debug/English_Learning.app
```

If `xcode-select` points to another Xcode, set the right one first, for example:
`export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.

### Optional launch arguments (for demos)

Set these in Xcode under *Edit Scheme → Run → Arguments*. Put each flag that takes a
value on the same line as its value.

| Argument | Effect |
|---|---|
| `-skipOnboarding` | Go straight to the main tabs |
| `-resetOnboarding` | Show onboarding again |
| `-AppleInterfaceStyle Dark` | Force dark mode |
| `-emptyDecks` | Start with no flashcard decks (empty state) |
| `-demoMicDenied` / `-demoFail` | Show the "Say it better" permission or error state |

## Run the tests

```bash
xcodebuild -project English_Learning.xcodeproj -scheme English_Learning \
  -destination 'platform=macOS' -only-testing:English_LearningTests test
```

- The suite has 85 tests in `English_LearningTests`: unit tests for the view models,
  flow (integration) tests, and snapshot tests that render each screen offscreen in
  light and dark mode.
- The app window does not open during unit tests.

## Environment variables and configuration

None. This version has no backend and uses no API keys, so there is nothing to
configure and no secrets file. Future AI calls (speech-to-text, LLM, TTS) are meant to
go through a backend proxy that keeps the keys on the server, never in the app.

## Project structure

```
English_Learning/
  App/        app entry, root tab shell, shared settings
  Core/       shared models (Language, LanguagePair, CEFRLevel) and mock data
  Features/   Onboarding, Flashcards, Paragraphs, Roleplay, SayItBetter, Settings
  Shared/     theme tokens (colors, typography, spacing) and reusable components
English_LearningTests/   unit, flow and snapshot tests
design/                  original screen mockups
```

The app follows MVVM with `@Observable` view models: views only draw state, and the
logic lives in the view models.

## Known limitations

- **UI phase only.** All content is mock data; there is no backend, REST API or real AI.
- **"Say it better" is simulated.** Recording, transcription, corrections and audio
  playback are timed fake steps; the microphone is not used.
- **No persistence.** Decks, cards and progress are lost when the app quits. Only the
  "onboarding done" flag is saved (UserDefaults).
- **No spaced repetition yet.** Review ratings are counted but no FSRS scheduling is done.
- **Tab state resets.** Switching tabs rebuilds the tab, so unsaved changes (for example
  a new deck) can disappear.
- Runs only as a macOS app; the iOS target is not set up.
- UI text is English only; the Finnish UI language is not added yet.
