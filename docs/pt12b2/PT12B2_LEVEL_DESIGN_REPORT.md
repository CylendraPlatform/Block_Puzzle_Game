# PT-12B2 — Level Design Report (Levels `a36`–`a40`)

**Base Commit:** `a87621a613140c445203e69d14fa534272e62cc3` (`feat/pt-12b1-levels-a31-a35`)  
**Branch:** `feat/pt-12b2-levels-a36-a40`  
**Scope:** Levels `a36`–`a40` only (`a01`–`a35` and `a41`–`a60` preserved untouched)

---

## 1. Design Progression (`a36`–`a40`)

Each level uses **fixed-color gates only** (`0` multicolor gates, `0` cycling gates) and has a distinct grid dimension and gate-side topology relative to its neighbors (`a35` through `a41`):

| Level | Name | Dims | Playable | Voids / Walls | Fixed Gate Topology | Primary Design Objective |
|---|---|---|---:|---|---|---|
| `a36` | Crossroad Alcove | `8x6` | 42 | 6 voids, 0 walls | `B+L+T` (Blue, Yellow, Red) | Apply earlier opening dependencies in a new geometry |
| `a37` | Dual Pocket | `7x7` | 43 | 6 voids, 0 walls | `B+L+R` (Blue, Green, Red) | Introduce interacting staging constraints |
| `a38` | Twin Vaults | `8x7` | 46 | 10 voids, 0 walls | `B+L+T+T` (Blue, Green, Red, Yellow) | Combine chambers with consequential exit ordering |
| `a39` | Relay Pillars | `6x8` | 42 | 6 voids, 0 walls | `B+L+R+R` (Blue, Yellow, Red, Green) | Multi-piece coordination and temporary displacement |
| `a40` | Citadel Gatehouse | `7x7` | 36 | 13 voids, 0 walls | `B+L+R+T` (Blue, Yellow, Green, Red) | World 4 mastery challenge (`<= 52` move budget) |

---

## 2. Before / After Comparison (`a36`–`a40`)

| Level | Before Dims | After Dims | Before Gate Sides | After Gate Sides | Before Multicolor | After Multicolor | Before Occ | After Occ |
|---|---|---|---|---|---:|---:|---:|---:|
| `a36` | `7x7` | **`8x6`** | `B+L+R+T` | **`B+L+T`** | 1 | **0** | 0.641 | **0.833** |
| `a37` | `8x7` | **`7x7`** | `B+L+R+T` | **`B+L+R`** | 1 | **0** | 0.628 | **0.837** |
| `a38` | `7x7` | **`8x7`** | `B+L+R+T` | **`B+L+T+T`** | 1 | **0** | 0.615 | **0.848** |
| `a39` | `7x7` | **`6x8`** | `B+L+R+T` | **`B+L+R+R`** | 1 | **0** | 0.625 | **0.857** |
| `a40` | `7x7` | **`7x7` (Octagonal)** | `B+L+R+T` | `B+L+R+T` (Fixed) | 1 | **0** | 0.611 | **0.861** |

- **Continuity (`a35 -> a36` and `a40 -> a41`):** `a35` (`7x7 B+R+R+T`) transitions cleanly into `a36` (`8x6 B+L+T`), and `a40` (`7x7` octagonal `B+L+R+T` fixed-gate finale) hands off cleanly to untouched `a41` (`8x7`).
