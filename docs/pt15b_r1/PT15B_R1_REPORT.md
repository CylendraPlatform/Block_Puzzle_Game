# PT-15B-R1: Dense Sequential Color-Completion Gate Prototype Report

**Status:** Ready for Founder Playtest (NOT approved; isolated prototype revision)  
**Branch:** `feat/pt-15b-r1-dense-sequential-proto`  
**Base Commit:** `1aac340571a25804cc73ee3d8273a96799cdff27`  
**Level ID:** `p15b_01` ("Sequential Vault", `levels_v2/pt15b/p15b_01.json`)

## 1. Summary of Changes vs Rejected PT-15B

| Dimension | Rejected PT-15B | Revised PT-15B-R1 |
|---|---|---|
| Board & Playable Cells | 7x7, 44 playable (5 voids, 0 walls) | 7x7, 43 playable (4 corner voids, 2 interior steel walls at `[2,2]`, `[4,4]`) |
| Initial Occupancy | 20 / 44 = **45.5%** (24 empty) | 35 / 43 = **81.4%** (8 deliberate staging/pocket cells) |
| Piece Count | 10 pieces (`3 red, 3 blue, 2 green, 2 yellow`) | **14 pieces** (`4 red, 4 blue, 3 green, 3 yellow`) |
| Immediate Exits | 0 | **0** (`first_exit_step = 5`) |
| Solution Witness | 32 steps | **51 steps** (`37` non-exit moves, `14` exits) |
| Floor vs Obstacle Contrast | Unskinned fallback (`TD35Theme.FRAME` blended with floor) | `BoardSkin` (`ThemeRegistry.resolve("a61")`) + raised steel/slate `X`-braced wall tiles |
| Gate Progression | `red (3) -> g_blue -> g_green -> g_yellow` | `red (4) -> g_blue`, `blue (4) -> g_green`, `green (3) -> g_yellow` |

## 2. Sequential Gate Rules Preserved

1. **Start State:** Exactly 1 gate open (`g_red` at `top: 2..4`), 3 gates visibly locked (`g_blue` right, `g_green` bottom, `g_yellow` left).
2. **Full Color Completion:** Completing **all** active pieces of a color unlocks **exactly one** next gate:
   - `red` (`4/4`) unlocks `g_blue` (`1/4..3/4` partial exits keep `g_blue` locked).
   - `blue` (`4/4`) unlocks `g_green` (`1/4..3/4` partial exits keep `g_green` locked).
   - `green` (`3/3`) unlocks `g_yellow` (`1/3..2/3` partial exits keep `g_yellow` locked).
3. **Previously Unlocked Gates:** Stay open after unlocking.
4. **Undo / Restart / HintService:** Verified in `test/test_pt15b_sequential_gates.gd` across all 51 witness steps (`failures=0`).

## 3. Visual & Readability Comparison

- **Playable floor:** Deep navy recessed tiles.
- **Internal barriers (`[2,2]`, `[4,4]`):** Raised high-contrast steel/slate gradient with bright top/left bevel and distinct `X` cross-brace silhouette (`scripts/presentation/board_skin.gd`).
- **Corner voids (`[0,0],[6,0],[0,6],[6,6]`):** Clean frame cutaways.
- **Comparison sheet:** [PT15B_R1_VISUAL_COMPARISON.png](screenshots/PT15B_R1_VISUAL_COMPARISON.png) shows `before_p15b_01.png` vs `after_p15b_01.png` and staged gate unlocks (`stage_1_red_done.png`, `stage_2_blue_done.png`, `stage_3_green_done.png`).

## 4. Protected Scope Integrity

- `78 / 78` protected hashes in `PROTECTED_BASE_HASHES.txt` (`a01`–`a65`, prior witnesses/hints, `project.godot`, `campaign_catalog.gd`) verified unchanged (`bad=0`).
