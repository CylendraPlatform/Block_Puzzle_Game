# R2 State-True Rendering

Status: draft for owner review. Scope is R2 in `docs/commercial/06_IMPLEMENTATION_ROADMAP.md`
(matrix items M-01 to M-05 and M-08, the M-06 assessment, and decision D8). Base: `main` at
`a3490fe` (PR #41 merged).

This PR changes how the Carved Pearl board draws doors, and adds cues and a text line that
explain them. It does not change puzzle rules, the engine, the solver, the save format, Classic
levels, any shipped level file, monetization, signing or the `gameplay/engine` flag. Advanced
mechanics still have no player route. They become reachable in R3, and the D8 release rule
stays in force until then.

## 1. Rule: the view holds no gameplay state

Everything drawn for a door or a hidden piece comes from one function, `GateLook.describe(definition,
gate, state)` (`scripts/presentation/gate_look.gd`), applied to the view's shown state. That
function reads only the definition, the `PuzzleState` it is given, and the engine's own helpers:
`GateRules.scheduled_color`, `GateRules.classify` and `Conditions.satisfied`. It stores nothing.

The view's shown state is the authoritative state once the presentation queue has played. When
the move step finishes, the shown state takes the new piece `active` flags and `event_counters`,
so exit-based requirement chips tick together with the exit, before the count or unlock steps. The
queue (M1.2) holds the picture back while a move or event animates. So a door changes colour
when the move step plays, and it unlocks when the unlock step plays, never before.
`test_r2_state_rendering` checks both moments.

## 2. Source-to-render mapping

| Mechanic | Engine source (state field, rule) | What the Pearl board draws | Where | Accessibility cue (not colour alone) |
|---|---|---|---|---|
| Colour-switch gate (M-01) | `gates[id].phase`, set to `move_number % len(color_schedule)` on every commit (`PuzzleEngine._resolve`; checked by `_state_problem`). Acceptance is `scheduled_color(gate, phase)` (`_matching_gates`) | Door strip and channel tint in the current colour, plus that colour's symbol. A "next" chip shows the colour after the next move: a coloured ring, a white symbol and an arrow. The text line under the board reads "switches colour every move: now red (circle), next blue (square)" | `BoardSkin.draw_doors` (doors layer), `BoardViewV2._draw_cues` (cues layer), `GameScreen._gate_note` | Current symbol on the door; next symbol on the chip; the text names both colours and both symbols |
| Locked gate (M-02) | `gates[id].mode == "LOCKED"` | Darkened door tint, a bar across the channel instead of the open chevron, and a padlock on the bar. The unlock step flashes an open padlock, after which the door switches to the open look | doors layer, cues layer, `_draw_flashes` | Shape: bar against chevron, and the padlock. The tint is only a second cue |
| Counter gate (M-03) | `gates[id].counter_remaining`, decremented by `decrement_counter` triggers | Navy count chip with the live value, beside the opening (not on the padlock), plus one requirement chip per decrementing trigger. The text reads "locked until its count reaches 0 (2 left); it counts down once when red block 1 leaves; ..." | cues layer, text line | Number and text |
| `unlock_when` (M-04) | `gate.unlock_when` tree (`all` / `any`, nested), evaluated by `Conditions.satisfied` against `pieces[].active` and `event_counters` | One requirement chip per condition leaf. A piece leaf shows the piece colour, its symbol and a marker number; the same number is drawn on that piece. A colour count shows "have/need". A leaf that holds gets a tick. Siblings are joined by "+" (all) or "or" (any), and each nested group is drawn in brackets, so the chip row reads in exactly the authored structure. A row too long for the band beside its door is drawn in the compact form instead (see Cue layout). The text reads "locked until green block 3 leaves or (red block 1 leaves and blue block 2 leaves)" | cues layer, text line | Symbols, numbers, "+", "or" and brackets, plus the full sentence |
| Trigger-opened locked gate | A locked gate with no own mechanism, opened by `unlock_gate` triggers | Same as `unlock_when`, joined by "or" (any one trigger opens it) | cues layer, text line | as above |
| Hidden piece (M-05) | `pieces[id].revealed == false` until a `reveal_piece` trigger fires. Hidden pieces cannot move or exit | Piece sprite not drawn (unchanged). Text: "Hidden block appears when blue block 1 leaves." The source piece carries its marker number | view (unchanged), cues layer, text line | Number and text |
| Blocker `counter_remaining` (M-06) | Stored, validated and part of the state key; never decremented | Nothing (unchanged): the value never changes, so there is nothing true to show. See the assessment | none | n/a |

Where a door accepts several colours without switching (td36 dev levels only), the strip uses a
neutral tray tone and shows every accepted colour's symbol in that colour. Before R2 it showed
only the first colour.

### State the board cannot show

None of the supported mechanics has state that the Pearl board cannot show. Two limits are
deliberate:

- The unskinned board, used by the Classic v2 dev route and QA routes, is unchanged. It already
  drew the phase colour, the dimming, the padlock and the badge, but it draws no symbols on doors
  or pieces. It is not a player route.
- A condition kind that the engine does not support is drawn as an "unknown" chip, and its text
  reads "an unsupported condition holds". The validator rejects such levels, so this does not
  occur in valid content.

### Cue layout (R2-V01, owner review of PR #42)

The owner's review of the committed screenshots found the chip row of a nested condition running
off the frame band at 360×800 and stacking down the right margin, and chips crowded against the
doorway at 393×852. The layout rules in `BoardViewV2` (`_cue_lanes`, `_place_chips`) are now:

- **One row per door, on the frame band, beside its door.** Each frame side is a lane: the band's
  middle line, between the board's corners (the rounded frame corners are left alone). Every
  door's opening, plus a clearance of `max(6, r × 0.5)` px for its posts and art, is taken
  before any chip is placed. A row starts right after or ends right before its door's
  clearance, on the side with more room.
- **Bounded.** A row is placed only where it fits wholly inside its lane without touching a
  taken stretch. Rows of different doors stay 1.5 chip radii apart, so one door's row never reads
  as part of another's. Doors nearest a corner are placed first, because they have the least
  room.
- **Compact form when the full row does not fit.** The row becomes the live-state chips
  (next colour, count) followed by one "more" chip (three dots on navy). If that does not fit
  either, the next/count chips alone, then the "more" chip alone. A partial requirement row is
  never drawn. The full condition, with its brackets, is always in the note under the board.
- **Corner fallback for short rows only.** A row with no requirement chips (next, count, more)
  whose own side has no room goes on the neighbouring band, starting at the corner nearest the
  door (for example the 1-row adv-003 board, whose right door takes its whole side). A
  requirement row never leaves its door's side.
- **Chip size from the band.** The radius is `clamp(band × 0.5 − 1, 11, 20)` px, so a chip sits
  inside the band. A requirement chip's symbol sits on top and its label is centred under it;
  when the label is wider than the circle holds, the chip becomes a pill along a horizontal row,
  and on a vertical row (where it cannot widen) the row goes compact. When the band cannot hold an 11 px chip (a board drawn very small), no chips
  are drawn: padlocks stay and the note carries every condition.
- **The note never squeezes the board.** `GameScreen` caps the note area at 22 % of the screen
  height; longer text scrolls inside it.

Grouping is kept either way: a full row draws the authored structure with "+", "or" and
brackets; the compact form defers to the note, which writes the same structure in words with
brackets. The chips, the note and the markers all come from the same `GateLook` description of
the shown snapshot, so the compact form changes only what is drawn, never what is true.

## 3. Pre-R2 defects fixed

| Defect (audit, VERIFIED) | Fix |
|---|---|
| The Pearl door colour and symbol were baked from `accept[0]` when the layout was built; `phase` was never read. A switching door always showed red | Door looks are built per (colours, locked) and chosen every frame from `GateLook`. The doors layer redraws when the shown gate state changes |
| No next-colour cue | "next" chip and text |
| A locked door showed only the view's padlock: no dimming and no shape change | Locked look: darkened tint, a bar instead of the chevron, and a padlock |
| The counter badge sat on the same centre as the padlock | The count chip moved to the frame band beside the opening |
| No `unlock_when` cue | Requirement chips, markers and text |
| The validator accepted a hidden piece that nothing reveals | `CampaignRules.check` (below) |

A static, open, single-colour door draws exactly as before, with the same ops in the same order.
Chapter 1 and the gate prototype levels get no cues and no text, and `test_r2_state_rendering`
checks this.

## 4. Campaign content rules (M-05, M-06)

`scripts/core/campaign_rules.gd` (`CampaignRules.check`) adds rules for new commercial campaign
content. `LevelValidator` is unchanged, so every existing file still parses.

- `HIDDEN_WITHOUT_REVEAL`: each hidden piece needs a `reveal_piece` trigger whose condition can
  hold without that piece leaving. A `piece_exited` condition must name another existing piece.
  A `color_exits_at_least` condition needs at least that many other pieces of the colour. An
  `all` needs every branch possible; an `any` needs at least one. A piece the condition depends
  on counts only if it is visible or has a usable reveal itself, so a chain (blue reveals orange,
  orange reveals green) passes and a cycle (green waits on orange, orange on green) is rejected.
- `DEPRECATED_FIELD`: a blocker that sets `counter_remaining` (OI-5).
- `CampaignRules.solver_reveals(definition)` runs SolverV2 and replays the solution to confirm
  which hidden pieces it reveals. It is used for solver compatibility checks.

`test/proto_gates_check.gd` applies `CampaignRules.check` to every level it checks (the gate
prototype folder and `design/chapter1/levels/`), so CI enforces it. Shipped files pass
unchanged. No level file was edited.

Not covered: a reveal whose condition is possible in principle but unreachable in a particular
layout. The static rule cannot see that. The solver check catches it for required pieces (the
level is unsolvable). For an optional hidden piece, only a playtest or a solver run per level
would show it.

## 5. Accessibility (M-08)

- Every coloured element carries its colour's symbol: pieces (unchanged), doors in every phase
  and lock state, next chips, requirement chips and markers. `test_r2_state_rendering` checks
  every cue on every advanced level at three view sizes.
- Simulated colour-blindness (Machado 2009, protanopia, deuteranopia and tritanopia) finds piece
  colour pairs that collapse. The test logs those pairs and the symbols that tell them apart.
  Renders with each simulation are in `docs/qa/r2/`.
- Contrast (WCAG 2): requirement chip ink is white or navy, whichever contrasts more with the
  fill (≥ 3:1 for every colour; ≥ 4.5:1 on the pale "met" fill). White on navy count and next
  chips is ≥ 4.5:1.
- Size: the cue radius is `clamp(band × 0.5 − 1, 11, 20)` px (it fills the frame band), and cue
  text is at least 11 px. Below an 11 px radius no chips are drawn and the note carries the
  conditions. The text line under the board uses 15 px.
- The compact "more" chip is a shape (three dots), not a colour, and the note it points to is
  plain text.

## 6. Tests and evidence

| Check | Command | Result (desktop Windows, Godot 4.7.2) |
|---|---|---|
| Render against state, every mechanic and phase, after Move, Undo and Restart | `--headless --script res://test/test_r2_state_rendering.gd` | 502 checks, 0 failures, fixed count 501 + sentinel (421 before R2-V01; the new checks are the layout section and the layout fixture). In CI |
| Cue layout (R2-V01) | `_cue_layout` and `_layout_problem` | Every advanced level and the `unlock_when`, trigger and layout fixtures at six view sizes (331×504 to 720×1250): every chip wholly on the frame band and inside the view, clear of the board, the frame corners, every door opening and every other chip, rows of different doors at least 1.5 radii apart, each door's chips next to that door. The layout fixture has a nested condition that fits (checked chip by chip, brackets included), a long nested condition (3 groups, 9 leaves) that must collapse to one "more" chip, and a five-step counter whose compact form keeps its count. A met leaf ticks and Undo restores the row. A view too small for an 11 px chip draws no chips. Every requirement label fits inside its chip outline with its padding; a wide label ("0/12") widens the chip into a pill along a horizontal row. The same layout check runs on every animation frame in `_transition_coherence` |
| Mutations of the layout code | each edit below, rerun, restored | row ignores its lane's ends: 40 failures; old radius (`cell × 0.3`): 40; rows ignore taken stretches: 17; no compact form with count/next: 6; requirement row allowed on the corner band: 5; rows of different doors packed tight: 8; chips drawn on a too-thin band: 1; requirement chip ignores its label width: 3 |
| Mutation: door ignores `phase` | edit `GateLook` line 26 to phase 0, then rerun | 21 failures (restored) |
| Mutation: chip row reversed before the opening | old `_place_chips`, rerun | fails "counter row reads left to right" (restored) |
| Mutation: move step does not apply the exit to the shown state | drop the `active` / `event_counters` copy, rerun | 3 failures: "count step: both requirement chips ticked", and the frame-by-frame coherence check on adv-001 and the `unlock_when` fixture (restored) |
| Mutation: count chip drawn on an open gate | drop `and look["locked"]` in `cue_plan`, rerun | fails "open gate with count 2: no count chip" (restored) |
| Counter chip visibility | `_counter_chip_visibility` | Locked: chip shows the count. Open with a count left: no chip, padlock or note. Undo restores the chip. Valid content cannot open a counter gate above 0 (one unlock source per locked gate; a counter gate opens at 0), so that case is a hand-built `PuzzleState` snapshot shown to the view, never committed, plus the pure `GateLook` mapping |
| No contradictory cues during animation | `_transition_coherence` | adv-001, adv-002, adv-003, `unlock_when` and trigger fixtures played to the win with the solver's solution, Undo after each move, then Restart: every frame (518) checks door look, padlock, count chip, requirement ticks, conditions, markers and the chip layout against the shown snapshot; every move and Undo ends on `PuzzleState` exactly |
| Windowed screenshots, 3 sizes, threshold-strip pixel checks, chip layout and HUD checks, colour-blind renders | `--path . --script res://test/shot_r2_mechanics.gd` (window, not in CI) | 66 PNGs, 466 checks, 0 failures; `user://` unchanged. In every captured frame of the real GameScreen: the layout rules above, every chip inside the window and clear of the HUD bar and the note, and the note within its cap |
| Campaign rules on shipped folders | `proto_gates_check` (both folders) | see the PR |
| Full headless suite and classic-compat | CI list | see the PR |

The strip pixel checks read the strip from a frame with the piece layer hidden. A piece next to
a door casts its shadow over that door's strip. This is the existing Pearl layering and it is
unchanged; the saved PNGs are the unmodified frames.

## 7. Known limitations

- **Desktop only.** No device or emulator run was made for R2 (see the PR). Rendering on Android
  GPUs, ARM-translated emulators and real pixel densities is unverified.
- **Chip size is bounded by the frame band.** At 393×852 a 5-column board gives a 14.3 px radius;
  chips cannot be made larger without leaving the frame. Larger chips would need a cue tray
  outside the frame (above or below the board), which is a layout change for the owner to decide.
- **Long conditions show only the compact chip on the board.** The 7-chip nested condition of
  the `unlock_when` fixture does not fit beside its door at any of the three sizes, so it shows
  "…" and the note spells it out. The same condition beside a door with more room (the layout
  fixture's top door) shows in full at all three sizes.
- **Boards wider than 5 columns at 360 px get no chips.** At 360×800 a 6-column board's band is
  21.9 px, under the 22 px an 11 px chip needs, so only the padlocks and the note show. All
  current advanced levels are 5 columns or fewer. R3 content for small phones should stay within
  5 columns or accept text-only cues.
- **The note scrolls past 22 % of the screen height.** With several long conditions (the layout
  fixture) the end of the note is below the fold until the player scrolls it.
- **Corner placement.** A next/count row whose own side has no room sits on the neighbouring band
  at the corner nearest its door. It is next to the door, but on a different side of the frame.
- The "have/need" label on small chips is at the 11 px floor at 360 px width. It is readable on
  the desktop render; it has not been read on a phone.
- `BoardSkin` falls back to polygon clipping for the frame on some td36 dev levels at 392×700
  ("explicit frame construction failed"). This is pre-existing code, it is not on a player route,
  and R2 does not touch it.
- The `proto_gates_check` Campaign grammar requires exactly one `accept` colour, so a
  colour-switch level would fail it as written. Adding colour-switch levels to the campaign (R3)
  needs that rule revisited. This is a QG-LEVEL note, not changed here.
