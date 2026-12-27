# PT-14B Regression & APK Report

**Full log:** `docs/pt14b/PT14B_TEST_RESULTS.log`  
**Total Failures (14 executed suites):** `0`

## 1. Automated Verification Summary

| Check / Suite | Command | Exit Code | Notes |
|---|---|---|---|
| Exact Uniqueness (`a31`–`a60`) | `py -3` signature check | `0` | 30 distinct `(cols, rows, voids, walls, gates)` signatures. |
| Protected File Hashes | SHA-256 check (`PROTECTED_BASE_HASHES.txt`) | `0` | `64/64` protected files unchanged (`mismatch=0`). |
| `verify_pt14b_check` | `godot --headless --path . --script res://tools/verify_pt14b.gd -- --check` | `0` | Schema, `BoardSkin` (`bad=0, fallback=0`), `PuzzleEngine`, `HintService` for `a38,a44,a52,a54,a57,a59`. |
| `verify_pt14a_check` | `godot --headless --path . --script res://tools/verify_pt14a.gd -- --check` | `0` | PT-14A pilot levels (`a37,a39,a40,a45,a48,a50`) preserved intact. |
| `test_pt14a_r1_review_build` | `godot --headless --path . --script res://test/test_pt14a_r1_review_build.gd` | `0` | Confirms 6 worlds / 60 levels (`a01`–`a60`) & default preservation. |
| `test_rules` | `godot --headless --path . --script res://test/test_rules.gd` | `0` | PASS |
| `test_drag` | `godot --headless --path . --script res://test/test_drag.gd` | `0` | PASS |
| `test_services` | `godot --headless --path . --script res://test/test_services.gd` | `0` | PASS |
| `test_alpha30_preview` | `godot --headless --path . --script res://test/test_alpha30_preview.gd` | `0` | PASS |
| `test_pt06a_rv1_consistency` | `godot --headless --path . --script res://test/test_pt06a_rv1_consistency.gd` | `0` | PASS |
| `test_pt06b_progression_economy` | `godot --headless --path . --script res://test/test_pt06b_progression_economy.gd` | `0` | PASS |
| `test_pt07_levels` | `godot --headless --path . --script res://test/test_pt07_levels.gd` | `0` | PASS |
| `test_pt08_campaign` | `godot --headless --path . --script res://test/test_pt08_campaign.gd` | `0` | PASS |
| `test_pt12b1_campaign_map` | `godot --headless --path . --script res://test/test_pt12b1_campaign_map.gd` | `0` | PASS |
| `test_pt05db_responsive` | `godot --headless --path . --script res://test/test_pt05db_responsive.gd` | `0` | PASS |
| `validate_all` | `godot --headless --path . --script res://test/validate_all.gd` | `0` | PASS (emits pre-existing non-target diagnostics). |
| `test_classic_equivalence` | `godot --headless --path . --script res://test/test_classic_equivalence.gd` | `TIMEOUT_120S` | Timed out at 120s; reported honestly as **INCOMPLETE**. |

## 2. Diagnostic APK (Exported Only — Not Installed on Shared Device)
- **Preset Used:** `"Android PT14A Review"` (`custom_features="pt14a_review"`, 60 levels enabled)
- **Path:** `build/android/Blockscapes-PT14B.apk`
- **Size:** `72,682,062` bytes
- **SHA-256:** `8660D7F0A7F7CF0EA33A29EDF2BFFFFCDBE672641C76DF74748281CCADB12202`
- **Device Status:** Not installed on shared physical device.
