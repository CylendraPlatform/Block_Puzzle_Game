# PT-15A Solver & Hint Evidence (`a61`–`a65`)

## 1. Godot `PuzzleEngine`, `BoardSkin` & `HintService` Verification
Command:
```powershell
D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/verify_pt15a.gd -- --check
```
Exit code: `0`

| Level | `LevelValidator.validate_v2` | `BoardSkin` (`bad`/`fallback`) | `PuzzleEngine` Replay | `HintService` (`hints_pt15a.json`) | `rules_version` |
|---|---|---|---|---|---|
| `a61` | PASS | `0 / 0` | 48 steps PASS | 48 states verified | PASS |
| `a62` | PASS | `0 / 0` | 48 steps PASS | 48 states verified | PASS |
| `a63` | PASS | `0 / 0` | 38 steps PASS | 38 states verified | PASS |
| `a64` | PASS | `0 / 0` | 45 steps PASS | 45 states verified | PASS |
| `a65` | PASS | `0 / 0` | 54 steps PASS | 54 states verified | PASS |
