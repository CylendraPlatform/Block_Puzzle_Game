# PT-15G Design Report — World 12 (`a86–a90`)

**Branch:** `feat/pt-15g-levels-86-90`  
**Base Commit:** `4df14e4c3c6f0fba562c42a1b88358547c8363f6` (`origin/feat/pt-15f-levels-81-85`)  
**Scope:** Levels `a86–a90` (`World 12 — Mastery Gauntlet (86–90)`), review-only routing (`pt15g_review_enabled = false` by default).  
**Preservation:** `a01–a85` (including `a78.json` and `a80.json`), production defaults, saves, and economy remain untouched.

## Occupancy Definition
`Initial Occupancy = sum(len(piece.cells) for piece in initial_pieces) / (board.cols * board.rows - len(board.voids))`.

## Level Summary (`a86–a90`)

| Level | Name | Grid | Playable Cells | Initial Occ | Free Cells | Initial Pieces | Total Pieces (incl. Queue) | Portals / Queue | Axis-Locked | Hidden-Color | Witness Steps | Python Search Expanded | Godot `SolverV2` (400-state cap) |
|---|---|---:|---:|---:|---:|---:|---:|---|---|---|---|---:|---|
| `a86` | Gate Matrix | `8x8` | 58 | 41/58 (70.7%) | 17 | 20 | 20 | 0 | Yes (`h` & `v`) | 0 | 30 | 133 | `UNKNOWN_CAP_REACHED` |
| `a87` | Deep Conduit | `8x8` | 58 | 40/58 (69.0%) | 18 | 19 | 24 | 2 portals (`q=3+2`) | Yes (`h` & `v`) | 0 | 51 | 8,711 | `UNKNOWN_CAP_REACHED` |
| `a88` | Veiled Locks | `8x8` | 58 | 41/58 (70.7%) | 17 | 20 | 20 | 0 | Yes (`h` & `v`) | 3 (staggered) | 35 | 225 | `UNKNOWN_CAP_REACHED` |
| `a89` | Crossflow Forge | `8x8` | 58 | 41/58 (70.7%) | 17 | 20 | 23 | 1 portal (`q=3`) | Yes (`h` & `v`) | 2 (staggered) | 48 | 402 | `UNKNOWN_CAP_REACHED` |
| `a90` | Grand Crucible | `8x8` | 58 | 41/58 (70.7%) | 17 | 20 | 24 | 2 portals (`q=2+2`) | Yes (`h` & `v`) | 3 (staggered) | 48 | 364 | `UNKNOWN_CAP_REACHED` |

## Level-by-Level Mechanics & Decisions

### `a86` — Gate Matrix
- **Voids:** `[[0,0],[7,0],[0,7],[7,7],[2,2],[5,5]]` (diagonal interior pillars).
- **Gates:** `g_green` (`top`, `lo=1, hi=3`, open) -> `g_yellow` (`right`, `lo=2, hi=4`, 5 green exits) -> `g_red` (`left`, `lo=3, hi=5`, 5 yellow exits) -> `g_blue` (`bottom`, `lo=3, hi=5`, 5 red exits).
- **Axis-Locked Blocks:** `g1` (`v`), `g4` (`v`), `y3`/`y4` (`h`), `r1`/`r3` (`h`), `b4` (`v`).
- **Spawners / Hidden-Color:** None (pure dense axis-locked spatial puzzle).
- **Opening / Middle / Endgame:** Opening requires clearing green blocks around `[2,2]` while staging `y4` (`h`); midgame threads yellow/red around the `[2,2]` and `[5,5]` pillars; endgame routes `b4` (`v`) and `b1–b5` to the bottom gate.

