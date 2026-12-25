# PT-13B6 Difficulty Progression (`a06`–`a10`)

## 1. Metrics Summary (`PT13B6_METRICS.json`)

| Level | Board | Occ | Free | Pieces | Init Slides (`init_exits=0`) | 1st Exit Step | Witness Steps | Non-Exit Moves | Viable Openings |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| `a06` | `6x6` | 0.441 | 19 | 6 | 14 | 4 | 13 | 7 | 14/14 (`VIABLE`) |
| `a07` | `7x6` | 0.410 | 23 | 7 | 15 | 4 | 17 | 10 | 15/15 (`VIABLE`) |
| `a08` | `6x7` | 0.474 | 20 | 7 | 19 | 3 | 20 | 13 | 19/19 (`VIABLE`) |
| `a09` | `7x7` | 0.432 | 25 | 8 | 14 | 3 | 22 | 14 | 14/14 (`VIABLE`) |
| `a10` | `6x6` | 0.455 | 18 | 7 | 20 | 4 | 22 | 15 | 20/20 (`VIABLE`) |

*Note:* `init_moves` / `legal_moves` in `PT13B6_METRICS.json` counts **non-exit slide moves only** (not exit actions). At the initial state (`init_exits == 0`), slide moves equal total legal actions.

## 2. Liberation Milestones (Free Cells / Slide Moves / Remaining Pieces)
Milestones are sampled immediately after exiting `target = max(1, round(total_pieces * pct))` pieces (`after_75pct` on a 6-piece level like `a06` samples at `round(6 * 0.75) = 4` pieces exited = `66.7%` actual).

| Level | Initial | After 1st Exit | After 25% | After 50% | After 75% (rounded) |
|---|---|---|---|---|---|
| `a06` | 19 / 14 / 6 | 22 / 18 / 5 | 23 / 16 / 4 | 26 / 13 / 3 | 29 / 13 / 2 |
| `a07` | 23 / 15 / 7 | 26 / 21 / 6 | 28 / 22 / 5 | 34 / 20 / 3 | 36 / 15 / 2 |
| `a08` | 20 / 19 / 7 | 23 / 27 / 6 | 25 / 22 / 5 | 30 / 8 / 3 | 33 / 8 / 2 |
| `a09` | 25 / 14 / 8 | 27 / 14 / 7 | 30 / 18 / 6 | 35 / 23 / 4 | 39 / 9 / 2 |
| `a10` | 18 / 20 / 7 | 19 / 16 / 6 | 22 / 11 / 5 | 26 / 9 / 3 | 28 / 11 / 2 |

## 3. Opening Fairness & Pacing Notes
- All 5 levels have `0` immediate exits and require `3–4` steps before the first exit, eliminating accidental 1-move clears while keeping `100%` of initial moves `VIABLE` (recoverable without hidden forced-opening traps).
- Actual human enjoyment and perceived difficulty remain hypotheses pending Founder playtest.
