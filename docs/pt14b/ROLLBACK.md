# PT-14B Rollback Procedure

- **Branch:** `feat/pt-14b-remaining-board-layouts`
- **Baseline:** `14cc0043e7ecf958b54a1ae7a71707602e7e66da` (`feat/pt-14a-r1-60-level-review-build`)

Inside `D:\Block_Puzzle_Game_PT14B`:
```powershell
git status --short
git stash push -u -m "pt14b-backup"
git reset --hard 14cc0043e7ecf958b54a1ae7a71707602e7e66da
git clean -fd docs/pt14b tools/verify_pt14b.gd tools/verify_pt14b.gd.uid
```
To remove the isolated worktree from the main repository:
```powershell
git worktree remove D:\Block_Puzzle_Game_PT14B
git branch -D feat/pt-14b-remaining-board-layouts
```
