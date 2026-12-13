# R2 render evidence (desktop, not device)

Produced by `test/shot_r2_mechanics.gd`: the real GameScreen on the isolated Chapter 1 route with
the Carved Pearl board, Godot 4.7.2, Windows desktop window, simulated safe-area insets. Moves and
Undo go through GameScreen's own handlers. The full set (54 PNGs, three sizes) is written to
`build/qa/r2/` and is not committed. This folder holds a selection.

In every captured frame, each door's threshold strip was compared with the colour the live state
asks for (235 checks, 0 failures). The `_protanopia`, `_deuteranopia` and `_tritanopia` files are
the same frame passed through the Machado 2009 simulation (severity 1.0).

| File | Shows |
|---|---|
| `393x852_adv003_phase0/1/2.png` | Switching door at each phase: red circle, blue square, green triangle; the next chip and the text agree |
| `393x852_adv003_undo_phase1.png` | After Undo from phase 2: back to blue |
| `393x852_adv003_phase1_*.png` | Colour-blind simulations: symbols still tell the doors and pieces apart |
| `393x852_adv001_locked_2.png`, `_locked_1.png`, `_unlocked.png` | Counter door: count 2, then 1, then open (chevron, no bar, no padlock) |
| `393x852_adv002_hidden.png`, `_revealed.png` | Hidden block text and marker on its reveal source, then revealed |
| `360x800_unlock_when_start.png` | `unlock_when` at the smallest size: "red 1 + blue 0/2" and "green 3 or (red 1 + blue 2)" |
| `393x852_unlock_when_a_b_left.png` | Right door open after red 1 and blue 2 left; the bottom door still needs one more blue (1/2) |
| `393x852_unlock_when_start_deuteranopia.png` | Simulation of the `unlock_when` cues |
| `720x1560_*.png` | Largest size (the Galaxy M31 game canvas, rendered on desktop; not a device capture) |

Not shown here and not claimed: any Android GPU, emulator or physical device render.
