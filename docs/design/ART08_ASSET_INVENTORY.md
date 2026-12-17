# ART-08 Asset Audit & Runtime Pipeline Inventory

**Milestone:** PT-05B / ART-08  
**Normative Authority:** CGES v1.0.0 (`CL-1 Light`)  
**Source Packages:** `D:\Block_Puzzle_Game_AG\art_source\ART-01` through `ART-07`  
**Runtime Destinations:** `res://assets/art08/` and `res://assets/audio/art08/`

## 1. Source Integrity & Isolation

- **SHA-256 Audit (`tools/audit_art_source.py`):** All 7 `SHA256SUMS.txt` manifests verified (`110/110` checksums passed, `0` failures).
- **Godot Import Isolation:** `art_source/.gdignore` prevents Godot from importing raw masters, reference concept sheets, or `README.md`/`ASSET_MANIFEST.json` files into `.godot/imported/` or the APK.
- **Git Exclusion:** `art_source/` is listed in `.gitignore`.
- **Runtime Preparation (`tools/prepare_art08_assets.py`):** Generated `87` runtime assets into `assets/art08/` and `assets/audio/art08/` with mobile-safe downscaling (max width `1086px` for logo, `768px` for backdrops and world islands, `512px` for `bloki_hero` and app icon) and non-destructive slicing of `glossy_blockscapes_map_asset_sheet.png`.

## 2. Asset Classification Summary

| Package | Classification | Assets | Runtime Output | Notes |
|---|---|---|---|---|
| `ART-01` | `REQUIRES_PROCESSING` (downscaled) + `REFERENCE_ONLY` | `blockscapes_logo.png` (2172x724 RGBA -> 1086x362), `bloki_hero.png` (1024x1536 RGBA -> 512x768), `app_icon_master.png` (1254x1254 RGB -> 512x512); `ART01_approved_identity_board.png` (`REFERENCE_ONLY`) | `assets/art08/brand/` | Downscaled with Lanczos to preserve mobile texture memory. |
| `ART-02` | `REQUIRES_PROCESSING` (downscaled) + `REFERENCE_ONLY` | `workshop_backdrop.png` (941x1672 RGB -> 768x1365), `workshop_frame_rgba.png` (941x1672 RGBA -> 768x1365); `main_menu_concept.png` (`REFERENCE_ONLY`) | `assets/art08/backgrounds/` | Layered backdrop + foreground frame for MainMenu. |
| `ART-03` | `REQUIRES_PROCESSING` (downscaled + sliced) | 3 world islands (1122x1402 RGBA -> 768x960); `glossy_blockscapes_map_asset_sheet.png` (1254x1254 RGBA) sliced into 4 node bases (`node_1..4.png`), 3 banners (`banner_sm/md/lg.png`), and `portal.png` | `assets/art08/worlds/`, `assets/art08/map/` | Islands contain baked decorative platforms; gameplay level nodes are rendered as clean interactive UI controls. |
| `ART-04` | `READY_FOR_RUNTIME` (units, materials, blockers, gates) + `REFERENCE_ONLY` (sample shapes, sheet) | 5 `unit_<color>.png` (90x96 RGBA), 5 `materials/*.png`, 3 `blockers/*.png`, 3 `gates/locked_*.png`; 9 sample `shape_*.png` + `art04_source_sheet.png` (`REFERENCE_ONLY`) | `assets/art08/board/` | Arbitrary polyominoes are rendered continuously from occupied-cell geometry + `unit_<color>.png` / material bevels + colorblind cues, never by stretching a sample shape PNG. |
| `ART-05` | `READY_FOR_RUNTIME` + `REFERENCE_ONLY` | 15 `icons/*.png` (65x72..97x96 RGBA), `controls/toggle_{off,on}.png`, `hud/{empty_bar,hint_bubble}.png`, `panels/{dark_header,wood_header}.png`; `ui_concept_sheet.png` (`REFERENCE_ONLY`) | `assets/art08/ui/` | Paired with `TD35Theme` 9-slice/flat cards and crisp English labels. |
| `ART-06` | `READY_FOR_RUNTIME` + `REFERENCE_ONLY` | `stars/star_{earned,unearned}.png`, `currency/coin_{single,stack,pile}.png`, `celebration/{laurel,medal_gold,trophy}.png`; `victory_rewards_concept.png` (`REFERENCE_ONLY`) | `assets/art08/ui/` | Used in Victory, HUD coin counter, and Shop. |
| `ART-07` | `READY_FOR_RUNTIME` | 8 `vfx/*.png` (256x256 RGBA) and 18 `audio/*.wav` (mono 44.1kHz, 120ms–1250ms, peak 0.173–0.419, 0% clipping) | `assets/art08/vfx/`, `assets/audio/art08/` | Wired into `AudioManager` (with cooldown/voice limits) and composable Tween/VFX helpers. |

## 3. Explicitly Identified Missing / Gap Items (`MISSING`)

1. **Background Music (BGM):** `ART-07` provides 18 SFX WAVs only; no background music loop is supplied.
2. **Rigged / Multi-Frame Mascot Animation:** Only static `bloki_hero.png` is supplied; animated via lightweight 2D Tween float/celebration rather than sprite-sheet or Spine rigs.
3. **Dedicated 9-Patch Button & Shop Modal Frames:** Only header bars (`wood_header.png`, `dark_header.png`) and HUD bars (`empty_bar.png`, `hint_bubble.png`) are supplied; buttons and modal cards use `TD35Theme` warm-wood/parchment `StyleBoxFlat` styling matched to `ART-01/ART-05` tokens.
4. **Full Polyomino Shape Sprites:** `ART-04` includes 9 sample shape PNGs (`_horizontal`, `_vertical`, `_l`), which do not cover `2x2`, T-shapes, Z-shapes, or arbitrary rotations. `BoardSkin` uses `unit_<color>.png` + continuous per-piece geometry so every `PuzzleEngine` shape renders cleanly.
