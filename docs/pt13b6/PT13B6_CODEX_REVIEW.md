# PT-13B6 Independent Codex Review Record

- **Reviewer:** OpenAI Codex CLI (`gpt-6-astra`, `--sandbox read-only`, session `01a2acb7-8837-7c33-bdd7-5ca1e55b83ff`)
- **Workdir:** `D:\Block_Puzzle_Game_PT13B6`
- **Baseline:** `b2fc2a566778aa78a3d3d42f992dffadf402937c`
- **Verdict:** **`PASS WITH FINDINGS`** (`0` Critical, `0` High, `3` Medium, `2` Low)

## 1. Verified Items
- Git diff scope strictly within `levels_v2/alpha30/a06.json`–`a10.json`, `data/witnesses_alpha30.json` (`a06`–`a10`), `data/hints_alpha30.json` (`a06`–`a10`), `tools/verify_pt13b6.gd`, and `docs/pt13b6/`.
- `60/60` `PROTECTED_BASE_HASHES.txt` matched both baseline blobs and working files.
- `verify_pt13b6.gd -- --check` passed (`exit 0`), all `82` initial moves across `a06`–`a10` solved (`VIABLE`), earliest exits `4/4/3/3/4`.
- `a10` `90s`, `hard_fail: false`, `mandatory: true` contract unchanged at `scripts/core/campaign_catalog.gd:251`.

## 2. Findings & Dispositions

| # | Severity | Finding | Disposition |
|---|---|---|---|
| 1 | Medium | `PT13B6_TEST_RESULTS.log` omits per-suite durations/commands; `validate_all` `BoardSkin` fallback warning and resource-leak diagnostics needed classification. | Updated `PT13B6_REGRESSION_REPORT.md` to document exact CLI invocation, classify `validate_all` pre-existing diagnostics as outside `a06`–`a10`, and note missing per-suite durations. |
| 2 | Medium | `m31_logcat.txt:2` `VK_ERROR_SURFACE_LOST_KHR` from PID `14445` needed attribution and capture-window scoping. | Updated `PT13B6_DEVICE_ACCEPTANCE.md` to attribute PID `14445` to `pm clear`/relaunch teardown before PID `4648` started and scope the capture window accurately. |
| 3 | Medium | `ROLLBACK.md` needed safe bounded handling of untracked task files and uncommitted edits. | Updated `ROLLBACK.md` with `git stash push -u`, targeted `git clean -fd`, `git reset --hard`, and `git worktree remove`. |
| 4 | Low | Liberation milestone `legal_moves` (slides vs exits) and `after_75pct` rounding (`4/6 = 66.7%`) needed explicit definition. | Updated `PT13B6_DIFFICULTY_PROGRESSION.md` to state slide-only counting and `round(total_pieces * pct)` sampling explicitly. |
| 5 | Low | `PT13B6_REGRESSION_REPORT.md` overstated `PROTECTED_BASE_HASHES.txt` coverage by listing `project.godot`, `export_presets.cfg`, `campaign_catalog.gd`. | Corrected `PT13B6_REGRESSION_REPORT.md` to distinguish the 60 hashed level/data files from `git diff` verification of config/catalog files. |
