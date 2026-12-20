# PT-12B6 — Difficulty Progression & Opening Fairness (`a56`–`a60`)

---

## 1. Measured Metrics & Honest Opening Classification

| Level | Playable | Occ | Free | Pieces | Init Moves | Init Exits / 1-Mv | Min Steps to 1st Exit | Witness Steps (Non-Exit) | `VIABLE` | `PROVEN_UNSOLVABLE` | `UNKNOWN` (`<=8000` states) |
|---|---:|---:|---:|---:|---:|---|---:|---|---:|---:|---:|
| `a56` | 42 | 0.810 | 8 | 17 | 8 | 0 / 0 | 2 | 46 (29) | **5** | 0 | 3 |
| `a57` | 46 | 0.848 | 7 | 18 | 7 | 0 / 0 | 4 | 56 (38) | 1 | 0 | 6 |
| `a58` | 43 | 0.860 | 6 | 18 | 5 | 0 / 0 | 3 | 62 (44) | 1 | 0 | 4 |
| `a59` | 42 | 0.881 | 5 | 18 | 5 | 0 / 0 | **5** | 65 (47) | 1 | 0 | 4 |
| `a60` | 36 | **0.917** | 3 | 17 | 3 | 0 / 0 | 3 | 49 (32) | 1 | 0 | 2 |

- **Opening Fairness:** `a56` provides `5` verified viable openings while blocking immediate/1-move exits (`0 / 0`). `a60` reaches `91.7%` initial occupancy (`3` free cells, `3` initial moves) while resolving cleanly in `49` witness steps (`<= 72` challenge move budget).
- **Human-Playtest Hypothesis:** Perceived strategic depth, fairness, and finale satisfaction remain pending Founder playtesting on `Blockscapes-PT12B6.apk`.
