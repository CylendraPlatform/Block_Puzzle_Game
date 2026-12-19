# PT-11 Solver and Hint Evidence

**Witnesses:** `data/witnesses_pt11.json`  
**Hint Table:** `data/hints_pt11.json` (`rules_version = HintService.RULES_VERSION`)  
**Verifiers:** `tools/verify_pt11_lab.gd`, `test/test_pt11_lab.gd`

## 1. Verification Summary
- **Both prototypes (`p11_a`, `p11_b`)** passed `LevelValidator.validate_v2()` with `0` diagnostics.
- **Both prototypes** verified `0` immediate exits in `PuzzleEngine.legal_actions(defn, initial_state)`.
- **Both prototypes** replayed all witness steps (`44` and `45` steps) in Godot 4.7.2 `PuzzleEngine.transition()` to `PuzzleEngine.is_won() == true`.
- **BoardSkin:** Both prototypes passed `BoardSkin.rebuild()` with `Sunstone Lock` and `Tidal Vault` `ThemeTokens` (`bad_polygons == 0`, `fallback_shapes == 0`).
- **HintService Coverage:** `95` precomputed states (`p11_a`: 47, `p11_b`: 48), covering initial state, full witness, and representative early alternative states (`i <= 2`). **Coverage limitation:** Not all reachable board states are indexed; if a player diverges onto an unindexed state, `GameScreen` reports `"No verified hint available for this board state (0 coins charged)."` In `PT11Lab` (`_custom` mode), hints are free and isolated from commercial coins.
