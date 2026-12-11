---
area: swiftui
depends_on: [001]
parallel_with: [002, 003, 005, 006]
reads: [AGENTS.md, design/stitch_text_note_handler/nordiclingo_design_system.md]
mockups: [design/stitch_text_note_handler/learn_path_map/code.html, design/stitch_text_note_handler/learn_lesson_player/code.html, design/stitch_text_note_handler/learn_lesson_complete/code.html]
---

# Spec 004: Roleplay path UI (path map, lesson player, lesson complete)

## Goal
The Learn tab with mock content: a Duolingo-style path of units and lessons, a lesson player that runs one scripted dialogue with the 5 exercise types, and a completion screen.

## Acceptance criteria
- [ ] **Path map** (replaces `LearnRootView`): header with a pair badge ("EN → FI"), streak (flame + 7) and a settings gear (`learn.settings`, calls `openSettings`). Unit cards (title "Unit 1 · Kaupassa – At the store", level chip, "3 of 5 dialogues completed" with progress). Lesson nodes are circles in a gently zig-zag path: completed (check, primary), current (larger, pulsing with `nodePulse`), locked (lock, muted). Tapping the current or a completed node opens a popover card (title, "6 turns · Café roleplay", goal, "Start lesson"); a locked node shows "Complete the previous lesson to unlock". Locked Unit 2 shows "Complete Unit 1 to unlock".
- [ ] **Lesson player** (full screen, no tab bar): `ProgressHeader` (turn `2 / 6`), lesson subtitle; chat bubbles for NPC turns (avatar, target text, replay audio button, a per-bubble "Show/Hide translation") and the user's past replies. On a user turn, **exactly one exercise** is shown in the bottom area, by the turn's `type`:
  - `choose_reply`: 3 option buttons
  - `fill_blank`: a sentence with a blank plus 3–4 word chips
  - `word_bank`: tap chips to build the answer line; tap a placed chip to remove it
  - `listen_choose`: play and slow-play buttons plus 3 options (audio is a no-op)
  - `match_pairs`: two columns; tapping a target word and then its meaning locks the pair
  
  "Check" is disabled until an answer is given. After Check, a **feedback sheet** slides up (`sheetEnter`): correct → success color, "Great!", the answer, "+ Add to flashcards" (opens `AddToFlashcardsSheet` for the turn's `items`), "Continue"; wrong → error color, the correct answer, the explanation for the chosen option, "Continue". Continue appends the user bubble and moves to the next turn.
- [ ] **Lesson complete**: trophy, "Lesson complete!", lesson and unit, stat tiles (Accuracy, Time, New words), "Words from this lesson" with a "+" per word and "Add all" (a mock that marks them added), primary "Continue" (back to the path, the next node becomes current) and secondary "Retry lesson".
- [ ] The mock lesson "Buying coffee" (en→fi) is a Swift value that mirrors the AGENTS.md §6 JSON schema (`turns` with `speaker`, `type`, `options`, `answer`, `explanations`, `items`), with at least one turn of each of the 5 types.
- [ ] `LessonPlayerModel` (`@Observable`) holds the state: current turn, the selected answer, the check result, the score.

## Decisions (Opus's call, override if wrong)
- **Redesign: one exercise per user turn.** The mockup puts all 5 exercise types on one screen behind a "Choose/Fill/Words/Listen/Match" switcher. That is a type showcase, not a flow, and AGENTS.md §6 gives each turn exactly one `type`. The switcher is dropped.
- **Feedback goes in a bottom sheet** (the Duolingo pattern), not inline, so the Check/Continue button stays in the same thumb position.
- Lesson 3's node in the mockup shows a stray "Start" label even though it is completed; it is ignored.
- The mock content lives in `Features/Roleplay/RoleplayMock.swift` (no JSON loader in the UI-only phase).

## Scope
- May edit: `English_Learning/Features/Roleplay/**`, `English_LearningTests/Roleplay*`, `English_LearningUITests/Roleplay*`, `artifacts/screenshots/004-roleplay/**`
- Must not touch: `Shared/**`, `App/**`, `Core/**`, other `Features/*`, project.pbxproj, docs/, design/

## Tests (written test-first by the lead)
- Every UI and screenshot test launches the app with `-skipOnboarding` (spec 002 honours it; until then it is ignored).
- Unit `English_LearningTests/RoleplayTests.swift`: answer checking for each of the 5 types (right and wrong); Check is disabled without an answer; the score and accuracy after a lesson; word_bank add/remove; match_pairs locking
- UI `English_LearningUITests/RoleplayUITests.swift`: Learn → tap the current node → Start lesson → answer every turn → Lesson complete → Continue → back on the path
- Screenshot tests: path map, popover open, each of the 5 exercise types, feedback correct, feedback wrong, lesson complete, each light and dark

## Screenshots
`artifacts/screenshots/004-roleplay/`: the 10 above (×light/dark)

## Boundaries
- Always: tests before report, `Shared/Theme` and `Shared/Components` only, `ui-ux-pro-max`
- Ask first: anything that needs a change in `Shared/`, `Core/` or `App/`
- Never: edit tests after the red commit, push or merge

## Commands
- Test: see `docs/agents/swiftui.md` → Commands

## Failure semantics
A non-zero test exit, or a test changed after the red commit, means the Task failed.
