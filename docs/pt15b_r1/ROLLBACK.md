# PT-15B-R1 Rollback Instructions

To revert `PT-15B-R1` without affecting `main` or prior `PT-15B` (`1aac340571a25804cc73ee3d8273a96799cdff27`):

```powershell
# Switch back to the prior PT-15B commit or branch:
git checkout 1aac340571a25804cc73ee3d8273a96799cdff27

# Or remove this isolated worktree after verification:
git worktree remove D:\Block_Puzzle_Game_PT15B_R1
```

Protected files (`a01`–`a65`, `project.godot`, `campaign_catalog.gd`, prior witnesses/hints) were verified unchanged (`78/78` SHA-256 matches).
