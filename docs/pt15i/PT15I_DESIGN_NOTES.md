# PT-15I Pre-Implementation Design Notes (`a96–a100`, 100% Full-Board Occupancy)

**Branch:** `feat/pt-15i-levels-96-100`  
**Baseline:** `feat/pt-15h-r1-full-board` (`30abd00da81c1f20dec530fa4e5d04b52a8d5590`)  
**World:** World 14 — Grand Apex (`a96–a100`, review-only behind `pt15i_review`)

---

## `a96` — Gate Threshold (`8x8`, 6 voids, `58/58` = `100%`)
- **Central Puzzle Idea & Peer Differentiation:** Offset diagonal pillars (`[2,3],[5,4]`) with `g_blue` (`right[1..3]`, open) → `g_red` (`bottom[3..5]`) → `g_yellow` (`left[3..5]`) → `g_green` (`top[2..4]`), `1` central spawner `sp1@(3,4)` (q=3), `3` axis-locks, and `2` hidden-color reveals. Differs from `a97–a100` by introducing a 3-piece central spawner that refills the exact staging corridor needed for red and yellow cross-traffic.
- **Opening / Middle / Endgame Decisions:**
  - *Opening:* Two blue pieces start on `right[1..3]`; choosing which blue exits first carves upper vs. lower staging lanes around `[5,4]`.
  - *Middle:* Uncovering `sp1@(3,4)` triggers a 3-piece queue while `g_red` (`bottom[3..5]`) opens, forcing vertical staging around `[2,3]`.
  - *Endgame:* Two hidden-color green/yellow pieces reveal late, requiring axis-locked pieces to thread past the central pillars.
- **Two Move-Ordering / Staging Dependencies:** (1) Exiting upper vs. lower blue first determines which neighbors can slide past `[5,4]`; (2) Clearing `sp1@(3,4)` before vs. after shifting red pieces alters central congestion.
- **Why Not Routine After Early Exits:** `3`-piece central spawner + `2` late hidden-color reveals keep the middle and endgame constrained.

## `a97` — Divided Spine (`8x8`, 7 voids, `57/57` = `100%`)
- **Central Puzzle Idea & Peer Differentiation:** A vertical spine of 3 interior voids (`[3,2],[3,4],[4,5]`) dividing left and right halves, `2` spawners (`sp1@(1,3)` q=2, `sp2@(6,2)` q=2), `3` axis-locks, and `2` hidden-color reveals (`g_green` `top[1..3]` open → `g_yellow` `right[3..5]` → `g_blue` `bottom[2..4]` → `g_red` `left[2..4]`).
- **Opening / Middle / Endgame Decisions:**
  - *Opening:* Green pieces at `top[1..3]` carve the upper-left pocket while `sp1@(1,3)` remains covered.
  - *Middle:* `sp1` and `sp2` inject `4` queued pieces into opposite halves of the spine as `g_yellow` and `g_blue` unlock.
  - *Endgame:* Hidden red pieces reveal only after green and yellow complete, requiring cross-spine routing through the narrow `[3,3]`/`[4,3]` gap.
- **Two Move-Ordering / Staging Dependencies:** (1) Freeing the `[3,3]` spine gap before `sp1` spawns; (2) Staging blue pieces away from `bottom[2..4]` until yellow exits complete.
- **Why Not Routine After Early Exits:** Dual-side spawners (`4` queued pieces) and the 3-void spine bottleneck prevent free-board clearing.

