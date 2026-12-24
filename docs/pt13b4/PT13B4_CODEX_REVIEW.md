# PT-13B4 Independent Codex Review

**Reviewer:** Codex (`codex exec --sandbox read-only -C D:\Block_Puzzle_Game_PT13B4`)  
**Session ID:** `01a2a94c-a4aa-7592-a668-9a4dd84082e6`  
**Overall Verdict:** `conditional pass` (**0 Critical, 0 High**)

---

## 1. Independent Verification Summary

- **Scope & Protected Files:** `7` tracked files changed (`a16`–`a20`, `witnesses_alpha30.json`, `hints_alpha30.json`); `60/60` protected hashes match (`a01`–`a15` and `a21`–`a60` untouched).
- **Godot `--check` Rerun by Codex:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --log-file NUL --script res://tools/verify_pt13b4.gd -- --check` exited `0` (`~1.27s`), confirming `0` initial exits, `29/32/28/14/29` step witnesses, `a19` `14 <= 14` (`move_budget`), and all `132` stored hint entries.
- **Opening Viability:** `53/53` openings reversible to the initial solvable state (`10/10`, `7/7`, `13/13`, `9/9`, `14/14`).

---

## 2. Medium & Low Findings Dispositions

| Severity | Finding | Disposition |
|---|---|---|
| **Critical / High** | None found. | — |
| **Medium** | `OS.get_user_data_dir()` isolation on Windows (`APPDATA` vs Shell API) not fully demonstrated in logs. | **Addressed:** Documented Windows Shell API behavior and explicit `user://pt08_prog_test/` / `GameLaunch.campaign_store_dir` isolation in `PT13B4_REGRESSION_REPORT.md`. |
| **Low** | Earlier failed `verify_pt13b4.gd -- --check` runs (`EXIT 1` and `EXIT 7`) in `PT13B4_TEST_RESULTS.log` should be explained. | **Addressed:** Documented the two earlier failed runs and final `EXIT 0` (`1.15s`) fix in `PT13B4_REGRESSION_REPORT.md`. |
| **Low** | Experiential boundary phrases ("tactical breather", "hands off smoothly") should be labeled inferred pending playtesting. | **Addressed:** Labeled `INFERRED / pending Founder human playtesting` in `PT13B4_CROSS_BOUNDARY_ANALYSIS.md`. |
