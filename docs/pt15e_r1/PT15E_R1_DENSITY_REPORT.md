# PT-15E-R1 — Board Density & Routing Revision Report (`a76–a80`, World 10)

**Branch:** `feat/pt-15e-r1-density-revision`  
**Base Commit (PT-15E):** `45bef7c5e228bf89ae763cc5040b62747f4e197d`  
**Scope:** `levels_v2/pt15e/a76.json`–`a80.json`, `data/witnesses_pt15e.json`, `data/hints_pt15e.json`, and `test/test_pt15e_campaign.gd`  

---

## 1. Before vs. After Occupancy & Piece Counts

**Occupancy Definition:** `initial_occupied_cells / playable_cells`, where `playable_cells = cols * rows - len(voids)`.

| Level | Board (Playable) | Before Occ. (Free) | After Occ. (Free) | Before Pcs (`init` / `total`) | After Pcs (`init` / `total`) | Witness Steps |
|---|---|---|---|---|---|---:|
| **a76** | `7x7` (`43`) | 34.9% (`15/43`, `28` free) | **76.7% (`33/43`, `10` free)** | `7` / `9` | **`16` / `18`** | 47 |
| **a77** | `7x7` (`43`) | 34.9% (`15/43`, `28` free) | **72.1% (`31/43`, `12` free)** | `7` / `9` | **`15` / `17`** | 28 |
| **a78** | `8x8` (`58`) | 36.2% (`21/58`, `37` free) | **65.5% (`38/58`, `20` free)** | `10` / `13` | **`18` / `21`** | 58 |
| **a79** | `8x8` (`58`) | 41.4% (`24/58`, `34` free) | **70.7% (`41/58`, `17` free)** | `11` / `14` | **`19` / `22`** | 69 |
| **a80** | `8x8` (`58`) | 39.7% (`23/58`, `35` free) | **67.2% (`39/58`, `19` free)** | `11` / `16` | **`19` / `24`** | 65 |

---

## 2. Routing, Spawner & Mechanic Interactions by Level

- **a76 (`red -> blue -> green`, `76.7%` occ, `10` free cells):**
  - Tight `10`-cell free budget forces deliberate clearing around `sp1 @(1,4)` (`sp1_1` blue `h`, `sp1_2` green `v`) and `g_green` (`bottom 1..2`, cap `1`), while `r2(v)`, `b1(h)`, and `g1(v)` restrict cross-corridor staging.
- **a77 (`blue -> red -> yellow`, `72.1%` occ, `12` free cells):**
  - `b4`, `b5`, `r3–r5`, and `y3–y5` pack the `7x7` perimeter so opening `g_blue` (`left 1..3`) requires routing around `sp1 @(4,2)` before `y2` (`hidden_color`, `l3a`) reveals at `blue` completion (`5 blue` exits) for the `bottom 3..6` finale.
- **a78 (`green -> red -> blue -> yellow`, `65.5%` occ, `20` free cells):**
  - Dual `right` gates (`red` cap `1`, `blue` cap `3`) + solid `left` backstop + two portals (`sp1 @(1,5)` q`2`, `sp2 @(4,2)` q`1`). `b2` (`hidden_color`, `axis:"h"`) reveals at `6 green` exits while `r4–r5`, `b3–b4`, and `y3–y4` sustain mid/endgame staging pressure.
- **a79 (`yellow -> red -> blue -> green`, `70.7%` occ, `17` free cells):**
  - Deep `3`-block portal `sp1 @(3,3)` (`red -> blue -> green(v)`) + dual `left` gates (`yellow` cap `3`, `red` cap `1`). `b3` and `g2` (`hidden_color`) remain neutral `?` until `5 yellow + 6 red` both complete, forcing the player to stage them around `19` initial pieces.
- **a80 (`red -> yellow -> blue -> green`, `67.2%` occ, `19` free cells):**
  - Two deep portals (`sp1 @(2,2)` q`3`, `sp2 @(4,5)` q`2`) + staggered hidden-color reveals (`y3` on `6 red`, `g3` on `6 red + 6 yellow`) + `6` axis-locked blocks (`r3(v)`, `y2(h)`, `b2(v)`, `sp1_2(v)`, `sp1_3(h)`, `sp2_1(h)`), keeping routing active through all four stages.

---

## 3. Bounded Solver Results (`PT15E_SOLVER_STATES.json`)

Under `SolverV2.solve(def, start, 400)` (`400`-state cap):
- `a76–a80`: `UNKNOWN_CAP_REACHED` (`explored=0`) — reported strictly as **UNKNOWN** (not proof of solvability, unsolvability, or difficulty).
- Complete solvability from initial state through all spawns, axis-locked slides, hidden-color reveals, and gate unlocks is verified by `PuzzleEngine` witness replay (`data/witnesses_pt15e.json`) and `HintService` (`data/hints_pt15e.json`).
