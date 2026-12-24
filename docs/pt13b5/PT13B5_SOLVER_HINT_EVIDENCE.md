# PT-13B5 Solver, Opening Fairness & Hint Evidence

**Non-Writing Godot Verification:** `tools/verify_pt13b5.gd -- --check` (`EXIT 0`, `1.08s`)  
**Updated Data:** `data/witnesses_alpha30.json` (`a01`–`a05`), `data/hints_alpha30.json` (`a01`–`a05`)

---

## 1. Godot `PuzzleEngine`, `LevelValidator`, `BoardSkin` & `HintService` Results

| Level | `LevelValidator.validate_v2` | `BoardSkin` (`bad_polygons` / `fallback_shapes`) | `PuzzleEngine` Replay | `HintService` States (`--check` verified) | Witness 1st Exit Step | Non-Exit Moves |
|---|---|---|---|---:|---:|---:|
| **a01** | PASS (`0` diags) | `0` / `0` | `2`-step win verified | `2` | `1` | `0` |
| **a02** | PASS (`0` diags) | `0` / `0` | `4`-step win verified | `4` | `1` | `1` |
| **a03** | PASS (`0` diags) | `0` / `0` | `8`-step win verified | `8` | `2` | `4` |
| **a04** | PASS (`0` diags) | `0` / `0` | `9`-step win verified | `9` | `3` | `5` |
| **a05** | PASS (`0` diags) | `0` / `0` | `11`-step win verified | `11` | `2` | `6` |

---

## 2. Opening Fairness Classification (`max_states = 15,000` bounded Python search per initial move, summarized in `PT13B5_METRICS.json`)

| Level | Total Initial Legal Moves | `VIABLE` | `PROVEN_UNSOLVABLE` | `UNKNOWN` | Fairness Assessment |
|---|---:|---:|---:|---:|---|
| **a01** | `9` | `9` | `0` | `0` | All 9 opening moves remain solvable (`0` move-1 traps) |
| **a02** | `10` | `10` | `0` | `0` | All 10 opening moves remain solvable (`0` move-1 traps) |
| **a03** | `14` | `14` | `0` | `0` | All 14 opening moves remain solvable (`0` move-1 traps) |
| **a04** | `10` | `10` | `0` | `0` | All 10 opening moves remain solvable (`0` move-1 traps) |
| **a05** | `13` | `13` | `0` | `0` | All 13 opening moves remain solvable (`0` move-1 traps) |
