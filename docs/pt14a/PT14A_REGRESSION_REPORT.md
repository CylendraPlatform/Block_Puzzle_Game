# PT-14A Regression & APK Report

**Full log:** `docs/pt14a/PT14A_TEST_RESULTS.log`  
**Total Failures (12 executed suites):** `0`

## 1. Automated Verification Summary

| Check / Suite | Command | Exit Code | Notes |
|---|---|---:|---|
| Layout Uniqueness (`a31`–`a60`) | `py -3` signature check | `0` | All 6 pilot levels (`a37, a39, a40, a45, a48, a50`) unique in `a31`–`a60`. |
| Protected File Hashes | SHA-256 check (`PROTECTED_BASE_HASHES.txt`) | `0` | `64/64` protected files unchanged (`mismatch=0`). |
| `verify_pt14a_check` | `godot --headless --path . --script res://tools/verify_pt14a.gd -- --check` | `0` | Schema, `BoardSkin` (`bad=0, fallback=0`), `PuzzleEngine` replay, `HintService` (`rules_version` + states). |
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
| `validate_all` | `godot --headless --path . --script res://test/validate_all.gd` | `0` | PASS (emits pre-existing non-pilot diagnostics). |
| `test_classic_equivalence` | `godot --headless --path . --script res://test/test_classic_equivalence.gd` | `TIMEOUT_120S` | Timed out at 120s; reported honestly as **INCOMPLETE**. |

## 2. Diagnostic APK (Exported Only — Not Installed on Shared Device)
- **Path:** `build/android/Blockscapes-PT14A.apk`
- **Package ID:** `com.blockpuzzle.game.pt14a.diag` (`Blockscapes PT14A`)
- **Size:** `72,677,630` bytes
- **SHA-256:** `6844B22050EBA172110589967EB37B63BE6ED10261B881C8C2D8CBAA75580E1F`
- **Device Status:** Not installed on physical device per PT-14A instruction ("do not install it on the shared physical device without explicit session authorization").
