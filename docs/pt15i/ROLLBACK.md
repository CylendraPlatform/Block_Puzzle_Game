# PT-15I Rollback & Recovery Instructions

- **Feature Branch:** `feat/pt-15i-levels-96-100`
- **Worktree:** `D:\Block_Puzzle_Game_PT15I`
- **Baseline Commit (`feat/pt-15h-r1-full-board`):** `30abd00da81c1f20dec530fa4e5d04b52a8d5590`

## Rollback Procedure

1. To discard PT-15I without affecting `main`, `feat/pt-15h-r1-full-board`, or any earlier worktree:
   ```powershell
   git worktree remove D:\Block_Puzzle_Game_PT15I
   ```
2. Production defaults (`gameplay/pt15i_review_enabled = false`), `a01–a95` (`a78.json`, `a80.json`), saves, and economy remain untouched.
