# PT-15G-R1 Design Notes (`a86–a90`)

These design notes were authored before generating/validating the revised `a86–a90` levels in response to the Founder's rejection of PT-15G as overly simple and beginner-level.

---

## `a86` — Crossbar Vault (`7x7`)
- **Main Puzzle Idea:** Extract buried red blocks from behind perpendicular 3-cell crossbars and an `L`-shaped (`l3a`) interlock across two narrow 1-row bridges without wedging the sole staging pocket.
- **Decisions:**
  - **Opening:** Zero immediate exits. Red blocks start in the upper-left and upper-right while the open `red` gate is at `bottom (lo=1..2)`. The player must decide which horizontal/vertical crossbar to slide first into the `[4..5, 1]` staging pocket so `r1` can descend.
  - **Middle:** After red exits and unlocks `blue` (`top, lo=4..5`), the player must thread `b1` (`l3a`) and axis-locked `b2` (`v`) around the `[3,2]` and `[3,4]` void pillars without trapping `y1` (`axis="h"`).
  - **Endgame:** `yellow` (`left`) and `green` (`right`) must cross paths in opposite directions through the `y=3` bridge.
- **Why an Easy-Looking Move Fails:** Sliding the top-right `y` bar left first looks like it opens space, but it seals the `y=1` bridge against `[3,2]` so `r1` cannot descend.
- **Mechanic Dependencies & Readability:** Twin interior void pillars (`[3,2]`, `[3,4]`), `h`/`v` arrows, and `l3a` geometry make corridor widths immediately visible.
- **Distinction:** Pure dense spatial + `l3a` + axis-lock puzzle (no spawners, no hidden-color).

---

## `a87` — Portal Bottleneck (`7x7`)
- **Main Puzzle Idea:** Sequence the uncovering of two central floor portals (`sp1`, `sp2`) so newly spawned locked-color blocks do not seal the narrow perimeter loop needed by the active color.
- **Decisions:**
  - **Opening:** Zero immediate exits. `sp2_1` is `blue` (needed to unlock `green`), so `sp2` (`[3,4]`) must be uncovered early, whereas uncovering `sp1` (`[3,1]`) too early spawns `sp1_1` (`green`) directly into the top lane needed by `b2`/`b3` to reach `right (lo=1..3)`.
  - **Middle:** Once `green` unlocks (`left, lo=3..5`), `sp1_1` exits and `sp1_2` (`red`) spawns into the upper shaft while `sp2_2` (`yellow`) waits below.
  - **Endgame:** Routing `red` (`top`) and `yellow` (`bottom`) around the `[2,3]`/`[4,3]` pillars requires alternating staging between the left and right wings.
- **Why an Easy-Looking Move Fails:** Moving `b1` off `sp1` right away looks helpful because `b1` is blue, but it triggers `sp1_1` (`green`) before `b2` clears the top-right turn.
- **Mechanic Dependencies & Readability:** Visible portal frames, queue indicators (`q=2+2`), and `2,3`/`4,3` pillars show spawn hazards upfront.
- **Distinction:** Dual-portal timing + axis-locks (no hidden-color).

---

## `a88` — Veiled Keystones (`7x7`)
- **Main Puzzle Idea:** Route visible pieces around three `?` hidden-color keystones parked in central intersections without pushing those keystones into dead-end corners before their colors reveal.
- **Decisions:**
  - **Opening:** Zero immediate exits. `yellow` pieces start in the bottom and right away from `top (lo=1..3)`. The player must displace `r_hid` (`[3,2]`) into temporary staging without trapping `b_hid` (`[2,4]`) or sealing `[1,2]`/`[5,4]` S-bends.
  - **Middle:** Completing 4 `yellow` reveals `r_hid` (`red`), which must then cross to `right (lo=3..5)` while `b_hid` remains unrevealed at `[2,4]`.
  - **Endgame:** Completing `red` reveals `b_hid` (`blue`), and completing `blue` reveals `g_hid` (`green`), each requiring a deliberate lane swap to reach `bottom` and `left`.
- **Why an Easy-Looking Move Fails:** Pushing `r_hid` up-left to clear the center looks convenient, but it blocks `yellow` from reaching `top (lo=1..3)` and traps `r_hid` behind `[1,2]`.
- **Mechanic Dependencies & Readability:** `?` overlays + explicit reveal-condition banner (`Reveals when 4 yellow blocks have left`, etc.) + asymmetric S-corridor voids (`[1,2]`, `[5,4]`).
- **Distinction:** Staggered 3-stage hidden-color puzzle + axis-locks (no spawners).

---

## `a89` — Crossflow Forge (`8x8`)
- **Main Puzzle Idea:** Manage a 3-piece deep floor portal (`sp1`) feeding the central hub while two hidden-color blockers guard the opposite exits, forcing deliberate counterflow staging.
- **Decisions:**
  - **Opening:** Zero immediate exits. `green` pieces must reach `left (lo=3..5)` from the right/bottom around three interior pillars (`[2,2]`, `[4,2]`, `[5,5]`), while `g1` covers `sp1` (`[3,4]`).
  - **Middle:** Clearing `g1` spawns `sp1_1` (`yellow`), then `sp1_2` (`blue`) — if `sp1` is uncapped before `green` finishes, `yellow`/`blue` flood the central hub. Completing `green` reveals `b_hid` (`[1,3]`) right in front of the `left` gate!
  - **Endgame:** `r_hid` (`[5,3]`) reveals after `green` + `yellow`, and `sp1_3` (`red`) must thread past `[4,2]` and `[5,5]` to `right (lo=2..4)`.
- **Why an Easy-Looking Move Fails:** Exiting `g1` first feels natural, but it immediately spawns `sp1_1` (`yellow`) into `[3,4]`, blocking `g2`/`g3` from crossing left.
- **Mechanic Dependencies & Readability:** 3-pillar `8x8` chamber + `q=3` portal + 2 staggered hidden-color blocks + `h`/`v` axis locks.
- **Distinction:** Deep single-portal counterflow + staggered reveals.

---

## `a90` — Grand Crucible R1 (`8x8`)
- **Main Puzzle Idea:** World 12 mastery finale combining twin counter-rotating portals (`q=2+2`), three staggered hidden-color keystones, `l3a` polyominoes, and cross-board sequential gates where every color starts opposite its exit.
- **Decisions:**
  - **Opening:** Zero immediate exits. `red` starts on the left/bottom while the open `red` gate is on `right (lo=2..4)`. Three interior pillars (`[3,2]`, `[2,5]`, `[4,5]`) split the board into four tight quadrants.
  - **Middle:** Uncovering `sp1` (`[5,2]`) and `sp2` (`[2,5]`) spawns `green` and `yellow` into opposite quadrants while `b_hid` reveals on `red` completion and `r_hid` / `y_hid` reveal in later stages.
  - **Endgame:** `yellow` (`left`) and `blue` (`top`) must untangle around `[3,2]` with an `l3a` piece and axis-locked bars.
- **Why an Easy-Looking Move Fails:** Clearing the right-side pieces prematurely lets `sp1` spawn a locked `green` piece into `[5,2]`, blocking `red` pieces arriving from the left.
- **Mechanic Dependencies & Readability:** Twin portals, 3 staggered `?` blocks, `l3a` shape, `h`/`v` arrows, and 3-pillar `8x8` geometry.
- **Distinction:** Full integration of all approved mechanics with cross-board start positions.
