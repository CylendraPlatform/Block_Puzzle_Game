# PT-15D Difficulty, Dependency & Solver Report (a71–a75)

**Status:** Ready for Founder Playtesting (NOT approved; stop before a76+)  
**Branch:** `feat/pt-15d-sequential-complexity-71-75`  
**Base Commit:** `1f0cc8f3a53204e922d380901e2284eff87c3eb1` (PT-15C)  
**Campaign World:** `World 9 — Complexity Pilot (71–75)` (`ch-09-sequential-complexity`, gated behind `pt15d_review` / `gameplay/pt15d_review_enabled`)

## 1. PT-15D (`a71–a75`) vs PT-15C (`a66–a70`) Comparison

| Level | Board | Occ / Playable | Free | Pieces | Gate Order | Proven Min 1st Exit (BFS) | Witness 1st Exit | Openings (`V / PU / UNK`) | Avg Branching (250-state BFS) | Shared Staging Cells (2+ pcs) | Witness Steps |
|---|---|---:|---:|---:|---|---:|---:|---|---:|---:|---:|
| PT-15C avg (`a66–a70`) | 7x7–8x8 | 81.5% | 9.6 | 16.6 | 4 sequential | 4–5 (`>5` on `a70`) | 6–21 | 20/26 viable | — | — | 45–287 |
| **`a71` (Staging Bottleneck)** | 7x7 | 36/43 (**83.7%**) | 7 | 14 | `red -> blue -> green -> yellow` | **6** (242 states) | 7 | `7 / 0 / 0` (7 total) | **5.20** (313 disc.) | 16 | 38 (`SOLVED`) |
| **`a72` (Gatekeeper Corridor)** | 8x8 | 46/57 (**80.7%**) | 11 | 16 | `blue -> green -> yellow -> red` | **5** (813 states) | 28 | `0 / 0 / 10` (10 total) | **9.90** (580 disc.) | 48 | 231 (`UNKNOWN` A*) |
| **`a73` (Dual Pocket Lock)** | 8x8 | 48/57 (**84.2%**) | 9 | 18 | `green -> red -> yellow -> blue` | **5** (147 states) | 28 | `7 / 0 / 0` (7 total) | **5.62** (399 disc.) | 48 | 224 (`UNKNOWN` A*) |
| **`a74` (Crossroad Sequencer)** | 8x8 | 46/57 (**80.7%**) | 11 | 18 | `yellow -> red -> blue -> green` | **5** (324 states) | 19 | `0 / 0 / 6` (6 total) | **6.54** (439 disc.) | 50 | 284 (`UNKNOWN` A*) |
| **`a75` (Master Labyrinth)** | 8x8 | 48/57 (**84.2%**) | 9 | 18 | `red -> yellow -> blue -> green` | **> 7** (bound=7, 192 states) | 16 | `0 / 0 / 5` (5 total) | **5.91** (407 disc.) | **52** | 255 (`UNKNOWN` A*) |

## 2. Complexity & Dependency Analysis

- **Setup-move depth:** Every PT-15D level enforces `>= 5` proven minimum moves before the first exit (`6` on `a71`, `5` on `a72–a74`, and `> 7` on `a75` where bounded BFS to depth 7 explored 192 states with zero exits).
- **Constrained branching & shared staging:** `a71` (`5.20`), `a73` (`5.62`), and `a75` (`5.91`) have tight movement corridors around their 2–3 interior walls, forcing `48–52` board cells on `8x8` to be shared by `>= 2` pieces during the solution.
- **Search limits & honest classification:** Weighted A* (`weight=8.0, max_states=18000`) solved `a71` directly (`38` steps); `a72–a75` exceeded `18,000` A* states (`UNKNOWN` in `astar_status`) and use verified loop-compacted reverse-play witnesses (`PuzzleEngine`-validated). Opening moves on `a72`, `a74`, `a75` exceeded the `12,000`-state opening A* bound and are labeled `UNKNOWN` (never `PROVEN_UNSOLVABLE`).
- **Distinct topologies:** `a71` (`[[2,4],[4,2]]`), `a72` (`[[2,2],[4,4],[2,5]]`), `a73` (`[[2,2],[5,2],[3,5]]`), `a74` (`[[2,2],[5,5],[4,1]]`), `a75` (`[[2,3],[5,4],[6,1]]`), each with a distinct gate order.

## 3. Visual & Readability Evidence

- Comparison sheet: [PT15D_VISUAL_COMPARISON.png](screenshots/PT15D_VISUAL_COMPARISON.png) (`a70_start.png` vs `a71_start.png`..`a75_start.png`).
- Gate-unlock stage captures (`<lid>_start.png`, `stage1..3`) are stored in `docs/pt15d/screenshots/`.
