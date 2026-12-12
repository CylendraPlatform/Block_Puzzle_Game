# 03 — Advanced Mechanics Integration Matrix

Status: DRAFT · Code baseline `origin/main` 8b62f3f · Labels: VERIFIED / INFERRED / UNVERIFIED (defined in `README.md`)

This matrix states, per mechanic, how far it is integrated end to end, from level schema to content a player can reach. A mechanic may appear in campaign content only when every column is complete and its QA gate (07, QG-MECH) has passed.

## 1. Sources of evidence

- Engine and rules: `scripts/core/puzzle_engine.gd` (613 lines), `puzzle_state.gd`, `effects.gd`, `conditions.gd`, `gate_rules.gd`, `solver_v2.gd`, `level_validator.gd` (594 lines).
- Session: `scripts/core/puzzle_session_v2.gd:28-35` (undo restores a full state snapshot). Restart rebuilds from the level definition.
- Views: `scripts/game/board_view_v2.gd` (1,127 lines) and the Carved Pearl skin `scripts/presentation/board_skin.gd` (656 lines).
- Tests run during the commercial audit (Godot 4.7.2 headless, desktop Windows, branch `feat/ch1-levels` = PR #37 head): 20 scripts, all exit 0, including `test_v2_foundation`, `test_v2_session`, `test_v2_solver`, `test_m1_1_phase_a`–`d`, `test_m1_1_fixes`, `test_m1_2_*`, `proto_gates_check` (106 passes), `test_ch1_route` (83 checks), `test_game_screen` (110 passes). Logs were kept in the session scratch folder, not in the repo.
- Content reachable by players: Classic `levels/` (legacy engine). The v2 folders `levels_v2/benchmark`, `benchmark_advanced`, `gate_proto`, `pilot`, `td36` are dev/QA routes gated by `DevAccess`. Chapter 1 (`levels_v2/chapter1/`) exists only on PR #37.

## 2. Matrix

| Mechanic | Schema / validator | Engine + solver | Undo / restart | BoardViewV2 | Pearl skin | Tutorial | Content |
|---|---|---|---|---|---|---|---|
| Positioned gates, walls, colours | VERIFIED | VERIFIED | VERIFIED | VERIFIED | VERIFIED (ARM frame fix pending PR #38) | none | Ch1 01–05 (PR #37, dev route) |
| Irregular polyomino pieces | VERIFIED | VERIFIED | VERIFIED | VERIFIED | VERIFIED (geometry tests) | none | gate_proto, td36 (dev only) |
| Locked gate + `piece_exited` trigger → `unlock_gate` | VERIFIED | VERIFIED | VERIFIED | VERIFIED (lock symbol) | INFERRED: symbol only, no dimming | none | QA only (`adv-*`) |
| `unlock_when` conditions (all / any) | VERIFIED | VERIFIED | VERIFIED | INFERRED: no cue shows the condition | INFERRED | none | **no level file uses it** |
| Counter gate (`counter.remaining`, `decrement_counter`) | VERIFIED | VERIFIED | VERIFIED | VERIFIED (badge) | INFERRED: badge only | none | QA only (`adv-001`) |
| Triggers and cascades | VERIFIED; bounded by construction (the only cascade is decrement → counter opens). `MAX_CASCADE=32` appears in docs, not in code | VERIFIED | VERIFIED | VERIFIED (flash) | INFERRED | none | QA only |
| Hidden piece + `reveal_piece` | VERIFIED; **gap:** the validator accepts a hidden piece that nothing can reveal | VERIFIED | VERIFIED | VERIFIED ("?" tile) | VERIFIED | none | QA only (`adv-002`) |
| Blocker + `remove_blocker` | VERIFIED; **gap:** blocker `counter_remaining` is validated and stored but never decremented (dead data) | VERIFIED | VERIFIED | VERIFIED (hatched tile) | INFERRED | none | QA only (`adv-002`) |
| Colour-switch gate (`color_schedule`; phase = `move_number % len`, `puzzle_engine.gd:144-145`) | VERIFIED | VERIFIED (phase is part of state; integrity check `puzzle_engine.gd:427-428`) | VERIFIED (phase follows `move_number`, which rewinds on undo) | VERIFIED colour only, no symbol | **DEFECT, VERIFIED: door colour and glyph frozen at `accepts[0]` (`board_skin.gd:208`); phase never read** | none | QA only (`adv-003`) |
| Rotation | rejected (`level_validator.gd:149-153`) | n/a | n/a | n/a | n/a | n/a | out of scope |
| Level timer | rejected as a level rule (`level_validator.gd:154-155`); session policy only (02 §4.3) | n/a | n/a | n/a | n/a | n/a | optional challenge only |

## 3. Work required before campaign use

| ID | Mechanic | Work | Roadmap | Gate |
|---|---|---|---|---|
| M-01 | Colour-switch gate | State-aware skin: current colour, symbol and next-colour cue, read from live `PuzzleState` (D8). Regression test rendering every phase and comparing with state. | R2 | QG-MECH, QG-VIS |
| M-02 | Locked gate | Skin dimming plus lock symbol from live state; visible unlock transition. | R2 | QG-MECH |
| M-03 | Counter gate | Skin badge shows live `remaining`; tested after each decrement and after undo. | R2 | QG-MECH |
| M-04 | `unlock_when` | A readable cue for the condition (which pieces or events open the gate). Without a cue the mechanic stays out of content. | R2 | QG-MECH |
| M-05 | Hidden piece | Validator rule rejecting a hidden piece with no reveal trigger, plus solver confirmation. | R2 | QG-LEVEL |
| M-06 | Blocker | Implement `counter_remaining` or drop it from the accepted schema. Default proposal: drop it (no content uses it). Open item OI-5. | R2 | QG-LEVEL |
| M-07 | All | First-time explanation card and one pure teaching level per mechanic. | R7 | QG-SLICE |
| M-08 | All | Colour-blind symbol on every coloured element, including each colour-switch phase. | R2 | QG-A11Y |

## 4. Interaction with campaign systems

- **Hints (D6):** a stored solution is a sequence of actions. On-path detection uses the canonical state hash, which must include gate phase, counters, locks, reveals and blockers (INFERRED from `puzzle_state.gd`; proved by a test in R5).
- **Boosters (D7):** a booster is an engine action applying an existing effect. Colour-switch phase is tied to `move_number`, so a booster must not advance `move_number`, or it would change gate colours (design rule; tested in R6).
- **Par and stars:** par comes from SolverV2 over the full mechanic set. Mechanics add state, so solver cost must be measured per level (D9).
- **Undo:** snapshot undo covers every mechanic (VERIFIED, `puzzle_session_v2.gd:28-35`).

## 5. Release rule (D8)

No campaign level that uses colour-switch, locked, counter or `unlock_when` gates is released until M-01–M-04 pass QG-MECH and QG-VIS on the rendering path players use. Levels that use only positioned gates, walls and irregular shapes are not blocked by this rule.
