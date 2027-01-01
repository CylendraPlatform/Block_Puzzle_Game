# PT-15H Design Report — Levels `a91–a95` (World 13 — Apex Gauntlet)

**Branch:** `feat/pt-15h-levels-91-95`  
**Baseline:** `feat/pt-15g-r1-difficulty-redesign` (`80566e131aa024631b36e281ae27d2325bb88c0f`)  
**Scope:** Levels `a91–a95` only; `a01–a90` (`a78.json`, `a80.json`), `project.godot`, and production defaults (`gameplay/pt15h_review_enabled = false`) remain untouched (`165/165` non-routing protected hashes verified).

## 1. Occupancy Definition & Verified Metrics

- **Playable cells:** `board.cols * board.rows - board.voids.size() - board.walls.size()`.
- **Initial occupancy:** `(sum of initial piece cell counts) / playable_cells`.
- **Total pieces:** `initial_pieces + sum(spawner.queue.size())`.

| Level | Name | Board / Voids | Initial Occupancy | Initial Pieces (Total w/ Spawns) | Initial Exits | First Exit Step (Witness) | Witness Steps | `SolverV2` (400-state cap) |
|---|---|---|---:|---:|---:|---:|---:|---|
| `a91` | Split Gateways | `8x8`, 6 voids | `32/58` (`55.2%`) | `16` (`18`) | `0` | `3` | `60` | `UNKNOWN_CAP_REACHED` |
| `a92` | Twin Conduit | `8x8`, 7 voids | `28/57` (`49.1%`) | `14` (`18`) | `0` | `10` | `70` | `UNKNOWN_CAP_REACHED` |
| `a93` | Crossbar Vault | `8x8`, 8 voids | `30/56` (`53.6%`) | `15` (`18`) | `0` | `8` | `59` | `UNKNOWN_CAP_REACHED` |
| `a94` | Cascade Lock | `8x8`, 7 voids | `26/57` (`45.6%`) | `13` (`18`) | `0` | `2` | `53` | `UNKNOWN_CAP_REACHED` |
| `a95` | Apex Labyrinth | `8x8`, 7 voids | `28/57` (`49.1%`) | `14` (`18`) | `0` | `7` | `66` | `UNKNOWN_CAP_REACHED` |

> **Solver Bounds:** `SolverV2.solve(def, start, 400)` returned `UNKNOWN_CAP_REACHED` for all five levels (`docs/pt15h/PT15H_SOLVER_STATES.json`). Per governance, `UNKNOWN_CAP_REACHED` is strictly `UNKNOWN` and is NOT treated as proof of difficulty or unsolvability. Full solvability is established by complete `PuzzleEngine` witness replay (`tools/verify_pt15h.gd -- --check` and `test/test_pt15h_campaign.gd`).

## 2. Per-Level Dependency & Decision Structure

- **`a91` — Split Gateways:** `1` spawner (`sp1@(2,4)`, q=2), `2` axis-locks (`g1:h`, `g2:h`), `1` hidden-color piece (`g1`, reveals at red completion). Requires clearing `g_red` (`left[1..3]`) in `3` opening setup moves while staging `g1:h`/`g2:h` clear of `sp1` spawns.
- **`a92` — Twin Conduit:** `2` spawners (`sp1@(1,2)` q=2, `sp2@(6,4)` q=2), `2` axis-locks (`b1:h`, `b3:h`), `2` hidden-color pieces (`b1`, `g1`). Requires `10` setup moves before the first yellow exit through `bottom[1..3]`, followed by dual-conduit staging as `sp1`/`sp2` inject `4` additional pieces.
- **`a93` — Crossbar Vault:** `8` voids (symmetric 4-pillar vault), `1` central spawner (`sp1@(4,3)` q=3), `3` axis-locks (`g1:h`, `r2:v`, `r4:v`), `2` hidden-color pieces (`y1`, `g1`). Requires `8` opening moves before the first blue exit (`top[3..5]`), with `r2:v`/`r4:v` constraining vertical crossbar staging.
- **`a94` — Cascade Lock:** `2` spawners (`sp1@(3,2)` q=3, `sp2@(2,5)` q=2), `4` axis-locks (`g1:h`, `b1:v`, `g3:h`, `y3:h`), `3` hidden-color pieces (`y1`, `r1`, `y2`). Combines `5` queued spawns with `3` staggered reveals across L-corridors.
- **`a95` — Apex Labyrinth:** `2` spawners (`sp1@(3,3)` q=2, `sp2@(5,4)` q=2), `1` axis-lock (`b3:h`), `3` hidden-color pieces (`g1`, `b1`, `g2`). Requires `7` opening moves before the first red exit (`bottom[1..3]`), with `3` progressive reveals keeping the middle and endgame active.

## 3. Capture & Visual Evidence

- Desktop decision-point captures (`tools/capture_pt15h.gd`, `exit=0`): 20 PNGs (`a91_start.png` .. `a95_stage3.png`) + `docs/pt15h/screenshots/PT15H_MECHANICS_SHEET.png` (`880x2378`), visually inspected.
