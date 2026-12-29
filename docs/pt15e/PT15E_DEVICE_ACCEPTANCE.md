# PT-15E — Device & Visual Acceptance Report

**Device:** Samsung Galaxy M31 (`R58R14KC1HZ`, `1080x2340`, Vulkan 1.1.177 Forward Mobile, ARM Mali-G72)  
**Package:** `com.blockpuzzle.game.pt15e.diag`  
**APK:** `build/android/Blockscapes-PT15E-Review.apk`  
**APK Size:** `72,912,484` bytes  
**APK SHA-256:** `F695A0278D53F12332CEA5417585E3DE62B8A1E7708186F3164279E71EE313C8`  

---

## 1. Device Verification

1. Installed `Blockscapes-PT15E-Review.apk` via `adb -s R58R14KC1HZ install -r` — **Success (`EXIT 0`)**.
2. Launched `com.blockpuzzle.game.pt15e.diag`, navigated Main Menu → Campaign Map → World 10 (`m31_w10_map.png`, `2,007,349` bytes) → Level `76` (`m31_a76.png`, `854,691` bytes).
3. Verified on device that axis-locked blocks (`<->` and `^/v` arrows), locked sequential gates, and portal queue note (`Portal (2,5): blue block waiting (2 in queue).`) render cleanly with zero runtime errors in `docs/pt15e/m31_logcat.txt`.

---

## 2. Desktop Captures (`393x873`)

- `docs/pt15e/screenshots/a76_start.png` .. `a80_stage3.png` (20 captures): show initial portals, axis arrows, hidden-color `?` + arrow blocks, spawned blocks, and later-stage routing.
- `docs/pt15e/screenshots/PT15E_MECHANICS_SHEET.png` (`1200x3427`): combined overview sheet across `a76–a80`.
