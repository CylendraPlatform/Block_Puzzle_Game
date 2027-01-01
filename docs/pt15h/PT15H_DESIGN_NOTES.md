# PT-15H Pre-Implementation Design Notes (`a91–a95`)

**Branch:** `feat/pt-15h-levels-91-95`  
**Baseline:** `feat/pt-15g-r1-difficulty-redesign` (`80566e131aa024631b36e281ae27d2325bb88c0f`)  
**World:** World 13 — Apex Gauntlet (`a91–a95`, review-only behind `pt15h_review`)

---

## `a91` — Split Gateways
- **Core Puzzle Idea & Peer Differentiation:** An asymmetric dual-hub `8x8` board with two central pillar voids (`[3,2]`, `[4,5]`), a single central-left spawner (`sp1@(2,4)`, queue `2`), two axis-locks (`b1:h`, `y2:v`), and one mid-game hidden-color piece (`g4` revealed at `red>=5`). Unlike `a92–a95`, `a91` focuses on *spawner-timing vs. horizontal/vertical lane sharing* around two offset pillars.
- **Opening / Middle / Endgame Decisions:**
  - *Opening:* `g_red` (`left[1..3]`) is initially blocked; the player must clear the left lane and decide when to vacate `(2,4)` so `sp1` spawns `r_sp1` without trapping `b1:h`.
  - *Middle:* Completing `5` red exits unlocks `g_blue` (`bottom[2..4]`) and reveals `g4`, requiring `b1:h` to be staged clear of the vertical green/yellow lanes.
  - *Endgame:* `g_green` (`right[4..6]`) and `g_yellow` (`top[4..6]`) require threading `y2:v` past `[4,5]`.
- **Two Move-Ordering / Staging Choice Points:** (1) Vacating `sp1@(2,4)` too early before shifting `b1:h` blocks the left-middle corridor; (2) Exiting blue pieces through `bottom[2..4]` must leave a staging pocket for `y2:v` to reach `top[4..6]`.
- **Why Not Routine Clear-Out After Opening:** `g4` stays hidden until `red>=5`, and `sp1`'s second queued piece (`y_sp2`) enters only after `r_sp1` moves, keeping the middle/endgame active.
- **Legibility:** Open/locked gates show `0/5` counters, axis-locked pieces show `↔`/`↕` arrows, and `sp1` displays its portal & queue count.

## `a92` — Twin Conduit
- **Core Puzzle Idea & Peer Differentiation:** Three interior voids (`[2,3]`, `[5,3]`, `[3,5]`) split the board into twin vertical conduits and a bottom pocket. Two spawners (`sp1@(1,2)` q=2, `sp2@(6,4)` q=2) feed opposite sides while `3` axis-locks (`r1:h`, `g2:v`, `b3:h`) constrain cross-conduit transfers.
- **Opening / Middle / Endgame Decisions:**
  - *Opening:* `g_yellow` (`bottom[1..3]`) is obstructed by `b3:h` and `sp1@(1,2)` traffic; opening requires coordinated staging in the left conduit.
  - *Middle:* `yellow>=5` opens `g_green` (`top[2..4]`) and reveals `b4`; `sp2@(6,4)` injects late blue/red pieces into the right conduit.
  - *Endgame:* `r4` reveals only when `yellow>=5 & green>=5`, keeping `g_red` (`right[1..3]`) gated behind `blue>=5`.
- **Two Move-Ordering / Staging Choice Points:** (1) Clearing `sp1@(1,2)` vs. keeping the left conduit open for yellow exits; (2) Staging `r1:h` in the upper row without blocking `g_green` (`top[2..4]`).
- **Why Not Routine Clear-Out After Opening:** Twin spawners (`4` queued pieces) and staggered reveals (`b4`, `r4`) introduce new routing constraints in mid/late play.
- **Legibility:** Clear conduit voids, explicit `0/5` gate counters, and visible reveal rules card.

