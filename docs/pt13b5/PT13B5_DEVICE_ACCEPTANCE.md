# PT-13B5 Device Acceptance Report (Samsung Galaxy M31)

---

## 1. Build Identity

- **APK Path:** `D:\Block_Puzzle_Game_PT13B5\build\android\Blockscapes-PT13B5.apk`
- **APK Size:** `72,673,222` bytes
- **Package ID:** `com.blockpuzzle.game.pt13b5.diag`
- **Package Name:** `Blockscapes PT13B5`
- **SHA-256:** `7682590A38677478697E695CF8D07BEDA520EE1DB1D27CC195EAB8278A2A23A6`
- **Player Config:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt08_campaign_enabled=true`, `custom_features="player_diag"`); `project.godot` and `export_presets.cfg` restored cleanly after export.

---

## 2. Device Verification (`R58R14KC1HZ` — Samsung Galaxy M31, `1080x2340`)

- **Install & Launch:** Installed via `adb install -r` (`Success`) and launched on Vulkan `1.1.177` (`ARM - Mali-G72`).
- **Logcat Check (`docs/pt13b5/m31_logcat.txt`):** `0` `ERROR`, `SCRIPT ERROR`, or `FATAL` lines across Main Menu, World 1 CampaignMap, and `a01`–`a05`.
- **Interactions Verified:** Main Menu, World 1 CampaignMap (`Sunlit Workshop`, `12/30 · 4/10 levels`), `a01`–`a05` launch, `Hint 30c` tap, swipe/drag gesture, and `Pause` / `Campaign` navigation.
- **Screenshots:**
  - Main Menu: `docs/pt13b5/screenshots/m31_menu.png`
  - World 1 CampaignMap: `docs/pt13b5/screenshots/m31_campaign_w1.png`
  - `a01` (`First Slide`): `docs/pt13b5/screenshots/m31_a01.png`
  - `a02` (`Color Match`): `docs/pt13b5/screenshots/m31_a02.png`
  - `a03` (`Clear the Lane`): `docs/pt13b5/screenshots/m31_a03.png`
  - `a04` (`Open Harbor`): `docs/pt13b5/screenshots/m31_a04.png`
  - `a05` (`Sunlit Gate`): `docs/pt13b5/screenshots/m31_a05.png`
- **Human Gameplay Acceptance:** **PENDING** Founder playtest on `Blockscapes-PT13B5.apk` (screenshot/automated device checks do not substitute for human playtesting).
