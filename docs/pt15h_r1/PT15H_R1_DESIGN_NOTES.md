# PT-15H-R1 Pre-Implementation Design Notes (`a91–a95`, 100% Full-Board Occupancy)

**Branch:** `feat/pt-15h-r1-full-board`  
**Baseline:** `feat/pt-15h-levels-91-95` (`c4fa36586827626f7bacdc747b1ea6f27ab3b07a`)  
**Engine Rule Confirmation (`scripts/core/puzzle_engine.gd`):** At 100% playable-cell occupancy, `MOVE` actions have zero empty landing cells, while `EXIT` actions remain legal for any non-hidden piece already on the board boundary aligned with an open matching gate (`_walk` returns `boundary == true` from `origin`). Thus, the opening sequence must begin with deliberate boundary exits that carve out initial staging pockets.

## Per-Level Full-Board Design (`8x8`, 100% Playable Cells Occupied)

- **`a91` — Split Gateways (`58/58` cells, `100.0%`):** Voids `[0,0],[7,0],[0,7],[7,7],[3,2],[4,5]`. Open gate `g_red` (`left[1..3]`) → `g_blue` (`bottom[2..4]`) → `g_green` (`right[4..6]`) → `g_yellow` (`top[4..6]`). `1` spawner `sp1@(2,4)` (starts covered), `2` axis-locks, `1` hidden-color piece. Initial exit at `left[1..3]` opens a pocket that lets horizontal/vertical neighbors slide past `[3,2]`, with `sp1` injecting queued pieces mid-route.
- **`a92` — Twin Conduit (`57/57` cells, `100.0%`):** Voids `[0,0],[7,0],[0,7],[7,7],[2,3],[5,3],[3,5]`. Open gate `g_yellow` (`bottom[1..3]`) → `g_green` (`top[2..4]`) → `g_blue` (`left[4..6]`) → `g_red` (`right[1..3]`). `2` spawners (`sp1@(1,2)`, `sp2@(6,4)`), `2` axis-locks, `2` hidden-color pieces. Exiting yellow at `bottom[1..3]` opens the left conduit while `sp1`/`sp2` refill freed space.
- **`a93` — Crossbar Vault (`56/56` cells, `100.0%`):** Voids `[0,0],[7,0],[0,7],[7,7],[2,2],[5,2],[2,5],[5,5]` (4-pillar vault). Open gate `g_blue` (`top[3..5]`) → `g_red` (`bottom[2..4]`) → `g_yellow` (`left[2..4]`) → `g_green` (`right[3..5]`). `1` central spawner `sp1@(4,3)`, axis-locked crossbar pieces, `2` hidden-color pieces.
- **`a94` — Cascade Lock (`57/57` cells, `100.0%`):** Voids `[0,0],[7,0],[0,7],[7,7],[1,4],[4,1],[5,5]`. Open gate `g_green` (`right[2..4]`) → `g_yellow` (`left[1..3]`) → `g_red` (`top[3..5]`) → `g_blue` (`bottom[3..5]`). `2` spawners (`sp1@(3,2)`, `sp2@(2,5)`), axis-locks, `3` staged hidden-color reveals.
- **`a95` — Apex Labyrinth (`57/57` cells, `100.0%`):** Voids `[0,0],[7,0],[0,7],[7,7],[2,1],[5,2],[2,6]`. Open gate `g_red` (`bottom[1..3]`) → `g_green` (`top[4..6]`) → `g_blue` (`right[2..4]`) → `g_yellow` (`left[3..5]`). `2` spawners (`sp1@(3,3)`, `sp2@(5,4)`), axis-locks, `3` progressive hidden-color reveals.
