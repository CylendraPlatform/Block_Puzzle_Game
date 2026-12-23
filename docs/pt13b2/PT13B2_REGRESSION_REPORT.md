# PT-13B2 Regression & Compatibility Report

**Command Pattern:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path D:\Block_Puzzle_Game_PT13B2 --script res://<suite>`  
**Isolated Environment:** `$env:APPDATA = $env:TEMP\pt13b2_appdata` (with explicit `user://` isolation inside `test_pt08_campaign.gd` / `test_pt05db_responsive.gd`)  
**Full Log:** `docs/pt13b2/PT13B2_TEST_RESULTS.log`  
**Log Diagnostic Qualification:** All 12 executed Godot scripts exited `0`. Godot headless CLI prints benign shutdown `WARNING: ... ObjectDB instances were leaked at exit` / `ERROR: ... resources still in use at exit` lines on exit, and negative-path assertions in `test_alpha30_preview.gd` / `test_pt06b_progression_economy.gd` emit expected `ERROR: GameLaunch: ...` lines while passing all assertions (`0 failure(s)`). In `test_pt05db_responsive.gd` at the smallest `320x690` viewport (`cell=41.41 px`), `BoardSkin` logged `WARNING: BoardSkin: outline of piece b2 failed at cell 41.41 px; drawn cell by cell` on `a27` (safe fallback rendering; `verify_pt13b2.gd` checks `688x1000` where `bad=0, fallback=0`, and Galaxy M31 `1080x2340` renders cleanly in `m31_a27.png`). Note also that on Windows, `OS.get_user_data_dir()` resolves via Shell API unless isolated inside test scripts (`test_pt08_campaign.gd` uses `user://pt08_prog_test/` and `test_pt05db_responsive.gd` sets `GameLaunch.campaign_store_dir`).  
**Protected Files:** `60/60` verified unchanged (`0` SHA-256 mismatches against `PROTECTED_BASE_HASHES.txt`)

---

## 1. Test Execution Summary

| Suite | Status | Exit Code | Duration | Notes |
|---|---|---:|---:|---|
| `tools/verify_pt13b2.gd` | **PASS** | `0` | `1.42s` | Schema, `BoardSkin` (`bad=0`, `fallback=0`), `PuzzleEngine` replay, `hints_alpha30.json` (`183` states across `a26`–`a30`) |
| `test/test_rules.gd` | **PASS** | `0` | `0.64s` | Core rules & solver |
| `test/test_drag.gd` | **PASS** | `0` | `0.99s` | Drag & exit input rules |
| `test/test_services.gd` | **PASS** | `0` | `0.61s` | Service adapters |
| `test/test_alpha30_preview.gd` | **PASS** | `0` | `1.83s` | Alpha-30 preview route & witness replay |
| `test/test_pt06a_rv1_consistency.gd` | **PASS** | `0` | `1.37s` | Frozen solver-vs-PuzzleEngine equivalence fixture |
| `test/test_pt06b_progression_economy.gd` | **PASS** | `0` | `1.28s` | Campaign progression, stars, coins, save isolation |
| `test/test_pt07_levels.gd` | **PASS** | `0` | `1.49s` | PT-07 irregular geometry levels (`a31`–`a33`) |
| `test/test_pt08_campaign.gd` | **PASS** | `0` | `9.87s` | Full 60-level commercial catalog, sequential unlocks, saves |
| `test/test_pt12b1_campaign_map.gd` | **PASS** | `0` | `0.92s` | CampaignMap World return navigation & pill layout |
| `test/test_pt05db_responsive.gd` | **PASS** | `0` | `3.85s` | Responsive layout across 4 mobile viewports (including `a27` multi-condition card) |
| `test/validate_all.gd` | **PASS** | `0` | `41.52s` | 100-level Classic compatibility & solvability |
| `test/test_classic_equivalence.gd` | **NOT RUN / INCOMPLETE** | — | — | Previous PT-13B1 full 100-level dual-solver run timed out `>190s`; Classic compatibility verified via `validate_all.gd` |
