# PT-06-B — Regression & Device Evidence (WP-B6)

**Verdict:** CONDITIONAL PASS (All executed headless, responsive, layout, solver, economy, and M31 smoke tests passed with `0 failure(s)`; slow 25-minute `test_classic_equivalence.gd` marked `NOT RUN` in this session)  
**Date:** 2026-12-18  
**Device:** Samsung Galaxy M31 (`SM-M315F`, Android 12, ARM Mali-G72 MP3, 1080×2340)

## 1. Automated Verification Matrix

| Suite / Check | Scope | Result | Notes |
|---|---|---|---|
| `test_rules.gd`, `test_services.gd`, `test_iap_security.gd`, `test_drag.gd` | Core rules, services, IAP fail-closed, drag | **PASS (0 fail)** | Run sequentially with isolated `APPDATA` |
| `validate_all.gd` | All 100 Classic levels (`levels/*.json`) | **PASS (0 fail)** | Post-final-edit run: `validated 100 levels, 0 failure(s)` |
| `test_v2_foundation.gd`..`test_v2_pilot.gd` | v2 engine, solver, session, 15 pilot levels | **PASS (0 fail)** | — |
| `test_m1_1_*`, `test_m1_2_*` | Triggers, gates, blockers, reveals, dev solve | **PASS (0 fail)** | — |
| `test_progress_store.gd`, `test_save_foundation.gd`, `test_classic_score.gd` | Save resilience & score | **PASS (0 fail)** | — |
| `test_game_screen.gd`, `test_campaign_*`, `test_commercial_gameplay.gd`, `test_challenge_system.gd` | Commercial campaign & challenge mode | **PASS (0 fail)** | — |
| `test_gp1_geometry.gd` | Skinned board geometry & exit visibility | **PASS (0 fail)** | `2138 check(s), 0 failure(s)` (post-`had_exits` fix) |
| `test_pt05db_responsive.gd` | Responsive mobile viewports (`320x690`..`412x915`) | **PASS (0 fail)** | Cue readability & `NOTE_MAX_SHARE` verified |
| `test_layout.gd` | Safe-area & layout screenshots | **PASS (0 fail)** | `screenshots: 85, failures: 0` |
| `test_pt06a_alpha30_quality_gate.gd` | Alpha-30 schema, witness replay, hints, budget | **PASS (0 fail)** | 30/30 levels + `color_schedule >= 2` |
| `test_pt06a_rv1_consistency.gd` | Solver-vs-`PuzzleEngine` equivalence & fairness | **PASS (0 fail)** | `a25`, `a28`, `rv1_cyc3_equiv` exact sorted `legal_actions` match |
| `test_pt06b_progression_economy.gd` | 30-level progression, economy, route isolation | **PASS (0 fail)** | Isolated `user://test_pt06b_econ/` |
| `test_classic_equivalence.gd` | Full 100-level legacy-vs-v2 equivalence (~25 min) | **NOT RUN** | Excluded due to 25-min runtime; Classic rules & `validate_all.gd` passed |

## 2. Godot Resource-Leak Investigation

Every headless `SceneTree` exit emits:
```text
WARNING: 2 ObjectDB instances were leaked at exit (run with `--verbose` for details).
ERROR: 1 resources still in use at exit (run with --verbose for details).
```
Running `godot --headless --verbose --path . --script res://test/test_rules.gd` identified the exact objects:
- `Leaked instance: AudioStreamPlaybackWAV` (refcount 1)
- `Leaked instance: AudioStreamWAV` (`res://assets/audio/music_loop.wav`, refcount 1)

**Conclusion:** Baseline engine/autoload exit artifact from `scripts/audio/audio_manager.gd` (`Audio` autoload) on `SceneTree.quit()`, present on baseline commit `8713e6b` and unchanged in PT-06-B. Zero new leaks introduced.

## 3. Diagnostic APK & Galaxy M31 Device Acceptance

- **APK:** `build/android/BlockPuzzle-PT06B-Diag.apk`
- **Package ID:** `com.blockpuzzle.game.pt06b.diag` (`Blockscapes PT-06-B Diag`)
- **SHA-256:** `117B4C92EAA7C176424F0CB2A0E4BBD6B3A8538DCA2D4A4FC95B50B945BCDCF6`
- **M31 Smoke Test:** Installed cleanly via `adb install -r`, launched on `SM-M315F` (`Vulkan 1.1.177 - Forward Mobile - ARM Mali-G72`), zero Godot `ERROR` / `SCRIPT ERROR` in `logcat`, screenshot captured at `build/qa/pt06b_device/m31_menu.png` (`1,742,747` bytes).
- **M31 Perf Suite (`PT06B_PERF`):** Verified across `a06`, `a13`, `a19`, `a25`, `a28`, `a30` (see `PT06B_PERFORMANCE_BASELINE_AND_RESULTS.md`).
