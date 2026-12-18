# PT-07 — Geometry Feasibility Investigation

**Date:** 2026-12-19  
**Branch:** `feat/pt-07-irregular-geometry`  
**Recommendation:** **Proceed with Minimal Reversible Extension (`board.voids`)** — no engine rewrite required.

## 1. Architecture Alternatives Evaluated

| Option | Description | Pros | Cons | Verdict |
|---|---|---|---|---|
| **A. Pure `board.walls`** | Represent irregular cutouts using existing `board.walls`. | Zero code changes. | Renders as interior stone blocks inside a rectangular well; does not read as an intentional non-rectangular board silhouette. | Rejected visually |
| **B. Optional `board.voids` mask** | Add optional `board.voids` (`[[x, y], ...]`) to `board` schema. Engine/solver/validator treat `voids ∪ walls` as impassable; `BoardSkin` & `BoardViewV2` omit floor tiles on `voids` and render carved frame-colored cutouts. Gates sit on exposed outer-perimeter segments. | Minimal (~40 lines across validator, engine, skin); 100% backwards-compatible with Alpha-30 & Classic; zero solver/hint/save format changes; fully reversible. | Gates remain on outer bounding-box perimeter segments (touching playable cells). | **RECOMMENDED** |
| **C. Arbitrary Polygon Board + Interior Gates** | Replace `cols × rows` grid with arbitrary half-edge polygon & interior gate cuts. | Arbitrary interior gate placement. | Major rewrite of `BoardGeometry`, `BoardSkin.frame_parts`, `PuzzleEngine`, `SolverV2`, and `test_gp1_geometry`; high regression risk. | Rejected (Stop-condition territory) |

## 2. Evaluation Across All 9 Required Dimensions

1. **Cell occupancy & movement legality:** `PuzzleEngine._wall_cells(definition)` returns the set of impassable grid cells. Including `board.voids` alongside `board.walls` in `_wall_cells()` automatically enforces void boundaries on every `MOVE` and `EXIT` without changing movement semantics.
2. **Collision & boundary detection:** `PuzzleEngine._state_problem()` checks `walls.has(cell)`, automatically rejecting any piece spawned or moved onto a void cell.
3. **Gate placement & exit paths:** Gates placed on exposed outer edges of the irregular silhouette (where playable cells reach `x=0`, `x=cols-1`, `y=0`, or `y=rows-1`) use existing `side`/`lo`/`hi` and `_exit_slide` logic unchanged. `LevelValidator` can verify that gate-adjacent cells are not all voided.
4. **Piece spawning & initial configurations:** `LevelValidator._check_pieces()` checks against `wall_set` (extended to `wall_set ∪ void_set`), preventing overlap with voids at load time.
5. **Solver & `HintService` compatibility:** `SolverV2` and `PuzzleSearchContext` read `_wall_cells(definition)` and `PuzzleState.search_key()`. `HintService` digests `(definition, state)` via canonical JSON; adding optional `board.voids` is natively supported with zero `RULES_VERSION` break for existing levels.
6. **Rendering & touch-coordinate mapping:** `BoardGeometry` maps `(x, y)` in `0..cols-1, 0..rows-1`. `BoardSkin._build_base()` skips floor/cell dimples on `voids` and renders raised carved frame cutouts (`t.frame_top` / `t.tray_side` with bevels) so voids read as solid outer frame structure rather than interior obstacles. Touch `cell_at()` returns `(x, y)` cleanly; `_piece_at()` returns `""` on void cells.
7. **Level serialization & validation:** `board.voids` is optional in `LevelValidator.BOARD_FIELDS`; existing levels without `board.voids` validate identically.
8. **Save compatibility & existing level behavior:** `ProgressStore` and `EconomyStore` store level IDs, star counts, and coin ledgers — completely independent of board geometry. All 100 Classic levels and 30 Alpha-30 levels are untouched.
9. **Performance on Samsung Galaxy M31:** `BoardSkin` builds `_base_ops` once per level load; skipping cell dimples on void cells actually *reduces* static polygon count, and runtime `_process` / `_draw` cost is unchanged (`p95 <= 30.06 ms` from PT-06-B).
