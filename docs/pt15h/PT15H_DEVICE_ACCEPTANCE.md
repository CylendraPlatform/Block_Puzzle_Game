# PT-15H Device Verification Report (Samsung Galaxy M31)

- **Preset:** `"Android PT15H Review"` (`export_presets.cfg`, `[preset.9]`)
- **Package ID:** `com.blockpuzzle.game.pt15h.diag`
- **APK Path:** `build/android/Blockscapes-PT15H-Review.apk`
- **APK Size:** `73034479` bytes
- **APK SHA-256:** `839CCCE71779A88CF59DFF96A4D1280A8D6DDFFD9578959E7634474AE8D090C5`
- **Export Status:** `EXPORT_EXIT=0`

## Galaxy M31 (`R58R14KC1HZ`) Status

- **Device Check:** `adb -s R58R14KC1HZ install -r build/android/Blockscapes-PT15H-Review.apk` returned `adb.exe: device unauthorized.` (`INSTALL_EXIT=1`).
- **Status:** **NOT RUN (Device Unauthorized)** — USB debugging authorization was not active on the connected phone during this session. Desktop windowed captures (`docs/pt15h/screenshots/PT15H_MECHANICS_SHEET.png`) verified UI, board geometry, portals, axis arrows, hidden-color badges, and rules cards at `393x873`.
