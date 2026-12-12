# Decisions register

Status: owner decisions D1–D10 recorded as given on 2026-12-12. Open items (OI) are proposals in this pack that still need an owner answer. Nothing in this register authorizes a merge, a release, a signing change, monetization, or device access.

## 1. Approved decisions

| ID | Decision (owner, 2026-12-12) | Consequences in this pack |
|---|---|---|
| D1 | Use AADOS v1.4, AEGS v1.2, AATOS v1.1, Ali Mode v1.3 provisionally. Before adopting R2, prepare an exact change comparison and verify the approval claimed in R2 `RELEASE_NOTES.md`. Do not silently replace controlled standards. | `STANDARDS_R2_COMPARISON.md`: R2 only adds rules; its approval is self-asserted and cannot be verified from the package. v1.4 section numbers are cited throughout. |
| D2 | G1 Standard / P3. Economy, IAP, entitlement security and save migrations are HIGH. Escalate to G2 before real billing, ads or remote analytics. Create `PROJECT_MANIFEST.md` from the authoritative standard. | `PROJECT_MANIFEST.md` (AADOS v1.4 §3A fields); HIGH tags on 06 R1, R6, R10. |
| D3 | New campaign on PuzzleEngine v2 with its own player-facing route. Classic stays on legacy with all 100 levels and all progress. Classic-to-v2 migration is a separate future decision. | 02 §1; 06 R3; QG-CLASSIC. |
| D4 | Keep isolated per-campaign stores; a consistent progress interface; no forced consolidation. Document schema, atomic persistence, backup and future migration path. | 06 R1, R3; QG-SAVE; `DOC_RECONCILIATION.md` C-01; storage record in `PROJECT_MANIFEST.md`. |
| D5 | Shortest-solution par for stars. Optional move-budget and timer challenges. No universal hard failure. Fair booster-assisted scoring: a gameplay-altering booster never automatically awards perfect stars. All mandatory levels solvable without purchases. | 02 §4; 04 §4; 06 R4; QG-LEVEL item 7. |
| D6 | Precomputed, solver-verified solutions. On path: next move. Off path: reversible recovery or rewind. Never reset progress automatically. No unbounded live search on the device. | 02 §5; 06 R5; QG-HINT. |
| D7 | Coins as the single soft currency, earned through gameplay and optional rewards; not sold at launch. A dedicated, auditable wallet and ledger, separate from the IAP entitlement file, with provenance. Boosters with deterministic engine semantics. Real ads, purchases and remote analytics stay disabled. | 04; 06 R6; QG-ECON. |
| D8 | The colour-switch rendering defect is a gameplay blocker. BoardSkin and BoardViewV2 show live gate state, effective colour, locked/open status and counters from `PuzzleState`, with colour-blind symbols and regression tests. No advanced-mechanic campaign levels using these features until rendering is validated. | 03 §3, §5; 06 R2; QG-MECH, QG-VIS, QG-A11Y. |
| D9 | Offline bounded solving and precomputed solutions first. Benchmark and profile before approving major optimization. Targeted improvements for harder chapters; physical ARM measurement only with explicit device authorization. | 05 §6; 06 R8. |
| D10 | PR #39 merged as 8b62f3f. Order: review and integrate #38; update #37 against the new `main`, keeping both CI test entries and all security changes; run the combined full CI and visual/functional tests; close #36 as superseded only after #37 is safely merged and no design content is missing. No merge or close without explicit owner approval. | 01 §6; 06 R0-a…R0-c. |

Additional owner requirements from the same message: reconcile documentation contradictions (`DOC_RECONCILIATION.md`); distinguish VERIFIED/INFERRED/UNVERIFIED (all documents); treat the absence of playtests as a commercial blocker (07 QG-PLAY, 08 RK-01); make no difficulty-curve claim from solver counts alone (05 header, C-14); launch target of at least 100 original levels in 10 chapters (05); vertical slice of about 12–15 levels before mass production (05 §4); no bulk level generation in this task (this PR adds no level files).

## 2. Open items for the owner

| ID | Question | Proposal in this pack | Where |
|---|---|---|---|
| OI-1 | Adopt the R2 standards set? | Only after Ali confirms the approval independently of the package (against zip SHA-256 `914f9e0d…ef7ab`) | `STANDARDS_R2_COMPARISON.md` §6 |
| OI-2 | Campaign Undo refunds no scoring move (as in Classic)? | Yes, with a visible explanation in the UI | 02 §4.1 |
| OI-3 | Does a hint cap the attempt at 2 stars, like a booster? | Yes, so 3 stars always mean an unassisted solve | 02 §4.4 |
| OI-4 | Chapter unlock rule | Next chapter unlocks when all mandatory levels are won; stars not required | 02 §7 |
| OI-5 | Blocker `counter_remaining`: implement or drop? | Drop from the accepted schema (no content uses it) | 03 M-06 |
| OI-6 | A coin sink beyond hints and boosters (accumulation finding E-F2) | Defer; consider cosmetic themes after launch | 04 §5 |
| OI-7 | Exactly 10 levels per chapter? | Yes for planning; uneven chapters allowed if playtests suggest it | 05 §1 |
| OI-8 | `README.md:3` names a third-party title | Remove before any public listing | `DOC_RECONCILIATION.md` C-17 |
| OI-9 | Playtest thresholds | Values in 07 §4 | 07 §4 |
| OI-10 | Earn and spend amounts | Values in 04 §3–4, re-checked with playtest data | 04 |
| OI-11 | Vertical slice composition (14 levels) | 05 §4 | 05 §4 |
