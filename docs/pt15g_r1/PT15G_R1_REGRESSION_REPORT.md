# PT-15G-R1 Regression & Verification Report

**Branch:** `feat/pt-15g-r1-difficulty-redesign`  
**Baseline:** `8a5f092a489455f4fdb0194f81e15d0314f6a4f1` (`feat/pt-15g-levels-86-90`)  
**Godot Binary:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe`

## 1. Protected-File Integrity

- Baseline hashes recorded in `docs/pt15g_r1/PROTECTED_BASE_HASHES.txt` (`80` files covering `a01–a85` including `a78.json` and `a80.json`, `project.godot`, core engine/UI, and routing scripts).
- Verification result: `PROTECTED_HASHES_CHECKED=80 MISMATCHES=0`.

## 2. Verification & Bounded Regression Suites

| Command / Script | Timeout Bound | Status | Exit / Notes |
|---|---:|---|---|
| `godot --headless --path . --import` | — | **PASS** | `exit=0` |
| `godot --headless --path . --script res://tools/verify_pt15g.gd` | — | **PASS** | `exit=0`, regenerated `data/hints_pt15g.json` |
| `godot --headless --path . --script res://tools/verify_pt15g.gd -- --check` | — | **PASS** | `exit=0` |
| `godot --headless --path . --script res://tools/capture_pt15g.gd` | — | **PASS** | `exit=0`, 20 captures + `PT15G_R1_MECHANICS_SHEET.png` |
| `res://test/test_pt15g_campaign.gd` | `60000 ms` | **PASS** | `exit=0`; `SolverV2` 400-cap `UNKNOWN_CAP_REACHED` for `a86–a90` |
| `res://test/test_pt15f_campaign.gd` | `60000 ms` | **PASS** | `exit=0` |
| `res://test/test_pt15e_campaign.gd` | `60000 ms` | **PASS** | `exit=0` |
| `res://test/test_pt15d_r2_hidden_color.gd` | `45000 ms` | **PASS** | `exit=0` |
| `res://test/validate_all.gd` | `45000 ms` | **PASS** | `exit=0` (`validated 100 levels, 0 failure(s)`) |
| `res://test/test_rules.gd` | `30000 ms` | **PASS** | `exit=0` (`0 failure(s)`) |
| `res://test/test_services.gd` | `30000 ms` | **PASS** | `exit=0` (`0 failure(s)`) |
| `res://test/test_drag.gd` | `30000 ms` | **PASS** | `exit=0` |
| `res://test/test_pt15d_campaign.gd` | `60000 ms` | **INCOMPLETE** | `TIMEOUT 60000ms` |
| `res://test/test_classic_equivalence.gd` | `25000 ms` | **INCOMPLETE** | `TIMEOUT 25000ms` |

Full raw logs are preserved in `docs/pt15g_r1/PT15G_R1_TEST_RESULTS.log`.
