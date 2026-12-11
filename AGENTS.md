# [AGENT.md](http://AGENT.md)

Guidance for AI coding agents (and humans) working on this repository.

## 1. Project overview

An iOS app for learning **English ↔ Finnish**, built with **SwiftUI**.

- Finnish speakers use it to learn English; English speakers use it to learn Finnish.
- The **language pair is configuration**, not hardcoded: every feature works for both directions (`en→fi`, `fi→en`).
- This is a **learning/portfolio project**, not a commercial product. Copying proven patterns from Duolingo, Anki, Quizlet, ELSA is fine. Prefer simple, readable solutions over clever ones.
- App name: TBD.

## 2. Features & scope

The four features are **mostly independent**. The only link between them is a manual **"+ Add to flashcards"** button that the user taps.


| #   | Feature                  | Description                                                                                                                                                                                                                             | Uses AI at runtime?        |
| --- | ------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------- |
| 1   | **Flashcards + SRS**     | Two-sided cards, reviewed with a spaced-repetition algorithm (FSRS). Users create their own decks or use built-in recommended decks (by level/topic).                                                                                   | No                         |
| 2   | **Example paragraphs**   | Short reading texts by CEFR level (A1–C1). Tap a word to see its meaning, play TTS audio, answer 2–3 comprehension questions.                                                                                                           | No (content pre-generated) |
| 3   | **Roleplay path**        | Duolingo-style fixed path of scripted dialogues. Each lesson is one real-life situation. The user completes exercises on their turns (choose reply, fill blank, word bank, listen & choose, match pairs). Linear, **not** personalized. | No (content pre-generated) |
| 4   | **Say it better** (demo) | User speaks (or types) a few sentences → speech-to-text → LLM returns a natural version + the 3 most useful corrections → user listens to the corrected version via TTS. **Demo quality only**, no long-term error history.             | Yes                        |


### Out of scope (for now)

- Realtime voice conversation with AI.
- Pronunciation scoring.
- Adaptive/personalized learning paths.
- Accounts, sync, social features, gamification beyond basic streak/progress.
- Monetization.

## 3. Tech stack


| Area                 | Choice                                                                              | Notes                                                                                                                                                                   |
| -------------------- | ----------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Language             | Swift 6                                                                             | Strict concurrency on where practical.                                                                                                                                  |
| UI                   | SwiftUI                                                                             | No UIKit unless a feature truly needs it.                                                                                                                               |
| Min iOS              | iOS 17                                                                              | Needed for `@Observable` and SwiftData.                                                                                                                                 |
| State / architecture | MVVM with `@Observable`                                                             | Do **not** introduce TCA or other heavy architecture frameworks.                                                                                                        |
| Persistence          | SwiftData                                                                           | Cards, decks, review logs, lesson progress.                                                                                                                             |
| SRS algorithm        | FSRS                                                                                | Use an existing Swift implementation from the open-spaced-repetition project if suitable; otherwise port from `ts-fsrs`/`py-fsrs` into `Core/SRS`. Must be unit-tested. |
| Networking           | `URLSession` + async/await                                                          | No Alamofire.                                                                                                                                                           |
| Audio                | AVFoundation                                                                        | `AVAudioRecorder` for recording, `AVAudioPlayer` for playback.                                                                                                          |
| Speech-to-text       | Cloud STT (e.g. Whisper / gpt-4o-transcribe) via backend proxy                      | Apple `Speech` framework allowed as offline fallback.                                                                                                                   |
| LLM                  | Via backend proxy                                                                   | Prompt takes `sourceLang`, `targetLang`, `level` as parameters.                                                                                                         |
| TTS                  | Pre-generated audio files for static content; cloud TTS via proxy for Say it better |                                                                                                                                                                         |
| Backend proxy        | Small serverless function (e.g. Cloudflare Worker or Supabase Edge Function)        | Only purpose: hide API keys and forward requests.                                                                                                                       |
| Dependencies         | Swift Package Manager only                                                          | Keep third-party packages to a minimum.                                                                                                                                 |
| Tests                | Swift Testing (`@Test`)                                                             | XCTest only for UI tests.                                                                                                                                               |


**Never put API keys in the iOS app.** All AI calls go through the backend proxy.

## 4. Project structure

```
App/
  AppEntry.swift            # @main, SwiftData container, root navigation
  AppSettings.swift         # selected language pair, level, preferences
Core/
  Models/                   # SwiftData models + shared value types
  SRS/                      # FSRS scheduler (pure Swift, no UI, fully tested)
  Content/                  # loading/decoding bundled JSON content
  Networking/               # API client for backend proxy
  Audio/                    # recorder, player
Features/
  Flashcards/               # deck list, card editor, review session
  Paragraphs/               # paragraph list, reader, quiz
  Roleplay/                 # path map, lesson player, exercise views
  SayItBetter/              # record → result → playback
Shared/
  Components/               # reusable SwiftUI views (buttons, cards, progress)
  Extensions/
Resources/
  Content/                  # bundled JSON: paragraphs, roleplay lessons, recommended decks
  Audio/                    # pre-generated TTS files
Tests/
backend/                    # proxy functions (separate from the Xcode project)
scripts/                    # offline content-generation scripts (LLM → JSON)

```

