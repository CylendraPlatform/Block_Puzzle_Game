# GP-1 step 2b: Carved Pearl pieces, verification evidence

Second of the split step 2 PRs. It is stacked on step 2a (PR #32): its base is
`feat/gp1-pearl-static`, so its diff shows only the piece work. Next: 2c animation and
feedback, then 2d dev route and integration.

No rule, save, level-data, scoring, navigation or feature-flag change; `gameplay/engine` stays
`legacy`. Only tests and evidence scripts set a skin. With no skin, `BoardViewV2` draws as
before and creates no sprites.

**Environment:** Windows 10 desktop, Godot 4.7.2 (console build), Intel i9-10920X, NVIDIA RTX 2060.
**Evidence type:** headless tests, windowed desktop renders and a windowed desktop benchmark.
No device, emulator or playtest was used, and no frame rate is claimed.

## What changed

| File | Change |
|---|---|
| `scripts/presentation/board_skin.gd` | `PieceSprite` node and piece building. One drawing per piece, built once per level or layout in the piece's own coordinates, at rest and lifted. Each drawing has an ambient and a contact shadow, a side face (the body swept down by its thickness), a top face with a vertical gradient, a sheen along the top of every arm, a bevel, a specular lip on upward edges, and an embossed colour glyph on the cell with most neighbours. The outline is the union of the piece's cells, inset only on free sides (seamless L / T joins), with convex corners rounded and concave corners softened |
| `scripts/presentation/theme_tokens.gd` | piece tokens: inset 0.075 c, radius 0.22 c, thickness 0.11 c, lifted shadow x1.5 (`art_selection` / `ART_SPEC.md`) |
| `scripts/game/board_view_v2.gd` | skinned path only: one sprite per piece between the base and lip layers (the lip has a higher z-index, so pieces pass under it). `_sync_piece_sprites()` runs each frame from `_process`. It moves each sprite using the values the unskinned drawing uses (eased position, drag offset, exit slide and fade, reveal state), lifts the dragged piece above the others, and hides inactive pieces. The view no longer draws pieces itself when skinned; the drag-preview ghost, blockers, hidden pieces and event flashes are drawn as before |
| `test/test_gp1_geometry.gd` | piece section (below) |
| `test/shot_gp1.gd` | adds a mid-drag shot per size |

## Tests (`test_gp1_geometry.gd`, piece section)

A, B and C at the 360x800 and M31 board areas:

- **Sprites:** one per piece, and every piece body triangulates.
- **Body shape:** the body covers every cell centre of the piece. Every join between
  neighbouring cells is filled, so there is no seam inside L and T shapes. Every free side is
  inset by 0.075 cell: 1 px inside the inset is body, 1 px outside is not.
- **Placement:** each sprite sits exactly on its piece's `pos` cell, rests unlifted, and is
  drawn under the frame lip (child order and z-index).
- **Motion on proto A:**
  - a resting sprite is not redrawn across 30 frames;
  - a drag lifts the piece (`lifted`, z-index 1), and the sprite follows the finger;
  - releasing drops the piece back;
  - after an exit the sprite slides towards the door while fading, then is hidden.
- The opening, alignment and unskinned sections from step 2a still pass. Unskinned views
  create no piece sprites.

**Result:** exit code 0, 1,703 checks, 0 failures (274 of them in the piece section).

**Can it fail?** A temporary edit that inset every right side, including joined ones, gave 50
failures (exit code 50). The file was restored from a copy.

## Full regression

`regression.log`: 30 scripts run one at a time, on head `c800652` plus the working tree.
Every script exited 0 (`TOTAL_FAILED_SCRIPTS=0 of 30`). This includes `validate_all` (100
levels, 0 failures) and `test_classic_equivalence`, which compared 81,771 states across the
100 Classic levels with 0 failures.

## Screenshots

`design/gate_proto/gp1_step2b/` (a `.gdignore` folder), made by `test/shot_gp1.gd` in a
desktop window:

- `<size>_proto_<a|b|c>.png` for 360x800, 393x852, 411x891 and `m31-720x1560`;
- `<size>_proto_c_dragging.png`: the blue T held and pulled 0.45 cell left, showing the
  lifted look (larger, softer shadow; drawn above the other pieces);
- `contact_sheet.png`: A, B, C and the drag shot (rows) at the three phone sizes (columns);
- `closeup_m31_proto_c.png` and `closeup_m31_proto_c_dragging.png`: board crops at the M31
  canvas.

The HUD is not drawn, because the route comes in step 2d.

## Performance (`bench_gp1_board.log`)

Desktop, windowed, M31 board area, A, B and C, 120 redraws each, 5 interleaved rounds per
mode. Baseline = the current unskinned board.

| | Baseline (no skin) | Carved Pearl, step 2b |
|---|---|---|
| `BoardViewV2._draw` script time per redraw, median | 1494.8 µs | 110.0 µs |
| Board layer redraws during the timed frames | — | 0 |
| Engine draw calls per frame, median (A / B / C) | 36 / 50 / 71 | 201 / 271 / 397 |
| Primitives per frame, median (A / B / C) | 3122 / 3410 / 5132 | 10905 / 14280 / 22129 |
| Skin build per level (board and pieces), median / max | — | 6.5 ms / 19.7 ms |

**Reading:**
- Script work per redraw is now about 7 % of the baseline: the pieces are retained sprites,
  so `_draw` no longer builds piece polygons. The sprite placement in `_process` is not
  included in this timing; it sets a position, an alpha and two flags per piece.
- GPU-side work rose again with the pieces: up to 397 draw calls and 22,000 primitives
  (level C, 4 pieces), against 71 and 5,132 for the baseline.
- The build stays inside the plan's 50 ms desktop budget.
- Whether this holds 60 fps on the Galaxy M31 is **not known**. It needs a profiler run with
  exclusive device access. The plan's fallback is to bake the base, the lip and each piece
  into textures. That would give 2 + N textured draws per frame, and the sprites already
  have the right structure for it (one node per piece, moved and never redrawn).

## Deviations and limitations

- Shadows and the sheen are stacked translucent shapes, not a real blur.
- The lifted look changes only the shadow (x1.5, as specified); there is no scale change.
- The drag-preview ghost is still the old flat silhouette at 15 % alpha, in the Pearl colour.
- An exiting piece still slides and fades as before. It passes under the frame lip, but
  beyond the frame's outer edge it is not cropped yet (step 2c), so the last, mostly
  transparent part of the slide can show over the page.
- Hidden (unrevealed) pieces still use the old "?" tile; the prototype levels have none.
- No device, emulator or human testing, and no frame rate.
