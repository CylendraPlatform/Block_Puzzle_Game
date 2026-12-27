# PT-15A Rollback Procedure

- **Branch:** `feat/pt-15a-advanced-pilot-a61-a65`
- **Baseline:** `000e505ae7a13890c3833466111e1c2280b5fb27` (`feat/pt-14b-remaining-board-layouts`)

Inside `D:\Block_Puzzle_Game_PT15A`:
```powershell
git status --short
git stash push -u -m "pt15a-backup"
git reset --hard 000e505ae7a13890c3833466111e1c2280b5fb27
git clean -fd docs/pt15a levels_v2/pt15a data/hints_pt15a.json data/witnesses_pt15a.json tools/verify_pt15a.gd tools/verify_pt15a.gd.uid test/test_pt15a_pilot.gd test/test_pt15a_pilot.gd.uid
```
To remove the isolated worktree from the main repository:
```powershell
git worktree remove D:\Block_Puzzle_Game_PT15A
git branch -D feat/pt-15a-advanced-pilot-a61-a65
```
