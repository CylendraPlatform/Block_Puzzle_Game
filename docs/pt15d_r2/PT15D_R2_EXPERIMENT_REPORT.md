# PT-15D-R2 — Hidden-Color Mechanic Experiment Report (`a71–a75`, World 9)

**Branch:** `feat/pt-15d-r2-hidden-color-experiment`  
**Base Commit (PT-15D-R1):** `f7ac8c6454a2273dceae958de01e0779132cb168`  
**Scope:** Hidden-color mechanic (`reveal: "hidden_color"`) in engine/UI + `levels_v2/pt15d/a71.json`–`a75.json` ONLY  

---

## 1. Engine & UI Implementation (`hidden_color`)

Unlike legacy `reveal: "hidden"` (which freezes an unrevealed block from moving), `reveal: "hidden_color"` preserves full spatial visibility and movement while concealing only the block's color identity until a deterministic trigger fires:
- **Movement & Exit Rules ([puzzle_engine.gd](file:///D:/Block_Puzzle_Game_PT15D_R2/scripts/core/puzzle_engine.gd), [puzzle_state.gd](file:///D:/Block_Puzzle_Game_PT15D_R2/scripts/core/puzzle_state.gd)):**
  - `hidden_color` blocks start with `revealed = false`.
  - They **can `MOVE`** on the board while unrevealed (enabling staging and corridor clearing), but **cannot `EXIT`** through any gate until revealed (`ILLEGAL_ACTION`).
  - When `Conditions.satisfied` holds in `_resolve`, `Effects.apply` (`reveal_piece`) sets `revealed = true` and emits `PuzzleEvent.PIECE_REVEALED` deterministically in the same transition.
- **Visual & Accessibility Treatment ([board_skin.gd](file:///D:/Block_Puzzle_Game_PT15D_R2/scripts/presentation/board_skin.gd), [board_view_v2.gd](file:///D:/Block_Puzzle_Game_PT15D_R2/scripts/game/board_view_v2.gd)):**
  - Unrevealed `hidden_color` blocks render their full 3D extruded polyomino silhouette in neutral cool slate (`Color(0.34, 0.38, 0.46)`) with a crisp high-contrast `?` badge at the anchor cell (no color-only cue).
- **Reveal Condition Legend ([gate_look.gd](file:///D:/Block_Puzzle_Game_PT15D_R2/scripts/presentation/gate_look.gd)):**
  - `GateLook.notes` groups `hidden_color` blocks sharing a reveal condition into a live progress line (e.g., `"2 hidden-color blocks reveal when 4 yellow blocks have left (0 so far) and 4 red blocks have left (0 so far)."`).

---

## 2. Per-Level Design, Reveal Conditions & Solver States (`a71–a75`)

| Level | Hidden Blocks (`id` / size / true color) | Reveal Condition & Timing | What Player Infers Before Reveal | New Decision After Reveal |
|---|---|---|---|---|
| **a71** | `1` block: `b2` (`3`-cell bar, `blue`) | **Single-color:** `4 red` exits (`step 28`) | `b2` is a `3`-cell bar; cannot fit `bottom 1..2` (`cap 1`), so it belongs to `blue` (`right 4..6`) or `yellow` (`left 1..3`) and must be staged carefully. | `b2` reveals as `blue` right as `g_blue` opens, requiring immediate routing into `right 4..6` around internal voids. |
| **a72** | `2` blocks: `g2` (`2`-cell, `green`), `y3` (`3`-cell `L`, `yellow`) | **Single-color group:** `4 blue` exits (`step 72`) | `y3` (`2x2` `L`) cannot fit `right 2..3` (`cap 1`), while `g2` (`2`-cell) can; player must clear `blue` while keeping staging lanes open. | Both reveal simultaneously: `g2` must thread the `1`-wide `right 2..3` slot while `y3` stages for `left 4..7`. |
| **a73** | `2` blocks: `r2` (`2`-cell, `red`), `y2` (`3`-cell, `yellow`) | **Staggered:** `r2` on `5 green` (`step 68`); `y2` on `5 green + 4 red` (`step 104`) | Both start unknown; `r2` reveals first for the `1`-wide `top 4..5` chimney while `y2` stays unknown through all of Stage 2. | Stage 2 reveals `r2`; Stage 3 reveals `y2` for `right 4..7` against the solid left wall. |
| **a74** | `2` blocks: `b3` (`3`-cell `L`, `blue`), `g2` (`3`-cell, `green`) | **2-color combined group:** `4 yellow + 4 red` (`step 119`) | Neither reveals after `yellow` alone; player must clear both `yellow` and `red` (including `left 5..6`, `cap 1`) around two large mystery blocks. | Both reveal together when `red` completes, splitting `b3` (`bottom 4..7`) vs `g2` (`top 1..3`). |
| **a75** | `3` blocks: `y3` (`2`-cell, `yellow`), `b2` (`3`-cell, `blue`), `g3` (`3`-cell `L`, `green`) | **Mixed staggered + combined:** `y3` on `4 red` (`step 69`); `b2, g3` on `4 red + 4 yellow` (`step 150`) | All three start neutral `?`; player solves the 6-move `red` opening around all three, then `y3` reveals for `left 4..5` (`cap 1`), then `b2 + g3` reveal for the final two stages. | Multi-phase routing: `y3` into `left 4..5`, then `b2` (`bottom 1..4`) vs `g3` (`right 2..5`). |

---

## 3. Bounded Solver Results & Honest Limits (`PT15D_R2_SOLVER_STATES.json`)

Using `SolverV2.solve(def, state, 400)` (explicit `400`-state cap) at initial start and immediately after each reveal event:
- **a71:** Start (`400`-cap): `UNKNOWN_CAP_REACHED` (`explored=0`). After reveal (`step 28`, `[b2]`): `UNKNOWN_CAP_REACHED` (`explored=0`). Complete witness: `153` steps (`PuzzleEngine.is_won == true`).
- **a72:** Start (`400`-cap): `UNKNOWN_CAP_REACHED` (`explored=0`). After reveal (`step 72`, `[g2, y3]`): `UNKNOWN_CAP_REACHED` (`explored=0`). Complete witness: `218` steps (`PuzzleEngine.is_won == true`).
- **a73:** Start (`400`-cap): `UNKNOWN_CAP_REACHED` (`explored=0`). After reveal 1 (`step 68`, `[r2]`): `UNKNOWN_CAP_REACHED` (`explored=0`). After reveal 2 (`step 104`, `[y2]`): `UNKNOWN_CAP_REACHED` (`explored=0`). Complete witness: `188` steps (`PuzzleEngine.is_won == true`).
- **a74:** Start (`400`-cap): `UNKNOWN_CAP_REACHED` (`explored=0`). After reveal (`step 119`, `[b3, g2]`): `UNKNOWN_CAP_REACHED` (`explored=0`). Complete witness: `199` steps (`PuzzleEngine.is_won == true`).
- **a75:** Start (`400`-cap): `UNKNOWN_CAP_REACHED` (`explored=0`). After reveal 1 (`step 69`, `[y3]`): `UNKNOWN_CAP_REACHED` (`explored=0`). After reveal 2 (`step 150`, `[b2, g3]`): `UNKNOWN_CAP_REACHED` (`explored=0`). Complete witness: `245` steps (`PuzzleEngine.is_won == true`).

*Note:* `UNKNOWN_CAP_REACHED` at the `400`-state cap is reported strictly as **UNKNOWN** (not proof of difficulty, solvability, or unsolvability). Solvability of each level from start through all reveals to win is established by full `PuzzleEngine` replay of its witness in `data/witnesses_pt15d.json`, with matching `HintService` entries in `data/hints_pt15d.json`.
