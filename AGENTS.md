# Agent Engineering Guide — Block Puzzle Game

This is the shared entry point for Claude Code, Cursor, Codex, Antigravity, and other agents. Read this before editing.

## Governance & standards
- **Primary Engineering Constitution:** **CGES v1.0.0** (`GCON`, `GAS`, `GDS`, `GTS`, `GAG`, `GPS`, `GCP`, `SKILL_REGISTRY` — release `3d6d7ab`, `CGES_v1.0.0_Release.zip`), **`CL-1 Light`** per `PROJECT_MANIFEST.md` (adopted 2026-12-15 via `BPG-CGES-P01`; independent of CES R2 per `GCON` §7).
- **Companion design reference:** `CDES v1.0 r1` (`REQUIRED REFERENCE / SOURCE PACKAGE PENDING` — do not claim final design compliance until the controlled package is available; `GDS-041`).
- **Antigravity operational mapping:** Read-only discovery via `read_file`/PowerShell inspection; single-session execution (`GAG-001`/`010`); isolated test data (`GTS-006`) via unique `$env:APPDATA`; shell commands on Windows PowerShell 5.1. External skills require `APPROVED` status in `SKILL_REGISTRY.md` (`GAG-025`).

## Project
Original English-only Godot 4.7.2/GDScript Android sliding-block puzzle game. Colored polyomino pieces move on a grid and exit via matching-color gates. Color Block Jam is a gameplay-feel benchmark, not a source of code, art, names, audio, or levels.

## Session startup
1. Read `AGENTS.md`, `PROJECT_MANIFEST.md`, `docs/commercial/06_IMPLEMENTATION_ROADMAP.md`, `docs/commercial/DECISIONS_REGISTER.md`, relevant `docs/runbooks/` and tool-specific rules.
2. Inspect `git status --short`, branch, latest commits, environment, and implementation before making a change.
3. Preserve uncommitted changes; never overwrite other agents' work.
4. Work on one bounded task with acceptance criteria; do not expand scope silently.
5. Record verification commands, exit codes, remaining issues, and task status.

## Canonical references
- Governance & manifest: `PROJECT_MANIFEST.md`, `docs/commercial/DECISIONS_REGISTER.md`, `docs/commercial/DOC_RECONCILIATION.md`.
- Roadmap (authoritative R0–R11): `docs/commercial/06_IMPLEMENTATION_ROADMAP.md` (supersedes `docs/tasks/CURRENT_TASK.md` and `docs/tasks/BACKLOG.md`).
- Product & economy: `docs/commercial/02_COMMERCIAL_GDD.md`, `docs/commercial/03_ADVANCED_MECHANICS_INTEGRATION_MATRIX.md`, `docs/commercial/04_GAME_ECONOMY_SPEC.md`, `docs/commercial/05_CHAPTER_BLUEPRINT_100_LEVELS.md`.
- Engineering & architecture: `docs/architecture/SAVE_FOUNDATION_R1.md`, `docs/architecture/STATE_TRUE_RENDERING_R2.md`, `docs/v2/SCHEMA_V2.md`, `docs/decisions/`.
- Build & quality: `docs/BUILD.md`, `docs/runbooks/testing.md`, `docs/commercial/07_QA_AND_ACCEPTANCE_GATES.md`, `.github/workflows/godot-ci.yml`.
Documentation is not proof; verify code/runtime behavior and record discrepancies.

## Source map
- Core legacy & shared: `scripts/core/rules.gd`, `level.gd`, `catalog.gd`, `classic_score.gd`, `settings.gd`, `atomic_file.gd`, `progress_store.gd`
- Core v2 engine & solver: `scripts/core/puzzle_engine.gd`, `puzzle_state.gd`, `puzzle_action.gd`, `puzzle_event.gd`, `puzzle_session_v2.gd`, `conditions.gd`, `effects.gd`, `gate_rules.gd`, `campaign_rules.gd`, `level_validator.gd`, `level_loader.gd`, `v1_adapter.gd`, `solver_v2.gd`, `puzzle_metrics.gd`, `campaign_catalog.gd`
- Gameplay & routing: `scripts/game/game_route.gd`, `game_launch.gd`, `game.gd`, `board_view.gd`, `game_screen.gd`, `board_view_v2.gd`
- Presentation & design: `scripts/presentation/` (`board_geometry.gd`, `board_skin.gd`, `gate_look.gd`, `theme_registry.gd`, `theme_tokens.gd`), `themes/`, `assets/`, `design/`
- UI & Editor: `scripts/ui/`, `scripts/editor/`, `scenes/`
- Autoload services: `scripts/services/` (`progress_service.gd`, `analytics.gd`, `ads_service.gd`, `iap_service.gd` — ads/IAP/analytics not live), `scripts/audio/audio_manager.gd`
- Levels & verification: `levels/` (100 Classic), `levels_v2/` (`pilot/`, `td36/`, `gate_proto/`, `chapter1/`, `benchmark*`), `test/`, `tools/`

## Required checks
Run sequentially from repo root using the actual installed Godot binary (never concurrently, as processes share `user://`). Before running state-writing tests on Windows, establish a unique isolated directory via `$env:APPDATA`, verify actual `OS.get_user_data_dir()` resolution, and restore `$env:APPDATA` after execution. Preserve complete test logs (exact command, full stdout, full stderr, exit code, duration, assertion summary) and explicitly record any Godot `ERROR` or `WARNING` output even when the exit code is `0`:
```sh
godot --headless --path . --script res://test/test_rules.gd
godot --headless --path . --script res://test/validate_all.gd
godot --headless --path . --script res://test/test_services.gd
godot --headless --path . --script res://test/test_drag.gd
```
Full CI list: `.github/workflows/godot-ci.yml` (`headless` + `classic-compat` + `tools/release/check_release_metadata.sh`). The 100-level validator checks solver reachability, not fun or balance. Headless tests are not Android performance or visual QA.

## Safety and scope
- Never force-push, reset others' work, merge to `main`, or change global agent settings without approval.
- Do not commit secrets, keystores, APK/AAB outputs, caches, or unlicensed assets.
- In-game text must remain English only.
- Keep rules deterministic and UI separate from game state. Protect undo, save-data compatibility and solver correctness.
- Do not enable live ads, billing, remote analytics, or network SDKs without explicit approval.
- Use original/licensed assets; no reuse of competitors' proprietary code, assets, UI artwork or level sets.
- Changes require tests and truthful evidence. If a test cannot be run, mark it NOT RUN.

## Definition of done
Acceptance criteria met; relevant tests run; documentation/task ledger updated; changes reviewed; no unrelated modifications; UI/device checks performed when relevant. Builds alone do not establish store readiness.
