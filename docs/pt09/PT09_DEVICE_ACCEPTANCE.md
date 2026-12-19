# PT-09 Device Acceptance Report (Samsung Galaxy M31)

**Device:** Samsung Galaxy M31 (`SM-M315F`, serial `R58R14KC1HZ`, `1080x2340`, Vulkan 1.1.177 / ARM Mali-G72)  
**APK Path:** `build/android/Blockscapes-PT09-Lab.apk`  
**Package ID:** `com.blockpuzzle.game.pt09.lab`  
**APK Size:** `103,032,325` bytes  
**APK SHA-256:** `F05C9F900C26F928C9D00081A1CE5C80F11739B9A03701AA8AE586A8BE39947B`  
**Player Configuration:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt09_lab_enabled=true`, `custom_features="player_diag,pt09_lab"`). `project.godot` and `export_presets.cfg` were restored immediately after export.

## 1. Device Verification Results
- **Installation & Launch:** `adb install -r` succeeded; launched cleanly via `LAUNCHER` intent with zero GDScript errors in `build/logs/pt09_m31_logcat.txt`.
- **PT09Lab Launcher (`m31_pt09_menu.png`, `m31_pt09_lab.png`, `m31_pt09_lab_bottom.png`):** Main menu exposes `PT-09 Prototype Lab`; all 6 prototype cards fit cleanly with no clipping and smooth touch scrolling after `MOUSE_FILTER_PASS` fix.
- **All 6 Prototypes Captured on Device (`build/qa/pt09_device/`):**
  - `m31_p09_01.png`: `P09-01` (`9x5` Hourglass, Amber Forge)
  - `m31_p09_02.png`: `P09-02` (`9x6` Twin Chambers, Coastal Slate)
  - `m31_p09_03.png`: `P09-03` (`6x9` Vertical Shaft, Emerald Conservatory)
  - `m31_p09_04.png`: `P09-04` (`8x6` Pocket Hall, Cobalt Observatory)
  - `m31_p09_05.png`: `P09-05` (`9x7` L-Peninsula, Terracotta Canyon)
  - `m31_p09_06.png`: `P09-06` (`7x7` Split Bastion, Obsidian Citadel)
- **Graphics Frame Stats (`dumpsys gfxinfo`, `build/logs/pt09_m31_gfxinfo.txt`):**
  - `Total frames rendered: 24`, `Janky frames: 1 (4.17%)`, `50th percentile: 6ms`, `95th percentile: 15ms`, `gpu 50th: 1ms`, `gpu 95th: 2ms`.

## 2. Acceptance Status
- **Gate 4 (Android Device Verification):** PASS.
- **Gate 6 (Founder Gameplay Acceptance):** PENDING Founder playtesting of `P09-01`–`P09-06` on device.
