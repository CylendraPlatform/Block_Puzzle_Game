# Blockscapes — Latest Build Verification

**Date:** 2026-12-18  
**APK Path:** `build/android/Blockscapes-Latest-Verified.apk`  
**APK SHA-256:** `6A9F6EEBFE599F278496713B1F9A53F9DD5378D7C65DC10DED166688D8F2D621`  
**Package ID:** `com.blockpuzzle.game.pt06b.latest` (`Blockscapes Latest Verified`)  
**Version:** `0.1.0` (`versionCode=1`)  
**Source Branch & Commit:** `backup/pt-06b-latest-verified` (`880d019389ee4f44b27bc47bd8ce28017b9e87ac`, identical game code to `feat/pt-06b-gameplay-acceptance` `f5132da4ba7798cdab02215146154c4e76d1e4b5`)  
**Export Configuration:** Temporary commercial player-mode overrides during export only (`gameplay/engine="v2"`, `gameplay/commercial_campaign=true`, `gameplay/hide_dev_routes=true`, `custom_features="player_diag"`), restored immediately after export so `project.godot` and `export_presets.cfg` remain unmodified in Git.

## 1. Real Device Verification (Samsung Galaxy M31 `SM-M315F`)

- **Install:** `adb install -r` succeeded cleanly (`com.blockpuzzle.game.pt06b.latest`).
- **Graphics / Logcat:** `Vulkan 1.1.177 - Forward Mobile - Using Device #0: ARM - Mali-G72`; zero GDScript errors.
- **Captured Screenshots:**
  - Main Menu (`build/qa/latest_verified/m31_latest_menu.png`): Verified Blockscapes logo, BLOKI hero, Wallet pill, Settings, `Play (Continue · Level 1)`, `Campaign`, and `Shop`.
  - Campaign Map (`build/qa/latest_verified/m31_latest_map.png`): Verified `Sunlit Workshop` (World 1 / 3), hex progression nodes 1–10, star/level counter, and wallet pill.
  - Gameplay (`build/qa/latest_verified/m31_latest_gameplay.png`): Verified `Level 28 — Twilight Observatory` with crate blocker, `?` hidden piece, numbered marker `1`, ART-09 gates, instruction card, Undo, and Hint `30c`.

## 2. Automated Test Results (on Source `f5132da`)

- `test_pt06a_alpha30_quality_gate.gd`: **PASS** (30/30 levels, `0 failure(s)`)
- `test_pt06a_rv1_consistency.gd`: **PASS** (`a25`, `a28`, `rv1_cyc3_equiv` + fairness, `0 failure(s)`)
- `test_pt06b_progression_economy.gd`: **PASS** (30-level progression, economy, route isolation, `0 failure(s)`)
- `validate_all.gd`: **PASS** (100/100 Classic levels, `0 failure(s)`)
- `test_gp1_geometry.gd`: **PASS** (`2138 check(s), 0 failure(s)`)
- `test_pt05db_responsive.gd` & `test_layout.gd`: **PASS** (`85 screenshots, 0 failure(s)`)

## 3. Known Limitations

- Debug-signed APK (`apksigner` debug keystore); not a Play Store release build.
- Sustained 60 FPS is not achieved on Galaxy M31 Mali-G72 MP3 at native 1080×2340 (`44.8–55.3 FPS`, `p95 <= 30.06 ms`).
- Founder human playtesting (`WP-B4`) remains `PENDING`.
