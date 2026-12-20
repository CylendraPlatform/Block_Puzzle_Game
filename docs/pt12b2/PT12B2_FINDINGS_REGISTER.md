# PT-12B2 — Findings Register

| ID | Severity | Scope | Description | Disposition |
|---|---|---|---|---|
| **PT12B2-F01** | **Resolved** | `a36`–`a40` candidates | Initial `a36`, `a37`, `a38`, `a39`, and `a40` layouts had pinch points / corner traps / >50-step length on `a40`. | **Fixed** by revising internal void geometry and sizing `a40` to a `7x7` octagonal citadel (`50` steps, under `move_budget: 52`). |
| **PT12B2-F02** | **Resolved** | `task-1977` parallel run | Running `test_campaign_map.gd` and `test_campaign_store_isolation.gd` concurrently with APK export caused a transient `project.godot` race. | **Fixed** by re-running both suites sequentially after `project.godot` restoration (`EXIT 0`). |
| **PT12B2-F03** | **Low (Open)** | `docs/pt12b2/` | Untracked deliverable documentation directory flagged by Codex static review. | **Accepted** — committed on `feat/pt-12b2-levels-a36-a40` as required deliverable. |
| **PT12B2-F04** | **Pending Gate** | `a36`–`a40` Gameplay | Human difficulty, fairness, and enjoyment remain hypotheses until Founder playtest. | **Pending Founder playtesting** on `Blockscapes-PT12B2.apk`. |
