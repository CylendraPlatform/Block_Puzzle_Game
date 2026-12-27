# PT-15A Difficulty Progression & Opening Analysis (`a61`–`a65`)

*Note:* Solver and density metrics below are design indicators, not proof of human fun or perceived difficulty.

## 1. Difficulty Ramp (`PT15A_METRICS.json`)

| Level | Board | Occ | Free | Pieces | Init Slides (`init_exits=0`) | 1st Exit Step | Witness Steps | Non-Exit Moves | Opening Classification (`V / U / ?`) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| `a61` | `7x7` | 0.651 | 15 | 13 | 13 | 4 | 48 | 35 | `13 / 0 / 0` (`100% VIABLE`) |
| `a62` | `7x8` | 0.660 | 17 | 14 | 11 | 4 | 48 | 34 | `11 / 0 / 0` (`100% VIABLE`) |
| `a63` | `8x7` | 0.560 | 22 | 14 | 16 | 4 | 38 | 24 | `16 / 0 / 0` (`100% VIABLE`) |
| `a64` | `8x8` | 0.561 | 25 | 15 | 23 | 3 | 45 | 30 | `23 / 0 / 0` (`100% VIABLE`) |
| `a65` | `8x8` | 0.625 | 21 | 16 | 19 | 3 | 54 | 38 | `17 / 0 / 2` (`17 VIABLE`, `2 UNKNOWN`) |

## 2. Search Limits & Notes
- Compared to PT-14B (`0.407–0.537` occ, `10–12` pieces), PT-15A raises density to `0.560–0.660` occ and `13–16` pieces, with `3–4` steps before the first exit and `0` immediate exits.
- On `a65` (`16` pieces, `8x8`), 2 of `19` initial slide moves did not finish within `solve_bounded(weight=3.5, max_states=15000)` and are classified honestly as `UNKNOWN` (not proven unsolvable), while `17` openings are verified `VIABLE` and the main witness solves in `54` steps (`<= 76` `move_budget`).