### `a87` — Deep Conduit
- **Voids:** `[[0,0],[7,0],[0,7],[7,7],[4,1],[3,6]]` (offset top-right/bottom-left pillars).
- **Gates:** `g_blue` (`left`, `lo=1, hi=3`, open) -> `g_red` (`top`, `lo=4, hi=6`, 6 blue exits) -> `g_yellow` (`bottom`, `lo=1, hi=3`, 6 red exits) -> `g_green` (`right`, `lo=4, hi=6`, 6 yellow exits).
- **Spawners:** `sp1` at `[2,2]` (`q=3`: `sp1_1` blue `v2`, `sp1_2` yellow `h2`, `sp1_3` green `v2`, initially covered by `b1`); `sp2` at `[5,3]` (`q=2`: `sp2_1` red `h2`, `sp2_2` green `h2`, initially covered by `r1`).
- **Axis-Locked Blocks:** `b3` (`h`), `r2` (`v`), `y1` (`v`), `g1` (`h`).
- **Hidden-Color:** None.
- **Opening / Middle / Endgame:** Opening must clear `b1` from `sp1` so `sp1_1` (blue) spawns and completes the 6-blue requirement; midgame clears `r1` from `sp2` and manages dual-portal spawns (`sp1_2`, `sp2_1`); endgame resolves `sp1_3` + `sp2_2` green exits.

### `a88` — Veiled Locks
- **Voids:** `[[0,0],[7,0],[0,7],[7,7],[3,3],[4,3]]` (central horizontal barrier).
- **Gates:** `g_red` (`top`, `lo=2, hi=5`, open) -> `g_yellow` (`right`, `lo=1, hi=3`, 5 red exits) -> `g_green` (`left`, `lo=3, hi=5`, 5 yellow exits) -> `g_blue` (`bottom`, `lo=2, hi=5`, 5 green exits).
- **Hidden-Color Reveals:** `y3` reveals on 5 red exits; `g3` reveals on 5 red + 5 yellow exits; `b2` reveals on 5 red + 5 yellow + 5 green exits.
- **Axis-Locked Blocks:** `r2` (`v`), `y1` (`h`), `y5` (`h`), `g2` (`h`), `b3` (`v`).
- **Spawners:** None.

### `a89` — Crossflow Forge
- **Voids:** `[[0,0],[7,0],[0,7],[7,7],[2,5],[5,2]]` (asymmetric pillars).
- **Gates:** `g_blue` (`bottom`, `lo=2, hi=5`, open) -> `g_red` (`left`, `lo=2, hi=4`, 5 blue exits) -> `g_green` (`top`, `lo=2, hi=4`, 5 red exits) -> `g_yellow` (`right`, `lo=2, hi=4`, 6 green exits).
- **Spawners:** `sp1` at `[3,4]` (`q=3`: `sp1_1` red `h2`, `sp1_2` green `h2`, `sp1_3` yellow `v2`, initially covered by `b1`).
- **Hidden-Color Reveals:** `r3` reveals on 5 blue exits; `g4` reveals on 5 blue + 5 red exits.
- **Axis-Locked Blocks:** `b4` (`v`), `r1` (`h`), `g1` (`v`), `y3` (`h`).

### `a90` — Grand Crucible
- **Voids:** `[[0,0],[7,0],[0,7],[7,7],[2,3],[5,4]]` (cross-chamber pillars).
- **Gates:** `g_green` (`right`, `lo=1, hi=3`, open) -> `g_blue` (`top`, `lo=1, hi=3`, 5 green exits) -> `g_red` (`left`, `lo=4, hi=6`, 6 blue exits) -> `g_yellow` (`bottom`, `lo=4, hi=6`, 7 red exits).
- **Spawners:** `sp1` at `[5,2]` (`q=2`: `sp1_1` blue `v2`, `sp1_2` yellow `h2`, initially covered by `g1`); `sp2` at `[2,5]` (`q=2`: `sp2_1` red `h2`, `sp2_2` yellow `v2`, initially covered by `r1`).
- **Hidden-Color Reveals:** `b4` reveals on 5 green exits; `r4` reveals on 5 green + 6 blue exits; `y3` reveals on 5 green + 6 blue + 7 red exits.
- **Axis-Locked Blocks:** `g2` (`h`), `b1` (`v`), `r1` (`h`), `r2` (`h`), `y1` (`v`).

## Solver Caveat
Godot `SolverV2` (`400`-state cap) returns `UNKNOWN_CAP_REACHED` for all five levels (`a86–a90`). Per project rules, this is recorded strictly as **UNKNOWN** and not as proof of unsolvability or difficulty. Complete solvability and hint coverage are verified by full `PuzzleEngine` witness replay (`tools/verify_pt15g.gd` and `test/test_pt15g_campaign.gd`).
