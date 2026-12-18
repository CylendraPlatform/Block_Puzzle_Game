# PT-07 — Implementation Report

**Date:** 2026-12-19  
**Branch:** `feat/pt-07-irregular-geometry`  
**Base:** `backup/pt-06b-latest-verified` (`f95c1f77580822643996373af81f9ee5df6daffd`)

## 1. Summary of Changes

1. **Minimal Irregular Geometry Extension (`board.voids`):**
   - `scripts/core/level_validator.gd`: Added optional `"voids"` to `BOARD_FIELDS`; validates coordinates, bounds, and non-overlap with `walls` and pieces.
   - `scripts/core/puzzle_engine.gd`: Extended `_wall_cells(definition)` to include `board.get("voids", [])` so occupancy, sliding, and exit blocking enforce irregular boundaries deterministically.
   - `scripts/presentation/board_skin.gd`: Updated `_build_base()` to omit floor dimples on `voids` and render carved raised frame cutouts (`t.tray_top`/`t.tray_bot` + beveled edges against adjacent playable cells).
   - `scripts/game/board_view_v2.gd`: Updated unskinned `_draw_board()` to render `voids` as `TD35Theme.FRAME`.
   - `tools/level_factory.py` & `tools/analyze_alpha30_difficulty.py`: Included `board.get("voids", [])` in Python solver/analyzer impassable cell set.
2. **Prototype Levels 31–33 & Diagnostic Route Gating:**
   - `levels_v2/pt07/a31.json` ("Stepped Alcove"), `a32.json` ("Twin Chambers"), `a33.json` ("Observatory Cross").
   - `data/witnesses_pt07.json` & `data/hints_pt07.json`.
   - `scripts/core/campaign_catalog.gd`, `scripts/ui/campaign_map.gd`, `scripts/game/game_screen.gd`: Added `gameplay/pt07_proto_enabled` (default `false` in `project.godot`) so Alpha-30 remains 30 levels by default, while the commercial diagnostic APK exposes World 4 (`a31`–`a33`) with full `HintService`, `ProgressStore`, and `EconomyStore` support.
   - `export_presets.cfg`: Added `levels_v2/pt07/*.json` to `include_filter`.

## 2. Diagnostic APK

- **Path:** `build/android/Blockscapes-PT07-Diag.apk`
- **Package ID:** `com.blockpuzzle.game.pt07.diag` (`Blockscapes PT-07 Diag`)
- **SHA-256:** `03006049CD7576E02FC4E245BE4FA6C1DC79306A0A2951BFE4A8EDC0C8441DD7`
- **Commercial v2 Configuration:** Exported with `gameplay/engine="v2"`, `gameplay/commercial_campaign=true`, `gameplay/hide_dev_routes=true`, `gameplay/pt07_proto_enabled=true`, `custom_features="player_diag"` (temporary during export only; `project.godot` and `export_presets.cfg` restored cleanly).
