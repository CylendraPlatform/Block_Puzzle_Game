# PT-13B3 Cross-Boundary Difficulty Analysis (`a06`–`a25`)

---

## 1. World 1 End through World 3 Start (`a06`–`a25`)

| Section | Levels | Occupancy Range | Free Cells Range | Init Moves Range | Init Exits | Witness Steps Range |
|---|---|---:|---:|---:|---:|---:|
| **W1 End (Unchanged)** | `a06`–`a10` | `0.324`–`0.500` | `17`–`23` | `14`–`25` | `0`–`1` | `13`–`17` (`a10`: `16`) |
| **W2 Start (PT-13B3)** | **`a11`–`a15`** | **`0.471`–`0.526`** | **`17`–`22`** | **`11`–`17`** | **`0`** | **`17`–`35`** |
| **W2 End (Unchanged)** | `a16`–`a20` | `0.265`–`0.426` | `25`–`33` | `29`–`50` | `0`–`3` | `11`–`26` |
| **W3 Start (PT-13B1)** | `a21`–`a25` | `0.500`–`0.595` | `15`–`20` | `9`–`15` | `0` | `23`–`39` |

---

## 2. Explicit Boundary Assessments

### Boundary A: `a10 → a11`
- `a10` (`6x6`, `2` walls, `occ=0.500`, `free=17`, `init_moves=15`, `init_exits=0`, `steps=16`) transitions cleanly into `a11` (`6x6`, `2` voids, `occ=0.471`, `free=18`, `init_moves=11`, `init_exits=0`, `steps=17`) while introducing `1` locked counter gate (`r1 -> gb`).

### Boundary B: `a15 → a16` (Documented Scope Gap)
- `a15` (`7x7`, `6` voids, `occ=0.488`, `free=22`, `init_moves=17`, `init_exits=0`, `steps=35`) steps into unchanged `a16` (`7x7`, `0` voids, `occ=0.340`, `free=31`, `init_moves=50`, `init_exits=3`, `steps=19`).
- Because `a16`–`a20` are outside PT-13B3 authorized scope, `a16`–`a20` remain looser than `a11`–`a15` and `a21`–`a25`. Completing the World 2 → World 3 bridge requires a separately authorized **PT-13B4 (`a16`–`a20`)** batch.
