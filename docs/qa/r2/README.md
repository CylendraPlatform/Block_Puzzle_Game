# R2 render evidence (desktop, not device)

Produced by `test/shot_r2_mechanics.gd`: the real GameScreen on the isolated Chapter 1 route with
the Carved Pearl board, Godot 4.7.2, Windows desktop window, simulated safe-area insets. Moves and
Undo go through GameScreen's own handlers. The full set (66 PNGs, three sizes) is written to
`build/qa/r2/` and is not committed. This folder holds a selection.

In every captured frame, each door's threshold strip was compared with the colour the live state
asks for, and every cue chip was checked to lie on the frame band beside its door, clear of the
board, the corners, the doors, the other chips, the HUD bar and the note (466 checks, 0 failures).
Regenerated after the R2-V01 layout correction; every PNG below was opened and looked at. The `_protanopia`, `_deuteranopia` and `_tritanopia` files are
the same frame passed through the Machado 2009 simulation (severity 1.0).

| File | Shows |
|---|---|
| `393x852_adv003_phase0/1/2.png` | Switching door at each phase: red circle, blue square, green triangle; the next chip and the text agree |
| `393x852_adv003_undo_phase1.png` | After Undo from phase 2: back to blue |
| `393x852_adv003_phase1_*.png` | Colour-blind simulations: symbols still tell the doors and pieces apart |
| `393x852_adv001_locked_2.png`, `_locked_1.png`, `_unlocked.png` | Counter door: count 2, then 1, then open (chevron, no bar, no padlock) |
| `393x852_adv002_hidden.png`, `_revealed.png` | Hidden block text and marker on its reveal source, then revealed |
| `360x800_unlock_when_start.png` | `unlock_when` at the smallest size: the bottom door's full row "red 1 + blue 0/2" beside it; the right door's 7-chip nested row does not fit beside it, so it shows the compact "…" chip and the note spells out "green block 3 leaves or (red block 1 leaves and blue block 2 leaves)" (R2-V01: before, this row ran off the frame) |
| `360x800_adv001_locked_1.png` | Counter row at the smallest size |
| `*_cue_layout_start.png` (360, 393, 720) | Layout fixture: the top door's nested row in full with brackets; the long nested condition (9 leaves) as one "…" chip; the five-step counter as its count (plus "…" at 720); the short bottom row; the note capped and scrollable |
| `393x852_cue_layout_a_left.png`, `720x1560_cue_layout_a_left.png`, `393x852_cue_layout_undo.png` | After red 1 left: ticks in the nested and short rows, count 4; Undo restores the rows |
| `393x852_cue_layout_start_deuteranopia.png` | Simulation of the layout fixture: red and green collapse, circle and triangle tell them apart |
| `393x852_unlock_when_a_b_left.png` | Right door open after red 1 and blue 2 left; the bottom door still needs one more blue (1/2) |
| `393x852_unlock_when_start_deuteranopia.png` | Simulation of the `unlock_when` cues |
| `720x1560_*.png` | Largest size (the Galaxy M31 game canvas, rendered on desktop; not a device capture) |

Not shown here and not claimed: any Android GPU, emulator or physical device render.
