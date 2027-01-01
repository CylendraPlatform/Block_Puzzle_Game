# PT-15H-R1 Regression & Verification Report

**Branch:** `feat/pt-15h-r1-full-board`  
**Baseline:** `c4fa36586827626f7bacdc747b1ea6f27ab3b07a` (`feat/pt-15h-levels-91-95`)  
**Godot Binary:** `D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe`

## 1. Protected-File Integrity

- Baseline hashes recorded in `docs/pt15h_r1/PROTECTED_BASE_HASHES.txt` (`166` files covering `a01–a90`, `a78.json`, `a80.json`, `project.godot`, and core engine/catalog/hint scripts).
- Verification result: `PROTECTED_CHECKED=166 MISMATCHES=0`.
- `a78.json` SHA-256: `6D905E483A40C9F404B5AAFAB412F858C409B79E69DFDECF24AEE37DA95B7040` (unchanged).
- `a80.json` SHA-256: `968B4A196AAA1902C141348E28E10DF20882E6C26628BF259D30FD94F006D49C` (unchanged).

## 2. Verification & Bounded Regression Suites

| Command / Script | Timeout Bound | Status | Exit / Notes |
|---|---:|---|---|
| `godot --headless --import` | — | **PASS** | `exit=0` |
| `godot --headless --path . --script res://tools/verify_pt15h.gd` | — | **PASS** | `exit=0`, regenerated `data/hints_pt15h.json` |
| `godot --headless --path . --script res://tools/verify_pt15h.gd -- --check` | — | **PASS** | `exit=0` |
| `godot --path . --script res://tools/capture_pt15h.gd` | `60000 ms` | **PASS** | `exit=0`, 20 captures + `PT15H_R1_MECHANICS_SHEET.png` |
| `res://test/test_pt15h_campaign.gd` | `60000 ms` | **PASS** | `exit=0`; asserts 100% occupancy (`occ == playable`) on `a91–a95`; `SolverV2` 400-cap `UNKNOWN_CAP_REACHED` |
| `res://test/test_pt15g_campaign.gd` | `60000 ms` | **PASS** | `exit=0` |
| `res://test/test_pt15f_campaign.gd` | `60000 ms` | **PASS** | `exit=0` |
| `res://test/test_pt15e_campaign.gd` | `60000 ms` | **PASS** | `exit=0` |
| `res://test/test_pt15d_r2_hidden_color.gd` | `45000 ms` | **PASS** | `exit=0` |
| `res://test/validate_all.gd` | `45000 ms` | **PASS** | `exit=0` (`validated 100 levels, 0 failure(s)`) |
| `res://test/test_rules.gd` | `30000 ms` | **PASS** | `exit=0` |
| `res://test/test_services.gd` | `30000 ms` | **PASS** | `exit=0` |
| `res://test/test_drag.gd` | `30000 ms` | **PASS** | `exit=0` |
| `res://test/test_pt15d_campaign.gd` | `60000 ms` | **PASS** | `exit=0` |
| `res://test/test_classic_equivalence.gd` | `25000 ms` | **INCOMPLETE** | `TIMEOUT 25000ms` |

Full raw logs are preserved in `docs/pt15h_r1/PT15H_R1_TEST_RESULTS.log`.
