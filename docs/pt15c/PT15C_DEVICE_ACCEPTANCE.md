# PT-15C Android Device Verification Report

**Target Device:** Samsung Galaxy M31 (`R58R14KC1HZ`)  
**Package ID:** `com.blockpuzzle.game.pt15c.diag` (`"Android PT15C Review"`, `custom_features="pt15c_review"`)  
**APK Path:** `build/android/Blockscapes-PT15C-Review.apk`  
**APK Size:** `72,782,969` bytes  
**APK SHA-256:** `AEF1A0DFED5268795AE7A0A289B23D92257D00DE7857B1E2088FBAA69C4847A2`

## Device Checks Performed

1. **Export:** `godot --headless --path . --export-debug "Android PT15C Review" "build/android/Blockscapes-PT15C-Review.apk"` -> `EXIT 0`, signed and verified.
2. **Install:** `adb -s R58R14KC1HZ install -r build/android/Blockscapes-PT15C-Review.apk` -> `Success`.
3. **Launch & Campaign Map:** Captured `m31_campaign_map.png` showing `World 1 / 8` on the Galaxy M31 (World 8 remains locked on a clean save until `a65` is completed, preserving sequential progression).
4. **Logcat (`m31_logcat.txt`):** Godot v4.7.2 Vulkan (`Mali-G72`) initialized cleanly with zero GDScript or runtime errors.
5. **Gameplay Renders (`a66–a70`):** Captured on desktop `393x873` (`a65_start.png`, `a66_start.png`..`a70_start.png`, plus `stage1..3` for each level) and visually inspected in `PT15C_VISUAL_COMPARISON.png`. Direct device gameplay of `a66–a70` requires completing `a01–a65` or Founder playtesting on device without seeding/overwriting saves.
