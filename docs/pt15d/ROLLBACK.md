# PT-15D Rollback Instructions

To revert `PT-15D` (`a71–a75`, World 9) without affecting `main` or `PT-15C` (`1f0cc8f3a53204e922d380901e2284eff87c3eb1`):

```powershell
# Switch back to the PT-15C commit:
git checkout 1f0cc8f3a53204e922d380901e2284eff87c3eb1

# Or remove this isolated worktree after review:
git worktree remove D:\Block_Puzzle_Game_PT15D
```

`50 / 50` protected baseline hashes (`a01–a70`, `project.godot`, prior witnesses/hints) were verified unchanged (`bad=0`).
