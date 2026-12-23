# PT-13B2 Device Acceptance Report (Samsung Galaxy M31)

---

## 1. Build Identity

- **APK Path:** `D:\Block_Puzzle_Game_PT13B2\build\android\Blockscapes-PT13B2.apk`
- **APK Size:** `72,656,367` bytes
- **Package ID:** `com.blockpuzzle.game.pt13b2.diag`
- **Package Name:** `Blockscapes PT13B2`
- **SHA-256:** `F361FEDFEAB430E3084D95D6D563A8E43B2010F007D02908A0679746C9886B9D`
- **Player Config:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt08_campaign_enabled=true`, `custom_features="player_diag"`); `project.godot` and `export_presets.cfg` restored cleanly after export.

---

## 2. Device Verification (`R58R14KC1HZ` — Samsung Galaxy M31, `1080x2340`)

- **Install & Launch:** Installed via `adb install -r` (`Success`) and launched on Vulkan `1.1.177` (`ARM - Mali-G72`).
- **Logcat Check (`docs/pt13b2/m31_logcat.txt`):** `0` `ERROR`, `SCRIPT ERROR`, or `FATAL` lines across World 3 CampaignMap and `a26`–`a30`.
- **Interactions Verified:** World 3 CampaignMap navigation, `a26`–`a30` launch, `a27` multi-condition instruction card rendering, `a30` Timed Challenge (`Moves 0 / 42`, `02:30`), `Hint 30c` tap (`1000 → 970` coins), swipe/drag gesture, and `Pause` / `Campaign` navigation.
- **Screenshots:**
  - World 3 CampaignMap: `docs/pt13b2/screenshots/m31_campaign_w3.png`
  - `a26` (`Astrolabe Ring`): `docs/pt13b2/screenshots/m31_a26.png`
  - `a27` (`Polaris Lock`): `docs/pt13b2/screenshots/m31_a27.png`
  - `a28` (`Celestial Prism`): `docs/pt13b2/screenshots/m31_a28.png`
  - `a29` (`Horizon Vault`): `docs/pt13b2/screenshots/m31_a29.png`
  - `a30` (`Observatory Core`): `docs/pt13b2/screenshots/m31_a30.png`
- **Human Gameplay Acceptance:** **PENDING** Founder playtest on `Blockscapes-PT13B2.apk` (screenshot/automated device checks do not substitute for human playtesting).
