# PT-07B — Solver & Hint Evidence

**Date:** 2026-12-19  
**Test Script:** `test/test_pt07_levels.gd`  
**Witnesses:** `data/witnesses_pt07.json`  
**Hints:** `data/hints_pt07.json` (`rules_version = HintService.RULES_VERSION`)

## 1. Godot Runtime Verification

| Level | `LevelValidator` | Witness Steps | `PuzzleEngine.is_won` | `HintService` Ready States | Void Rejection | `BoardSkin` (`bad` / `fallback`) |
|---|---|---:|---|---|---|---:|
| `a31` Stepped Alcove | PASS (0 diags) | 29 | **PASS** | 29 / 29 (`READY`) | PASS (`[4, 0]` rejected) | `0 / 0` |
| `a32` Twin Chambers | PASS (0 diags) | 34 | **PASS** | 34 / 34 (`READY`) | PASS (`[3, 0]` rejected) | `0 / 0` |
| `a33` Observatory Cross | PASS (0 diags) | 48 | **PASS** | 48 / 48 (`READY`) | PASS (`[0, 0]` rejected) | `0 / 0` |

## 2. Progression, Economy & Route Isolation

- `pt07_proto_enabled=false`: `CampaignCatalog.build_commercial()` returns **30** Alpha-30 levels.
- `pt07_proto_enabled=true`: `CampaignCatalog.build_commercial()` returns **33** levels (`a33` has soft `move_budget=56, hard_fail=false`).
- Isolated `ProgressStore` & `EconomyStore` tests confirm `a31`–`a33` save stars, credit first-clear coins, and reject duplicate replay rewards (`0` delta).
