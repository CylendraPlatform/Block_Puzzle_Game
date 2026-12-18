# GATE_RENDERING_SPEC — Blockscapes PT-05D-A

Source: Figma component set **Board/Gate** (node `14:6602`, page 03 — Design System), 60 variants. Visual reference: `references/component_states/GATE_STATE_MATRIX.png`.

**Authority rule:** PuzzleEngine owns gate edge, cell index, length, colour, state, counter and condition. Figma only defines appearance. Never hardcode the example gates shown on 05A/05B (red top ×2, yellow bottom ×1, green right ×1). Those are illustrations.

## 1. Variant axes

| Axis | Values |
|---|---|
| Color | Red, Blue, Yellow, Green, Purple |
| Edge | Top, Bottom, Left, Right |
| State | Open, Closed, Locked |

5 × 4 × 3 = 60 variants. Variant bounding boxes: horizontal (Top/Bottom) 56×50, vertical (Left/Right) 53×53. These sizes include the info row/column.

Boolean/text properties (independent of the variant):

| Property | Type | Purpose |
|---|---|---|
| `Counter` | text | remaining requirement, e.g. "2" (engine value) |
| `Show counter` | bool | counter-controlled gate |
| `Condition` | text | e.g. "after Blue" (engine value) |
| `Show condition` | bool | conditional gate |
| `Show accessibility symbol` | bool | default **true**, keep it on |
| `Show exit arrow` | bool | default true |

"Counter-controlled" and "Conditional" are not separate variants. They are any variant with the matching property switched on.

## 2. Layer stack (bottom → top)

1. **Decorative frame** (ART-09 art)
2. **Colour exit surface** (the same art: the glowing centre of `*_open`)
3. **Closed barrier**: editable rounded rect (horizontal 38×10, vertical 10×38), gradient #6B6E7E→#2B2D38, gold #F5B82E 1.5 px stroke, 3 rivets #FFE08A 3×3. Present in State=Closed (both orientations) and in State=Locked on vertical edges.
4. **Lock indicator**:
   - Horizontal Locked uses `*_closed` art. The padlock is baked into it and is upright.
   - Vertical Locked uses the ART-05 `lock` icon at 16×16, upright, centred.
5. **Dynamic counter**: navy pill (#24418F→#0E1E4A), white 1.5 px stroke, Caption 11 white text.
6. **Dynamic condition**: parchment pill (#FFF6E0→#F1D9A8), brass 1 px stroke, Caption 11 #3A1F0E.
7. **Accessibility symbol**: 16×16 navy disc with a white 1.5 px ring and a white glyph:
   - Red ▲ triangle
   - Blue ● circle
   - Yellow ■ square
   - Green ◆ diamond
   - Purple ★ star
8. **Exit-direction arrow**: 12×9 (vertical edges 9×12), fill #FFE08A, stroke #5A2E14. It points off the board.

Layers 5–8 sit in an **info strip on the outer side of the board**:

| Edge | Info strip position |
|---|---|
| Top | above the art |
| Bottom | below the art |
| Left | left of the art (vertical column) |
| Right | right of the art (vertical column) |

## 3. Orientation and text rules

- **Never rotate text, digits, padlocks or symbols.** Vertical gates use the dedicated `*_open` vertical art (56×200). They do not rotate horizontal art.
- Horizontal `*_closed` art must never be rotated for vertical edges, because the padlock would turn sideways.
- The info strip changes axis (row ↔ column). Its glyphs stay upright.

## 4. Art processing (ART-09 AR-03)

| Source | Size | Content rect (crop) | Display per module |
|---|---|---|---|
| `{color}_open`, `{color}_closed` | 200×56 | x≈52–147, y≈2–53 | 52×28 |
| `{color}_open` vertical | 56×200 | x≈2–53, y≈52–147 | 28×52 |

Use an AtlasTexture region rather than editing the PNGs. Transparency is verified.

**Vertical Closed/Locked art is missing.** Compose it at runtime from vertical open art + barrier node + upright lock icon. This is a DRAFT derivative (see `KNOWN_LIMITATIONS.md`).

## 5. Geometry and collision

- Gate art is **decorative only**. The authoritative boundary is the board-cell grid edge from PuzzleEngine. Art overhang, the info strip and glow must not affect collision or hit-testing.
- **Module length = 1 cell.** A gate spanning N cells repeats N modules along the edge. The info strip (symbol/arrow/counter/condition) is drawn **once**, centred on the gate span.
- Position: centre the art's thickness on the board frame border (frame padding 16 at reference scale). The info strip sits outside the frame.
- The gate must never read as an extra cell: it sits on the frame, outside the cell well.

## 6. Gate gutter (margin)

Reserve **G = 26 logical units** outside the board frame on **all four sides**, whether or not the current level has gates there. This gutter holds the outer info strip. G is not scaled with the board. Board sizing subtracts it first (see `RESPONSIVE_LAYOUT_SPEC.md`).

## 7. Scaling

Gate modules scale with the board: `module = 52×28 × (boardSize / 330)` (330 = reference board frame). Info-strip glyphs keep the component size × the same factor, with **min 12 px glyph height and min Caption 11 text** to keep counters readable.

At 320×690 the board factor is ≈0.67–0.70. Check counter legibility on the M31 (see `VISUAL_ACCEPTANCE_CHECKLIST.md`).

## 8. State presentation

| State | Visual |
|---|---|
| Open | open art, exit surface glows, no barrier |
| Closed | open art + barrier, no lock |
| Locked | horizontal: `*_closed` art; vertical: open art + barrier + upright lock |
| Counter | counter pill visible; update the value from the engine (see `GAME_FEEL_SPEC.md` for the transition) |
| Condition | condition pill visible with engine text |

The transitions (barrier slide, glow) are recommendations, not implemented behaviour.
