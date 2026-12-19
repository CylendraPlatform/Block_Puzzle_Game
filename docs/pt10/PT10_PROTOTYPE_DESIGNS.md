# PT-10 Prototype Designs (`P10-A` – `P10-D`)

All 4 prototypes live in `levels_v2/pt10/` (`p10_a.json`–`p10_d.json`), use **0 multicolor gates**, **0 cycling gates**, and **0 immediate start exits**, and are launched via `PT10Lab` (`scenes/PT10Lab.tscn`) without modifying `PT09Lab` or commercial progression.

## `P10-A` — Near-Full Liberation (`p10_a.json`)
- **Geometry:** `6x5` (`26` playable cells, `4` corner voids), `24` occupied cells (**92.3% occupancy**, **2 free cells**).
- **Gates:** 3 fixed-color gates (`left` red, `right` blue, `bottom` green).
- **Gameplay:** Only `3` initial legal moves across `3` of `14` pieces and `0` 1-move exits. Each early exit opens a narrow pocket that enables the next group of pieces to slide out (`33` steps, `19` non-exit moves, `6` displaced pieces).

## `P10-B` — Interconnected Chambers (`p10_b.json`)
- **Geometry:** `9x6` (`44` playable cells), split into **3 chambers** by internal void columns and a stone pillar, connected by 2-cell bridges (`(2,2)-(2,3)` and `(6,2)-(6,3)`). `68.2%` occupancy (`14` free cells).
- **Gates:** 3 fixed-color gates (`left` red, `top` middle green, `right` blue).
- **Gameplay:** `0` 1-move exits; pieces must cross chamber bridges while sharing tight transfer space (`43` steps, `27` non-exit moves, `6` displaced pieces).

## `P10-C` — Critical Exit Ordering (`p10_c.json`)
- **Geometry:** `7x6` (`36` playable cells) with central 2-cell pillar and crate blocker `blk1` at `[3,4]`.
- **Gates:** 4 fixed-color gates (`top` blue open, `right` yellow open, `left` red locked until `b1` exits, `bottom` green locked until `r1` exits).
- **Gameplay:** Enforces sequential liberation (`b1` -> `r1` -> `g1`, plus `y1` -> `blk1` removal) with `1.00` sampled dead-end rate on wrong early moves (`26` steps, `18` non-exit moves, `5` displaced pieces).

## `P10-D` — Milestone Master (`p10_d.json`)
- **Geometry:** `8x7` Split Bastion (`46` playable cells, `63.0%` occupancy, `17` free cells) with internal pillars (`[3,2],[5,4]`) and crate blocker `[3,5]`.
- **Gates:** 3 fixed-color gates (`top` blue open, `left` red open, `bottom` green locked with `counter: 2` decremented by `b5` and `r1`; `b5` also removes `blk1`).
- **Gameplay:** `0` 1-move exits, `49` witness steps (`34` non-exit moves), `11` displaced pieces, combining chamber routing, crate clearing, and 2-step gate unlocking.
