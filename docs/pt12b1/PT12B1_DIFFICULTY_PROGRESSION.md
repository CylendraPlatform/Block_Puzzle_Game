# PT-12B1 — Difficulty Progression (`a31`–`a35`)

---

## 1. Measured Progression Metrics

| Level | Playable | Occupied | Occupancy | Free Cells | Pieces | Init Moves | Init Exits | 1-Move Exits | Min Steps to 1st Exit | Viable / Dead Openings | Witness Steps | Non-Exit Moves |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|
| `a31` | 29 | 23 | **0.793** | 6 | 11 | 5 | 0 | 0 | **3** | 1 / 4 | 31 | 20 |
| `a32` | 35 | 28 | **0.800** | 7 | 14 | 12 | 0 | 0 | **2** | 1 / 11 | 38 | 24 |
| `a33` | 41 | 33 | **0.805** | 8 | 16 | 8 | 0 | 0 | **2** | 1 / 7 | 41 | 25 |
| `a34` | 42 | 34 | **0.810** | 8 | 16 | 10 | 0 | 0 | **5** | 1 / 9 | 49 | 33 |
| `a35` | 43 | 37 | **0.860** | 6 | 19 | 6 | 0 | 0 | **7** | 1 / 5 | 63 | 44 |

---

## 2. Evidence vs. Human-Playtest Hypotheses

- **Verified by Solver & Engine:**
  - All 5 levels have **0 immediate exits** and **0 one-move exits**, eliminating trivial turn-1 clearances.
  - Occupancy increases monotonically (`0.793 -> 0.800 -> 0.805 -> 0.810 -> 0.860`).
  - Verified witness length and non-exit maneuvering moves increase monotonically (`31 -> 38 -> 41 -> 49 -> 63` total steps; `20 -> 24 -> 25 -> 33 -> 44` non-exit moves).
  - Bounded opening analysis shows each level has `1` viable initial opening among `5`–`12` legal initial moves (under `max_states=6000` per alternative branch).
- **Human-Playtest Hypothesis (Pending Founder Playtesting):**
  - Whether the escalating `min_steps_to_1st_exit` (`3, 2, 2, 5, 7`) and constrained staging spaces feel progressively more strategic, fair, and enjoyable to a human player remains a hypothesis until Founder playtesting on `Blockscapes-PT12B1.apk`.
