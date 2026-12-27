# PT-15B Android Device Verification Report

- **Device:** Samsung Galaxy M31 (`R58R14KC1HZ`, ARM Mali-G72, Vulkan 1.1.177)
- **APK:** `build/android/Blockscapes-PT15B.apk` (`com.blockpuzzle.game.pt15b.diag`, `72,724,446` bytes, SHA-256 `2B2F246F6F733B7E7F5FBCDC04292274298F158A56A2F792171DCDB3A0157344`)
- **Preset:** `"Android PT15B Proto"` (`custom_features="pt15b_lab"`, isolated MainMenu button `"PT-15B Gate Proto"`, `project.godot` defaults unchanged)

## Verified Screens (`docs/pt15b/screenshots/`)
- `m31_menu.png`: Main menu renders cleanly with `"PT-15B Gate Proto"` button.
- `m31_p15b_01.png`: `p15b_01` renders cleanly with 1 open top red gate, 3 locked gates with padlocks, and the instruction card (`Right door: 3 red blocks have left (0 so far).`, `Bottom door: 3 blue blocks have left (0 so far).`, `Left door: 2 green blocks have left (0 so far).`).
- `m31_logcat.txt`: Zero GDScript errors and zero crashes in active process PID `21279`. Human playtesting remains pending Founder evaluation.
