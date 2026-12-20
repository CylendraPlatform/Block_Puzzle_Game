# PT-12B6 — Findings Register

| ID | Severity | Scope | Description | Disposition |
|---|---|---|---|---|
| **PT12B6-F01** | **Resolved** | `a56` geometry | Initial `a56` `[2,1]` void blocked `g_top` lane and prevented `VIABLE >= 2` in 100 attempts. | **Fixed** using `[2,2],[5,2]`; solved (`46` steps, `5` verified viable openings). |
| **PT12B6-F02** | **Medium (Design / Pending Gate)** | `a60` finale | Codex noted `a60` has shorter par (`49`) than `a59` (`65`) and no blockers/triggers. | **Documented** in `PT12B6_STRATEGIC_DECISION_QUALITY.md`; `a60` has `91.7%` occ (`3` free cells) within `72`-move budget. Final evaluation pending Founder playtest. |
| **PT12B6-F03** | **Low (Open)** | `test_classic_equivalence.gd` | Full 100-level run (~21m) was cancelled after `legacy-1..22` (`0` failures) to complete handoff within session bounds. | **Accepted residual risk** — zero `.gd`/Classic files changed since full `a87621a` pass (`0` failures). |
| **PT12B6-F04** | **Pending Gate** | `a56`–`a60` & Full Campaign | Human difficulty, fairness, and finale enjoyment remain hypotheses until Founder playtest. | **Pending Founder playtesting** on `Blockscapes-PT12B6.apk`. |
