# Commercial execution pack

Status: DRAFT rev 2 (owner review of PR #40) · Prepared 2026-12-12 · Code baseline `origin/main` 8b62f3f · Governance: G1 Standard / P3 under AADOS v1.4 (provisional, D1)

This pack turns the owner's decisions D1–D10 into an executable plan for the commercial release. It is documentation only: it changes no gameplay code, levels, saves, signing or settings.

## 1. Contents

| # | Document | Purpose |
|---|---|---|
| 01 | [Current-State Technical Audit](01_CURRENT_STATE_TECHNICAL_AUDIT.md) | what exists, what is reusable, what is missing |
| 02 | [Commercial Game Design Document](02_COMMERCIAL_GDD.md) | product, pillars, scoring, challenges, hints, boosters |
| 03 | [Advanced Mechanics Integration Matrix](03_ADVANCED_MECHANICS_INTEGRATION_MATRIX.md) | integration status and required work per mechanic |
| 04 | [Game Economy Specification](04_GAME_ECONOMY_SPEC.md) | coins, earn and spend rules, model results, wallet and ledger |
| 05 | [100-Level Chapter Blueprint](05_CHAPTER_BLUEPRINT_100_LEVELS.md) | 10 chapters, vertical slice, per-level acceptance |
| 06 | [Dependency-Aware Implementation Roadmap](06_IMPLEMENTATION_ROADMAP.md) | R0–R11, dependencies, risk, rollback |
| 07 | [QA and Acceptance Gates](07_QA_AND_ACCEPTANCE_GATES.md) | QG gates, evidence classes, playtest protocol |
| 08 | [Risk Register and Rollback Plan](08_RISK_REGISTER_AND_ROLLBACK.md) | risks, rollback per change class, failure scenarios |
| — | [Decisions Register](DECISIONS_REGISTER.md) | D1–D10 and OI-1…OI-11 as decided by the owner; items still open |
| — | [Traceability Matrix](TRACEABILITY_MATRIX.md) | requirement → spec → roadmap → gate → status |
| — | [Documentation Reconciliation](DOC_RECONCILIATION.md) | 17 contradictions and their resolution; document status |
| — | [Standards R2 Comparison](STANDARDS_R2_COMPARISON.md) | D1: v1.4 set vs R2, approval check |
| — | [`PROJECT_MANIFEST.md`](../../PROJECT_MANIFEST.md) | AADOS v1.4 §3A manifest at the repo root |

Reading order for a decision: README → DECISIONS_REGISTER → 06 → 07.

## 2. Evidence labels

| Label | Meaning |
|---|---|
| **VERIFIED** | seen in code at a cited path and line, or in a test run whose command and exit code were recorded |
| **INFERRED** | reasoned from code without a run |
| **UNVERIFIED** | stated only by a document, or an assumption (including every design target and model parameter) |

Solver results (par, state counts) verify solvability and shortest length. They do **not** verify difficulty or fun; only human playtests do (07 QG-PLAY).

## 3. Headline conclusions

1. The engine is ready; the product is not. The gap is the campaign, economy, hints, rendering of mechanic state, and content.
2. Two blockers stand before any advanced-mechanic content: state-true rendering (D8, R2) and human playtests (QG-PLAY).
3. Save safety (R1) comes first among implementation items, because the wallet and the campaign depend on it.
4. In the model (simulation parameters only, OI-10), an earn-only economy keeps hints affordable for struggling players in the baseline, but late hint demand, lower completion and frequent boosters raise the number of hints or boosters a player cannot afford; skilled players accumulate coins (04 §5).
5. Build a 14-level vertical slice and pass QG-SLICE before producing chapters.

## 4. Scope limits of this pack

No gameplay changes, no level files, no merges of PRs #36/#37/#38, no monetization, no signing change, no device access. Status banners were added to stale documents (`DOC_RECONCILIATION.md` §2); `CLAUDE.md` and `AGENTS.md` were left for owner review. Rev 2 removes the third-party title from `README.md:3` (OI-8) and changes nothing else in that file.
