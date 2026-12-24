# PT-13B3 Regression & Compatibility Report

**Command Pattern:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path D:\Block_Puzzle_Game_PT13B3 --script res://<suite>`  
**Isolated Environment:** `$env:APPDATA = $env:TEMP\pt13b3_appdata` (on Windows `OS.get_user_data_dir()` resolves via Shell API unless isolated inside test scripts such as `test_pt08_campaign.gd`'s `user://pt08_prog_test/` and `test_pt05db_responsive.gd`'s `GameLaunch.campaign_store_dir`)  
**Full Log:** `docs/pt13b3/PT13B3_TEST_RESULTS.log`  
**Log Diagnostic Qualification:** All 12 executed Godot scripts exited `0`. Godot headless CLI prints benign shutdown `WARNING: ... ObjectDB instances were leaked at exit` / `ERROR: ... resources still in use at exit` lines on exit, and negative-path assertions in `test_alpha30_preview.gd` / `test_pt06b_progression_economy.gd` emit expected `ERROR: GameLaunch: ...` lines while passing all assertions (`0 failure(s)`). At `320x690` (`cell=41.41 px`), `test_pt05db_responsive.gd` also logs the pre-existing `BoardSkin` fallback warning for `a27` piece `b2` (`drawn cell by cell`; `test_pt05db_responsive.gd` ran `--headless` in this pass, so windowed-only viewport rendering checks are covered by M31 screenshots rather than a windowed desktop run). In `m31_logcat.txt`, the single `VK_ERROR_SURFACE_LOST_KHR` line (`PID 26238`) preceded the `PT-13B3` launch (`0` errors after launch). Note also that `verify_pt13b3.gd` writes/updates `hints_alpha30.json` entries for `a11`–`a15`, and independent Codex replay separately verified all `126` stored hint entries, digests, and `0` initial exits.  
**Protected Files:** `60/60` verified unchanged (`0` SHA-256 mismatches against `PROTECTED_BASE_HASHES.txt`)

---

## 1. Test Execution Summary

| Suite | Status | Exit Code | Duration | Notes |
|---|---|---:|---:|---|
| `tools/verify_pt13b3.gd` | **PASS** | `0` | `1.11s` | Schema, `BoardSkin` (`bad=0`, `fallback=0`), `PuzzleEngine` replay, `hints_alpha30.json` (`126` states across `a11`–`a15`) |
| `test/test_rules.gd` | **PASS** | `0` | `0.54s` | Core rules & solver |
| `test/test_drag.gd` | **PASS** | `0` | `1.04s` | Drag & exit input rules |
| `test/test_services.gd` | **PASS** | `0` | `0.53s` | Service adapters |
| `test/test_alpha30_preview.gd` | **PASS** | `0` | `1.75s` | Alpha-30 preview route & witness replay (`a03`, `a14`, `a22`, `a30`) |
| `test/test_pt06a_rv1_consistency.gd` | **PASS** | `0` | `1.17s` | Frozen solver-vs-PuzzleEngine equivalence fixture |
| `test/test_pt06b_progression_economy.gd` | **PASS** | `0` | `1.36s` | Campaign progression, stars, coins, save isolation |
| `test/test_pt07_levels.gd` | **PASS** | `0` | `1.39s` | PT-07 irregular geometry levels (`a31`–`a33`) |
| `test/test_pt08_campaign.gd` | **PASS** | `0` | `9.07s` | Full 60-level commercial catalog, sequential unlocks, saves |
| `test/test_pt12b1_campaign_map.gd` | **PASS** | `0` | `0.98s` | CampaignMap World return navigation & pill layout |
| `test/test_pt05db_responsive.gd` | **PASS** | `0` | `3.85s` | Responsive layout across 4 mobile viewports (including `a11` locked-gate card and `a27`) |
| `test/validate_all.gd` | **PASS** | `0` | `41.72s` | 100-level Classic compatibility & solvability |
| `test/test_classic_equivalence.gd` | **NOT RUN / INCOMPLETE** | — | — | Previous PT-13B1 full 100-level dual-solver run timed out `>190s`; Classic compatibility verified via `validate_all.gd` |
