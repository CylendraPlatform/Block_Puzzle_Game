# PT-13B6 Solver & Hint Evidence (`a06`–`a10`)

## 1. Godot `PuzzleEngine` & `HintService` Verification
Command executed:
```powershell
D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/verify_pt13b6.gd -- --check
```
Exit code: `0`

| Level | `LevelValidator.validate_v2` | `BoardSkin` (`bad`/`fallback`) | `PuzzleEngine` Replay | `HintService` States | `rules_version` Match |
|---|---|---|---|---|---|
| `a06` | PASS | `0 / 0` | 13 steps PASS | 13 states verified | PASS |
| `a07` | PASS | `0 / 0` | 17 steps PASS | 17 states verified | PASS |
| `a08` | PASS | `0 / 0` | 20 steps PASS | 20 states verified | PASS |
| `a09` | PASS | `0 / 0` | 22 steps PASS | 22 states verified | PASS |
| `a10` | PASS | `0 / 0` | 22 steps PASS | 22 states verified | PASS |

## 2. Opening Classification Method
Each initial legal move on `a06`–`a10` was evaluated with `solve_bounded(weight=3.0, max_states=15000)` in `tools/level_factory.py` via `finalize_pt13b6.py`. Every initial move on all five levels reached a `SOLVED` state (`VIABLE`), with `0` `PROVEN_UNSOLVABLE` and `0` `UNKNOWN`.
