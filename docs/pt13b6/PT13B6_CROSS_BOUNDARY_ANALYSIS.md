# PT-13B6 Cross-Boundary Analysis (`a05 -> a06`, `a09 -> a10`, `a10 -> a11`)

## 1. Boundary Metrics Comparison

| Boundary / Level | Board | Occ | Free | Pieces | Colors | Gates | Init Exits | 1st Exit | Witness Steps |
|---|---|---:|---:|---:|---:|---|---:|---:|---:|
| `a05` (PT-13B5) | `6x6` | 0.353 | 22 | 5 | 4 | 4 (`B+L+R+T`) | 0 | 2 | 11 |
| `a06` (PT-13B6) | `6x6` | 0.441 | 19 | 6 | 4 | 4 (`B+L+R+T`) | 0 | 4 | 13 |
| `a09` (PT-13B6) | `7x7` | 0.432 | 25 | 8 | 4 | 4 (`B+L+R+T`) | 0 | 3 | 22 |
| `a10` (PT-13B6) | `6x6` | 0.455 | 18 | 7 | 4 | 4 (`B+L+R+T`) | 0 | 4 | 22 |
| `a11` (PT-13B3) | `6x6` | 0.471 | 18 | 7 | 3 | 3 (`L+R+T`, 1 locked) | 0 | 5 | 17 |

## 2. Boundary Assessments
- **`a05 -> a06`:** Pieces step from `5` to `6`, occupancy from `0.353` to `0.441`, `1st_exit` from `2` to `4`, and witness steps from `11` to `13`. Smooth introductory-to-strategic handoff.
- **`a09 -> a10`:** `a09` is a wider `7x7` 8-piece puzzle (`22` steps), while `a10` tightens onto a compact `6x6` board (`18` free cells, `0.455` occ, `22` steps) under the preserved `90s` Timed Challenge contract.
- **`a10 -> a11`:** `a10` (`6x6`, `18` free, `7` pieces, `0.455` occ, `22` steps) hands off cleanly to `a11` (`6x6`, `18` free, `7` pieces, `0.471` occ, `17` steps) where World 2 introduces the first counter-1 locked gate.
