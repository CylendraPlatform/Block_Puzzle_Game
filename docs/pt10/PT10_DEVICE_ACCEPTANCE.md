# PT-10 Device Acceptance Report (Samsung Galaxy M31)

**Device:** Samsung Galaxy M31 (`SM-M315F`, serial `R58R14KC1HZ`, `1080x2340`, Vulkan 1.1.177 / ARM Mali-G72)  
**APK Path:** `build/android/Blockscapes-PT10-Lab.apk`  
**Package ID:** `com.blockpuzzle.game.pt10.lab`  
**APK Size:** `104,049,874` bytes  
**APK SHA-256:** `45457BC85E26584057204F483227A1BD578791CFE84A0933E56EE93FE08ECFB1`

## 1. Device Verification Results
- **Installation & Launch:** `adb install -r` succeeded; zero GDScript or `AndroidRuntime` errors in `build/logs/pt10_m31_logcat.txt`.
- **PT10Lab & All 4 Prototypes Captured (`build/qa/pt10_device/`):**
  - `m31_pt10_menu.png`: Commercial v2 main menu with `PT-10 Difficulty Lab` button.
  - `m31_pt10_lab.png`: All 4 prototype cards (`P10-A`–`P10-D`) cleanly visible with zero clipping.
  - `m31_p10_a.png` (`P10-A` Molten Crucible, `92.3%` full `6x5`)
  - `m31_p10_b.png` (`P10-B` Fjord Vault, `9x6` 3-chamber)
  - `m31_p10_c.png` (`P10-C` Gilded Labyrinth, `7x6` sequential locks + crate)
  - `m31_p10_d.png` (`P10-D` Imperial Obsidian, `8x7` Split Bastion)
- **Graphics Frame Stats (`dumpsys gfxinfo`, `build/logs/pt10_m31_gfxinfo.txt`):**
  - `Total frames rendered: 24`, `Janky frames: 2 (8.33%)`, `50th percentile: 7ms`, `95th percentile: 19ms`, `gpu 50th: 1ms`, `gpu 95th: 3ms`.

## 2. Acceptance Status
- **Engineering & Android Device Verification:** PASS.
- **Founder Gameplay Acceptance (Section 17):** PENDING human playtesting on device.
