# PT-13B1 Regression & Compatibility Report

**Command Pattern:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path D:\Block_Puzzle_Game_PT13B1 --script res://<suite>`  
**Isolated Environment:** `$env:APPDATA = $env:TEMP\pt13b1_appdata` (note: on Windows Godot `OS.get_user_data_dir()` resolves via Shell API unless explicitly overridden in test scripts such as `test_pt08_campaign.gd`'s isolated `user://pt08_prog_test/`).  
**Full Log:** `docs/pt13b1/PT13B1_TEST_RESULTS.log` (including `verify_pt13b1.gd`)  
**Log Diagnostic Qualification:** All 12 executed Godot scripts exited `0`. Godot headless CLI prints benign shutdown `WARNING: ... ObjectDB instances were leaked at exit` / `ERROR: ... resources still in use at exit` lines on exit, and negative-path assertions in `test_alpha30_preview.gd` / `test_pt06b_progression_economy.gd` emit expected `ERROR: GameLaunch: ...` messages while passing assertions (`0 failure(s)`).  
**Protected Files:** `60/60` verified unchanged (`0` SHA-256 mismatches against `PROTECTED_BASE_HASHES.txt`)

---

## 1. Test Suite Execution Results

| Suite | Status | Exit Code | Duration | Notes |
|---|---|---:|---:|---|
| `tools/verify_pt13b1.gd` | **PASS** | `0` | — | Schema, `BoardSkin`, `PuzzleEngine` replay, `hints_alpha30.json` for `a21`–`a25` |
| `test/test_rules.gd` | **PASS** | `0` | `0.53s` | Core rules & solver |
| `test/test_drag.gd` | **PASS** | `0` | `1.01s` | Drag & exit input rules |
| `test/test_services.gd` | **PASS** | `0` | `0.55s` | Service adapters |
| `test/test_alpha30_preview.gd` | **PASS** | `0` | `1.93s` | Alpha-30 preview route & witness replay (including `a22`) |
| `test/test_pt06a_rv1_consistency.gd` | **PASS** | `0` | `1.05s` | Frozen solver-vs-PuzzleEngine equivalence fixture (`a25`, `a28`, `rv1_cyc3`) |
| `test/test_pt06b_progression_economy.gd` | **PASS** | `0` | `1.96s` | Campaign progression, stars, coins, save isolation |
| `test/test_pt07_levels.gd` | **PASS** | `0` | `1.26s` | PT-07 irregular geometry levels (`a31`–`a33`) |
| `test/test_pt08_campaign.gd` | **PASS** | `0` | `9.49s` | Full 60-level commercial catalog, sequential unlocks, saves |
| `test/test_pt12b1_campaign_map.gd` | **PASS** | `0` | `1.01s` | CampaignMap World return navigation & pill layout |
| `test/test_pt05db_responsive.gd` | **PASS** | `0` | `3.79s` | Responsive layout across 4 mobile viewports |
| `test/validate_all.gd` | **PASS** | `0` | `40.57s` | 100-level Classic compatibility & solvability |
| `test/test_classic_equivalence.gd` | **INCOMPLETE** | — | `>190s` | Timed out during full 100-level V1-vs-V2 dual-solver run; terminated cleanly and reported accurately |
