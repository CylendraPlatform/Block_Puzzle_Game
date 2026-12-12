# 08 — Risk Register and Rollback Plan

Status: DRAFT · Likelihood (L) and impact (I) on a 1–3 scale; score = L × I. Owner: the project owner unless stated. Likelihoods are judgements (INFERRED) unless a source is cited.

## 1. Risk register

| ID | Risk | L | I | Score | Evidence | Mitigation | Trigger to act |
|---|---|---|---|---|---|---|---|
| RK-01 | No human playtest data; difficulty curve and fun unproven | 3 | 3 | 9 | VERIFIED: no playtest recorded anywhere (`DOC_RECONCILIATION.md` C-14) | QG-PLAY mandatory for the slice and every chapter; slice before mass production | any chapter without QG-PLAY |
| RK-02 | Colour-switch gates render the wrong colour in the Pearl skin | 3 | 3 | 9 | VERIFIED `board_skin.gd:208` | R2 before any colour-switch content (03 §5) | a colour-switch level in a release candidate |
| RK-03 | Save corruption on crash (Catalog, settings, entitlements overwritten in place) | 2 | 3 | 6 | VERIFIED `catalog.gd:58-61`, `settings.gd:37-40`, `iap_service.gd:147-153` | R1 atomic writes with fault injection and `.bak` recovery | any new save file before R1 |
| RK-04 | Solver too slow for harder chapters | 2 | 2 | 4 | VERIFIED desktop 0.2–1.6 states/ms; ARM not measured | offline caps (05 §6); R8 profiling; redesign levels over cap | a level over its cap |
| RK-05 | Classic regressions while building the campaign | 1 | 3 | 3 | Classic isolated by the engine flag and `classic-compat` CI | QG-CLASSIC on every shared-code PR; campaign on its own route and store | `classic-compat` red |
| RK-06 | Coins accumulate and lose meaning | 3 | 1 | 3 | model finding E-F2 (04 §5), assumption-based | later cosmetic sink (OI-6); re-run the model with playtest data | playtest median balance > 1,000 by chapter 5 |
| RK-07 | An entitlement or coin grant becomes reachable in release | 1 | 3 | 3 | SEC-IAP-001 fails closed; `test_iap_security` in CI | wallet refuses `test_only` and `verified_purchase` in release; CI grep against `entitlements.save` use | any new grant path |
| RK-08 | Near-duplicate levels slip through | 2 | 2 | 4 | VERIFIED: `PuzzleMetrics.similarity` compares metadata only | R9-a position-aware check before R9 | first duplicate found in review |
| RK-09 | Mechanic states unreadable (locks, counters, conditions) | 2 | 3 | 6 | INFERRED skin gaps (03) | QG-MECH, QG-A11Y, QG-PLAY clarity threshold | clarity rating below threshold |
| RK-10 | Rendering differs on real ARM devices | 2 | 2 | 4 | VERIFIED: Geometry2D breaks under ARM translation; physical ARM untested | PR #38 fix; QG-VIS; device check only with authorization | first authorized device run |
| RK-11 | Drift between PRs #37 and #38 (combined tree never CI-tested) | 2 | 2 | 4 | VERIFIED: they conflict on the CI test list only | R0-b keeps both entries; full CI on the combined head | CI red on R0-b |
| RK-12 | Governance standard version changes mid-project | 2 | 1 | 2 | VERIFIED: R2 package exists, approval self-asserted | `STANDARDS_R2_COMPARISON.md`; adopt only after confirmation | owner confirms R2 |
| RK-13 | Original-content rule: the README names a third-party title | 2 | 2 | 4 | VERIFIED `README.md:3` | owner review (OI-8) before any public listing | store listing work (R10) |
| RK-14 | Shared physical device touched without authorization | 1 | 3 | 3 | standing owner rule | emulator by default; device only with explicit per-session approval | any device task |
| RK-15 | Scope creep into new mechanics before launch | 2 | 2 | 4 | the old roadmap lists sticky pieces, joined locks and more | launch scope limited to the 8 existing mechanics (02 §9) | a new mechanic proposed before QG-RELEASE |

## 2. Rollback plan per change class

| Change class | Rollback | Data safety |
|---|---|---|
| Documentation (this pack) | revert the docs PR | nothing affected |
| Rendering (R0-a, R2) | revert the merge commit | nothing affected |
| Campaign route (R3) | route flag off; revert | campaign store isolated; Classic untouched |
| Save foundation (R1, HIGH) | revert the writer; readers keep accepting the old format and the `.bak` | no file deleted; old readers can read what the new writer wrote (downgrade fixtures) |
| Wallet (R6, HIGH) | feature flag off; revert | wallet files are new and separate; leaving them on disk is harmless; progress and entitlements untouched |
| Hints and challenges (R4, R5) | flag off; revert | stars already earned stay stored |
| Content (R9) | remove the chapter folder and catalog entry | progress for removed levels stays stored and is ignored, never deleted |
| Release (R10) | previous store release stays live; staged rollout halted | no server-side state exists |

Rules: no force-push; no history rewrite on shared branches; a rollback is always a new revert commit through a PR; a rollback never deletes user save files.

## 3. Failure scenarios (G1 list)

| Scenario | Expected behaviour | Test |
|---|---|---|
| Crash during a progress write | previous file or `.bak` loads; committed stars are kept | fault injection (exists for `ProgressStore`) |
| Crash during a ledger append | corrupt last line dropped; earlier balance valid | 04 §8 |
| Edited ledger file | chain check fails; read-only safe mode with the last valid balance | 04 §8 |
| Unknown level-file field | validator rejects the level; it is not playable | exists (`level_validator.gd:550`) |
| Solver over cap at authoring time | level not shipped | QG-LEVEL |
| Hint data missing for a level | hint button disabled with an explanation; no live search | QG-HINT |
| Release build receives a simulated purchase | refused with `release_blocked` | exists (`test_iap_security`) |
