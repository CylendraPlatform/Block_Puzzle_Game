# PT-09 Geometry & Engine Feasibility Assessment

**Branch:** `feat/pt-09-puzzle-experience-lab`  
**Target Engine:** Godot 4.7.2 `PuzzleEngine` + `LevelValidator` + `BoardGeometry` + `BoardSkin`

## 1. Existing Engine Capabilities (No Engine Rewrite Needed)
Inspection of `LevelValidator` (`scripts/core/level_validator.gd`), `BoardGeometry` (`scripts/presentation/board_geometry.gd`), `BoardSkin` (`scripts/presentation/board_skin.gd`), and `PuzzleEngine` confirms that the existing v2 engine **already supports** all core spatial mechanics required for P09-01 through P09-06:

1. **Non-Square & Asymmetric Boards:** `BoardGeometry.refit(board, view_size, true)` computes `cell = minf(avail.x / span.x, avail.y / span.y)` and centers any `cols x rows` aspect ratio (e.g., `10x6`, `6x9`, `9x7`) with matching `cell_at()` touch-to-cell mapping.
2. **Chambers, Narrow Bridges & Cutouts:** `board.voids` carves exterior cutouts in `BoardSkin` (`_base_ops`) and blocks piece movement/placement in `PuzzleEngine` and `LevelValidator`. `board.walls` places interior stone pillars. Together, `voids` + `walls` cleanly represent two-chamber bridges, staging pockets, blocked corridors, and strong L/S/stepped silhouettes.
3. **Selective Fixed-Color Gate Placement:** `LevelValidator._check_gate()` allows 1 or more gates of any width (`lo..hi` within `cols`/`rows`) on selected sides (`left`, `right`, `top`, `bottom`), with single-color `accept` arrays and optional `unlock_when` / `counter` / `triggers`.
4. **Known `BoardSkin` Shape Constraint:** As discovered in PT-08 (`PT08-F01`), `L3a` (`[[0,0],[1,0],[1,1]]`) triggers `bad_polygons == 2` in `BoardSkin.rebuild()`. Using `L3b` (`[[0,0],[0,1],[1,1]]`), `2x2`, `H2/V2`, `H3/V3`, and `S1` guarantees `bad_polygons == 0` and `fallback_shapes == 0`.

## 2. Minimal Reversible Extensions for PT-09
To deliver six visually distinct prototype environments and an isolated Founder Lab without breaking `LevelValidator.validate_v2()` or commercial save data:
1. **Per-Prototype Visual Theme Lookup (`data/pt09_visual_themes.json`):** Rather than altering `LevelValidator.TOP_LEVEL` (which strictly whitelists schema v2 keys), `GameScreen` reads an optional theme override from `res://data/pt09_visual_themes.json` keyed by prototype `id` (`p09_01`..`p09_06`) and applies a custom `ThemeTokens` palette + matching backdrop tint to `BoardViewV2` / `GameScreen`. Commercial levels `a01`–`a60` and Classic levels are 100% untouched.
2. **Isolated Prototype Lab (`PT09Lab` / `GameLaunch.pt09_lab`):** Launches `p09_01`–`p09_06` without writing to `ProgressStore` commercial completions or `EconomyStore` coins/stars.

## 3. Verdict
**FEASIBLE WITHOUT ENGINE REWRITE.** Zero changes to `PuzzleEngine` movement/collision/exit rules or `LevelValidator` schema are required.
