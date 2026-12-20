# PT-12B3 — Device Acceptance Report (Samsung Galaxy M31)

---

## 1. Build Identity

- **APK Path:** `D:\Block_Puzzle_Game_AG\build\android\Blockscapes-PT12B3.apk`
- **Package ID:** `com.blockpuzzle.game.pt12b3.diag`
- **Package Name:** `Blockscapes PT12B3`
- **SHA-256:** `C27BD19E25A7298EBA6067FF639E21CD962E2278E0706B86CF14F3F7FA9E23E9`
- **Player Config:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt08_campaign_enabled=true`, `custom_features="player_diag"`); `project.godot` and `export_presets.cfg` restored cleanly after export.

---

## 2. Device Verification (`R58R14KC1HZ` — Samsung Galaxy M31)

- **Install & Launch:** Installed via `adb install -r` and launched cleanly on Vulkan (`ARM - Mali-G72`).
- **Logcat Check:** `0` GDScript `ERROR`, `SCRIPT ERROR`, or `WARNING` entries during World 5 + `a41`–`a45` navigation.
- **Screenshots:**
  - World 5 Map (`Interdependent Paths`): [m31_campaign_w5.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b3/screenshots/m31_campaign_w5.png)
  - `a41` (`Interlocked Lanes`): [m31_a41.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b3/screenshots/m31_a41.png)
  - `a42` (`Staging Alcoves`): [m31_a42.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b3/screenshots/m31_a42.png)
  - `a43` (`Split Chambers`): [m31_a43.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b3/screenshots/m31_a43.png)
  - `a44` (`Relay Corridor`): [m31_a44.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b3/screenshots/m31_a44.png)
  - `a45` (`Harmonic Bastion`): [m31_a45.png](file:///D:/Block_Puzzle_Game_AG/docs/pt12b3/screenshots/m31_a45.png)
- **Human Gameplay Acceptance:** Pending Founder playtest on `Blockscapes-PT12B3.apk`.
