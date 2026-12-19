# PT-10 Difficulty Root-Cause Analysis: Why PT-09 Was Too Easy

**Branch:** `feat/pt-10-advanced-puzzle-difficulty`  
**Audited Baseline:** `5265b4ba1a18eb72f2958f423df5c1467eeb619d` (`feat/pt-09-puzzle-experience-lab`)

## 1. Founder Feedback
The Founder rated PT-09 (`P09-01`–`P09-06`) at **2.17/5** average enjoyment (`P09-02` highest at `4/5`; `P09-05` and `P09-06` at `1/5`), noting that a five-year-old could solve them quickly.

## 2. Measured Facts (Code-Verified on `levels_v2/pt09/*.json`)
Running `legal_actions(start)` and 1-ply lookahead across all 6 PT-09 prototypes yields:

| Prototype | Occupied / Playable | Free Cells | Initial Legal Moves | Movable Pieces | 1-Move Exits | Dead-End Sample |
|---|---:|---:|---:|---:|---:|---:|
| `p09_01` | 14 / 38 (36.8%) | 24 | 26 | 7 / 8 | 4 (`b3, r1, r3, y2`) | 0.00 |
| `p09_02` | 15 / 48 (31.2%) | 33 | 31 | 8 / 8 | 3 (`b2, b3, r1`) | 0.00 |
| `p09_03` | 17 / 45 (37.8%) | 28 | 28 | 7 / 8 | 1 (`y3`) | 0.00 |
| `p09_04` | 14 / 38 (36.8%) | 24 | 32 | 8 / 8 | 4 (`b1, b3, p1, p3`) | 0.11 |
| `p09_05` | 17 / 45 (37.8%) | 28 | 25 | 8 / 8 | 1 (`g2`) | 0.11 |
| `p09_06` | 14 / 42 (33.3%) | 28 | 18 | 6 / 6 | 1 (`r2`) | 0.00 |

## 3. Confirmed Root Causes
1. **Excessive Initial Free Space (24–33 free cells):** Almost every piece (`7/8` or `8/8`) can move on Turn 1, eliminating the sliding-tile interlocking constraint that makes space feel scarce.
2. **Immediate 1-Move Exits (1–4 pieces):** Even with `0` immediate exits at Turn 0, `1`–`4` pieces can slide once and exit immediately, shrinking the board before any real conflict occurs.
3. **Near-Zero Wrong-Move Consequence (`dead_end_rate` 0.00–0.11):** Almost any early exit is recoverable, so players do not need to look ahead or protect critical staging/ordering.
4. **Why `P09-02` Scored Highest (`4/5`):** `P09-02` (`Connected Chambers`) had the most multi-move cross-bridge transfers (`5` displaced pieces, `14` non-exit moves), showing that spatial routing across restricted passages creates enjoyment—provided space is actually tight enough to make those transfers consequential.

## 4. Hypotheses for PT-10
- **H1:** Cutting initial free space to `1–3` cells (`90–96%` occupancy on `P10-A`) forces a genuine sliding-puzzle opening where each exit progressively liberates the board.
- **H2:** Reducing movable pieces at Turn 0 (to `1–3` pieces) and eliminating 1-move exits creates immediate focus and meaningful sequencing.
- **H3:** Consequential exit ordering (where exiting piece A early permanently traps piece B, verified via counterexample search) forces forward planning rather than greedy clearing.
