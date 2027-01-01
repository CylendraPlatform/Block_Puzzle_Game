# PT-15J Rollback & Recovery Instructions

- **Feature Branch:** `feat/pt-15j-levels-101-105`
- **Worktree:** `D:\Block_Puzzle_Game_PT15J`
- **Baseline Commit (`feat/pt-15i-levels-96-100`):** `bbe7f313b3c45659855c20c4beb75ccff2adff86`

## Rollback Procedure

1. To discard PT-15J without affecting `main`, `feat/pt-15i-levels-96-100`, or any earlier worktree:
   ```powershell
   git worktree remove D:\Block_Puzzle_Game_PT15J
   ```
2. Production defaults (`gameplay/pt15j_review_enabled = false`), `a01–a100` (`a78.json`, `a80.json`), saves, and economy remain untouched.
