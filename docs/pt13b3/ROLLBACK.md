# PT-13B3 Rollback Instructions

- **Branch:** `feat/pt-13b3-levels-a11-a15`
- **Base Commit:** `38427b96add708584c052b02bb7c319307736d7f` (`feat/pt-13b2-levels-a26-a30`)
- **Worktree:** `D:\Block_Puzzle_Game_PT13B3`

To revert PT-13B3 changes cleanly without affecting `main`, `D:\Block_Puzzle_Game_AG`, `D:\Block_Puzzle_Game_PT13B1`, or `D:\Block_Puzzle_Game_PT13B2`:

```sh
git -C D:\Block_Puzzle_Game_PT13B3 reset --hard 38427b96add708584c052b02bb7c319307736d7f
```

Or remove the isolated PT-13B3 worktree and branch:

```sh
git -C D:\Block_Puzzle_Game_AG worktree remove D:\Block_Puzzle_Game_PT13B3
git -C D:\Block_Puzzle_Game_AG branch -D feat/pt-13b3-levels-a11-a15
```
