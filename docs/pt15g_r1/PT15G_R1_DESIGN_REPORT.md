# PT-15G-R1 Design Report — Strategic Redesign of Levels `a86–a90`

**Branch:** `feat/pt-15g-r1-difficulty-redesign`  
**Baseline:** `feat/pt-15g-levels-86-90` (`8a5f092a489455f4fdb0194f81e15d0314f6a4f1`)  
**Scope:** Levels `a86–a90` (World 12 — Mastery Gauntlet) only; `a01–a85` (`a78.json`, `a80.json`), `project.godot`, and production defaults remain untouched (`80/80` protected file hashes verified).

## 1. Occupancy Definition & Summary Metrics

- **Playable cells:** `board.cols * board.rows - board.voids.size() - board.walls.size()` (58 playable cells on each `8x8` board with 6 interior/corner voids).
- **Initial occupancy:** `(sum of initial piece cell counts) / playable_cells`.

| Level | Name | Board / Voids | Initial Occupancy | Initial Pieces (Total w/ Spawns) | Initial Exits | First Exit Step (Witness) | Witness Steps | `SolverV2` (400-state cap) |
|---|---|---|---:|---:|---:|---:|---:|---|
| `a86` | Gate Matrix | `8x8`, 6 voids | `41/58` (`70.7%`) | `20` (`20`) | `0` | `3` | `54` | `UNKNOWN_CAP_REACHED` |
| `a87` | Deep Conduit | `8x8`, 6 voids | `40/58` (`69.0%`) | `19` (`24`) | `0` | `8` | `55` | `UNKNOWN_CAP_REACHED` |
| `a88` | Veiled Locks | `8x8`, 6 voids | `41/58` (`70.7%`) | `20` (`20`) | `0` | `6` | `48` | `UNKNOWN_CAP_REACHED` |
| `a89` | Crossflow Forge | `8x8`, 6 voids | `41/58` (`70.7%`) | `20` (`23`) | `0` | `5` | `66` | `UNKNOWN_CAP_REACHED` |
| `a90` | Grand Crucible | `8x8`, 6 voids | `41/58` (`70.7%`) | `20` (`24`) | `0` | `4` | `63` | `UNKNOWN_CAP_REACHED` |

> **Note on Solver Bounds:** `SolverV2.solve(def, start, 400)` returned `UNKNOWN_CAP_REACHED` (`explored=0` reported at cap) for all five levels. Per governance, `UNKNOWN_CAP_REACHED` is strictly `UNKNOWN` and is NOT used as proof of difficulty or unsolvability. Full solvability is established by complete `PuzzleEngine` witness replay (`test/test_pt15g_campaign.gd` and `tools/verify_pt15g.gd -- --check`).

## 2. Per-Level Strategic Design & Decision Points

### `a86` — Gate Matrix
- **Gate Layout & Sequential Unlocks:** `g_green` (`left[3..5]`, open) → `g_yellow` (`right[2..4]`, unlocks at `5` green exits) → `g_red` (`top[1..3]`, unlocks at `5` yellow exits) → `g_blue` (`bottom[3..5]`, unlocks at `5` red exits).
- **Mechanics:** Vertical-only piece `b4` (`axis="v"`, blue), no spawners, no hidden-color pieces.
- **Opening / Middle / Endgame Decisions:**
  - *Opening (`0` initial exits, first exit at step `3`):* `r1` blocks `g3`'s downward slide to `g_green`; the player must first shift `r1` down (`0,5`) before `g3` can reach the left gate.
  - *Middle:* Clearing green unlocks `g_yellow` on the right, forcing yellow pieces to thread past central red/blue blockers while `b4`'s vertical-only constraint limits horizontal staging in the lower half.
  - *Endgame:* Red exits through `top[1..3]` unlock `g_blue` at `bottom[3..5]`, requiring vertical alignment around void `[5,5]` and `[2,2]`.

### `a87` — Deep Conduit
- **Gate Layout & Sequential Unlocks:** `g_blue` (`left[1..3]`, open) → `g_red` (`top[4..6]`, unlocks at `5` blue exits) → `g_yellow` (`bottom[1..3]`, unlocks at `6` red exits) → `g_green` (`right[4..6]`, unlocks at `6` yellow exits).
- **Mechanics:** Axis-locked `r2` (`v`) and `g1` (`h`); two floor spawners: `sp1@(2,2)` (queue `3`, starts covered by `b1`) and `sp2@(5,3)` (queue `2`).
- **Opening / Middle / Endgame Decisions:**
  - *Opening (`0` initial exits, first exit at step `8`):* `b1` sits over `sp1@(2,2)`; moving `b1` triggers `sp1`'s first queued piece while opening access toward `g_blue`. Because `8` setup moves precede the first exit, premature staging near `(2,2)` or `(5,3)` blocks portal spawns.
  - *Middle:* As `sp1` (3 queued) and `sp2` (2 queued) inject `5` additional pieces into the `8x8` conduit, `r2` (`v`) and `g1` (`h`) restrict lane swaps around voids `[4,1]` and `[3,6]`.
  - *Endgame:* Completing `6` red exits opens `g_yellow` (`bottom[1..3]`), and `6` yellow exits open `g_green` (`right[4..6]`), keeping late-stage routing tight.

