# PT-15G Device Acceptance Report (Samsung Galaxy M31)

**Device:** Samsung Galaxy M31 (`R58R14KC1HZ`)  
**Export Preset:** `"Android PT15G Review"` (`export_presets.cfg`, `[preset.8]`)  
**Custom Features:** `pt15d_review,pt15e_review,pt15f_review,pt15g_review`  
**Package ID:** `com.blockpuzzle.game.pt15g.diag`  
**APK Path:** `build/android/Blockscapes-PT15G-Review.apk`  
**APK Size:** `72,992,503` bytes  
**APK SHA-256:** `23320C07075C35DE8C62A6A21AD70F2FB938F0B1EC496A02F93223A4D5305F57`

## Device Verification Steps
1. Installed `Blockscapes-PT15G-Review.apk` via `adb -s R58R14KC1HZ install -r`.
2. Launched `com.blockpuzzle.game.pt15g.diag` via `monkey`.
3. Navigated **Main Menu -> Campaign -> World 12 / 12** (`11x` Next World taps) and captured `docs/pt15g/screenshots/m31_w12_map.png`.
   - Verified `World 12 — Mastery Gauntlet (86–90)` and levels `86–90` visible and accessible in the review build.
4. Opened **Level 86 (`a86`)** and captured `docs/pt15g/screenshots/m31_a86.png`.
   - Verified `Level 86`, `Moves 0`, `8x8` dense layout (`41/58` = `70.7%`), horizontal/vertical axis-lock arrows, interior void pillars, sequential gate unlock text, `Undo`, and `Hint 30c`.
5. Captured `docs/pt15g/m31_logcat.txt`: clean Godot `4.7.2.stable` + `Vulkan 1.1.177 - Forward Mobile` (`ARM - Mali-G72`) startup with zero runtime errors.
