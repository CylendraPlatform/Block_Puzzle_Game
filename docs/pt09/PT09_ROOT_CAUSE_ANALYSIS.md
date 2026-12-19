# PT-09 Root-Cause Analysis: Why PT-08 Felt Repetitive

**Branch:** `feat/pt-09-puzzle-experience-lab`  
**Inspected Baseline:** `14d6e5eae242f3caf0e5e4346d9e386e673e94ea` (`feat/pt-08-advanced-campaign-34-60`)

## 1. Executive Summary
Founder playtesting of PT-08 (`a34`–`a60`) rejected its gameplay variety despite higher occupancy (`0.55–0.70`), longer bounded witnesses (`21–49` steps), and `0` immediate start exits. Code inspection of the PT-08 generator, level definitions, and renderer confirms **five structural root causes**—the repetition is caused by generator topology, greedy packing, and uniform presentation rather than engine limitations.

## 2. Confirmed Root Causes (Code-Verified)

### RC-1: Four-Sided Gate Topology & Automatic Multicolor Gates (`tools/generate_pt08_campaign.py`)
- `_exposed_gates()` (lines 48–97) iterates `("top", "bottom", "left", "right")` and sets `n_gates = min(4, len(candidates))`. Consequently, **nearly every PT-08 level places 4 gates—one on every perimeter side**.
- Colors are assigned round-robin (`col_buckets[i % n_gates].append(c)`). Whenever a level uses all 5 colors (`red`, `blue`, `green`, `yellow`, `purple`) across 4 gates, `col_buckets[0]` **automatically receives 2 colors**, creating a multicolor gate by arithmetic default rather than puzzle necessity.
- Result: players experience the same "4-sided perimeter sorting" topology on almost every level.

### RC-2: Near-Square Bounding Boxes (`SILHOUETTES` in `generate_pt08_campaign.py`)
- All 10 `SILHOUETTES` (lines 29–40) use `7x7`, `8x7`, or `8x8` bounding boxes with small corner/notch `voids` (`10–25` cells removed).
- None use elongated corridors (`10x5`, `6x9`), deep L/T/Z-shaped footprints (`>40%` void), or true multi-chamber separation with single-cell bridges.

### RC-3: Greedy Random Packing Instead of Authored Spatial Conflicts (`_build_candidate`)
- `_build_candidate()` (lines 118–157) shuffles playable coordinates and packs polyominoes greedily from `shape_pool` (`2x2`, `L3b`, `H3`, `V3`, `H2`, `V2`, `S1`), then adds `1–2` random interior walls and a generic `unlock_when` / `counter` gate.
- `solve_bounded()` filters for step count and `multi_move_pieces`, which rewards cluttered shuffling rather than a clear central puzzle idea (bottleneck conflict, chamber transfer, route liberation, or scarce staging pocket).

### RC-4: Coarse Similarity Metric (`level_fingerprint`)
- PT-08's Jaccard filter (`< 0.85`) compares piece counts, colors, silhouette name, gate spans, and first-5 piece positions. Two boards with completely different seeds still share the same 4-gate perimeter clearing loop and similar `2x2`/`L3b`/`H2` clutter.

### RC-5: Uniform Visual Presentation (`ThemeTokens.carved_pearl()`)
- `BoardSkin` and `GameScreen` render every commercial level (`a01`–`a60`) with the exact same `ThemeTokens.carved_pearl()` palette (`#1F193B` floor, `#B8743A` wood tray, `#2E2648` stone wall) and identical dark backdrop. Even when the silhouette changes, the visual mood, frame material, and chamber cues feel identical.

## 3. Hypotheses vs. Confirmed Facts
- **Confirmed:** `_exposed_gates` enforces 4-sided + round-robin multicolor gates; `SILHOUETTES` are all `7x7`–`8x8`; `ThemeTokens.carved_pearl()` is hardcoded for all commercial levels; `BoardGeometry.refit()` already supports arbitrary aspect ratios (`10x5`, `6x9`, etc.).
- **Hypothesis (to test in PT-09 Gate 6):** Authored, archetype-driven puzzles with 2–3 fixed-color gates, strongly non-square silhouettes, and per-archetype material palettes will feel significantly more varied and enjoyable than dense `8x8` random packs even at shorter/cleaner move counts.
