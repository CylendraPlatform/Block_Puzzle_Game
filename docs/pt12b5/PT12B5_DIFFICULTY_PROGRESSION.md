# PT-12B5 — Difficulty Progression & Opening Fairness (`a51`–`a55`)

---

## 1. Measured Metrics & Honest Opening Classification

| Level | Playable | Occ | Free | Pieces | Init Moves | Init Exits / 1-Mv | Min Steps to 1st Exit | Witness Steps (Non-Exit) | `VIABLE` | `PROVEN_UNSOLVABLE` | `UNKNOWN` (`<=8000` states) |
|---|---:|---:|---:|---:|---:|---|---:|---|---:|---:|---:|
| `a51` | 42 | 0.786 | 9 | 15 | 13 | 0 / 0 | 4 | 38 (23) | **13** | 0 | 0 |
| `a52` | 46 | 0.848 | 7 | 17 | 9 | 0 / 0 | 4 | 54 (37) | 1 | 0 | 8 |
| `a53` | 43 | 0.860 | 6 | 18 | 4 | 0 / 0 | **8** | 60 (42) | 1 | 0 | 3 |
| `a54` | 42 | 0.881 | 5 | 21 | 4 | 0 / 0 | **7** | 64 (43) | 1 | 0 | 3 |
| `a55` | 43 | 0.884 | 5 | 20 | 8 | 0 / 0 | 3 | 68 (48) | 1 | 0 | 7 |

- **Opening Fairness:** `a51` has `13/13` proven viable openings while still requiring `4` moves before the first exit; `a52`–`a55` escalate density and dependency depth (`UNKNOWN` moves hit the `8000`-state search budget and are not claimed unsolvable).
- **Human-Playtest Hypothesis:** Perceived strategic depth, fairness, and enjoyment remain pending Founder playtesting on `Blockscapes-PT12B5.apk`.
