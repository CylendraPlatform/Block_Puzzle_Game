# PT-10 Difficulty Comparison (PT-09 vs. PT-10)

All metrics are read directly from `data/pt09_prototype_metrics.json` and `data/pt10_prototype_metrics.json`. Witness lengths are bounded A* witnesses (`BOUNDED_WITNESS_OPTIMALITY_UNKNOWN`), not proven global optima.

## 1. PT-10 Metrics (`P10-A` – `P10-D`)
| ID | Grid | Occ | Free | Init Moves | Movable Pieces | 1-Move Exits | Steps | Non-Exit | Multi-Move | Avg Branch | Dead-End Sample |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `p10_a` | 6x5 | 0.923 | 2 | 3 | 3 / 14 | 0 | 33 | 19 | 6 | 12.4 | 1.00 |
| `p10_b` | 9x6 | 0.682 | 14 | 17 | 9 / 16 | 0 | 43 | 27 | 6 | 19.3 | 1.00 |
| `p10_c` | 7x6 | 0.444 | 20 | 21 | 8 / 8 | 2 | 26 | 18 | 5 | 17.5 | 1.00 |
| `p10_d` | 8x7 | 0.630 | 17 | 18 | 11 / 15 | 0 | 49 | 34 | 11 | 17.6 | 1.00 |

## 2. Delta vs. PT-09 (`p09_01` – `p09_06`)
- **Occupancy:** PT-09 ranged `0.312–0.378` (`24–33` free cells); PT-10 raises `P10-A` to **`0.923` (`2` free cells)**, `P10-B` to **`0.682`**, and `P10-D` to **`0.630`**.
- **Opening Freedom:** `P10-A` restricts Turn 0 to **`3` legal moves** (`3/14` movable pieces) vs. `18–32` legal moves in PT-09.
- **1-Move Exits:** `P10-A`, `P10-B`, and `P10-D` all have **`0` 1-move exits** (vs. `1–4` in every PT-09 prototype).
- **Solution Depth & Dead Ends:** Mean steps rose from `19.2` (PT-09) to **`37.8`** (PT-10); sampled dead-end rate rose from `0.00–0.11` (PT-09) to **`1.00`** across all four PT-10 prototypes.

*Human perceived difficulty and enjoyment remain PENDING Founder playtesting (Section 17).*
