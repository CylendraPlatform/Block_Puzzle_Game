# 07 — QA and Acceptance Gates

Status: DRAFT · Evidence rules from `.claude/rules/qa.md` and `docs/runbooks/testing.md`: log the command, environment, exit code and result; distinguish source inspection, headless tests, emulator, physical device and user playtests; never infer FPS from script-mode Godot probes.

Gate names use the prefix **QG** so they cannot be confused with governance profiles G0–G3.

## 1. Evidence classes

| Class | Meaning | Counts as |
|---|---|---|
| E1 Source inspection | code read, no run | INFERRED |
| E2 Headless test | Godot 4.7.2 `--headless --script`, exit code recorded | VERIFIED for logic |
| E3 Windowed desktop render | screenshots, `test_layout`, `shot_*` | VERIFIED for layout on desktop only |
| E4 Emulator | Android emulator, ABI recorded (native x86_64 vs ARM translation) | VERIFIED for emulator only |
| E5 Physical device | named device, **explicit owner authorization per session** | VERIFIED on that device |
| E6 Human playtest | real players, protocol in §3 | the only evidence for difficulty and fun |

## 2. Gates

| Gate | Applies to | Pass criteria | Evidence |
|---|---|---|---|
| **QG-CI** | every PR | both CI jobs (`headless`, `classic-compat`) green on the PR head; no test removed or weakened; new behaviour has a test | E2 |
| **QG-CLASSIC** | any PR touching shared code | `validate_all` 0 failures; `test_classic_equivalence` 0 failures; Classic progress fixtures load unchanged; `gameplay/engine` unchanged | E2 |
| **QG-SAVE** | R1, R3, R6 and any save-format change (HIGH) | atomic write with fault injection at each step; old-format fixtures load; no store reads or writes another store's file; downgrade path documented; user data never erased | E2 + owner sign-off |
| **QG-LEVEL** | every campaign level | 05 §3 items 1–7: validator clean; solver-proven par equals authored par; stored solution replays; every gate binding; no unreachable gate; no move-1 exit (waiver only by a CI-limited rule); metrics recorded; similarity check; solvable with 0 coins, no hints, no boosters | E2 in CI per chapter folder |
| **QG-MECH** | each mechanic before its first campaign use | 03 §3 items for that mechanic done; render-vs-state regression tests over every state the mechanic can take, including after undo | E2 + E3 |
| **QG-VIS** | rendering changes | screenshots at 3 view sizes on desktop; emulator check of the same levels; ARM-translation caveat recorded | E3 + E4 |
| **QG-A11Y** | slice and every chapter | every coloured element has a symbol; touch targets ≥ 48 dp; colour-switch phases readable without colour (checked with a colour-blindness simulation) | E3 + E6 |
| **QG-HINT** | R5 | hint is always a stored optimal next move when on path; rewind is reversible and resets no progress; no live unbounded search; state hash covers all mechanic state | E2 |
| **QG-ECON** | R6 (HIGH) | 04 §8 tests pass; no wallet access to `entitlements.save`; release build rejects `test_only` and `verified_purchase` ledger entries; model re-run recorded | E2 + owner sign-off |
| **QG-PLAY** | slice and every chapter | protocol §3 completed; thresholds §4 met, or the level is revised | E6 |
| **QG-SLICE** | R7 | QG-LEVEL for all slice levels; QG-MECH for the mechanics used; QG-HINT; QG-ECON; QG-A11Y; QG-PLAY; QG-CLASSIC; owner sign-off | all |
| **QG-CHAPTER** | each chapter in R9 | QG-LEVEL for every level; QG-PLAY for the chapter; difficulty notes compared against the blueprint | E2 + E6 |
| **QG-RELEASE** | R10 (HIGH) | every chapter passed QG-CHAPTER; device matrix on authorized devices (E5); on-device performance measured (not script mode); signing reviewed by the owner; billing, ads and remote analytics still disabled unless G2 was approved; rollback plan (08) rehearsed | E5 + owner sign-off |

## 3. Human playtest protocol (QG-PLAY)

The absence of human playtest data is a **commercial acceptance blocker** (owner requirement 3). No document may call a difficulty curve verified on the basis of solver numbers (requirement 4).

- **Players:** at least 5 per round, none of them a developer of the game. Record age band and puzzle-game experience only; no personal data.
- **Build:** a debug QA build with local logging of per-level time, moves, undos, restarts, hints and quits. Logs stay on the device and are collected by hand with the tester's consent. No remote analytics (D7).
- **Session:** think-aloud for the first 3 levels, then silent play; a 5-point rating per level for clarity and fun; a short interview.
- **Recorded per level:** median time, median moves against par, completion rate, hint use, quit points, ratings.

## 4. Proposed playtest thresholds (owner to confirm, OI-9)

| Metric | Teach and relief levels | Peak levels |
|---|---|---|
| Completion without hints | ≥ 90% | ≥ 60% |
| Median moves / par | ≤ 1.5 | ≤ 2.0 |
| Clarity rating (1–5) | ≥ 4.0 | ≥ 3.5 |
| Players unable to say why a gate opened or closed | 0 | 0 |

A level that fails is revised or replaced, never shipped with a note.

## 5. Evidence record

Each gate result goes in the PR body. For QG-SLICE, QG-CHAPTER and QG-RELEASE it is also recorded under `docs/qa/<milestone>/README.md`, with commands, environment, exit codes and artefact hashes.
