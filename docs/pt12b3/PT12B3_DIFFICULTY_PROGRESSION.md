# PT-12B3 — Difficulty Progression & Opening Fairness (`a41`–`a45`)

---

## 1. Measured Metrics & Honest Opening Classification

| Level | Playable | Occ | Free | Pieces | Init Moves | Init Exits / 1-Mv Exits | Min Steps to 1st Exit | Witness Steps (Non-Exit) | `VIABLE` Openings | `PROVEN_UNSOLVABLE` | `UNKNOWN_WITHIN_BUDGET` (`<=8000` states) |
|---|---:|---:|---:|---:|---:|---|---:|---|---:|---:|---:|
| `a41` | 42 | 0.810 | 8 | 16 | 8 | 0 / 0 | 3 | 51 (35) | **2** | 0 | 6 |
| `a42` | 43 | 0.860 | 6 | 18 | 5 | 0 / 0 | 3 | 53 (35) | 1 | 0 | 4 |
| `a43` | 46 | 0.848 | 7 | 19 | 7 | 0 / 0 | 5 | 57 (38) | 1 | 0 | 6 |
| `a44` | 42 | 0.857 | 6 | 17 | 8 | 0 / 0 | 5 | 57 (40) | 1 | 0 | 7 |
| `a45` | 43 | 0.860 | 6 | 19 | 9 | 0 / 0 | 3 | 68 (49) | 1 | 0 | 8 |

- **Opening Fairness Note:** `a41` has `2` proven viable opening strategies (`VIABLE = 2`). For `a42`–`a45`, `UNKNOWN_WITHIN_BUDGET` openings hit the `8000`-state search budget without exhausting the reachable state space and are **not** claimed to be unsolvable.
- **Human-Playtest Hypothesis:** Perceived strategic depth, fairness of `a41`–`a45` openings, and enjoyment remain pending Founder playtesting on `Blockscapes-PT12B3.apk`.