Each feature folder contains its `View`s, `ViewModel`s (`@Observable` classes) and feature-specific helpers. Features must not import each other; shared logic goes in `Core/`.

## 5. Data model (initial)

```swift
enum Language: String, Codable { case en, fi }

struct LanguagePair: Codable, Hashable {
    let source: Language   // language the user knows
    let target: Language   // language being learned
}

enum CEFRLevel: String, Codable, CaseIterable { case a1, a2, b1, b2, c1 }

```

SwiftData models:

- **Deck**: `id`, `name`, `pair`, `isBuiltIn`, `cards`
- **Card**: `id`, `front`, `back`, `lemma?` (base form, important for Finnish), `exampleSentence?`, `sourceFeature?` (`manual | paragraph | roleplay | sayItBetter`), FSRS state (`due`, `stability`, `difficulty`, `reps`, `lapses`, `state`, `lastReview`)
- **ReviewLog**: `cardId`, `rating` (again/hard/good/easy), `reviewedAt`, `elapsedDays`, `scheduledDays`
- **LessonProgress**: `lessonId`, `completedAt?`, `correctCount`, `totalCount`
- **ParagraphProgress**: `paragraphId`, `readAt?`, `quizScore?`

Notes:

- A two-way card (FI→EN and EN→FI) is stored as **two separate cards** with independent SRS state.
- Finnish words inflect heavily: store the **lemma** (e.g. `talo`) plus the form seen in context (e.g. `talossa`) when available.

## 6. Static content format

All paragraphs, roleplay lessons and recommended decks are **bundled JSON** in `Resources/Content/`, decoded with `Codable`. Content is generated offline by scripts in `scripts/` and reviewed by a human before being committed.

Roleplay lesson example:

```json
{
  "id": "fi-a1-store-coffee",
  "pair": "en->fi",
  "level": "A1",
  "unit": "Kaupassa – At the store",
  "title": "Buying coffee",
  "goal": "Order a coffee and ask for oat milk",
  "turns": [
    { "speaker": "npc", "text": "Hei! Mitä saisi olla?",
      "translation": "Hi! What would you like?", "audio": "fi_store_01.mp3" },
    { "speaker": "user", "type": "choose_reply",
      "options": ["Yksi kahvi, kiitos.", "Minä olen kahvi.", "Kahvi on hyvä."],
      "answer": 0,
      "explanations": [null, "This means 'I am coffee'.", "This means 'Coffee is good'."],
      "items": ["kahvi", "kiitos"] }
  ]
}

```

Exercise types (`type`): `choose_reply`, `fill_blank`, `word_bank`, `listen_choose`, `match_pairs`.

Rules:

- Wrong options should reflect **realistic learner mistakes** (e.g. wrong Finnish case), not random words.
- Every user turn has a short explanation for each wrong option.
- `items` lists vocabulary the turn teaches (used by the "+ Add to flashcards" button).

## 7. Say it better (demo) flow

1. Show a prompt question in the target language, matched to the user's level.
2. Record audio (max \~60 s) or accept typed text.
3. `POST /transcribe` → transcript.
4. `POST /improve` with `{ transcript, pair, level }` → structured JSON: 
   ```json
   {
     "natural_version": "...",
     "corrections": [
       { "original": "...", "better": "...", "explanation": "..." }
     ]
   }
   
   ```

    Exactly 3 corrections (fewer if the input is already good). Explanations in simple language.
5. `POST /tts` with the natural version → audio, then play it.

Handle errors gracefully (network failure, empty transcript, mic permission denied). No history is persisted beyond the current session.

## 8. Coding conventions

- SwiftUI views stay small; extract subviews when a `body` grows beyond ~50 lines.
- Business logic lives in ViewModels or `Core/`, never inside `View` bodies.
- Use `async/await`; no Combine for new code.
- Use `String(localized:)` / String Catalogs for all UI text. UI languages: English and Finnish.
- No force unwraps (`!`) outside of tests and previews.
- Every view should have a `#Preview` with sample data.
- Pure logic (SRS scheduling, content decoding, answer checking) must have unit tests.
- Naming: types `UpperCamelCase`, everything else `lowerCamelCase`; files named after their main type.

## 9. Rules for agents

- Read this file before making changes. If a request conflicts with the scope in section 2, ask first.
- Do not add new third-party dependencies without asking.
- Do not hardcode a language direction; always go through `LanguagePair`.
- Do not commit API keys, secrets or `.env` files.
- Keep changes focused: one feature or fix per change, with tests where logic changed.
- When generating learning content, follow the JSON schema in section 6 exactly and flag any Finnish you are unsure about for human review.

## 10. Roadmap

1. **Flashcards + FSRS**: data model, deck/card CRUD, review session, built-in decks. (No AI.)
2. **Example paragraphs**: reader, tap-to-translate, TTS playback, quiz, "+ Add to flashcards".
3. **Roleplay path**: path map, lesson player, 5 exercise types, progress tracking.
4. **Say it better (demo)**: backend proxy, recording, STT → LLM → TTS pipeline.
5. Polish: onboarding (choose language pair + level), streak, settings.