# PT-15D-R2 — Regression & Verification Report

**Branch:** `feat/pt-15d-r2-hidden-color-experiment`  
**Base Commit (PT-15D-R1):** `f7ac8c6454a2273dceae958de01e0779132cb168`  
**Logs:** `docs/pt15d_r2/PT15D_R2_TEST_RESULTS.log`, `docs/pt15d_r2/test_r2_hidden_color.log`, `docs/pt15d_r2/capture_r2.log`  

---

## 1. PT-15D-R2 Hidden-Color & Campaign Verification

| Check | Scope / Bound | Outcome |
|---|---|---|
| `verify_pt15d.gd -- --check` | `a71–a75`: `LevelValidator`, `BoardSkin`, `PuzzleEngine` witness replay, `HintService` | **PASS (`EXIT 0`)** |
| `test_pt15d_r2_hidden_color.gd` | Hidden start, `MOVE` vs rejected `EXIT`, `BoardSkin`, `GateLook.notes`, partial vs full reveal, undo restore, `HintService`, 400-state bounded solver (`UNKNOWN_CAP_REACHED`) | **PASS (`32s` standalone, `90s` bounded re-run)** *(note: timed out under 45s in the chained loop before the 90s re-run)* |
| `validate_all.gd` | All 100 campaign levels (`LevelValidator`) | **PASS (`0 failure(s)` in 90s bounded re-run)** *(timed out at 25s in the chained loop)* |
| `test_pt15d_campaign.gd` | World 9 sequential unlocks, production defaults (`pt15d_review_enabled=false`), partial/full gate unlocks, undo, hints | **PASS (`0 failure(s)`)** |
| `test_pt15c_campaign.gd` | World 8 sequential-gate campaign (`a66–a70`) | **PASS (`0 failure(s)`)** |
| `test_pt15b_sequential_gates.gd` | Sequential gate rules | **PASS (`0 failure(s)`)** |
| `test_pt15a_pilot.gd` | World 7 (`a61–a65`) | **PASS (`0 failure(s)`)** |
| `test_pt14a_r1_review_build.gd` | Review build routing | **PASS (`0 failure(s)`)** |
| `test_rules.gd` | Core rules | **PASS (`0 failure(s)`)** |
| `test_drag.gd` | Drag input | **PASS (`0 failure(s)`)** |
| `test_services.gd` | Save/economy/service adapters | **PASS (`0 failure(s)`)** |
| `test_pt06b_progression_economy.gd` | Progression & economy | **PASS (`0 failure(s)`)** |
| `test_pt08_campaign.gd` | Campaign `a34–a60` | **PASS (`0 failure(s)`)** |
| `test_pt12b1_campaign_map.gd` | Campaign map | **PASS (`0 failure(s)`)** |
| `test_pt05db_responsive.gd` | Responsive layout | **PASS (`0 failure(s)`)** |
| `test_classic_equivalence.gd` | Classic equivalence (`25s` timeout) | **INCOMPLETE (`INCOMPLETE_TIMEOUT_25S`)** |

---

## 2. Protected-File Integrity

- Checked all `54` protected files in `docs/pt15d_r2/PROTECTED_BASE_HASHES.txt` (`a01–a70`, `project.godot`, `campaign_catalog.gd`, core/UI/economy/saves).
- **Result:** `54/54` exact SHA-256 matches (`0` mismatches). Production defaults, sequential campaign unlocks, saves, and economy are unchanged.
