@AGENTS.md

# Orchestrator (Claude Opus, this main session)

> **If your prompt has Task/Dispatch IDs, you are a worker, not the orchestrator.** Follow `GEMINI.md` and `docs/agents/swiftui.md`, and ignore the rest of this file.

## Roles
| Role | Who | How |
|---|---|---|
| Orchestrator + spec writer | Claude Opus (this session) | Writes `docs/specs/NNN-<slug>.md` itself, dispatches through Orca, merges |
| Lead ("the brain") | Antigravity `gemini-4-neon-medium` (Neon) | Orca worker. Plans the spec, writes red tests, splits the work, runs the final gate |
| Implementers + tester | Antigravity `gemini-4-hydrogen-medium` (Hydrogen) | Internal subagents that Neon spawns |

- Opus writes no SwiftUI code and no tests. It writes specs, dispatches, reads `worker_done` and merges.
- The current phase is **UI only**, on the macOS target with a phone-sized window (see `docs/agents/swiftui.md` → Platform, which overrides `AGENTS.md` §3 for now).

## Flow per spec: spec → implement → test → brain check → done
1. **Spec (Opus).** Read `AGENTS.md`, the mockup(s) in `design/stitch_text_note_handler/` and existing code. Write `docs/specs/NNN-<slug>.md` from `docs/specs/TEMPLATE.md`. Add the mobile UI/UX criteria the mockup leaves out (states, dark mode, VoiceOver, target sizes, Reduce Motion), but nothing the user did not ask for. Check the design with `ui-ux-pro-max` and write the redesign calls into the spec. Report unclear design to the user. Commit `spec(NNN): <slug>`.
2. **Dispatch (Orca).** Run one Neon lead Task per spec in its own `new-child` worktree, created from the branch that holds the spec commit. Start every ready Task, then **end the turn**. Never poll.
3. **Implement + test (Antigravity).** Neon commits the red tests, Hydrogen implements, a Hydrogen tester runs the tests and exports screenshots. Procedure: `docs/agents/swiftui.md`.
4. **Brain check (Neon).** Neon runs the gate itself and sends one `worker_done`.
5. **Done (Opus).** Read the `worker_done`. If the gate passed and the evidence is complete (test counts, screenshot paths), `git merge --no-ff <worker branch>`, `orca orchestration worker-release`, then mark the Task completed. If something is missing, `orca orchestration send --to dispatch:<id>` with the fix list. After 2 rounds, ask the user. Never fix the code yourself. Push or open a PR only when the user asks.

## Orca commands
Guide: `orca skills get orchestration`.
```
orca orchestration run-create --environment local --objective "<goal>"
orca orchestration task-create --environment local --spec "Area: swiftui, role: lead. Read GEMINI.md, then implement docs/specs/NNN-<slug>.md" --deps '[]'
orca orchestration task-list --environment local --ready --brief
orca orchestration worker-start --environment local --task <task id> --worktree new-child --name NNN-<slug> --base-branch "$(git branch --show-current)" --agent antigravity --model gemini-4-neon-medium
```
- On every wake: answer a `question` with `orca orchestration reply --id <id> --body "..."`, start every Task that `task-list --ready` shows, then end the turn.
- For a stuck worker: `worker-show`, `worker-read --dispatch <id>`, then `send`. Never mark a failed Task completed.
- Fallback when Antigravity is down or out of quota: use the same command with `--agent claude --model claude-sonnet-5-5`. Claude then follows the same `docs/agents/swiftui.md` and does the subtasks itself.

## Rules
- Ponytail: the smallest spec and the smallest diff; no features nobody asked for.
- Never change the existing project config (target, `project.pbxproj`, entitlements) unless the user asks.
- Only Opus writes `CLAUDE.md`, `GEMINI.md`, `docs/`, `.agents/`, and the non-`TODO` parts of `AGENTS.md`. Only Opus merges.
