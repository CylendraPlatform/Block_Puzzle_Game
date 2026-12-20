# PT-12A — Difficulty Progression Audit

**Audit Scope:** Worlds 1–6 (`a01`–`a60`)  
**Note on Evidence:** All numerical metrics below are directly measured from the 60 level files and their verified witnesses. Cognitive difficulty interpretations are explicitly labeled as **hypotheses** where human playtest data is not yet recorded for individual levels.

---

## 1. World-Level Progression Metrics

| World | Levels | Avg Occ | Avg Free Cells | Avg Init Moves | Avg Init Exits | Avg 1-Move Exits | Avg Witness Steps | Avg Non-Exit Moves | Avg Multi-Move Pieces |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| W1 | `a01`–`a10` | 0.340 | 19.7 | 16.5 | 0.2 | 1.1 | 11.7 | 6.8 | 1.8 |
| W2 | `a11`–`a20` | 0.341 | 26.0 | 35.2 | 1.2 | 2.1 | 15.8 | 8.2 | 2.1 |
| W3 | `a21`–`a30` | 0.408 | 26.9 | 35.7 | 0.5 | 1.7 | 26.5 | 15.7 | 4.4 |
| W4 | `a31`–`a40` | 0.644 | 14.9 | 13.3 | 0.0 | 0.3 | 31.8 | 20.5 | 6.2 |
| W5 | `a41`–`a50` | 0.640 | 14.9 | 12.8 | 0.0 | 0.1 | 36.1 | 24.9 | 6.9 |
| W6 | `a51`–`a60` | 0.670 | 15.2 | 12.9 | 0.0 | 0.6 | 38.4 | 24.5 | 7.4 |

---

## 2. Pacing Anomalies & Structural Observations

### Finding 1: World 2 (`a11`–`a20`) Looseness / Immediate-Exit Regression
- **Observed Facts:**
  - Average occupancy barely moves from W1 (`0.340`) to W2 (`0.341`).
  - Average free cells jump from `19.7` (W1) to `26.0` (W2).
  - Average initial legal moves more than double from `16.5` (W1) to `35.2` (W2).
  - Average immediate exits (`init_ex`) jump from `0.2` (W1) to `1.2` (W2), and one-move exits (`1mv_ex`) jump from `1.1` to `2.1`.
- **Hypothesis:** Because boards expand in W2 without a corresponding increase in piece density or blocking, players likely experience W2 as looser and easier to start than W1, with immediate exits available on turn 1.

### Finding 2: Sharp Discontinuity Between World 3 and World 4
- **Observed Facts:**
  - Between W3 and W4, occupancy jumps from `0.408` to `0.644` (+`0.236`), free cells drop from `26.9` to `14.9` (-`12.0`), initial legal moves drop from `35.7` to `13.3`, and internal voids go from `0/10` to `10/10`, while multicolor gates jump from `2/10` to `10/10`.
- **Hypothesis:** Introducing voids, high density, and universal multicolor gates simultaneously at `a31` creates a sharp structural cliff rather than a smooth ramp across W2–W3.

### Finding 3: Worlds 4–6 (`a31`–`a60`) Difficulty Plateau
- **Observed Facts:**
  - Occupancy remains flat across W4 (`0.644`), W5 (`0.640`), and W6 (`0.670`).
  - Free cells remain flat across W4 (`14.9`), W5 (`14.9`), and W6 (`15.2`).
  - Initial legal moves remain flat across W4 (`13.3`), W5 (`12.8`), and W6 (`12.9`).
  - One-move exits actually **increase** in W6 (`0.6`) compared to W4 (`0.3`) and W5 (`0.1`).
  - Witness steps rise modestly (`31.8 -> 36.1 -> 38.4`), while non-exit moves plateau between W5 (`24.9`) and W6 (`24.5`).
- **Hypothesis:** Longer witness length in W6 without tighter opening constraints or fewer immediate/1-move exits does not produce meaningfully harder puzzles—consistent with Founder feedback on PT-08 and PT-09.

---

## 3. Comparison Against PT-10 and PT-11 Design References (Provisional)

In PT-10 and PT-11, the Founder rated `P10-A` (92.3% occupancy) as `4/5` and emphasized front-loaded opening difficulty where:
1. Initial maneuvering space is tightly constrained.
2. Multiple interacting pieces must be sequenced before the first exit.
3. Fixed-color gates replace multicolor-gate shortcuts.
4. Exiting key pieces progressively liberates space for later exits.

By contrast, the current Worlds 4–6 (`a31`–`a60`):
- Average `~64–67%` occupancy with `~15` free cells and `~13` initial legal moves.
- Rely on multicolor gates in `30/30` levels, which weakens color-routing constraints.
- Offer `0.6` average 1-move exits in World 6, allowing quick early exits rather than requiring a multi-step opening discovery.

**Caution:** PT-10 and PT-11 remain provisional design references; automated metrics alone cannot guarantee human difficulty without Founder playtesting.
