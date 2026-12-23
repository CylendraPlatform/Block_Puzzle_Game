# PT-13B1 Device Acceptance Report (Samsung Galaxy M31)

---

## 1. Build Identity

- **APK Path:** `D:\Block_Puzzle_Game_PT13B1\build\android\Blockscapes-PT13B1.apk`
- **APK Size:** `72,652,114` bytes
- **Package ID:** `com.blockpuzzle.game.pt13b1.diag`
- **Package Name:** `Blockscapes PT13B1`
- **SHA-256:** `F5BC03BB9023FC2493D9B49F56D2E61ECC4C06F820ED69BB81A8BD5B2AD77F85`
- **Player Config:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt08_campaign_enabled=true`, `custom_features="player_diag"`); `project.godot` and `export_presets.cfg` restored cleanly after export.

---

## 2. Device Verification (`R58R14KC1HZ` — Samsung Galaxy M31, `1080x2340`)

- **Install & Launch:** Installed via `adb install -r` (`Success`) and launched on Vulkan `1.1.177` (`ARM - Mali-G72`).
- **Logcat Check (`docs/pt13b1/m31_logcat.txt`):** `0` `ERROR`, `SCRIPT ERROR`, or `FATAL` lines across Main Menu, CampaignMap World 3, and `a21`–`a25`.
- **Interactions Verified:** CampaignMap World 3 navigation, level launch, `Pause` / `Campaign` return navigation, `Hint 30c` tap, swipe/drag gesture, and `BoardSkin` void/gate rendering.
- **Screenshots:**
  - Main Menu: `docs/pt13b1/screenshots/m31_menu.png`
  - World 3 CampaignMap: `docs/pt13b1/screenshots/m31_campaign_w3.png`
  - `a21` (`Meridian Gate`): `docs/pt13b1/screenshots/m31_a21.png`
  - `a22` (`Starlight Vault`): `docs/pt13b1/screenshots/m31_a22.png`
  - `a23` (`Relay Tower`): `docs/pt13b1/screenshots/m31_a23.png`
  - `a24` (`Eclipse Corridor`): `docs/pt13b1/screenshots/m31_a24.png`
  - `a25` (`Zenith Terrace`): `docs/pt13b1/screenshots/m31_a25.png`
- **Human Gameplay Acceptance:** **PENDING** Founder playtest on `Blockscapes-PT13B1.apk` (screenshot/automated device checks do not substitute for human playtesting).
