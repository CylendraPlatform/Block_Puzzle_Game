# PT-07B — Regression & Device Report

**Date:** 2026-12-19  
**Raw Log:** `build/logs/pt07b_regression.log`

## 1. Automated Test Results

| Suite | Result | Notes |
|---|---|---|
| `test_rules.gd`, `test_services.gd`, `test_drag.gd`, `test_v2_session.gd` | **PASS (0 fail)** | Core rules, services, drag, v2 session |
| `test_pt06a_alpha30_quality_gate.gd` | **PASS (0 fail)** | Alpha-30 30-level gate intact |
| `test_pt06a_rv1_consistency.gd` | **PASS (0 fail)** | Solver-vs-`PuzzleEngine` equivalence & fairness |
| `test_pt06b_progression_economy.gd` | **PASS (0 fail)** | 30-level progression, economy, route isolation |
| `test_pt07_levels.gd` | **PASS (0 fail)** | PT-07B `a31`–`a33` geometry, solver, hints, progression |
| `test_gp1_geometry.gd` | **PASS (0 fail)** | `2138 check(s), 0 failure(s)` |
| `validate_all.gd` | **PASS (0 fail)** | `validated 100 levels, 0 failure(s)` |
| `test_pt05db_responsive.gd` | **PASS (0 fail)** | Responsive mobile viewports |
| `test_layout.gd` | **PASS (0 fail)** | `85 screenshots, 0 failure(s)` |
| `test_classic_equivalence.gd` | **NOT RUN** | Deferred (~25 min runtime); Classic `validate_all` & `test_rules` passed |

## 2. Samsung Galaxy M31 (`SM-M315F`) Device Verification

- **APK:** `build/android/Blockscapes-PT07B-Diag.apk` (`com.blockpuzzle.game.pt07b.diag`)
- **SHA-256:** `DBF8ADCDB98877496C56E1F316A90E996B8916353D06FAC60AE472D8C70C7DF1`
- **Screenshots Captured:** `build/qa/pt07b_device/m31_pt07b_a31.png`, `m31_pt07b_a32.png`, `m31_pt07b_a33.png` (verified clean rendering, readable gates/instructions, no UI overlap).
