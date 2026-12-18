# RESPONSIVE_LAYOUT_SPEC — Blockscapes PT-05D-A

Reference frame is **360×800 logical** (Samsung Galaxy M31 portrait). All measurements below were read from the Figma verification frames on 2026-12-17. References are in `references/responsive/`.

## 1. Global rules

- **Safe area:** HUD row starts at y=24 (circular buttons 48×48 at y 24–72; wallet 84×40 at y 28). Bottom controls end ≥16 above the bottom edge. Side margin 16. Add the device's real system insets on top of these values.
- **Backgrounds** (`bg / …`, `env / …`, `scrim / 70%`, dims): stretch to cover (Godot: `KEEP_ASPECT_COVERED`).
- **Map scrims** are fixed-height gradients: top 170 (pinned top), bottom 100 (pinned bottom).
- **Anchors** (from `SCREEN_LAYOUTS.json`):
  - top-left: back, pause, restart, wallet on the Main Menu
  - top-right: wallet elsewhere, settings
  - top-centre: title panels
  - bottom-centre: primary/secondary button rows, booster bar, world switcher
  - centre: modals
  - proportional: map nodes and trail
- **Minimum touch target 48×48.** Circular buttons are 48, secondary buttons 48 high, primary 68, boosters 72×84, level nodes 52×66.

## 2. Gameplay board sizing (05A / 05B)

```
G            = 26                          # gate gutter, every side, fixed
side         = 8
statsBottom  = y of stats row bottom       # 178 standard, 188 timed (timer pill is 42 high)
top          = statsBottom + 8 + G
boosterH     = 84 ; safeBottom = 16
instrH       = instructions panel height   # 92 at reference copy; grows with text
availW       = W − 2·side − 2·G
availH       = H − top − (G + 12 + instrH + 16 + boosterH + safeBottom)
boardSize    = min(availW, availH, 420)    # square board frame incl. 16 padding
slack        = H − top − safeBottom − (boardSize + G + 12 + instrH + 16 + boosterH)
pad          = max(0, slack/3)
board.y      = top + pad ; board.x = (W − boardSize)/2
instr.y      = board.bottom + G + 12 + pad/2 ; instr.width = min(W − 24, 356)
boosterBar.y = max(instr.bottom + 16, H − safeBottom − boosterH − 0.3·pad)
boosterGap   = W < 340 ? 4 : 10
```

The gutter **G is subtracted before** the board is sized. It holds gate info strips on every edge, so the board never touches the stats row, the instructions or the frame edge. Cell pitch = `50 × boardSize / 330` for a 6-column reference. For other boards: `cellPitch = (boardSize − 32) / max(cols, rows)`, square cells, centred.

### Verified results (no overlap between stats, gate strips, board, instructions, boosters)

| Size | Variant | Board | Cell pitch | Stats bottom | Gate strip top | Gate strip bottom | Instructions | Booster bar | Bar width |
|---|---|---|---|---|---|---|---|---|---|
| 320×690 | Standard | 232 | ≈35 | 178 | 190 | 466 | 482–574 | 590–674 | 148 |
| 320×690 | Timed | 222 | ≈34 | 188 | 201 | 465 | 482–574 | 590–674 | 300 |
| 360×800 | Standard | 292 | ≈44 | 178 | 201 | 549 | 567–659 | 695–779 | 154 |
| 360×800 | Timed | 292 | ≈44 | 188 | 207 | 555 | 572–664 | 696–780 | 318 |
| 393×873 | Standard | 325 | ≈49 | 178 | 211 | 598 | 620–712 | 764–848 | 154 |
| 393×873 | Timed | 325 | ≈49 | 188 | 218 | 604 | 625–717 | 765–849 | 318 |
| 412×915 | Standard | 344 | ≈52 | 178 | 217 | 626 | 651–743 | 804–888 | 154 |
| 412×915 | Timed | 344 | ≈52 | 188 | 224 | 633 | 656–748 | 805–889 | 318 |

### UNRESOLVED: small-cell touch usability

At 320×690 the cell pitch is ≈34–35 units, below the 48-unit guideline. Pieces are dragged rather than tapped, which mitigates this. **This is not verified.** It requires physical testing on the M31 or another ≤320-dp device: drag accuracy, mis-grab rate, finger occlusion. Figma cannot establish touch usability. Fallbacks to evaluate if testing fails:

- reduce G to 20 on sides without gates
- collapse instructions to one line
- shrink the booster label plate

## 3. Other screens

| Screen | Rule | 320×690 | 412×915 |
|---|---|---|---|
| Main Menu | logo top-centre; BLOKI centre; Play + row bottom-centre | clean | clean |
| World maps | nodes, trail, level-node group scale proportionally; HUD pinned top; switcher pinned bottom | clean | clean |
| Shop | list width = min(312, W−16) centred, from y=236; back button pinned 24 above the bottom safe area | clean | clean |
| Victory | bottom-up stack: Retry/Campaign row at H−24−48, Next 14 above it, reward chip 18 above that; celebration scaled `min(1, space/230, W/360)` into the gap below the stars | clean | clean |
| Settings | modal centred | clean | clean |
| Pause / dialogs | scrim stretches, modal + actions centred, background gameplay scales | clean | clean |

"Clean" means a programmatic check found no overlapping interactive or text bounds and no element outside the frame, and the screenshot was reviewed by eye. Screenshots: `references/responsive/*.png`.

## 4. Dynamic content

- Wallet and HUD pills are auto-layout and grow with digit count. Allow up to 6 digits on the wallet: 84 → ~110 width, still clear of the 48-unit buttons.
- World title panel fits ~20 characters at H1 22. Drop to H2 18 beyond that.
- Instructions panel height grows with copy. The board rule recomputes from the measured height.
