# PT-13B2 Solver, Opening Fairness & Hint Evidence

**Godot Verification Script:** `tools/verify_pt13b2.gd` (`EXIT 0`, `1.42s`)  
**Updated Data:** `data/witnesses_alpha30.json` (`a26`–`a30`), `data/hints_alpha30.json` (`a26`–`a30`)

---

## 1. Godot `PuzzleEngine`, `LevelValidator`, `BoardSkin` & `HintService` Results

| Level | `LevelValidator.validate_v2` | `BoardSkin` (`bad_polygons` / `fallback_shapes`) | `PuzzleEngine` Replay | `HintService` States | First Exit Step | Non-Exit Moves |
|---|---|---|---|---:|---:|---:|
| **a26** | PASS (`0` diags) | `0` / `0` | `37`-step win verified | `37` | `4` | `26` |
| **a27** | PASS (`0` diags) | `0` / `0` | `37`-step win verified | `37` | `5` | `26` |
| **a28** | PASS (`0` diags) | `0` / `0` | `34`-step win verified | `34` | `11` | `24` |
| **a29** | PASS (`0` diags) | `0` / `0` | `39`-step win verified | `39` | `6` | `27` |
| **a30** | PASS (`0` diags) | `0` / `0` | `36`-step win verified | `36` | `7` | `25` |

---

## 2. Opening Fairness Classification (`max_states = 15,000` bounded Python search per initial move, summarized in `PT13B2_METRICS.json`)

| Level | Total Initial Legal Moves | `VIABLE` | `PROVEN_UNSOLVABLE` | `UNKNOWN` | Fairness Assessment |
|---|---:|---:|---:|---:|---|
| **a26** | `9` | `9` | `0` | `0` | All 9 opening moves remain solvable (`0` move-1 traps) |
| **a27** | `15` | `11` | `0` | `4` | 11 verified viable openings; 4 unresolved within `15,000` states (classified `UNKNOWN`, not `PROVEN_UNSOLVABLE`) |
| **a28** | `7` | `7` | `0` | `0` | All 7 opening moves remain solvable (`11` steps to first exit) |
| **a29** | `8` | `8` | `0` | `0` | All 8 opening moves remain solvable |
| **a30** | `5` | `5` | `0` | `0` | All 5 opening moves remain solvable |
