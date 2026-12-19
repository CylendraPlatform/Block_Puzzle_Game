# PT-11 Opening Dependency Analysis

**Source:** `data/pt11_analysis.json`, `tools/build_pt11_prototypes.py`, and `8k`-state bounded A* initial-move checks.

| Metric / Claim | `P11-A` (Opening Lock) | `P11-B` (Cascading Liberation) | Classification |
|---|---:|---:|---|
| Immediate start exits | `0` | `0` | **PROVEN** (`PuzzleEngine.legal_actions`) |
| Min moves before 1st exit | `5` (`418` BFS states) | `3` (`476` BFS states) | **PROVEN** (exact BFS) |
| Distinct 1st-exit pieces at min depth | `1` (`r1` / first exit) | `1` (`r1` / first exit) | **PROVEN** (exact BFS) |
| Initial legal actions / movable pieces | `6` / `3` of `13` | `9` / `8` of `15` | **PROVEN** |
| Pieces involved in opening (`<= 1st exit`) | `4` (`g12, g3, r1, r13`) | `3` (`g12, r1, r10`) | **SUPPORTED** (witness-based) |
| Turn-0 irreversible dead-end moves | `0 / 6` (`solved_8k = 6`; note `pt11_analysis.json` `viable=1, dead=5` reflected shallow `1.5k` unweighted BFS) | `0 / 9` (`solved_8k = 9`; `pt11_analysis.json` `viable=1, dead=8` reflected shallow `1.5k` unweighted BFS) | **REFUTED** (all Turn-0 slides are recoverable; reversible opening) |
| Witness optimality | `44` steps (`6,922` states) | `45` steps (`2,138` states) | **UNKNOWN** (`BOUNDED_WITNESS_OPTIMALITY_UNKNOWN`) |
