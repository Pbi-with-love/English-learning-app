---
area: swiftui
depends_on: [001]
parallel_with: [002, 003, 004, 005]
reads: [AGENTS.md, design/stitch_text_note_handler/nordiclingo_design_system.md]
mockups: [design/stitch_text_note_handler/speak_prompt_record/code.html, design/stitch_text_note_handler/speak_processing/code.html, design/stitch_text_note_handler/speak_say_it_better_result/code.html]
---

# Spec 006: Say it better UI (prompt & record, processing, result)

## Goal
The Speak tab as a clickable demo with mock data: answer a prompt by "recording" or typing, watch the processing steps, then see the natural version and 3 corrections. No microphone, STT, LLM or TTS in this phase: every step is simulated.

## Acceptance criteria
- [ ] **Prompt & record** (replaces `SpeakRootView`): header "Say it better", a "Demo" chip and a level chip; "Today's question" card with the target-language prompt ("Mitä teit eilen?"), its translation with a "Hide translation" toggle, and "New question" (shuffles the mock prompts). Recorder: "Speak for 20–60 seconds. Mistakes are fine!", a large mic button (`speak.record`, min 72pt).
  - **Idle → Recording**: the mic turns into a stop button, a live timer `0:00` counts up, and a calm level animation plays (static when Reduce Motion is on). Stop is disabled before 0:03 (so a too-short answer is not sent); the recording auto-stops at 1:00.
  - Stop → Processing.
  - "Prefer typing?" expands a text area ("Write your answer in Finnish…", the language from the pair) and "Get feedback", which is disabled while the text is empty.
- [ ] **Processing** (full screen, no tab bar): an emblem with a spinner, "Polishing your Finnish…", "This takes just a few seconds", and a 3-step checklist (Transcribing → Finding better ways → Preparing audio) that advances on a timer (about 0.8s per step; instant in UI tests via the `-fastDemo` launch argument). The typed path skips "Transcribing". "Cancel" returns to the prompt.
- [ ] **Result**: header "Feedback", Demo chip, the question; "What you said" (the transcript, with error words underlined in the error color); "A more natural way" (fixed words highlighted in the success color) with "Play audio" / "Slowly" (no-op); "3 things to learn": each row shows `original → better`, a plain explanation and "+ Cards" (→ `AddToFlashcardsSheet`). Primary "Try another question" (a new prompt), secondary "Done" (back to the prompt).
- [ ] **Error states** (redesign: missing from the mockups): mic permission denied (an explanation plus "Type instead") and processing failed ("Something went wrong" plus "Try again"), reachable in this phase through the launch arguments `-demoMicDenied` and `-demoFail`.
- [ ] `SayItBetterModel` (`@Observable`) is a small state machine: `idle → recording → processing(step) → result | failed`; the mock result follows the AGENTS.md §7 JSON shape (`natural_version`, `corrections[3]`).

## Decisions (Opus's call, override if wrong)
- **The "Your turn · Listen and repeat" shadowing recorder on the result screen is dropped.** Recording with no feedback is a dead end, and pronunciation scoring is out of scope (AGENTS.md §2).
- **The 0:23 timer in the processing header is dropped.** A processing screen shows progress steps; the recorded length is not useful there.
- **Error and permission states added**, because AGENTS.md §7 asks for graceful errors and the mockups have none.

## Scope
- May edit: `English_Learning/Features/SayItBetter/**`, `English_LearningTests/SayItBetter*`, `English_LearningUITests/SayItBetter*`, `artifacts/screenshots/006-say-it-better/**`
- Must not touch: `Shared/**`, `App/**`, `Core/**`, other `Features/*`, project.pbxproj, docs/, design/

## Tests (written test-first by the lead)
- Every UI and screenshot test launches the app with `-skipOnboarding` (spec 002 honours it; until then it is ignored).
- Unit `English_LearningTests/SayItBetterTests.swift`: the state transitions (record → stop → processing → result; the typed path skips transcribing; cancel; fail → retry); stop is disabled before 3s; auto-stop at 60s (with an injected clock); Get feedback is disabled while the text is empty
- UI `English_LearningUITests/SayItBetterUITests.swift` (with `-fastDemo`): Speak → record → stop → result shows 3 corrections → Try another question; then the typed path; the `-demoMicDenied` path shows "Type instead"
- Screenshot tests: prompt idle, recording, typing open, processing, result, mic denied, failed, each light and dark

## Screenshots
`artifacts/screenshots/006-say-it-better/`: the 7 above (×light/dark)

## Boundaries
- Always: tests before report, `Shared/Theme` and `Shared/Components` only, `ui-ux-pro-max`
- Ask first: anything that needs a change in `Shared/`, `Core/` or `App/`
- Never: edit tests after the red commit, push or merge, add real audio or networking

## Commands
- Test: see `docs/agents/swiftui.md` → Commands

## Failure semantics
A non-zero test exit, or a test changed after the red commit, means the Task failed.
