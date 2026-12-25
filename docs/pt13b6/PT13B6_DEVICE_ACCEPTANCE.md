# PT-13B6 Android Device Acceptance Report

- **Device:** Samsung Galaxy M31 (`R58R14KC1HZ`, ARM Mali-G72, Vulkan 1.1.177)
- **APK:** `build/android/Blockscapes-PT13B6.apk` (`com.blockpuzzle.game.pt13b6.diag`, `72,677,475` bytes, SHA-256 `EFD7A21562A7CC6B62B10557CE45F2FCD9B944541EF6D4C2033E428AEEF1E3AE`)
- **Configuration:** Commercial v2 (`engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`, `pt08_campaign_enabled=true`, `player_diag`)

## 1. Verified Screens (`docs/pt13b6/screenshots/`)
- `m31_menu.png`: Main menu renders cleanly (`Continue · Level 10`, `325` coins, `Campaign` & `Shop`).
- `m31_campaign_w1.png`: `Sunlit Workshop` (`27/30 · 9/10 levels`), nodes `1`–`9` 3-starred, node `10` unlocked.
- `m31_a06.png`–`m31_a09.png`: Distinct irregular board silhouettes, crisp gates, colorblind piece symbols, `Undo` & `Hint 30c` bar.
- `m31_a10.png`: `Level 10 · Timed Challenge` with `01:30` timer pill and `+15s (0)` / `Freeze (0)` boosters preserved.

## 2. Logcat & Capture Scope (`docs/pt13b6/m31_logcat.txt`)
- Capture window: post-`logcat -c` through `monkey` launch (`13:19:08`), Campaign navigation (`a06`–`a10`), swipe input on `a10`, and Pause -> Campaign exit.
- `m31_logcat.txt:2` records `VK_ERROR_SURFACE_LOST_KHR` from prior process PID `14445` at `13:19:08.598` during `pm clear`/relaunch teardown before the active test process PID `4648` initialized cleanly at `13:19:08.810`.
- Active process PID `4648` emitted zero GDScript errors and zero crashes during the captured navigation/inspection sequence. Automated device navigation is visual/smoke verification, not a substitute for human playtesting.