### `a88` — Veiled Locks
- **Gate Layout & Sequential Unlocks:** `g_red` (`right[1..3]`, open) → `g_yellow` (`top[2..5]`, unlocks at `5` red exits) → `g_green` (`left[3..5]`, unlocks at `5` yellow exits) → `g_blue` (`bottom[2..5]`, unlocks at `5` green exits).
- **Mechanics:** Axis-locked `g2` (`h`) and `b3` (`v`); `3` deterministic hidden-color reveal triggers:
  - `tr_y3`: reveals `y3` when `red >= 5`
  - `tr_g3`: reveals `g3` when `red >= 5` AND `yellow >= 5`
  - `tr_b2`: reveals `b2` when `red >= 5` AND `yellow >= 5` AND `green >= 5`
- **Opening / Middle / Endgame Decisions:**
  - *Opening (`0` initial exits, first exit at step `6`):* `g_red` is on the upper-right; `6` preparatory shifts are needed to route the first red piece past central voids `[3,3]`, `[4,3]` and locked axis pieces `g2`/`b3`.
  - *Middle:* Completing red simultaneously opens `g_yellow` and reveals `y3`; completing yellow opens `g_green` and reveals `g3`.
  - *Endgame:* `b2` remains veiled until green completes (`5` exits), preventing premature blue planning until the final phase.

### `a89` — Crossflow Forge
- **Gate Layout & Sequential Unlocks:** `g_blue` (`bottom[2..5]`, open) → `g_red` (`left[2..4]`, unlocks at `6` blue exits) → `g_green` (`top[2..4]`, unlocks at `5` red exits) → `g_yellow` (`right[2..4]`, unlocks at `6` green exits).
- **Mechanics:** Axis-locked `y3` (`h`); spawner `sp1@(3,4)` (queue `3`); `2` hidden-color triggers (`tr_r3` and `tr_g4`).
- **Opening / Middle / Endgame Decisions:**
  - *Opening (`0` initial exits, first exit at step `5`):* Blue must exit bottom `[2..5]` first while managing `sp1@(3,4)` spawns in the center of the board.
  - *Middle:* `sp1` feeds `3` queued pieces into the crossflow around voids `[2,5]` and `[5,2]`, while `tr_r3` and `tr_g4` stage mid/late color reveals.
  - *Endgame:* `y3` (`h`) cannot slide vertically to dodge green/yellow traffic, forcing careful horizontal staging before `g_yellow` (`right[2..4]`) unlocks.

### `a90` — Grand Crucible
- **Gate Layout & Sequential Unlocks:** `g_green` (`right[1..3]`, open) → `g_blue` (`top[1..3]`, unlocks at `5` green exits) → `g_red` (`left[4..6]`, unlocks at `6` blue exits) → `g_yellow` (`bottom[4..6]`, unlocks at `7` red exits).
- **Mechanics:** `5` axis-locked pieces (`g2:h`, `b1:v`, `r1:h`, `r2:h`, `y1:v`), `2` spawners (`sp1@(5,2):q=2`, `sp2@(2,5):q=2`), and `3` progressive hidden-color triggers (`tr_b4` at `green>=5`, `tr_r4` at `green>=5 & blue>=6`, `tr_y3` at `green>=5 & blue>=6 & red>=7`).
- **Opening / Middle / Endgame Decisions:**
  - *Opening (`0` initial exits, first exit at step `4`):* `g_green` (`right[1..3]`) is blocked by `g2` (`h`) and adjacent pieces; clearing the first green requires coordinated horizontal/vertical staging around `[2,3]` and `[5,4]`.
  - *Middle:* `sp1` and `sp2` inject `4` queued pieces across opposite quadrants while `r1`/`r2` (`h`) and `b1`/`y1` (`v`) create rigid cross-corridors.
  - *Endgame:* `tr_y3` waits until all `7` red pieces exit, ensuring the final yellow extraction through `bottom[4..6]` remains an active routing puzzle.

## 3. Visual & Capture Evidence

- Desktop captures (`tools/capture_pt15g.gd`, `exit=0`): 20 stage PNGs (`a86_start.png` .. `a90_stage3.png`) + `docs/pt15g_r1/screenshots/PT15G_R1_MECHANICS_SHEET.png` (`880x2440`), visually inspected.
- Device captures (Samsung Galaxy M31, `R58R14KC1HZ`): `docs/pt15g_r1/screenshots/m31_w12_map.png` and `docs/pt15g_r1/screenshots/m31_a86.png`, visually inspected.
