# PT-09 Visual Direction & Per-Prototype Themes

**Theme Registry:** `data/pt09_visual_themes.json`  
**Loader:** `ThemeTokens.pt09_theme(level_id)` (`scripts/presentation/theme_tokens.gd`)  
**Runtime Hook:** `GameScreen._open_custom()` (`scripts/game/game_screen.gd`)

## 1. Coherent Art Direction
All six prototypes preserve Blockscapes' carved-tray, chamfered-polyomino, and glyph-accessible gate language while replacing PT-08's single `Carved Pearl` palette with **six distinct material environments** matched to each archetype's spatial mood:

| Prototype | Theme | Tray Material | Floor & Cell Mood |
|---|---|---|---|
| `p09_01` | **Amber Forge** | Warm burnished brass (`#C8843E`) | Deep forge charcoal (`#231B1A` / `#2B201D`) |
| `p09_02` | **Coastal Slate** | Weathered limestone-steel (`#6D889E`) | Cool sea-slate (`#162634` / `#1B2E3E`) |
| `p09_03` | **Emerald Conservatory** | Warm ivory-bronze (`#A68C58`) | Botanical emerald (`#152B22` / `#193328`) |
| `p09_04` | **Cobalt Observatory** | Brushed silver-indigo (`#7888B2`) | Midnight observatory (`#181E3B` / `#1E264B`) |
| `p09_05` | **Terracotta Canyon** | Warm sandstone (`#C4704E`) | Terracotta umber (`#2D1D1A` / `#34211D`) |
| `p09_06` | **Obsidian Citadel** | Antique gold-bronze (`#B58D3D`) | Volcanic obsidian (`#1A1726` / `#201C30`) |

## 2. Before / After vs. PT-08
- **PT-08:** Uniform `Carved Pearl` purple-wood board, 4-sided gate frames, near-square `7x7`–`8x8` silhouettes.
- **PT-09:** Six distinct silhouettes (`9x5`, `9x6`, `6x9`, `8x6`, `9x7` L-peninsula, `7x7` Split Bastion), selective 3-gate fixed-color placement, and six distinct material palettes verified on Galaxy M31 (`build/qa/pt09_device/m31_p09_01.png`–`m31_p09_06.png`).
