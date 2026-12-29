# PT-15G-R1 Device Acceptance Report (Samsung Galaxy M31)

- **Device:** Samsung Galaxy M31 (`R58R14KC1HZ`, `1080x2340`)
- **Preset:** `"Android PT15G Review"` (`export_presets.cfg`, `[preset.8]`)
- **Package ID:** `com.blockpuzzle.game.pt15g.diag`
- **APK Path:** `build/android/Blockscapes-PT15G-Review.apk`
- **APK Size:** `72996599` bytes
- **APK SHA-256:** `F829EEEEF7F6C4072570C2CA006D1D912FD197BD928DAFB7A07AA74C5D10B8D0`

## Verification Steps & Results

1. **Export:** `godot --headless --path . --export-debug "Android PT15G Review" build/android/Blockscapes-PT15G-Review.apk` → `EXPORT_EXIT=0`.
2. **Install:** `adb -s R58R14KC1HZ install -r build/android/Blockscapes-PT15G-Review.apk` → `INSTALL_EXIT=0`.
3. **Campaign Navigation:** Launched `com.blockpuzzle.game.pt15g.diag`, tapped Campaign `(300, 2040)`, tapped Next World `(900, 2240)` 11 times to reach `World 12 / 12` (`World 12 — Mastery Gauntlet (86–90)`), captured `docs/pt15g_r1/screenshots/m31_w12_map.png`.
4. **Level 86 Verification:** Tapped Level `86` `(270, 1950)`, verified `a86` (`Level 86`, `Moves 0`, open green gate, locked yellow/red/blue doors with `0/5` counters, vertical axis-lock arrow on `b4`, and English door-unlock rules), captured `docs/pt15g_r1/screenshots/m31_a86.png`.
5. **Logcat Check:** Captured `docs/pt15g_r1/m31_logcat.txt`; zero Godot crashes or script errors observed.
