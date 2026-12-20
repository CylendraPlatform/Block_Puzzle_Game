# PT-12B1 — Device Acceptance Report (Samsung Galaxy M31)

---

## 1. Build Identity

- **APK Path:** `D:\Block_Puzzle_Game_AG\build\android\Blockscapes-PT12B1.apk`
- **Package ID:** `com.blockpuzzle.game.pt12b1.diag`
- **Package Name:** `Blockscapes PT12B1`
- **SHA-256:** `76ED5103B1945666DC8B3E2ECC6C1763039F1E5EBCA3251F6982CC08EDD4C0DB`
- **Configuration:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt08_campaign_enabled=true`, `custom_features="player_diag"`); `project.godot` and `export_presets.cfg` restored cleanly after export.

---

## 2. Device Verification (`R58R14KC1HZ` — Samsung Galaxy M31)

- **Install & Launch:** Installed via `adb install -r` and launched cleanly on Vulkan (`ARM - Mali-G72`).
- **Logcat Check:** `0` GDScript `ERROR`, `SCRIPT ERROR`, or `WARNING` entries during menu, CampaignMap, and `a31`–`a35` navigation.
- **CampaignMap UX Fixes Verified on Device:**
  - World 4 title pill renders `"Bottleneck Mastery"` cleanly with zero horizontal overflow ([m31_campaign_w4.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b1/screenshots/m31_campaign_w4.png)).
  - Exiting `a31` via Pause -> Campaign returns directly to World 4 rather than resetting to World 1 ([m31_return_w4.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b1/screenshots/m31_return_w4.png)).
- **Levels `a31`–`a35` Visual & BoardSkin Verification:**
  - `a31` (`Alcove Lock`): [m31_a31.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b1/screenshots/m31_a31.png)
  - `a32` (`Pocket Staging`): [m31_a32.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b1/screenshots/m31_a32.png)
  - `a33` (`Split Corridor`, `Moves 0 / 56`): [m31_a33.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b1/screenshots/m31_a33.png)
  - `a34` (`Interlock Chambers`): [m31_a34.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b1/screenshots/m31_a34.png)
  - `a35` (`Mastery Citadel`): [m31_a35.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b1/screenshots/m31_a35.png)
- **Human Gameplay Acceptance:** Pending Founder playtest on `Blockscapes-PT12B1.apk`.
