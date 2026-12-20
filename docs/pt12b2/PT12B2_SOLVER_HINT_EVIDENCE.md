# PT-12B2 — Solver & Hint Evidence (`a36`–`a40`)

---

## 1. Godot `PuzzleEngine` & `HintService` Verification

All 5 redesigned levels (`a36`–`a40`) and all 22 untouched PT-08 levels (`a34`–`a35`, `a41`–`a60`) passed `tools/verify_pt08_batch.gd` in Godot 4.7.2:

| Level | Witness File | Witness Steps | Optimality Status | Hint States | `BoardSkin` Status | Godot Replay Result |
|---|---|---:|---|---:|---|---|
| `a36` | `data/witnesses_pt08.json` | 56 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 56 (`hints_pt08.json`) | `bad=0, fallback=0` | **PASS** (`verify_pt08_batch.gd`, `test_pt08_campaign.gd`) |
| `a37` | `data/witnesses_pt08.json` | 48 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 48 (`hints_pt08.json`) | `bad=0, fallback=0` | **PASS** (`verify_pt08_batch.gd`, `test_pt08_campaign.gd`) |
| `a38` | `data/witnesses_pt08.json` | 53 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 53 (`hints_pt08.json`) | `bad=0, fallback=0` | **PASS** (`verify_pt08_batch.gd`, `test_pt08_campaign.gd`) |
| `a39` | `data/witnesses_pt08.json` | 61 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 61 (`hints_pt08.json`) | `bad=0, fallback=0` | **PASS** (`verify_pt08_batch.gd`, `test_pt08_campaign.gd`) |
| `a40` | `data/witnesses_pt08.json` | 50 | `BOUNDED_WITNESS_OPTIMALITY_UNKNOWN` | 50 (`hints_pt08.json`) | `bad=0, fallback=0` | **PASS** (`verify_pt08_batch.gd`, `test_pt08_campaign.gd`) |

- `verify_pt08_batch DONE (27 levels)` exited `0`.
- `HintService.RULES_VERSION` matches `data/hints_pt08.json`.
- Search limitation: witnesses were produced by bounded weighted A* (`weight=5.0`, `max_states=22000–30000`) and are not proven globally minimal (`BOUNDED_WITNESS_OPTIMALITY_UNKNOWN`).
