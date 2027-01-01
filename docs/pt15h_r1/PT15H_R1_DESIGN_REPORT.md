# PT-15H-R1 Design Report — 100% Full-Board Occupancy Redesign (`a91–a95`)

**Branch:** `feat/pt-15h-r1-full-board`  
**Baseline:** `feat/pt-15h-levels-91-95` (`c4fa36586827626f7bacdc747b1ea6f27ab3b07a`)  
**Scope:** Levels `a91–a95` (World 13 — Apex Gauntlet) only; `a01–a90` (`a78.json`, `a80.json`), `project.godot`, and production defaults (`gameplay/pt15h_review_enabled = false`) remain untouched (`166/166` protected hashes verified).

## 1. Engine Rule Confirmation & 100% Occupancy Proof

- **Engine Movement/Exit Rule (`scripts/core/puzzle_engine.gd`):** At 100% playable-cell occupancy (`occ == playable_cells`), `MOVE` actions have zero empty landing cells, while `EXIT` actions remain legal for any non-hidden piece already on the board boundary aligned with an open matching gate (`_walk` returns `boundary == true` from `origin`).
- **Validator & Engine Proof:** `test/test_pt15h_campaign.gd` (`exit=0`) and `tools/verify_pt15h.gd -- --check` (`exit=0`) verify that every level `a91–a95` has **exact 100% initial occupancy** (`occ_cells == playable_cells`) and passes `LevelValidator.validate_v2`, `BoardSkin.rebuild` (`bad=0, fallback=0`), `CampaignRules.check`, `HintService` coverage, and full `PuzzleEngine` witness replay.

| Level | Name | Board / Voids | Initial Occupancy | Initial Pieces (Total w/ Spawns) | First Legal Action | Witness Steps | `SolverV2` (400-state cap) |
|---|---|---|---:|---:|---|---:|---|
| `a91` | Split Gateways | `8x8`, 6 voids | `58/58` (`100.0%`) | `25` (`27`) | `exit:r1:g_red` | `43` | `UNKNOWN_CAP_REACHED` |
| `a92` | Twin Conduit | `8x8`, 7 voids | `57/57` (`100.0%`) | `24` (`28`) | `exit:y1:g_yellow` | `45` | `UNKNOWN_CAP_REACHED` |
| `a93` | Crossbar Vault | `8x8`, 8 voids | `56/56` (`100.0%`) | `23` (`25`) | `exit:b1:g_blue` | `44` | `UNKNOWN_CAP_REACHED` |
| `a94` | Cascade Lock | `8x8`, 7 voids | `57/57` (`100.0%`) | `25` (`29`) | `exit:g1:g_green` | `60` | `UNKNOWN_CAP_REACHED` |
| `a95` | Apex Labyrinth | `8x8`, 7 voids | `57/57` (`100.0%`) | `25` (`29`) | `exit:r2:g_red` | `49` | `UNKNOWN_CAP_REACHED` |

> **Solver Bounds:** `SolverV2.solve(def, start, 400)` returned `UNKNOWN_CAP_REACHED` (`UNKNOWN`) for all five levels (`docs/pt15h_r1/PT15H_R1_SOLVER_STATES.json`). `UNKNOWN` and witness length are NOT used as proof of difficulty.

## 2. Opening, Middle & Endgame Structure

- **`a91` — Split Gateways (`58/58`, `100%`):** Starts completely packed; `r1` (`h`) exits `g_red` (`left[1..3]`) to carve the initial pocket around `[3,2]`, unlocking neighbor slides for `r2` (`h`) and remaining red pieces. Uncovering `sp1@(2,4)` injects `2` queued pieces during midgame; `y9` stays hidden until yellow's endgame reveal.
- **`a92` — Twin Conduit (`57/57`, `100%`):** Starts completely packed; `y1` (`v`) exits `g_yellow` (`bottom[1..3]`) to open the lower-left conduit, allowing `y2` (`v`) and yellow peers to thread past `[2,3]` and `[3,5]`. `sp1@(1,2)` and `sp2@(6,4)` inject `4` queued pieces across both conduits while `r11` and `r12` reveal late.
- **`a93` — Crossbar Vault (`56/56`, `100%`):** Starts completely packed inside the 4-pillar vault (`[2,2],[5,2],[2,5],[5,5]`). `b1` (`v`) exits `g_blue` (`top[3..5]`) to open the upper vault, freeing vertical crossbar slides for `b2` (`v`) and `b3` (`v`). Central `sp1@(4,3)` (`q=2`) refills the crossbar mid-puzzle; `g8` and `g9` reveal for the right-gate endgame.
- **`a94` — Cascade Lock (`57/57`, `100%`):** Starts completely packed; `g1` (`h`) exits `g_green` (`right[2..4]`) to open the right L-corridor for `g2` (`h`) and `g3` (`h`). `sp1@(3,2)` (`q=2`) and `sp2@(2,5)` (`q=2`) feed `4` additional pieces into the corridors while `b6`, `b8`, and `b10` reveal for the final `bottom[3..5]` blue sequence.
- **`a95` — Apex Labyrinth (`57/57`, `100%`):** Starts completely packed with `2` initial exit choices (`r2` and peers at `g_red`, `bottom[1..3]`); `r1, r2, r3` (`v`) carve the lower-left pocket. `sp1@(3,3)` (`q=2`) and `sp2@(5,4)` (`q=2`) inject `4` pieces midgame, while `y7`, `y10`, and `y11` remain veiled until the late yellow extraction (`left[3..5]`).

## 3. Visual Captures

- Desktop decision-point captures (`tools/capture_pt15h.gd`, `exit=0`): 20 PNGs (`a91_start.png` .. `a95_stage3.png`) + `docs/pt15h_r1/screenshots/PT15H_R1_MECHANICS_SHEET.png` (`880x2378`), visually inspected.
