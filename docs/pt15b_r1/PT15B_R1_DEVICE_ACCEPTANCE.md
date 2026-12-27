# PT-15B-R1 Android Device Verification Report

**Target Device:** Samsung Galaxy M31 (`R58R14KC1HZ`)  
**Package ID:** `com.blockpuzzle.game.pt15b.diag`  
**APK Path:** `build/android/Blockscapes-PT15B-R1.apk`  
**APK Size:** `72,728,705` bytes  
**APK SHA-256:** `EBC66D6FE9F740D7AACC66F7B41F568A42F5C30DCCE567C565E7932C1108299F`

## Checks Performed

1. **Export:** `godot --headless --path . --export-debug "Android PT15B Proto" "build/android/Blockscapes-PT15B-R1.apk"` -> `EXIT 0`, signed and verified.
2. **Install:** `adb -s R58R14KC1HZ install -r build/android/Blockscapes-PT15B-R1.apk` -> `Success`.
3. **Launch & Menu Capture:** `m31_menu.png` verified `"PT-15B Gate Proto"` entry button visible on Main Menu.
4. **Gameplay Capture (`p15b_01`):** `m31_p15b_01.png` verified on device (`1080x2340`):
   - `81.4%` dense 14-piece layout renders cleanly with zero clipping or overlap.
   - Internal steel `X`-braced walls at `[2,2]` and `[4,4]` are clearly distinct from the dark navy floor and pieces.
   - `g_red` (top) is open; `g_blue` (right, `0/4`), `g_green` (bottom, `0/4`), and `g_yellow` (left, `0/3`) show locked padlocks + concise unlock legend card.
5. **Logcat (`m31_logcat.txt`):** Godot v4.7.2 Vulkan (`Mali-G72`) initialized cleanly with zero GDScript or runtime errors.
