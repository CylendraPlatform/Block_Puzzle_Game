# PT-13B4 Rollback Instructions

- **Branch:** `feat/pt-13b4-levels-a16-a20`
- **Base Commit:** `ba63297a65f736ce9d67026c98ca2ba67c444b66` (`feat/pt-13b3-levels-a11-a15`)
- **Worktree:** `D:\Block_Puzzle_Game_PT13B4`

To revert PT-13B4 changes cleanly without affecting `main` or earlier worktrees:

```sh
git -C D:\Block_Puzzle_Game_PT13B4 reset --hard ba63297a65f736ce9d67026c98ca2ba67c444b66
```

Or remove the isolated PT-13B4 worktree and branch:

```sh
git -C D:\Block_Puzzle_Game_AG worktree remove D:\Block_Puzzle_Game_PT13B4
git -C D:\Block_Puzzle_Game_AG branch -D feat/pt-13b4-levels-a16-a20
```
