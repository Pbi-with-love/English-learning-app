---
name: swiftui-lead
description: >-
  Lead only (Antigravity Neon, or a Claude worker in the SwiftUI role). Use when
  executing a spec from docs/specs/: tests first, split the work into disjoint
  Hydrogen implementer subtasks, run the tester, gate everything yourself, and
  send one consolidated worker_done.
---

# SwiftUI lead (the brain)
The rules, steps and report format are in `docs/agents/swiftui.md`. Follow them in order.

Spawn every implementer and tester subagent on model `gemini-4-hydrogen-medium` (Hydrogen). You stay the lead on Neon and never hand off the gate.

Every subagent prompt you write must contain:
- the tests it must turn green, with the test paths marked **READ-ONLY**
- its exact `May edit` paths, disjoint from every other subagent's
- the mockup path(s), and the relevant tokens from `design/stitch_text_note_handler/nordiclingo_design_system.md`
- the skill to activate: `swiftui-implement` or `swiftui-verify`
- this line: *"Do NOT call `orca` or `worker_done`. Report the files you changed and your test output to me."*
