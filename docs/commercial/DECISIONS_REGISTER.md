# Decisions register

Status: rev 2. Owner decisions D1–D10 recorded as given on 2026-12-12; owner decisions on OI-1 to OI-11 recorded from the PR #40 review. Nothing in this register authorizes a merge, a release, a signing change, monetization, or device access.

## 1. Approved decisions

| ID | Decision (owner, 2026-12-12) | Consequences in this pack |
|---|---|---|
| D1 | Use AADOS v1.4, AEGS v1.2, AATOS v1.1, Ali Mode v1.3 provisionally. Before adopting R2, prepare an exact change comparison and verify the approval claimed in R2 `RELEASE_NOTES.md`. Do not silently replace controlled standards. | `STANDARDS_R2_COMPARISON.md`: R2 only adds rules; its approval is self-asserted and cannot be verified from the package. v1.4 section numbers are cited throughout. |
| D2 | G1 Standard / P3. Economy, IAP, entitlement security and save migrations are HIGH. Escalate to G2 before real billing, ads or remote analytics. Create `PROJECT_MANIFEST.md` from the authoritative standard. | `PROJECT_MANIFEST.md` (AADOS v1.4 §3A fields); HIGH tags on 06 R1, R6, R10. |
| D3 | New campaign on PuzzleEngine v2 with its own player-facing route. Classic stays on legacy with all 100 levels and all progress. Classic-to-v2 migration is a separate future decision. | 02 §1; 06 R3; QG-CLASSIC. |
| D4 | Keep isolated per-campaign stores; a consistent progress interface; no forced consolidation. Document schema, atomic persistence, backup and future migration path. | 06 R1, R3; QG-SAVE; `DOC_RECONCILIATION.md` C-01; storage record in `PROJECT_MANIFEST.md`. |
| D5 | Shortest-solution par for stars. Optional move-budget and timer challenges. No universal hard failure. Fair booster-assisted scoring: a gameplay-altering booster never automatically awards perfect stars. All mandatory levels solvable without purchases. | 02 §4; 04 §4; 06 R4; QG-LEVEL item 7. |
| D6 | Precomputed, solver-verified solutions. On path: next move. Off path: reversible recovery or rewind. Never reset progress automatically. No unbounded live search on the device. | 02 §5 (rev 2: multiple paths, four state classes, optional rewind); 06 R5-a, R5-b; QG-HINT. |
| D7 | Coins as the single soft currency, earned through gameplay and optional rewards; not sold at launch. A dedicated, auditable wallet and ledger, separate from the IAP entitlement file, with provenance. Boosters with deterministic engine semantics. Real ads, purchases and remote analytics stay disabled. | 04 (rev 2: reserve/settle lifecycle, failure cases, invariants); 06 R6; QG-ECON. |
| D8 | The colour-switch rendering defect is a gameplay blocker. BoardSkin and BoardViewV2 show live gate state, effective colour, locked/open status and counters from `PuzzleState`, with colour-blind symbols and regression tests. No advanced-mechanic campaign levels using these features until rendering is validated. | 03 §3, §5; 06 R2; QG-MECH, QG-VIS, QG-A11Y. |
| D9 | Offline bounded solving and precomputed solutions first. Benchmark and profile before approving major optimization. Targeted improvements for harder chapters; physical ARM measurement only with explicit device authorization. | 05 §6; 06 R8. |
| D10 | PR #39 merged as 8b62f3f. Order: review and integrate #38; update #37 against the new `main`, keeping both CI test entries and all security changes; run the combined full CI and visual/functional tests; close #36 as superseded only after #37 is safely merged and no design content is missing. No merge or close without explicit owner approval. | 01 §6; 06 R0-a…R0-c. |

Additional owner requirements from the same message: reconcile documentation contradictions (`DOC_RECONCILIATION.md`); distinguish VERIFIED/INFERRED/UNVERIFIED (all documents); treat the absence of playtests as a commercial blocker (07 QG-PLAY, 08 RK-01); make no difficulty-curve claim from solver counts alone (05 header, C-14); launch target of at least 100 original levels in 10 chapters (05); vertical slice of about 12–15 levels before mass production (05 §4); no bulk level generation in this task (this PR adds no level files).

## 2. Owner decisions on the open items (PR #40 review)

The owner answered OI-1 to OI-11 in the PR #40 review. Each decision below is recorded as given; the right-hand column says what remains open.

