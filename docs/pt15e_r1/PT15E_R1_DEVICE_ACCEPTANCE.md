# PT-15E-R1 — Device & Visual Acceptance Report

**Device:** Samsung Galaxy M31 (`R58R14KC1HZ`, `1080x2340`, Vulkan 1.1.177 Forward Mobile, ARM Mali-G72)  
**Package:** `com.blockpuzzle.game.pt15e.diag`  
**APK:** `build/android/Blockscapes-PT15E-R1-Review.apk`  
**APK Size:** `72,924,935` bytes  
**APK SHA-256:** `3C2F6AC70DA2CBBFD50226649AFC1ACB2ACB9D1E3FC695844A51E23141C5FF9F`  

---

## 1. Device Verification

1. Installed `Blockscapes-PT15E-R1-Review.apk` via `adb -s R58R14KC1HZ install -r` — **Success (`EXIT 0`)**.
2. Launched `com.blockpuzzle.game.pt15e.diag`, navigated Main Menu → Campaign Map → World 10 (`m31_w10_map.png`, `2,008,249` bytes) → Level `76` (`m31_a76.png`, `841,524` bytes).
3. Verified dense `a76` (`76.7%` initial occupancy, `16` initial pieces, `18` total) renders cleanly on phone with crisp `<->`/`^/v` axis arrows, locked sequential gates, portal queue note, and zero runtime errors in `docs/pt15e_r1/m31_logcat.txt`.

---

## 2. Desktop Comparison & Stage Captures (`393x873`)

- `docs/pt15e_r1/screenshots/PT15E_R1_BEFORE_AFTER.png` (`1496x1414`): Side-by-side comparison of PT-15E (`before_a76..a80.png`) vs PT-15E-R1 (`a76..a80_start.png`).
- `docs/pt15e_r1/screenshots/PT15E_R1_MECHANICS_SHEET.png` (`1200x3427`): Start, Stage 1, Stage 2, and Stage 3 board states across `a76–a80`.
