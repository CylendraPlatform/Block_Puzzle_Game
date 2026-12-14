# Standards comparison: controlled v1.4 set vs R2 package (decision D1)

Status: **Adopted (2026-12-14, owner direction).** Historical comparison prepared on 2026-12-12 when the project operated provisionally on AADOS v1.4, AEGS v1.2, AATOS v1.1 and Claude Code Ali Mode v1.3 (D1). That historical record is preserved below.

Method: the R2 zip was extracted into an isolated scratch folder (nothing executed). DOCX text was extracted for both sets and diffed with the same extractor. The controlled `.md` files match their DOCX twins textually (match ratio 0.997–1.000; differences are list numbering only), so the diffs below are the real md → R2 changes. Labels: VERIFIED = seen in the file; INFERRED = interpretation.

## 1. Identity (VERIFIED)

| Item | SHA-256 |
|---|---|
| `Cylendra_Engineering_Standards_2026-12-11_R2.zip` (142,567 bytes) | `914f9e0dac9f4c4efd77f827f3509fcda78c13a23d93525817ed1ce3efbef7ab` |
| AADOS_v1.4.md (controlled) | `2f375df20d75ea5b34962add6b9234339f9ddb93e9ea30d9d349a341d48f6e86` |
| AEGS_v1.2.md (controlled) | `ce4f8404bc65ae92a30d851e6290604409d7e6a9fcbde0ccbc178eaa8670c01b` |
| AATOS_v1.1.md (controlled) | `55ad43112f3b335dafec870d37e509a5a3f46d2412f3388b853d6756d4283307` |
| Claude_Code_Ali_Mode_v1.3.md (controlled) | `59fb551a441550160ebce46d70fe7b43e1c0ad501703fe7796c7c6aa45f5db6e` |

The zip holds five files: AADOS_v1.5.docx, AATOS_v1.2.docx, AEGS_v1.3.docx, Claude_Code_Ali_Mode_v1.4.docx and RELEASE_NOTES.md, all stamped 2026-12-11 19:53. It contains no markdown copies of the standards.

## 2. Summary (VERIFIED)

- R2 **only adds** rules. Apart from title, status, version and template lines, nothing is deleted or weakened. The change list in `RELEASE_NOTES.md` matches the actual changes.
- **Unchanged:** G0–G3 definitions; P1–P4 stages (AATOS §3.1); LOW/MEDIUM/HIGH/CRITICAL (AADOS §17C, AEGS §6); teams T0–T5; every `PROJECT_MANIFEST.md` reference (AADOS §3A, §5, §6, §13A, §15); AEGS §8 evidence report format; storage and migration rules (§13A, §16A).
- No text about ads, code signing or devices is added.
- Minor formatting regression: the AATOS v1.2 footer lost its PAGE field (INFERRED: page numbers disappear).

## 3. Changes per standard (VERIFIED)

**AADOS 1.4 → 1.5**
- §3A new subsection "Proportionality is an architectural requirement": architecture and failure expectations per G level; "Risk overrides convenience". New G1 line: record the architecture decision and basic failure cases in the phase contract; prefer a modular monolith.
- New §13B (CYL-ARCH-002, events and async work): standards registry; brokers optional; "an accepted request is not a confirmed booking, paid order or completed settlement"; transactional outbox for critical events; at-least-once delivery, no exactly-once financial claims; isolate nonessential side effects such as analytics; financial records not in caches or queues.
- New §13C (CYL-ARCH-003, failure-first design): Failure Scenario Matrix (G0 checklist, G1 relevant scenarios, G2/G3 deeper evidence); RPO/RTO for critical data; fail closed for security and money; controlled releases with rollback; no fault testing on production, customers or funds without authority.
- New Principle 14 and one added sentence in the final permanent rule.

**AEGS 1.2 → 1.3**
- New §1.2: proportionate failure and event evidence per G level; "Task risk escalates controls independently of G level."
- New §16B: event and async controls — truthful pending/confirmed UI states; no double effect under retries; no new paid dependency or production deploy without approval; HIGH/CRITICAL release gate.
- New §16C: reusable 10-column Failure Scenario Matrix; no production release with an unresolved integrity or recovery gate.
- §18: two new rules (consistency for critical events; no false success). §8 unchanged.

**AATOS 1.1 → 1.2**
- New §9.3: exclusive owners for event schemas, outbox and migrations; no dedicated event agent "solely because the standard exists".
- New §9.4: "G0 normally stays T0"; live replay, production restore or destructive tests need explicit human authority.
- New §15.4: event and resilience integration gate. New §23.2: conditional records (event-contracts.md, failure-scenario-matrix.md); G0/G1 may consolidate them.

**Claude Code Ali Mode 1.3 → 1.4**
- Rule of least complexity that achieves the outcome; sections on CYL-ARCH-002/003 (no Redis or Kafka just because a project is new; RECEIVED/PENDING/CONFIRMED/FAILED states; isolate analytics).
- Four new project-template fields: event/async scope; failure scenarios and invariants; recovery owner / RTO / RPO; failure-test evidence required. New "Failure & Recovery Plan" output block.

## 4. Approval claim: SELF-ASSERTED, NOT VERIFIED

Evidence present (VERIFIED):
- `RELEASE_NOTES.md`: "Approved by Ali…", with no signature, timestamp, approver identity, hash list or approval-record reference.
- DOCX body text "Approved by Ali"; `docProps/core.xml` description "Controlled revision approved by Ali on 11 December 2026"; creator "Cylendra | Engineering Standards"; no `lastModifiedBy`; created/modified dates not updated (identical to the v1.4 files).

Evidence absent (VERIFIED): no XML signature parts, no document protection, no comments, no zip comment, no signed hashes, no approval record.

All entries share one timestamp and boilerplate Word statistics, which suggests script generation rather than an approver saving in Word (INFERRED).

**Also relevant:** the controlled v1.4 set is itself marked "Proposed for Ali's adoption" / "adoption pending Ali's approval" in its own text (VERIFIED, AADOS_v1.4.md). Neither set carries verifiable approval.

**To verify R2:** Ali confirms directly, ideally against zip SHA-256 `914f9e0d…ef7ab`, through a channel independent of the package.

## 5. Impact if R2 is adopted later (INFERRED)

For this project (G1, offline game, no server, no payments at launch):
- Event/async scope: **N/A** — record it in `PROJECT_MANIFEST.md`.
- Failure Scenario Matrix: a short G1 list is already covered by `08_RISK_REGISTER_AND_ROLLBACK.md` §3; the fields would be renamed to the R2 template.
- Recovery targets: wallet and progress stores already have atomic-write and backup rules (04 §6); RPO/RTO would be stated as "last committed write / next launch".
- No new infrastructure required. Adoption cost: documentation only.

## 6. Decision outcome (updated 2026-12-14)

- **2026-12-12 (historical):** Adoption deferred pending owner confirmation.
- **2026-12-14 (owner direction):** Cylendra Engineering Standards R2 (`AADOS v1.5`, `AEGS v1.3`, `AATOS v1.2`, `Claude Code — Ali Mode v1.4`) adopted as the project engineering baseline, retaining `G1 Standard / P3 / T0`, `HIGH`-risk classifications, and `G2` escalation rules. `CDES v1.0 r1` remains `REQUIRED REFERENCE / SOURCE PACKAGE PENDING`.
