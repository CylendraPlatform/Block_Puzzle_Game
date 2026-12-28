# PT-15D-R2 — Rollback & Recovery Procedure

**Branch:** `feat/pt-15d-r2-hidden-color-experiment`  
**Base Commit (PT-15D-R1):** `f7ac8c6454a2273dceae958de01e0779132cb168`  
**Worktree:** `D:\Block_Puzzle_Game_PT15D_R2`  

## Rollback to PT-15D-R1 Baseline
All `54` protected files (`a01–a70`, `project.godot`, `campaign_catalog.gd`, economy, saves) are unchanged (`54/54` SHA-256 matches). To revert PT-15D-R2 changes back to `feat/pt-15d-r1-gate-variety-sustained` (`f7ac8c6454a2273dceae958de01e0779132cb168`), switch to `D:\Block_Puzzle_Game_PT15D_R1` or run:

```powershell
git checkout f7ac8c6454a2273dceae958de01e0779132cb168 -- levels_v2/pt15d data/hints_pt15d.json scripts/core/campaign_rules.gd scripts/core/level_validator.gd scripts/core/puzzle_engine.gd scripts/core/puzzle_state.gd scripts/game/board_view_v2.gd scripts/presentation/board_skin.gd scripts/presentation/gate_look.gd
```
