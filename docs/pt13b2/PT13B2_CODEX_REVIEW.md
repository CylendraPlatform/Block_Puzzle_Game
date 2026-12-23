# PT-13B2 Independent Codex Review

**Reviewer:** Codex (`codex exec --sandbox read-only -C D:\Block_Puzzle_Game_PT13B2`)  
**Session ID:** `01a2a4c4-797f-74f2-a3ef-5a29b1680dcc`  
**Overall Verdict:** `core level constraints pass; acceptance evidence needs corrections.` (**0 Critical, 0 High**)

---

## 1. Findings & Dispositions

| Severity | Finding | Disposition |
|---|---|---|
| **Critical** | None identified. | — |
| **High** | None identified. | — |
| **Medium** | `test_pt05db_responsive.gd` logs `BoardSkin: outline of piece b2 failed at cell 41.41 px; drawn cell by cell` on `a27` at `320x690`; `verify_pt13b2.gd` checks `688x1000` only. | **Addressed:** Documented in `PT13B2_REGRESSION_REPORT.md` and `PT13B2_FINDINGS_REGISTER.md` (`F13B2-02`, safe fallback rendering; Galaxy M31 `1080x2340` renders cleanly in `m31_a27.png`). |
| **Medium** | `verify_pt13b2.gd` does not perform the 15,000-state opening searches, and `OS.get_user_data_dir()` isolation details should be stated explicitly. | **Addressed:** Clarified in `PT13B2_SOLVER_HINT_EVIDENCE.md` (15,000-state Python search summarized in `PT13B2_METRICS.json`) and `PT13B2_REGRESSION_REPORT.md`. |
| **Low** | `a28` earliest BFS exit is `9` actions vs `11` witness steps; label `11` explicitly as witness-relative. | **Addressed:** Updated `PT13B2_LEVEL_DESIGN_REPORT.md` to state `11` witness steps / `9` earliest BFS steps. |
| **Low** | Bridge table heading said `a21–a35` while rows ended at `a33`. | **Addressed:** Updated `PT13B2_CROSS_BOUNDARY_ANALYSIS.md` heading to `a21–a33 (W3 Bridge into W4 Opening)`. |

---

## 2. Codex Independent Verification Highlights

- **Scope & Protected Files:** `7` tracked files changed (`a26`–`a30`, `witnesses_alpha30.json`, `hints_alpha30.json`); `60/60` protected hashes match; `a01`–`a25` and `a31`–`a60` untouched.
- **Level Constraints & Hints:** `0` immediate exits, earliest exits `4`, `5`, `9`, `6`, `7` (`>= 4`), `a30` `36 <= 42` (`move_budget`), every initial move reversible to the starting state, and all `183` stored hint entries match.
