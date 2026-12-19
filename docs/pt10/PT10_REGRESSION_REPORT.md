# PT-10 Regression Report

**Godot Binary:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe`  
**Logs:** `build/logs/pt10_regression.log`, `build/logs/pt10_responsive_test.log`, `build/logs/pt10_layout_windowed.log`

## 1. Test Execution Summary
| Suite | Mode | Status | Notes |
|---|---|---|---|
| `test/test_rules.gd` | `--headless` | PASS (0) | Core puzzle rules |
| `test/test_services.gd` | `--headless` | PASS (0) | Services & stores |
| `test/test_drag.gd` | `--headless` | PASS (0) | Drag & input |
| `test/test_v2_session.gd` | `--headless` | PASS (0) | V2 session lifecycle |
| `test/test_pt06a_alpha30_quality_gate.gd` | `--headless` | PASS (0) | Alpha-30 30-level default preserved |
| `test/test_pt06a_rv1_consistency.gd` | `--headless` | PASS (0) | Solver/engine consistency |
| `test/test_pt06b_progression_economy.gd` | `--headless` | PASS (0) | Alpha-30 progression/economy |
| `test/test_pt07_levels.gd` | `--headless` | PASS (0) | PT-07 `a31`–`a33` |
| `test/test_pt08_campaign.gd` | `--headless` | PASS (0) | PT-08 `a34`–`a60` |
| `test/test_pt09_lab.gd` | `--headless` | PASS (0) | PT-09 `p09_01`–`p09_06` & `PT09Lab` preserved |
| `test/test_pt10_lab.gd` | `--headless` | PASS (0) | PT-10 `p10_a`–`p10_d`, themes, hints, `PT10Lab`, 30-level default |
| `test/test_gp1_geometry.gd` | `--headless` | PASS (0) | 2,138 geometry checks |
| `test/validate_all.gd` | `--headless` | PASS (0) | 100 Classic levels |
| `test/test_pt05db_responsive.gd` | Windowed | PASS (0) | `0 failure(s)` across 320x690, 360x800, 393x873, 412x915 (including `360x800 MainMenu matches viewport`) |
| `test/test_layout.gd` | Windowed | PASS (0) | `85` screenshots, `0` failures |
| `test/test_classic_equivalence.gd` | N/A | NOT RUN | ~25 min suite; `validate_all.gd` ran instead |
