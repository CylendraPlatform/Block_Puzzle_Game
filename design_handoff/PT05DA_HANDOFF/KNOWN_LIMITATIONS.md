# KNOWN_LIMITATIONS — Blockscapes PT-05D-A handoff v1.0

## Visual / asset

1. **Vertical closed/locked gates have no final art** (AR-03). Editable derivative: vertical open art + barrier + upright ART-05 lock. Status DRAFT_DERIVATIVE.
2. **Haptics icon has no final art** (AR-04). Editable vector phone + vibration lines (On/Off). Status DRAFT_DERIVATIVE.
3. **Confetti is a static reference.** It must be built as a runtime particle system (GAME_FEEL_SPEC.md).
4. **Gold platforms in the world art** are toned down with overlays, not removed. On-device contrast versus real nodes still needs confirming.
5. ART-07 `confetti_chip` is REJECTED (opaque white square).
6. The Design System booster masters show the shared default label "Freeze". Instances and screens show the correct labels; this is a Figma text-property display quirk, not a design value.

## Layout / usability

7. **Small cells at 320 width** (cell pitch ≈34–35 < 48). Physical-device drag testing is required. Not verifiable in Figma.
8. Gate module scaling at the smallest board needs an on-device legibility check of counters and condition pills.
9. Responsive behaviour for 05A/05B/06/07 comes from **computed layout rules** applied by script in Figma. These are not native Figma constraints. Godot must implement the rules in RESPONSIVE_LAYOUT_SPEC.md.
10. Pause/dialog backgrounds are dimmed copies of gameplay/shop/victory. At non-reference sizes the background is proportionally scaled, not re-laid-out. This is acceptable behind a 70% scrim; at runtime render the live screen behind the modal.

## Data / gameplay boundary

11. Board contents and gate positions on 05A/05B are an **illustrative example**, not puzzle data.
12. All sample values are illustrative: balances, rewards, prices, quantities, level numbers, timer, stars, progress.
13. The Hint shop card is Info Only. If the implementation supports buying hints in the shop, the card state must change; it is not designed as purchasable.

## Prototype

14. Figma navigation is illustrative. The "tap level title → Victory" link on 05A is **prototype-only**.

## Export method

15. **Direct PNG export was not used.** This Figma file is on the free plan in the browser, and the editor scripting route returns no binary data to the workspace. Images in `references/` are **screenshots of the actual final editable frames** in the Figma canvas (Chrome, devicePixelRatio 1, viewport zoom 93% for primary screens → 317×704 px per 360×800 frame; 62% for state/dialog frames; 55% for responsive sets), cropped to exact frame bounds computed from the Figma viewport. They are references, not runtime assets: use ART source files for production.
16. The Settings frame contains a design note ("Music is shown only once supported music is confirmed in the build.") that must not ship. The gameplay and shop DESIGN NOTE annotations sit outside the frames.

## Process

17. No Founder acceptance is claimed. Independent review status: CONDITIONAL DESIGN FREEZE.
