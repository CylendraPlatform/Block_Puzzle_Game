# Blockscapes — PT-05D-A Final Developer Handoff v1.0

Audience: **Antigravity (Godot implementation agent)**. Design baseline: Figma "PT-05D-A-RV2 — Final Visual Design Freeze Candidate" plus handoff fixes (version "PT-05D-A — Developer Handoff Export v1.0 baseline"). Review status: **CONDITIONAL DESIGN FREEZE**, not Founder-accepted.

## Ground rules

1. **Godot is authoritative** for puzzle logic, board geometry, gates, progression, timers, prices, wallet, inventory, rewards, settlement and persistence. Figma defines appearance only.
2. **Every value in the designs is illustrative.** Never hardcode balances, rewards, level numbers, timer values, quantities, prices, stars or board layouts.
3. Do not add features that are not in the designs: no gems, IAP, lives, ads, notifications or music toggle.
4. Production textures come from the ART source files (ART-01…ART-07, ART-09). The images in `references/` are visual references only.

## Contents

| File | Purpose |
|---|---|
| `DESIGN_TOKENS.json` | colours, gradients, typography, spacing, radii, borders, shadows, component dimensions, safe area, gate gutter |
| `SCREEN_LAYOUTS.json` | the 10 primary screens: node IDs, 360×800 coordinates and sizes, hierarchy, anchors, components, assets, bindings (181 elements) |
| `ASSET_MAPPING.json` | 100 rows: source file → component, crop/scale, transparency, states, orientation, runtime processing, status |
| `GATE_RENDERING_SPEC.md` | 60-variant gate system, layers, orientation, collision boundary, gutter, variable length |
| `RESPONSIVE_LAYOUT_SPEC.md` | board sizing rule + measured results at 320/360/393/412 |
| `UI_DATA_BINDINGS.md` | dynamic source for every data-bearing element; standard vs timed |
| `GAME_FEEL_SPEC.md` | animation/VFX/audio recommendations (not implemented) |
| `VISUAL_ACCEPTANCE_CHECKLIST.md` | side-by-side Figma vs Samsung M31 acceptance procedure |
| `KNOWN_LIMITATIONS.md` | open items and capture method |
| `FIGMA_FRAME_LINKS.md` | node IDs and links |
| `SHA256SUMS.txt` | checksums of every file in this folder |
| `references/primary_screens/` | 01–09 (10 images) |
| `references/component_states/` | gate matrix, booster matrix, HUD components, reward states, shop states |
| `references/dialogs/` | 6 dialog states |
| `references/responsive/` | gameplay ×4 sizes (standard and timed), other screens at 320×690 and 412×915 |

## Suggested implementation order

Tokens/theme → shared components (buttons, HUD pills, panels) → board renderer (data-driven, gates per spec) → gameplay HUD + responsive rule → maps → shop → victory/reward states → settings/pause/dialogs → visual acceptance on M31.

## Coordinate system

Logical units at a 360×800 reference. Scale to the device using Godot's `canvas_items` stretch with `expand` aspect, then apply the responsive rules for anything that is not simply anchored.
