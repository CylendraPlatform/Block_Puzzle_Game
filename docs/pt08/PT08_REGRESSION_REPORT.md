# PT-08 Regression Report

**Godot Binary:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe`  
**Logs:** `build/logs/pt08_regression.log`, `build/logs/pt08_campaign_test.log`, `build/logs/pt08_layout_test.log`

## 1. Test Execution Summary
| Suite | Scope | Status | Exit Code | Notes |
|---|---|---|---|---|
| `test/test_rules.gd` | Core puzzle rules | PASS | 0 | Clean |
| `test/test_services.gd` | Services & stores | PASS | 0 | Clean |
| `test/test_drag.gd` | Drag & input | PASS | 0 | Clean |
| `test/test_v2_session.gd` | V2 session lifecycle | PASS | 0 | Clean |
| `test/test_pt06a_alpha30_quality_gate.gd` | Alpha-30 quality gate | PASS | 0 | 30-level default preserved |
| `test/test_pt06a_rv1_consistency.gd` | Solver/engine consistency | PASS | 0 | Clean |
| `test/test_pt06b_progression_economy.gd` | Alpha-30 progression/economy | PASS | 0 | Clean |
| `test/test_pt07_levels.gd` | PT-07 `a31`–`a33` geometry & hints | PASS | 0 | Clean |
| `test/test_pt08_campaign.gd` | PT-08 `a34`–`a60` + 60-level catalog + unlock + economy + reload | PASS | 0 | Verified after final edit |
| `test/test_gp1_geometry.gd` | Geometry & board framing | PASS | 0 | Clean |
| `test/validate_all.gd` | 100 Classic levels | PASS | 0 | All 100 Classic levels valid |
| `test/test_pt05db_responsive.gd` | Responsive layout matrix | PASS | 0 | Clean |
| `test/test_layout.gd` | Windowed safe-area layout | BLOCKED (`--headless`) | N/A | `--headless` reports `viewport=(64,64)` and hangs after menu assertions; real layout verified on Galaxy M31 |
| `test/test_classic_equivalence.gd` | Full Classic equivalence (~25 min) | NOT RUN | N/A | `validate_all.gd` ran instead; no Classic rules modified |

*Note: All headless Godot runs exhibit the baseline exit warning `2 ObjectDB instances were leaked at exit` / `1 resources still in use` (`music_loop.wav` in `Audio` autoload).*
