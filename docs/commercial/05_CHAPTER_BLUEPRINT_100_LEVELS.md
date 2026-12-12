# 05 — 100-Level Chapter Blueprint

Status: DRAFT rev 2 (owner review of PR #40) · Baseline: launch target of at least 100 original levels in 10 chapters; a 14-level vertical slice first (OI-11); **no bulk level generation in this phase** (owner requirements 5–7).

This is a blueprint, not content. No level files are produced by this document. Every par, difficulty and state count below is a **target (UNVERIFIED)** unless marked proven. Solver move counts are not evidence of a commercial difficulty curve; only human playtests are (owner requirement 4, QG-PLAY in 07).

## 1. Structure

- **Baseline: 10 chapters × 10 levels = 100 campaign levels (OI-7, approved).** Allocation between chapters may change when playtesting supports it; the launch total stays at least 100 levels.
- Each chapter introduces **at most one** new mechanic (03), in this order: teach → practise → relief → combine → peak.
- Classic's 100 levels are a separate mode and do not count toward the 100.

### Chapter template (10 levels)

| Slot | Role | Rule |
|---|---|---|
| 1 | Teach | New mechanic alone, one obvious solution path, first-time card |
| 2–3 | Practise | Mechanic plus one familiar idea |
| 4 | Relief | Deliberately easier, a different spatial idea |
| 5–7 | Combine | Mechanic interacting with earlier ones; at least one genuine multi-piece dependency |
| 8 | Relief or choice | Easier, or a level that teaches a real choice |
| 9 | Peak | Hardest of the chapter |
| 10 | Finale | Every chapter idea together; may be slightly easier than slot 9 |

## 2. Chapters

The existing 20-concept Chapter 1 matrix (`design/chapter1/CHAPTER1_DESIGN.md`, PR #36/#37) contains only positioned gates, walls and shapes. It is split without loss across Chapters 1 and 2. Levels 01–05 are built and solver-proven on PR #37.

| Ch | Title (working) | New idea | Mechanics allowed | Board range | Par target | Source |
|---|---|---|---|---|---|---|
| 1 | First Doors | positioned doors, walls, order | gates, walls, I/O shapes | 5×5–6×6 | 2–8 (01–05 proven: 2, 3, 4, 5, 6) | CH1 matrix 01–10 |
| 2 | Shapes and Parking | L/T shapes, parking, mutual locks | + L, T shapes | 6×6–7×8 | 6–18 (15 proven: 9) | CH1 matrix 11–20 |
| 3 | Keys | locked gate opened by a piece exiting | + locked gate, `piece_exited` → `unlock_gate` | 5×5–6×6 | 4–12 | new |
| 4 | Counting | counter gate | + counter gate | 5×5–6×6 | 5–14 | new (QA seed `adv-001`, concept only) |
| 5 | Clear the Way | removable blockers | + blocker, `remove_blocker` | 5×5–6×7 | 5–14 | new (QA seed `adv-002`, concept only) |
| 6 | Hidden | hidden pieces revealed by events | + hidden piece, `reveal_piece` | 5×5–6×7 | 6–16 | new |
| 7 | Conditions | gates opening on all/any conditions | + `unlock_when` | 6×6–7×7 | 8–18 | new; needs M-04 cue |
| 8 | Shifting Doors | colour-switch gates | + `color_schedule` | 5×5–6×7 | 6–16 | new; **blocked until D8 passes (03 §5)** |
| 9 | Machines | two-mechanic combinations | any two of 3–8 | 6×6–7×8 | 10–20 | new |
| 10 | Mastery | full mix | all | 6×6–7×8 | 12–24 | new |

Board limits: at most 7 columns; no single-cell pieces on 7-column boards (touch target, 02 §8).

## 3. Per-level acceptance (applies to every level; full list in 07, QG-LEVEL)

1. `LevelValidator` clean; schema v2.
2. SolverV2 proves the shortest solution; it equals the authored par; the stored solution replays to a win.
3. Every gate is binding (widening it to the full edge shortens the solution); no gate is unreachable.
4. No exit on move 1, except tutorial levels with an explicit, CI-limited waiver (pattern from PR #36).
5. Metrics recorded: optimal-solution count, branching, proven dependencies, `genuine_multi_piece`, structural fingerprint, states explored, solve time.
6. Not a near-duplicate of any earlier campaign level. Today `PuzzleMetrics.similarity` compares metadata only (VERIFIED); a position-aware check is a prerequisite for content production (roadmap R9-a).
7. Solvable with zero coins, no hints and no boosters.
8. Human playtest evidence recorded (07, QG-PLAY) before the level ships.

## 4. Vertical slice (14 levels, OI-11 approved, before any mass production)

The slice must genuinely represent the commercial game: advanced mechanics and their interactions, campaign progression, hints, rewards, boosters and the chapter map (OI-11). It is organised as three slice chapters so that the chapter-unlock rule (OI-4) is exercised twice.

| # | Slice chapter | Level | Mechanics | Systems exercised | Status |
|---|---|---|---|---|---|
| 1 | A | Ch1 01 First Door | gates | onboarding, map, first stars | built (PR #37), solver-proven, not playtested |
| 2 | A | Ch1 02 Around the Stone | gates, walls | Undo-scoring note (OI-2) | built |
| 3 | A | Ch1 03 Make Way | gates, order | first hint tutorial (ON_OPTIMAL) | built |
| 4 | A | Ch1 04 Crossing | mutual block | hint on an alternative route (SOLVABLE_OFF_PATH) | built |
| 5 | A | Ch1 05 Who Goes First | three-piece chain | dead-end check and optional rewind | built |
| 6 | A | Ch2 13 Deadlock | L4 irregular shape, mutual lock | optional move-budget challenge | concept |
| 7 | B | Ch3 teach | **locked gate** + `piece_exited` → `unlock_gate` | first-time card | concept |
| 8 | B | Ch4 teach | **counter gate** (two keys) | badge readability; optional timer challenge | concept |
| 9 | B | Ch5 teach | **blocker** + `remove_blocker` trigger | "clear blocker" booster on the allow-list; undo-after-booster refund path | concept |
| 10 | B | Ch6 teach | **hidden piece** + `reveal_piece` | "reveal piece" booster | concept |
| 11 | C | Combo 1 | **counter gate + blocker**: each key exit decrements the counter; one exit also clears the blocker sealing the last lane | two-mechanic chain | concept |
| 12 | C | Combo 2 | **hidden piece + locked gate**: the revealed piece's own gate stays locked until another piece exits | two-mechanic chain; Tier B hint expected | concept |
| 13 | C | Combo 3 | **colour-switch gate + locked gate** | phase readability under undo | concept; **blocked by D8 (M-01)** |
| 14 | C | Slice finale | three of: locked, counter, hidden, blocker (colour-switch if D8 has passed) | everything above; optional move-budget challenge | concept |

- At least three levels (11–13, plus 14) combine two or more existing advanced mechanics.
- `unlock_when` is not in the slice: it needs the condition cue (M-04) first.
- **D8 dependency:** if M-01 has not passed QG-MECH and QG-VIS when the slice is assembled, level 13 is replaced by a **counter gate + hidden piece** combination and the slice report states that colour switching is not yet represented. QG-SLICE cannot be marked fully passed for colour switching until M-01 passes.
- Every slice level: QG-LEVEL, solvable with a zero balance, hint data (Tier A or B) shipped, booster allow-list declared.

**End-to-end tests required for the slice (M-09, QG-SLICE):**
- per mechanic, through the player route with real input events: locked gate (opens after the trigger exit, stays drawn as locked before), counter (badge equals `remaining` after each decrement and after undo), hidden piece (revealed on the event, "?" before), blocker (removed by trigger and by booster; restored by undo), colour switching (rendered colour equals the state phase after every move and undo, **only when M-01 has passed**);
- progression: completing slice chapter A unlocks B without stars; B unlocks C;
- economy: coins earned for first clears, star tiers and chapter clears; one hint purchase settled; one booster refunded after undo; recovery after a simulated crash between reserve and settle (04 §6.4);
- hints: each class (ON_OPTIMAL, SOLVABLE_OFF_PATH, DEAD_END, UNKNOWN where reachable) shown once; rewind and "return to where I was" reversibility;
- Classic untouched (QG-CLASSIC).

**Slice exit criteria:** QG-SLICE in 07, including the exploratory playtest round. Content production (roadmap R9) does not start until QG-SLICE passes.

## 5. Production pipeline after the slice

1. Concept card per level (intent, new idea, dependency, relief or peak role).
2. Hand authoring in the level editor or JSON, with solver feedback.
3. Offline checks (§3) in CI per chapter folder, as `proto_gates_check.gd` does for Chapter 1.
4. Hint data export per level: Tier A solvable-state table, or Tier B optimal-solution graph (02 §5.1), with its size recorded.
5. Designer review against neighbours (similarity and intent).
6. Playtest per chapter (QG-PLAY), then chapter lock.

No generator is used for campaign content. The only generator in the repo targets Classic v1 levels; the TD36 documents rejected bulk generation, and 6 of 8 TD36 fixtures failed as seeds because they repeat one shuttle pattern (VERIFIED in the audit).

## 6. Solver budget per chapter

Measured desktop throughput is 0.2–1.6 states/ms (VERIFIED: `adv-001` 0.20; `proto_c` 50,230 states in 146.7 s; `ch1_05` 5,841 states in 15.6 s). ARM throughput is not measured (D9). Proposed offline caps, to be confirmed by R8 profiling:

| Chapters | State cap per level (offline) | Expected desktop time |
|---|---|---|
| 1–2 | 100k | under 8 min worst case |
| 3–6 | 200k (the `SolverV2.solve` default) | under 17 min worst case |
| 7–10 | to be set after R8 profiling | unknown |

A level whose solve exceeds its cap is redesigned or deferred; it is never shipped with an unproven par.
