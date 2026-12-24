# PT-13B4 Regression & Compatibility Report

**Command Pattern:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path D:\Block_Puzzle_Game_PT13B4 --script res://<suite>` (plus `-- --check` for `verify_pt13b4.gd`)  
**Isolated Environment:** `$env:APPDATA = $env:TEMP\pt13b4_appdata` was set in the shell, though on Windows `OS.get_user_data_dir()` resolves via Shell API (`%APPDATA%\Godot\app_userdata\Block Puzzle Game`); save-mutating tests isolate state via explicit `user://pt08_prog_test/` (`test_pt08_campaign.gd`) and `GameLaunch.campaign_store_dir` (`test_pt05db_responsive.gd`).  
**Full Log:** `docs/pt13b4/PT13B4_TEST_RESULTS.log` (note: the log preserves two earlier failed `verify_pt13b4.gd -- --check` attempts — `EXIT 1` from a `KIND_EXIT` parse error and `EXIT 7` from JSON `int`-vs-`float` comparison — before both were fixed and the final `verify_pt13b4.gd -- --check` passed with `EXIT 0` in `1.15s`, independently re-verified by Codex in `~1.27s`).  
**Log Diagnostic Qualification:** All 12 executed Godot scripts (`verify_pt13b4.gd -- --check` + 11 regression suites) exited `0`. Godot headless CLI prints benign shutdown `WARNING: ... ObjectDB instances were leaked at exit` / `ERROR: ... resources still in use at exit` lines on exit, and negative-path assertions in `test_alpha30_preview.gd` / `test_pt06b_progression_economy.gd` emit expected `ERROR: GameLaunch: ...` lines while passing all assertions (`0 failure(s)`). At `320x690` (`cell=41.41 px`), `test_pt05db_responsive.gd` logs the pre-existing `BoardSkin` fallback warning for `a27` piece `b2` (`drawn cell by cell`; `--headless` mode does not test windowed rendering, which is covered by Galaxy M31 device screenshots).  
**Protected Files:** `60/60` verified unchanged (`0` SHA-256 mismatches against `PROTECTED_BASE_HASHES.txt`)

---

## 1. Test Execution Summary

| Suite | Status | Exit Code | Duration | Notes |
|---|---|---:|---:|---|
| `tools/verify_pt13b4.gd -- --check` | **PASS** | `0` | `1.15s` | Non-writing verification of schema, `init_exits=0`, `BoardSkin` (`bad=0`, `fallback=0`), `PuzzleEngine` replay, and `132` stored hint entries |
| `test/test_rules.gd` | **PASS** | `0` | `0.56s` | Core rules & solver |
| `test/test_drag.gd` | **PASS** | `0` | `1.03s` | Drag & exit input rules |
| `test/test_services.gd` | **PASS** | `0` | `0.57s` | Service adapters |
| `test/test_alpha30_preview.gd` | **PASS** | `0` | `1.67s` | Alpha-30 preview route & witness replay |
| `test/test_pt06a_rv1_consistency.gd` | **PASS** | `0` | `1.28s` | Frozen solver-vs-PuzzleEngine equivalence fixture |
| `test/test_pt06b_progression_economy.gd` | **PASS** | `0` | `1.65s` | Campaign progression, stars, coins, save isolation |
| `test/test_pt07_levels.gd` | **PASS** | `0` | `1.29s` | PT-07 irregular geometry levels (`a31`–`a33`) |
| `test/test_pt08_campaign.gd` | **PASS** | `0` | `9.03s` | Full 60-level commercial catalog, sequential unlocks, saves |
| `test/test_pt12b1_campaign_map.gd` | **PASS** | `0` | `0.93s` | CampaignMap World return navigation & pill layout |
| `test/test_pt05db_responsive.gd` | **PASS** | `0` | `3.81s` | Responsive layout across 4 mobile viewports |
| `test/validate_all.gd` | **PASS** | `0` | `38.41s` | 100-level Classic compatibility & solvability |
| `test/test_classic_equivalence.gd` | **NOT RUN / INCOMPLETE** | — | — | Previous PT-13B1 full 100-level dual-solver run timed out `>190s`; Classic compatibility verified via `validate_all.gd` |
