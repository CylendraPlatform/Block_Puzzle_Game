# 07 — QA and Acceptance Gates

Status: DRAFT rev 2 (owner review of PR #40) · Evidence rules from `.claude/rules/qa.md` and `docs/runbooks/testing.md`: log the command, environment, exit code and result; distinguish source inspection, headless tests, emulator, physical device and user playtests; never infer FPS from script-mode Godot probes.

Gate names use the prefix **QG** so they cannot be confused with governance profiles G0–G3.

## 1. Evidence classes

| Class | Meaning | Counts as |
|---|---|---|
| E1 Source inspection | code read, no run | INFERRED |
| E2 Headless test | Godot 4.7.2 `--headless --script`, exit code recorded | VERIFIED for logic |
| E3 Windowed desktop render | screenshots, `test_layout`, `shot_*` | VERIFIED for layout on desktop only |
| E4 Emulator | Android emulator, ABI recorded (native x86_64 vs ARM translation) | VERIFIED for emulator only |
| E5 Physical device | named device, **explicit owner authorization per session** | VERIFIED on that device |
| E6 Human playtest | real players, protocol in §3 | the only evidence for difficulty and fun; exploratory rounds give qualitative evidence only |

## 2. Gates

| Gate | Applies to | Pass criteria | Evidence |
|---|---|---|---|
| **QG-CI** | every PR | both CI jobs (`headless`, `classic-compat`) green on the PR head; no test removed or weakened; new behaviour has a test | E2 |
| **QG-CLASSIC** | any PR touching shared code | `validate_all` 0 failures; `test_classic_equivalence` 0 failures; Classic progress fixtures load unchanged; `gameplay/engine` unchanged | E2 |
| **QG-SAVE** | R1, R3, R6 and any save-format change (HIGH) | atomic write with fault injection at each step; old-format fixtures load; no store reads or writes another store's file; downgrade path documented; user data never erased | E2 + owner sign-off |
| **QG-LEVEL** | every campaign level | 05 §3 items 1–7: validator clean; solver-proven par equals authored par; stored solution replays; every gate binding; no unreachable gate; no move-1 exit (waiver only by a CI-limited rule); metrics recorded; similarity check; solvable with 0 coins, no hints, no boosters; does not set the deprecated blocker `counter_remaining` (OI-5) | E2 in CI per chapter folder |
| **QG-MECH** | each mechanic before its first campaign use | 03 §3 items for that mechanic done; render-vs-state regression tests over every state the mechanic can take, including after undo; end-to-end test through the player route (M-09) | E2 + E3 |
| **QG-VIS** | rendering changes | screenshots at 3 view sizes on desktop; emulator check of the same levels; ARM-translation caveat recorded | E3 + E4 |
| **QG-A11Y** | slice and every chapter | every coloured element has a symbol; touch targets ≥ 48 dp; colour-switch phases readable without colour (checked with a colour-blindness simulation) | E3 + E6 |
| **QG-HINT** | R5-a, R5-b | (1) Tier A tables complete: every reachable state either in the table or proven dead; sampled distances equal SolverV2. (2) For every slice level, a set of **alternative winning routes** (different from the stored witness, including non-optimal ones) is replayed and the classifier returns ON_OPTIMAL or SOLVABLE_OFF_PATH at every step, never DEAD_END. (3) Planted dead-end states return DEAD_END only when proven. (4) Search-budget overrun returns UNKNOWN, charges nothing. (5) Rewind is optional, and "return to where I was" restores the exact pre-rewind state. (6) No progress, star or coin reset. (7) State key covers all mechanic state. | E2 |
| **QG-ECON** | R6 (HIGH) | 04 §8 items 1–6: ledger tests; a test per row of 04 §6.4 with fault injection; property test showing no double application and no charge without delivery over random request/retry/undo/reapply/natural-trigger/crash/reload sequences; the 04 §8 item 3a scenarios (Apply → Undo → Reapply → Win; Apply → Undo → Reapply → Restart refunds; repeated Restart; Leave refunds; duplicate refund request; refund request after a win; repeated crash recovery; effect also reachable through a natural trigger; duplicate activation while pending; delivered information never refunded) with settlement read from the live-application record, not the board, and SETTLED and RELEASED mutually exclusive per `txn`; no wallet access to `entitlements.save`; release build rejects `test_only` and `verified_purchase` entries; model re-run recorded | E2 + owner sign-off |
| **QG-PLAY** | slice and every chapter | protocol §3 completed for the round type required; findings triaged; levels revised where §4 hypotheses fail clearly | E6 |
| **QG-SLICE** | R7 | all 14 levels pass QG-LEVEL; mechanics used pass QG-MECH, including end-to-end tests for locked gates, counters, hidden pieces, blockers, and colour switching when M-01 has passed (05 §4); at least three levels combine two or more advanced mechanics; chapter-map unlock tests (OI-4); QG-HINT; QG-ECON; QG-A11Y; exploratory QG-PLAY; QG-CLASSIC; owner sign-off. If colour switching was substituted, the gate is recorded as "passed without colour switching" and colour switching stays blocked for content. | all |
| **QG-CHAPTER** | each chapter in R9 | QG-LEVEL for every level; exploratory QG-PLAY for the chapter; difficulty notes compared against the blueprint | E2 + E6 |
| **QG-RELEASE** | R10 (HIGH) | every chapter passed QG-CHAPTER; **validation playtest round** (§3.2) completed; device matrix on authorized devices (E5); on-device performance measured (not script mode); signing reviewed by the owner; store listing free of third-party game references (OI-8); billing, ads and remote analytics still disabled unless G2 was approved; rollback plan (08) rehearsed | E5 + E6 + owner sign-off |

## 3. Human playtest protocol (QG-PLAY)

The absence of human playtest data is a **commercial acceptance blocker** (owner requirement 3). No document may call a difficulty curve verified on the basis of solver numbers (requirement 4).

Common rules: players are not developers of the game; record only age band and puzzle-game experience (no personal data); a debug QA build logs per-level time, moves, undos, restarts, hints, boosters and quits on the device; logs are collected by hand with the tester's consent; no remote analytics (D7).

### 3.1 Exploratory rounds (slice and every chapter)
- **At least 5 independent players.** This is enough to find usability problems (unclear rules, misleading visuals, confusing hint messages); it is **not** enough for reliable completion percentages (OI-9).
- Think-aloud for the first levels of each new mechanic, then silent play; a 5-point clarity and fun rating per level; a short interview.
- Output: a list of usability findings with severity, and per-level observations. Percentages from these rounds are reported only as counts ("4 of 5 completed"), never as rates.

### 3.2 Validation round (before release, QG-RELEASE)
- **At least 30 independent players** who did not take part in exploratory rounds, covering every chapter (players may each cover a subset, as long as every level has at least 30 attempts).
- Completion rates are reported with 95% Wilson confidence intervals. With 30 attempts the interval spans about 10–17 percentage points on each side of the observed rate, depending on the rate; a level fails a threshold only when the upper bound of its interval is below that threshold.
- The owner may raise the sample size; the round design (player sourcing, consent text, build) is approved by the owner before it runs.

## 4. Playtest thresholds (provisional design hypotheses, OI-9)

These thresholds are hypotheses to be tested, not acceptance facts. Exploratory rounds check them qualitatively; the validation round tests them statistically (§3.2).

| Metric | Teach and relief levels | Peak levels |
|---|---|---|
| Completion without hints | ≥ 90% | ≥ 60% |
| Median moves / par | ≤ 1.5 | ≤ 2.0 |
| Clarity rating (1–5) | ≥ 4.0 | ≥ 3.5 |
| Players unable to say why a gate opened or closed | 0 | 0 |

A level that clearly fails is revised or replaced, never shipped with a note. The last row is a usability criterion and applies in every round.

## 5. Evidence record

Each gate result goes in the PR body. For QG-SLICE, QG-CHAPTER and QG-RELEASE it is also recorded under `docs/qa/<milestone>/README.md`, with commands, environment, exit codes and artefact hashes.
