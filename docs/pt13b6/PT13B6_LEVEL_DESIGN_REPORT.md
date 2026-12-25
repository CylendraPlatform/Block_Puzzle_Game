# PT-13B6 Level Design Report (`a06`–`a10` — World 1 Completion)

**Branch:** `feat/pt-13b6-levels-a06-a10`  
**Base Commit (PT-13B5 Closeout):** `b2fc2a566778aa78a3d3d42f992dffadf402937c`  
**Authorized Scope:** `levels_v2/alpha30/a06.json`–`a10.json` ONLY (+ `data/witnesses_alpha30.json` & `data/hints_alpha30.json` entries for `a06`–`a10`, `tools/verify_pt13b6.gd`, and `docs/pt13b6/`).

## 1. Design Arc & Structural Diversity

| Level | Name | Board | Voids | Playable | Pieces | Colors | Gates (Fixed) | Concept |
|---|---|---|---|---|---|---|---|---|
| `a06` | Harbor Crossing | `6x6` | 2 (`[0,0],[5,5]`) | 34 | 6 | 4 | 4 (`B+L+R+T`) | First Strategic Challenge |
| `a07` | Tide Gate | `7x6` | 3 (`[0,0],[6,0],[3,3]`) | 39 | 7 | 4 | 4 (`B+L+R+T`) | Movement Ordering |
| `a08` | Breakwater | `6x7` | 4 (`[0,0],[5,0],[2,3],[3,3]`) | 38 | 7 | 4 | 4 (`B+L+R+T`) | Spatial Constraints (2-cell divider) |
| `a09` | Channel Lock | `7x7` | 5 (`[0,0],[6,0],[0,6],[6,6],[3,3]`) | 44 | 8 | 4 | 4 (`B+L+R+T`) | Combined Dependencies |
| `a10` | Seawall Finale | `6x6` | 3 (`[0,5],[5,0],[2,2]`) | 33 | 7 | 4 | 4 (`B+L+R+T`) | World 1 Finale (90s Timed Challenge) |

## 2. Preserved Contracts
- **`a10` Challenge Contract:** `scripts/core/campaign_catalog.gd` entry `10: {"time_limit_sec": 90, "hard_fail": false, "mandatory": true}` is preserved unmodified. On-device verification confirms `Level 10 · Timed Challenge` with `01:30` timer pill and `+15s (0)` / `Freeze (0)` boosters.
- **No `L4` Shapes:** All 5 levels use `1x1`, `2h`, `2v`, `L1`, `L2`, `L3` only, avoiding the `BoardSkin` `L4` polygon bug (`bad_polygons=0, fallback_shapes=0`).
- **Fixed-Color Gates:** All 5 levels use 4 fixed-color gates (no multicolor or cycling gates).
