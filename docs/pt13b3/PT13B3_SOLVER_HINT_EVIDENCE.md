# PT-13B3 Solver, Opening Fairness & Hint Evidence

**Godot Verification Script:** `tools/verify_pt13b3.gd` (`EXIT 0`, `1.11s`)  
**Updated Data:** `data/witnesses_alpha30.json` (`a11`–`a15`), `data/hints_alpha30.json` (`a11`–`a15`)

---

## 1. Godot `PuzzleEngine`, `LevelValidator`, `BoardSkin` & `HintService` Results

| Level | `LevelValidator.validate_v2` | `BoardSkin` (`bad_polygons` / `fallback_shapes`) | `PuzzleEngine` Replay | `HintService` States | Witness First Exit Step | Non-Exit Moves |
|---|---|---|---|---:|---:|---:|
| **a11** | PASS (`0` diags) | `0` / `0` | `17`-step win verified | `17` | `5` | `10` |
| **a12** | PASS (`0` diags) | `0` / `0` | `24`-step win verified | `24` | `4` | `17` |
| **a13** | PASS (`0` diags) | `0` / `0` | `25`-step win verified | `25` | `4` | `17` |
| **a14** | PASS (`0` diags) | `0` / `0` | `25`-step win verified | `25` | `4` | `17` |
| **a15** | PASS (`0` diags) | `0` / `0` | `35`-step win verified | `35` | `4` | `25` |

---

## 2. Opening Fairness Classification (`max_states = 15,000` bounded Python search per initial move, summarized in `PT13B3_METRICS.json`)

| Level | Total Initial Legal Moves | `VIABLE` | `PROVEN_UNSOLVABLE` | `UNKNOWN` | Fairness Assessment |
|---|---:|---:|---:|---:|---|
| **a11** | `11` | `11` | `0` | `0` | All 11 opening moves remain solvable (`0` move-1 traps) |
| **a12** | `14` | `14` | `0` | `0` | All 14 opening moves remain solvable (`0` move-1 traps) |
| **a13** | `15` | `15` | `0` | `0` | All 15 opening moves remain solvable (`0` move-1 traps) |
| **a14** | `15` | `15` | `0` | `0` | All 15 opening moves remain solvable (`0` move-1 traps) |
| **a15** | `17` | `17` | `0` | `0` | All 17 opening moves remain solvable (`0` move-1 traps) |
