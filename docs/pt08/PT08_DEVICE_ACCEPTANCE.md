# PT-08 Device Acceptance Report (Samsung Galaxy M31)

**Device:** Samsung Galaxy M31 (`SM-M315F`, serial `R58R14KC1HZ`, `1080x2340`, Vulkan 1.1.177 / ARM Mali-G72)  
**APK Path:** `build/android/Blockscapes-PT08-Diag.apk`  
**Package ID:** `com.blockpuzzle.game.pt08.diag`  
**APK Size:** `91,469,058` bytes  
**APK SHA-256:** `D37515B491A166662D31C9137A4A9B60CAC3C6926D4898A6E1447F67C9B9062E`  
**Player Configuration:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt08_campaign_enabled=true`, `custom_features="player_diag"`). `project.godot` and `export_presets.cfg` were restored immediately after export.

## 1. Device Verification Results
- **Installation & Launch:** `adb install -r` succeeded; launched cleanly via `LAUNCHER` intent with zero Godot script errors or `AndroidRuntime` crashes in `build/logs/pt08_m31_logcat.txt`.
- **UI & Gameplay Visual Checks (Screenshots in `build/qa/pt08_device/`):**
  - `m31_pt08_launch.png`: Commercial v2 main menu (`Play`, `Campaign`, `Shop`), no dev/Classic routes exposed.
  - `m31_pt08_map_w1.png`: `World 1 / 6` indicator.
  - `m31_pt08_map_w4.png`: `World 4 / 6` (`31–40`), diagnostic access enabled.
  - `m31_pt08_a34.png`: Level 34 (`Twin Bays`) renders cleanly with void cutouts, locked left gate trigger (`green block 1 leaves`), Undo/Hint buttons, and zero UI overlap.
  - `m31_pt08_map_w5.png`: `World 5 / 6` (`41–50`), minor title width overflow noted in `PT08-F03`.
  - `m31_pt08_a45.png`: Level 45 (`U-Channel`) renders cleanly with wooden crate blocker, 2-step counter gate (`-1 when blue 1 leaves, green 2 leaves`), and clear piece/gate contrast.
- **Graphics Frame Stats (`dumpsys gfxinfo`, `build/logs/pt08_m31_gfxinfo.txt`):**
  - `Total frames rendered: 23`, `50th percentile: 14ms`, `95th percentile: 36ms`, `50th gpu percentile: 1ms`, `95th gpu percentile: 6ms`.

## 2. Acceptance Status
- **Engineering Device Acceptance:** PASS (install, Vulkan launch, 6-world map, irregular geometry + blockers + counter gates verified on real hardware).
- **Founder Gameplay Acceptance:** PENDING real playtesting of `a34`–`a60`.
