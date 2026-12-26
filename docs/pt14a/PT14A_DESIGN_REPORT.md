# PT-14A Puzzle Board Shape Diversity Pilot — Design Report

**Branch:** `feat/pt-14a-board-shape-diversity-pilot`  
**Baseline:** `d49ba41b6a3e7779d41957bed5adfbbbffc185a5` (`feat/pt-13b6-levels-a06-a10`)  
**Scope:** Pilot redesign of 6 repeated-layout representatives (`a37`, `a39`, `a40`, `a45`, `a48`, `a50`) ONLY.

## 1. Pilot Board & Gate Architecture

| Level | Name | Board | Voids | Playable | Occ | Free | Pieces | Fixed Gates (`side:lo..hi:color`) |
|---|---|---|---:|---:|---:|---:|---:|---|
| `a37` | Dual Pocket | `7x7` | 8 (`[0,0],[0,1],[1,0],[5,6],[6,5],[6,6],[2,4],[4,2]`) | 41 | 0.537 | 19 | 10 | `top:3..4:red`, `left:3..4:green`, `bottom:1..2:blue`, `right:1..2:yellow` |
| `a39` | Relay Pillars | `7x8` | 8 (`[0,0],[6,0],[0,7],[6,7],[1,2],[2,2],[4,5],[5,5]`) | 48 | 0.500 | 24 | 11 | `top:2..3:red`, `left:4..5:yellow`, `right:2..3:green`, `bottom:3..4:blue` |
| `a40` | Citadel Gatehouse | `8x7` | 10 (`[0,0],[7,0],[0,6],[7,6],[3,0],[4,0],[3,5],[4,5],[3,6],[4,6]`) | 46 | 0.543 | 21 | 11 | `left:1..2:yellow`, `left:4..5:red`, `right:1..2:green`, `right:4..5:blue` |
| `a45` | Harmonic Bastion | `8x8` | 9 (`[0,0],[1,0],[0,1],[7,7],[2,3],[3,3],[2,4],[5,2],[5,5]`) | 55 | 0.491 | 28 | 11 | `top:4..5:red`, `bottom:2..3:blue`, `left:4..5:yellow`, `right:3..4:green` |
| `a48` | Cascade Lock | `7x8` | 6 (`[0,0],[6,7],[2,3],[3,3],[4,3],[3,4]`) | 50 | 0.460 | 27 | 11 | `top:1..2:red`, `top:4..5:green`, `bottom:1..2:blue`, `right:5..6:yellow` |
| `a50` | Observatory Crown | `8x8` | 12 (`[0,0],[7,0],[0,7],[7,7],[2,2],[5,2],[2,3],[5,3],[2,4],[3,4],[4,4],[5,4]`) | 52 | 0.442 | 29 | 11 | `top:3..4:red`, `left:2..3:yellow`, `right:4..5:green`, `bottom:5..6:blue` |

## 2. Solver, Opening Analysis & Preserved Contracts
- **Zero immediate exits:** All 6 pilot levels have `init_exits = 0` and require `2–3` moves before the first exit.
- **Opening viability (`solve_bounded(weight=3.0, max_states=15000)`):**
  - `a37`: `37` steps (`27` non-exit), `1st_exit=2`, `15/15` `VIABLE` openings.
  - `a39`: `39` steps (`28` non-exit), `1st_exit=3`, `24/24` `VIABLE` openings.
  - `a40`: `38` steps (`27` non-exit), `1st_exit=2`, `14/14` `VIABLE` openings — within preserved `move_budget: 52`.
  - `a45`: `37` steps (`26` non-exit), `1st_exit=2`, `15/15` `VIABLE` openings.
  - `a48`: `38` steps (`27` non-exit), `1st_exit=2`, `26/26` `VIABLE` openings.
  - `a50`: `36` steps (`25` non-exit), `1st_exit=3`, `29/29` `VIABLE` openings — within preserved `move_budget: 64`.
- **`BoardSkin` Polygon Safety:** `cols=8` avoids `L2` (`bad_polygons=2` at `cols=8`); all 6 pilot levels verified at `bad_polygons=0, fallback_shapes=0`.
- **Limitations:** Human difficulty/enjoyment and touch playfeel on the redesigned silhouettes remain unverified on the physical phone until Founder playtest (device installation was withheld per PT-14A authorization).
