# PT-09 Prototype Comparison & Metrics

All metrics below are measured directly from `data/pt09_prototype_metrics.json` and `data/witnesses_pt09.json`. Witness lengths are bounded A* witnesses (`BOUNDED_WITNESS_OPTIMALITY_UNKNOWN`), not proven global optima.

## 1. PT-09 Prototype Metrics (`p09_01` – `p09_06`)
| ID | Archetype | Grid | Playable | Occ | Free | Steps | Non-Exit | Multi-Move | Avg Branch | Decision Pts | Dead-End Sample | Explored | Gates | Multicolor Gates |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `p09_01` | Bottleneck Conflict | 9x5 | 38 | 0.368 | 24 | 15 | 7 | 1 | 21.3 | 13 | 0.00 | 68 | 3 | 0 |
| `p09_02` | Connected Chambers | 9x6 | 48 | 0.312 | 33 | 22 | 14 | 5 | 25.0 | 20 | 0.00 | 1448 | 3 | 0 |
| `p09_03` | Path Liberation | 6x9 | 45 | 0.378 | 28 | 18 | 10 | 4 | 18.8 | 16 | 0.00 | 351 | 3 | 0 |
| `p09_04` | Shared Staging Space | 8x6 | 38 | 0.368 | 24 | 25 | 17 | 4 | 15.8 | 23 | 0.11 | 1190 | 3 | 0 |
| `p09_05` | Asymmetric Route | 9x7 | 45 | 0.378 | 28 | 19 | 11 | 3 | 20.4 | 17 | 0.11 | 296 | 3 | 0 |
| `p09_06` | Multi-Stage Master | 7x7 | 42 | 0.333 | 28 | 16 | 10 | 3 | 16.4 | 14 | 0.00 | 560 | 3 | 0 |

## 2. Structural Diversity & Contrast vs. PT-08
- **Max pairwise fingerprint Jaccard across `P09-01`..`P09-06`:** `0.714`.
- **Gate Topology:** PT-08 averaged ~4 gates with automatic multicolor gates on most levels; PT-09 uses **3 fixed-color gates** on every prototype (`0` multicolor gates, `0` cycling gates).
- **Board Geometry:** PT-08 used `7x7`–`8x8` near-squares; PT-09 spans `9x5`, `9x6`, `6x9`, `8x6`, `9x7` L-peninsula, and `7x7` Split Bastion.
- **Clutter Reduction:** PT-09 keeps occupancy readable (`0.312–0.378`) so difficulty comes from structural routing, bottlenecks, and unlock/crate dependencies rather than dense shuffling.

*Human enjoyment and perceived difficulty ratings remain PENDING Founder playtesting (Gate 6).*
