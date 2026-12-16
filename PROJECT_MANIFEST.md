# PROJECT_MANIFEST — Block Puzzle Game

**Primary Engineering Constitution:** **Cylendra Game Engineering Standards (CGES) v1.0.0** (adopted 2026-12-15 via `BPG-CGES-P01`; release commit `3d6d7ab90cd1d24c45bf38c2da78cd91b92a777c`, `CGES_v1.0.0_Release.zip` SHA-256 `bfe73c101d11823690b61aa48d8898d3a5f5f00d85bca205cadae56d7ab91f90`; `GCON-029`). Per `GCON` §7, CGES is independent of CES R2 (historical CES R2 references remain for prior R0–R3 audit provenance). Companion design reference: **CDES v1.0 r1** (`REQUIRED REFERENCE / SOURCE PACKAGE PENDING` — final design compliance deferred until supplied; `GDS-041`).

Last reassessed: 2026-12-15 (`PT-03` entry gate — CGES v1.0.0 `CL-1 Light`).

## CGES Risk Modifiers & Control Class (`GCON-011`, `GCON-012`)

| Modifier | Value | Basis / Reclassification Trigger |
|---|---|---|
| `RM-ONLINE` | `false` | `permissions/internet=false`; offline-first single-player |
| `RM-PII` | `false` | No PII, device IDs, or remote analytics (`analytics.gd` local/no-op); triggers `CL-2` if enabled |
| `RM-MONET` | `false` | Stub `iap_service.gd` (`test_only` debug-only, fails closed in release); `ads_service.gd` no-op; triggers `CL-2` before live ads/IAP |
| `RM-ACCOUNT` | `false` | No sign-in or external account |
| `RM-MULTI` | `false` | Single-player only |
| `RM-UGC` | `false` | No player-to-player content |
| `RM-CHILD` | `false` | General puzzle audience (`GCP-018` formal written audience decision pending Vertical Slice gate) |
| `RM-VALUE` | `false` | Planned local coins (`PT-03`) are earned soft currency, not sold/tradeable |
| **Control Class** | **`CL-1 Light`** | All 8 `RM-*` modifiers `false` (`GCON` §3.2) |

## CGES Five Verdicts (`GCON-004`, `GCON-014`, `GTS` §8)

| Verdict | Current Status (`PT-02-RV1`) | Notes |
|---|---|---|
| `V-TECH` | `NOT ASSESSED` *(pending independent review)* | 48-step headless CI + `test_classic_equivalence` passed; M31 preview APK verified; in-engine Vulkan FPS & `perf_probe` runtime trace pending |
| `V-MECH` | `NOT ASSESSED` *(pending independent review)* | `ChallengeSession`, `PuzzleEngine`, `BoardSkin` QA verified; `adv_001..003` on-device `BoardSkin` trace pending |
| `V-VIS` | `NOT ASSESSED` | Maker screenshots & M31 captures exist; requires non-maker human visual review (`GCON` §4) & `CDES v1.0 r1` |
| `V-EXP` | `NOT ASSESSED` | External human playtesting (`GTS-019`, min `5` players for `CL-1` Vertical Slice) not yet executed |
| `V-COM` | `NOT ASSESSED` | Blocked until all four other verdicts `PASS` + `GCP` §9 checklist + Founder approval |

## Profile, stage, risk (Historical R2 / CGES Mapping)

| Field | Value | Source |
|---|---|---|
| CGES Stage | **Prototype → Vertical Slice prep** (`PT-02-RV1`) | `GPS-001` (maps `PT-02-RV1` → parallel art → `PT-03` economy/hints → `PT-04` 14-level Vertical Slice → `PT-05` 30-level Alpha; founder-reserved gates preserved, no delegated Lead grant) |
| Default task risk | LOW / MEDIUM for UI, art, docs | `GCON-013` |
| HIGH-risk task classes | economy & wallet, IAP/entitlements, save migrations, release signing, shared shipped content/rules | `GCON` §3.4 |
| Mandatory escalation | **`CL-2 Standard`** (and Founder approval) before any real billing, ads, or remote analytics | `GCON-012`, `GCON` §5.1 |

Rationale: offline single-player Android game; all data local under `user://`; no accounts, no server, no payments or ads active; release builds fail closed for simulated purchases (SEC-IAP-001, merged in 8b62f3f).

## Protected assets

| Asset | Location | Protection rule |
|---|---|---|
| Classic levels (100) | `levels/` | unchanged content and order; `validate_all` must report 0 failures |
| Player progress | `user://progress_v2.save`, `user://progress.save`, legacy Catalog save, `user://chapter1/` and future per-campaign stores | never erased or reset by code changes; migrations are HIGH risk with rollback |
| Entitlements | `user://entitlements.save` (format 2, provenance) | only verified purchases unlock in release; no user-controlled flag grants entitlements |
| Wallet and ledger (`PT-03`) | `user://campaign/economy_journal.json` | single-journal atomic/recoverable, append-only ledger, separate from `user://entitlements.save` (D7) |
| Release signing | export presets, keystores (outside repo) | no change without explicit owner authorization |
| Engine setting | `project.godot` `gameplay/engine="legacy"` | Classic stays legacy until a separately approved activation plan |
| Shared physical device (Galaxy M31) | owner's device | no install, data reset or access without explicit authorization |

## Approval authority

| Action | Authority |
|---|---|
| Merge or close any PR | project owner, explicitly, per PR |
| HIGH-risk tasks (economy, IAP, migrations, signing) | project owner, before implementation and before merge |
| Escalation to `CL-2` (`GCON-012`), enabling billing/ads/remote analytics | project owner |
| Production release, signing changes, feature activation (v2 for Classic, monetization) | project owner |
| Physical-device testing | project owner, per session |

## Local Persistence & Resilience Summary (`CGES` `GAS` / `GTS`)

- **Asset & storage classes:** level JSON (bundled, read-only), local saves (JSON under `user://`), audio (bundled WAV). No remote storage, no PII, no personal data collected.
- **Recovery & isolation:** Atomic `.tmp`/`.bak` writes (`AtomicFile`) for progress (`ProgressStore`), Catalog, Settings, and IAP entitlements (`user://entitlements.save`, stub-only in `CL-1`); commercial campaign progress and `PT-03` economy journal are isolated under `user://campaign/` with confirmed-progress and single-journal recovery.
- **Deterministic transitions:** Local puzzle transitions use deterministic `PuzzleEngine` state and presentation queues; `HIGH`-risk tasks (economy, wallet, save migrations, signing) require explicit failure-scenario and recovery evidence.

## Current phase & Rollback Baseline

- **Current phase:** `PT-03` — Economy, Rewards, Hints & Boosters (`feat/pt-03-economy-assistance`, CGES v1.0.0 `CL-1 Light`, HIGH-risk persistence/economy).
- **Preceding baselines:**
  - `PT-02-RV1` executable code baseline: `dd88690c32790f05505e469fabcacd5ed2af1cc3` (source of `PT-02-RV1` preview APK).
  - `BPG-CGES-P01` governance docs baseline: `1c1f6741bb3c1834a6f898e6c5363b11f8178588` (docs-only commit on `dd88690`).
  - Rollback target if reverting `PT-03`: reset/branch from `1c1f6741bb3c1834a6f898e6c5363b11f8178588` (or `dd88690c32790f05505e469fabcacd5ed2af1cc3` for pre-CGES-docs executable state).
