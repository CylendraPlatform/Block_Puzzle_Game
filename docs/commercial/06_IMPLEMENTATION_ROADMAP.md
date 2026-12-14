# 06 — Dependency-Aware Implementation Roadmap

Status: DRAFT rev 2 (owner review of PR #40) · Supersedes the ordering in `docs/roadmap/COMMERCIAL_GAME_ROADMAP.md` (REA-02), whose P2 lives/fail-on-timeout plan conflicts with D5. Milestone IDs here use the prefix **R** to avoid the existing M1.x numbering collision (see `DOC_RECONCILIATION.md`).

Every item is a separate PR, a draft until the owner approves it. Risk levels follow AADOS v1.5 §17C (aligned 2026-12-14 from AADOS v1.4 §17C). Sizes are rough (S ≤ 2 days, M ≤ 1 week, L ≤ 3 weeks of one executor) and UNVERIFIED.

## 1. Dependency graph

```
R0 PR integration ──┐
                    ├─> R1 Save foundation ─────────────────────────> R6 Wallet, ledger, lifecycle ──┐
                    │                                                         ^                      │
                    ├─> R2 State-true rendering (D8) ─────────────────────────┼──────────────────────┤
                    │                                                         │                      │
                    ├─> R3 Campaign route + chapter map (D3, D4, OI-4) ──> R4 Challenges (D5)         │
                    │            │                                            │                      │
                    │            └──> R5-b Hint runtime (D6) ─────────────────┘                      │
                    │                     ^                                                          v
R8 Solver profiling (D9) ──> R5-a Offline hint data (tables / graphs) ────────────────> R7 Vertical slice (14 levels)
                                                                                                     │ QG-SLICE + exploratory playtest
                                                                                                     v
                                                              R9 Content production (chapters, per-chapter gates)
                                                                                                     │ validation playtest round
                                                                                                     v
                                                              R10 Release readiness (device matrix, store)
                                                                                                     │
                                                                          (separate owner decision)  v
                                                              R11 G2 escalation: billing/ads/analytics (not scheduled)
```

## 2. Items

| ID | Name | Scope | Risk | Depends on | Acceptance (summary) | Gate | Rollback | Size |
|---|---|---|---|---|---|---|---|---|
| R0-a | Integrate PR #38 | ARM frame geometry fix | MEDIUM | owner approval | CI green on the new head after merging `main`; `test_frame_geometry` in CI | QG-CI | revert merge commit | S |
| R0-b | Update PR #37 | merge new `main` (incl. #39, #38); keep **both** CI test entries and all SEC-IAP-001 changes | MEDIUM | R0-a | combined full CI green; `test_ch1_route`, `test_iap_security`, `test_frame_geometry` all in CI; visual check of Ch1 01–05 | QG-CI, QG-VIS | revert merge commit | S |
| R0-c | Close PR #36 | only after #37 is merged; confirm `CHAPTER1_DESIGN.md` content on `main` equals #36's | LOW | R0-b | diff of design files #36 vs main is empty | — | reopen PR | S |
| R0-d | Housekeeping | commit 20 missing `.gd.uid` files; add `docs/.gdignore` after verifying `test_td36_benchmarks` and `audit_levels.gd`; align governance/agent docs with R2 (`AADOS v1.5`, `AEGS v1.3`, `AATOS v1.2`, `Ali Mode v1.4`) | LOW | — | CI green incl. `test_td36_benchmarks` | QG-CI | revert | S |
| R1 | Save foundation | **Merged (`a3490fe`, PR `#41`).** Atomic writes (`AtomicFile`) for Catalog, settings, entitlements; `Progress.store_for(campaign)` | **HIGH** (migration) | R0 | fault-injection tests (`test_save_foundation`, 223 checks); existing saves unchanged | QG-SAVE | revert PR `#41` | M |
| R2 | State-true rendering | **Merged (`2ab25ab`, PR `#42`, incl. R2-V01 `931d533`).** `GateLook.describe()`, live state-driven doors/cues, colour-blind symbols, `CampaignRules`, M-06 decision B. Desktop-verified; device/emulator QA pending | MEDIUM | R0-a | `test_r2_state_rendering` (502 checks); desktop PNGs; Android device QA pending | QG-MECH, QG-VIS, QG-A11Y | revert PR `#42` | M |
| R3 | Campaign route | new campaign id and catalog, chapter map, chapter unlock on completion of mandatory levels without stars (OI-4), player-facing route to `GameScreen` (v2) **without** changing `gameplay/engine` for Classic; isolated store `user://campaign/` via the R1 interface | MEDIUM | R1 | Classic route untouched (`test_classic_equivalence`, `classic-compat` CI); campaign progress isolated; unlock-rule tests | QG-CI, QG-SAVE | route behind a build flag that defaults off until slice approval | M |
| R4 | Challenge model | par stars (exist); Undo-scoring note in the UI (OI-2); optional `challenge.move_budget` schema + validator + solver check; timer as session policy; assisted-attempt 2-star cap for hints and boosters (OI-3) | MEDIUM | R3 | challenge never blocks progress; star-cap tests; schema validator tests | QG-LEVEL | schema field optional; remove field support | M |
| R5-a | Offline hint data | content-pipeline tool: full reachable-state enumeration → Tier A solvable-state table when under the cap; otherwise Tier B optimal-solution graph; size report per level; test that the table key covers all mechanic state and nothing irrelevant | MEDIUM | R8 (caps), R3 | Tier A tables are complete (every reachable state classified); table distances equal SolverV2 results on sampled states; total size within budget | QG-HINT | tool only; no runtime effect | M |
| R5-b | Hint runtime | classification ON_OPTIMAL / SOLVABLE_OFF_PATH / DEAD_END / UNKNOWN (02 §5.2); bounded on-device search for Tier B; optional, reversible rewind with a return point; free dead-end check | MEDIUM | R5-a, R3 | alternative solutions never labelled wrong; dead end reported only when proven; UNKNOWN never charged; rewind reversible; no progress reset; search budget enforced | QG-HINT | feature flag off | M |
| R6 | Wallet, ledger and lifecycle | 04 §6–7: wallet files, ledger, earn rules, transaction lifecycle (reserve → apply → settle/release, recovery), boosters as engine actions carrying `(txn, app_seq)` with a live-application record restored by Undo, hint charging through the same lifecycle | **HIGH** (economy) | R1, R5-b | 04 §8 tests incl. every §6.4 failure case, the property test and the item 3a scenarios; no access to `entitlements.save`; release rejects `test_only`/`verified_purchase` provenance | QG-ECON, QG-SAVE | wallet files are new; removal leaves progress intact | M–L |
| R7 | Vertical slice | 14 levels in three slice chapters (05 §4) with combined mechanics; first-time cards; chapter map; end-to-end tests (M-09); **exploratory human playtest** | MEDIUM | R2, R3, R4, R5-b, R6 | QG-SLICE passed; colour switching represented only if M-01 passed, otherwise the substitution is reported | QG-SLICE, QG-PLAY (exploratory) | slice route stays dev-only | L |
| R8 | Solver profiling | profile `SolverV2` hot paths on desktop; set offline caps for solving and hint enumeration; propose targeted fixes; ARM measurement **only with explicit device authorization** | LOW (desktop) / needs authorization (device) | — (parallel) | report with states/ms per fixture before/after; no behaviour change (solver equivalence test) | QG-CI | revert optimization | S–M |
| R9-a | Similarity tooling | position-aware near-duplicate check enforced in CI for campaign folders | LOW | R7 | planted duplicate fails CI | QG-LEVEL | remove check | S |
| R9 | Content production | chapters 1–10 to ≥ 100 levels (10 × 10 baseline, OI-7), one chapter per PR, exploratory playtest per chapter | MEDIUM | QG-SLICE, R9-a | QG-LEVEL per level, QG-PLAY per chapter | QG-CHAPTER | chapter folder removable | L × 10 |
| R10 | Release readiness | validation playtest round (07 §3.2); device matrix (authorized devices only); on-device performance; store listing free of third-party game references (OI-8); privacy text; signing review | **HIGH** (signing) | R9 | QG-RELEASE | QG-RELEASE | previous release remains live | M |
| R11 | Monetization (not scheduled) | G2 escalation, real billing/ads/remote analytics. Cosmetic coin sinks (OI-6) do not need this and are planned after economy playtests | **HIGH** | owner decision | out of scope of this pack | — | — | — |

## 3. Parallelism

- R2 and R8 can run in parallel with R1.
- R4 and R5-a can run in parallel after R3 (R5-a also needs R8's caps).
- R6 waits for R1 (atomic pattern) and R5-b (hint charging).
- Content (R9) waits for the slice; no bulk generation at any stage.

## 4. Critical path

R0 → R1 → R3 → R5-a → R5-b → R6 → R7 → R9 → R10. R2 must finish before R7 because the slice uses locked, counter and hidden mechanics; colour switching in slice level 13 additionally needs M-01, otherwise the documented substitution applies (05 §4).

## 5. Standing constraints for every item

No merge without owner approval. No force-push. No change to release signing. No activation of v2 for Classic, of monetization, or of remote analytics. No access to the shared Galaxy M31 without explicit authorization. Classic levels and all existing progress preserved.
