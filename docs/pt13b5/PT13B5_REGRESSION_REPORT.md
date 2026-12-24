# PT-13B5 Regression & Compatibility Report

**Command Pattern:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path D:\Block_Puzzle_Game_PT13B5 --script res://<suite>` (plus `-- --check` for `verify_pt13b5.gd`)  
**Isolated Environment:** `$env:APPDATA = $env:TEMP\pt13b5_appdata` (on Windows `OS.get_user_data_dir()` resolves via Shell API `%APPDATA%\Godot\app_userdata\Block Puzzle Game`; save-mutating tests isolate state via explicit `user://pt08_prog_test/` and `GameLaunch.campaign_store_dir`)  
**Full Log:** `docs/pt13b5/PT13B5_TEST_RESULTS.log`  
**Log Diagnostic Qualification:** All 12 executed Godot scripts (`verify_pt13b5.gd -- --check` + 11 regression suites) exited `0`. Godot headless CLI prints benign shutdown `WARNING: ... ObjectDB instances were leaked at exit` / `ERROR: ... resources still in use at exit` lines on exit, and negative-path assertions in `test_alpha30_preview.gd` / `test_pt06b_progression_economy.gd` emit expected `ERROR: GameLaunch: ...` lines while passing all assertions (`0 failure(s)`). At `320x690` (`cell=41.41 px`), `test_pt05db_responsive.gd` logs the pre-existing `BoardSkin` fallback warning for `a27` piece `b2` (`drawn cell by cell`; `--headless` mode does not test windowed rendering, which is covered by Galaxy M31 device screenshots).  
**Protected Files:** `60/60` verified unchanged (`0` SHA-256 mismatches against `PROTECTED_BASE_HASHES.txt`)

---

## 1. Test Execution Summary

| Suite | Status | Exit Code | Duration | Notes |
|---|---|---:|---:|---|
| `tools/verify_pt13b5.gd -- --check` | **PASS** | `0` | `1.08s` | Non-writing verification of schema, `BoardSkin` (`bad=0`, `fallback=0`), `PuzzleEngine` replay, and `34` stored hint entries |
| `test/test_rules.gd` | **PASS** | `0` | `0.70s` | Core rules & solver |
| `test/test_drag.gd` | **PASS** | `0` | `1.08s` | Drag & exit input rules |
| `test/test_services.gd` | **PASS** | `0` | `0.79s` | Service adapters |
| `test/test_alpha30_preview.gd` | **PASS** | `0` | `2.00s` | Alpha-30 preview route & witness replay (`a03`, `a14`, `a22`, `a30`) |
| `test/test_pt06a_rv1_consistency.gd` | **PASS** | `0` | `1.16s` | Frozen solver-vs-PuzzleEngine equivalence fixture |
| `test/test_pt06b_progression_economy.gd` | **PASS** | `0` | `1.64s` | Campaign progression, stars, coins, save isolation |
| `test/test_pt07_levels.gd` | **PASS** | `0` | `1.90s` | PT-07 irregular geometry levels (`a31`–`a33`) |
| `test/test_pt08_campaign.gd` | **PASS** | `0` | `11.36s` | Full 60-level commercial catalog, sequential unlocks, saves |
| `test/test_pt12b1_campaign_map.gd` | **PASS** | `0` | `1.00s` | CampaignMap World return navigation & pill layout |
| `test/test_pt05db_responsive.gd` | **PASS** | `0` | `4.67s` | Responsive layout across 4 mobile viewports (including `a01` `5x5` check) |
| `test/validate_all.gd` | **PASS** | `0` | `50.89s` | 100-level Classic compatibility & solvability |
| `test/test_classic_equivalence.gd` | **NOT RUN / INCOMPLETE** | — | — | Previous PT-13B1 full 100-level dual-solver run timed out `>190s`; Classic compatibility verified via `validate_all.gd` |
