# PT-15G Rollback Instructions

- **Base Commit:** `4df14e4c3c6f0fba562c42a1b88358547c8363f6` (`origin/feat/pt-15f-levels-81-85`)
- **PT-15G Branch:** `feat/pt-15g-levels-86-90` (isolated worktree `D:\Block_Puzzle_Game_PT15G`)

To revert PT-15G cleanly without affecting `main` or `feat/pt-15f-levels-81-85`:
```sh
git checkout feat/pt-15f-levels-81-85
git worktree remove D:\Block_Puzzle_Game_PT15G
git branch -D feat/pt-15g-levels-86-90
```
