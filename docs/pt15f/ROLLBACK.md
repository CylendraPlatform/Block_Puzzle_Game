# PT-15F Rollback Instructions

- **Base Commit:** `c7b6e1cd075c07da270901c5f0ee2eb85ed39a69` (`origin/feat/pt-15e-r1-density-revision`)
- **PT-15F Branch:** `feat/pt-15f-levels-81-85` (isolated worktree `D:\Block_Puzzle_Game_PT15F`)

To revert PT-15F cleanly without affecting `main` or `feat/pt-15e-r1-density-revision`:
```sh
git checkout feat/pt-15e-r1-density-revision
git worktree remove D:\Block_Puzzle_Game_PT15F
git branch -D feat/pt-15f-levels-81-85
```
