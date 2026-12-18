# PT-07B — Level Redesign Report

**Date:** 2026-12-19  
**Branch:** `feat/pt-07b-strategic-puzzle-depth`  
**Base Commit:** `7e174f0118b20018f8a844cdee32206ffdc9f4a5` (`feat/pt-07-irregular-geometry`)

## 1. Redesign Principles Applied

1. **Zero Immediate Free Exits:** Every redesigned level starts with `0` legal exits (`init_exits = 0`); the player must free staging space and resolve piece-order obstructions before any piece can leave.
2. **High Playable Occupancy (64.4%–73.9%):** Reduced empty playable cells from `20–25` down to `10–16`, turning every move into a deliberate spatial trade-off.
3. **100% Fixed-Color Gates:** Eliminated `color_schedule` waiting from `a31`–`a33`; difficulty comes from spatial bottlenecks, piece-order dependencies, and irregular silhouettes.

## 2. Level-by-Level Summary

- **Level 31 — *Stepped Alcove* (`levels_v2/pt07/a31.json`):** `7×7` stepped L-cutout (`38` playable cells, `28` occupied = `73.7%`, `10` free cells). `12` pieces obstructed around central wall `[3,2]` and the top-right/bottom-left cutouts. `y1` is blocked by `b2`, `r1` (2×2) is blocked by `b1` (L-piece) and `r2`, and `p1` must clear `y2` before exiting right to unlock the left blue gate.
- **Level 32 — *Twin Chambers* (`levels_v2/pt07/a32.json`):** `8×7` dual chambers linked by a 2-row narrow bridge (`45` playable cells, `29` occupied = `64.4%`, `16` free cells). `13` pieces packed across both chambers; `g2`, `g4`, `b2`, `p1`, and `y2` guard the right exits and `blk_bridge`, forcing deliberate freeing/reusing of space before `y1` (2×2) and `b1`/`r1` can shuttle across the bridge.
- **Level 33 — *Observatory Cross* (`levels_v2/pt07/a33.json`):** `8×8` Greek Cross (`46` playable cells, `34` occupied = `73.9%`, `12` free cells). `16` pieces packed into the 4 cross arms and central hub; combines fixed-color gates, `blk_top` (`r1`), `counter=2` left gate (`r2`, `b1`), and `unlock_when` bottom gate (`y1`), with soft `move_budget=56, hard_fail=false`.
