# PT-15C Rollback Instructions

To revert `PT-15C` (`a66–a70`, World 8) without affecting `main` or `PT-15B-R1` (`594fb0ad1ce07f6c2efd3dd1076710380013984d`):

```powershell
# Switch back to the PT-15B-R1 commit:
git checkout 594fb0ad1ce07f6c2efd3dd1076710380013984d

# Or remove this isolated worktree after review:
git worktree remove D:\Block_Puzzle_Game_PT15C
```

`43 / 43` protected baseline hashes (`a01–a65`, `project.godot`, prior witnesses/hints) were verified unchanged (`bad=0`).
