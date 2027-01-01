# PT-15I Design Report — 100% Full-Board Occupancy (`a96–a100`, World 14)

**Branch:** `feat/pt-15i-levels-96-100`  
**Baseline:** `feat/pt-15h-r1-full-board` (`30abd00da81c1f20dec530fa4e5d04b52a8d5590`)  
**Scope:** Levels `a96–a100` (World 14 — Grand Apex) only; `a01–a95` (`a78.json`, `a80.json`), `project.godot`, and production defaults (`gameplay/pt15i_review_enabled = false`) remain untouched (`170/170` protected hashes verified).

## 1. 100% Occupancy Proof & Verified Metrics

| Level | Name | Board / Voids | Initial Occupancy | Initial Pieces (Total w/ Spawns) | Axis-Locks | Hidden-Color | First Legal Action | Witness Steps | `SolverV2` (400-state cap) |
|---|---|---|---:|---:|---:|---:|---|---:|---|
| `a96` | Gate Threshold | `8x8`, 6 voids | `58/58` (`100.0%`) | `25` (`28`) | `3` | `2` (`g9,g10`) | `exit:b1:g_blue` | `47` | `UNKNOWN_CAP_REACHED` |
| `a97` | Divided Spine | `8x8`, 7 voids | `57/57` (`100.0%`) | `25` (`29`) | `3` | `2` (`r10,r11`) | `exit:g2:g_green` | `54` | `UNKNOWN_CAP_REACHED` |
| `a98` | Crucible Ring | `8x8`, 8 voids | `56/56` (`100.0%`) | `25` (`29`) | `4` | `3` (`y9,y10,y11`) | `exit:r1:g_red` | `60` | `UNKNOWN_CAP_REACHED` |
| `a99` | Shifting Locks | `8x8`, 7 voids | `57/57` (`100.0%`) | `24` (`29`) | `4` | `3` (`b9,b10,b13`) | `exit:y1:g_yellow` | `51` | `UNKNOWN_CAP_REACHED` |
| `a100` | Grand Finale | `8x8`, 8 voids | `56/56` (`100.0%`) | `25` (`31`) | `5` | `3` (`y11,y12,y13`) | `exit:b1:g_blue` | `60` | `UNKNOWN_CAP_REACHED` |

> **Solver Bounds:** `SolverV2.solve(def, start, 400)` returned `UNKNOWN_CAP_REACHED` (`UNKNOWN`) for all five levels (`docs/pt15i/PT15I_SOLVER_STATES.json`). `UNKNOWN` and witness length are NOT used as proof of difficulty. Full solvability and hint coverage are verified by `PuzzleEngine` witness replay (`tools/verify_pt15i.gd -- --check` and `test/test_pt15i_campaign.gd`).

## 2. Routing Dependencies & Visual Evidence

- **`a96` (Gate Threshold):** `b1` (`h`) exits `g_blue` (`right[1..3]`) to carve upper-right space around `[5,4]`; `b2, b3` (`h`) follow while `sp1@(3,4)` (`q=3`) refills the central corridor for red/yellow/green cross-traffic.
- **`a97` (Divided Spine):** `g2` (`v`) exits `g_green` (`top[1..3]`) with `2` initial exit options; `sp1@(1,3)` and `sp2@(6,2)` (`q=2` each) feed opposite sides of the 3-void spine (`[3,2],[3,4],[4,5]`), while `r10, r11` reveal late.
- **`a98` (Crucible Ring):** `r1` (`h`) exits `g_red` (`left[2..4]`) inside the 4-pillar ring (`[2,2],[5,2],[2,5],[5,5]`); `4` axis-locks (`r1:h, r3:h, g1:v, g3:v`) and core spawners (`sp1@(3,3), sp2@(4,4)`) couple outer-ring and core staging, with `3` veiled yellow pieces (`y9, y10, y11`).
- **`a99` (Shifting Locks):** `y1` (`h`) exits `g_yellow` (`right[3..5]`) to open the lower-right L-chamber; `sp1@(2,4)` (`q=3`) and `sp2@(6,2)` (`q=2`) inject `5` queued pieces across `4` axis-locks (`y1:h, y2:h, r1:v, r2:v`) and `3` hidden blue pieces (`b9, b10, b13`).
- **`a100` (Grand Finale):** `b1` (`v`) exits `g_blue` (`bottom[2..4]`) to carve the lower pocket; `5` axis-locks (`b1:v, b3:v, b4:v, r2:h, r3:h`), `2` 3-piece spawners (`sp1@(3,3), sp2@(4,5)`, `6` queued pieces), and `3` veiled yellow pieces (`y11, y12, y13`) sustain complexity through the 100th-level finale.
- **Captures:** `20` stage PNGs (`a96_start.png` .. `a100_stage3.png`) and `docs/pt15i/screenshots/PT15I_MECHANICS_SHEET.png` (`880x2378`), visually inspected.
