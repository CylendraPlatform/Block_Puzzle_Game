# PT-13B3 Device Acceptance Report (Samsung Galaxy M31)

---

## 1. Build Identity

- **APK Path:** `D:\Block_Puzzle_Game_PT13B3\build\android\Blockscapes-PT13B3.apk`
- **APK Size:** `72,660,620` bytes
- **Package ID:** `com.blockpuzzle.game.pt13b3.diag`
- **Package Name:** `Blockscapes PT13B3`
- **SHA-256:** `96BE1261D89D64B437CE156771B663836B3C13A654A749D0D7D2D3ED2B128520`
- **Player Config:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt08_campaign_enabled=true`, `custom_features="player_diag"`); `project.godot` and `export_presets.cfg` restored cleanly after export.

---

## 2. Device Verification (`R58R14KC1HZ` — Samsung Galaxy M31, `1080x2340`)

- **Install & Launch:** Installed via `adb install -r` (`Success`) and launched on Vulkan `1.1.177` (`ARM - Mali-G72`).
- **Logcat Check (`docs/pt13b3/m31_logcat.txt`):** `0` `SCRIPT ERROR` or `FATAL` lines across World 2 CampaignMap and `a11`–`a15`.
- **Interactions Verified:** World 2 CampaignMap (`Coastal Harbor`), `a11`–`a15` launch, `a11` locked-gate instruction card (`Right door: 1 left — -1 when red block 1 leaves`), `Hint 30c` tap (`500 → 470` coins), swipe/drag gesture, and `Pause` / `Campaign` navigation.
- **Screenshots:**
  - Main Menu: `docs/pt13b3/screenshots/m31_menu.png`
  - World 2 CampaignMap: `docs/pt13b3/screenshots/m31_campaign_w2.png`
  - `a11` (`Harbor Lock`): `docs/pt13b3/screenshots/m31_a11.png`
  - `a12` (`Tidepool Crossing`): `docs/pt13b3/screenshots/m31_a12.png`
  - `a13` (`Beacon Channel`): `docs/pt13b3/screenshots/m31_a13.png`
  - `a14` (`Breakwater Basin`): `docs/pt13b3/screenshots/m31_a14.png`
  - `a15` (`Seawall Nexus`): `docs/pt13b3/screenshots/m31_a15.png`
- **Human Gameplay Acceptance:** **PENDING** Founder playtest on `Blockscapes-PT13B3.apk` (screenshot/automated device checks do not substitute for human playtesting).
