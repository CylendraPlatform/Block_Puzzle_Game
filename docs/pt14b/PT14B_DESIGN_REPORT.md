# PT-14B Remaining Repeated Board Layouts — Design Report

**Branch:** `feat/pt-14b-remaining-board-layouts`  
**Baseline:** `14cc0043e7ecf958b54a1ae7a71707602e7e66da` (`feat/pt-14a-r1-60-level-review-build`)  
**Scope:** Redesigned the 6 remaining duplicate-layout levels (`a38`, `a44`, `a52`, `a54`, `a57`, `a59`) ONLY.

## 1. Redesigned Board & Gate Architecture

| Level | Name | Board | Voids | Playable | Occ | Free | Pieces | Fixed Gates (`side:lo..hi:color`) |
|---|---|---|---:|---:|---:|---:|---:|---|
| `a38` | Twin Vaults | `7x7` | 4 (`[0,6],[6,0],[2,2],[4,4]`) | 45 | 0.422 | 26 | 11 | `top:1..2:red`, `right:3..4:yellow`, `bottom:4..5:blue`, `left:2..3:green` |
| `a44` | Relay Corridor | `7x8` | 8 (`[0,0],[6,0],[3,1],[3,2],[3,5],[3,6],[0,7],[6,7]`) | 48 | 0.479 | 25 | 12 | `left:1..2:yellow`, `left:5..6:blue`, `right:2..3:red`, `top:4..5:green` |
| `a52` | Chamber Nexus | `8x7` | 8 (`[0,0],[1,0],[6,6],[7,6],[3,2],[4,2],[3,3],[4,3]`) | 48 | 0.438 | 27 | 12 | `top:4..5:red`, `right:2..3:green`, `bottom:1..2:blue`, `left:3..4:yellow` |
| `a54` | Order Gatehouse | `6x7` | 6 (`[0,0],[5,0],[0,6],[5,6],[2,2],[2,4]`) | 36 | 0.472 | 19 | 10 | `top:2..3:red`, `bottom:2..3:blue`, `left:1..2:yellow`, `right:4..5:green` |
| `a57` | Nexus Bridge | `8x8` | 10 (`[0,0],[7,0],[0,7],[7,7],[2,1],[5,1],[2,6],[5,6],[3,3],[4,4]`) | 54 | 0.407 | 32 | 11 | `top:3..4:red`, `bottom:3..4:blue`, `left:1..2:yellow`, `right:5..6:green` |
| `a59` | Relay Gauntlet | `7x7` | 8 (`[0,0],[6,0],[0,6],[6,6],[2,1],[5,2],[1,4],[4,5]`) | 41 | 0.537 | 19 | 11 | `top:3..4:red`, `right:3..4:green`, `bottom:2..3:blue`, `left:2..3:yellow` |

## 2. Density Tradeoff & Solver Indicators
*Note:* These metrics are design indicators, not proof of human fun or difficulty.
- **Density reduction explanation:** Prior `PT-08` levels packed `17–21` mostly `1x1`/`2`-cell pieces (`0.848–0.881` occupancy). Under PT-14B's interior void geometries and bounded solver budget (`solve_bounded(weight=3.0, max_states=4000)` for generation, `150000` for final witness), random-placement search with `>= 0.56` occupancy hit state-space exhaustion on `a38`/`a57` (`67–208` tries in `60s`), so piece counts were tuned to `10–12` pieces (`occ=0.407–0.537`, `35–40` witness steps, `0` immediate exits, `2–4` steps to 1st exit).
- **Opening viability (`solve_bounded(weight=3.0, max_states=15000)`):**
  - `a38`: `35` steps (`24` non-exit), `1st_exit=3`, `30/30` `VIABLE` openings.
  - `a44`: `39` steps (`27` non-exit), `1st_exit=3`, `29/29` `VIABLE` openings.
  - `a52`: `38` steps (`26` non-exit), `1st_exit=3`, `30/30` `VIABLE` openings.
  - `a54`: `37` steps (`27` non-exit), `1st_exit=4`, `19/19` `VIABLE` openings.
  - `a57`: `37` steps (`26` non-exit), `1st_exit=2`, `29/29` `VIABLE` openings.
  - `a59`: `40` steps (`29` non-exit), `1st_exit=3`, `12/12` `VIABLE` openings.
- **`BoardSkin` Polygon Safety:** `cols=8` avoids `L2`; all 6 levels verified at `bad_polygons=0, fallback_shapes=0`.
