# PT-15F Device Acceptance Report (Samsung Galaxy M31)

**Device:** Samsung Galaxy M31 (`R58R14KC1HZ`)  
**Export Preset:** `"Android PT15F Review"` (`export_presets.cfg`, `[preset.7]`)  
**Custom Features:** `pt15d_review,pt15e_review,pt15f_review`  
**Package ID:** `com.blockpuzzle.game.pt15f.diag`  
**APK Path:** `build/android/Blockscapes-PT15F-Review.apk`  
**APK Size:** `72,958,719` bytes  
**APK SHA-256:** `8FCA7C05C3BDA15B80A871B44BC82D079E4C95A623E38903159FE70977BDF0CB`

## Device Verification Steps
1. Installed `Blockscapes-PT15F-Review.apk` via `adb -s R58R14KC1HZ install -r`.
2. Launched `com.blockpuzzle.game.pt15f.diag` via `monkey`.
3. Navigated **Main Menu -> Campaign -> World 11 / 11** (`10x` Next World taps) and captured `docs/pt15f/screenshots/m31_w11_map.png`.
   - Verified `World 11 — Advanced Mechanics (81–85)` and levels `81–85` visible and accessible in the review build.
4. Opened **Level 81 (`a81`)** and captured `docs/pt15f/screenshots/m31_a81.png`.
   - Verified `Level 81`, `Moves 0`, `7x7` dense layout, horizontal/vertical axis-lock arrows, interior void cutouts, sequential gate unlock text, `Undo`, and `Hint 30c`.
5. Captured `docs/pt15f/m31_logcat.txt`: clean Godot `4.7.2.stable` + `Vulkan 1.1.177 - Forward Mobile` (`ARM - Mali-G72`) startup with zero runtime errors.
