# PT-13B2 Rollback Instructions

- **Branch:** `feat/pt-13b2-levels-a26-a30`
- **Base Commit:** `21562131a729ad3f927d2b54dabadd66a4f2692e` (`feat/pt-13b1-levels-a21-a25`)
- **Worktree:** `D:\Block_Puzzle_Game_PT13B2`

To revert PT-13B2 changes cleanly without affecting `main`, `D:\Block_Puzzle_Game_AG`, or `D:\Block_Puzzle_Game_PT13B1`:

```sh
git -C D:\Block_Puzzle_Game_PT13B2 reset --hard 21562131a729ad3f927d2b54dabadd66a4f2692e
```

Or remove the isolated PT-13B2 worktree and branch:

```sh
git -C D:\Block_Puzzle_Game_AG worktree remove D:\Block_Puzzle_Game_PT13B2
git -C D:\Block_Puzzle_Game_AG branch -D feat/pt-13b2-levels-a26-a30
```
