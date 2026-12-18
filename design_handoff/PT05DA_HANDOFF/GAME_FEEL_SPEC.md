# GAME_FEEL_SPEC — Blockscapes PT-05D-A

**Status: these are RECOMMENDATIONS.** None of this is implemented in Figma; the Figma prototype only has static frames and screen-to-screen dissolves. The existing Godot implementation is the authority for what already exists; where it differs, keep the implementation and treat this as guidance. Audio cues are suggestions only; no audio assets are supplied in this package.

Assets referenced: ART-07 (`burst`, `sparkle`, `soft_glow`, `dust_puff`, `unlock_ring`, `hint_ring`, `freeze_flake`) and ART-09 (`confetti`, booster art, timer art, gate art). **Do not use ART-07 `confetti_chip`.** It renders as an opaque white square.

| Moment | Visual recommendation | Timing | Asset | Audio suggestion |
|---|---|---|---|---|
| Button press | swap to Pressed variant (content +3 px, inner shadow); scale 0.95 | 80 ms down, 120 ms up, ease-out | — | soft wooden click |
| Disabled button tap | no press; tiny horizontal shake 4 px | 150 ms | — | muted thud (optional) |
| Piece pickup | lift: scale 1.06, drop shadow +4 px, raise z | 90 ms | piece texture | light tick |
| Piece drag | follow finger along legal axis only (engine decides legality); trailing shadow | continuous | — | — |
| Piece release / snap | settle to cell with 1 overshoot (scale 1.03 → 1.0) | 140 ms | `dust_puff` at 30% (optional) | wooden tap |
| Illegal move | spring back to origin | 160 ms | — | dull knock |
| Gate opening | barrier slides out along the edge + exit-surface glow ramps 0→100% | 180 ms + 200 ms | gate art, `soft_glow` | brass latch |
| Piece exits through gate | slide off-board 1 cell, fade 100→0 | 200 ms | `sparkle` small | chime (pitch by colour) |
| Counter change | pill scales 1.0→1.2→1.0, digit cross-fades | 220 ms | — | tick |
| Counter reaches 0 | pill pops out (scale 0) then gate opens | 150 ms + gate anim | `unlock_ring` | unlock chime |
| Lock removal | padlock shakes 2× then scales/fades out | 300 ms | `unlock_ring` | metal click |
| Blocker removal | crack → crumble: scale 0.9, fade, 6–10 debris particles | 250 ms | `dust_puff` | stone crumble |
| Hidden piece reveal | "?" cell flips (scaleX 1→0→1) showing the piece | 260 ms | `sparkle` | reveal shimmer |
| Booster Selected | Selected variant + glow pulse 1.0→1.08 loop | 600 ms loop | booster art | arm click |
| Hint activation | hinted piece outlined + ring pulse ×3 | 3 × 400 ms | `hint_ring` | gentle bell |
| Freeze activation | timer tints cyan, snowflake overlay, timer pauses for the engine duration | 200 ms in / out | `freeze_flake`, freeze art | icy whoosh |
| Extra Time activation | "+15s" floats up from the timer pill; digits roll | 500 ms | extra_time art | coin-like tick |
| Timer warning | switch HUD/Timer to Warning at the runtime threshold; 1 Hz scale pulse 1.0→1.06 | loop | `timer_warning` | soft tick per second (optional) |
| Victory entry | dim backdrop 0→30%, title drops in with bounce | 350 ms | `soft_glow` | fanfare |
| Star reveal | one slot at a time; **only earned slots fill**; earned star scales 0→1.15→1.0 + `sparkle` | 250 ms stagger | star art, `sparkle` | rising note per star |
| BLOKI celebration | idle bob ±4 px, 1.2 s loop after entry | loop | `bloki_victory` | — |
| Confirmed coin reward | **only for settlement=new**: coins fly from chip to wallet (6–8 sprites), wallet counts up | 600 ms | `coin_single` | coin cascade |
| Pending reward | no fly-to-wallet, no count-up; chip shows a pending spinner/dots | until settled | — | none |
| Confetti | one-shot `GPUParticles2D`: 60–90 particles, lifetime 1.2 s, gravity 400, initial velocity 250–400 upward cone 60°, spin, textures = pieces cut from ART-09 `confetti`; emit from the two upper corners behind the title | 1.2 s | ART-09 confetti | pop |

The static confetti in the Figma Victory frame is a **composition reference**, not a particle system.

## Performance

Target the M31 (Exynos 9611). Keep simultaneous particles ≤150, use texture atlases, and prefer `GPUParticles2D` with preprocess 0.
