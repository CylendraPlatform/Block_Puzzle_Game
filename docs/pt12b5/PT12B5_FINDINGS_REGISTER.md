# PT-12B5 — Findings Register

| ID | Severity | Scope | Description | Disposition |
|---|---|---|---|---|
| **PT12B5-F01** | **Resolved** | `a51` geometry | Initial `a51` diagonal center voids (`[3,2],[4,3]`) slowed bounded solve. | **Fixed** using staggered `[2,1],[5,4]`; solved (`38` steps, `13/13` viable openings) and passed `BoardSkin` (`bad=0, fallback=0`). |
| **PT12B5-F02** | **Low (Open)** | `docs/pt12b5/` | Deliverable documentation directory flagged as untracked before commit. | **Accepted** — committed on `feat/pt-12b5-levels-a51-a55` as required deliverable. |
| **PT12B5-F03** | **Pending Gate** | `a51`–`a55` Gameplay | Human difficulty, fairness, and enjoyment remain hypotheses until Founder playtest. | **Pending Founder playtesting** on `Blockscapes-PT12B5.apk`. |
