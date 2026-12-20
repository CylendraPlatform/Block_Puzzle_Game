# PT-12B4 — Solver & Hint Evidence (`a46`–`a50`)

---

## 1. Godot `PuzzleEngine` & `HintService` Verification

All 5 redesigned levels (`a46`–`a50`) and all 22 remaining PT-08 levels (`a34`–`a45`, `a51`–`a60`) passed `tools/verify_pt08_batch.gd` in Godot 4.7.2:

| Level | Witness Steps | Optimality Status | Hint States (`hints_pt08.json`) | `BoardSkin` Status | Godot Replay |
|---|---:|---|---:|---|---|
| `a46` | 45 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 45 | `bad=0, fallback=0` | **PASS** |
| `a47` | 55 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 55 | `bad=0, fallback=0` | **PASS** |
| `a48` | 57 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 57 | `bad=0, fallback=0` | **PASS** |
| `a49` | 43 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 43 | `bad=0, fallback=0` | **PASS** |
| `a50` | 55 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 55 | `bad=0, fallback=0` | **PASS** |

- `verify_pt08_batch DONE (27 levels)` exited `0`.
- `HintService.RULES_VERSION` matches `data/hints_pt08.json`.
