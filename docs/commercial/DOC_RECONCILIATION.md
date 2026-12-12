# Documentation reconciliation register

Status: DRAFT · Checked against `origin/main` 8b62f3f and the open PRs #36 (`design/chapter1-matrix`), #37 (`feat/ch1-levels`) and #38 (`fix/pearl-frame-geometry`, no doc changes). Every item is VERIFIED (doc text and code both inspected) unless marked otherwise.

**Rule of precedence:** where a document and the code disagree about *current behaviour*, the code is authoritative. Where a document describes an *approved future plan*, it stays a plan, but this pack (owner decisions D1–D10) takes precedence over older plans. Stale documents get a status banner pointing here; their history is kept, not rewritten.

## 1. Contradictions

| # | Document (path:line) | What the code does | Resolution |
|---|---|---|---|
| C-01 | `docs/architecture/M1_3_UNIFIED_GAMEPLAY_PLAN.md:167,179-181,281`: Chapter 1 progress in `progress_v2.save` → `campaigns.chapter1`; `:142` 20 levels `ch1-01..20` | main `progress_store.gd:14,420-422` creates an empty chapter1 slot; PR #37 `game_launch.gd:11` uses an isolated `user://chapter1/` ProgressStore and ships 5 levels | **D4: isolated per-campaign stores** behind one progress interface (06 R1, R3). The plan's storage section is superseded. Chapter size follows 05 (10 per chapter). |
| C-01b | `design/chapter1/CHAPTER1_DESIGN.md:3` (PR #36/#37): "Nothing here is in a campaign, a save or a build" | PR #37 adds the campaign, store and dev route | Update the line when #37 merges (06 R0-b). |
| C-02 | `docs/research/GAP_ANALYSIS.md:26-29,41-44` "not executed"; `docs/v2/SOLVER_V2.md:23` "UNSUPPORTED_FEATURE"; `GAME_SYSTEMS_V3.md:29-30` engine fails closed on these | `puzzle_engine.gd:131-184` resolves gates and triggers; only rotation and timer fail closed (`:535-538`); `effects.gd`, `conditions.gd` implement the rest | Code. Mechanics status is maintained in `03_ADVANCED_MECHANICS_INTEGRATION_MATRIX.md`. |
| C-03 | `docs/tasks/CURRENT_TASK.md:1` (2026-11-26), `:31` "no CI yet", `:28` v2 campaign not started | CI exists (`.github/workflows/godot-ci.yml`, since PR #14); M1.3-A..D, GP-1, SEC-IAP-001 merged. `:13` "Play runs legacy" is still true (`project.godot:34`) | Banner; the current-task pointer moves to 06. |
| C-04 | `docs/tasks/BACKLOG.md:3` "TD-4 is not started" | TD-4 (mechanics runtime) shipped as M1.1 (PR #10); no entries for M1.3, GP-1, Ch1, SEC-IAP | Banner; backlog replaced by 06. |
| C-05 | `MAX_CASCADE=32` in `GAME_SYSTEMS_V3.md:35`, `M1_1_EFFECT_RUNTIME_DESIGN.md:88-89`, `ADR-002:15`, `GAP_ANALYSIS.md:42`, `RISKS_AND_FEASIBILITY.md:23` | No such constant; stale comment at `puzzle_engine.gd:131`. Real bound per level: `max_passes := triggers + gates + 1` (`:156`); exceeding it reports `CASCADE_LIMIT` (`:126,184`) | Code. ADR-002 keeps its decision; the constant name is corrected by this register. The comment fix is a code change for a later PR. |
| C-06 | `docs/GDD_v2.0.md:43,185` "gold"; `:194-198,213` base 25 + bonus 0–15, hint 40, +30 s for 60, rewarded ad, free retry; `:138` `base_gold: 25`; `GAME_SYSTEMS_V3.md:72` lives/coins/boosters | None implemented. Only IAP-stub coins (`iap_service.gd:34-35,46-51`), debug-only, spent nowhere; `show_rewarded` has no caller | **D7: the currency is "coins".** All economy numbers are replaced by `04_GAME_ECONOMY_SPEC.md`. No lives, no rewarded ads at launch. |
| C-07 | `docs/MONETIZATION.md:31` product ids without prices | `iap_service.gd:31-35` placeholder prices $2.99 / $0.99 / $3.99 | Plan, not built. Coins are **not sold at launch** (D7); placeholders stay unreachable in release builds. |
| C-08 | `GDD_v2.0.md:120-141` schema (`blocks`, int `id`, `visibility`, gate `state`, `reveals`, `timer`, `rewards`); `GAME_SYSTEMS_V3.md:32-35` names (`open_gate`, `piece_moved`, `counter_zero`, `scripts/core/effects/`) | `level_validator.gd` expects `pieces`, string ids, `reveal`, `initial_state`; `reveal_piece` is a trigger effect; `timer`, `rewards`, `reveals` rejected as unknown | Code and `docs/v2/SCHEMA_V2.md` are the schema authority. |
| C-09 | `docs/roadmap/COMMERCIAL_GAME_ROADMAP.md:24,26`: M1.2 = counters/blockers, M1.3 = hidden pieces | Project M1.2 = visual integration; M1.3 = unified gameplay (branches `m1.3-a..d`); TD-n and GP-1 are further schemes | Commercial items use the **R** prefix (06). Mapping in §3. |
| C-10 | `MONETIZATION.md:29-30` stub grants without charging, `:33` coins, `:36-37` Remove Ads button in Settings; `TECHNICAL_DESIGN.md:84` entitlements format 1 | After SEC-IAP-001: release returns `release_blocked` (`iap_service.gd:95-96`); grants are `test_only` and debug-only; format 2 (`:22`); format 1 loads as `legacy_unverified`; the Settings shop row is debug-only (`settings_ui.gd:36-38`) | Code. Banner on both docs; economy authority is 04. |
| C-11 | Timers and move limits: `GDD_v2.0.md:100-106,196`; `GAME_SYSTEMS_V3.md:62-68` (`timer_seconds` "unfrozen", `move_limit`); old roadmap M2.1 fail on timeout, M2.3 lives | `level_validator.gd:15` allows only `rotation` and `timer_seconds` as rules; a non-null timer is rejected (`:154-155`); `move_limit` is unknown | **D5:** no universal move limit or fail state; optional move-budget field and timer as session policy (02 §4). Lives dropped. |
| C-12 | `CLAUDE.md:14-22`, `AGENTS.md:24-28` layout (core = level/rules/catalog/settings); `CLAUDE.md:24` points to the v1 design; `CLAUDE.md:28` JDK 21 vs `README.md:26` JDK 25 | 22 core scripts; `scripts/presentation/`, `levels_v2/`, `design/`, `themes/`, `tools/`, CI and the Progress autoload are not listed. JDK on the machine not checked | Tree is authoritative. CLAUDE.md and AGENTS.md are project instructions, so they are **not edited in this pack**; refresh in 06 R0-d with owner review. |
| C-13 | Stray Godot import files under `docs/v2/` (raised in the audit) | **Refuted as committed:** `td36_metrics.*.translation` and `td36_metrics.csv.import` are local and gitignored (`.gitignore:15-16`). Cause: Godot imports the CSV because `docs/` has no `.gdignore` | Hygiene item 06 R0-d, after a test check. |
| C-14 | `docs/PRODUCTION_UPGRADE_REPORT.md:84-86` "coherent difficulty curve: Met"; `docs/GDD.md:34` "difficulty rising" | Based on solver par only. No human playtest is recorded anywhere (`CURRENT_TASK.md:33-34,46,51`; all GP-1 QA READMEs) | **Downgraded to UNVERIFIED.** Solver move counts do not verify a commercial difficulty curve (owner requirement 4). Missing playtests are a commercial acceptance blocker (07 QG-PLAY). |
| C-15 | `TECHNICAL_DESIGN.md:81-85` save list (no progress_v2, entitlements v1); `M1_1_SAVE_INTEGRITY_AUDIT.md:8-14` "verified" list omits entitlements and progress_v2; `PRODUCTION_UPGRADE_REPORT.md:85` "saves/restores progress" | Only `ProgressStore` writes atomically (`progress_store.gd:379-405`, with checksum). Overwritten in place: Catalog `catalog.gd:58-61` (the **default Play route**, engine=legacy), settings `settings.gd:37-40`, IAP `iap_service.gd:147-153`, pilot/td36/editor saves. The M1.3 plan `:49` correctly says "not atomic" | Code. Fix scheduled as HIGH-risk 06 R1. |
| C-16 | `README.md:5` "Awaiting engine decision", `:26` no engine installed; `GAME_SYSTEMS_V3.md:77` single `user://save.json`; `design/gate_proto/MILESTONE_GP1.md:3` "Not started"; `design/gate_proto/README.md:3` "Proposal only"; `AGENT_READINESS_REPORT.md:5` export_presets ignored | The Godot game exists; multiple save files; GP-1 merged (#31–#35); `export_presets.cfg` is tracked | Code. Listed as stale; README is owner-facing and left for owner review. |
| C-17 | `README.md:3` names a third-party commercial title as a genre reference | — | **Resolved in PR #40 rev 2 (OI-8 decision):** the named reference is removed from `README.md:3`. Labelled references stay in internal research documents; `AGENTS.md:6` (agent instructions, labelled as a feel benchmark, not a source) is internal and kept. Store-listing text is checked at 06 R10. |

## 2. Document status

| Status | Documents |
|---|---|
| **Authoritative for the commercial product** | `docs/commercial/*`, `PROJECT_MANIFEST.md` |
| Current (kept) | `docs/release/*`, `docs/runbooks/*`, `docs/decisions/ADR-001`, `docs/qa/*`, M1.x device QA and readiness records, `M1_3_ACTIVATION_CHECKLIST`, TD35 and TD36 records, `docs/v2/SCHEMA_V2.md`, gate_proto spec and reviews |
| Plan, superseded where it conflicts with D1–D10 (banner added) | `docs/GDD_v2.0.md`, `docs/roadmap/COMMERCIAL_GAME_ROADMAP.md`, `docs/architecture/GAME_SYSTEMS_V3.md`, `docs/architecture/M1_3_UNIFIED_GAMEPLAY_PLAN.md` (storage section) |
| Stale (banner added) | `docs/tasks/CURRENT_TASK.md`, `docs/tasks/BACKLOG.md`, `docs/MONETIZATION.md`, `docs/TECHNICAL_DESIGN.md`, `docs/GDD.md`, `docs/research/GAP_ANALYSIS.md`, `docs/v2/SOLVER_V2.md`, `docs/PRODUCTION_UPGRADE_REPORT.md` |
| Stale (no banner; owner review) | `README.md` (line 3 fixed for OI-8; the status lines remain stale), `CLAUDE.md`, `AGENTS.md`, `docs/TECHNICAL_DESIGN_v2.0.md`, `docs/TEST_PLAN.md`, `docs/tasks/COMPLETED.md`, `docs/research/RISKS_AND_FEASIBILITY.md`, `design/gate_proto/README.md`, `design/gate_proto/MILESTONE_GP1.md` |
| Historical | `AUDIT`, `REFERENCE_SPEC`, `ENGINE_DECISION`, `DEVELOPMENT_PLAN`, `PRODUCTION_UPGRADE_AUDIT`, `VISUAL_DESIGN_SYSTEM`, `VISUAL_QA_MATRIX`, `AGENT_READINESS_REPORT`, `roadmap/M1_2_VISUAL_INTEGRATION_PLAN`, `tasks/TD-*`, `REFERENCE_RESEARCH_EXECUTION` |

## 3. Milestone numbering map

| Scheme | Meaning | Where |
|---|---|---|
| TD-0 … TD-3.6 | early technical design tasks | `docs/tasks/TD-*` |
| M1.1 | effect/trigger runtime (shipped, PR #10) | project |
| M1.2 | visual integration | `docs/roadmap/M1_2_VISUAL_INTEGRATION_PLAN.md` |
| M1.3-A…E | unified gameplay, campaign catalog, activation checklist | `M1_3_UNIFIED_GAMEPLAY_PLAN.md` |
| GP-1 | gate prototype and Carved Pearl skin (#31–#35) | `design/gate_proto/` |
| REA-02 P0–P5, M0.x–M5.x | old commercial roadmap (superseded) | `COMMERCIAL_GAME_ROADMAP.md` |
| **R0–R11** | commercial execution roadmap (current) | `docs/commercial/06` |

## 4. Not checked

`SCHEMA_V2.md` line by line against the validator; `docs/runbooks/testing.md` suite list against `test/`; JDK version on the build machine.
