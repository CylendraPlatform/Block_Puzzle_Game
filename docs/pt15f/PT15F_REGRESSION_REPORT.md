# PT-15F Regression & Integrity Report

**Branch:** `feat/pt-15f-levels-81-85`  
**Base Commit:** `c7b6e1cd075c07da270901c5f0ee2eb85ed39a69`  
**Godot Binary:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe` (`4.7.2.stable`)

## 1. Protected File Hash Verification (`docs/pt15f/PROTECTED_BASE_HASHES.txt`)
- Checked `74` protected baseline files against `c7b6e1cd075c07da270901c5f0ee2eb85ed39a69`.
- **70/70 non-routing files matched byte-for-byte**, including:
  - All `a01–a80` level JSONs (`a78.json` and `a80.json` verified untouched).
  - `project.godot`, `puzzle_engine.gd`, `puzzle_state.gd`, `level_validator.gd`, `board_skin.gd`, `board_view_v2.gd`, `gate_look.gd`.
  - All prior witnesses and hints (`alpha30`, `pt15a`, `pt15b`, `pt15c`, `pt15d`, `pt15e`).
- **4/4 expected review-routing files updated for PT-15F:**
  - `scripts/core/campaign_catalog.gd`
  - `scripts/game/game_route.gd`
  - `scripts/game/game_screen.gd`
  - `scripts/ui/campaign_map.gd`

## 2. PT-15F Verification & Bounded Regression Results (`docs/pt15f/PT15F_TEST_RESULTS.log`)

| Check | Timeout Bound | Result | Notes |
|---|---:|---|---|
| `tools/verify_pt15f.gd` (hint gen) | 45s | **PASS** (exit `0`) | `a81–a85` `LevelValidator`, `BoardSkin` (`bad=0, fallback=0`), full witness replay |
| `tools/verify_pt15f.gd -- --check` | 45s | **PASS** (exit `0`) | `data/hints_pt15f.json` `rules_version` & state counts verified |
| `test/test_pt15f_campaign.gd` | 60s | **PASS** (exit `0`) | `pt15f_review_enabled=false` default, World 11 catalog, blocked-spawn waiting + undo, axis-locks, full witness + hints |
| `test/test_pt15e_campaign.gd` | 60s | **PASS** (exit `0`) | World 10 `a76–a80` intact |
| `test/test_pt15d_r2_hidden_color.gd` | 45s | **PASS** (exit `0`) | Hidden-color rules intact |
| `test/validate_all.gd` | 45s | **PASS** (exit `0`) | Campaign catalog validation OK |
| `test/test_rules.gd` | 30s | **PASS** (exit `0`) | Classic rules OK |
| `test/test_services.gd` | 30s | **PASS** (exit `0`) | Services OK |
| `test/test_drag.gd` | 30s | **PASS** (exit `0`) | Drag input OK |
| `test/test_pt15d_campaign.gd` | 60s | **INCOMPLETE** (timeout `60000ms`) | Bounded timeout reached; reported accurately as incomplete |
| `test/test_classic_equivalence.gd` | 25s | **INCOMPLETE** (timeout `25000ms`) | Bounded timeout reached; reported accurately as incomplete |

## 3. Desktop Visual Capture (`tools/capture_pt15f.gd`)
- Captured `20` windowed desktop screenshots (`a81_start`..`a85_stage3`) and assembled `docs/pt15f/screenshots/PT15F_MECHANICS_SHEET.png` (`880x2440`).
- Visually inspected `PT15F_MECHANICS_SHEET.png`: confirmed high-contrast void cutouts, axis-lock arrows (`h`/`v`), floor portal frames, hidden-color `?` overlays, and progressive reveal/gate-unlock states.
