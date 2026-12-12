# 05 — 100-Level Chapter Blueprint

Status: DRAFT · Baseline: launch target of at least 100 original levels in 10 chapters; a vertical slice of 12–15 polished levels first; **no bulk level generation in this phase** (owner requirements 5–7).

This is a blueprint, not content. No level files are produced by this document. Every par, difficulty and state count below is a **target (UNVERIFIED)** unless marked proven. Solver move counts are not evidence of a commercial difficulty curve; only human playtests are (owner requirement 4, QG-PLAY in 07).

## 1. Structure

- 10 chapters × 10 levels = 100 campaign levels (proposal; the owner set "at least 100 across 10 chapters", so uneven chapters remain possible, OI-7).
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

## 4. Vertical slice (12–15 levels, before any mass production)

Proposal: **14 levels** that exercise every commercial system at least once.

| # | Level | Purpose | Status |
|---|---|---|---|
| 1–5 | Ch1 01–05 | onboarding, stars, par | built (PR #37), solver-proven, not playtested |
| 6 | Ch1 06 Three Lanes | first three-piece loop | concept |
| 7 | Ch1 07 Square Peg | O4 shape | concept |
| 8 | Ch1 09 Hook | first irregular shape | concept |
| 9 | Ch3 teach | locked gate tutorial card | concept |
| 10 | Ch3 practise | key plus ordering | concept |
| 11 | Ch4 teach | counter gate, badge readability | concept |
| 12 | Ch5 teach | blocker, plus the "clear blocker" booster on its allow-list | concept |
| 13 | Ch8 teach | colour-switch gate; **only after D8 rendering passes** | concept; may be swapped for a Ch6 teach level if D8 is late |
| 14 | Slice finale | two mechanics combined | concept |

Two of these carry an optional move-budget challenge and one an optional timer challenge (02 §4).

The slice also needs: chapter map, hints with stored paths, wallet and ledger, star caps for assisted attempts, first-time cards, colour-blind symbols, Classic untouched.

**Slice exit criteria:** QG-SLICE in 07, including the human playtest bar. Content production (roadmap R9) does not start until QG-SLICE passes.

## 5. Production pipeline after the slice

1. Concept card per level (intent, new idea, dependency, relief or peak role).
2. Hand authoring in the level editor or JSON, with solver feedback.
3. Offline checks (§3) in CI per chapter folder, as `proto_gates_check.gd` does for Chapter 1.
4. Solution path export for hints (stored per level).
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
