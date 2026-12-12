# 06 — Dependency-Aware Implementation Roadmap

Status: DRAFT · Supersedes the ordering in `docs/roadmap/COMMERCIAL_GAME_ROADMAP.md` (REA-02), whose P2 lives/fail-on-timeout plan conflicts with D5. Milestone IDs here use the prefix **R** to avoid the existing M1.x numbering collision (see `DOC_RECONCILIATION.md`).

Every item is a separate PR, a draft until the owner approves it. Risk levels follow AADOS v1.4 §17C. Sizes are rough (S ≤ 2 days, M ≤ 1 week, L ≤ 3 weeks of one executor) and UNVERIFIED.

## 1. Dependency graph

```
R0 PR integration ──┐
                    ├─> R1 Save foundation ──> R6 Wallet & ledger ──┐
                    │                                              │
                    ├─> R2 State-true rendering (D8) ──────────────┤
                    │                                              │
                    ├─> R3 Campaign route (D3, D4) ──> R4 Challenges (D5)
                    │            │                                 │
                    │            └──> R5 Hints (D6) ───────────────┤
                    │                                              v
R8 Solver profiling (D9, parallel) ───────────────────> R7 Vertical slice (12–15 levels)
                                                                   │  QG-SLICE + playtests
                                                                   v
                                                   R9 Content production (chapters, per-chapter gates)
                                                                   │
                                                                   v
                                                   R10 Release readiness (device matrix, store)
                                                                   │
                                         (separate owner decision) v
                                                   R11 G2 escalation: billing/ads/analytics (not scheduled)
```

## 2. Items

| ID | Name | Scope | Risk | Depends on | Acceptance (summary) | Gate | Rollback | Size |
|---|---|---|---|---|---|---|---|---|
| R0-a | Integrate PR #38 | ARM frame geometry fix | MEDIUM | owner approval | CI green on new head after rebase/merge of `main`; `test_frame_geometry` in CI | QG-CI | revert merge commit | S |
| R0-b | Update PR #37 | merge new `main` (incl. #39, #38); keep **both** CI test entries and all SEC-IAP-001 changes | MEDIUM | R0-a | combined full CI green; `test_ch1_route`, `test_iap_security`, `test_frame_geometry` all in CI; visual check of Ch1 01–05 | QG-CI, QG-VIS | revert merge commit | S |
| R0-c | Close PR #36 | only after #37 is merged; confirm `CHAPTER1_DESIGN.md` content on `main` equals #36's | LOW | R0-b | diff of design files #36 vs main is empty | — | reopen PR | S |
| R0-d | Housekeeping | commit 17 untracked `.uid` files; stop Godot importing `docs/v2/td36_metrics.csv` as translations (local only, gitignored) with a `docs/.gdignore` **after** checking that `test_td36_benchmarks` (reads `res://docs/v2/td36_level_cards.json`) and `test/audit_levels.gd` (writes under `res://docs/`) still work; refresh CLAUDE.md/AGENTS.md layout | LOW | — | CI green incl. `test_td36_benchmarks` | QG-CI | revert | S |
| R1 | Save foundation | atomic writes (tmp, flush, verify, rename, `.bak`) for Catalog, settings, entitlements; a `ProgressInterface` over isolated per-campaign stores (D4); schema doc | **HIGH** (migration) | R0 | fault-injection tests per file; existing saves load unchanged; no Classic progress change (byte-level fixtures) | QG-SAVE | each store keeps reading its old format; revert restores old writer | M |
| R2 | State-true rendering | M-01…M-06, M-08 from 03: skin reads live state for colour-switch, locked, counter, `unlock_when` cue; colour-blind symbols; validator rules for unrevealable hidden pieces and blocker counter field | MEDIUM | R0-a | render-vs-state regression tests for every phase/state; screenshots at 3 sizes | QG-MECH, QG-VIS, QG-A11Y | revert; levels using these mechanics stay unreleased | M |
| R3 | Campaign route | new campaign id and catalog, chapter map, player-facing route to `GameScreen` (v2) **without** changing `gameplay/engine` for Classic; isolated store `user://campaign/` via R1 interface | MEDIUM | R1 | Classic route untouched (`test_classic_equivalence`, `classic-compat` CI); campaign progress isolated | QG-CI, QG-SAVE | route hidden behind a build flag that defaults off until slice approval | M |
| R4 | Challenge model | par stars (exists); optional `challenge.move_budget` schema + validator + solver check; timer as session policy; assisted-attempt star cap | MEDIUM | R3 | challenge never blocks progress; star cap tests; schema validator tests | QG-LEVEL | schema field optional; remove field support | M |
| R5 | Hints | offline solution-path export per level; on-path detection by state hash; rewind offer; no live unbounded search | MEDIUM | R3 | hint equals a stored optimal next move on path; rewind reversible; no progress reset; hash covers all mechanic state | QG-HINT | feature flag off | M |
| R6 | Wallet and ledger | 04 §6–7: wallet files, ledger, earn rules, hint/booster spend, boosters as engine actions | **HIGH** (economy) | R1, R5 | 04 §8 tests; no access to `entitlements.save`; release rejects test_only/verified_purchase provenance | QG-ECON, QG-SAVE | wallet files are new; removal leaves progress intact | M–L |
| R7 | Vertical slice | 14 levels (05 §4), tutorials, cards, slice UI polish, **human playtests** | MEDIUM | R2, R3, R4, R5, R6 | QG-SLICE passed, including playtest bar | QG-SLICE, QG-PLAY | slice route stays dev-only | L |
| R8 | Solver profiling | profile `SolverV2` hot paths on desktop; propose targeted fixes; ARM measurement **only with explicit device authorization** | LOW (desktop) / needs authorization (device) | — (parallel) | report with states/ms per fixture before/after; no behaviour change (solver equivalence test) | QG-CI | revert optimization | S–M |
| R9-a | Similarity tooling | position-aware near-duplicate check enforced in CI for campaign folders | LOW | R7 | planted duplicate fails CI | QG-LEVEL | remove check | S |
| R9 | Content production | chapters 1–10 to ≥100 levels, one chapter per PR, per-chapter playtest | MEDIUM | QG-SLICE, R9-a | QG-LEVEL per level, QG-PLAY per chapter | QG-CHAPTER | chapter folder removable | L × 10 |
| R10 | Release readiness | device matrix (authorized devices only), performance on device, store listing, privacy text, signing review | **HIGH** (signing) | R9 | QG-RELEASE | QG-RELEASE | previous release remains live | M |
| R11 | Monetization (not scheduled) | G2 escalation, real billing/ads/remote analytics | **HIGH** | owner decision | out of scope of this pack | — | — | — |

## 3. Parallelism

- R2 and R8 can run in parallel with R1.
- R4 and R5 can run in parallel after R3.
- R6 waits for R1 (atomic pattern) and R5 (the main sink).
- Content (R9) waits for the slice; no bulk generation at any stage.

## 4. Critical path

R0 → R1 → R3 → R5 → R6 → R7 → R9 → R10. R2 must finish before R7 if the slice includes a colour-switch level; otherwise slot 13 is swapped (05 §4).

## 5. Standing constraints for every item

No merge without owner approval. No force-push. No change to release signing. No activation of v2 for Classic, of monetization, or of remote analytics. No access to the shared Galaxy M31 without explicit authorization. Classic levels and all existing progress preserved.
