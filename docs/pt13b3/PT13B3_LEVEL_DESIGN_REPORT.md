# PT-13B3 Level Design Report (a11–a15)

**Branch:** `feat/pt-13b3-levels-a11-a15`  
**Worktree:** `D:\Block_Puzzle_Game_PT13B3`  
**Base Commit:** `38427b96add708584c052b02bb7c319307736d7f` (`feat/pt-13b2-levels-a26-a30`)  
**Scope:** `levels_v2/alpha30/a11.json`–`a15.json` ONLY  

---

## 1. Five-Level Design Summary (`a11`–`a15`)

| Level | Name | Dims | Playable | Voids | Occupancy | Free Cells | Pieces / Colors | Gate Sides | Design Role |
|---|---|---|---:|---:|---:|---:|---|---|---|
| **a11** | Harbor Lock | `6x6` | `34` | `2` | `0.471` | `18` | `7` / `3` | `L+R+T` | Introduction to planning (`1` counter-1 locked gate unlocked by `r1`, `5` witness steps to 1st exit) |
| **a12** | Tidepool Crossing | `6x6` | `33` | `3` | `0.485` | `17` | `7` / `3` | `B+L+R` | Interdependent pieces around central pillar (`4` witness steps to 1st exit) |
| **a13** | Beacon Channel | `7x6` | `38` | `4` | `0.526` | `18` | `8` / `4` | `B+L+R+T` | Movement ordering with 2-cell central void divider (`4` witness steps to 1st exit) |
| **a14** | Breakwater Basin | `6x7` | `38` | `4` | `0.500` | `19` | `8` / `4` | `B+B+L+T` | Progressive liberation with constrained opening (`4` witness steps to 1st exit) |
| **a15** | Seawall Nexus | `7x7` | `43` | `6` | `0.488` | `22` | `10` / `4` | `B+L+R+T` | Combined World 2 midpoint challenge (`4` witness steps to 1st exit, `35` witness steps) |

---

## 2. Structural & Mechanic Improvements

- **Zero consecutive `dims + gate_sides` repeats** across `a11`–`a15` (`6x6 L+R+T`, `6x6 B+L+R`, `7x6 B+L+R+T`, `6x7 B+B+L+T`, `7x7 B+L+R+T`).
- **Fixed-color gates only** (`0` multicolor, `0` cycling gates; `a11` preserves a readable counter-1 locked gate for `test_pt05db_responsive.gd`).
- **Zero immediate exits** (`init_exits = 0` across all 5 levels; `a14` had `1` and `a15` had `3` immediate exits before redesign).
