# 03 — Advanced Mechanics Integration Matrix

Status: DRAFT rev 2 (owner review of PR #40) · Code baseline `origin/main` 8b62f3f · Labels: VERIFIED / INFERRED / UNVERIFIED (defined in `README.md`)

This matrix states, per mechanic, how far it is integrated end to end, from level schema to content a player can reach. A mechanic may appear in campaign content only when every column is complete and its QA gate (07, QG-MECH) has passed, including an end-to-end test through the player route.

## 1. Sources of evidence

- Engine and rules: `scripts/core/puzzle_engine.gd` (613 lines), `puzzle_state.gd`, `effects.gd`, `conditions.gd`, `gate_rules.gd`, `solver_v2.gd`, `level_validator.gd` (594 lines).
- Session: `scripts/core/puzzle_session_v2.gd:28-35` (undo restores a full state snapshot). Restart rebuilds from the level definition.
- Views: `scripts/game/board_view_v2.gd` (1,127 lines) and the Carved Pearl skin `scripts/presentation/board_skin.gd` (656 lines).
- Tests run during the commercial audit (Godot 4.7.2 headless, desktop Windows, branch `feat/ch1-levels` = PR #37 head): 20 scripts, all exit 0, including `test_v2_foundation`, `test_v2_session`, `test_v2_solver`, `test_m1_1_phase_a`–`d`, `test_m1_1_fixes`, `test_m1_2_*`, `proto_gates_check` (106 passes), `test_ch1_route` (83 checks), `test_game_screen` (110 passes). Logs were kept in the session scratch folder, not in the repo.
- Content reachable by players: Classic `levels/` (legacy engine). The v2 folders `levels_v2/benchmark`, `benchmark_advanced`, `gate_proto`, `pilot`, `td36` are dev/QA routes gated by `DevAccess`. Chapter 1 (`levels_v2/chapter1/`) exists only on PR #37.

## 2. Matrix

| Mechanic | Schema / validator | Engine + solver | Undo / restart | BoardViewV2 | Pearl skin | E2E test via player route | Tutorial | Content |
|---|---|---|---|---|---|---|---|---|
| Positioned gates, walls, colours | VERIFIED | VERIFIED | VERIFIED | VERIFIED | VERIFIED (ARM frame fix pending PR #38) | Ch1 route test on PR #37 (`test_ch1_route`, dev route) | none | Ch1 01–05 (PR #37, dev route) |
| Irregular polyomino pieces | VERIFIED | VERIFIED | VERIFIED | VERIFIED | VERIFIED (geometry tests) | none | none | gate_proto, td36 (dev only) |
| Locked gate + `piece_exited` trigger → `unlock_gate` | VERIFIED | VERIFIED | VERIFIED | VERIFIED (lock symbol) | INFERRED: symbol only, no dimming | none | none | QA only (`adv-*`) |
| `unlock_when` conditions (all / any) | VERIFIED | VERIFIED | VERIFIED | INFERRED: no cue shows the condition | INFERRED | none | none | **no level file uses it** |
| Counter gate (`counter.remaining`, `decrement_counter`) | VERIFIED | VERIFIED | VERIFIED | VERIFIED (badge) | INFERRED: badge only | none | none | QA only (`adv-001`) |
| Triggers and cascades | VERIFIED; bounded by construction (the only cascade is decrement → counter opens). `MAX_CASCADE=32` appears in docs, not in code | VERIFIED | VERIFIED | VERIFIED (flash) | INFERRED | none | none | QA only |
| Hidden piece + `reveal_piece` | VERIFIED; **gap:** the validator accepts a hidden piece that nothing can reveal | VERIFIED | VERIFIED | VERIFIED ("?" tile) | VERIFIED | none | none | QA only (`adv-002`) |
| Blocker + `remove_blocker` | VERIFIED; blocker `counter_remaining` is validated and stored but never decremented (dead data, see M-06) | VERIFIED | VERIFIED | VERIFIED (hatched tile) | INFERRED | none | none | QA only (`adv-002`) |
| Colour-switch gate (`color_schedule`; phase = `move_number % len`, `puzzle_engine.gd:144-145`) | VERIFIED | VERIFIED (phase is part of state; integrity check `puzzle_engine.gd:427-428`) | VERIFIED (phase follows `move_number`, which rewinds on undo) | VERIFIED colour only, no symbol | **DEFECT, VERIFIED: door colour and glyph frozen at `accepts[0]` (`board_skin.gd:208`); phase never read. Blocking dependency (D8).** | none | none | QA only (`adv-003`) |
| Rotation | rejected (`level_validator.gd:149-153`) | n/a | n/a | n/a | n/a | n/a | n/a | out of scope |
| Level timer | rejected as a level rule (`level_validator.gd:154-155`); session policy only (02 §4.3) | n/a | n/a | n/a | n/a | n/a | n/a | optional challenge only |

## 3. Work required before campaign use

| ID | Mechanic | Work | Roadmap | Gate |
|---|---|---|---|---|
| M-01 | Colour-switch gate | State-aware skin: current colour, symbol and next-colour cue, read from live `PuzzleState` (D8). Regression test rendering every phase and comparing with state, including after undo. | R2 | QG-MECH, QG-VIS |
| M-02 | Locked gate | Skin dimming plus lock symbol from live state; visible unlock transition. | R2 | QG-MECH |
| M-03 | Counter gate | Skin badge shows live `remaining`; tested after each decrement and after undo. | R2 | QG-MECH |
| M-04 | `unlock_when` | A readable cue for the condition (which pieces or events open the gate). Without a cue the mechanic stays out of content, including the vertical slice. | R2 | QG-MECH |
| M-05 | Hidden piece | Validator rule rejecting a hidden piece with no reveal trigger, plus solver confirmation. | R2 | QG-LEVEL |
| M-06 | Blocker `counter_remaining` | **OI-5 (approved): do not remove it from the schema now.** Mark the field *deprecated / unsupported for new campaign content*: the campaign content check (QG-LEVEL) rejects campaign levels that set it, while the validator keeps accepting it for existing files. Before any removal or implementation: list every file and test that uses it, assess compatibility impact (old saves are unaffected; it is level data only), and compare two alternatives — implement decrement semantics, or remove in a later schema version with a migration note. Owner decides after the assessment. | R2 | QG-LEVEL |
| M-07 | All | First-time explanation card and one pure teaching level per mechanic. | R7 | QG-SLICE |
| M-08 | All | Colour-blind symbol on every coloured element, including each colour-switch phase. | R2 | QG-A11Y |
| M-09 | All used in the slice | End-to-end test through the player route (campaign route → GameScreen → BoardViewV2/Pearl skin): play the stored solution with real input events, check every rendered gate state against `PuzzleState` after each move, undo and restart; plus one hint and one booster interaction where allowed. | R7 | QG-MECH, QG-SLICE |

## 4. Interaction with campaign systems

- **Hints (D6, 02 §5):** hint tables are keyed by the solver's canonical state key. The key must cover gate phase, counters, locks, reveals and blockers, and must not include fields that do not affect play (for example the raw move number beyond the colour phase), otherwise equivalent states would be stored twice (INFERRED from `puzzle_state.gd` and `puzzle_search_context.gd`; proved by a test in R5-a).
- **Boosters (D7):** a booster is an engine action applying an existing effect. Colour-switch phase is tied to `move_number`, so a booster must not advance `move_number`, or it would change gate colours (design rule; tested in R6). Booster actions carry the wallet `txn` id and an application number `app_seq`, and the session keeps a live-application record that Undo restores with the board (04 §6.3), so duplicates are refused and an undone booster can be reapplied without a second charge.
- **Par and stars:** par comes from SolverV2 over the full mechanic set. Mechanics add state, so solver cost and hint-table size must be measured per level (D9, R8).
- **Undo:** snapshot undo covers every mechanic (VERIFIED, `puzzle_session_v2.gd:28-35`).

## 5. Release rule (D8)

No campaign level that uses colour-switch, locked, counter or `unlock_when` gates is released, and none is counted toward QG-SLICE, until M-01–M-04 pass QG-MECH and QG-VIS on the rendering path players use. Levels using only positioned gates, walls and irregular shapes are not blocked by this rule. The Carved Pearl state-rendering defect (M-01) stays a blocking dependency for the slice's colour-switch level (05 §4).

## 6. R2 status (branch `feat/r2-state-true-rendering`, draft PR, not merged)

Details and evidence: `docs/architecture/STATE_TRUE_RENDERING_R2.md`; M-06:
`docs/commercial/M06_BLOCKER_COUNTER_ASSESSMENT.md`. Tables 2 and 3 above keep their audit-time
wording. This section records what R2 changes once merged. Desktop evidence only: no device run.

| ID | R2 result |
|---|---|
| M-01 | Pearl door shows the live phase colour and symbol, a next-colour chip and text. Tested every phase, after move, Undo and Restart, and against the engine's own acceptance (`test_r2_state_rendering`). The M-01 defect in table 2 is fixed on this branch |
| M-02 | Locked look from live state: darkened tint, bar instead of chevron, padlock. Unlock step flashes an open padlock. Tested |
| M-03 | Live count chip beside the opening; tested after each decrement, Undo, unlock and Restart |
| M-04 | Requirement chips with the authored `all` / `any` structure (joins and brackets), piece markers, and exact text. Tested per leaf against `Conditions.satisfied` |
| M-05 | `CampaignRules` rejects a hidden piece with no usable reveal; solver confirmation helper; enforced by `proto_gates_check` |
| M-06 | Deprecated for new campaign content (`CampaignRules`), still parsed. Owner decision (PR #42 review): **alternative B**, remove the field in a separately reviewed schema change before R5 hint-table generation; not removed in R2, deprecation and campaign restriction kept through R3 |
| M-08 | Symbol on every coloured cue in every phase; colour-blind simulation and contrast tests; renders in `docs/qa/r2/` |

The D8 release rule (section 5) still applies: M-01 to M-04 must also pass on the player route,
which R3 adds (M-09).
