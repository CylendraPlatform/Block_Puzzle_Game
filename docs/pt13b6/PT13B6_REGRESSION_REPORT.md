# PT-13B6 Regression Report

**Full log:** `docs/pt13b6/PT13B6_TEST_RESULTS.log`  
**Total Failures (12 executed suites):** `0`

## 1. Executed Suites (`D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script ...`)

| Suite | Result | Exit Code | Notes |
|---|---|---|---|
| `verify_pt13b6_check` (`res://tools/verify_pt13b6.gd -- --check`) | PASS | `0` | Schema, `BoardSkin` (`bad=0, fallback=0`), `PuzzleEngine`, `HintService` (`rules_version` + states) for `a06`–`a10`. |
| `test_rules` | PASS | `0` | Core `PuzzleEngine` rules. |
| `test_drag` | PASS | `0` | Drag/input rules. |
| `test_services` | PASS | `0` | Service/store isolation tests. |
| `test_alpha30_preview` | PASS | `0` | Alpha-30 preview checks. |
| `test_pt06a_rv1_consistency` | PASS | `0` | PT-06A consistency checks. |
| `test_pt06b_progression_economy` | PASS | `0` | Progression & economy checks. |
| `test_pt07_levels` | PASS | `0` | PT-07 level checks. |
| `test_pt08_campaign` | PASS | `0` | PT-08 campaign checks. |
| `test_pt12b1_campaign_map` | PASS | `0` | Campaign map navigation checks. |
| `test_pt05db_responsive` | PASS | `0` | Responsive layout checks. |
| `validate_all` | PASS | `0` | 100-level/campaign validator (emits pre-existing `BoardSkin` fallback/leak diagnostics outside `a06`–`a10`). |
| `test_classic_equivalence` | INCOMPLETE | `TIMEOUT_120S` | Bounded 120s run timed out; not substituted by `validate_all.gd`. |

## 2. Diagnostics & Limitations
- **BoardSkin warning in `validate_all` (`PT13B6_TEST_RESULTS.log:1424`):** Pre-existing warning outside `a06`–`a10`; `verify_pt13b6_check` confirms `bad_polygons=0, fallback_shapes=0` on all five PT-13B6 levels (`a06`–`a10`).
- **ObjectDB/resource leak warnings at exit:** Pre-existing Godot headless exit diagnostics in test scripts; all assertions exited `0`.
- **Execution metadata:** `PT13B6_TEST_RESULTS.log` records suite outputs and exit codes sequentially; individual per-suite wall-clock durations were not logged.

## 3. Protected-File Integrity
- `PROTECTED_BASE_HASHES.txt`: `60/60` hashed protected level/data files (`a01`–`a05`, `a11`–`a60`, `hints_pt07/pt08`, `witnesses_pt07/pt08`) matched their baseline SHA-256 hashes (`mismatch=0`).
- `project.godot`, `export_presets.cfg`, and `scripts/core/campaign_catalog.gd` are verified unchanged against `b2fc2a566778aa78a3d3d42f992dffadf402937c` via `git diff`.
