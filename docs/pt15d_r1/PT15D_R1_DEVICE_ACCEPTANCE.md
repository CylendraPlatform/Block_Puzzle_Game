# PT-15D-R1 — Device & Visual Acceptance Report

**Device:** Samsung Galaxy M31 (`R58R14KC1HZ`, `1080x2340`, Vulkan 1.1.177 Forward Mobile, ARM Mali-G72)  
**Package:** `com.blockpuzzle.game.pt15d.diag`  
**APK:** `build/android/Blockscapes-PT15D-R1-Review.apk`  
**APK Size:** `72,861,972` bytes  
**APK SHA-256:** `FEB98272134098B8A973C97C7CE86DC85C4BEE8F87211C0C2D301D6AE7AD6C64`  

---

## 1. Device Installation & Route Verification

1. Installed `Blockscapes-PT15D-R1-Review.apk` via `adb -s R58R14KC1HZ install -r` — **Success (`EXIT 0`)**.
2. Launched `com.blockpuzzle.game.pt15d.diag`, navigated from Main Menu → Campaign Map → World 9 (`World 9 — Complexity Pilot (71–75)`).
   - Screenshot: `docs/pt15d_r1/screenshots/m31_w9_map.png` (`1,998,636` bytes).
3. Opened Level `71` from World 9 on device.
   - Screenshot: `docs/pt15d_r1/screenshots/m31_a71.png` (`876,552` bytes).
   - Verified crisp rendering of open `top 1..3` red gate, locked `right 4..6` (`0/4`), locked `bottom 1..2` `1`-wide needle-eye (`0/3`), locked `left 1..3`, high-contrast `X`-marked blocked cells, and sequential unlock legend.
4. Captured `adb logcat -d -s godot:* AndroidRuntime:E` (`docs/pt15d_r1/m31_logcat.txt`): **0 errors / 0 crashes**.

---

## 2. Desktop Visual Comparison Sheets (`393x873`)

- `docs/pt15d_r1/screenshots/PT15D_R1_BEFORE_AFTER.png` (`1496x1414`): Side-by-side comparison of PT-15D (`before_a71..a75.png`) vs PT-15D-R1 (`a71..a75_start.png`).
- `docs/pt15d_r1/screenshots/PT15D_R1_STAGE_PROGRESSION.png` (`1200x3427`): Start, Stage 1, Stage 2, and Stage 3 board states for `a71–a75`, confirming progressive gate unlocks and non-trivial mid/endgame obstacle routing.
