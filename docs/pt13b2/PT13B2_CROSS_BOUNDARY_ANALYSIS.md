# PT-13B2 Cross-Boundary Difficulty Analysis (`a21`–`a35`)

---

## 1. Full Bridge Comparison (`a21`–`a33`, W3 Bridge into W4 Opening)

| Level | Batch / World | Dims / Voids | Occupancy | Free Cells | Init Moves | Init Exits | 1st Exit Step | Witness Steps |
|---|---|---|---:|---:|---:|---:|---:|---:|
| `a21` | PT-13B1 (W3) | `6x6` / `4` | `0.500` | `16` | `10` | `0` | `5` | `23` |
| `a22` | PT-13B1 (W3) | `7x6` / `5` | `0.514` | `18` | `11` | `0` | `4` | `24` |
| `a23` | PT-13B1 (W3) | `6x7` / `5` | `0.595` | `15` | `9` | `0` | `4` | `34` |
| `a24` | PT-13B1 (W3) | `7x7` / `7` | `0.524` | `20` | `15` | `0` | `3` | `39` |
| **`a25`** | **PT-13B1 (W3)** | `7x7` / `6` | **`0.558`** | **`19`** | **`15`** | `0` | `3` | **`38`** |
| **`a26`** | **PT-13B2 (W3)** | `6x7` / `4` | **`0.632`** | **`14`** | **`9`** | `0` | `4` | **`37`** |
| `a27` | PT-13B2 (W3) | `7x6` / `6` | `0.639` | `13` | `15` | `0` | `5` | `37` |
| `a28` | PT-13B2 (W3) | `6x6` / `4` | `0.719` | `9` | `7` | `0` | `11` | `34` |
| `a29` | PT-13B2 (W3) | `7x7` / `9` | `0.675` | `13` | `8` | `0` | `6` | `39` |
| **`a30`** | **PT-13B2 (W3)** | `6x6` / `5` | **`0.774`** | **`7`** | **`5`** | `0` | `7` | **`36`** |
| **`a31`** | **PT-12B1 (W4)** | `6x6` / `6` | **`0.793`** | **`6`** | **`5`** | `0` | — | **`31`** |
| `a32` | PT-12B1 (W4) | `7x6` / `6` | `0.800` | `7` | `12` | `0` | — | `38` |
| `a33` | PT-12B1 (W4) | `7x7` / `7` | `0.805` | `8` | `8` | `0` | — | `41` |

---

## 2. Explicit Transition Evaluations

### Transition A: `a25 → a26`
- **Metrics:** Occupancy steps from `0.558` (`a25`) to `0.632` (`a26`, `+0.074`), free cells narrow from `19` to `14` (`-5`), initial legal moves narrow from `15` to `9`, and witness length remains steady (`38 → 37` steps).
- **Assessment:** Smooth step up in spatial tightness without a witness-length or mechanic shock.

### Transition B: `a30 → a31`
- **Metrics:** Occupancy steps from `0.774` (`a30`) to `0.793` (`a31`, `+0.019`), free cells move from `7` to `6` (`-1`), initial legal moves match (`5 → 5`), and both use `6x6` irregular void geometry with `0` immediate exits (`36 → 31` steps).
- **Challenge Budget:** `a30`'s `36`-step witness fits comfortably inside its `campaign_catalog.gd` `move_budget: 42` (`time_limit_sec: 150, hard_fail: false`).
- **Intentional Pacing Variation (`a28 → a29 → a30`):** `a29` (`0.675` occ, `13` free cells, two-chamber `7x7`) acts as an intentional spatial-width breather between tight `a28` (`0.719`, `9` free) and the `a30` finale (`0.774`, `7` free).
- **Caveat:** Smoothness of solver metrics is structural evidence; actual human difficulty smoothness remains a hypothesis pending Founder playtesting.
