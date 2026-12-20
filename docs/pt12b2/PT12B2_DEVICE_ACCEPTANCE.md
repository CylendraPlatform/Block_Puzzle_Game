# PT-12B2 — Device Acceptance Report (Samsung Galaxy M31)

---

## 1. Build Identity

- **APK Path:** `D:\Block_Puzzle_Game_AG\build\android\Blockscapes-PT12B2.apk`
- **Package ID:** `com.blockpuzzle.game.pt12b2.diag`
- **Package Name:** `Blockscapes PT12B2`
- **SHA-256:** `174487F0E943C924E013B443F043FBEDF9E6151BABFD0F79D740051D6B457A82`
- **Player Config:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt08_campaign_enabled=true`, `custom_features="player_diag"`); `project.godot` and `export_presets.cfg` restored cleanly after export.

---

## 2. Device Verification (`R58R14KC1HZ` — Samsung Galaxy M31)

- **Install & Launch:** Installed via `adb install -r` and launched cleanly on Vulkan (`ARM - Mali-G72`).
- **Logcat Check:** `0` GDScript `ERROR`, `SCRIPT ERROR`, or `WARNING` entries during `a36`–`a40` launch and navigation.
- **Real-Device Screenshots (`a36`–`a40`):**
  - `a36` (`Crossroad Alcove`): [m31_a36.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b2/screenshots/m31_a36.png)
  - `a37` (`Dual Pocket`): [m31_a37.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b2/screenshots/m31_a37.png)
  - `a38` (`Twin Vaults`): [m31_a38.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b2/screenshots/m31_a38.png)
  - `a39` (`Relay Pillars`): [m31_a39.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b2/screenshots/m31_a39.png)
  - `a40` (`Citadel Gatehouse`, `Moves 0 / 52`): [m31_a40.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b2/screenshots/m31_a40.png)
- **Human Gameplay Acceptance:** Pending Founder playtest on `Blockscapes-PT12B2.apk`.
