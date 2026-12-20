# PT-12B3 — Findings Register

| ID | Severity | Scope | Description | Disposition |
|---|---|---|---|---|
| **PT12B3-F01** | **Resolved** | `a45` geometry | Initial `a45` 3-cell diagonal center void (`[2,2],[3,3],[4,4]`) prevented bounded solve within 90 attempts. | **Fixed** using clean 2-cell central pillar (`[3,3],[3,4]`); solved (`68` steps, `86.0%` occ) and passed `BoardSkin` (`bad=0, fallback=0`). |
| **PT12B3-F02** | **Resolved** | Codex High (Sandbox) | Codex sandbox lacked `godot` CLI to run `verify_pt08_batch.gd` and `test_pt08_campaign.gd`, and flagged `docs/pt12b3/` as untracked. | **Resolved:** All 16 Godot suites (`EXIT 0`) and `verify_pt08_batch.gd` (`EXIT 0`) ran locally; `docs/pt12b3/` committed as deliverable. |
| **PT12B3-F03** | **Pending Gate** | `a41`–`a45` Gameplay | Human difficulty, fairness, and enjoyment remain hypotheses until Founder playtest. | **Pending Founder playtesting** on `Blockscapes-PT12B3.apk`. |
