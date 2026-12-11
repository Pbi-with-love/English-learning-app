---
area: swiftui
depends_on: []
parallel_with: []
reads: [AGENTS.md]
mockups: [design/stitch_text_note_handler/<screen>/code.html]
---

# Spec NNN: <title>

## Goal
<one or two sentences>

## Acceptance criteria
- [ ] <behaviour / layout matching the mockup>
- [ ] Mobile UI/UX: <the checklist items from `swiftui-implement` that apply, plus anything the mockup leaves out>

## Decisions (Opus's call, override if wrong)
- <decision> — <why>

## Scope
- May edit: <paths under English_Learning/, English_LearningTests/, English_LearningUITests/>
- Must not touch: project.pbxproj, entitlements, build settings, docs/, design/, AGENTS.md, CLAUDE.md, GEMINI.md

## Tests (written test-first by the lead)
The lead commits `test(NNN)` red first; the tests are read-only after that commit.
- Unit (Swift Testing): <file> — <what>
- Integration (Swift Testing, through the view models, no UI): <Feature>FlowTests.swift — <flow>
- Snapshot (`ImageRenderer` + `XCTAttachment` `.keepAlways`, light + dark): <Feature>SnapshotTests.swift — <screen>

## Screenshots
Exported to `artifacts/screenshots/NNN-<slug>/` (light and dark for each):
- <screen>

## Boundaries
- Always: run the tests before reporting, use the `Shared/Theme` tokens and `Shared/Components`, make the smallest diff that passes
- Ask first (`orca orchestration ask`): new dependencies, project or build-setting changes, edits outside scope, a test that looks wrong
- Never: edit tests after the red commit, write docs/ or design/, push or merge

## Open questions
- ...

## Commands
- Test: see `docs/agents/swiftui.md` → Commands

## Failure semantics
A non-zero test exit, or a test changed after the red commit, means the Task failed.
