# PT-07 — Regression Report

**Date:** 2026-12-19  
**Raw Log:** `build/logs/pt07_regression.log`

## 1. Test Execution Summary

| Suite | Scope | Result | Notes |
|---|---|---|---|
| `test_pt07_levels.gd` | PT-07 geometry, `voids`, `BoardSkin`, `HintService`, `ProgressStore`/`EconomyStore` | **PASS (0 fail)** | All 3 levels + negative void tests |
| `test_pt06a_alpha30_quality_gate.gd` | Alpha-30 30-level gate, witnesses, hints, budgets | **PASS (0 fail)** | Re-run sequentially after APK export restored `project.godot` |
| `test_pt06a_rv1_consistency.gd` | Solver-vs-`PuzzleEngine` equivalence & fairness | **PASS (0 fail)** | `a25`, `a28`, `rv1_cyc3_equiv` |
| `test_pt06b_progression_economy.gd` | 30-level progression, economy, route isolation | **PASS (0 fail)** | Re-run sequentially after APK export restored `project.godot` |
| `test_gp1_geometry.gd` | `BoardSkin` & `BoardViewV2` geometry | **PASS (0 fail)** | `2138 check(s), 0 failure(s)` |
| `test_rules.gd`, `test_services.gd`, `test_drag.gd`, `test_v2_session.gd` | Core rules, services, drag, v2 session | **PASS (0 fail)** | — |
| `validate_all.gd` | All 100 Classic levels (`levels/*.json`) | **PASS (0 fail)** | `validated 100 levels, 0 failure(s)` |
| `test_pt05db_responsive.gd` | Responsive mobile viewports | **PASS (0 fail)** | — |
| `test_layout.gd` | Safe-area & layout screenshots | **PASS (0 fail)** | `85 screenshots, 0 failure(s)` |
| `test_classic_equivalence.gd` | 100-level legacy-vs-v2 equivalence (~25 min) | **NOT RUN** | Deferred due to 25-min runtime; Classic `validate_all` & `test_rules` passed |

## 2. Galaxy M31 (`SM-M315F`) Verification

- Installed `Blockscapes-PT07-Diag.apk` (`com.blockpuzzle.game.pt07.diag`, SHA-256 `03006049CD7576E02FC4E245BE4FA6C1DC79306A0A2951BFE4A8EDC0C8441DD7`).
- Verified Vulkan Forward Mobile (`ARM - Mali-G72`) launch with zero GDScript errors.
- Captured real device screenshots: `m31_pt07_world4.png`, `m31_pt07_a31.png`, `m31_pt07_a32.png`, `m31_pt07_a33.png`.

## 3. Baseline Warnings

- Pre-existing Godot exit warning (`2 ObjectDB instances leaked` / `1 resource still in use`: `AudioStreamWAV` `music_loop.wav` held by `Audio` autoload) remains unchanged from baseline.
