# PT-08 Solver Evidence (`a34`–`a60`)

**Witness File:** `data/witnesses_pt08.json`  
**Godot Replay Verifier:** `tools/verify_pt08_batch.gd`  
**Regression Test:** `test/test_pt08_campaign.gd`

## 1. Solver & Runtime Replay Verification
- All **27/27** levels (`a34`–`a60`) solved within the bounded A* search budget (`max_states <= 15000`, `weight <= 6.0`).
- Every witness was replayed move-by-move through `PuzzleEngine.transition()` in Godot 4.7.2 headless runtime (`verify_pt08_batch.gd` and `test_pt08_campaign.gd`), confirming `tr["ok"] == true` on every step and `PuzzleEngine.is_won(defn, s) == true` at completion.
- All 27 levels verified `0` immediate `"exit"` actions in `PuzzleEngine.legal_actions(defn, initial_state)`.
- All 27 levels verified `LevelValidator.validate_v2(defn)` with `0` diagnostics and `BoardSkin.rebuild(defn, geo)` with `bad_polygons == 0` and `fallback_shapes == 0`.
