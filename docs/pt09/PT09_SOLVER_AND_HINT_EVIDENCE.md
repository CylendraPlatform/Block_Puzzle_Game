# PT-09 Solver and Hint Evidence

**Witnesses:** `data/witnesses_pt09.json`  
**Hint Table:** `data/hints_pt09.json` (`rules_version = HintService.RULES_VERSION`)  
**Verifiers:** `tools/verify_pt09_lab.gd`, `test/test_pt09_lab.gd`

## 1. Verification Summary
- **All 6 prototypes (`p09_01`–`p09_06`)** passed `LevelValidator.validate_v2()` with `0` diagnostics.
- **All 6 prototypes** verified `0` immediate `"exit"` actions in `PuzzleEngine.legal_actions(defn, initial_state)`.
- **All 6 prototypes** replayed every witness step through `PuzzleEngine.transition()` in Godot 4.7.2 to `PuzzleEngine.is_won() == true`.
- **BoardSkin:** All 6 prototypes passed `BoardSkin.rebuild()` with their respective `ThemeTokens.pt09_theme(lid)` (`bad_polygons == 0`, `fallback_shapes == 0`).
- **HintService Coverage:** `133` total precomputed states (`p09_01`: 18, `p09_02`: 25, `p09_03`: 21, `p09_04`: 28, `p09_05`: 22, `p09_06`: 19), covering initial state, full witness, and representative early alternative states. In `PT09Lab` (`_custom` mode), hints are free and do not debit commercial coins.
