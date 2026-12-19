# PT-10 Density Feasibility & 100% Occupancy Proof

**Engine Rules Inspected:** `PuzzleEngine` (`scripts/core/puzzle_engine.gd`), `tools/analyze_alpha30_difficulty.py`

## 1. Explicit Investigation of 100% Occupancy (`free_cells == 0`)
Under existing `PuzzleEngine` rules:
1. A `MOVE` action slides a piece along a cardinal axis only into **unoccupied, non-void, non-wall, non-blocker** playable cells.
2. At **100% occupancy** (`occupied_cells == playable_cells`, `free_cells == 0`), **zero `MOVE` actions are legal** for any piece on the board.
3. Therefore, at 100% occupancy, the **only** legal actions at Turn 0 are `EXIT` actions—meaning at least one piece must already be flush against an open matching-color gate with zero intervening cells.
4. **Two consequences:**
   - **If `0` immediate exits are required:** 100% occupancy is **mathematically unsolvable** (`legal_actions(start) == []`, immediate deadlock).
   - **If immediate exits are permitted at 100%:** The player's first move is a forced/trivial edge exit rather than a spatial puzzle, after which `free_cells` becomes `>= 1` (size of the exited piece).

## 2. Highest Practical Solvable Occupancy (`90–97%`)
With `1–2` free cells (`92–97%` occupancy on a `20–36` playable-cell board):
- `0` immediate exits at Turn 0 is **achievable** (`init_exits == 0`).
- Only `1–3` pieces can move at Turn 0, creating a genuine 15-puzzle-style progressive space liberation sequence where clearing the first piece opens a 2-cell lane, clearing the second opens a chamber, and so on.
- **Decision for `P10-A`:** Target **90–97% initial occupancy** (`1–3` free cells, `0` immediate exits) without modifying `PuzzleEngine` rules.
