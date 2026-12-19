# PT-11 Prototype Designs (`P11-A` & `P11-B`)

Both prototypes live in `levels_v2/pt11/` (`p11_a.json`, `p11_b.json`), use **3 fixed-color gates**, **0 multicolor gates**, **0 cycling gates**, and **0 immediate start exits**, and are launched via `PT11Lab` (`scenes/PT11Lab.tscn`) without modifying `PT09Lab`, `PT10Lab`, or `a01`–`a60`.

## `P11-A` — Opening Lock (`p11_a.json`)
- **Board & Theme:** `6x5` (`26` playable cells, `4` corner voids), `23` occupied cells (**88.5% occupancy**, `3` free cells), `Sunstone Lock` palette.
- **Gates:** `left` (`red`), `right` (`blue`), `bottom` (`green`).
- **Structure:** `13` interlocking pieces; `3` movable pieces (`6` legal actions) at Turn 0. Proven `5` minimum moves before any piece can exit (`44` witness steps, `31` non-exit moves).

## `P11-B` — Cascading Liberation (`p11_b.json`)
- **Board & Theme:** `8x6` (`39` playable cells, `8` asymmetric `voids` + central pillar `[3,2]`), `29` occupied cells (**74.4% occupancy**, `10` free cells), `Tidal Vault` palette.
- **Gates:** `left` (`red`), `top` (`green`), `right` (`blue`).
- **Structure:** `15` pieces split across a dense left/center lock and right exit bay; `8` movable pieces (`9` legal actions) at Turn 0. Proven `3` minimum moves before any piece can exit (`45` witness steps, `30` non-exit moves).
