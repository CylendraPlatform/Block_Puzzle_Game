# PT-12B2 — Difficulty Progression (`a36`–`a40`)

---

## 1. Measured Metrics

| Level | Playable | Occupied | Occupancy | Free Cells | Pieces | Init Moves | Init Exits | 1-Move Exits | Min Steps to 1st Exit | Viable / Dead Openings | Witness Steps | Non-Exit Moves |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|
| `a36` | 42 | 35 | **0.833** | 7 | 17 | 7 | 0 | 0 | **4** | 1 / 6 | 56 | 39 |
| `a37` | 43 | 36 | **0.837** | 7 | 17 | 8 | 0 | 0 | **2** | 1 / 7 | 48 | 31 |
| `a38` | 46 | 39 | **0.848** | 7 | 18 | 7 | 0 | 0 | **7** | 1 / 6 | 53 | 35 |
| `a39` | 42 | 36 | **0.857** | 6 | 19 | 6 | 0 | 0 | **3** | 1 / 5 | 61 | 42 |
| `a40` | 36 | 31 | **0.861** | 5 | 17 | 4 | 0 | 0 | **4** | 1 / 3 | 50 | 33 |

---

## 2. Evidence vs. Human-Playtest Hypotheses

- **Bounded-Search & Engine Evidence:**
  - All 5 levels have **0 immediate exits** and **0 one-move exits**.
  - Occupancy rises steadily (`0.833 -> 0.837 -> 0.848 -> 0.857 -> 0.861`), while witness length varies naturally (`56, 48, 53, 61, 50`) rather than inflating monotonically, keeping `a40` (`50` steps) within its `52`-move challenge budget.
  - Under bounded search (`max_states=6000` per initial branch), each level shows `1` viable initial opening among `4`–`8` legal initial moves; exact global optimality is `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN`.
- **Human-Playtest Hypothesis:** Perceived strategic difficulty, fairness, and enjoyment across `a36`–`a40` remain pending Founder playtesting on `Blockscapes-PT12B2.apk`.
