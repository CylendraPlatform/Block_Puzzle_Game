# PT-15G Regression & Integrity Report

**Branch:** `feat/pt-15g-levels-86-90`  
**Base Commit:** `4df14e4c3c6f0fba562c42a1b88358547c8363f6`  
**Godot Binary:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe` (`4.7.2.stable`)

## 1. Protected File Hash Verification (`docs/pt15g/PROTECTED_BASE_HASHES.txt`)
- Checked `93` protected baseline files against `4df14e4c3c6f0fba562c42a1b88358547c8363f6`.
- **89/89 non-routing files matched byte-for-byte**, including:
  - All `a01–a85` level JSONs (`a78.json` and `a80.json` verified untouched).
  - `project.godot`, `puzzle_engine.gd`, `puzzle_state.gd`, `level_validator.gd`, `board_skin.gd`, `board_view_v2.gd`, `gate_look.gd`.
  - All prior witnesses and hints (`alpha30`, `pt15a`, `pt15b`, `pt15c`, `pt15d`, `pt15e`, `pt15f`).
- **4/4 expected review-routing files updated for PT-15G:**
  - `scripts/core/campaign_catalog.gd`
  - `scripts/game/game_route.gd`
  - `scripts/game/game_screen.gd`
  - `scripts/ui/campaign_map.gd`

## 2. PT-15G Verification & Bounded Regression Results (`docs/pt15g/PT15G_TEST_RESULTS.log`)

| Check | Timeout Bound | Result | Notes |
|---|---:|---|---|
| `tools/verify_pt15g.gd` (hint gen) | 45s | **PASS** (exit `0`) | `a86–a90` `LevelValidator`, `BoardSkin` (`bad=0, fallback=0`), full witness replay |
| `tools/verify_pt15g.gd -- --check` | 45s | **PASS** (exit `0`) | `data/hints_pt15g.json` `rules_version` & state counts verified |
| `test/test_pt15g_campaign.gd` | 60s | **PASS** (exit `0`) | `pt15g_review_enabled=false` default, World 12 catalog, blocked-spawn waiting + undo, axis-locks, full witness + hints |
| `test/test_pt15f_campaign.gd` | 60s | **PASS** (exit `0`) | World 11 `a81–a85` intact |
| `test/test_pt15e_campaign.gd` | 60s | **PASS** (exit `0`) | World 10 `a76–a80` intact |
| `test/test_pt15d_r2_hidden_color.gd` | 45s | **PASS** (exit `0`) | Hidden-color rules intact |
| `test/validate_all.gd` | 45s | **PASS** (exit `0`) | Campaign catalog validation OK |
| `test/test_rules.gd` | 30s | **PASS** (exit `0`) | Classic rules OK |
| `test/test_services.gd` | 30s | **PASS** (exit `0`) | Services OK |
| `test/test_drag.gd` | 30s | **PASS** (exit `0`) | Drag input OK |
| `test/test_pt15d_campaign.gd` | 60s | **INCOMPLETE** (timeout `60000ms`) | Bounded timeout reached; reported accurately as incomplete |
| `test/test_classic_equivalence.gd` | 25s | **INCOMPLETE** (timeout `25000ms`) | Bounded timeout reached; reported accurately as incomplete |

## 3. Desktop Visual Capture (`tools/capture_pt15g.gd`)
- Captured `20` windowed desktop screenshots (`a86_start`..`a90_stage3`) and assembled `docs/pt15g/screenshots/PT15G_MECHANICS_SHEET.png` (`880x2440`).
- Visually inspected `PT15G_MECHANICS_SHEET.png`: confirmed high-contrast void cutouts, axis-lock arrows (`h`/`v`), floor portal frames, hidden-color `?` overlays, and progressive reveal/gate-unlock states.
