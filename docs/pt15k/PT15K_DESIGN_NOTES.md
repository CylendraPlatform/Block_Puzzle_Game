# PT-15K Pre-Implementation Design Notes (`a106–a110`)

**Branch:** `feat/pt-15k-mechanics-and-106-110`  
**Baseline:** `feat/pt-15j-levels-101-105` (`b9f1b0f3d625521958f63350690305123dd936cf`)  
**World:** World 16 — Prism Sanctum (`a106–a110`, review-only behind `pt15k_review`)

---

## Mechanic Specifications

### 1. Hidden-Color Identity & Accounting Fix
- Every hidden-color block stores an immutable `color` and `counter_color` in `PuzzleState.pieces[id]` from `from_definition` through reveal, undo, restart, hints, and rendering.
- `LevelValidator._check_circular_reveals` rejects circular reveal triggers/chambers where a concealed piece of `counter_color == C` is required to satisfy its own reveal condition.
- `a101–a105` triggers were audited and all 5 levels have valid non-circular triggers (no changes needed to `a101–a105`).

### 2. Dual-Color Blocks (`color` + `counter_color`)
- **Frame color (`color`):** Determines which colored gate the block may exit through.
- **Interior color (`counter_color`, defaulting to `color`):** Determines which color-completion counter (`event_counters[counter_color]`) the exit increments.
- Rendered with a distinct outer frame in `color` and a bordered inner core in `counter_color`.

### 3. Concealed Multi-Block Chamber (`chambers`)
- A chamber defines a reserved `cells` footprint, a deterministic `when` condition, and concealed `pieces` inside it.
- Before `when` holds, a high-contrast slate/metallic roof conceals both the number and colors of the interior pieces, and `_occupied` reserves the footprint so no piece or spawner may enter it.
- **100% Occupancy Calculation:** `occupied_initial_piece_cells + chamber_footprint_cells == board_cells - voids - walls` (`100.0%` of playable cells covered at start).

---

## Per-Level Design Notes (`a106–a110`, `8x8`, 100% Initial Occupancy)

- **`a106` — Dual Prism (`58/58` = `100%`):** Prototypes **dual-color blocks** (`2` dual-color pieces whose frame exits `g_green` or `g_blue` while incrementing `red`/`yellow` counters) + `1` non-last-color hidden-color block (`blue` revealed when `green` completes, proving true-color reveal!) + `1` covered spawner `sp1@(2,3)` (`q=2`).
- **`a107` — Sealed Vault (`57/57` = `100%`):** Prototypes a **concealed multi-block chamber** (`ch1`: `3x2` = `6` cells holding `3` blocks, revealed when `red` completes) + `2` axis-locks + `1` spawner `sp1@(5,5)` (`q=2`).
- **`a108` — Fivefold Chamber (`56/56` = `100%`):** Prototypes a **5-block concealed chamber** (`ch1`: `10` cells holding **5 blocks** — 5 dominoes, revealed when `yellow` completes) + `2` axis-locks + `1` spawner `sp1@(1,4)` (`q=2`) + `1` hidden-color block (`green` revealed early).
- **`a109` — Counterweave (`57/57` = `100%`):** Combines **dual-color blocks** (`3` pieces) with `2` spawners (`sp1@(2,2)` q=2, `sp2@(5,5)` q=2), `3` axis-locks, and `2` non-last-color hidden-color reveals.
- **`a110` — Prism Sanctum (`56/56` = `100%`):** World 16 finale combining a **5-block concealed chamber** (`ch1`: `10` cells, 5 blocks) + **dual-color blocks** (`2` pieces) + `1` spawner (`sp1@(1,2)` q=2) + `3` axis-locks + `2` hidden-color reveals.
