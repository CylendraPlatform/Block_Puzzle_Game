# PT-15F Design Report — World 11 (`a81–a85`)

**Branch:** `feat/pt-15f-levels-81-85`  
**Base Commit:** `c7b6e1cd075c07da270901c5f0ee2eb85ed39a69` (`origin/feat/pt-15e-r1-density-revision`)  
**Scope:** Levels `a81–a85` (`World 11 — Advanced Mechanics (81–85)`), review-only routing (`pt15f_review_enabled = false` by default).  
**Preservation:** `a01–a80` (including `a78.json` and `a80.json`), production defaults, saves, and economy remain untouched.

## Occupancy Definition
`Initial Occupancy = sum(len(piece.cells) for piece in initial_pieces) / (board.cols * board.rows - len(board.voids))`.

## Level Summary (`a81–a85`)

| Level | Name | Grid | Playable Cells | Initial Occ | Free Cells | Initial Pieces | Total Pieces (incl. Queue) | Portals / Queue | Axis-Locked | Hidden-Color | Witness Steps | Python Search Expanded | Godot `SolverV2` (400-state cap) |
|---|---|---:|---:|---:|---:|---:|---:|---|---|---|---|---:|---|
| `a81` | Axis Gauntlet | `7x7` | 43 | 30/43 (69.8%) | 13 | 15 | 15 | 0 | Yes (`h` & `v`) | 0 | 34 | 2,306 | `UNKNOWN_CAP_REACHED` |
| `a82` | Deep Portal Vault | `7x7` | 43 | 31/43 (72.1%) | 12 | 15 | 18 | 1 portal (`q=3`) | No | 2 | 72 | 3,960 | `UNKNOWN_CAP_REACHED` |
| `a83` | Twin Gate Lockstep | `8x8` | 58 | 42/58 (72.4%) | 16 | 20 | 24 | 2 portals (`q=2+2`) | Yes (`h` & `v`) | 0 | 54 | 18,903 | `UNKNOWN_CAP_REACHED` |
| `a84` | Hidden Chambers | `8x8` | 58 | 42/58 (72.4%) | 16 | 20 | 20 | 0 | Yes (`h` & `v`) | 3 (staggered) | 37 | 2,333 | `UNKNOWN_CAP_REACHED` |
| `a85` | Apex Matrix | `8x8` | 58 | 40/58 (69.0%) | 18 | 19 | 23 | 2 portals (`q=2+2`) | Yes (`h` & `v`) | 2 (staggered) | 63 | 39,273 | `UNKNOWN_CAP_REACHED` |

## Selective Mechanic Differentiation
- **`a81` (Axis Gauntlet):** Pure dense axis-locked spatial puzzle (`h` and `v` arrows), no spawners or hidden-color blocks; sequential gate unlocks (`red` -> `blue` -> `yellow` -> `green`).
- **`a82` (Deep Portal Vault):** No axis locks; 1 deep floor portal with a 3-piece deterministic queue + 2 hidden-color blocks revealed upon completing blue.
- **`a83` (Twin Gate Lockstep):** Dual top gates (`green` & `red`) + 2 floor portals (`q=2` each) + axis-locked blockers; no hidden-color blocks.
- **`a84` (Hidden Chambers):** No floor portals; 3 hidden-color blocks with staggered reveal triggers (`yellow` completion reveals `b2`; `yellow` + `red` completion reveals `g2`, `g3`) + axis locks.
- **`a85` (Apex Matrix):** World 11 mastery integrating 2 floor portals (`q=2` each), 2 staggered hidden-color blocks (`y3` on `red` completion; `g3` on `red` + `yellow`), axis locks, and dual bottom gates (`yellow` & `blue`).

## Solver Caveat
`SolverV2` with a `400`-state cap returns `UNKNOWN_CAP_REACHED` for `a81–a85`. Per project rules, this is recorded strictly as **UNKNOWN** and not as proof of unsolvability or difficulty. Complete solvability is verified via full `PuzzleEngine` witness replay (`tools/verify_pt15f.gd` and `test/test_pt15f_campaign.gd`) and `HintService` key coverage across every witness state.
