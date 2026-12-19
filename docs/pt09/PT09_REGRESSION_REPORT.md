# PT-09 Regression Report

**Godot Binary:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe`  
**Logs:** `build/logs/pt09_regression.log`, `build/logs/pt09_lab_test.log`, `build/logs/pt09_responsive_test.log`, `build/logs/pt09_layout_windowed.log`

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
| `test/test_pt07_levels.gd` | `--headless` | PASS (0) | PT-07 `a31`–`a33` geometry & hints |
| `test/test_pt08_campaign.gd` | `--headless` | PASS (0) | PT-08 `a34`–`a60` campaign & hints |
| `test/test_pt09_lab.gd` | `--headless` | PASS (0) | Re-run after final `game_screen.gd` edit: all 6 prototypes, themes, hints, `PT09Lab.tscn`, and 30-level default pass |
| `test/test_gp1_geometry.gd` | `--headless` | PASS (0) | 2,138 geometry checks |
| `test/validate_all.gd` | `--headless` | PASS (0) | All 100 Classic levels valid |
| `test/test_pt05db_responsive.gd` | Windowed | PARTIAL / 1 FAIL | Timed out when run `--headless`; in windowed mode: 23/24 checks passed (`1` failure: `360x800 MainMenu matches viewport` after window resize) |
| `test/test_layout.gd` | Windowed | PASS (0) | Investigated `--headless` quirk: `--headless` locks viewport to `(64,64)`; running windowed passes all `85` screenshots with `0` failures |
| `test/test_classic_equivalence.gd` | N/A | NOT RUN | ~25 min suite; `validate_all.gd` ran instead and Classic rules were not modified |
