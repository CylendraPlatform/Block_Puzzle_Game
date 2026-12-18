# Blockscapes — Disaster Recovery Instructions

**Repository:** `https://github.com/CylendraPlatform/Block_Puzzle_Game.git`  
**Latest Verified Backup Branch:** `backup/pt-06b-latest-verified` (`880d019389ee4f44b27bc47bd8ce28017b9e87ac`)  
**Latest Feature Branch:** `feat/pt-06b-gameplay-acceptance` (`f5132da4ba7798cdab02215146154c4e76d1e4b5`)

## 1. External Dependencies

- **Godot Engine:** `4.7.2-stable` (with Android export templates `4.7.2.stable`)
- **Android SDK & Build Tools:** Android SDK Platform-Tools (`adb`) and Build-Tools `36.0.0` (`apksigner`)
- **Python:** `3.14+` (for solver/difficulty scripts)
- **Git:** Standard CLI with HTTPS/SSH access to `CylendraPlatform/Block_Puzzle_Game`

## 2. Clean Reconstruction from GitHub

```powershell
git clone --branch backup/pt-06b-latest-verified --single-branch https://github.com/CylendraPlatform/Block_Puzzle_Game.git Blockscapes_Restored
cd Blockscapes_Restored
git rev-parse HEAD   # Expect: 880d019389ee4f44b27bc47bd8ce28017b9e87ac

# Import Godot project assets
godot --headless --path . --import

# Run core verification tests (use isolated APPDATA on Windows)
godot --headless --path . --script res://test/test_pt06a_alpha30_quality_gate.gd
godot --headless --path . --script res://test/test_pt06a_rv1_consistency.gd
godot --headless --path . --script res://test/test_pt06b_progression_economy.gd
```

## 3. Reproducing the Commercial Blockscapes APK (`Blockscapes-Latest-Verified.apk`)

Because `project.godot` in Git keeps `gameplay/engine="legacy"` and `gameplay/commercial_campaign=false` by governance rule, export with temporary commercial player-mode settings (and restore `project.godot` / `export_presets.cfg` afterward):

1. In `project.godot`, set `engine="v2"`, `commercial_campaign=true`, `hide_dev_routes=true`.
2. In `export_presets.cfg`, set `custom_features="player_diag"`, `package/unique_name="com.blockpuzzle.game.pt06b.latest"`, `package/name="Blockscapes Latest Verified"`.
3. Run `godot --headless --path . --export-debug "Android" "build/android/Blockscapes-Latest-Verified.apk"`.
4. Restore `project.godot` and `export_presets.cfg`.
5. Install on device: `adb install -r build/android/Blockscapes-Latest-Verified.apk`.
