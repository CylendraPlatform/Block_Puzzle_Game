# PT-14A-R1 — 60-Level Campaign Review Build Fix

**Branch:** `feat/pt-14a-r1-60-level-review-build`  
**Baseline:** `c6bcade619050012c96030d931cef87bd5c2cad8` (`feat/pt-14a-board-shape-diversity-pilot`)

## 1. Root Cause of the 30-Level Limit
1. `project.godot` defaults to `gameplay/engine="legacy"`, `gameplay/commercial_campaign=false`, and does not define `gameplay/pt08_campaign_enabled` or `gameplay/hide_dev_routes`.
2. During the previous PT-14A APK export, the temporary text-replacement script looked for `engine="classic"` (which did not match `"legacy"`) and `pt08_campaign_enabled=false` (which was absent from `project.godot`), so `ProjectSettings.get_setting("gameplay/pt08_campaign_enabled", false)` remained `false` inside the exported APK.
3. Consequently, `CampaignCatalog._default_commercial_chapters()` stopped at Worlds 1–3 (`a01`–`a30`).

## 2. Dedicated Review Build Configuration
- Added `[preset.1]` (`"Android PT14A Review"`) in `export_presets.cfg` with `custom_features="pt14a_review"`, `package/unique_name="com.blockpuzzle.game.pt14a.r1.diag"`, and `package/name="Blockscapes PT14A R1"`.
- Left `project.godot` defaults and `[preset.0]` (`"Android"`, `com.blockpuzzle.game`, release signing) **unchanged**.
- Gated `OS.has_feature("pt14a_review")` in:
  - `scripts/game/game_route.gd` (`V2` engine + commercial campaign enabled)
  - `scripts/core/campaign_catalog.gd` (Worlds 1–6 / `a01`–`a60` included)
  - `scripts/game/game_screen.gd` (`hints_pt07.json` + `hints_pt08.json` loaded)
  - `scripts/ui/dev_access.gd` (dev routes hidden)
- Normal unlock rules (`CampaignProgress.is_level_playable`) and player save data are preserved without forced seeding or overwriting.

## 3. Verification (`docs/pt14a/PT14A_R1_TEST_RESULTS.log`)
- `test_pt14a_r1_review_build.gd` (`exit=0`): verified unchanged `project.godot` defaults, `MainMenu -> CampaignMap` routing, 6 worlds / 60 levels (`a01`–`a60`), fresh-store lock behavior (`a01` open, `a02` & `a31` locked), and `CampaignMap -> GameScreen` navigation for `a31`, `a37`, `a39`, `a40`, `a45`, `a48`, `a50`, `a60` in an isolated test store.
- `verify_pt14a_check`, `test_pt06b_progression_economy`, `test_pt07_levels`, `test_pt08_campaign`, `test_pt12b1_campaign_map`, `test_pt05db_responsive`, `test_services`, `test_rules`, `validate_all`: all passed (`exit=0`, `TOTAL_FAILURES: 0`).
- `test_classic_equivalence.gd`: timed out at `120s` (`TIMEOUT_120S`, recorded as **INCOMPLETE**).

## 4. Corrected Diagnostic APK
- **Path:** `build/android/Blockscapes-PT14A-R1.apk`
- **Package ID:** `com.blockpuzzle.game.pt14a.r1.diag`
- **Size:** `72,681,907` bytes
- **SHA-256:** `8DAB759CD8244262FB249F23DCA548E16B8DFC663B463BEAFEC3842EF9802000`
- **Device Status:** Not installed on the shared physical phone.
