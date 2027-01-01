# PT-15J Pre-Implementation Design Notes (`a101–a105`, 100% Full-Board Occupancy)

**Branch:** `feat/pt-15j-levels-101-105`  
**Baseline:** `feat/pt-15i-levels-96-100` (`bbe7f313b3c45659855c20c4beb75ccff2adff86`)  
**World:** World 15 — Obsidian Vault (`a101–a105`, review-only behind `pt15j_review`)

---

## `a101` — Obsidian Gate (`8x8`, 6 voids, `58/58` = `100%`)
- **Core Puzzle & Peer Differentiation:** Diagonal twin-chamber board (`[2,4],[5,3]`) with `g_green` (`bottom[2..4]`, open) → `g_blue` (`top[1..3]`) → `g_red` (`right[2..4]`) → `g_yellow` (`left[3..5]`), `2` spawners (`sp1@(2,2)` q=2, `sp2@(5,5)` q=2), `3` axis-locks, and `2` hidden-color reveals. Unlike `a102–a105`, `a101` pairs opposite-corner spawners with a diagonal void split.
- **Opening / Middle / Endgame Decisions:** Exiting green at `bottom[2..4]` opens lower staging; midgame `sp1`/`sp2` spawns inject `4` pieces across both chambers; hidden yellow/red reveals keep endgame routing tight.
- **Two Move-Ordering / Staging Dependencies:** (1) Clearing `sp2@(5,5)` before vs. after shifting red pieces; (2) Threading axis-locked pieces past `[2,4]` without blocking `g_blue` (`top[1..3]`).

## `a102` — Twin Bastion (`8x8`, 7 voids, `57/57` = `100%`)
- **Core Puzzle & Peer Differentiation:** Horizontal bastion voids (`[1,3],[4,2],[6,4]`) with `g_red` (`top[2..4]`, open) → `g_yellow` (`left[3..5]`) → `g_green` (`right[1..3]`) → `g_blue` (`bottom[3..5]`), `2` spawners (`sp1@(3,4)` q=3, `sp2@(5,2)` q=2), `4` axis-locks, and `3` hidden-color reveals.
- **Opening / Middle / Endgame Decisions:** Red exits at `top[2..4]` open the upper bastion; `sp1@(3,4)` (`q=3`) feeds central staging while `4` axis-locks constrain lane swaps; `3` progressive reveals stage the blue endgame.
- **Two Move-Ordering / Staging Dependencies:** (1) Uncovering `sp2@(5,2)` early vs. holding it for `g_green` (`right[1..3]`); (2) Staging horizontal axis-locked pieces clear of `[4,2]`.

## `a103` — Vault Nexus (`8x8`, 8 voids, `56/56` = `100%`)
- **Core Puzzle & Peer Differentiation:** Asymmetric 4-void nexus (`[2,1],[5,2],[1,5],[4,5]` + corners) with `g_yellow` (`left[1..3]`, open) → `g_green` (`bottom[2..4]`) → `g_blue` (`top[3..5]`) → `g_red` (`right[3..5]`), `2` spawners (`sp1@(3,3)` q=3, `sp2@(5,4)` q=2), `4` axis-locks, and `3` hidden-color reveals.
- **Opening / Middle / Endgame Decisions:** Yellow exits at `left[1..3]` carve the northwest pocket; `sp1`/`sp2` inject `5` pieces through midgame while `g_green` and `g_blue` unlock; hidden red pieces reveal for `right[3..5]`.
- **Two Move-Ordering / Staging Dependencies:** (1) Sequencing `sp1@(3,3)` spawns before `g_blue` (`top[3..5]`) opens; (2) Parking vertical axis-locks away from `[1,5]`.

## `a104` — Prism Lock (`8x8`, 7 voids, `57/57` = `100%`)
- **Core Puzzle & Peer Differentiation:** Staggered prism voids (`[2,2],[4,4],[6,3]`) with `g_blue` (`right[2..4]`, open) → `g_red` (`bottom[1..3]`) → `g_yellow` (`top[2..4]`) → `g_green` (`left[3..5]`), `2` spawners (`sp1@(2,5)` q=3, `sp2@(5,1)` q=3), `5` axis-locks, and `3` hidden-color reveals.
- **Opening / Middle / Endgame Decisions:** Blue exits at `right[2..4]` open the eastern corridor; `6` queued spawns across `sp1`/`sp2` + `5` axis-locks keep staging tight through red/yellow unlocks; `3` veiled green pieces close out `left[3..5]`.
- **Two Move-Ordering / Staging Dependencies:** (1) Opening `sp2@(5,1)` vs. `sp1@(2,5)` changes which quadrant refills first; (2) Preserving a `2`-cell pocket around `[4,4]` for `5` axis-locked pieces.

## `a105` — Obsidian Apex (`8x8`, 8 voids, `56/56` = `100%`)
- **Core Puzzle & Peer Differentiation:** World 15 finale (`[1,2],[5,1],[2,5],[6,5]` + corners) with `g_red` (`bottom[3..5]`, open) → `g_blue` (`left[2..4]`) → `g_yellow` (`right[2..4]`) → `g_green` (`top[2..4]`), `2` spawners (`sp1@(3,2)` q=3, `sp2@(4,4)` q=3), `5` axis-locks, and `4` progressive hidden-color reveals.
- **Opening / Middle / Endgame Decisions:** Red exits at `bottom[3..5]` carve the lower-right hub; `6` queued spawns + `5` axis-locks + `4` progressive hidden-color reveals sustain interdependent planning from opening through the green `top[2..4]` finale.
- **Two Move-Ordering / Staging Dependencies:** (1) Clearing `sp2@(4,4)` before `g_yellow` (`right[2..4]`) opens; (2) Coordinating `5` axis-locked pieces around `[1,2]` and `[2,5]` without blocking `g_blue`.
