# Traceability matrix

Each owner requirement maps to where it is specified, the roadmap item that implements it, the QA gate that proves it, and its evidence status today. "Status today" describes the code on `origin/main` 8b62f3f, not the plan.

## 1. Owner decisions

| Req | Requirement (short) | Specified in | Roadmap | Gate | Status today |
|---|---|---|---|---|---|
| D1 | v1.4 standards provisionally; compare R2; verify its approval | `STANDARDS_R2_COMPARISON.md`, `PROJECT_MANIFEST.md` | — | — | comparison done; approval UNVERIFIED (self-asserted) |
| D2 | G1/P3; HIGH tasks; G2 before billing/ads/analytics; manifest | `PROJECT_MANIFEST.md`, 06 §2 risk column | all | owner sign-off in QG-SAVE, QG-ECON, QG-RELEASE | manifest added in this PR |
| D3 | campaign on v2 with its own route; Classic on legacy and intact | 02 §1 | R3 | QG-CLASSIC, QG-CI | Classic intact (VERIFIED); campaign route not built |
| D4 | isolated stores; progress interface; atomic writes; backup; migration path | 06 R1, `PROJECT_MANIFEST.md` storage record | R1, R3 | QG-SAVE | only `ProgressStore` is atomic (VERIFIED) |
| D5 | par stars; optional move budget and timer; no universal fail; fair assisted scoring; solvable without purchases | 02 §4, 04 §4 | R4 | QG-LEVEL item 7, QG-ECON | par stars exist (VERIFIED); challenges not built |
| D6 | precomputed hints; multiple valid paths; four state classes (ON_OPTIMAL, SOLVABLE_OFF_PATH, DEAD_END, UNKNOWN); optional reversible rewind; no progress reset; no unbounded live search | 02 §5, 03 §4 | R5-a, R5-b | QG-HINT | not built |
| D7 | coins only; earned; not sold; wallet and ledger separate from entitlements; reserve/settle lifecycle with no double apply and no unjustified loss; boosters as engine actions; monetization off | 04 §6 | R6 | QG-ECON | not built; monetization off (VERIFIED, SEC-IAP-001) |
| D8 | state-true rendering; colour-blind symbols; regression tests; end-to-end tests per mechanic; advanced content blocked until validated | 03 §3, §5 | R2 | QG-MECH, QG-VIS, QG-A11Y | defect VERIFIED at `board_skin.gd:208` |
| D9 | offline bounded solving; profile before optimizing; ARM only with authorization | 05 §6 | R8 | QG-CI | desktop throughput VERIFIED; ARM UNVERIFIED |
| D10 | #38 → #37 (both CI entries, security kept) → combined CI → close #36 | 01 §6 | R0-a, R0-b, R0-c | QG-CI, QG-VIS | open drafts |

## 2. Additional requirements

| Req | Requirement | Specified in | Roadmap | Gate | Status today |
|---|---|---|---|---|---|
| A1 | reconcile documentation contradictions | `DOC_RECONCILIATION.md` (17 items); banners on stale docs | R0-d (remaining code comment and CLAUDE.md items) | — | done in this PR, except items left for owner review |
| A2 | VERIFIED / INFERRED / UNVERIFIED labels | README §2; every document | — | — | applied |
| A3 | missing playtests are a commercial blocker | 07 §3, 08 RK-01 | R7, R9 | QG-PLAY, QG-SLICE, QG-CHAPTER | no playtest recorded (VERIFIED) |
| A4 | no difficulty-curve claim from solver counts alone | 05 header, `DOC_RECONCILIATION.md` C-14 | R9 | QG-PLAY | old claim downgraded |
| A5 | at least 100 original levels in 10 chapters | 05 §1–2 | R9 | QG-CHAPTER, QG-RELEASE | 5 campaign levels exist (PR #37) |
| A6 | vertical slice of 12–15 levels first (14 approved, OI-11) | 05 §4 | R7 | QG-SLICE | not built |
| A7 | no bulk level generation now | 05 §5 | — | — | no level files in this PR |

## 3. Owner decisions on open items (PR #40 review)

| Req | Decision (short) | Specified in | Roadmap | Gate | Status today |
|---|---|---|---|---|---|
| OI-1 | R2 pending owner confirmation; stay on v1.4 set | `STANDARDS_R2_COMPARISON.md` §6 | — | — | pending owner confirmation |
| OI-2 | Classic-compatible Undo scoring, explained in UI | 02 §4.1 | R4 | QG-LEVEL, QG-SLICE | not built |
| OI-3 | hint caps attempt at 2 stars | 02 §4.4, 04 §4 | R4 | QG-ECON | not built |
| OI-4 | chapter unlock on all mandatory levels; no stars needed | 02 §7 | R3 | QG-CHAPTER | not built |
| OI-5 | blocker `counter_remaining` deprecated for new campaign content; assess before removal | 03 M-06 | R2 | QG-LEVEL | assessment not started |
| OI-6 | optional non-pay-to-win sinks; no wallet caps; deferred | 02 §9, 04 §7 | after R9 | QG-ECON | deferred |
| OI-7 | 10×10 baseline; ≥ 100 levels; allocation may change | 05 §1 | R9 | QG-CHAPTER, QG-RELEASE | planning baseline |
| OI-8 | no third-party titles in public-facing descriptions | `DOC_RECONCILIATION.md` C-17 | R0-d, R10 | QG-RELEASE | `README.md` fixed in this PR |
| OI-9 | thresholds provisional; 5-player rounds exploratory; validation round before release | 07 §3–4 | R7, R10 | QG-PLAY, QG-RELEASE | validation-round plan pending owner approval |
| OI-10 | earn/spend numbers are simulation parameters only | 04 §3–5 | R6, R9 | QG-ECON | sensitivity analysis done (04 §5) |
| OI-11 | 14-level slice with genuine mechanics, progression, hints, rewards, boosters, chapter map | 05 §4 | R7 | QG-SLICE | 5 of 14 levels exist (PR #37) |

## 4. Standing constraints

| Constraint | Where enforced |
|---|---|
| No merge or close of PRs without explicit approval | `PROJECT_MANIFEST.md` approval authority; 06 §5 |
| No real billing, ads or remote analytics | 04 §1; `PROJECT_MANIFEST.md`; QG-RELEASE |
| No release-signing change | `PROJECT_MANIFEST.md`; 06 §5 |
| No shared-device access without authorization | `PROJECT_MANIFEST.md`; 07 E5; 08 RK-14 |
| Classic levels and all progress preserved | QG-CLASSIC, QG-SAVE |
| Game completable without purchases | 02 §2; QG-LEVEL item 7 |
| No user-controlled flag grants real entitlements | 04 §6; SEC-IAP-001 tests |

## 5. Gate coverage

| Gate | Used by |
|---|---|
| QG-CI | every R item |
| QG-CLASSIC | R1, R3, R7 |
| QG-SAVE | R1, R3, R6 |
| QG-LEVEL | R2, R4, R7, R9 |
| QG-MECH, QG-VIS, QG-A11Y | R0-a, R2, R7 |
| QG-HINT | R5-a, R5-b, R7 |
| QG-ECON | R6, R7 |
| QG-PLAY, QG-SLICE | R7 |
| QG-CHAPTER | R9 |
| QG-RELEASE | R10 |
