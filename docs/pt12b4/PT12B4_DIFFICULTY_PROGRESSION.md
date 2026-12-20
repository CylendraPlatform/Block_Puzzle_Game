# PT-12B4 — Difficulty Progression & Opening Fairness (`a46`–`a50`)

---

## 1. Measured Metrics & Honest Opening Classification

| Level | Playable | Occ | Free | Pieces | Init Moves | Init Exits / 1-Mv | Min Steps to 1st Exit | Witness Steps (Non-Exit) | `VIABLE` Openings | `PROVEN_UNSOLVABLE` | `UNKNOWN_WITHIN_BUDGET` (`<=8000` states) |
|---|---:|---:|---:|---:|---:|---|---:|---|---:|---:|---:|
| `a46` | 42 | 0.786 | 9 | 15 | 12 | 0 / 0 | 3 | 45 (30) | **2** | 0 | 10 |
| `a47` | 42 | 0.833 | 7 | 17 | 9 | 0 / 0 | 3 | 55 (38) | 1 | 0 | 8 |
| `a48` | 46 | 0.870 | 6 | 20 | 12 | 0 / 0 | 3 | 57 (37) | 1 | 0 | 11 |
| `a49` | 42 | 0.881 | 5 | 18 | 7 | 0 / 0 | 3 | 43 (25) | **7** | 0 | 0 |
| `a50` | 43 | 0.860 | 6 | 17 | 7 | 0 / 0 | **6** | 55 (38) | 1 | 0 | 6 |

- **Opening Fairness:** `a46` (`2` proven viable openings) and `a49` (`7/7` proven viable openings) provide multiple strategic paths, while `a50` requires `6` moves before the first exit (`55` total steps, under `move_budget: 64`).
- **Human-Playtest Hypothesis:** Perceived strategic depth, fairness, and enjoyment remain pending Founder playtesting on `Blockscapes-PT12B4.apk`.
