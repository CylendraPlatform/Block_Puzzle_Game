# PT-15A Regression Report

**Full log:** `docs/pt15a/PT15A_TEST_RESULTS.log`  
**Total Failures (16 executed suites):** `0`

| Check / Suite | Exit Code | Notes |
|---|---:|---|
| Exact Uniqueness (`a31`–`a65`) | `0` | 35 distinct `(cols, rows, voids, walls, gates)` signatures. |
| Protected File Hashes | `0` | `70/70` protected files unchanged (`mismatch=0`). |
| `verify_pt15a_check` | `0` | Schema, `BoardSkin` (`bad=0, fallback=0`), `PuzzleEngine`, `HintService` (`a61`–`a65`). |
| `test_pt15a_pilot` | `0` | World 7 (`a61`–`a65`) catalog, unlock after `a60`, `CampaignMap -> GameScreen`, `a65` `move_budget=76`. |
| `test_pt14a_r1_review_build` | `0` | 60-level review build & default preservation. |
| `verify_pt14b_check` | `0` | PT-14B levels preserved intact. |
| `verify_pt14a_check` | `0` | PT-14A levels preserved intact. |
| `test_rules` | `0` | PASS |
| `test_drag` | `0` | PASS |
| `test_services` | `0` | PASS |
| `test_alpha30_preview` | `0` | PASS |
| `test_pt06a_rv1_consistency` | `0` | PASS |
| `test_pt06b_progression_economy` | `0` | PASS |
| `test_pt07_levels` | `0` | PASS |
| `test_pt08_campaign` | `0` | PASS |
| `test_pt12b1_campaign_map` | `0` | PASS |
| `test_pt05db_responsive` | `0` | PASS |
| `validate_all` | `0` | PASS (emits pre-existing non-pilot diagnostics). |
| `test_classic_equivalence` | `TIMEOUT_120S` | Timed out at 120s; reported honestly as **INCOMPLETE**. |
