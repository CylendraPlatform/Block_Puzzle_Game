# PT-15C Difficulty, Structural & Solver Report (a66–a70)

**Status:** Ready for Founder Playtesting (NOT approved; stop before a71+)  
**Branch:** `feat/pt-15c-sequential-campaign-66-70`  
**Base Commit:** `594fb0ad1ce07f6c2efd3dd1076710380013984d` (PT-15B-R1)  
**Campaign World:** `World 8 — Sequential Gates (66–70)` (`ch-08-sequential-gates`, gated behind `pt15c_review` / `gameplay/pt15c_review_enabled`)

## 1. Baseline (`a65`) vs PT-15C (`a66–a70`) Metrics

| Level | Board | Playable | Occ / Playable | Free | Pieces | Gate Order | Init Exits | Witness 1st Exit | Proven Min 1st Exit (BFS) | Opening Moves (`V / PU / UNK`) | Witness Steps (`Non-Exit`) |
|---|---|---:|---:|---:|---:|---|---:|---:|---:|---|---:|
| `a65` (baseline) | 8x8 | 56 | 35 (62.5%) | 21 | 16 | All 4 open at start | — | — | — | — | 54 (`38`) |
| `a66` | 7x7 | 43 | 35 (**81.4%**) | 8 | 14 | `red -> blue -> green -> yellow` | 0 | 6 | **5** (34 states) | `4 / 0 / 0` (4 total) | 45 (`31`) |
| `a67` | 7x7 | 43 | 35 (**81.4%**) | 8 | 15 | `blue -> red -> green -> yellow` | 0 | 6 | **4** (78 states) | `5 / 0 / 0` (5 total) | 55 (`40`) |
| `a68` | 8x8 | 58 | 48 (**82.8%**) | 10 | 18 | `green -> yellow -> red -> blue` | 0 | 21 | **4** (143 states) | `0 / 0 / 6` (6 total) | 287 (`269`) |
| `a69` | 8x8 | 58 | 47 (**81.0%**) | 11 | 18 | `yellow -> blue -> red -> green` | 0 | 18 | **4** (99 states) | `6 / 0 / 0` (6 total) | 193 (`175`) |
| `a70` | 8x8 | 58 | 47 (**81.0%**) | 11 | 18 | `red -> green -> yellow -> blue` | 0 | 7 | **> 5** (bound=5, 86 states) | `5 / 0 / 0` (5 total) | 48 (`30`) |

> **Honesty Note:** Occupancy (`81.0–82.8%`) and witness length (`45–287` steps; `a68`/`a69` use loop-compacted reverse witnesses because weighted A* hit its `20,000`-state bound) are structural indicators, not proof of human enjoyment. On `a68`, all 6 initial moves exceeded the `10,000`-state A* opening bound and are honestly classified `UNKNOWN` (never `PROVEN_UNSOLVABLE`).

## 2. Structural Uniqueness (Walls, Voids & Gate Topology)

- **`a66` (Vault Lock I):** `7x7`, corner voids `[[0,0],[6,0],[0,6],[6,6]]`, diagonal walls `[[2,2],[4,4]]`, 2-wide gates (`top/right/bottom/left 2..4`), `red -> blue -> green -> yellow`.
- **`a67` (Crossbeam Lock):** `7x7`, corner voids, mid-row crossbeam walls `[[1,3],[5,3]]`, `blue -> red -> green -> yellow`.
- **`a68` (Twin Chambers):** `8x8`, corner voids, diagonal walls `[[2,2],[5,5]]`, 3-wide gates (`2..5`), `green -> yellow -> red -> blue`.
- **`a69` (Staggered Bastion):** `8x8`, corner voids, anti-diagonal walls `[[2,5],[5,2]]`, 3-wide gates (`2..5`), `yellow -> blue -> red -> green`.
- **`a70` (Grand Sequencer):** `8x8`, corner voids, outer-corner guard walls `[[1,1],[6,6]]`, 3-wide gates (`2..5`), `red -> green -> yellow -> blue`.

## 3. Visual & Readability Evidence

- Before/after comparison: [PT15C_VISUAL_COMPARISON.png](screenshots/PT15C_VISUAL_COMPARISON.png) (`a65_start.png` vs `a66_start.png`..`a70_start.png`).
- Gate unlock progression captures (`<lid>_start.png`, `<lid>_stage1.png`, `<lid>_stage2.png`, `<lid>_stage3.png`) are stored in `docs/pt15c/screenshots/` for all 5 levels.

## 4. Protected Scope

- `43 / 43` protected baseline hashes (`a01–a65`, `project.godot`, prior witnesses/hints) verified unchanged (`bad=0`) in [PROTECTED_BASE_HASHES.txt](PROTECTED_BASE_HASHES.txt).
