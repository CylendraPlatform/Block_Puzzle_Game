# PT-13B1 Solver, Opening Fairness & Hint Evidence

**Engine Verification Script:** `tools/verify_pt13b1.gd` (`EXIT 0`)  
**Files Updated:** `data/witnesses_alpha30.json` (`a21`–`a25`), `data/hints_alpha30.json` (`a21`–`a25`)

---

## 1. Godot `PuzzleEngine`, `LevelValidator`, `BoardSkin` & `HintService` Results

| Level | `LevelValidator.validate_v2` | `BoardSkin` (`bad_polygons` / `fallback_shapes`) | `PuzzleEngine` Replay | `HintService` States | First Exit Step | Non-Exit Moves |
|---|---|---|---|---:|---:|---:|
| **a21** | PASS (`0` diags) | `0` / `0` | `23`-step win verified | `23` | `5` | `15` |
| **a22** | PASS (`0` diags) | `0` / `0` | `24`-step win verified | `24` | `4` | `15` |
| **a23** | PASS (`0` diags) | `0` / `0` | `34`-step win verified | `34` | `4` | `24` |
| **a24** | PASS (`0` diags) | `0` / `0` | `39`-step win verified | `39` | `3` | `28` |
| **a25** | PASS (`0` diags) | `0` / `0` | `38`-step win verified | `38` | `3` | `27` |

---

## 2. Opening Fairness Classification (`max_states = 15,000` bounded search per initial move)

| Level | Total Initial Legal Moves | `VIABLE` | `PROVEN_UNSOLVABLE` | `UNKNOWN` | Fairness Assessment |
|---|---:|---:|---:|---:|---|
| **a21** | `10` | `10` | `0` | `0` | All 10 opening moves remain solvable (`0` move-1 traps) |
| **a22** | `11` | `11` | `0` | `0` | All 11 opening moves remain solvable (`0` move-1 traps) |
| **a23** | `9` | `9` | `0` | `0` | All 9 opening moves remain solvable (`0` move-1 traps) |
| **a24** | `15` | `15` | `0` | `0` | All 15 opening moves remain solvable (`0` move-1 traps) |
| **a25** | `15` | `15` | `0` | `0` | All 15 opening moves remain solvable (`0` move-1 traps) |

No move was classified as `PROVEN_UNSOLVABLE` from a search timeout; every initial move in `a21`–`a25` produced a verified `SOLVED` witness.
