# PROJECT_MANIFEST — Block Puzzle Game

Required by AADOS v1.4 §3A ("At bootstrap, record profile, stage, risk, rationale, protected assets and approval authority in PROJECT_MANIFEST.md. Reassess at every phase or scope change.") and listed in the §5 project-root bootstrap set. Standards applied provisionally: AADOS v1.4, AEGS v1.2, AATOS v1.1, Claude Code Ali Mode v1.3 (owner decision D1, 2026-12-12). The R2 package (AADOS 1.5 etc.) is **not adopted**; see `docs/commercial/STANDARDS_R2_COMPARISON.md`.

Last reassessed: 2026-12-12 (commercial execution pack, `docs/commercial/`).

## Profile, stage, risk

| Field | Value | Source |
|---|---|---|
| Governance profile | **G1 Standard** | owner decision D2; AADOS v1.4 §3A: "ordinary application … persistent non-sensitive data or routine integrations" |
| Stage | **P3 Pre-launch / New Product** | owner decision D2; AATOS v1.1 §3.1: "No real user data or production dependency; architecture still evolving" |
| Default task risk | LOW / MEDIUM for docs, content, UI | AADOS v1.4 §17C |
| HIGH-risk task classes | economy and wallet, IAP and entitlement security, save migrations and save-format changes, release signing | owner decision D2; §17C ("payments, … migrations, shared contracts, production data, or irreversible operations") |
| Mandatory escalation | **G2 before** any real billing, real ads or remote analytics | owner decision D2 |
| Team mode | T0 single executor; T1 read-only parallel audit allowed; exclusive write ownership per change | AATOS v1.1 |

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

## Storage decision record (AADOS v1.4 §13A)

- Asset classes: level JSON (bundled, read-only), local saves (JSON under `user://`), audio (bundled WAV).
- Storage/egress/request costs: none; no remote storage.
- Security and residency: on-device only; no personal data collected.
- Retention, backup, recovery: atomic write with `.bak` for progress (`ProgressStore`); same pattern required for wallet, settings and entitlements (roadmap R1).
- Expected scale: one player per install; files under 1 MB.
- Provider exit path: not applicable (no provider).

## Current phase

Commercial documentation and planning (`docs/commercial/`). Next implementation phase per `docs/commercial/06_IMPLEMENTATION_ROADMAP.md`, starting with R0/R1.
