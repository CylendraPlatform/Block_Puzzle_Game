# Blockscapes — Latest Version Discovery Report

**Date:** 2026-12-18  
**Author:** Antigravity  
**Repository:** `CylendraPlatform/Block_Puzzle_Game` (`https://github.com/CylendraPlatform/Block_Puzzle_Game.git`)

## 1. Executive Summary

- **Actual Latest Working Source:** Branch `feat/pt-06b-gameplay-acceptance` at commit `f5132da4ba7798cdab02215146154c4e76d1e4b5` in worktree `D:\Block_Puzzle_Game_AG`.
- **Why `BlockPuzzle-PT06B-Diag.apk` Appeared Outdated:** `project.godot` on `feat/pt-06b-gameplay-acceptance` (and `feat/pt-06a-alpha30-quality-gate` / `feat/pt-05d-b-production-visual`) intentionally keeps `gameplay/engine="legacy"` and `gameplay/commercial_campaign=false` per `PROJECT_MANIFEST.md`. `BlockPuzzle-PT06B-Diag.apk` was exported as a raw `--export-debug` without commercial player-mode overrides (`gameplay/engine="v2"`, `gameplay/commercial_campaign=true`, `gameplay/hide_dev_routes=true`, `custom_features="player_diag"`), causing `MainMenu._build()` to render the legacy Dev Menu (`Classic Level 1`, screenshot `m31_menu.png`). By contrast, `com.blockpuzzle.game.pt06a` on Galaxy M31 was exported with commercial player-mode flags and booted directly into the Blockscapes Commercial UI (screenshot `m31_pt06a_menu.png`).

## 2. Worktree & Branch Inventory

| Location | Branch / State | HEAD Commit | Status |
|---|---|---|---|
| `D:\Block_Puzzle_Game_AG` | `feat/pt-06b-gameplay-acceptance` | `f5132da4ba7798cdab02215146154c4e76d1e4b5` | Untracked `design_handoff/PT05DA_HANDOFF/` (7.65 MB, 0 secrets) |
| `D:\Block_Puzzle_Game` | `feat/ch1-levels` | `39ba089c445ec181b40fb92f83b986a915a9f2f2` | Untracked Godot `.uid` files only |
| `.../scratchpad/wt_docs` | `docs/commercial-execution-pack` | `75568d7871eb9bf14df95e699de781a3cacdcfb` | Clean (on `origin`) |
| `.../scratchpad/wt_r1` | `feat/r1-save-foundation` | `235f3c3984529c083ac390e22ce70c47b3272fdb` | `.uid` files only (on `origin`) |
| `.../scratchpad/wt_r2` | `feat/r2-state-true-rendering` | `dd7168e9827c421e1deccd187581e3ded539bcf5` | `.uid` files only (on `origin`) |
| `.../scratchpad/wt_sec_iap` | `sec/iap-001-entitlement-hardening` | `e9d4cc3ee56f58e20ae4e09b629b9206c0d140d4` | `.uid` files only (on `origin`) |
| `.../scratchpad/qa_wt` | detached | `3c24d50fc7571f79351044b3d98183eb0b8fceb7` | Deleted working tree on old `gp1-pearl-route` commit (on `origin`) |

## 3. Ancestry & Feature Verification

`feat/pt-06b-gameplay-acceptance` (`f5132da`) is strictly ahead of every other branch in the repository:
- `feat/pt-06a-alpha30-quality-gate` (`8713e6b`): Alpha-30 quality gate, `color_schedule` factory support, solver equivalence.
- `feat/pt-05d-b-production-visual` (`885e603`): Figma-to-Godot `BSDesign` system, Nunito typography, ART-09 gates, gate state clarity, responsive scaling.
- `feat/pt-05c-unified-product` (`7edcee4`): Unified Alpha-30 campaign, `CampaignMap`, `MainMenu` commercial UI, economy, HUD.
- `feat/pt-05b-art08-visual-transformation` (`0e50ec9`): ART-08 Blockscapes artwork, `BoardSkin` textures, audio.
- `feat/pt-05a-level-factory` (`401f4c5`): 30-level Alpha-30 campaign (`a01`–`a30`).
- `feat/pt-06b-gameplay-acceptance` (`f5132da`): Adds M31 GPU/redraw performance optimizations (`p95 <= 30.06 ms`), `ProgressStore` read-only getter fix, solver reproducibility fixtures/generator, and WP-B5 progression/economy tests.

## 4. Critical Backup Finding

All 15 local branches from `chore/r0-d-governance-housekeeping` (`bc553b3`) through `feat/pt-06b-gameplay-acceptance` (`f5132da`) exist **only locally** and are not yet pushed to `origin`. Phase 2 preserves all of them plus `design_handoff/PT05DA_HANDOFF/` on GitHub.
