# PT-13B1 Level Design Report (a21–a25)

**Branch:** `feat/pt-13b1-levels-a21-a25`  
**Worktree:** `D:\Block_Puzzle_Game_PT13B1`  
**Base Commit:** `cfda96fff24cf2988156a8af05e40ab754f1f7ae` (`feat/pt-12b6-levels-a56-a60`)  
**Scope:** `levels_v2/alpha30/a21.json`–`a25.json` ONLY  

---

## 1. Design Summary (`a21`–`a25`)

| Level | Name | Dims | Playable | Voids | Occupancy | Free Cells | Pieces / Colors | Gate Sides | Design Role |
|---|---|---|---:|---:|---:|---:|---|---|---|
| **a21** | Meridian Gate | `6x6` | `32` | `4` | `0.500` | `16` | `8` / `3` | `L+R+T` | Spatial constraints with readable opening (`5` steps to 1st exit) |
| **a22** | Starlight Vault | `7x6` | `37` | `5` | `0.514` | `18` | `9` / `4` | `B+L+R+T` | Piece dependencies with central vertical pillar (`4` steps to 1st exit) |
| **a23** | Relay Tower | `6x7` | `37` | `5` | `0.595` | `15` | `10` / `4` | `B+B+L+T` | Strategic ordering around central horizontal bar (`4` steps to 1st exit) |
| **a24** | Eclipse Corridor | `7x7` | `42` | `7` | `0.524` | `20` | `11` / `4` | `B+L+R+T` | Two-chamber progressive liberation (`3` steps to 1st exit) |
| **a25** | Zenith Terrace | `7x7` | `43` | `6` | `0.558` | `19` | `11` / `4` | `B+L+R+T` | Combined irregular-terrace challenge (`3` steps to 1st exit) |

---

## 2. Structural & Mechanic Improvements Over PT-13A Baseline

1. **Eliminated Consecutive Structural Duplicates in `a21`–`a25`:**
   - PT-13A flagged `a22–a23` and `a23–a24` as consecutive `7x7 B+B+L+R+T` duplicates.
   - PT-13B1 uses five distinct void silhouettes and gate coordinate/color layouts (`6x6`, `7x6`, `6x7`, `7x7` split-chamber, `7x7` terrace). Note: `a24` and `a25` share `7x7` dimensions and `B+L+R+T` side counts, while differing in internal void geometry (`7` vs `6` voids) and gate positions/color assignments.
2. **Fixed-Color Gates Only:**
   - Removed multicolor/cycling gate reliance from `a25` (`0` multicolor gates, `0` cycling gates across `a21`–`a25`).
3. **Zero Immediate Exits:**
   - Every level (`a21`–`a25`) has `init_exits = 0`, requiring `3`–`5` moves before the first piece exits.
