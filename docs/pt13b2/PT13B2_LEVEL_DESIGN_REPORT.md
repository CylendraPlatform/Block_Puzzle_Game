# PT-13B2 Level Design Report (a26–a30)

**Branch:** `feat/pt-13b2-levels-a26-a30`  
**Worktree:** `D:\Block_Puzzle_Game_PT13B2`  
**Base Commit:** `21562131a729ad3f927d2b54dabadd66a4f2692e` (`feat/pt-13b1-levels-a21-a25`)  
**Scope:** `levels_v2/alpha30/a26.json`–`a30.json` ONLY  

---

## 1. Five-Level Design Summary (`a26`–`a30`)

| Level | Name | Dims | Playable | Voids | Occupancy | Free Cells | Pieces / Colors | Gate Sides | Design Role |
|---|---|---|---:|---:|---:|---:|---|---|---|
| **a26** | Astrolabe Ring | `6x7` | `38` | `4` | `0.632` | `14` | `11` / `4` | `B+L+R+T` | Controlled transition from `a25` with tighter interior pillars |
| **a27** | Polaris Lock | `7x6` | `36` | `6` | `0.639` | `13` | `11` / `4` | `B+L+T+T` | Interdependent piece-exit gate unlocks (`r2 -> gb`, `g2 -> gy`) |
| **a28** | Celestial Prism | `6x6` | `32` | `4` | `0.719` | `9` | `10` / `3` | `L+R+T` | Strategic opening (`11` witness steps / `9` earliest BFS steps to 1st exit, `7/7` viable openings) |
| **a29** | Horizon Vault | `7x7` | `40` | `9` | `0.675` | `13` | `12` / `4` | `B+L+R+T` | Two-chamber multi-region coordination & temporary displacement |
| **a30** | Observatory Core | `6x6` | `31` | `5` | `0.774` | `7` | `11` / `3` | `B+L+R` | World 3 finale (`36` steps within `move_budget: 42`, preparing for `a31`) |

---

## 2. Structural & Mechanic Improvements

- **Zero consecutive `dims + gate_sides` repeats** across `a26`–`a30` (`6x7`, `7x6`, `6x6`, `7x7`, `6x6` with distinct void silhouettes and gate topologies).
- **Fixed-color gates only** (`0` multicolor, `0` cycling gates; `a27` uses 2 counter-1 locked gates unlocked by `r2` and `g2` exits, reinforcing interdependent access and preserving `test_pt05db_responsive.gd` multi-condition coverage).
- **Zero immediate exits** across all 5 levels (`4`–`11` steps to first exit).
