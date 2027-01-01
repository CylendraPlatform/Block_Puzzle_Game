# PT-15H Rollback & Recovery Instructions

- **Feature Branch:** `feat/pt-15h-levels-91-95`
- **Worktree:** `D:\Block_Puzzle_Game_PT15H`
- **Baseline Commit (`feat/pt-15g-r1-difficulty-redesign`):** `80566e131aa024631b36e281ae27d2325bb88c0f`

## Rollback Procedure

1. To revert or discard the isolated PT-15H branch without affecting `main`, `feat/pt-15g-r1-difficulty-redesign`, or earlier worktrees:
   ```powershell
   git worktree remove D:\Block_Puzzle_Game_PT15H
   ```
2. Production defaults (`gameplay/pt15h_review_enabled = false`), `a01–a90` (`a78.json`, `a80.json`), saves, and economy remain untouched.
