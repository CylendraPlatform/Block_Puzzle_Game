# PT-08 Level Factory Report

**Generator:** `tools/generate_pt08_campaign.py`  
**Provenance Artifact:** `data/pt08_factory_provenance.json`  
**Verifier:** `tools/verify_pt08_batch.gd`

## 1. Pipeline & Filtering Rules
Every level in `a34`–`a60` was generated deterministically from seeded multi-candidate search (`seed = 8000 + level_num * 100 + cand_idx`) and filtered by:
- **Board Silhouettes:** Irregular `board.voids` layouts (`Twin Bays`, `Stepped Funnel`, `U-Channel`, `Zigzag Hall`, `T-Junction`, `Asymmetric Cross`, `Citadel Vault`).
- **Zero Immediate Start Exits:** `init_exits == 0` enforced at placement via bidirectional gate-adjacent color swapping and verified by `PuzzleEngine.legal_actions`.
- **Density & Displacement Gates:**
  - Batch A (`a34`–`a40`): `min_occ = 0.54`, `min_ne = 12`, `min_steps = 20`, `min_multi = 2`.
  - Batch B (`a41`–`a50`): `min_occ = 0.58`, `min_ne = 15`, `min_steps = 24`, `min_multi = 3`.
  - Batch C (`a51`–`a60`): `min_occ = 0.60`, `min_ne = 18`, `min_steps = 28`, `min_multi = 4`.
- **Structural Diversity:** Jaccard similarity `< 0.85` against `alpha30`, `pt07`, and prior `pt08` levels (including silhouette, gate spans, interior walls, and first-5 piece placements).
- **BoardSkin Safety:** `L3a` (`[[0,0],[1,0],[1,1]]`) was excluded after `verify_pt08_batch.gd` caught `bad_polygons == 2` in `BoardSkin.rebuild()`. All 27 shipped levels have `bad_polygons == 0` and `fallback_shapes == 0`.

## 2. Execution Gate Summary
- **Gate A (`a34`–`a40`):** 7/7 generated and verified in Godot (`verify_pt08_batch.gd` exit 0).
- **Gate B (`a41`–`a50`):** 10/10 generated and verified in Godot (`verify_pt08_batch.gd` exit 0).
- **Gate C (`a51`–`a60`):** 10/10 generated and verified in Godot (`verify_pt08_batch.gd` exit 0).
