# PT-15E-R1 — Regression & Integrity Report

**Branch:** `feat/pt-15e-r1-density-revision`  
**Base Commit (PT-15E):** `45bef7c5e228bf89ae763cc5040b62747f4e197d`  
**Logs:** `docs/pt15e_r1/PT15E_R1_TEST_RESULTS.log`, `docs/pt15e_r1/verify_pt15e_r1.log`, `docs/pt15e_r1/capture_pt15e_r1.log`  

---

## 1. Bounded Test Outcomes

- `verify_pt15e.gd` + `--check`: **PASS (`EXIT 0`)** (`a76–a80`: `LevelValidator`, `BoardSkin` `bad=0, fallback=0`, `PuzzleEngine` `47/28/58/69/65`-step witness replay, `HintService`).
- `test_pt15e_campaign.gd`: **PASS (`0` failures)** (production defaults, World 10 catalog, blocked-spawn waiting + undo queue fixture, axis-lock enforcement, full witness replay, `400`-state solver `UNKNOWN_CAP_REACHED`).
- `14` additional bounded regression suites (`test_pt15d_campaign.gd`, `test_pt15d_r2_hidden_color.gd` `90s`, `test_pt15c_campaign.gd`, `test_pt15b_sequential_gates.gd`, `test_pt15a_pilot.gd`, `test_pt14a_r1_review_build.gd`, `test_rules.gd`, `test_drag.gd`, `test_services.gd`, `test_pt06b_progression_economy.gd`, `test_pt08_campaign.gd`, `test_pt12b1_campaign_map.gd`, `test_pt05db_responsive.gd`, `validate_all.gd` `100` levels `90s`): **PASS (`0` failures)**.
- `test_classic_equivalence.gd`: **INCOMPLETE (`INCOMPLETE_TIMEOUT_25S`)**.

## 2. Protected-File Integrity

Checked `61` entries in `docs/pt15e_r1/PROTECTED_BASE_HASHES.txt`: `57/61` exact SHA-256 matches (`a01–a75`, `project.godot`, saves, economy unchanged); `4` intentional `pt15e_review` routing files from PT-15E (`campaign_catalog.gd`, `game_route.gd`, `game_screen.gd`, `campaign_map.gd`).
