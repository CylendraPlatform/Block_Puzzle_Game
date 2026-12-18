# PT-07B — Before-and-After Difficulty Comparison

**Date:** 2026-12-19  
**Source:** `data/pt07_difficulty_analysis.json` vs PT-07 baseline

## 1. Quantitative Comparison (PT-07 vs PT-07B)

| Level | Metric | PT-07 Baseline | PT-07B Redesign | Delta / Impact |
|---|---|---:|---:|---|
| **`a31` Stepped Alcove** | Occupancy (Playable) | 47.4% (18/38) | **73.7% (28/38)** | +26.3 pp; free cells `20 -> 10` |
| | Immediate Start Exits | 2 | **0** | Eliminated greedy start exits |
| | Solution Steps (Non-Exit) | 14 (6) | **29 (17)** | +11 non-exit repositioning moves |
| | Decision Pts / Branch | 11 / 13.9 | **27 / 15.3** | +16 consequential decisions |
| | Cognitive Complexity $C$ | 15.69 | **32.55** | +107% |
| **`a32` Twin Chambers** | Occupancy (Playable) | 44.4% (20/45) | **64.4% (29/45)** | +20.0 pp; free cells `25 -> 16` |
| | Immediate Start Exits | 3 | **0** | Eliminated 3 free start exits |
| | Solution Steps (Non-Exit) | 17 (8) | **34 (21)** | +13 non-exit repositioning moves |
| | Decision Pts / Branch | 14 / 17.9 | **31 / 21.1** | +17 consequential decisions |
| | Cognitive Complexity $C$ | 19.98 | **38.88** | +95% |
| **`a33` Observatory Cross** | Occupancy (Playable) | 45.7% (21/46) | **73.9% (34/46)** | +28.2 pp; free cells `25 -> 12` |
| | Immediate Start Exits | 1 | **0** | Eliminated free start exit |
| | Cycling Gates | 1 (`red/blue/green`) | **0 (Fixed)** | Eliminated cycling-gate waiting |
| | Solution Steps (Non-Exit) | 20 (10) | **48 (32)** | +22 non-exit repositioning moves |
| | Decision Pts / Branch | 18 / 20.9 | **46 / 21.4** | +28 consequential decisions |
| | Cognitive Complexity $C$ | 27.73 | **56.26** | +103% |

## 2. Structural Similarity & Optimality Notes

- **Pairwise Jaccard Similarity (PT-07B):** `a31` vs `a32` = `0.50`, `a31` vs `a33` = `0.58`, `a32` vs `a33` = `0.53`.
- **Optimality Status:** All three PT-07B witnesses are `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` (found via weighted A* at `1,833`, `7,279`, and `94,135` states respectively; exhaustive BFS optimality is unknown at these state counts).
- **Fact vs Estimate:** Occupancy, free cells, step counts, branching factor, decision points, and sampled dead-end rates (`1.00`) are measured facts; cognitive complexity $C$ and perceived human difficulty remain estimates until Founder playtesting.
