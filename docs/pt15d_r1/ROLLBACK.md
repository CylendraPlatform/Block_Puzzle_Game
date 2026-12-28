# PT-15D-R1 — Rollback & Recovery Procedure

**Branch:** `feat/pt-15d-r1-gate-variety-sustained`  
**Base Commit (PT-15D):** `81d3f3583e7d33c4373a4f6e08bf07dc25622da2`  
**Worktree:** `D:\Block_Puzzle_Game_PT15D_R1`  

## Scope of Changes
Only the following gameplay/data files were modified for `a71–a75` (plus PT-15D-R1 verification script, reports, screenshots, and review package):
- `levels_v2/pt15d/a71.json` .. `a75.json`
- `data/witnesses_pt15d.json`
- `data/hints_pt15d.json`
- `tools/capture_pt15d_r1.gd`
- `docs/pt15d_r1/*`

All `54` protected files (`a01–a70`, `project.godot`, `campaign_catalog.gd`, core rules, UI, economy, saves) were verified unchanged against `docs/pt15d_r1/PROTECTED_BASE_HASHES.txt` (`54/54` exact SHA-256 matches).

## Rollback to PT-15D Baseline
To revert `levels_v2/pt15d/`, `data/witnesses_pt15d.json`, and `data/hints_pt15d.json` back to the PT-15D baseline without affecting `main` or other branches:

```powershell
git checkout 81d3f3583e7d33c4373a4f6e08bf07dc25622da2 -- levels_v2/pt15d data/witnesses_pt15d.json data/hints_pt15d.json
```

Or switch directly to the preserved PT-15D branch (`feat/pt-15d-sequential-complexity-71-75` at `81d3f3583e7d33c4373a4f6e08bf07dc25622da2`).
