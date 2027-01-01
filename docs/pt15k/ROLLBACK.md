# PT-15K Rollback & Recovery Instructions

- **Feature Branch:** `feat/pt-15k-mechanics-and-106-110`
- **Worktree:** `D:\Block_Puzzle_Game_PT15K`
- **Baseline Commit (`feat/pt-15j-levels-101-105`):** `b9f1b0f3d625521958f63350690305123dd936cf`

## Rollback Procedure

1. To discard PT-15K without affecting `main`, `feat/pt-15j-levels-101-105`, or any earlier worktree:
   ```powershell
   git worktree remove D:\Block_Puzzle_Game_PT15K
   ```
2. Production defaults (`gameplay/pt15k_review_enabled = false`), `a01–a105` (`a78.json`, `a80.json`), saves, and economy remain untouched.
