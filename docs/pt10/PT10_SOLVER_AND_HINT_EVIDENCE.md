# PT-10 Solver and Hint Evidence

**Witnesses:** `data/witnesses_pt10.json`  
**Hint Table:** `data/hints_pt10.json` (`rules_version = HintService.RULES_VERSION`)  
**Verifiers:** `tools/verify_pt10_lab.gd`, `test/test_pt10_lab.gd`

## 1. Verification Summary
- **All 4 prototypes (`p10_a`–`p10_d`)** passed `LevelValidator.validate_v2()` with `0` diagnostics.
- **All 4 prototypes** verified `0` immediate `"exit"` actions in `PuzzleEngine.legal_actions(defn, initial_state)`.
- **All 4 prototypes** replayed every witness step in Godot 4.7.2 `PuzzleEngine.transition()` to `PuzzleEngine.is_won() == true`.
- **BoardSkin:** All 4 prototypes passed `BoardSkin.rebuild()` with their respective `ThemeTokens` (`bad_polygons == 0`, `fallback_shapes == 0`).
- **HintService Coverage:** `163` precomputed states (`p10_a`: 36, `p10_b`: 46, `p10_c`: 29, `p10_d`: 52), covering initial state, full witness, and representative early alternative states. In `PT10Lab` (`_custom` mode), hints are free and do not debit commercial coins.