## `a93` — Crossbar Vault
- **Core Puzzle Idea & Peer Differentiation:** A symmetric 4-pillar vault (`[2,2],[5,2],[2,5],[5,5]`) creating narrow `2`-cell-wide crossbars. `4` axis-locks (`y1:v`, `y2:v`, `g1:h`, `g2:h`) lock the crossbars by orientation, while `sp1@(4,3)` (q=3) feeds the center.
- **Opening / Middle / Endgame Decisions:**
  - *Opening:* `g_blue` (`top[3..5]`) is blocked by horizontal crossbar pieces; the player must clear the upper vault without jamming `sp1@(4,3)`.
  - *Middle:* `blue>=5` unlocks `g_red` (`bottom[2..4]`) and reveals `r5`; vertical yellow pieces (`y1:v`, `y2:v`) must be parked in side pockets.
  - *Endgame:* `g4` reveals at `blue>=5 & red>=6`, forcing `g1:h` and `g2:h` to coordinate through the central crossbar toward `right[3..5]`.
- **Two Move-Ordering / Staging Choice Points:** (1) Parking `y1:v`/`y2:v` in left vs. right pockets affects `g_yellow` (`left[2..4]`) access; (2) Clearing `sp1@(4,3)`'s 3-piece queue in order determines central crossbar congestion.
- **Why Not Routine Clear-Out After Opening:** Central 3-piece spawner + orientation-locked crossbars maintain tight staging through the final phase.
- **Legibility:** Symmetric pillars and `↔`/`↕` arrows make crossbar constraints immediately readable.

## `a94` — Cascade Lock
- **Core Puzzle Idea & Peer Differentiation:** Asymmetric L-corridors (`[1,4],[4,1],[5,5]`) with `2` spawners (`sp1@(3,2)` q=3, `sp2@(2,5)` q=2), `4` axis-locks (`r2:v`, `b1:h`, `b2:h`, `y3:v`), and a `3`-stage cascade of hidden-color reveals (`y4`, `r5`, `b5`).
- **Opening / Middle / Endgame Decisions:**
  - *Opening:* `g_green` (`right[2..4]`) requires threading past `[4,1]` and `b1:h`.
  - *Middle:* `sp1` and `sp2` inject `5` pieces across staggered timings as `g_yellow` (`left[1..3]`) and `g_red` (`top[3..5]`) unlock sequentially.
  - *Endgame:* `b5` reveals only after `green>=5 & yellow>=6 & red>=6`, while `b1:h`/`b2:h` must align with `g_blue` (`bottom[3..5]`).
- **Two Move-Ordering / Staging Choice Points:** (1) Staging `b1:h`/`b2:h` horizontally without sealing `[1,4]`'s vertical bypass; (2) Timing `sp2@(2,5)`'s spawns before `y3:v` exits left.
- **Why Not Routine Clear-Out After Opening:** `5` queued spawns + `3` chained reveals ensure fresh pieces and color identities appear through the endgame.
- **Legibility:** Each reveal trigger and gate unlock threshold is shown in the rules card.

## `a95` — Apex Labyrinth
- **Core Puzzle Idea & Peer Differentiation:** World 13 finale (`[2,1],[5,2],[2,6],[4,4]` interior voids) combining `5` axis-locks (`g1:h`, `g2:v`, `b1:v`, `y1:h`, `y2:h`), `2` spawners (`sp1@(3,3)` q=3, `sp2@(5,5)` q=2), and `3` progressive hidden-color reveals (`b5`, `y4`, `y5`).
- **Opening / Middle / Endgame Decisions:**
  - *Opening:* `g_red` (`bottom[1..3]`) is guarded by `y1:h` and `b1:v`; opening requires a multi-step unlock of the lower-left labyrinth.
  - *Middle:* `red>=6` opens `g_green` (`top[4..6]`) and reveals `b5`; `g1:h` and `g2:v` must navigate around `[4,4]` and `sp1@(3,3)`.
  - *Endgame:* `y4` (`red>=6 & green>=6`) and `y5` (`red>=6 & green>=6 & blue>=6`) reveal sequentially, requiring `y1:h`/`y2:h` to reach `g_yellow` (`left[3..5]`).
- **Two Move-Ordering / Staging Choice Points:** (1) Moving `b1:v` vs. `y1:h` in the opening determines whether `sp1@(3,3)` can spawn safely; (2) Clearing `sp2@(5,5)` before `g_blue` (`right[2..4]`) opens prevents right-lane deadlock.
- **Why Not Routine Clear-Out After Opening:** `5` axis-locks + `5` queued spawns + `3`-stage hidden reveals keep every quadrant active until the final yellow exits.
- **Legibility:** Distinct void tiles, directional arrows, portal badges, and `0/6` sequential door counters.
