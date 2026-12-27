# PT-15D Android Device Verification Report

**Target Device:** Samsung Galaxy M31 (`R58R14KC1HZ`)  
**Package ID:** `com.blockpuzzle.game.pt15d.diag` (`"Android PT15D Review"`, `custom_features="pt15d_review"`)  
**APK Path:** `build/android/Blockscapes-PT15D-Review.apk`  
**APK Size:** `72,861,809` bytes  
**APK SHA-256:** `F5DDF8184E0622F309C70F4C96FB19DA52A536C51256DF7C75AEDCEE9B6FB4BE`

## Device Checks Performed

1. **Export:** `godot --headless --path . --export-debug "Android PT15D Review" "build/android/Blockscapes-PT15D-Review.apk"` -> `EXIT 0`, signed and verified.
2. **Install:** `adb -s R58R14KC1HZ install -r build/android/Blockscapes-PT15D-Review.apk` -> `Success`.
3. **Review-Only World 9 Access:** `m31_w9_map.png` confirms `World 9 / 9` (`World 9 — Complexity Pilot (71–75)`) is reachable directly on device with `71–75` open for Founder playtesting (gated strictly behind `OS.has_feature("pt15d_review")`, preserving normal sequential unlock in production).
4. **On-Device Gameplay (`m31_a71.png`):** Level `71` launched from World 9 on the Galaxy M31 (`1080x2340`), displaying `83.7%` dense layout, high-contrast `X`-braced steel walls, `g_red` open + `3` locked gates (`0/4`, `0/4`, `0/3`), `Undo`, and `Hint 30c`.
5. **Logcat (`m31_logcat.txt`):** Godot v4.7.2 Vulkan (`Mali-G72`) initialized cleanly with zero GDScript or runtime errors.
