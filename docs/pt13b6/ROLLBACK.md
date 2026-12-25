# PT-13B6 Rollback Procedure

- **Branch:** `feat/pt-13b6-levels-a06-a10`
- **Baseline (PT-13B5 Closeout):** `b2fc2a566778aa78a3d3d42f992dffadf402937c`

## 1. Safe Bounded Reset (inside `D:\Block_Puzzle_Game_PT13B6`)
To preserve any local work first, check `git status --short` and optionally stash:
```powershell
git status --short
git stash push -u -m "pt13b6-backup"
```
To restore the exact PT-13B5 baseline commit and remove PT-13B6-owned untracked files (`tools/verify_pt13b6.gd*`, `docs/pt13b6/`):
```powershell
git reset --hard b2fc2a566778aa78a3d3d42f992dffadf402937c
git clean -fd docs/pt13b6 tools/verify_pt13b6.gd tools/verify_pt13b6.gd.uid
```

## 2. Remove Isolated Worktree (from main repository)
```powershell
git worktree remove D:\Block_Puzzle_Game_PT13B6
git branch -D feat/pt-13b6-levels-a06-a10
```
