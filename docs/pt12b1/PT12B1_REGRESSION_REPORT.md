# PT-12B1 — Regression Report

**Engine:** Godot `v4.7.2.stable.official.ed1daf0bf`  
**Branch:** `feat/pt-12b1-levels-a31-a35`

---

## 1. Automated Test Results

All suites were executed in an isolated `$env:APPDATA` directory after the final edits to `a31`–`a35` and `scripts/ui/campaign_map.gd`:

| Suite | Exit Code | Status | Notes |
|---|---:|---|---|
| `test/test_pt12b1_campaign_map.gd` | `0` | **PASS** | Verifies World 4 sticky return & `"Bottleneck Mastery"` pill fit (`0` failures) |
| `test/test_pt07_levels.gd` | `0` | **PASS** | `a31`–`a33` schema, `BoardSkin`, void rejection, `HintService`, replay, econ (`0` failures) |
| `test/test_pt08_campaign.gd` | `0` | **PASS** | `a34`–`a60` schema, `BoardSkin`, `HintService`, replay, progression, econ |
| `test/test_pt06b_progression_economy.gd` | `0` | **PASS** | Alpha-30 progression & economy (`0` failures) |
| `test/test_pt09_lab.gd` | `0` | **PASS** | All 6 PT-09 prototypes & lab preserved |
| `test/test_pt10_lab.gd` | `0` | **PASS** | All 4 PT-10 prototypes & lab preserved |
| `test/test_pt11_lab.gd` | `0` | **PASS** | Both PT-11 prototypes & lab preserved |
| `test/test_campaign_map.gd` | `0` | **PASS** | Commercial map gating, launch, stars, dev-route hiding (`0` failures) |
| `test/test_campaign_progression.gd` | `0` | **PASS** | Chapter/mandatory/optional unlock rules (`0` failures) |
| `test/test_campaign_store_isolation.gd` | `0` | **PASS** | Save isolation from Classic/dev stores (`0` failures) |
| `test/test_hint_system.gd` | `0` | **PASS** | HintService lookup & rules |
| `test/test_v2_session.gd` | `0` | **PASS** | Commercial v2 session lifecycle |
| `test/test_drag.gd` | `0` | **PASS** | Drag & undo rules (`0` failures) |
| `test/test_rules.gd` | `0` | **PASS** | Core puzzle rules (`0` failures) |
| `test/test_services.gd` | `0` | **PASS** | Service adapters |
| `test/test_classic_equivalence.gd` | `0` | **PASS** | `levels=100 compared_states=81771 checks=1825 failures=0` |
| `test/test_pt05db_responsive.gd` | `0` | **PASS** | `320x690`, `360x800`, `393x873`, `412x915` layouts (`0` failures) |

- **Skipped Tests:** None.
- **Note on Baseline Exit Warnings:** Several headless Godot scripts print the pre-existing `WARNING: 2 ObjectDB instances were leaked at exit` / `ERROR: 1 resources still in use at exit` observed since PT-06B baseline; all test assertions passed with `0` failures.
