# PT-09 Puzzle Archetypes (`P09-01` – `P09-06`)

All six prototypes are stored in `levels_v2/pt09/` (`p09_01.json`–`p09_06.json`), use **0 multicolor gates** (`multicolor_gates == 0`), **0 immediate start exits**, and are accessible directly via `PT09Lab` (`scenes/PT09Lab.tscn`) without touching commercial progress or economy.

## P09-01 — Bottleneck Conflict (`p09_01.json`)
- **Shape & Gates:** `9x5` horizontal hourglass (`38` playable cells); 3 fixed-color gates (`left` red, `right` blue, `bottom` right yellow).
- **Central Problem:** Red and blue pieces must cross a 2-cell central waist in opposite directions without trapping yellow.
- **Key Decisions:** Deciding which piece yields the waist first and clearing the lower right pocket for yellow.
- **Differentiator & Discovery:** Elongated `9x5` aspect ratio with a central choke; the nearest piece (`b1`/`r1`) cannot simply rush its exit before `b2`/`r2` clear the waist.

## P09-02 — Connected Chambers (`p09_02.json`)
- **Shape & Gates:** `9x6` twin chambers (`48` playable cells) split at `x=4` by `voids` + `walls`, leaving a 2-cell bridge (`y=3..4`); 3 fixed-color gates (`top-left` red, `right` blue, `bottom-right` green).
- **Central Problem:** Transferring pieces (including the `L3b` green block `g1`) across the 2-cell bridge while allocating scarce space inside each chamber.
- **Key Decisions:** Sequencing `r1`/`b1` exits to free the left chamber before transferring `g1` across the bridge (`5` multi-move pieces).
- **Differentiator & Discovery:** Chamber-specific gate assignment forces bidirectional cross-bridge routing instead of perimeter clearing.

## P09-03 — Path Liberation (`p09_03.json`)
- **Shape & Gates:** `6x9` vertical shaft (`45` playable cells) with corner cutouts and a central pillar; 3 fixed-color gates (`top` red, `bottom` yellow, `right` green locked until `r1` exits).
- **Central Problem:** Liberating the `2x2` red block `r1` from the middle of the vertical shaft to unlock the side emerald gate.
- **Key Decisions:** Moving `y1` and `g1`/`y2` out of the upper shaft to create bypass space (`4` multi-move pieces).
- **Differentiator & Discovery:** Vertical `6x9` shaft geometry + `unlock_when` gate creates a clear two-act liberation moment.

## P09-04 — Shared Staging Space (`p09_04.json`)
- **Shape & Gates:** `8x6` compact hall (`38` playable cells) with two 1x2 staging alcoves; 3 fixed-color gates (`left` purple, `right` blue, `bottom` red).
- **Central Problem:** Several pieces compete for the two 2-cell staging pockets while routing around two staggered interior pillars.
- **Key Decisions:** Which piece occupies a pocket temporarily and when to vacate it (`17` non-exit moves across `25` steps).
- **Differentiator & Discovery:** Scarce pocket capacity creates deliberate temporary parking decisions.

## P09-05 — Asymmetric Route Planning (`p09_05.json`)
- **Shape & Gates:** `9x7` strong L-peninsula (`45` playable cells, `18` void cells removing the top-right `4x3` and bottom-left `3x2` quadrants); 3 fixed-color gates (`top` red, `right` yellow, `bottom` green).
- **Central Problem:** Rounding the inner L-corner with the `2x2` green piece `g1` while `red` and `yellow` cross in opposite directions.
- **Key Decisions:** Clearing the inner elbow before parking pieces along the lower foot.
- **Differentiator & Discovery:** True asymmetric L-silhouette where corner width dictates movement order.

## P09-06 — Multi-Stage Master Puzzle (`p09_06.json`)
- **Shape & Gates:** `7x7` Split Bastion (`42` playable cells) with central pillar `[3,3]`, crate blocker `blk1` at `[3,5]`, and `bottom` green gate locked until `r1` exits (`b1` exit removes `blk1`).
- **Central Problem:** Three-phase dependency: (1) exit `b1` at top to clear `blk1`, (2) route `r1` around `g1` to left gate to unlock `bottom`, (3) exit `g1`/`g2` through `bottom`.
- **Key Decisions:** Sequencing `g1` displacement so `r1` can escape without blocking `g2`.
- **Differentiator & Discovery:** Combines crate removal, gate unlock, and chamber transfer in a compact `16`-step puzzle.
