# PT-15H-R1 Rollback & Recovery Instructions

- **Revision Branch:** `feat/pt-15h-r1-full-board`
- **Worktree:** `D:\Block_Puzzle_Game_PT15H_R1`
- **Baseline Commit (`feat/pt-15h-levels-91-95`):** `c4fa36586827626f7bacdc747b1ea6f27ab3b07a`

## Rollback Procedure

1. To discard this revision without affecting `main`, `feat/pt-15h-levels-91-95`, or any earlier worktree:
   ```powershell
   git worktree remove D:\Block_Puzzle_Game_PT15H_R1
   ```
2. Production defaults (`gameplay/pt15h_review_enabled = false`), `a01–a90` (`a78.json`, `a80.json`), saves, and economy remain untouched.
