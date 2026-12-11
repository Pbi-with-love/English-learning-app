---
area: swiftui
depends_on: [001]
parallel_with: [002, 004, 005, 006]
reads: [AGENTS.md, design/stitch_text_note_handler/nordiclingo_design_system.md]
mockups: [design/stitch_text_note_handler/cards_deck_list/code.html, design/stitch_text_note_handler/cards_deck_detail/code.html, design/stitch_text_note_handler/cards_card_editor/code.html, design/stitch_text_note_handler/cards_review_session/code.html, design/stitch_text_note_handler/cards_review_summary/code.html]
---

# Spec 003: Flashcards UI (deck list, deck detail, card editor, review, summary)

## Goal
The Cards tab with mock data: browse decks, open a deck, add or edit a card, run a review session with the 4 rating buttons, and see the summary. No FSRS yet: the interval labels are mock values.

## Acceptance criteria
- [ ] **Deck list** (replaces `CardsRootView`): a "Today's queue" hero card (due count; New/Learning/Review chips; "Review all"), "My decks" rows (icon, name, card count, pair, due chip), "Recommended decks" with level chips and "+ Add deck", and a "+" button in the header for a new deck. Empty state: when there are no decks, show a friendly message and a "Create deck" button (redesign: the mockup has no empty state).
- [ ] **Deck detail**: back to Cards, header with icon, name, count and pair; "Review (N due)" primary button; search field filters the card list live by front or back; rows show front (target, semibold), back (muted) and a status chip (New / Learning in 6m / Review in 3 days); "+" opens the card editor. Search with no results shows "No cards match".
- [ ] **Card editor** (sheet; used for both new and edit): Cancel / title ("New card" or "Edit card") / Save; fields Front (target language) *, Back (known language) *, Base form/lemma with the hint "e.g. talo for talossa", Example sentence; "Also create reverse card" toggle; deck picker. Edit mode only: "Reset progress" and "Delete card" (destructive, with confirmation). Save is disabled until the required fields are filled; required fields show an inline error after they have been touched and left empty.
- [ ] **Review session** (full screen, no tab bar): `ProgressHeader` (`8 / 24`), deck name, the card front with a speaker button (it does nothing in this phase) and the lemma; tapping the card or "Show answer" reveals the meaning and the example with its translation; the 4 rating buttons Again / Hard / Good / Easy with mock intervals (<1m, 6m, 1d, 4d) **appear only after reveal** and replace "Show answer". Rating moves to the next card; after the last card, the summary shows. Close asks for confirmation when at least one card has been rated.
- [ ] **Review summary**: "Session complete", stat tiles (Reviewed, Accuracy, Time), ratings breakdown bars (Again/Hard/Good/Easy counts from the session just done), "Next review: tomorrow, N cards", "Done" back to the deck list.
- [ ] View models are `@Observable` (`DeckListModel`, `DeckDetailModel`, `CardEditorModel`, `ReviewSessionModel`) and hold the logic; views stay small.

## Decisions (Opus's call, override if wrong)
- **The rating buttons appear only after reveal** (the mockup shows both at once): this is the Anki/FSRS pattern, and it stops the user rating before seeing the answer.
- **Accuracy = (Good + Easy) / reviewed.** It is a mock until FSRS lands.
- **One editor for New and Edit**, so there is no separate "new card" mockup to wait for.
- **"Create deck" is a simple sheet** (name and icon); it is not designed in the mockups.

## Scope
- May edit: `English_Learning/Features/Flashcards/**`, `English_Learning/Core/Mock/FlashcardsMock.swift` (new file), `English_LearningTests/Flashcards*`, `English_LearningUITests/Flashcards*`, `artifacts/screenshots/003-flashcards/**`
- Must not touch: `Shared/**`, `App/**`, other `Features/*`, `Core/Mock/MockData.swift`, project.pbxproj, docs/, design/

## Tests (written test-first by the lead)
- Every UI and screenshot test launches the app with `-skipOnboarding` (spec 002 honours it; until then it is ignored).
- Unit `English_LearningTests/FlashcardsTests.swift`: deck search filters by front or back; the editor validates required fields; review: reveal → rate → next card; the counts after rating 4 cards; accuracy math
- UI `English_LearningUITests/FlashcardsUITests.swift`: Cards tab → open "At the store" → Review → show answer → Good ×N → the summary shows → Done
- Screenshot tests: deck list, deck detail, editor, review (front), review (revealed), summary, deck-list empty state (launch argument `-emptyDecks`), each light and dark

## Screenshots
`artifacts/screenshots/003-flashcards/`: the 7 above (×light/dark)

## Boundaries
- Always: tests before report, `Shared/Theme` and `Shared/Components` only, `ui-ux-pro-max`
- Ask first: anything that needs a change in `Shared/` or `App/`
- Never: edit tests after the red commit, push or merge

## Commands
- Test: see `docs/agents/swiftui.md` → Commands

## Failure semantics
A non-zero test exit, or a test changed after the red commit, means the Task failed.
