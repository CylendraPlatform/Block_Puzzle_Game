# GP-1 step 2a: Carved Pearl static board and openings, verification evidence

First of the split step 2 PRs (owner approval "Begin GP-1 Step 2 — Carved Pearl Playable
Renderer", with the instruction to split into small reviewable PRs starting with the static
board and gate rendering). Planned next: 2b pieces, 2c animation and feedback, 2d dev route
and integration.

No rule, save, level-data, scoring, navigation or feature-flag change. `gameplay/engine` stays
`legacy`. No player can see the Pearl board yet: only the tests, the screenshot script and the
benchmark set a skin. With no skin set, `BoardViewV2` draws exactly as before.

**Environment:** Windows 10 desktop, Godot 4.7.2 (console build), Intel i9-10920X, NVIDIA RTX 2060.
**Evidence type:** headless tests, windowed desktop renders and a windowed desktop
benchmark. No device, emulator or playtest was used, and no frame rate is claimed.

## What changed

| File | Change |
|---|---|
| `scripts/presentation/theme_tokens.gd` | new `ThemeTokens` resource: Pearl colours and ratios from `design/gate_proto/art_selection` (`TOKENS` and the geometry tokens). Data only |
| `scripts/presentation/board_skin.gd` | new `BoardSkin`: builds the static board once per level, layout or theme into two layers. **Base** (behind the pieces): slab shadows, slab side, recessed well, cell dimples, walls, one channel per opening with its threshold strip, chevron and colour glyph. **Lip** (over the pieces): the frame top face with the openings cut out, its double bevel and the shadow it casts into the recess. It never sees `PuzzleState` or actions |
| `scripts/presentation/board_geometry.gd` | `frame_ratio` (default unchanged `FRAME_RATIO = 0.26`; Pearl sets 0.46) and `opening_rect(gate)`: exactly over `lo..hi`, inset 0.045 cell at each end, through the whole frame band |
| `scripts/game/board_view_v2.gd` | optional `skin` / `set_skin()`. With a skin, the static board comes from the skin layers and the view draws only the dynamic parts (pieces, preview, exits, flashes, blockers, gate lock / counter marks); piece colours come from the tokens. The unskinned path is the original code, moved into `_draw_board()` / `_draw_dynamic()` in the same order |
| `test/test_gp1_geometry.gd` | new test (below); added to the CI headless list |
| `test/shot_gp1.gd`, `test/bench_gp1_board.gd` | evidence scripts (windowed, run by hand) |

## Geometry and gate-alignment test (`test_gp1_geometry.gd`)

Prototype levels A, B and C at four board areas (GameScreen on 360x800, 393x852, 411x891,
and the M31 canvas):

- **Openings:** one per gate. Sampled in the middle of the frame band next to every edge cell,
  the frame is open exactly on the gate's cells `lo..hi` and solid on every other edge cell
  and at the four corners. Just inside each end cell line it is open; on the line it is
  solid (the posts). No edge is open along its full length.
- **Shapes:** every frame and recess polygon triangulates, and no shape is dropped.
- **Touch mapping** on the Pearl geometry: every cell centre maps back to its cell, and
  frame-band points map off the board.
- **Rebuilds:** none across 30 frames of the same level and size; one after a resize; one
  after a level change.
- **Gate alignment through `_gui_input`:** the authored solution of A, B and C is played on the
  skinned view at 360x800 and M31. Each exit is one real drag that commits exactly one EXIT,
  by the right piece, in the right direction, through the right gate, and the level ends
  won. Before every solution step, every piece is dragged 7 cells towards each side where
  the engine offers it no exit, and none of these drags commits an EXIT.
- **No skin:** the Classic frame ratio and `BoardGeometry.fit` layout, and no skin layers.
  Removing a skin restores both.
- **user://** is listed (names, sizes, modification times) before and after and must be
  unchanged. `user://logs/` is excluded because it holds Godot's own console log.
