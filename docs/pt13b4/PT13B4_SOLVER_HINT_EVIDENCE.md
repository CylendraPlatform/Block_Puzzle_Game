# PT-13B4 Solver, Opening Fairness & Hint Evidence

**Non-Writing Godot Verification:** `tools/verify_pt13b4.gd -- --check` (`EXIT 0`, `1.15s`)  
**Updated Data:** `data/witnesses_alpha30.json` (`a16`–`a20`), `data/hints_alpha30.json` (`a16`–`a20`)

---

## 1. Godot `PuzzleEngine`, `LevelValidator`, `BoardSkin` & `HintService` Results

| Level | `LevelValidator.validate_v2` | `BoardSkin` (`bad_polygons` / `fallback_shapes`) | `PuzzleEngine` Replay | `HintService` States (`--check` verified) | Witness 1st Exit Step | Non-Exit Moves |
|---|---|---|---|---:|---:|---:|
| **a16** | PASS (`0` diags) | `0` / `0` | `29`-step win verified | `29` | `3` | `20` |
| **a17** | PASS (`0` diags) | `0` / `0` | `32`-step win verified | `32` | `6` | `23` |
| **a18** | PASS (`0` diags) | `0` / `0` | `28`-step win verified | `28` | `5` | `18` |
| **a19** | PASS (`0` diags) | `0` / `0` | `14`-step win verified | `14` | `2` | `8` |
| **a20** | PASS (`0` diags) | `0` / `0` | `29`-step win verified | `29` | `4` | `21` |

---

## 2. Opening Fairness Classification (`max_states = 15,000` bounded Python search per initial move, summarized in `PT13B4_METRICS.json`)

| Level | Total Initial Legal Moves | `VIABLE` | `PROVEN_UNSOLVABLE` | `UNKNOWN` | Fairness Assessment |
|---|---:|---:|---:|---:|---|
| **a16** | `10` | `10` | `0` | `0` | All 10 opening moves remain solvable (`0` move-1 traps) |
| **a17** | `7` | `7` | `0` | `0` | All 7 opening moves remain solvable (`0` move-1 traps) |
| **a18** | `13` | `13` | `0` | `0` | All 13 opening moves remain solvable (`0` move-1 traps) |
| **a19** | `9` | `9` | `0` | `0` | All 9 opening moves remain solvable (`0` move-1 traps) |
| **a20** | `14` | `14` | `0` | `0` | All 14 opening moves remain solvable (`0` move-1 traps) |
