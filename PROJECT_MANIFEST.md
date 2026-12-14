# PROJECT_MANIFEST — Block Puzzle Game

Required by AADOS v1.5 §3A ("At bootstrap, record profile, stage, risk, rationale, protected assets and approval authority in PROJECT_MANIFEST.md. Reassess at every phase or scope change.") and listed in the §5 project-root bootstrap set. Standards adopted: **Cylendra Engineering Standards R2** — AADOS v1.5, AEGS v1.3, AATOS v1.2, Claude Code — Ali Mode v1.4 (owner direction, 2026-12-14; previously provisional v1.4/v1.2/v1.1/v1.3 per D1, 2026-12-12). Companion design standard: **CDES v1.0 r1** (`REQUIRED REFERENCE / SOURCE PACKAGE PENDING` — controlled package unavailable; final design compliance deferred until supplied).

Last reassessed: 2026-12-14 (R0-d engineering housekeeping & R2 governance alignment).

## Profile, stage, risk

| Field | Value | Source |
|---|---|---|
| Governance profile | **G1 Standard** | owner decision D2 (retained 2026-12-14); AADOS v1.5 §3A: "ordinary application … persistent non-sensitive data or routine integrations" |
| Stage | **P3 Pre-launch / New Product** | owner decision D2; AATOS v1.2 §3.1: "No real user data or production dependency; architecture still evolving" |
| Default task risk | LOW / MEDIUM for docs, content, UI | AADOS v1.5 §17C |
| HIGH-risk task classes | economy and wallet, IAP and entitlement security, save migrations and save-format changes, release signing | owner decision D2; AADOS v1.5 §17C ("payments, … migrations, shared contracts, production data, or irreversible operations") |
| Mandatory escalation | **G2 before** any real billing, real ads or remote analytics | owner decision D2 |
| Team mode | T0 single executor; T1 read-only parallel audit allowed; exclusive write ownership per change | AATOS v1.2 |

Rationale: offline single-player Android game; all data local under `user://`; no accounts, no server, no payments or ads active; release builds fail closed for simulated purchases (SEC-IAP-001, merged in 8b62f3f).

## Protected assets

| Asset | Location | Protection rule |
|---|---|---|
| Classic levels (100) | `levels/` | unchanged content and order; `validate_all` must report 0 failures |
| Player progress | `user://progress_v2.save`, `user://progress.save`, legacy Catalog save, `user://chapter1/` and future per-campaign stores | never erased or reset by code changes; migrations are HIGH risk with rollback |
| Entitlements | `user://entitlements.save` (format 2, provenance) | only verified purchases unlock in release; no user-controlled flag grants entitlements |
| Wallet and ledger (planned) | `user://wallet/` | append-only, provenance-tagged, separate from entitlements (D7) |
| Release signing | export presets, keystores (outside repo) | no change without explicit owner authorization |
| Engine setting | `project.godot` `gameplay/engine="legacy"` | Classic stays legacy until a separately approved activation plan |
| Shared physical device (Galaxy M31) | owner's device | no install, data reset or access without explicit authorization |

## Approval authority

| Action | Authority |
|---|---|
| Merge or close any PR | project owner, explicitly, per PR |
| HIGH-risk tasks (economy, IAP, migrations, signing) | project owner, before implementation and before merge |
| Escalation to G2, enabling billing/ads/remote analytics | project owner |
| Production release, signing changes, feature activation (v2 for Classic, monetization) | project owner |
| Physical-device testing | project owner, per session |

## Storage, events, and resilience record (AADOS v1.5 §§13A–13C)

- **CYL-ARCH-001 (Storage & Media):**
  - Asset classes: level JSON (bundled, read-only), local saves (JSON under `user://`), audio (bundled WAV).
  - Storage/egress/request costs: none; no remote storage.
  - Security and residency: on-device only; no personal data collected.
  - Retention, backup, recovery: atomic write with `.bak` for progress (`ProgressStore`), Catalog, Settings, and IAP entitlements (`AtomicFile`, merged in R1 `a3490fe`); same pattern required for future wallet/ledger (R6).
  - Expected scale: one player per install; files under 1 MB.
  - Provider exit path: not applicable (no provider).
- **CYL-ARCH-002 (Event-Driven & Async, G1 proportionality):** Offline single-player application with no remote event broker, queue, or outbox required (`N/A` for remote infra). Local puzzle transitions use deterministic `PuzzleEngine` state and presentation queues; non-essential analytics stay local-only/off.
- **CYL-ARCH-003 (Failure-First Resilience, G1 proportionality):** Atomic writes and deterministic state do not by themselves establish full `CYL-ARCH-002`/`003` compliance; `HIGH`-risk tasks (R1, R6, R10) require explicit failure-scenario and recovery evidence per AEGS v1.3 §16C.

## Current phase

R0-d housekeeping & R2 governance alignment (following merged R0, R1 `a3490fe`, and R2 `2ab25ab`). Next development milestone: **R3** (Commercial Campaign Route + Chapter Map) per `docs/commercial/06_IMPLEMENTATION_ROADMAP.md`.
