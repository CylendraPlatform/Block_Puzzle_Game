# PT-12B5 — Solver & Hint Evidence (`a51`–`a55`)

---

## 1. Godot `PuzzleEngine` & `HintService` Verification

All 5 redesigned levels (`a51`–`a55`) and all 22 remaining PT-08 levels (`a34`–`a50`, `a56`–`a60`) passed `tools/verify_pt08_batch.gd` in Godot 4.7.2:

| Level | Witness Steps | Optimality Status | Hint States (`hints_pt08.json`) | `BoardSkin` Status | Godot Replay |
|---|---:|---|---:|---|---|
| `a51` | 38 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 38 | `bad=0, fallback=0` | **PASS** |
| `a52` | 54 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 54 | `bad=0, fallback=0` | **PASS** |
| `a53` | 60 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 60 | `bad=0, fallback=0` | **PASS** |
| `a54` | 64 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 64 | `bad=0, fallback=0` | **PASS** |
| `a55` | 68 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 68 | `bad=0, fallback=0` | **PASS** |

- `verify_pt08_batch DONE (27 levels)` exited `0`.
- `HintService.RULES_VERSION` matches `data/hints_pt08.json`.
