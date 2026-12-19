# PT-10 Visual Implementation

**Theme Definitions:** `data/pt10_visual_themes.json`  
**Loader:** `ThemeTokens.pt09_theme(level_id)` (`scripts/presentation/theme_tokens.gd`)

## 1. Coherent Blockscapes Identity & Internal Geometry
All four prototypes keep the approved rectangular outer frame (`BoardGeometry` + `BoardSkin`) with zero engine or outer-frame rewrites, using internal `voids`, darkened inaccessible cells, internal `walls`, and distinct material palettes:
- **`p10_a` (`Molten Crucible`):** Burnished copper-brass tray (`#C97A3E`), warm charcoal cells (`#2B1C1A`), `6x5` near-full grid.
- **`p10_b` (`Fjord Vault`):** Limestone-steel tray (`#66859C`), cool slate cells (`#192C3B`), 3-chamber `voids` + central stone wall.
- **`p10_c` (`Gilded Labyrinth`):** Antique brass-olive tray (`#AD934E`), moss-slate cells (`#232C1F`), central 2-cell stone pillar + crate + 2 locked gates.
- **`p10_d` (`Imperial Obsidian`):** Gold-trimmed bronze tray (`#B88A38`), obsidian cells (`#1F1A30`), `8x7` Split Bastion with pillars, crate, and counter lock.
