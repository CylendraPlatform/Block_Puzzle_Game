# PT-13B4 Cross-Boundary Difficulty Analysis (`a10`–`a25`)

---

## 1. Full World 2 → World 3 Comparison (`a10`–`a25`)

| Level | Batch / World | Dims / Voids | Occupancy | Free Cells | Init Moves | Init Exits | Witness 1st Exit | Witness Steps |
|---|---|---|---:|---:|---:|---:|---:|---:|
| `a10` | W1 End | `6x6` / `0` (`2` walls) | `0.500` | `17` | `15` | `0` | — | `16` |
| `a11` | PT-13B3 (W2) | `6x6` / `2` | `0.471` | `18` | `11` | `0` | `5` | `17` |
| `a12` | PT-13B3 (W2) | `6x6` / `3` | `0.485` | `17` | `14` | `0` | `4` | `24` |
| `a13` | PT-13B3 (W2) | `7x6` / `4` | `0.526` | `18` | `15` | `0` | `4` | `25` |
| `a14` | PT-13B3 (W2) | `6x7` / `4` | `0.500` | `19` | `15` | `0` | `4` | `25` |
| **`a15`** | **PT-13B3 (W2)** | `7x7` / `6` | **`0.488`** | **`22`** | **`17`** | `0` | `4` | **`35`** |
| **`a16`** | **PT-13B4 (W2)** | `6x7` / `5` | **`0.486`** | **`19`** | **`10`** | `0` | `3` | **`29`** |
| `a17` | PT-13B4 (W2) | `7x6` / `5` | `0.568` | `16` | `7` | `0` | `6` | `32` |
| `a18` | PT-13B4 (W2) | `7x7` / `8` | `0.537` | `19` | `13` | `0` | `5` | `28` |
| **`a19`** | **PT-13B4 (W2)** | `5x6` / `3` | **`0.556`** | **`12`** | **`9`** | `0` | `2` | **`14`** |
| **`a20`** | **PT-13B4 (W2)** | `6x6` / `4` | **`0.562`** | **`14`** | **`14`** | `0` | `4` | **`29`** |
| **`a21`** | **PT-13B1 (W3)** | `6x6` / `4` | **`0.500`** | **`16`** | **`10`** | `0` | `5` | **`23`** |
| `a22` | PT-13B1 (W3) | `7x6` / `5` | `0.514` | `18` | `11` | `0` | `4` | `24` |
| `a23` | PT-13B1 (W3) | `6x7` / `5` | `0.595` | `15` | `9` | `0` | `4` | `34` |
| `a24` | PT-13B1 (W3) | `7x7` / `7` | `0.524` | `20` | `15` | `0` | `3` | `39` |
| `a25` | PT-13B1 (W3) | `7x7` / `6` | `0.558` | `19` | `15` | `0` | `3` | `38` |

---

## 2. Explicit Boundary Assessments

- **`a15 → a16`:** Eliminated the previous `0.488 → 0.340` drop and `3` immediate exits; `a16` continues at `0.486` occupancy, `19` free cells, `10` initial legal moves, and `0` immediate exits.
- **`a19 → a20`:** *(INFERRED / pending Founder human playtesting)* `a19` (`5x6`, `14` steps matching `move_budget: 14`) provides a compact tactical breather before `a20` (`6x6`, `0.562` occ, `29` steps, `time_limit_sec: 120`).
- **`a20 → a21`:** *(INFERRED / pending Founder human playtesting)* `a20` (`6x6`, `4` voids, `0.562` occ, `14` free, `29` steps) transitions smoothly in solver metrics to `a21` (`6x6`, `4` voids, `0.500` occ, `16` free, `23` steps), completing the World 2 → World 3 → World 4 structural bridge.
