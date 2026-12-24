# PT-13B4 Device Acceptance Report (Samsung Galaxy M31)

---

## 1. Build Identity

- **APK Path:** `D:\Block_Puzzle_Game_PT13B4\build\android\Blockscapes-PT13B4.apk`
- **APK Size:** `72,668,969` bytes
- **Package ID:** `com.blockpuzzle.game.pt13b4.diag`
- **Package Name:** `Blockscapes PT13B4`
- **SHA-256:** `416C850C4D0A9DB10CF13BF24906830D01BB5F99758671607A95AC1DDF39530E`
- **Player Config:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt08_campaign_enabled=true`, `custom_features="player_diag"`); `project.godot` and `export_presets.cfg` restored cleanly after export.

---

## 2. Device Verification (`R58R14KC1HZ` — Samsung Galaxy M31, `1080x2340`)

- **Install & Launch:** Installed via `adb install -r` (`Success`) and launched on Vulkan `1.1.177` (`ARM - Mali-G72`).
- **Logcat Check (`docs/pt13b4/m31_logcat.txt`):** `0` `ERROR`, `SCRIPT ERROR`, or `FATAL` lines across World 2 CampaignMap and `a16`–`a20`.
- **Interactions Verified:** World 2 CampaignMap (`Coastal Harbor`, `27/30 · 9/10 levels`), `a16`–`a20` launch, `a17` counter-gate instruction card (`Bottom door: 1 left — -1 when red block 1 leaves`), `a19` `Moves 0 / 14`, `a20` `Timed Challenge` (`02:00`, `+15s (1)`, `Freeze (0)`), `Hint 30c` tap, swipe/drag gesture, and `Pause` / `Campaign` navigation.
- **Screenshots:**
  - World 2 CampaignMap: `docs/pt13b4/screenshots/m31_campaign_w2.png`
  - `a16` (`Lighthouse Pier`): `docs/pt13b4/screenshots/m31_a16.png`
  - `a17` (`Coral Gate`): `docs/pt13b4/screenshots/m31_a17.png`
  - `a18` (`Anchor Reef`): `docs/pt13b4/screenshots/m31_a18.png`
  - `a19` (`Siren Passage`): `docs/pt13b4/screenshots/m31_a19.png`
  - `a20` (`Harbor Sovereign`): `docs/pt13b4/screenshots/m31_a20.png`
- **Human Gameplay Acceptance:** **PENDING** Founder playtest on `Blockscapes-PT13B4.apk` (screenshot/automated device checks do not substitute for human playtesting).
