# PT-11 Difficulty Curves (`P11-A` & `P11-B`)

Measured at all 6 required checkpoints from `data/pt11_analysis.json`.

## 1. `P11-A` — Opening Lock (`6x5`, 13 pieces, 26 playable)
| Checkpoint | Step | Exited | Remaining | Free Cells | Legal Actions | Movable Pieces | Remaining Steps |
|---|---:|---:|---:|---:|---:|---:|---:|
| `0_initial` | 0 | 0 | 13 | 3 | 6 | 3 | 44 |
| `1_before_1st_exit` | 5 | 0 | 13 | 3 | 7 | 4 | 39 |
| `2_after_1st_exit` | 6 | 1 | 12 | 4 | 5 | 5 | 38 |
| `3_25pct_removed` | 14 | 3 | 10 | 7 | 13 | 7 | 30 |
| `4_50pct_removed` | 21 | 6 | 7 | 12 | 14 | 5 | 23 |
| `5_75pct_removed` | 37 | 10 | 3 | 19 | 14 | 3 | 7 |

## 2. `P11-B` — Cascading Liberation (`8x6`, 15 pieces, 39 playable)
| Checkpoint | Step | Exited | Remaining | Free Cells | Legal Actions | Movable Pieces | Remaining Steps |
|---|---:|---:|---:|---:|---:|---:|---:|
| `0_initial` | 0 | 0 | 15 | 10 | 9 | 8 | 45 |
| `1_before_1st_exit` | 3 | 0 | 15 | 10 | 11 | 8 | 42 |
| `2_after_1st_exit` | 4 | 1 | 14 | 12 | 12 | 8 | 41 |
| `3_25pct_removed` | 14 | 4 | 11 | 18 | 16 | 8 | 31 |
| `4_50pct_removed` | 26 | 8 | 7 | 24 | 15 | 6 | 19 |
| `5_75pct_removed` | 36 | 11 | 4 | 30 | 13 | 4 | 9 |

## 3. Curve Assessment
Both prototypes confirm progressive space liberation: `free_cells` grows monotonically (`3 -> 19` on `P11-A`, `10 -> 30` on `P11-B`), while remaining pieces and remaining steps drop steadily after the 25% milestone. *(Note: `500`-state unweighted BFS dead-end sampling is omitted from claims as too shallow for 20–40 step remaining boards; human difficulty curve perception remains PENDING Founder playtesting.)*
