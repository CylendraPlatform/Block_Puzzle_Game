# PT-13B1 Rollback Instructions

- **Branch:** `feat/pt-13b1-levels-a21-a25`
- **Base Commit:** `cfda96fff24cf2988156a8af05e40ab754f1f7ae` (`feat/pt-12b6-levels-a56-a60`)
- **Worktree:** `D:\Block_Puzzle_Game_PT13B1`

To revert PT-13B1 changes cleanly without affecting `main` or `D:\Block_Puzzle_Game_AG`:

```sh
git -C D:\Block_Puzzle_Game_PT13B1 reset --hard cfda96fff24cf2988156a8af05e40ab754f1f7ae
```

Or remove the isolated PT-13B1 worktree and branch:

```sh
git -C D:\Block_Puzzle_Game_AG worktree remove D:\Block_Puzzle_Game_PT13B1
git -C D:\Block_Puzzle_Game_AG branch -D feat/pt-13b1-levels-a21-a25
```
