# PT-15D-R1 — Regression & Integrity Report

**Branch:** `feat/pt-15d-r1-gate-variety-sustained`  
**Base Commit (PT-15D):** `81d3f3583e7d33c4373a4f6e08bf07dc25622da2`  
**Full Log:** `docs/pt15d_r1/PT15D_R1_TEST_RESULTS.log`  

---

## 1. PT-15D-R1 Level & Hint Verification

- `godot --headless --import --path .` — **EXIT 0**
- `godot --headless --path . --script res://tools/verify_pt15d.gd` (rebuilt `data/hints_pt15d.json`) — **EXIT 0**
- `godot --headless --path . --script res://tools/verify_pt15d.gd -- --check` — **EXIT 0**
  - Verified `LevelValidator`, `BoardSkin` (`bad=0, fallback=0`), `PuzzleEngine` full witness replay, and `HintService` across `a71–a75`.

---

## 2. Regression Test Suites (Sequential Run)

| Suite | Command (`godot --headless --path . --script ...`) | Result |
|---|---|---|
| PT-15D Campaign | `res://test/test_pt15d_campaign.gd` | **PASS (EXIT 0)** |
| PT-15C Campaign | `res://test/test_pt15c_campaign.gd` | **PASS (EXIT 0)** |
| PT-15B Sequential Gates | `res://test/test_pt15b_sequential_gates.gd` | **PASS (EXIT 0)** |
| PT-15A Pilot | `res://test/test_pt15a_pilot.gd` | **PASS (EXIT 0)** |
| PT-14A-R1 Review Build | `res://test/test_pt14a_r1_review_build.gd` | **PASS (EXIT 0)** |
| Core Rules | `res://test/test_rules.gd` | **PASS (EXIT 0)** |
| Drag Input | `res://test/test_drag.gd` | **PASS (EXIT 0)** |
| Services | `res://test/test_services.gd` | **PASS (EXIT 0)** |
| PT-06B Progression/Economy | `res://test/test_pt06b_progression_economy.gd` | **PASS (EXIT 0)** |
| PT-08 Campaign | `res://test/test_pt08_campaign.gd` | **PASS (EXIT 0)** |
| PT-12B1 Campaign Map | `res://test/test_pt12b1_campaign_map.gd` | **PASS (EXIT 0)** |
| PT-05DB Responsive | `res://test/test_pt05db_responsive.gd` | **PASS (EXIT 0)** |
| All Campaign Levels | `res://test/validate_all.gd` | **PASS (EXIT 0)** |
| Classic Equivalence | `res://test/test_classic_equivalence.gd` | **INCOMPLETE (timed out after 25s)** |

*Summary:* `13/13` bounded regression suites passed (`EXIT 0`); `test_classic_equivalence.gd` timed out after 25s and is reported as **INCOMPLETE** (not passed).

---

## 3. Protected-File Integrity

- Checked all `54` protected files listed in `docs/pt15d_r1/PROTECTED_BASE_HASHES.txt` (`a01–a70`, `project.godot`, `campaign_catalog.gd`, core rules, UI, economy, saves).
- **Result:** `54/54` exact SHA-256 matches (`0` mismatches).
