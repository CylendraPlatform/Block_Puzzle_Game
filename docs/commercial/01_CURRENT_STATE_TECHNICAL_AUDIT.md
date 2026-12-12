# 01 — Current-State Technical Audit

Status: DRAFT · Audit date 2026-12-12 · Code baseline `origin/main` 8b62f3f (includes SEC-IAP-001, merged from PR #39) plus open PRs #36, #37, #38 · Labels: VERIFIED / INFERRED / UNVERIFIED (see README)

**Verdict.** The puzzle engine, solver and validator are in good shape. The game is **not commercially ready**: there are no player-facing advanced mechanics, no progression beyond Classic, no economy, no hints, and no human playtest data. Most remaining work is product and content, not engine work. Passing CI does not change this verdict.

## 1. Governance (VERIFIED)

- Standards located outside the repo: AADOS v1.4, AEGS v1.2, AATOS v1.1, Claude Code Ali Mode v1.3. Applied provisionally (D1). An R2 package (AADOS 1.5 etc.) exists with self-asserted approval; see `STANDARDS_R2_COMPARISON.md`.
- Classification approved: **G1 Standard, stage P3** (D2). Economy, IAP, entitlement security and save migrations are HIGH. G2 escalation before real billing, ads or remote analytics.
- `PROJECT_MANIFEST.md` was missing; this pack adds it at the repo root.
- `main` has no branch protection (the protection API returned 404 in an earlier session); the owner-approval rule is the only merge gate.

## 2. Reusable systems

| System | Evidence | Class |
|---|---|---|
| `PuzzleEngine`, `PuzzleState` | deterministic moves, canonical hash, legal moves; `puzzle_engine.gd` 613 lines, `puzzle_state.gd` 147 | keep (VERIFIED) |
| Mechanics runtime | `effects.gd`, `conditions.gd`, `gate_rules.gd`, schedule handling `puzzle_engine.gd:134-145`; solver-checked | keep; content missing (VERIFIED) |
| `SolverV2`, `PuzzleMetrics` | BFS shortest solution with state and time caps (`solver_v2.gd:29`, default 200k states); optimal-solution count, branching, dependencies, fingerprint | keep; similarity is metadata-only (VERIFIED) |
| `LevelValidator` | 594 lines; rejects rotation and timers (`level_validator.gd:149-155`) and unknown fields (`:550`) | keep (VERIFIED) |
| `ProgressStore` | atomic write with backup and checksum (`progress_store.gd:379-405`); per-campaign data; Classic v1 migration | keep (VERIFIED) |
| `GameScreen` (v2) | undo, save retry, confirm before leaving, pause, stars (`game_screen.gd`) | keep; reachable only on dev routes or with `gameplay/engine=v2` (VERIFIED) |
| Carved Pearl skin | `board_skin.gd`; ARM frame fix on PR #38 | keep; colour-switch defect (VERIFIED) |
| IAP service | format 2 with provenance; fails closed in release (SEC-IAP-001) | keep as a stub (VERIFIED) |
| Ads, analytics | ads provider `none`; analytics writes a local log only | keep off (VERIFIED) |

## 3. Gaps

| # | Gap | Label | Addressed by |
|---|---|---|---|
| A-01 | No campaign route or chapter map for players; Chapter 1 is dev-only on PR #37 | VERIFIED | 06 R3 |
| A-02 | Advanced mechanics appear only in `levels_v2/benchmark_advanced` (`adv-001`–`003`, dev QA); no level file uses `unlock_when` | VERIFIED | 05, 06 R9 |
| A-03 | Pearl skin freezes colour-switch gates at `accepts[0]` (`board_skin.gd:208`); locked and counter gates only partly drawn from state | VERIFIED / INFERRED | 03, 06 R2 (D8) |
| A-04 | Validator accepts an unrevealable hidden piece; blocker `counter_remaining` is dead data | VERIFIED | 03 M-05, M-06 |
| A-05 | No hints, boosters, wallet or ledger; coins exist only in the IAP stub | VERIFIED | 04, 06 R5-a, R5-b, R6 |
| A-06 | No optional challenge model (move budget, timer) | VERIFIED | 02 §4, 06 R4 |
| A-07 | Saves other than `ProgressStore` are overwritten in place (Catalog on the live Classic route, settings, entitlements) | VERIFIED | 06 R1 |
| A-08 | Similarity check compares metadata only; the TD36 dependency rule and Chapter 1 criteria 9–11 are not enforced | VERIFIED | 06 R9-a |
| A-09 | No v2 level generator (deliberate; bulk generation is out of scope) | VERIFIED | 05 §5 |
| A-10 | **No human playtest recorded anywhere** | VERIFIED | 07 QG-PLAY (commercial blocker) |
| A-11 | Solver throughput 0.2–1.6 states/ms on desktop; ARM unmeasured | VERIFIED desktop / UNVERIFIED ARM | 05 §6, 06 R8 |
| A-12 | Rendering on physical ARM devices unverified; piece outlines still coarser under ARM translation | VERIFIED emulator / UNVERIFIED device | 06 R10 |
| A-13 | No colour-blind cue on colour-switch gates | VERIFIED | 03 M-08 |
| A-14 | Documentation contradictions (17 items) | VERIFIED | `DOC_RECONCILIATION.md` |

## 4. Content facts (VERIFIED)

- Classic: 100 levels, legacy engine, shortest solutions of 1–9 moves, gates and walls only.
- Chapter 1 levels 01–05 (PR #37): solver-proven par 2, 3, 4, 5, 6; the level checker passes with one allowed tutorial waiver; played on the emulator by the developer (not a playtest).
- Chapter 1 design (PR #36, contained in #37): 20 concepts; levels 06–20 are concepts with target pars only.

## 5. Test and CI state (VERIFIED)

- CI on `main` runs two jobs, `headless` and `classic-compat`. SEC-IAP-001 added `test_iap_security`.
- The full local CI list (31 tests) passed on the SEC-IAP-001 worktree; the mechanics audit ran 20 scripts, all exit 0 (03 §1).
- The combined tree of #37 and #38 has never been CI-tested; that happens in 06 R0-b.

## 6. Open PRs (VERIFIED, as of 2026-12-12)

| PR | Content | State | Plan (D10) |
|---|---|---|---|
| #38 | ARM frame geometry fix and `test_frame_geometry` | draft, CI green on its head | review and integrate first |
| #37 | Chapter 1 levels 01–05, dev route, isolated store, `test_ch1_route` | draft; conflicts with #38 only on the CI test list | update against the new `main`, keep both CI entries and all SEC-IAP-001 changes, full CI, visual and functional checks |
| #36 | Chapter 1 design and checker | draft; fully contained in #37 (head `8582304` is an ancestor) | close as superseded only after #37 is merged and no design content is missing |

No PR is merged or closed without explicit owner approval.

## 7. Not inspected in this audit

`tools/release/*`; on-device performance and rendering; `SCHEMA_V2.md` line by line.
