---
name: swiftui-verify
description: >-
  Tester (Antigravity Hydrogen subagent, or a Claude worker in the SwiftUI
  role). Runs the full test suite on macOS and exports the UI-test screenshots
  as evidence for the lead's gate.
---

# SwiftUI verify (macOS)

Never edit source or tests. Report only.

1. `export DEVELOPER_DIR=/Users/camlynh/Downloads/Xcode.app/Contents/Developer`
2. Run the full Test command from `docs/agents/swiftui.md` → Commands. Record the exact command plus pass/fail counts.
   - If it fails with "Unable to update application state promptly … grammarly …", quit Grammarly and rerun once. Report it.
3. Export the screenshots that the UI tests attached:
   `xcrun xcresulttool export attachments --path build/NNN.xcresult --output-path artifacts/screenshots/NNN-<slug>/`
   The screenshot tests launch the app twice: plain (light) and with `app.launchArguments += ["-AppleInterfaceStyle", "Dark"]` (dark).
4. Compare each screenshot with the mockup in `design/stitch_text_note_handler/<screen>/code.html` and list the visible differences (clipping, truncation, contrast, misalignment, wrong token).

## Output to the lead
The test command and counts, every screenshot path, and the list of differences or issues. Do not decide pass/fail: the lead decides.
