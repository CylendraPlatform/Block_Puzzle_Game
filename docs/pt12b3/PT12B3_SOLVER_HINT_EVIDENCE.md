# PT-12B3 — Solver & Hint Evidence (`a41`–`a45`)

---

## 1. Godot `PuzzleEngine` & `HintService` Verification

All 5 redesigned levels (`a41`–`a45`) and all 22 remaining PT-08 levels (`a34`–`a40`, `a46`–`a60`) passed `tools/verify_pt08_batch.gd` in Godot 4.7.2:

| Level | Witness Steps | Optimality Status | Hint States (`hints_pt08.json`) | `BoardSkin` Status | Godot Replay |
|---|---:|---|---:|---|---|
| `a41` | 51 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 51 | `bad=0, fallback=0` | **PASS** |
| `a42` | 53 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 53 | `bad=0, fallback=0` | **PASS** |
| `a43` | 57 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 57 | `bad=0, fallback=0` | **PASS** |
| `a44` | 57 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 57 | `bad=0, fallback=0` | **PASS** |
| `a45` | 68 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 68 | `bad=0, fallback=0` | **PASS** |

- `verify_pt08_batch DONE (27 levels)` exited `0`.
- `HintService.RULES_VERSION` matches `data/hints_pt08.json`.
