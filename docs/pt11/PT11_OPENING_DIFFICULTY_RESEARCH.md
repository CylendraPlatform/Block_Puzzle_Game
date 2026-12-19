# PT-11 Opening Difficulty Research

**Branch:** `feat/pt-11-opening-sequence-difficulty`  
**Baseline:** `920a8d65b1420de6b9d9040d192d4085b5cdef9a` (`feat/pt-10-advanced-puzzle-difficulty`)  
**Tool:** `tools/build_pt11_prototypes.py` (`data/pt11_analysis.json`)

## 1. Research Objective
Founder feedback on PT-10 rated `P10-A` highest (`4/5`) and requested **front-loaded opening difficulty**: a puzzle where the first meaningful decisions require multi-piece reasoning, and once key opening pieces exit, the remaining board progressively simplifies.

## 2. Key Findings
1. **Minimum Steps Before First Exit (`_min_steps_to_first_exit`):** Using exact BFS, `P11-A` requires **at least `5` moves** (`418` BFS states) and `P11-B` requires **at least `3` moves** (`476` BFS states) before *any* piece can exit. Neither allows immediate or 1–2 move exits.
2. **Multi-Piece Opening Interaction:** `P11-A`'s opening involves **`4` distinct pieces** (`g12, g3, r1, r13`) across `3` free cells; `P11-B`'s involves **`3` pieces** (`g12, r1, r10`) across its dense dual-chamber lock.
3. **Reversibility / Recoverability of Turn-0 Moves:** Bounded A* (`max_states=8000`) from each initial legal move shows **all `6/6` initial moves on `P11-A`** and **all `9/9` initial moves on `P11-B`** remain solvable (`unsolved_8k == 0`). Under sliding-block rules without one-way locks, early slides are reversible—meaning opening difficulty comes from **finding the non-obvious 3–5 step exit sequence** rather than irreversible Turn-0 traps.
4. **Progressive Simplification Confirmed:** Free cells expand from `3 -> 4 -> 7 -> 12 -> 19` (`P11-A`) and `10 -> 12 -> 18 -> 24 -> 30` (`P11-B`), while remaining steps drop from `44 -> 7` and `45 -> 9`.
