# PT-14A Rollback Procedure

- **Branch:** `feat/pt-14a-board-shape-diversity-pilot`
- **Baseline:** `d49ba41b6a3e7779d41957bed5adfbbbffc185a5` (`feat/pt-13b6-levels-a06-a10`)

Inside `D:\Block_Puzzle_Game_PT14A`:
```powershell
git status --short
git stash push -u -m "pt14a-backup"
git reset --hard d49ba41b6a3e7779d41957bed5adfbbbffc185a5
git clean -fd docs/pt14a tools/verify_pt14a.gd tools/verify_pt14a.gd.uid
```
To remove the isolated worktree from the main repository:
```powershell
git worktree remove D:\Block_Puzzle_Game_PT14A
git branch -D feat/pt-14a-board-shape-diversity-pilot
```
