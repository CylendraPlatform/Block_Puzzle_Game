# PT-13B5 Level Design Report (a01–a05)

**Branch:** `feat/pt-13b5-levels-a01-a05`  
**Worktree:** `D:\Block_Puzzle_Game_PT13B5`  
**Base Commit:** `11ad76c6549f353d726a1f8f91c5dc0db499261a` (`feat/pt-13b4-levels-a16-a20`)  
**Scope:** `levels_v2/alpha30/a01.json`–`a05.json` ONLY  

---

## 1. Five-Level Design Summary (`a01`–`a05`)

| Level | Name | Dims | Playable | Voids | Occupancy | Free Cells | Pieces / Colors | Gate Sides | Onboarding Role |
|---|---|---|---:|---:|---:|---:|---|---|---|
| **a01** | First Slide | `5x5` | `25` | `0` | `0.160` | `21` | `2` / `2` | `B+R` | Immediate success (`2` immediate exits, `2`-step win) |
| **a02** | Color Match | `5x5` | `25` | `0` | `0.280` | `18` | `3` / `3` | `L+R+T` | Color & gate matching (`2` immediate exits, `4`-step win) |
| **a03** | Clear the Lane | `5x5` | `24` | `1` | `0.333` | `16` | `4` / `3` | `B+L+R` | First blocking decision (`0` init exits, `2` steps to 1st exit) |
| **a04** | Open Harbor | `6x5` | `28` | `2` | `0.357` | `18` | `4` / `4` | `B+L+R+T` | Progressive space liberation (`0` init exits, `3` steps to 1st exit) |
| **a05** | Sunlit Gate | `6x6` | `34` | `2` | `0.353` | `22` | `5` / `4` | `B+L+R+T` | Introductory mastery (`11` steps, distinct from `a06` `6x6 B+L+R+R+T`) |

---

## 2. Structural Improvements

- **Zero consecutive identical `dims + gate_sides` repeats** (`a01` `5x5 B+R`, `a02` `5x5 L+R+T`, `a03` `5x5 B+L+R`, `a04` `6x5 B+L+R+T`, `a05` `6x6 B+L+R+T` vs `a06` `6x6 B+L+R+R+T`).
- **Fixed-color gates only** (`0` multicolor, `0` cycling gates).
- **100% Viable Openings:** Every initial legal move on `a01`–`a05` remains solvable (`0` move-1 traps).