- **Result:** exit code 0, 1,429 checks, 0 failures.
- **Can it fail?** A temporary edit that widened every opening by one cell gave 56 failures
  (exit code 56). The file was restored from a copy and the edit is not in the branch.

## Full regression

`regression.log`: 30 scripts run one at a time (they share `user://`): the 26 CI headless
scripts, `test_board_geometry_core`, the new `test_gp1_geometry`, `test_classic_equivalence`
(the classic-compat job) and `proto_gates_check`. All exit 0.

## Screenshots

`design/gate_proto/gp1_step2a/` (a `.gdignore` folder, so not imported or exported), made by
`test/shot_gp1.gd` in a desktop window:

- `<size>_proto_<a|b|c>.png` for 360x800, 393x852, 411x891 and `m31-720x1560`;
- `contact_sheet.png`: A, B and C (rows) at the three phone sizes (columns), cropped to the board.

They show the board in the area GameScreen gives it. The HUD is not drawn, because the route
comes in step 2d. **Pieces are still the current flat pieces** (in the Pearl colours); the
extruded Pearl pieces are step 2b.

## Performance (`bench_gp1_board.log`)

Desktop, windowed, M31 board area (662x983), A, B and C, 120 redraws each, 5 interleaved
rounds per mode. Baseline = the current unskinned board on the same levels.

| | Baseline (no skin) | Carved Pearl |
|---|---|---|
| `BoardViewV2._draw` script time per redraw, median | 1731.7 µs | 655.2 µs |
| Skin layer redraws during the 120 timed frames | — | 0 (retained) |
| Engine draw calls per frame, median (A / B / C) | 36 / 50 / 71 | 181 / 211 / 313 |
| Primitives per frame, median (A / B / C) | 3122 / 3410 / 5132 | 9347 / 9566 / 13282 |
| Skin build per level, median / max | — | 2.75 ms / 6.2 ms |

**Reading:**
- Per-frame script work fell to about 38 % of the baseline, because the static board is built
  once and replayed by the engine.
- The renderer does more GPU-side work: about 4x the draw calls and 3x the primitives. About
  half of the extra draw calls come from the 1 px antialiased outlines that smooth every
  filled shape. Without them, a trial run measured 103 draw calls and 4,094 primitives for
  level B. The outlines are kept because `draw_polygon` itself is not antialiased; a side-by-side render
  without them was not made, so dropping them is an open option if the device needs it.
- The build time (≤ 6.2 ms) is well inside the plan's 50 ms desktop budget.
- These are desktop numbers. Whether 180-310 draw calls hold 60 fps on the Galaxy M31 is
  **not known**. If the device profile misses the budget, the plan's fallback applies: bake
  the two layers into textures once per level (two textured draws per frame).

## Deviations from the written spec (for review)

- **Static layers are retained draw commands, not baked textures.** The plan text says bake
  into textures through a `SubViewport`. Retained commands give the same "build once, no
  per-frame building" behaviour on the script side with less risk (alpha and premultiply
  handling in a transparent viewport). Texture baking stays the fallback, as noted above.
- **Ratios follow the approved concept (`art_selection`), not the older `ART_SPEC.md` v1
  numbers.** Examples: a frame band of 0.46 cells rather than 0.42; the channel darkens
  outwards, as in the concept renders ("falls away into shadow"), where `ART_SPEC.md` says it
  is darkest at the board edge.
- **Soft shadows are approximated** by six stacked translucent shapes, not a real blur.
- **Posts** are formed by the frame bevel wrapping the opening's jambs. There is no separate
  post highlight shape.

## Not covered

- Device, emulator or human testing; frame rate.
- Pieces, drag lift, aligned-door highlight, bump, exit under the lip, door pulse, win
  presentation (steps 2b and 2c). An exiting piece currently slides under the lip and fades
  as before; it is not yet cropped at the frame's outer edge.
- Lock and counter gate looks in Pearl: the view still draws the existing marks on the
  opening. The prototype levels have no such gates.
- Glyph size (0.075 cell, as in the concept) is small at 360 pt (about 4 px radius). It needs
  a check on a phone.
