# PT-15D-R2 — Device & Visual Acceptance Report

**Device:** Samsung Galaxy M31 (`R58R14KC1HZ`, `1080x2340`, Vulkan 1.1.177 Forward Mobile, ARM Mali-G72)  
**Package:** `com.blockpuzzle.game.pt15d.diag`  
**APK:** `build/android/Blockscapes-PT15D-R2-Review.apk`  
**APK Size:** `72,878,700` bytes  
**APK SHA-256:** `3FBB0D5ED1821A8D91582A5882C212DF5EB27426D6B36F0EED3B914FE2ADBD30`  

---

## 1. Device Verification

1. Installed `Blockscapes-PT15D-R2-Review.apk` via `adb -s R58R14KC1HZ install -r` — **Success (`EXIT 0`)**.
2. Launched `com.blockpuzzle.game.pt15d.diag`, navigated Main Menu → Campaign Map → World 9 (`m31_w9_map.png`, `1,996,751` bytes) → Level `71` (`m31_a71.png`, `833,911` bytes).
3. Verified on device that `b2` renders as a neutral slate `?` hidden-color block with its full 3-cell shape visible, high-contrast `X` internal blocks, locked sequential gates, and zero runtime errors in `docs/pt15d_r2/m31_logcat.txt`.

---

## 2. Desktop Captures (`393x873`)

- `docs/pt15d_r2/screenshots/a71_start.png` .. `a75_stage3.png` (20 captures): show start states with neutral slate `?` blocks, deterministic reveal moments (`stage1` / `stage2`), and late-stage routing.
- `docs/pt15d_r2/screenshots/PT15D_R2_HIDDEN_COLOR_SHEET.png` (`1200x3427`): combined overview sheet across `a71–a75`.
