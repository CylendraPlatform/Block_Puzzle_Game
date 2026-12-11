# GP-1 step 2d: Gate Prototype route and integration, verification evidence

Last of the split step 2 PRs. It is stacked on step 2c (PR #34): its base is
`feat/gp1-pearl-motion`, so its diff shows only the route and integration work, plus two fixes
to the 2b and 2c rendering that the route's smoke run exposed.

**Unchanged:**
- Classic levels, Classic progress files and the save format;
- `gameplay/engine` stays `legacy`, scoring and the player-facing menu are as before;
- no signed build and no signing setting change; no device was used.

**Environment:** Windows 10 desktop, Godot 4.7.2 (console build), Intel i9-10920X, NVIDIA RTX 2060.
**Evidence type:** headless tests, and windowed desktop runs (the route smoke run and the layout test).
No device, emulator or human playtest was used, and no frame rate is claimed.

## What changed

**Route (dev only):**
- `scripts/ui/main_menu.gd`:
  - a "Gate Prototype" button, shown only when `DevAccess.enabled()` (editor, debug export or `--dev`);
  - the four QA entries now sit two per row, so the dev stack fits the 360x800 safe area with the extra button;
  - Play and Levels reset the launch context.
- `scripts/game/game_launch.gd` (new): the launch context. `GameScreen` reads it once (`take()`), so the next Play is Classic again. `open_proto_store()` opens `ProgressStore` on `user://gate_proto/`.
- `scripts/core/campaign_catalog.gd`: the `GATE_PROTO` campaign, built from `levels_v2/gate_proto/` (A, B, C, ids `proto-a` to `proto-c`, par from `authored_metrics`, entry titles such as "Prototype A — First Door"). It is not part of Classic, Chapter 1 or the level select.
- `levels_v2/gate_proto/proto_{a,b,c}.json`: byte copies of the design levels. `proto_gates_check.gd` now fails if they drift from the design files.
- `scripts/game/game_screen.gd`, for `GATE_PROTO` only:
  - the isolated store and `record_completion(GATE_PROTO, …)`;
  - the Carved Pearl board through the appearance setting;
  - a light haptic tick on `door_pulsed`;
  - no analytics events and no interstitial;
  - Levels goes to the menu.

  Classic is unchanged.
- `export_presets.cfg`: `levels_v2/gate_proto/*.json` added to the include filter, so debug APKs carry the levels. Only the include filter changed.

**Appearance:**
- `scripts/presentation/theme_registry.gd` (new): maps theme ids to tokens. `resolve()` gives Carved Pearl for an unknown id, or one not available yet.
- `scripts/presentation/theme_tokens.gd`: `midnight_glass()`, the palette from the art selection only, `available = false`.
- `scripts/core/settings.gd`: `appearance`, default `carved_pearl`, saved in `settings.save` beside the existing keys. A bad value in the file loads as Pearl, and older builds ignore the key.
- `scripts/ui/settings_ui.gd`: a dev-only Appearance row, with Midnight Glass greyed out as "coming later".
- Changing the setting rebuilds only the board drawing. The session, undo history, move count and level stay as they are.

**Fixes to 2b and 2c found by the smoke run:**
- **Win card covered by the board:** the frame lip and the effects layer used `z_index` 2 and 3. `z_index` ranks across the whole canvas, so they drew over GameScreen's win card. Layering is now by child order only, and the held piece is moved last among the pieces.
- **Pieces drawn as single cells:** at the 411x891 board area, proto C's L and bars drew as one cell. `piece_outline` unioned per-cell rectangles that only touch, and at about 10 % of cell sizes Clipper left them apart. Each joined pair is now bridged by a thin connector inside the piece, and cells are merged in connected order.

## Tests

| Script | Result |
|---|---|
| `test_gp1_isolation.gd` (new) | exit code 0, 68 checks, 0 failures |
| `test_appearance.gd` (new) | exit code 0, 21 checks, 0 failures |
| `test_gp1_geometry.gd` | exit code 0, 1,798 checks, 0 failures |
| `test_layout.gd` (windowed) | exit code 0, 85 screenshots, 0 failures |
| `shot_gp1_route.gd` (windowed smoke run) | exit code 0, 30 screenshots, 0 failures |

- **`test_gp1_isolation`:**
  - the menu button is shown only in dev mode, opens GameScreen and sets the context;
  - the context resets after GameScreen takes it;
  - `GATE_PROTO` lists A, B and C, and Classic does not;
  - a plain GameScreen stays Classic and unskinned;
  - A, B and C are played to a win through GameScreen, with an appearance switch mid-B and a Restart mid-C;
  - each win is saved and found in `user://gate_proto/`;
  - no analytics event is logged on the route;
  - every other file in `user://` is byte-identical before and after;
  - only save files are written under `gate_proto/`;
  - `settings.save` is restored.
- **`test_appearance`:**
  - registry fallback;
  - the key is saved beside the other settings and reloads;
  - unknown or non-string values load as Pearl, and the setter refuses unknown ids;
  - a mid-level theme change rebuilds the board but keeps the state, moves, undo depth and level, and Undo still works afterwards;
  - the dev-only row, with Midnight Glass greyed out.
- **`test_gp1_geometry`**, new checks:
  - every piece of A, B and C is whole at every cell size from 20 to 130 px in 0.1 px steps;
  - wherever the old outline was whole, the new one matches it within 1 px;
  - board layers and pieces use no `z_index`;
  - the held piece is drawn last.

**Can they fail?**
- **Prototype on the real store:** making the prototype use the real store gave 4 failures (exit code 4).
- **Appearance never rebuilds:** making it return early always gave 1 failure.
- **Old outline code:** with the old `piece_outline`, the size sweep failed for every multi-cell piece, at 106 of 1,101 sizes each.
- **Restores:** each file was restored from a copy afterwards, and the restore was checked with grep.
- **One side effect:** the "real store" run wrote prototype wins into this machine's desktop `user://` progress files. They were restored byte-for-byte from a snapshot taken just before, and a diff confirmed it. The same snapshot diff was clean after every later run.

**Desktop smoke run (`test/shot_gp1_route.gd`):**
- At 360x800, 393x852 and 411x891, with the safe-area insets `test_layout` uses, the run opens the main menu in dev mode and presses Gate Prototype, a real scene change.
- It then plays A, B and C with drags sent to the board's input, in real time. Each level is won in par: 2, 6 and 9 moves, 3 stars, saved.
- The shots are in `design/gate_proto/gp1_step2d/`; `contact_sheet.png` holds the dev menu, A start, B mid, C start, C mid and the C win card per size.

## Full regression

`regression.log`: 32 scripts (the 30 from step 2c plus the two new ones), run one at a time on
head `7dbc8c5` plus the final working tree. Every script exited 0 (`TOTAL_FAILED_SCRIPTS=0 of 32`),
including:
- `validate_all`: 100 levels, 0 failures;
- `test_classic_equivalence`: 81,771 compared states, 0 failures;
- `proto_gates_check`: now also checks the `levels_v2` copies.

The desktop `user://` folder was byte-identical to a snapshot taken before the run.

## Code review

A reviewer agent read the diff and its callers. It found no critical or high issues.

Taken:
- the tests restore the Progress store, `DevAccess.force` and the transient Settings fields;
- the isolation test asserts that no analytics events are logged;
- `piece_outline` guards an empty cell list, and the outline shape check above was added;
- Play and Levels reset the launch context.

Fixed after the integration audit (finding B2, `docs/qa/gp1_step2_integration/`):
- **Tests on real files:** the three route tests used to delete and rewrite the real `user://gate_proto/` and `user://settings.save`, restoring them from memory at the end. A crash mid-test could lose both. They now redirect to test-only paths for the whole run:
  - `GameLaunch.proto_store_dir` and `Settings.save_path` are new seams; both default to the real paths.
  - `test_gp1_isolation` also swaps in a stand-in Classic store, `user://gp1_iso_sentinel/`. A prototype win leaking into Classic lands there and fails the test, so the developer's real progress is never written.
  - Each test checks that the real files are byte-identical afterwards.

Left, with reasons:
- **Release builds:** the export include filter ships the three prototype JSON files in release builds too. They are unreachable there, because the button is dev-only. A separate release preset would be needed to drop them.
- **Replaying a level:** a dev cannot pick an already-won prototype level; the route resumes at the highest unlocked one.

## Deviations and limitations

- **Tokens as code:** the plan named `.tres` token files. The tokens are built in code instead (`ThemeTokens.carved_pearl()` and `midnight_glass()`), with the same values. This avoids hand-edited resources while there is a single real theme.
- **Haptic tick not tested:** the tick on `door_pulsed` is wired but not tested, and a desktop has no vibration.
- **Not benchmarked again:** the layering change and the outline connectors were not benchmarked again; the step 2c numbers stand.
- **Win replay:** a skinned view given an already-won state still plays the win once (see 2c). No route shows an already-won state.
- **No device evidence:** no Galaxy M31 install, profiler run or owner playtest. Those need exclusive device access and the owner.
