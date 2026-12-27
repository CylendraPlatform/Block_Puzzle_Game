# PT-15B Rollback Procedure

- **Branch:** `feat/pt-15b-sequential-color-gate-proto`
- **Baseline:** `b500be6f63922ca4be7a555aaa5e8414b8a76884` (`feat/pt-15a-advanced-pilot-a61-a65`)

Inside `D:\Block_Puzzle_Game_PT15B`:
```powershell
git status --short
git stash push -u -m "pt15b-backup"
git reset --hard b500be6f63922ca4be7a555aaa5e8414b8a76884
git clean -fd docs/pt15b levels_v2/pt15b data/hints_pt15b.json data/witnesses_pt15b.json tools/verify_pt15b.gd tools/verify_pt15b.gd.uid test/test_pt15b_sequential_gates.gd test/test_pt15b_sequential_gates.gd.uid
```
To remove the isolated worktree from the main repository:
```powershell
git worktree remove D:\Block_Puzzle_Game_PT15B
git branch -D feat/pt-15b-sequential-color-gate-proto
```
