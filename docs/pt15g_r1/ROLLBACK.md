# PT-15G-R1 Rollback & Recovery Instructions

- **Feature Branch:** `feat/pt-15g-r1-difficulty-redesign`
- **Worktree:** `D:\Block_Puzzle_Game_PT15G_R1`
- **Baseline Commit (`feat/pt-15g-levels-86-90`):** `8a5f092a489455f4fdb0194f81e15d0314f6a4f1`

## Rollback Procedure

1. To revert to the pre-PT-15G-R1 baseline without touching `main` or earlier branches:
   ```powershell
   git -C D:\Block_Puzzle_Game_PT15G_R1 checkout feat/pt-15g-levels-86-90
   ```
   or remove the isolated worktree from the main repository:
   ```powershell
   git worktree remove D:\Block_Puzzle_Game_PT15G_R1
   ```
2. Production defaults (`gameplay/pt15g_review_enabled = false`), `a01–a85` (`a78.json`, `a80.json`), saves, and economy were never modified.
