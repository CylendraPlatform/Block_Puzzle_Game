# PT-15E — Regression & Integrity Report

**Branch:** `feat/pt-15e-spawners-axis-lock-76-80`  
**Base Commit (PT-15D-R2):** `a736807b4ef0cf49965aae5b58765f8cbaff3316`  
**Logs:** `docs/pt15e/PT15E_TEST_RESULTS.log`, `docs/pt15e/verify_pt15e.log`, `docs/pt15e/test_pt15e.log`, `docs/pt15e/capture_pt15e.log`  

---

## 1. Bounded Test Outcomes

| Suite | Scope / Bound | Outcome |
|---|---|---|
| `verify_pt15e.gd` + `--check` | `a76–a80`: `LevelValidator`, `BoardSkin` (`bad=0, fallback=0`), `PuzzleEngine` replay, `HintService` | **PASS (`EXIT 0`)** |
| `test_pt15e_campaign.gd` | Production defaults (`pt15e_review_enabled=false`), World 10 catalog, blocked-spawn waiting, undo queue restore, axis-lock enforcement, full witness replay, `400`-state solver (`UNKNOWN_CAP_REACHED`) | **PASS (`0` failures)** |
| `test_pt15d_campaign.gd` | World 9 (`a71–a75`) | **PASS (`failures=0`)** |
| `test_pt15d_r2_hidden_color.gd` | Hidden-color mechanic (`a71–a75`, `90s` bound) | **PASS (`0` failures)** |
| `test_pt15c_campaign.gd` | World 8 (`a66–a70`) | **PASS (`failures=0`)** |
| `test_pt15b_sequential_gates.gd` | Sequential gates | **PASS (`failures=0`)** |
| `test_pt15a_pilot.gd` | World 7 (`a61–a65`) | **PASS (`failures=0`)** |
| `test_pt14a_r1_review_build.gd` | Review routing | **PASS (`failures=0`)** |
| `test_rules.gd` | Core rules | **PASS (`failures=0`)** |
| `test_drag.gd` | Drag input | **PASS (`failures=0`)** |
| `test_services.gd` | Save/economy services | **PASS (`failures=0`)** |
| `test_pt06b_progression_economy.gd` | Progression & economy | **PASS (`failures=0`)** |
| `test_pt08_campaign.gd` | Campaign `a34–a60` | **PASS (`failures=0`)** |
| `test_pt12b1_campaign_map.gd` | Campaign map | **PASS (`failures=0`)** |
| `test_pt05db_responsive.gd` | Responsive layout | **PASS (`failures=0`)** |
| `validate_all.gd` | 100 campaign levels (`90s` bound) | **PASS (`0 failure(s)`)** |
| `test_classic_equivalence.gd` | Classic equivalence (`25s` bound) | **INCOMPLETE (`INCOMPLETE_TIMEOUT_25S`)** |

---

## 2. Protected-File Integrity

Checked `61` entries in `docs/pt15e/PROTECTED_BASE_HASHES.txt`:
- `57/61` exact SHA-256 matches (`a01–a75`, `project.godot`, economy, saves, core rules).
- `4` intentional review-routing edits (`scripts/core/campaign_catalog.gd`, `scripts/game/game_route.gd`, `scripts/game/game_screen.gd`, `scripts/ui/campaign_map.gd`) to add `pt15e_review` / World 10 behind the review flag (`pt15e_review_enabled` defaults to `false`).
