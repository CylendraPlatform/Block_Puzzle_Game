# PT-13B5 Difficulty Progression (`a01`–`a15`)

**Source:** `docs/pt13b5/PT13B5_METRICS.json` and `docs/pt13a/PT13A_60_LEVEL_INVENTORY.csv`

---

## 1. Before vs. After (`a01`–`a05`)

| Level | Before Occ | After Occ | Before Free | After Free | Before Init Moves | After Init Moves | Before Init Exits | After Init Exits | Before Steps | After Steps |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **a01** | `0.160` | `0.160` | `21` | `21` | `10` | `9` | `0` | `2` | `4` | `2` |
| **a02** | `0.240` | `0.280` | `19` | `18` | `13` | `10` | `1` | `2` | `5` | `4` |
| **a03** | `0.333` | `0.333` | `16` | `16` | `13` | `14` | `0` | `0` | `10` | `8` |
| **a04** | `0.304` | `0.357` | `16` | `18` | `17` | `10` | `0` | `0` | `12` | `9` |
| **a05** | `0.343` | `0.353` | `23` | `22` | `17` | `13` | `0` | `0` | `11` | `11` |

---

## 2. Boundary Transition `a05 → a06` and Continuity Through `a15`

- **`a05 → a06`:** *(Proposed structural bridge awaiting human playtesting)* `a05` (`6x6`, `2` voids, `0.353` occ, `22` free cells, `13` initial slides, `0` init exits, `11` steps, 1st exit at step `2`) steps into unchanged `a06` (`6x6`, `2` walls, `0.382` occ, `21` free cells, `14` init moves, `0` init exits, `13` `optimality_unknown` steps, 1st exit at step `5`, introducing a 5th color/gate and square piece), while eliminating the prior `a05–a06` identical `6x6 B+L+R+R+T` duplication.
- **World 1 (`a06`–`a10`) → World 2 (`a11`–`a15`):** `a06`–`a10` remain unchanged (`0.324`–`0.500` occ, `13`–`17` steps), handing off to redesigned `a11`–`a15` (`0.471`–`0.526` occ, `17`–`35` steps).

---

## 3. Liberation Milestones (`PT13B5_METRICS.json`, `~` denotes `round(p * N)`)

| Level | Initial Free / Moves | After 1st Exit | ~25% Exited (`round(0.25*N)`) | ~50% Exited (`round(0.50*N)`) | ~75% Exited (`round(0.75*N)`) |
|---|---|---|---|---|---|
| **a01** | `21` / `9` | `23` / `7` (`1` pc) | `23` / `7` (`1` pc) | `23` / `7` (`1` pc) | `25` / `0` (`0` pcs) |
| **a02** | `18` / `10` | `20` / `8` (`2` pcs) | `20` / `8` (`2` pcs) | `22` / `6` (`1` pc) | `22` / `6` (`1` pc) |
| **a03** | `16` / `14` | `18` / `16` (`3` pcs) | `18` / `16` (`3` pcs) | `21` / `15` (`2` pcs) | `23` / `8` (`1` pc) |
| **a04** | `18` / `10` | `20` / `7` (`3` pcs) | `20` / `7` (`3` pcs) | `22` / `12` (`2` pcs) | `25` / `7` (`1` pc) |
| **a05** | `22` / `13` | `24` / `10` (`4` pcs) | `24` / `10` (`4` pcs) | `26` / `13` (`3` pcs) | `31` / `7` (`1` pc) |

*(Human difficulty and enjoyment remain hypotheses pending Founder playtesting on `Blockscapes-PT13B5.apk`.)*
