# PT-07 — Findings Register

**Date:** 2026-12-19  
**Branch:** `feat/pt-07-irregular-geometry`

| ID | Area | Severity | Status | Finding | Resolution / Note |
|---|---|---|---|---|---|
| `PT07-F01` | Visual / Skin | HIGH | **RESOLVED** | Initial `board.voids` prototype referenced non-existent `t.frame_top` / `t.frame_bot` on `ThemeTokens`. | Caught by `test_pt07_levels.gd`; updated `board_skin.gd` to `t.tray_top` / `t.tray_bot` / `t.tray_hi` / `t.tray_side`. |
| `PT07-F02` | Level Data | HIGH | **RESOLVED** | `a33` initial draft placed hidden piece `g2` overlapping `wall [5,5]`; `CampaignCatalog.build_commercial()` also required `authored_metrics.par`. | Caught by `LevelValidator` & `CampaignCatalog`; moved `g2` to `[3,5]` and added `authored_metrics.par` to `a31`–`a33`. |
| `PT07-F03` | Campaign Map UI | LOW | **OPEN (Cosmetic)** | In `m31_pt07_world4.png`, `"World 4 — PT-07 Prototype (31–33)"` slightly clips the trailing `3)` on 1080px width. | Prototype-only World 4 title; shorten title to `"PT-07 Prototype (31–33)"` if promoted. |
| `PT07-F04` | Acceptance | INFO | **PENDING** | Founder human playtesting of Levels 31–33 on Galaxy M31 is pending. | Diagnostic APK `Blockscapes-PT07-Diag.apk` installed and ready on `SM-M315F`. |
