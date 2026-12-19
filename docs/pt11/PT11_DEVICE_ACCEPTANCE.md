# PT-11 Device Acceptance Report (Samsung Galaxy M31)

**Device:** Samsung Galaxy M31 (`SM-M315F`, serial `R58R14KC1HZ`, `1080x2340`, Vulkan 1.1.177 / ARM Mali-G72)  
**APK Path:** `build/android/Blockscapes-PT11-Lab.apk`  
**Package ID:** `com.blockpuzzle.game.pt11.lab`  
**APK Size:** `108,127,836` bytes  
**APK SHA-256:** `6841D292239D4D4B3682690E8F9DCB4E513C849DEA6D9AFAD072E1A5EE33568B`

## 1. Device Verification Results
- **Installation & Launch:** `adb install -r` succeeded; zero GDScript or `AndroidRuntime` errors in `build/logs/pt11_m31_logcat.txt`.
- **PT11Lab & Both Prototypes Captured (`build/qa/pt11_device/`):**
  - `m31_pt11_menu.png`: Commercial v2 main menu with `PT-11 Opening Lab` button.
  - `m31_pt11_lab.png`: `P11-A` and `P11-B` cards cleanly framed with zero clipping.
  - `m31_p11_a.png`: `P11-A` (`6x5` Opening Lock, `88.5%` occ, `Sunstone Lock`).
  - `m31_p11_b.png`: `P11-B` (`8x6` Cascading Liberation, `74.4%` occ, `Tidal Vault`).
- **Graphics Frame Stats (`dumpsys gfxinfo`, `build/logs/pt11_m31_gfxinfo.txt`):**
  - `Total frames rendered: 24`, `Janky frames: 3 (12.50%)`, `50th percentile: 9ms`, `95th percentile: 44ms`, `gpu 50th: 1ms`, `gpu 95th: 2ms`.

## 2. Acceptance Status
- **Engineering & Android Device Verification:** PASS.
- **Founder Gameplay Acceptance (Section 15):** PENDING human playtesting on device.
