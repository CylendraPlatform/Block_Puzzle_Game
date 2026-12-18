# PT-06-B — Solver Reproducibility Report (WP-B1)

**Verdict:** PASS  
**Date:** 2026-12-18  
**Branch:** `feat/pt-06b-gameplay-acceptance`  
**Baseline Commit:** `8713e6b9e267d46b5937e00d7e15e470116cd818`

## 1. Objective & Gap Closed

PT-06-A-RV1 previously referenced a machine-specific absolute scratch path (`C:/Users/derma/.gemini/antigravity/brain/.../pt06a_rv1_equiv_traces.json`) for its Python-vs-`PuzzleEngine` equivalence trace. WP-B1 closes this gap by committing:

1. Deterministic three-color cyclic fixture: `test/fixtures/rv1_cyc3_equiv.json`
2. Repo-relative Python trace generator: `tools/generate_solver_equiv_traces.py`
3. Committed deterministic trace artifact: `test/fixtures/pt06a_rv1_equiv_traces.json`
4. Updated equivalence test: `test/test_pt06a_rv1_consistency.gd` (uses `res://test/fixtures/pt06a_rv1_equiv_traces.json` and verifies both `legal_count` and exact sorted `legal_actions` canonical strings at every step).

## 2. Environment & Determinism

| Item | Value |
|---|---|
| Python | `3.14.5` |
| Godot | `4.7.2.stable.official.ed1daf0bf` |
| OS | Windows 11 (PowerShell 5.1) |
| RNG / Seeds | Deterministic (no RNG; lexicographical/definition-ordered A*/BFS in `tools/level_factory.py`) |
| Trace Artifact SHA-256 | `8615c8b13b020adc92fae0eefe407a99835e33f700d881199bfbf5a07ff55fe1` |

## 3. Exact Reproduction Commands

From repository root (`D:\Block_Puzzle_Game_AG`):

```powershell
python tools/generate_solver_equiv_traces.py
```

Output:
```text
Wrote 3 traces to test/fixtures/pt06a_rv1_equiv_traces.json (sha256=8615c8b13b020adc92fae0eefe407a99835e33f700d881199bfbf5a07ff55fe1)
  a25: steps=16, init_legal=35
  a28: steps=24, init_legal=27
  rv1_cyc3_equiv: steps=4, init_legal=21
```

Godot equivalence + fairness suite (isolated `APPDATA`):

```powershell
D:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://test/test_pt06a_rv1_consistency.gd
```

## 4. Coverage Matrix

| Case | Steps | Init Legal Actions | Intermediate Pieces (`pos`, `active`, `revealed`) | Gates (`mode`, `counter_remaining`, `scheduled_color`) | Blockers (`active`) | Legal Actions Set Match | Final Win (`is_won`) |
|---|---:|---:|---|---|---|---|---|
| `a25` (`levels_v2/alpha30/a25.json`) | 16 | 35 | Verified every step | Verified every step (`color_schedule`, `unlock_when`) | N/A | Exact sorted set match | PASS |
| `a28` (`levels_v2/alpha30/a28.json`) | 24 | 27 | Verified every step (incl. hidden piece `p1` reveal) | Verified every step (`color_schedule`, `unlock_when`) | Verified every step | Exact sorted set match | PASS |
| `rv1_cyc3_equiv` (`test/fixtures/rv1_cyc3_equiv.json`) | 4 + 6-step wrap | 21 | Verified every step (incl. hidden piece `b1` reveal) | Verified 3-color cycle (`red -> green -> blue -> red -> ...`) | Verified `blk1` removal | Exact sorted set match | PASS |

## 5. Result

- `test_pt06a_rv1_consistency.gd`: **EXIT 0**, `0 failure(s)`, zero unexplained mismatches.
