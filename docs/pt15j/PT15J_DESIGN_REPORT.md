# PT-15J Design Report — 100% Full-Board Occupancy (`a101–a105`, World 15)

**Branch:** `feat/pt-15j-levels-101-105`  
**Baseline:** `feat/pt-15i-levels-96-100` (`bbe7f313b3c45659855c20c4beb75ccff2adff86`)  
**Scope:** Levels `a101–a105` (World 15 — Obsidian Vault) only; `a01–a100` (`a78.json`, `a80.json`), `project.godot`, and production defaults (`gameplay/pt15j_review_enabled = false`) remain untouched (`175/175` protected hashes verified).

## 1. 100% Occupancy Proof & Verified Metrics

| Level | Name | Board / Voids | Initial Occupancy | Initial Pieces (Total w/ Spawns) | Axis-Locks | Hidden-Color | First Legal Action | Witness Steps | `SolverV2` (400-state cap) |
|---|---|---|---:|---:|---:|---:|---|---:|---|
| `a101` | Obsidian Gate | `8x8`, 6 voids | `58/58` (`100.0%`) | `25` (`29`) | `3` | `2` (`y10,y11`) | `exit:g1:g_green` | `63` | `UNKNOWN_CAP_REACHED` |
| `a102` | Twin Bastion | `8x8`, 7 voids | `57/57` (`100.0%`) | `25` (`30`) | `4` | `3` (`b9,b11,b12`) | `exit:r1:g_red` | `51` | `UNKNOWN_CAP_REACHED` |
| `a103` | Vault Nexus | `8x8`, 8 voids | `56/56` (`100.0%`) | `25` (`30`) | `4` | `3` (`r10,r11,r12`) | `exit:y1:g_yellow` | `46` | `UNKNOWN_CAP_REACHED` |
| `a104` | Prism Lock | `8x8`, 7 voids | `57/57` (`100.0%`) | `26` (`32`) | `5` | `3` (`g9,g10,g12`) | `exit:b1:g_blue` | `65` | `UNKNOWN_CAP_REACHED` |
| `a105` | Obsidian Apex | `8x8`, 8 voids | `56/56` (`100.0%`) | `24` (`30`) | `5` | `4` (`g11..g14`) | `exit:r1:g_red` | `50` | `UNKNOWN_CAP_REACHED` |

> **Solver Bounds:** `SolverV2.solve(def, start, 400)` returned `UNKNOWN_CAP_REACHED` (`UNKNOWN`) for all five levels (`docs/pt15j/PT15J_SOLVER_STATES.json`). `UNKNOWN` and witness length are NOT used as proof of difficulty. Full solvability and hint coverage are verified by `PuzzleEngine` witness replay (`tools/verify_pt15j.gd -- --check` and `test/test_pt15j_campaign.gd`).

## 2. Routing Dependencies & Visual Evidence

- **`a101` (Obsidian Gate):** `g1` (`v`) exits `g_green` (`bottom[2..4]`) to open lower staging around `[2,4]`; `sp1@(2,2)` and `sp2@(5,5)` (`q=2` each) inject `4` pieces across diagonal chambers while `y10, y11` reveal late.
- **`a102` (Twin Bastion):** `r1` (`v`) exits `g_red` (`top[2..4]`) to open the upper bastion; `4` vertical axis-locks (`r1..r4:v`), `sp1@(3,4)` (`q=3`) + `sp2@(5,2)` (`q=2`), and `3` hidden blue pieces (`b9, b11, b12`) sustain mid/endgame pressure.
- **`a103` (Vault Nexus):** `y1` (`h`) exits `g_yellow` (`left[1..3]`) in the 4-void nexus (`[2,1],[5,2],[1,5],[4,5]`); `4` axis-locks (`y1..y3:h, g1:v`), `sp1@(3,3)` (`q=3`) + `sp2@(5,4)` (`q=2`), and `3` hidden red pieces (`r10, r11, r12`) couple left-to-right routing.
- **`a104` (Prism Lock):** `b1` (`h`) exits `g_blue` (`right[2..4]`) with `2` initial exit choices; `5` axis-locks (`b1,b2:h, r1..r3:v`), `6` queued spawns across `sp1@(2,5)` and `sp2@(5,1)`, and `3` veiled green pieces (`g9, g10, g12`) keep staging tight.
- **`a105` (Obsidian Apex):** `r1` (`v`) exits `g_red` (`bottom[3..5]`) with `2` initial exit choices; `5` axis-locks (`r1..r3:v, b1,b2:h`), `6` queued spawns across `sp1@(3,2)` and `sp2@(4,4)`, and `4` veiled green pieces (`g11..g14`) close out World 15.
- **Captures:** `20` stage PNGs (`a101_start.png` .. `a105_stage3.png`) and `docs/pt15j/screenshots/PT15J_MECHANICS_SHEET.png` (`880x2378`), visually inspected.
