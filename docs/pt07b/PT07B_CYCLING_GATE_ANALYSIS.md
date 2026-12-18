# PT-07B — Cycling Gate Strategic-Value Analysis

**Date:** 2026-12-19  
**Scope:** PT-07 baseline `a33` vs PT-07B redesigned `a31`–`a33`

## 1. Evaluation of PT-07 Baseline `a33` Cycling Gate

In PT-07 baseline `a33`, `g_right` used `color_schedule: ["red", "blue", "green"]`:
- **Wait/Parity Exploitation:** In `PuzzleEngine`, `color_schedule` advances on `move_number % schedule.size()`. A player with an aligned piece of the wrong phase could make trivial 1-cell back-and-forth moves (oscillating an unrelated piece without changing the spatial puzzle) to advance `move_number` until `g_right` matched `red`, `blue`, or `green`.
- **Multi-Color Escape:** Multiple differently colored pieces (`r1`, `r2`, `b1`, `g1`, `g2`) shared `g_right` purely by waiting for their turn in the cycle, reducing spatial gate-routing constraints.

## 2. PT-07B Decision

- **Replaced with Fixed-Color Gates:** All three redesigned levels (`a31`, `a32`, `a33`) use **100% fixed-color gates** (`0` cycling gates).
- **Engine Preservation:** `GateRules.is_color_switching()` and `PuzzleEngine` `color_schedule` remain fully intact and tested for existing Alpha-30 levels (`a25`, `a28`) and `rv1_cyc3_equiv`.
- **Result:** Zero levels in PT-07B rely on passive waiting or move-parity oscillation.
