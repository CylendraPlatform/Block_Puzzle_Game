# PT-15E — Sequential Floor Spawners & Axis-Locked Blocks (`a76–a80`, World 10)

**Branch:** `feat/pt-15e-spawners-axis-lock-76-80`  
**Base Commit (PT-15D-R2):** `a736807b4ef0cf49965aae5b58765f8cbaff3316`  
**Scope:** Sequential floor spawners, axis-locked blocks (`h` / `v`), World 10 review route (`pt15e_review`), and `levels_v2/pt15e/a76.json`–`a80.json` ONLY  

---

## 1. New Mechanics

### 1.1 Sequential Floor Spawners (`spawners`)
- **Schema & State ([level_validator.gd](file:///D:/Block_Puzzle_Game_PT15E/scripts/core/level_validator.gd), [puzzle_state.gd](file:///D:/Block_Puzzle_Game_PT15E/scripts/core/puzzle_state.gd)):** Each spawner defines `id`, `pos: [x, y]`, and a deterministic `queue` of block definitions. `PuzzleState.spawners[sp_id]` tracks `next_index` and is included in `duplicate()`, `search_key()`, and `canonical_text()` so undo, restart, `SolverV2`, and `HintService` preserve queue state.
- **Spawn & Blocked-Spawn Rules ([puzzle_engine.gd](file:///D:/Block_Puzzle_Game_PT15E/scripts/core/puzzle_engine.gd)):** At `t = 0` and inside `_resolve()`, a queued block spawns at `pos` only when **every cell** of that queued block is in-bounds, not a wall/void, and unoccupied by any active piece or blocker. If any spawn cell is occupied, the queued block **waits** without overlapping or overwriting existing blocks, and spawns immediately (`PuzzleEvent.PIECE_SPAWNED`) as soon as the cells clear.
- **Visuals & Queue Visibility ([board_view_v2.gd](file:///D:/Block_Puzzle_Game_PT15E/scripts/game/board_view_v2.gd), [gate_look.gd](file:///D:/Block_Puzzle_Game_PT15E/scripts/presentation/gate_look.gd)):** Portals render as high-contrast cyan floor pads with `+N` queue badges when active, and `GateLook.notes` lists the next queued block's color and remaining queue count.

### 1.2 Axis-Locked Blocks (`axis: "h" | "v"`)
- **Engine, Solver & Hints ([puzzle_engine.gd](file:///D:/Block_Puzzle_Game_PT15E/scripts/core/puzzle_engine.gd)):** `"h"` restricts legal actions and transitions to `["left", "right"]`; `"v"` restricts to `["up", "down"]`. Wall/block/board-edge collisions stop sliding along the allowed axis without permitting perpendicular turns.
- **Input ([board_view_v2.gd](file:///D:/Block_Puzzle_Game_PT15E/scripts/game/board_view_v2.gd)):** Dragging an axis-locked piece locks `_axis` to its allowed axis.
- **Rendering ([board_skin.gd](file:///D:/Block_Puzzle_Game_PT15E/scripts/presentation/board_skin.gd)):** Draws high-contrast double-ended arrows (`<->` for `"h"`, `^/v` for `"v"`) on the piece's anchor cell, both before and after hidden-color reveal.

---

## 2. Level-by-Level Architecture (`a76–a80`)

| Level | Board | Gates (pos / cap / unlock order) | Spawners (pos / queue) | Axis-Locked Pieces | Hidden-Color Blocks | Witness (`PuzzleEngine`) |
|---|---|---|---|---|---|---:|
| **a76** | `7x7` | `top 1..3 (2)` open → `right 3..5 (2)` (`3 red`) → `bottom 1..2 (1)` (`3 blue`) | `sp1 @(1,4)` queue `2`: `sp1_1` (`blue`, `h`), `sp1_2` (`green`, `v`) | `r2(v)`, `b1(h)`, `g1(v)`, `sp1_1(h)`, `sp1_2(v)` | None | `25` steps |
| **a77** | `7x7` | `left 1..3 (2)` open → `top 4..5 (1)` (`3 blue`) → `bottom 3..6 (3)` (`3 red`) | `sp1 @(4,2)` queue `2`: `sp1_1` (`red`, `v`), `sp1_2` (`yellow`, `v`) | `b2(h)`, `r2(v)`, `y1(v)`, `sp1_1(v)`, `sp1_2(v)` | `y2` (`yellow`, on `3 blue`) | `10` steps |
| **a78** | `8x8` | `bottom 1..4 (3)` open → `right 1..2 (1)` (`4 green`) → `right 4..7 (3)` (`3 red`) → `top 2..4 (2)` (`3 blue`) | `sp1 @(1,5)` queue `2`: `sp1_1` (`green`), `sp1_2` (`blue`, `h`); `sp2 @(4,2)` queue `1`: `sp2_1` (`yellow`, `v`) | `r1(h)`, `b1(h)`, `b2(h)`, `y2(v)`, `sp1_2(h)`, `sp2_1(v)` | `b2` (`blue`, `h`, on `4 green`) | `25` steps |
| **a79** | `8x8` | `left 1..4 (3)` open → `left 5..6 (1)` (`3 yellow`) → `top 3..6 (3)` (`4 red`) → `bottom 2..4 (2)` (`4 blue`) | `sp1 @(3,3)` queue `3`: `sp1_1` (`red`), `sp1_2` (`blue`), `sp1_3` (`green`, `v`) | `y2(h)`, `r2(h)`, `sp1_3(v)` | `b3, g2` (group on `3 yellow + 4 red`) | `37` steps |
| **a80** | `8x8` | `top 4..6 (2)` open → `left 4..5 (1)` (`4 red`) → `bottom 1..4 (3)` (`4 yellow`) → `right 2..5 (3)` (`4 blue`) | `sp1 @(2,2)` queue `3`: `sp1_1` (`red`), `sp1_2` (`blue`, `v`), `sp1_3` (`green`, `h`); `sp2 @(4,5)` queue `2`: `sp2_1` (`yellow`, `h`), `sp2_2` (`blue`) | `r3(v)`, `y2(h)`, `b2(v)`, `sp1_2(v)`, `sp1_3(h)`, `sp2_1(h)` | `y3` (`4 red`), `g3` (`4 red + 4 yellow`) | `44` steps |

---

## 3. Bounded Solver Results (`PT15E_SOLVER_STATES.json`)

Under `SolverV2.solve(def, start, 400)` (`400`-state cap):
- `a76`, `a77`, `a78`, `a79`, `a80`: `UNKNOWN_CAP_REACHED` (`explored=0`) — reported strictly as **UNKNOWN** (not proof of solvability, unsolvability, or difficulty).
- Complete solvability from initial state through all spawns, axis-locked slides, hidden-color reveals, and gate unlocks is verified by full `PuzzleEngine` witness replay (`data/witnesses_pt15e.json`) and `HintService` (`data/hints_pt15e.json`).
