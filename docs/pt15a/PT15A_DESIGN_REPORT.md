# PT-15A Advanced Campaign Difficulty Pilot — Design Report (`a61`–`a65`)

**Branch:** `feat/pt-15a-advanced-pilot-a61-a65`  
**Baseline:** `000e505ae7a13890c3833466111e1c2280b5fb27` (`feat/pt-14b-remaining-board-layouts`)  
**Scope:** Five-level advanced pilot (`a61`–`a65`) in World 7 (`ch-07-advanced-pilot`, `World 7 — Advanced Pilot (61–65)`), preserving `a01`–`a60`, `project.godot` defaults, save/economy schemas, and release signing.

## 1. Pilot Level Architecture & Structural Uniqueness

| Level | Name | Board | Voids | Playable | Occ | Free | Pieces | Gates & Mechanics |
|---|---|---|---:|---:|---:|---:|---:|---|
| `a61` | Iron Threshold | `7x7` | 6 (`4 corners + [2,3],[4,3]`) | 43 | 0.651 | 15 | 13 | 4 fixed (`T2..4:red, B3..5:blue, L1..3:yellow, R4..6:green`) |
| `a62` | Crosswind Vault | `7x8` | 6 (`4 corners + [2,2],[4,5]`) | 50 | 0.660 | 17 | 14 | 4 fixed (`T3..5:red, L5..7:yellow, R1..3:green, B2..4:blue`) |
| `a63` | Bastion Relay | `8x7` | 6 (`4 corners + [2,3],[5,3]`) | 50 | 0.560 | 22 | 14 | 3 fixed + 1 counter-1 locked (`R3..5:green` unlocked by `r1` exit) |
| `a64` | Sunken Crucible | `8x8` | 7 (`4 corners + [2,2],[5,5],[3,4]`) | 57 | 0.561 | 25 | 15 | 4 fixed (`T4..6:red, B2..4:blue, L3..5:yellow, R3..5:green`) |
| `a65` | Crown Citadel | `8x8` | 8 (`4 corners + [1,2],[6,2],[3,5],[4,5]`) | 56 | 0.625 | 21 | 16 | 4 fixed (`T1..3:red, T5..7:yellow, B3..5:blue, R2..4:green`), `move_budget: 76` |

## 2. Campaign Integration & Preserved Contracts
- **`CampaignCatalog` (`scripts/core/campaign_catalog.gd`):** Appends `ch-07-advanced-pilot` (`a61`–`a65`) only when `gameplay/pt15a_pilot_enabled` or `OS.has_feature("pt15a_pilot")` is active. Without that flag, `a01`–`a60` remains 6 worlds / 60 levels.
- **`CampaignMap` (`scripts/ui/campaign_map.gd`):** Added `"Advanced Pilot"` to `WORLD_NAMES`; World 7 remains locked until `a60` is completed (`test_pt15a_pilot.gd`).
- **`HintService` (`scripts/game/game_screen.gd`):** Loads `res://data/hints_pt15a.json` alongside `hints_pt07.json` / `hints_pt08.json`.
- **Uniqueness:** `EXACT_UNIQUENESS_a31_a65` confirms all `35` levels `a31`–`a65` have distinct `(cols, rows, voids, walls, gates)` signatures.