## `a98` — Crucible Ring (`8x8`, 8 voids, `56/56` = `100%`)
- **Central Puzzle Idea & Peer Differentiation:** Four symmetric inner-ring voids (`[2,2],[5,2],[2,5],[5,5]` with corner voids) leaving a `2`-cell central core and `1`-cell outer ring, `2` spawners (`sp1@(3,3)` q=2, `sp2@(4,4)` q=2), `4` axis-locks, and `3` hidden-color reveals (`g_red` `left[2..4]` open → `g_green` `top[2..4]` → `g_blue` `right[2..4]` → `g_yellow` `bottom[2..4]`).
- **Opening / Middle / Endgame Decisions:**
  - *Opening:* Red exits at `left[2..4]` carve space into the western ring while keeping `sp1@(3,3)` covered initially.
  - *Middle:* Central `sp1` and `sp2` feed `4` pieces into the `2x2` core as `g_green` and `g_blue` unlock sequentially.
  - *Endgame:* `3` progressive hidden-color pieces reveal across phases, keeping the outer ring and core tightly coupled.
- **Two Move-Ordering / Staging Dependencies:** (1) Uncovering `sp1@(3,3)` vs. `sp2@(4,4)` first controls which quadrant refills; (2) Axis-locked pieces in the outer ring must wait for core space.
- **Why Not Routine After Early Exits:** `4` core-spawned pieces + `4` axis-locks + `3` staged reveals keep every ring segment active.

## `a99` — Shifting Locks (`8x8`, 7 voids, `57/57` = `100%`)
- **Central Puzzle Idea & Peer Differentiation:** Asymmetric L-chambers (`[1,2],[4,3],[5,5]`), `2` spawners (`sp1@(2,4)` q=3, `sp2@(6,2)` q=2), `4` axis-locks, and `3` hidden-color reveals (`g_yellow` `right[3..5]` open → `g_red` `top[3..5]` → `g_green` `left[2..4]` → `g_blue` `bottom[2..4]`).
- **Opening / Middle / Endgame Decisions:**
  - *Opening:* Yellow exits at `right[3..5]` open the eastern chamber below `[5,5]`.
  - *Middle:* `sp1@(2,4)` (`q=3`) and `sp2@(6,2)` (`q=2`) inject `5` queued pieces across staggered timings while `g_red` and `g_green` unlock.
  - *Endgame:* `3` progressive hidden-color blue/green pieces reveal sequentially, forcing tight staging around `[4,3]`.
- **Two Move-Ordering / Staging Dependencies:** (1) Clearing `sp2@(6,2)` early vs. holding it to protect the upper-right lane for red exits; (2) Sequencing `sp1@(2,4)` spawns so green pieces aren't trapped behind `[1,2]`.
- **Why Not Routine After Early Exits:** `5` queued spawns + `3`-stage reveals ensure fresh pieces enter through the endgame.

## `a100` — Grand Finale (`8x8`, 8 voids, `56/56` = `100%`)
- **Central Puzzle Idea & Peer Differentiation:** Campaign-100 finale with staggered cross-voids (`[1,5],[2,2],[5,1],[6,4]` + corners), `2` spawners (`sp1@(3,3)` q=3, `sp2@(4,5)` q=3), `5` axis-locks, and `3` progressive hidden-color reveals (`g_blue` `bottom[2..4]` open → `g_red` `left[2..4]` → `g_green` `top[3..5]` → `g_yellow` `right[2..4]`).
- **Opening / Middle / Endgame Decisions:**
  - *Opening:* Multiple blue exits at `bottom[2..4]` initiate space carving below `[1,5]` and `[6,4]`.
  - *Middle:* `sp1@(3,3)` (`q=3`) and `sp2@(4,5)` (`q=3`) inject `6` queued pieces as `g_red` and `g_green` unlock, while `5` axis-locks restrict lane swaps.
  - *Endgame:* `3` progressive hidden-color reveals gate the final green and yellow extractions through `top[3..5]` and `right[2..4]`.
- **Two Move-Ordering / Staging Dependencies:** (1) Opening `bottom[2..4]` left-first vs. right-first changes access to `sp2@(4,5)`; (2) Staging `5` axis-locked pieces around `[2,2]` and `[5,1]` without sealing `sp1@(3,3)`.
- **Why Not Routine After Early Exits:** `6` queued spawns + `5` axis-locks + `3` progressive reveals sustain pressure through the 100th-level finale.
