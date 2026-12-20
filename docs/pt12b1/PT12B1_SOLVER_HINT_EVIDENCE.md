# PT-12B1 — Solver & Hint Evidence (`a31`–`a35`)

---

## 1. Godot `PuzzleEngine` & `HintService` Replay Verification

Every redesigned level (`a31`–`a35`) was validated in the actual Godot 4.7.2 runtime:

| Level | Witness File | Witness Steps | Optimality Status | Hint States | `BoardSkin` Status | Godot Replay Result |
|---|---|---:|---|---:|---|---|
| `a31` | `data/witnesses_pt07.json` | 31 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 31 (`hints_pt07.json`) | `bad=0, fallback=0` | **PASS** (`test_pt07_levels.gd`) |
| `a32` | `data/witnesses_pt07.json` | 38 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 38 (`hints_pt07.json`) | `bad=0, fallback=0` | **PASS** (`test_pt07_levels.gd`) |
| `a33` | `data/witnesses_pt07.json` | 41 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 41 (`hints_pt07.json`) | `bad=0, fallback=0` | **PASS** (`test_pt07_levels.gd`) |
| `a34` | `data/witnesses_pt08.json` | 49 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 49 (`hints_pt08.json`) | `bad=0, fallback=0` | **PASS** (`verify_pt08_batch.gd`, `test_pt08_campaign.gd`) |
| `a35` | `data/witnesses_pt08.json` | 63 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 63 (`hints_pt08.json`) | `bad=0, fallback=0` | **PASS** (`verify_pt08_batch.gd`, `test_pt08_campaign.gd`) |

- All `a36`–`a60` entries in `data/witnesses_pt08.json` and `data/hints_pt08.json` were verified intact (`verify_pt08_batch DONE (27 levels)`).
- `HintService.RULES_VERSION` matches across `hints_pt07.json` and `hints_pt08.json`.
- `LevelValidator.validate_v2()` passed for all 5 levels.
