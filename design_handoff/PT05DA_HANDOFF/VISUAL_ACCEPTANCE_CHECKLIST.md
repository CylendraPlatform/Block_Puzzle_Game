# VISUAL_ACCEPTANCE_CHECKLIST — Blockscapes PT-05D-A

**Method.** For each screen, place the Figma reference (`references/primary_screens/…`) **side by side** with an actual **Samsung Galaxy M31** screenshot in the same state. Record pass/fail per row with the screenshot filename. A passing geometry or unit test alone **does not** establish visual acceptance. Final acceptance is the Founder's decision.

Use these columns for each row: Reference · Device screenshot · Pass/Fail · Note.

## Global (every screen)

- [ ] Nunito used at the token sizes/weights (`DESIGN_TOKENS.json`); no fallback font
- [ ] Colours match tokens (gold #F5B82E borders, navy #0E1E4A surfaces, green primary)
- [ ] Gradients, 2–4 px gold borders, depth shadows present; buttons look dimensional, not flat
- [ ] Safe area: HUD at y≈24 below the status bar; bottom controls ≥16 above the gesture bar
- [ ] Artwork undistorted (aspect preserved; backgrounds cover-cropped)
- [ ] No clipped labels, no overlapping controls, touch targets ≥48
- [ ] Wallet readable with 4–6 digit values
- [ ] No DESIGN NOTE / "remove in build" annotations or example labels shipped

## Screen checklist

| Screen | Must preserve |
|---|---|
| 01 Main Menu | logo dominant at top; BLOKI large and centred; Play is the strongest element with "Continue · Level N"; Campaign + Shop secondary row; wallet top-left, settings top-right; no legacy/diagnostic buttons |
| 02–04 Worlds | world art visible and recognisable; gold art platforms visibly toned down; real nodes = navy hex plates with numbers; 10 nodes in path order (1–10 / 11–20 / 21–30); current node green; completed nodes gold with earned stars; locked nodes grey + lock; dotted trail over a dark underlay; locked-world banner; disabled world arrow clearly grey |
| 05A Standard | HUD (pause, restart, wallet, level panel, moves); **no timer, no Extra Time/Freeze**; board is the dominant element; gate info strips outside the frame; instructions panel; Undo (no badge) + Hint |
| 05B Timed | as 05A + timer pill (Normal; Warning at threshold) + four boosters |
| 06 Shop | logo + "Workshop Shop" panel; three cards with booster art, readable names/descriptions; price button never overlaps text; Insufficient Funds and Disabled states distinct (`references/component_states/SHOP_06B…`); Hint card Info Only |
| 07 Victory | title panel; exactly the earned stars filled; BLOKI celebration pose with confetti kept clear of text/stars/chip/buttons; reward chip treatment per settlement state (`VICTORY_*` refs); Next is clearly primary; Retry/Campaign secondary |
| 08 Settings | compact modal; Sound Effects + Haptics rows with toggles; no Music/Notifications/Analytics |
| 09 Pause + dialogs | dimmed **timed gameplay** behind Pause; correct context behind each dialog (`references/dialogs/`); modal header + parchment panel; Resume primary |

## Responsive (device and emulator)

- [ ] 320×690, 360×800, 393×873, 412×915 match `references/responsive/` (board sizes from `RESPONSIVE_LAYOUT_SPEC.md` ±2 units)
- [ ] Physical drag test at ≤320 dp width (small-cell concern); record results
- [ ] Counters and condition pills on gates remain legible at the smallest board

## Dynamic states

- [ ] Booster Default/Pressed/Disabled/Selected match `BOOSTER_MATRIX.png`; disabled art not double-faded
- [ ] Gate colours/edges/states match `GATE_STATE_MATRIX.png`; symbols present; padlocks and text upright on all edges
- [ ] Reward: pending/unavailable never animate coins into the wallet
