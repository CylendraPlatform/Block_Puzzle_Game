# PT-15D Regression & Verification Report

**Log:** [PT15D_TEST_RESULTS.log](PT15D_TEST_RESULTS.log)  
**Godot Binary:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe` (v4.7.2.stable)

## Verification Results

| Check | Command | Exit / Status | Notes |
|---|---|---|---|
| Hint Generation | `godot --headless --path . --script res://tools/verify_pt15d.gd` | `EXIT 0` | Rebuilt `data/hints_pt15d.json` (`a71–a75`) |
| PT-15D Validator | `godot --headless --path . --script res://tools/verify_pt15d.gd -- --check` | `EXIT 0` | `LevelValidator`, `BoardSkin` (`bad=0, fallback=0`), `PuzzleEngine` replay, `HintService` |
| PT-15D Campaign & Sequential Gates | `godot --headless --path . --script res://test/test_pt15d_campaign.gd` | `EXIT 0` | Production defaults (`3` worlds), World 9 lock/unlock after `a70`, `CampaignMap` routing, partial vs full exits, Undo, Restart, Hints (`failures=0`) |
| PT-15C Campaign | `godot --headless --path . --script res://test/test_pt15c_campaign.gd` | `EXIT 0` | Passed |
| PT-15B Sequential Gates | `godot --headless --path . --script res://test/test_pt15b_sequential_gates.gd` | `EXIT 0` | Passed |
| PT-15A Pilot | `godot --headless --path . --script res://test/test_pt15a_pilot.gd` | `EXIT 0` | Passed |
| PT-14A-R1 Review Build | `godot --headless --path . --script res://test/test_pt14a_r1_review_build.gd` | `EXIT 0` | Passed |
| Core Rules | `godot --headless --path . --script res://test/test_rules.gd` | `EXIT 0` | Passed |
| Drag Input | `godot --headless --path . --script res://test/test_drag.gd` | `EXIT 0` | Passed |
| Services | `godot --headless --path . --script res://test/test_services.gd` | `EXIT 0` | Passed |
| Progression & Economy | `godot --headless --path . --script res://test/test_pt06b_progression_economy.gd` | `EXIT 0` | Passed |
| Campaign (a01–a60) | `godot --headless --path . --script res://test/test_pt08_campaign.gd` | `EXIT 0` | Passed |
| Campaign Map | `godot --headless --path . --script res://test/test_pt12b1_campaign_map.gd` | `EXIT 0` | Passed |
| Responsive Layout | `godot --headless --path . --script res://test/test_pt05db_responsive.gd` | `EXIT 0` | Passed |
| Validate All | `godot --headless --path . --script res://test/validate_all.gd` | `EXIT 0` | Passed |
| Classic Equivalence | `godot --headless --path . --script res://test/test_classic_equivalence.gd` | `INCOMPLETE` | Timed out after 25s bound (not claimed passed) |
