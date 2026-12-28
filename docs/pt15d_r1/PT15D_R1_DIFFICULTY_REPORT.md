# PT-15D-R1 — Gate Variety & Sustained Difficulty Report (`a71–a75`, World 9)

**Branch:** `feat/pt-15d-r1-gate-variety-sustained`  
**Base Commit (PT-15D):** `81d3f3583e7d33c4373a4f6e08bf07dc25622da2`  
**Scope:** `levels_v2/pt15d/a71.json` – `a75.json` ONLY  

---

## 1. Executive Summary

PT-15D-R1 directly addresses the two Founder playtest findings on World 9 (`a71–a75`):
1. **Gate Variety:** Replaced the repeated 1-gate-per-edge, uniform width-2 layout with distinct gate placements, varied capacities (`1`, `2`, and `3` cells), same-side dual gates (`a72` top, `a73` right, `a74` left), and solid gate-free backstop edges (`a72` bottom, `a73` left, `a74` right).
2. **Sustained Difficulty:** Rebuilt the mid-game and endgame routing around internal blocked cells (`X`-marked voids) and narrow `1`-wide late-game needle-eye slots so solving the opening no longer turns the remainder of the board into a routine clear-out.

---

## 2. Gate Capacity Definition in `PuzzleEngine` / `LevelValidator`

In `scripts/core/level_validator.gd` and `PuzzleEngine`, each gate on an edge (`top`, `right`, `bottom`, `left`) is defined by `lo` and `hi` (`0 <= lo < hi <= width|height`).
- **Capacity (`hi - lo` cells):** Maximum cross-sectional width of a piece perpendicular to the exit direction that can pass through the gate:
  - **Width `1` (`hi - lo == 1`):** Needle-eye slot — only `1`-cell-thick bars (`2h`/`2v`/`1x1`) aligned with the slot can exit; `2x2` `L`-pieces (`L3`) cannot fit.
  - **Width `2` (`hi - lo == 2`):** Standard slot — `2x2` `L`-pieces and `2`-cell bars can exit.
  - **Width `3` (`hi - lo == 3`):** Wide bay — `3`-long bars (`3h`/`3v`) and `L`-pieces can exit with multiple lateral alignments.
- **Same-Side Dual Gates:** Two non-overlapping gates on the same edge (`a72` top `1..4` & `5..7`; `a73` right `1..3` & `4..7`; `a74` left `1..4` & `5..6`), leaving the opposite edge completely solid as a backstop wall.

---

## 3. Before / After Gate Layouts & Design Rationale

| Level | Before (PT-15D) | After (PT-15D-R1) | Topology & Routing Rationale |
|---|---|---|---|
| **a71** (`7x7`, 43 playable) | `top(2)`, `right(2)`, `bottom(2)`, `left(2)` | `top 1..3 (cap 2)`, `right 4..6 (cap 2)`, `bottom 1..2 (cap 1)`, `left 1..3 (cap 2)` | Shifted `right` low (`4..6`) and `bottom` to a `1`-wide needle-eye (`1..2`) so green `1`-thick bars must thread around the `7x7` internal blocks after blue clears. |
| **a72** (`8x8`, 57 playable) | `top(2)`, `right(2)`, `bottom(2)`, `left(2)` | `top 1..4 (cap 3)`, `right 2..3 (cap 1)`, `left 4..7 (cap 3)`, `top 5..7 (cap 2)` *(solid bottom)* | Dual `top` gates (`blue` wide left, `red` standard right) + solid bottom backstop; `right 2..3 (cap 1)` forces green `2h` pieces into a narrow upper-right corridor. |
| **a73** (`8x8`, 57 playable) | `top(2)`, `right(2)`, `bottom(2)`, `left(2)` | `bottom 1..4 (cap 3)`, `top 4..5 (cap 1)`, `right 4..7 (cap 3)`, `right 1..3 (cap 2)` *(solid left)* | Dual `right` gates (`yellow` low-right, `blue` high-right) + solid left wall; `top 4..5 (cap 1)` creates a single-column chimney for red mid-game exits. |
| **a74** (`8x8`, 57 playable) | `top(2)`, `right(2)`, `bottom(2)`, `left(2)` | `left 1..4 (cap 3)`, `left 5..6 (cap 1)`, `bottom 4..7 (cap 3)`, `top 1..3 (cap 2)` *(solid right)* | Dual `left` gates (`yellow` upper-left wide, `red` lower-left `1`-wide) + solid right wall; red pieces must route under the lower void pocket into the `1`-cell slot. |
| **a75** (`8x8`, 57 playable) | `top(2)`, `right(2)`, `bottom(2)`, `left(2)` | `top 4..6 (cap 2)`, `left 4..5 (cap 1)`, `bottom 1..4 (cap 3)`, `right 2..5 (cap 3)` | Asymmetric 4-edge finale: `yellow` `1`-wide slot on `left 4..5`, `blue` wide bottom-left (`1..4`), `green` wide mid-right (`2..5`), requiring cross-board staging in every phase. |

---

## 4. Quantitative Difficulty & Stage-by-Stage Evidence (`PT15D_R1_METRICS.json`)

