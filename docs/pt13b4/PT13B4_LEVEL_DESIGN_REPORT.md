# PT-13B4 Level Design Report (a16–a20)

**Branch:** `feat/pt-13b4-levels-a16-a20`  
**Worktree:** `D:\Block_Puzzle_Game_PT13B4`  
**Base Commit:** `ba63297a65f736ce9d67026c98ca2ba67c444b66` (`feat/pt-13b3-levels-a11-a15`)  
**Scope:** `levels_v2/alpha30/a16.json`–`a20.json` ONLY  

---

## 1. Five-Level Design Summary (`a16`–`a20`)

| Level | Name | Dims | Playable | Voids | Occupancy | Free Cells | Pieces / Colors | Gate Sides | Design Role |
|---|---|---|---:|---:|---:|---:|---|---|---|
| **a16** | Lighthouse Pier | `6x7` | `37` | `5` | `0.486` | `19` | `9` / `4` | `B+L+R+T` | Restore strategic continuity after `a15` (`0` init exits, `3` witness steps to 1st exit) |
| **a17** | Coral Gate | `7x6` | `37` | `5` | `0.568` | `16` | `9` / `4` | `B+L+R+T` | Dependency planning (`1` counter-1 locked gate `gy` unlocked by `r1`, `6` witness steps to 1st exit) |
| **a18** | Anchor Reef | `7x7` | `41` | `8` | `0.537` | `19` | `10` / `4` | `B+B+L+R` | Controlled spatial pressure across two chambers (`5` witness steps to 1st exit) |
| **a19** | Siren Passage | `5x6` | `27` | `3` | `0.556` | `12` | `6` / `3` | `L+R+T` | Compact progressive liberation (`14`-step witness matching `move_budget: 14`) |
| **a20** | Harbor Sovereign | `6x6` | `32` | `4` | `0.562` | `14` | `8` / `4` | `B+L+R+T` | World 2 finale (`time_limit_sec: 120`, preparing for `a21` without modifying `a21`) |

---

## 2. Structural & Mechanic Improvements

- **Zero consecutive identical `dims + gate_sides` repeats** across `a16`–`a20` (`6x7`, `7x6`, `7x7`, `5x6`, `6x6` with distinct void silhouettes).
- **Fixed-color gates only** (`0` multicolor, `0` cycling gates; `a17` uses 1 counter-1 locked gate unlocked by `r1`).
- **Zero immediate exits** (`init_exits = 0` across all 5 levels; previously `a16`, `a17`, `a18` had `3`, `2`, `3` immediate exits).
