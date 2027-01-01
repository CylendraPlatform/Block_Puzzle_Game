# PT-15K Design Report — Hidden-Color Fix, Dual-Color Blocks & Concealed Chambers (`a106–a110`)

**Branch:** `feat/pt-15k-mechanics-and-106-110`  
**Baseline:** `feat/pt-15j-levels-101-105` (`b9f1b0f3d625521958f63350690305123dd936cf`)  
**Scope:** Engine/validator/renderer updates + levels `a106–a110` (World 16 — Prism Sanctum). `a01–a105` (`a78.json`, `a80.json`), `project.godot`, and production defaults (`gameplay/pt15k_review_enabled = false`) remain untouched (`176/176` protected hashes verified).

## 1. Engine & Validator Fixes

1. **Hidden-Color Immutable Identity & Accounting:**
   - `PuzzleState.pieces[id]` stores immutable `color` and `counter_color` from `from_definition` through reveal, undo, restart, hints, and rendering.
   - `LevelValidator._check_circular_reveals` rejects circular reveal conditions (`CIRCULAR_REVEAL`) where a concealed block of `counter_color == C` is required to satisfy its own reveal condition.
   - Audited `a101–a105` triggers: all 5 levels have valid non-circular triggers (zero edits needed to `a101–a105`).
   - Added regression tests in `test/test_pt15k_campaign.gd` covering non-last-color true-color reveal, undo preservation, and circularity rejection.

2. **Dual-Color Blocks (`color` + `counter_color`):**
   - `color` (frame color) determines which colored gate the block exits through; `counter_color` (interior color) determines which `event_counters[counter_color]` counter increments on exit (`PuzzleEngine._piece_counter_color` and `_color_exit_caps`).
   - `BoardSkin` renders a bordered inset core in `counter_color` whenever `counter_color != color`.

3. **Concealed Multi-Block Chamber (`chambers`):**
   - `chambers` reserves its `cells` footprint in `PuzzleState.from_definition` and `PuzzleEngine._occupied` until `when` holds, preventing pieces or spawners from entering it.
   - `BoardViewV2` draws a high-contrast metallic roof over unopened chambers, and `GateLook` surfaces the reveal condition in the rules card.

## 2. 100% Occupancy Proof & Level Metrics (`a106–a110`)

- **Occupancy formula:** `(sum of initial piece cell counts + sum of chamber footprint cells) / (board.cols * board.rows - voids - walls)`.

| Level | Name | Board / Voids | Initial Occupancy | Initial Pieces | Chamber (`ch1`) | Dual-Color Pieces | Hidden-Color | Witness Steps | `SolverV2` (400-state cap) |
|---|---|---|---:|---:|---|---:|---|---:|---|
| `a106` | Dual Prism | `8x8`, 6 voids | `58/58` (`100.0%`) | `25` | `—` | `2` (`b1,b2: blue/red`) | `b1(blue)` | `44` | `UNKNOWN_CAP_REACHED` |
| `a107` | Sealed Vault | `8x8`, 7 voids | `57/57` (`100.0%`) | `22` | `6` cells, `3` blocks | `0` | `—` | `56` | `UNKNOWN_CAP_REACHED` |
| `a108` | Fivefold Chamber | `8x8`, 6 voids | `58/58` (`100.0%`) | `20` | `10` cells, **5 blocks** | `0` | `g1(green)` | `57` | `UNKNOWN_CAP_REACHED` |
| `a109` | Counterweave | `8x8`, 7 voids | `57/57` (`100.0%`) | `24` | `—` | `3` (`r1,r2,r3: red/green`) | `r1,r2(red)` | `51` | `UNKNOWN_CAP_REACHED` |
| `a110` | Prism Sanctum | `8x8`, 6 voids | `58/58` (`100.0%`) | `20` | `10` cells, **5 blocks** | `2` (`y1,y2: yellow/red`) | `y1,y2(yellow)` | `55` | `UNKNOWN_CAP_REACHED` |

> **Solver Bounds:** `SolverV2.solve(def, start, 400)` returned `UNKNOWN_CAP_REACHED` (`UNKNOWN`) for all five levels (`docs/pt15k/PT15K_SOLVER_STATES.json`).

## 3. Visual Captures

- `20` stage PNGs (`a106_start.png` .. `a110_stage3.png`) and `docs/pt15k/screenshots/PT15K_MECHANICS_SHEET.png` (`880x2378`), visually inspected.
