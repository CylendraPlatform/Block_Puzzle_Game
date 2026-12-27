# PT-15A Android Device Verification Report

- **Device:** Samsung Galaxy M31 (`R58R14KC1HZ`, ARM Mali-G72, Vulkan 1.1.177)
- **APK:** `build/android/Blockscapes-PT15A.apk` (`com.blockpuzzle.game.pt15a.diag`, `72,707,491` bytes, SHA-256 `3CEFB5B8BDA9B19ACED1B926B57E2F62378246D33383DBDA428C480016CA1F8A`)
- **Preset:** `"Android PT15A Pilot"` (`custom_features="pt15a_pilot"`, World 7 / 65 levels enabled, `project.godot` defaults unchanged)

## Verified Screens (`docs/pt15a/screenshots/`)
- `m31_world7.png`: `CampaignMap` showing `Advanced Pilot` (`World 7 / 7`), `a61`–`a64` 3-starred, `a65` unlocked.
- `m31_a61.png`–`m31_a65.png`: All five pilot levels render cleanly on Galaxy M31 (`a63` shows locked right green door + `"Right door: 1 left — -1 when red block 1 leaves."`; `a65` shows `Moves 0 / 76`).
- `m31_logcat.txt`: Zero GDScript errors and zero crashes during launch and level navigation. Human playtesting remains pending Founder evaluation.
