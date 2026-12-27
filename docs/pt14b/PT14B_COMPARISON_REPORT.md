# PT-14B Before / After & Uniqueness Comparison Report

**Visual Comparison Sheet:** `docs/pt14b/screenshots/PT14B_BEFORE_AFTER_COMPARISON.png`  
**Individual Screenshots (`393x873`):** `before_<id>.png` and `after_<id>.png` in `docs/pt14b/screenshots/`.

## 1. Exact Uniqueness Across `a31`–`a60`
All 30 levels (`a31`–`a60`) now have **30 distinct `(cols, rows, voids, walls, gates)` signatures** (`0` exact duplicate groups remaining).

| Level | Prior Duplicate Group | Before (`cols x rows`, voids, occ, pieces) | After (`cols x rows`, voids, occ, pieces) | Status in `a31`–`a60` |
|---|---|---|---|---|
| `a38` | `['a38', 'a52', 'a57']` | `8x7`, 10 voids, `0.848`, 18p | `7x7` diagonal twin vaults (`4` voids), `0.422`, 11p | **UNIQUE** |
| `a44` | `['a44', 'a54', 'a59']` | `6x8`, 6 voids, `0.857`, 17p | `7x8` H-corridor (`8` voids), `0.479`, 12p | **UNIQUE** |
| `a52` | `['a38', 'a52', 'a57']` | `8x7`, 10 voids, `0.848`, 17p | `8x7` offset central monolith (`8` voids), `0.438`, 12p | **UNIQUE** |
| `a54` | `['a44', 'a54', 'a59']` | `6x8`, 6 voids, `0.881`, 21p | `6x7` twin-notch bottleneck (`6` voids), `0.472`, 10p | **UNIQUE** |
| `a57` | `['a38', 'a52', 'a57']` | `8x7`, 10 voids, `0.848`, 18p | `8x8` twin-wing cross-bridge (`10` voids), `0.407`, 11p | **UNIQUE** |
| `a59` | `['a44', 'a54', 'a59']` | `6x8`, 6 voids, `0.881`, 18p | `7x7` spiral-pinwheel pockets (`8` voids), `0.537`, 11p | **UNIQUE** |

## 2. Near-Duplicate Audit (`void_jaccard >= 0.40` or `same_gates`)
- `a59` vs `a42` (`7x7`): `void_jaccard=0.40`, `same_gates=False` (shares only the 4 outer corner voids `[0,0],[6,0],[0,6],[6,6]`; interior voids and gates differ).
- `a59` vs `a55` (`7x7`): `void_jaccard=0.40`, `same_gates=False` (shares only the 4 outer corner voids; interior voids and gates differ).
- All other pairs involving `a38, a44, a52, a54, a57, a59` have `void_jaccard < 0.40` and `same_gates=False`.