| Level | Board | Occ. (Free) | Pcs | Init Exits | Proven Min First Exit | Opening Moves (`VIABLE` / `DEAD` / `UNK`) | Stage 1 Min (`rem`) | Stage 2 Min (`rem`) | Stage 3 Min (`rem`) | Avg Branching | Witness Steps |
|---|---|---|---|---:|---:|---|---:|---:|---:|---:|---:|
| **a71** | `7x7` | 81.4% (`8`) | 14 | 0 | **6** (`21` nodes) | `4 / 0 / 0` (`4` total) | **4** (`10` pcs) | **3** (`6` pcs) | **2** (`3` pcs) | 6.18 | 153 |
| **a72** | `8x8` | 78.9% (`12`) | 18 | 0 | **4** (`536` nodes) | `10 / 0 / 0` (`10` total) | **2** (`14` pcs) | **2** (`10` pcs) | **2** (`5` pcs) | 11.04 | 218 |
| **a73** | `8x8` | 75.4% (`14`) | 17 | 0 | **4** (`500` nodes) | `0 / 0 / 11` (`11` total) | **2** (`12` pcs) | **2** (`8` pcs) | **2** (`4` pcs) | 10.48 | 188 |
| **a74** | `8x8` | 75.4% (`14`) | 17 | 0 | **4** (`2701` nodes) | `1 / 0 / 19` (`20` total) | **3** (`13` pcs) | **2** (`9` pcs) | **1** (`4` pcs) | 17.84 | 199 |
| **a75** | `8x8` | 75.4% (`14`) | 17 | 0 | **6** (`1801` nodes) | `0 / 0 / 10` (`10` total) | **3** (`13` pcs) | **2** (`9` pcs) | **3** (`4` pcs) | 9.06 | 245 |

*Note on solver bounds:* `astar_status` is `UNKNOWN` across `a71–a75` under the bounded A* search budget, and `UNKNOWN` opening moves in `a73–a75` indicate unproved within the bounded search budget rather than unsolvable. Every level has a complete, `PuzzleEngine`-verified winning witness and `HintService` coverage (`data/witnesses_pt15d.json`, `data/hints_pt15d.json`).

---

## 5. Opening, Mid-Game, and Endgame Decisions by Level

- **a71 (`red -> blue -> green -> yellow`):**
  - *Opening:* 6 proven minimum moves to first red exit around central voids (`g_red` `top 1..3`).
  - *Middle:* Unlocking `g_blue` (`right 4..6`, 10 pcs left) requires `4` proven moves before the first blue exit; unlocking `g_green` (`bottom 1..2`, cap `1`, 6 pcs left) requires `3` proven moves to align narrow green pieces.
  - *Endgame:* Unlocking `g_yellow` (`left 1..3`, 3 pcs left) still requires `2` proven moves to clear internal blockers.
- **a72 (`blue -> green -> yellow -> red`):**
  - *Opening:* `4` minimum moves to `g_blue` (`top 1..4`, cap `3`) with `10/10` viable opening moves.
  - *Middle:* `g_green` (`right 2..3`, cap `1`) forces narrow routing in the upper-right quadrant (`2` min moves, `14` pcs left); `g_yellow` (`left 4..7`, cap `3`) shifts focus across the solid-bottom lower half (`2` min moves, `10` pcs left).
  - *Endgame:* `g_red` (`top 5..7`, cap `2`) shares the top edge with `g_blue`, requiring `2` min moves with `5` pcs remaining.
- **a73 (`green -> red -> yellow -> blue`):**
  - *Opening:* `4` minimum moves to `g_green` (`bottom 1..4`, cap `3`).
  - *Middle:* `g_red` (`top 4..5`, cap `1`) forces red pieces through a single-column top chimney (`2` min moves, `12` pcs left); `g_yellow` (`right 4..7`, cap `3`) opens the lower-right (`2` min moves, `8` pcs left).
  - *Endgame:* `g_blue` (`right 1..3`, cap `2`, above `g_yellow`) requires `2` min moves with `4` pcs left against the solid left wall.
- **a74 (`yellow -> red -> blue -> green`):**
  - *Opening:* Highest branching (`17.84` avg, `20` legal opening moves) and `4` minimum moves to `g_yellow` (`left 1..4`, cap `3`).
  - *Middle:* `g_red` (`left 5..6`, cap `1`, `13` pcs left) requires `3` proven moves to route red pieces into the lower-left `1`-wide slot; `g_blue` (`bottom 4..7`, cap `3`, `9` pcs left) requires `2` proven moves.
  - *Endgame:* `g_green` (`top 1..3`, cap `2`, `4` pcs left) requires `1` proven move to exit cleanly.
- **a75 (`red -> yellow -> blue -> green`):**
  - *Opening:* `6` proven minimum moves to first exit through `g_red` (`top 4..6`, cap `2`).
  - *Middle:* `g_yellow` (`left 4..5`, cap `1`, `13` pcs left) requires `3` proven moves to feed the `1`-wide left slot; `g_blue` (`bottom 1..4`, cap `3`, `9` pcs left) requires `2` proven moves.
  - *Endgame:* `g_green` (`right 2..5`, cap `3`, `4` pcs left) still requires `3` proven moves around the right-side obstacles to finish.
