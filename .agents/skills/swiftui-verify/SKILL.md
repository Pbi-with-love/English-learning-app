---
name: swiftui-verify
description: >-
  Tester (Antigravity Hydrogen subagent, or a Claude worker in the SwiftUI
  role). Runs the unit, integration and snapshot tests on macOS and exports the snapshots
  as evidence for the lead's gate.
---

# SwiftUI verify (macOS)

Never edit source or tests. Report only.

1. `export DEVELOPER_DIR=/Users/camlynh/Downloads/Xcode.app/Contents/Developer`
2. Run the Test command from `docs/agents/swiftui.md` → Commands (unit + integration + snapshot tests in `English_LearningTests`; no UI automation, no lock). Record the exact command plus pass/fail counts.
3. Export the `ImageRenderer` snapshots: `xcrun xcresulttool export attachments --path build/NNN.xcresult --output-path artifacts/screenshots/NNN-<slug>/`
4. Compare each screenshot with the mockup in `design/stitch_text_note_handler/<screen>/code.html` and list the visible differences (clipping, truncation, contrast, misalignment, wrong token).

## Output to the lead
The test command and counts, every screenshot path, and the list of differences or issues. Do not decide pass/fail: the lead decides.
