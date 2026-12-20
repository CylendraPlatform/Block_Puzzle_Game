# PT-12B6 — Solver & Hint Evidence (`a56`–`a60`)

---

## 1. Godot `PuzzleEngine` & `HintService` Verification

All 5 redesigned levels (`a56`–`a60`) and all 22 remaining PT-08 levels (`a34`–`a55`) passed `tools/verify_pt08_batch.gd` in Godot 4.7.2:

| Level | Witness Steps | Optimality Status | Hint States (`hints_pt08.json`) | `BoardSkin` Status | Godot Replay |
|---|---:|---|---:|---|---|
| `a56` | 46 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 46 | `bad=0, fallback=0` | **PASS** |
| `a57` | 56 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 56 | `bad=0, fallback=0` | **PASS** |
| `a58` | 62 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 62 | `bad=0, fallback=0` | **PASS** |
| `a59` | 65 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 65 | `bad=0, fallback=0` | **PASS** |
| `a60` | 49 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 49 | `bad=0, fallback=0` | **PASS** |

- `verify_pt08_batch DONE (27 levels)` exited `0`.
- `HintService.RULES_VERSION` matches `data/hints_pt08.json`.
