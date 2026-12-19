# PT-08 Findings Register

| ID | Severity | Area | Finding | Resolution / Status |
|---|---|---|---|---|
| PT08-F01 | High | `BoardSkin` / Generator | Piece shape `L3a` (`[[0,0],[1,0],[1,1]]`) triggered `bad_polygons == 2` in `BoardSkin.rebuild()` on `a34`, `a36`, `a37`, `a39`. | **Resolved:** Removed `L3a` from `generate_pt08_campaign.py` and regenerated affected levels; all 27 levels now pass `bad_polygons == 0, fallback_shapes == 0`. |
| PT08-F02 | Medium | Generator (`a45`/`a48`/`a51`) | Fixed 2 interior walls + unguarded color swapping caused high `init_exit` and low `occ` rejections at `>=45`. | **Resolved:** Alternated 1/2 interior walls, added bidirectional gate-adjacent color swapping, expanded shape pool, and flushed provenance per level. |
| PT08-F03 | Low | `CampaignMap` UI (World 5) | On `1080x2340` Galaxy M31 (`m31_pt08_map_w5.png`), `"World 5 — Interdependent Reasoning (41–50)"` slightly overflows the brown title pill width. | **Open (Minor UI polish):** Non-blocking; logged for future UI copy tightening or banner auto-fit. |
| PT08-F04 | Info | Headless `test_layout.gd` | `test_layout.gd` fails right/bottom inset checks under `--headless` (`viewport=(64,64)`) and hangs. | **Baseline `--headless` quirk:** Real device layout verified on Galaxy M31 (`1080x2340`). |
| PT08-F05 | Info | Gameplay Acceptance | Founder human playtesting of Levels 34–60 on device has not yet been performed. | **Pending:** Awaiting Founder playtest on `Blockscapes-PT08-Diag.apk`. |
