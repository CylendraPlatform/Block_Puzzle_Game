# PT-15B Regression Report

**Full log:** `docs/pt15b/PT15B_TEST_RESULTS.log`  
**Total Failures (12 executed suites):** `0`

| Check / Suite | Exit Code | Notes |
|---|---:|---|
| Protected File Hashes | `0` | `78/78` protected files (`a01`–`a65`, prior hints/witnesses, `project.godot`, `campaign_catalog.gd`) unchanged (`mismatch=0`). |
| `verify_pt15b_check` | `0` | Schema, `BoardSkin` (`bad=0, fallback=0`), `38`-step `PuzzleEngine` replay, `38` `HintService` states (`p15b_01`). |
| `test_pt15b_sequential_gates` | `0` | Verified 1-open-gate start, partial-exit lock retention, 1-gate-per-color unlock, `Undo`, `Restart`, and `HintService` staged-gate validity. |
| `test_pt15a_pilot` | `0` | World 7 (`a61`–`a65`) preserved intact. |
| `test_pt14a_r1_review_build` | `0` | 60-level review build & default preservation. |
| `test_rules` | `0` | PASS |
| `test_drag` | `0` | PASS |
| `test_services` | `0` | PASS |
| `test_pt06b_progression_economy` | `0` | PASS |
| `test_pt08_campaign` | `0` | PASS |
| `test_pt12b1_campaign_map` | `0` | PASS |
| `test_pt05db_responsive` | `0` | PASS |
| `validate_all` | `0` | PASS |
| `test_classic_equivalence` | `TIMEOUT_120S` | Timed out at 120s; reported honestly as **INCOMPLETE**. |
