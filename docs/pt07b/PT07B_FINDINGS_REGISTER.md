# PT-07B — Findings Register

**Date:** 2026-12-19  
**Branch:** `feat/pt-07b-strategic-puzzle-depth`

| ID | Area | Severity | Status | Finding | Resolution / Note |
|---|---|---|---|---|---|
| `PT07B-F01` | Level Design | HIGH | **RESOLVED** | PT-07 baseline `a31`–`a33` had `44.4%–47.4%` occupancy and `1–3` immediate free start exits. | Redesigned to `64.4%–73.9%` occupancy with `0` immediate start exits and `17–32` non-exit moves. |
| `PT07B-F02` | Cycling Gates | HIGH | **RESOLVED** | PT-07 `a33` used a `color_schedule` gate that could be exploited by parity-advancing moves. | Replaced with fixed-color gates across `a31`–`a33` (`0` cycling gates in PT-07B); engine mechanic preserved for `a25`/`a28`. |
| `PT07B-F03` | Challenge Budget | MEDIUM | **RESOLVED** | Redesigned `a33` witness is `48` steps, exceeding PT-07's `move_budget=38`. | Updated `a33` soft `move_budget` to `56` (`hard_fail=false`) in `campaign_catalog.gd`. |
| `PT07B-F04` | Acceptance | INFO | **PENDING** | Founder human playtesting of redesigned Levels 31–33 on Galaxy M31 is pending. | `Blockscapes-PT07B-Diag.apk` installed and ready on `SM-M315F`. |
