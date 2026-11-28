# GP-1 step 2c: Carved Pearl motion and feedback, verification evidence

Third of the split step 2 PRs. It is stacked on step 2b (PR #33): its base is
`feat/gp1-pearl-pieces`, so its diff shows only the feedback work. Next: 2d (dev route and
integration).

No rule, save, level-data, scoring, navigation or feature-flag change; `gameplay/engine` stays
`legacy`. Every new behaviour runs only when the board has a skin. With no skin, `BoardViewV2`
draws, moves and times everything exactly as before. The move and exit step times
(`STEP_MOVE`, `STEP_EXIT`) are unchanged, as the plan requires.

**Environment:** Windows 10 desktop, Godot 4.7.2 (console build), Intel i9-10920X, NVIDIA RTX 2060.
**Evidence type:** headless tests, windowed desktop renders, and a windowed desktop benchmark.
No device, emulator or playtest was used, and no frame rate is claimed.

## What changed

| ART_SPEC row | What the skinned board does now |
|---|---|
| Exit | The piece slides on from where the finger let go, with ease-in, through its opening. Piece sprites sit in a clip box the size of the frame, so the piece is cropped at the frame's outer edge. It passes under the lip on the way and leaves fully cropped. There is no fade. Total time is still `STEP_EXIT` (0.34 s). |
| Blocked (frame or wrong door) | A drag pushed past its last legal position gives at most 0.08 cell (a saturating rubber band). Releasing after a press into the obstacle gives a bump: about 4 pt toward it and back, over 80 ms. |
| Move / release | A released piece eases on from the release point to its landing (or back to its cell), instead of jumping. The existing ease speed is unchanged. |
| Aligned hint | While a piece is held, the threshold strip of each door it can leave through right now brightens 20 %, with a 120 ms fade. Once a drag axis is chosen, only doors on that axis stay lit. "Can leave" means the engine offers that EXIT: colour, lock and counter rules and a clear path all apply. |
| Door pulse | When an exit finishes, a halo in the door colour (0.3 cell spread, 8 layers) fades from full to 0 over 250 ms, eased out. `door_pulsed(gate_id)` is emitted so the controller can add the haptic tick in 2d. |
| Win | After the winning move's steps and exit, every door pulses in turn (80 ms apart). A warm gold rim glow and a brief brightening of the well play over 0.45 s. `transition_active()` stays true until this has played, so GameScreen's win card waits for it. |

Files:
- `scripts/game/board_view_v2.gd`: all of the above, skinned path only. It also caches `_limits()` per drag, which drops repeated `legal_actions` calls from the per-frame drag path. Adds `sprite_origin()`, `piece_clip_rect()`, `alignment()`, `active_pulses()`, `exit_distance()` and `win_duration()` for tests and diagnostics.
- `scripts/presentation/board_skin.gd`: builds, once per level or layout, the looks the view draws (per-door threshold shape, door colour and halo layers; the well outline and shape). The skin still never sees state.
- `scripts/presentation/theme_tokens.gd`: `align_boost`, `pulse_blur`, `pulse_alpha`, `glow`.
- `test/test_gp1_geometry.gd`: feedback checks (below).
- `test/shot_gp1.gd`: four feedback shots per size, with the view's clock driven by hand for fixed moments. Output now goes to `build/qa/gp1_step2c/`.

## Tests (`test_gp1_geometry.gd`)

New or changed checks:
- **Crop:** sprites live in a clip box equal to the frame rect, under the lip, and the box takes no input.
- **Every authored exit:** on A, B and C at the 360x800 and M31 board areas, each solution exit is a real drag through `_gui_input`. For each one, the exit:
  - names its own door;
  - ends with the sprite and its shadows fully outside the clip box.
- **Proto A exit and win:** checks the following:
  - the sliding piece stays opaque;
  - the exit pulses its own door first;
  - the win then pulses every door once;
  - the transition is held during the win and released after it, with no pulse left.
- **Aligned hint:** the aligned door's threshold is half lit at 60 ms and fully lit at 180 ms. No other threshold lights. Dragging along the other axis turns it off.
- **Press (proto C):** pressing into a wall or the frame gives between 0.5 px and 0.08 cell. Release starts a bump, which ends after 80 ms, and the piece settles back on its cell.
- **Release (proto C):** one frame after release, the piece is still between the finger and its landing; it lands within 1 s.

**Result:** exit code 0, 1,766 checks, 0 failures (step 2b: 1,703).

**Can it fail?** Removing the shadow margin from `exit_distance` gave 16 failures (exit code 16): "exit ends with the sprite fully cropped". The file was restored from a copy, and the restore was checked with grep.

## Full regression

`regression.log`: 30 scripts run one at a time on head `6cf37f1` plus the working tree, after
the review fixes. Every script exited 0 (`TOTAL_FAILED_SCRIPTS=0 of 30`), including:
- `validate_all`: 100 levels, 0 failures;
- `test_gp1_geometry`: 1,766 checks, 0 failures;
- `test_classic_equivalence`: 81,771 compared states, 0 failures.

## Screenshots

`design/gate_proto/gp1_step2c/` (inside the `.gdignore` design folder), made by `test/shot_gp1.gd` in a desktop window. Proto A, with red held next to its door, then leaving:

- `<size>_proto_a_aligned.png`: red held and pulled 0.25 cell toward its door, threshold lit;
- `<size>_proto_a_exit_mid.png`: red 0.29 s into its exit, entering the opening under the lip;
- `<size>_proto_a_door_pulse.png`: just after the exit, the door halo at its strongest and the win starting;
- `<size>_proto_a_win_glow.png`: the win rim glow near its peak;
- `contact_sheet.png`: rows are those four moments; columns are 360x800, 393x852 and 411x891;
- `closeup_m31_door_feedback.png`: the door side at the M31 canvas, same four moments.

The bump and the rubber band are motion only; tests cover them, not stills. The board renders without feedback are unchanged from step 2b.

## Performance (`bench_gp1_board.log`)

This is the same benchmark as in 2b: the board at rest, with no feedback playing.

| | Baseline (no skin) | Pearl 2b | Pearl 2c |
|---|---|---|---|
| `_draw` µs per redraw, median | 1498.1 | 110.0 | 124.6 |
| Draw calls per frame (A / B / C) | 36 / 50 / 71 | 201 / 271 / 397 | 201 / 271 / 397 |
| Primitives per frame (A / B / C) | 3122 / 3410 / 5132 | 10905 / 14280 / 22129 | 10905 / 14280 / 22129 |
| Skin build, median / max | — | 6.5 / 19.7 ms | 9.5 / 17.7 ms |

- At rest, 2c adds no draw calls.
- The higher `_draw` time is the threshold loop plus run-to-run noise.
- Builds stay within the 50 ms desktop budget.
- While feedback plays, extra polygons are drawn: a lit threshold is 1 polygon per door, a door pulse is 8, and the win adds 1 + 3 polylines. That cost was **not benchmarked** here.
- Frame rate on the Galaxy M31 is still **not known**; it needs a profiler run with exclusive device access.

## Code review

A reviewer agent read the diff and its callers. It found no critical or high issues. Taken
before commit:
- **Exit pulse gate:** comes from the committed action's `gate_id`, saved with the release point. The span match remains only as a fallback for callers that note an exit without a drag.
- **Fresh `show_state`** (load or restart, without `keep_exits`): drops any leftover bump or pulse.
- **`set_locked(true)`:** clears the per-drag limits cache and door list.
- **Per-frame allocation:** door pulses are filtered in place. The threshold fades are skipped when nothing is lit or held.

Left as is, and listed under limitations: a skinned view given an already-won state plays the win presentation once.

## Deviations and limitations

- **Win replay:** showing an already-won state on a skinned view (for example a QA loader) plays the win presentation, and `transition_active()` stays true for about 0.45 s. No route does that yet; 2d decides whether to arm the win only from `begin_transition`.

- **Exit timing:** ART_SPEC asks for 180 ms after the piece reaches the frame. The exit here keeps the existing 0.34 s total, ease-in, because the plan keeps `STEP_EXIT` unless the owner asks. Moves keep the existing exponential ease, not the spec's 90 ms per cell with ease-out cubic, for the same reason.
- **Glow and pulse look:** the win glow and the door halo are stacked translucent shapes, not a real blur.
- **Aligned hint rule:** it uses the engine's legal exits. A piece lined up with its door but blocked on the way does not light the door.
- **Bump amplitude** is `max(3 px, 0.06 cell)`. That is about 4 pt on a phone, but the size is in pixels, not points.
- **Reduced motion** is still planned for later, as the plan says.
- **Not wired yet:** haptics on `door_pulsed`, the audio hooks and the route come in 2d.
- **No device, emulator or human testing**, and no frame rate.
