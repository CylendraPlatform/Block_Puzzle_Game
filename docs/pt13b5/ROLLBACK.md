# PT-13B5 Rollback Instructions

- **Branch:** `feat/pt-13b5-levels-a01-a05`
- **Base Commit:** `11ad76c6549f353d726a1f8f91c5dc0db499261a` (`feat/pt-13b4-levels-a16-a20`)
- **Worktree:** `D:\Block_Puzzle_Game_PT13B5`

To revert PT-13B5 changes cleanly without affecting `main` or earlier worktrees:

```sh
git -C D:\Block_Puzzle_Game_PT13B5 reset --hard 11ad76c6549f353d726a1f8f91c5dc0db499261a
```

Or remove the isolated PT-13B5 worktree and branch:

```sh
git -C D:\Block_Puzzle_Game_AG worktree remove D:\Block_Puzzle_Game_PT13B5
git -C D:\Block_Puzzle_Game_AG branch -D feat/pt-13b5-levels-a01-a05
```
