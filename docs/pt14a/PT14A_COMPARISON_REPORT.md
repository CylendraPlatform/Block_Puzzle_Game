# PT-14A Before / After Comparison Report

**Visual Comparison Sheet:** `docs/pt14a/screenshots/PT14A_BEFORE_AFTER_COMPARISON.png`  
**Individual Screenshots (`393x873`):** `before_<id>.png` and `after_<id>.png` in `docs/pt14a/screenshots/`.

## 1. Duplicate Group Resolution (`a31`–`a60`)

| Pilot Level | Previous Duplicate Group | Before Silhouette & Gates | After Silhouette & Gates | Status in `a31`–`a60` |
|---|---|---|---|---|
| `a37` | `['a37', 'a53']` | `7x7`, `6` voids (`[0,0],[6,0],[1,6],[5,6],[3,0],[3,2]`), 3 gates (`L+R+B`) | `7x7` stepped diagonal corners + offset pillars (`8` voids), 4 gates (`T3..4, L3..4, B1..2, R1..2`) | **UNIQUE** |
| `a39` | `['a39', 'a44', 'a54', 'a59']` | `6x8`, `6` voids (4 corners + `[2,3],[3,4]`), 4 gates (`B1..3, L2..4, R1..3, R4..6`) | `7x8` twin horizontal pillar shelves (`8` voids), 4 gates (`T2..3, L4..5, R2..3, B3..4`) | **UNIQUE** |
| `a40` | `['a40', 'a60']` | `7x7`, `13` voids (4x3-cell corners + center `[3,3]`), 4 centered gates | `8x7` twin-chamber chokepoint (`10` voids), 4 dual-side gates (`L1..2, L4..5, R1..2, R4..5`) | **UNIQUE** |
| `a45` | `['a45', 'a55']` | `7x7`, `6` voids (4 corners + `[3,3],[3,4]`), 4 centered gates | `8x8` off-center courtyard + 3-cell bastion (`9` voids), 4 offset gates (`T4..5, B2..3, L4..5, R3..4`) | **UNIQUE** |
| `a48` | `['a38', 'a48', 'a52', 'a57']` | `8x7`, `10` voids (vertical split), 4 gates (`T0..2, T5..7, B1..3, L2..4`) | `7x8` staggered T-bridge (`6` voids), 4 gates (`T1..2, T4..5, B1..2, R5..6`) | **UNIQUE** |
| `a50` | `['a50', 'a58']` | `7x7`, `6` voids (3 corners + `[3,2..4]`), 4 gates (`T1..3, T4..6, B2..4, R2..4`) | `8x8` U-shaped inner sanctuary (`12` voids), 4 asymmetric gates (`T3..4, L2..3, R4..5, B5..6`) | **UNIQUE** |

Remaining non-pilot duplicate clusters (`a44/a54/a59`, `a38/a52/a57`) are intentionally untouched pending Founder review of this 6-level pilot.