| ID | Owner decision | Applied in | Still open |
|---|---|---|---|
| OI-1 | R2 adoption stayed pending on 2026-12-12 (continued provisionally on v1.4 set). **Updated 2026-12-14:** Owner directed adoption of Cylendra Engineering Standards R2 (`AADOS v1.5`, `AEGS v1.3`, `AATOS v1.2`, `Claude Code — Ali Mode v1.4`) while retaining `G1 Standard / P3 / T0`, `HIGH`-risk classifications, and `G2` escalation rules. Companion `CDES v1.0 r1` remains `REQUIRED REFERENCE / SOURCE PACKAGE PENDING`. | `STANDARDS_R2_COMPARISON.md` §6; `PROJECT_MANIFEST.md` | `CDES v1.0 r1` controlled package pending |
| OI-2 | Keep Classic-compatible Undo scoring (Undo does not refund a scoring move), explained clearly in the UI. | 02 §4.1; 06 R4; 07 QG-LEVEL | UI wording, checked in the slice playtest |
| OI-3 | A hint caps the attempt at 2 stars; 3 stars means an unassisted solve. | 02 §4.4; 04 §4; 06 R4 | none |
| OI-4 | The next chapter unlocks when all mandatory levels are completed; no stars required. | 02 §7; 06 R3 | none |
| OI-5 | Do not remove blocker `counter_remaining` immediately. Mark it deprecated / unsupported for new campaign content until compatibility and alternatives are assessed. | 03 M-06; 06 R2; 07 QG-LEVEL; 08 RK-20 | the compatibility assessment and its result |
| OI-6 | Plan optional, non-pay-to-win coin sinks (e.g. cosmetics). No arbitrary wallet caps. Defer until playtested. | 02 §9; 04 §7 | sink design after playtests |
| OI-7 | 10×10 is the baseline; the allocation may change if playtests support it; at least 100 levels. | 05 §1; 02 §7 | none (re-check after QG-SLICE) |
| OI-8 | Remove third-party commercial game references from public-facing project descriptions; keep properly labelled references in internal research documents. | `README.md` (this PR); `DOC_RECONCILIATION.md` C-17; 06 R10; 07 QG-RELEASE | store-listing text, checked at R10 |
| OI-9 | Thresholds are provisional hypotheses. Five players give exploratory usability feedback, not statistically reliable rates. Define a larger validation round before release. | 07 §3–4; 06 R7, R10; 08 RK-19 | the validation-round plan (size, recruitment, analysis) for owner approval |
| OI-10 | Earn and spend numbers are approved only as simulation parameters. | 04 §3–5 | final values after playtest data |
| OI-11 | A 14-level vertical slice is approved, subject to genuine representation of advanced mechanics, progression, hints, rewards, boosters and the chapter map. | 05 §4; 06 R7; 07 QG-SLICE | slice sign-off at QG-SLICE |

### 2.1 Booster refund policy (owner-confirmed, PR #40 final review)

| Item | Owner policy | Applied in |
|---|---|---|
| Board-changing boosters | Restart refunds the active reservation; leaving an unfinished attempt refunds it; Undo → Reapply reuses the same reservation without another debit; a win settles only when the booster's own application record is active; crash recovery is safe and idempotent | 02 §6; 04 §6.3–6.5, §8 item 3a; 07 QG-ECON; 08 §3 |
| Information items | Hint and Reveal Piece settle once the information is delivered; Undo, Restart and Leave do not refund delivered information | 02 §6; 04 §6.3–6.4 |
| Transaction integrity | SETTLED and RELEASED are mutually exclusive terminal outcomes; no double refunds, double charges or double effect applications; tests for repeated Restart, duplicate refund requests, crash recovery and Undo → Reapply → Restart | 04 §6.5, §8; 07 QG-ECON |

## 3. Decisions still needing owner confirmation

1. ~~R2 standards adoption (OI-1).~~ **Adopted 2026-12-14** (owner direction); `CDES v1.0 r1` controlled package remains pending.
2. The OI-5 compatibility assessment result before any change to the blocker schema.
3. The pre-release validation-round plan (OI-9).
4. Final earn and spend values (OI-10), after playtest data.
5. Sink design (OI-6), after playtests.
6. Hint budgets in 02 §5 (Tier A ≤ 20,000 reachable states; on-device search 5,000 states / 100 ms; hint data ≤ 8 MB) are **provisional until R8 profiling**. They are engineering proposals, not owner decisions; R8 confirms or revises them.
