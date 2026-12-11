---
area: swiftui
depends_on: [001]
parallel_with: [002, 003, 004, 006]
reads: [AGENTS.md, design/stitch_text_note_handler/nordiclingo_design_system.md]
mockups: [design/stitch_text_note_handler/read_paragraph_list/code.html, design/stitch_text_note_handler/read_paragraph_reader/code.html, design/stitch_text_note_handler/read_paragraph_quiz/code.html, design/stitch_text_note_handler/shared_add_to_flashcards/code.html]
---

# Spec 005: Example paragraphs UI (list, reader, quiz)

## Goal
The Read tab with mock content: filter texts by level, read one with tap-a-word meanings and a translation toggle, add a word to flashcards, then answer 3 comprehension questions.

## Acceptance criteria
- [ ] **List** (replaces `ReadRootView`): title "Read" with a pair chip; level filter chips All/A1–C1 (single select, horizontal scroll); text cards (topic, level chip, "3 min read" or a quiz score "3/3" with a check, target title semibold, translated title muted). Empty filter state: "More texts coming soon · We are preparing new Finnish stories for this level" (the target language comes from the pair).
- [ ] **Reader** (pushed; the tab bar stays hidden): back "Read", level chip, "Aa" text-size control (3 steps), an audio bar (play/pause, `0:14 / 0:52`, a no-op timer), topic, "Tap any word for meaning", the title, and the paragraph where **every word is tappable**. Tapping a word highlights it and shows the word-meaning panel at the bottom (form, "base: …", meaning, listen button, "+ Cards" → `AddToFlashcardsSheet` prefilled with the form, meaning, lemma and the containing sentence). A "Show translation" toggle shows the full translation under the text. Primary "Take the quiz (3 questions)".
- [ ] **Quiz** (full screen): `ProgressHeader` (`Question 1 of 3`), the paragraph title, "Comprehension · A2", the question, 3 options. Selecting an option checks it immediately: correct → success style and a check, with an explanation box "Correct! From the text: <quote>"; wrong → error style on the choice, success on the right answer, and the same explanation box. "Next question" (on the last question: "See result") stays disabled until an answer is chosen. The result: score `x/3`, "Back to texts"; the list card then shows the score.
- [ ] Mock content: 4 A2 texts from the mockup (Lauantai saunassa with a full word glossary and 3 questions; the other 3 can carry shorter glosses).
- [ ] `ReaderModel` and `QuizModel` are `@Observable`.

## Decisions (Opus's call, override if wrong)
- **Word tokens are built with a wrapping flow layout of buttons** (a custom `Layout`), not `AttributedString` links, so each word gets a 44pt-high target and a VoiceOver label.
- **Quiz result screen added** (not in the mockups): a small score card, because the flow needs an end.
- "Aa" cycles bodyLg → 20pt → 23pt; no extra settings screen.

## Scope
- May edit: `English_Learning/Features/Paragraphs/**`, `English_LearningTests/Paragraphs*`, `English_LearningUITests/Paragraphs*`, `artifacts/screenshots/005-paragraphs/**`
- Must not touch: `Shared/**`, `App/**`, `Core/**`, other `Features/*`, project.pbxproj, docs/, design/

## Tests (written test-first by the lead)
- Every UI and screenshot test launches the app with `-skipOnboarding` (spec 002 honours it; until then it is ignored).
- Unit `English_LearningTests/ParagraphsTests.swift`: level filter; tokenizing keeps punctuation out of the tappable word; looking up the gloss for "saunan" gives base "sauna"; quiz scoring; Next stays disabled until an answer is chosen
- UI `English_LearningUITests/ParagraphsUITests.swift`: Read → A2 → Lauantai saunassa → tap "saunan" → the meaning panel shows "sauna" → + Cards → Add → Take the quiz → answer 3 → the result → back, and the list shows the score
- Screenshot tests: list, list empty (C1), reader, reader with the meaning panel, reader with the translation, quiz correct, quiz wrong, result, each light and dark

## Screenshots
`artifacts/screenshots/005-paragraphs/`: the 8 above (×light/dark)

## Boundaries
- Always: tests before report, `Shared/Theme` and `Shared/Components` only, `ui-ux-pro-max`
- Ask first: anything that needs a change in `Shared/`, `Core/` or `App/`
- Never: edit tests after the red commit, push or merge

## Commands
- Test: see `docs/agents/swiftui.md` → Commands

## Failure semantics
A non-zero test exit, or a test changed after the red commit, means the Task failed.
