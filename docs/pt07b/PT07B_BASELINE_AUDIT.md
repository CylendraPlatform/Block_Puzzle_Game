# PT-07B — Baseline Audit of PT-07 Levels 31–33

**Date:** 2026-12-19  
**Baseline Commit:** `7e174f0118b20018f8a844cdee32206ffdc9f4a5` (`feat/pt-07-irregular-geometry`)

## 1. Quantitative Baseline Summary

| Level | Playable Cells (Voids, Walls) | Occupied Cells (Occupancy) | Empty Cells | Solution Steps (Non-Exit) | Immediate Start Exits | Cycling Gates |
|---|---:|---:|---:|---:|---:|---|
| `a31` Stepped Alcove | 38 (10, 1) | 18 (**47.4%**) | 20 | 14 (6) | **2** (`g1->g_right`, `y1->g_top`) | None |
| `a32` Twin Chambers | 45 (10, 1) | 20 (**44.4%**) | 25 | 17 (8) | **3** (`g1->g_bot_l`, `p1->g_right`, `b2->g_top_r`) | None |
| `a33` Observatory Cross | 46 (16, 2) | 21 (**45.7%**) | 25 | 20 (10) | **1** (`r2->g_right`) | `g_right` (`red/blue/green`) |

## 2. Per-Level Audit Findings

### `a31` — Stepped Alcove
1. **Trivial/forced actions:** Moves 1–2 (`exit g1`, `exit y1`) are immediate free exits that open 5 cells before any repositioning.
2. **Strategic decisions:** Only `6` non-exit moves across `8` pieces; `b1` simply waits for `p1` to exit.
3. **Waiting/cycling:** No cycling gate.
4. **Irregular geometry impact:** Top-right and bottom-left voids bound the arena, but `20` empty cells leave too much slack.

### `a32` — Twin Chambers
1. **Trivial/forced actions:** Moves 1–3 (`exit p1`, `exit b2`, `exit g1`) are all immediate free exits. Exiting `b2` immediately removes `blk_bridge`, and exiting `p1` immediately unlocks `g_bot_r`—before the player has to solve any cross-bridge ordering problem.
2. **Strategic decisions:** Only `8` non-exit moves; `25` empty cells allow easy maneuvering without deliberate staging.
3. **Irregular geometry impact:** The 2-row bridge is visually clear, but the 3 free exits bypass the early density constraint.

### `a33` — Observatory Cross
1. **Trivial/forced actions & cycling gate:** `g_right` (`color_schedule: ["red", "blue", "green"]`) allows `r2`, `r1`, `b1`, `g1`, `g2` to exit through the same gate by aligning `move_number` (including trivial 1-cell back-and-forth moves if out of phase).
2. **Mechanic stacking:** Combines 5 mechanics (`blocker`, `color_schedule`, `counter`, `hidden`, `unlock_when`) on `25` empty cells, diluting pure spatial planning.
