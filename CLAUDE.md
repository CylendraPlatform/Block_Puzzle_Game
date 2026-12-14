# CLAUDE.md — repository development guide

Block Puzzle Game — an original Android sliding-block puzzle built in **Godot 4.7.2**
(GDScript). This file is the quick reference for working in this repo.

## Golden rules
- **Original only.** No proprietary/competitor code, art, audio, fonts, or level data.
- **English-only UI.** All user-facing strings in English.
- **Monetization/analytics stay off** until real providers are integrated and
  explicitly approved. Default providers are no-op/stub, no network.
- Every shipped level must be **solver-verified** (`validate_all.gd` = 0 failures).

## Layout
- `scripts/core/` — pure logic/data (no scene deps; unit-tested): legacy `level`, `rules`, `catalog`, `settings`; v2 `puzzle_engine`, `puzzle_state`, `puzzle_action`, `puzzle_event`, `puzzle_session_v2`, `conditions`, `effects`, `gate_rules`, `campaign_rules`, `level_validator`, `solver_v2`, `atomic_file`, `progress_store`, `campaign_catalog`.
- `scripts/game/` — `game_route`, `game_launch`, legacy `board_view` + `game`, v2 `board_view_v2` + `game_screen`.
- `scripts/presentation/` — `board_geometry`, `board_skin` (Carved Pearl), `gate_look`, `theme_registry`, `theme_tokens`.
- `scripts/ui/` — menu, level select, chapter1 select, settings, safe area, `td35_theme`, `dev_access`.
- `scripts/editor/` — level editor + canvas.
- `scripts/services/` — `progress_service` (`Progress`), `analytics`, `ads_service`, `iap_service` (autoloads; ads/IAP/analytics off).
- `scripts/audio/` — `audio_manager` (`Audio` autoload).
- `scenes/`, `themes/`, `assets/`, `design/`, `levels/` (100 Classic JSONs), `levels_v2/` (`pilot/`, `td36/`, `gate_proto/`, `chapter1/`, `benchmark*`).
- `test/`, `tools/`, `docs/` (authoritative commercial pack in `docs/commercial/`, `PROJECT_MANIFEST.md`).

See `PROJECT_MANIFEST.md`, `docs/commercial/06_IMPLEMENTATION_ROADMAP.md`, `docs/architecture/SAVE_FOUNDATION_R1.md`, `docs/architecture/STATE_TRUE_RENDERING_R2.md`.

## Tooling (verified machine paths)
- Godot editor (console): `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe` (`4.7.2.stable`)
- Android SDK: `D:\Android\Sdk` (platforms 35/36, NDK 27, build-tools 35–37). Validated baseline: **JDK 21** (host currently has **JDK 25.0.3** installed; do not assume JDK 25 compatibility without validation).
- Export templates: installed under `%APPDATA%\Godot\export_templates\4.7.2.stable`.
- Windows shell note: PowerShell 5.1 uses `;` instead of `&&` and `& "$GODOT" ...`; bash scripts under `tools/release/` run via Git Bash (`C:\Program Files\Git\bin\bash.exe`). For isolated Windows test runs, set `$env:APPDATA` to a unique temp directory, verify `OS.get_user_data_dir()` resolution, restore `$env:APPDATA` afterward, preserve full stdout/stderr logs with exit codes and durations, and explicitly record any Godot `ERROR`/`WARNING` output even on exit `0`.

## Common commands
```bash
GODOT="D:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
# import (regenerate .godot) after a clean checkout
"$GODOT" --headless --path . --import
# run tests (exit code = failures)
"$GODOT" --headless --path . --script res://test/test_rules.gd
"$GODOT" --headless --path . --script res://test/validate_all.gd
"$GODOT" --headless --path . --script res://test/test_services.gd
# regenerate the 100 levels (seeded, solver-verified)
"$GODOT" --headless --path . --script res://test/gen_levels.gd
# build a debug APK (see docs/BUILD.md)
"$GODOT" --headless --path . --export-debug "Android" build/android/BlockPuzzle-debug.apk
```

## Conventions
- GDScript, tabs for indentation, typed vars where practical. Small focused files.
- Core logic stays engine-agnostic and testable; presentation reacts to `board_view`
  signals. Keep rules/visuals/content/monetization independently swappable.
- Persistence is local JSON under `user://` (no cloud/accounts).
- Add a new test to `test/` for any new core behavior; keep `validate_all` green.

## Gotchas
- A directly-run `--script` cannot reference autoload global names at compile time;
  fetch autoloads via `root.get_node("<Name>")` in such scripts (see `test_services.gd`).
- Screenshots for QA go to a scratch/`build/` path, not into `res://` game assets.
- Haptics need the VIBRATE permission in the export preset.
