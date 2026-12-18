# PT-06-B — Performance Baseline & Results (WP-B2)

**Verdict:** CONDITIONAL PASS (p95 ≤ 33.3 ms interim threshold **MET** across all 6 levels in both idle and active gameplay; sustained 60 FPS **NOT MET** on Galaxy M31 Mali-G72 MP3 at native 1080×2340)  
**Device:** Samsung Galaxy M31 (`SM-M315F`, Android 12, ARM Mali-G72 MP3, 1080×2340 @ 60.0 Hz, Vulkan 1.1.177 Forward Mobile)  
**Branch:** `feat/pt-06b-gameplay-acceptance`

## 1. Root Cause Analysis

Instrumentation of `BoardViewV2`, `BoardSkin`, and `GameScreen` (`scripts/debug/perf_suite.gd`) revealed three primary bottlenecks:

1. **Unconditional per-frame redraws (`BoardViewV2._process`):**
   - `BoardViewV2.queue_redraw()` and `_cues.queue_redraw()` were called unconditionally every frame, even when completely idle (`draws_b=120`, `draws_c=120` per 120 idle frames).
   - `_draw_dynamic()` recomputed `PuzzleEngine._geometry(definition)` on every redraw, and `_process()` serialized `shown_state().canonical_text()` and `str(shown.gates)` every frame.
   - `_layout()` called `geometry.refit(...)` every frame regardless of whether `definition` or `size` changed.
2. **Full-screen background overdraw (`TD35Theme.make_workshop_bg`):**
   - Stacked 3 full-screen `1080×2340` layers (`ColorRect` + `workshop_backdrop.png` `TextureRect` + 30% alpha `ColorRect` veil), shading ~7.59M pixels/frame on a 3-core Mali-G72 GPU.
3. **High shadow polygon overdraw (`BoardSkin.BLUR_LAYERS = 6`) & redundant timer label updates (`GameScreen._process`):**
   - `BLUR_LAYERS = 6` emitted 6 stacked translucent offset polygons per frame/piece shadow.
   - `GameScreen._process` assigned `_timer_label.text` every frame even when the formatted second had not changed.

## 2. Targeted Optimizations Applied

Without reducing puzzle readability, gate clarity, visual identity, or touch usability:

1. **Dirty-driven redraws & cached geometry (`scripts/game/board_view_v2.gd`):**
   - Cached `PuzzleEngine._geometry(definition)` per `definition`.
   - Guarded `geometry.refit(...)` on `definition`, `size`, and `center_vertically` changes.
   - Guarded `shown_state().canonical_text()` and `str(shown.gates)` on `_state_dirty`.
   - Eliminated idle `queue_redraw()` on `BoardViewV2` and `_cues`; during drag, `BoardViewV2` redraws only when preview landing steps change, and `_cues` redraws only when piece-following markers exist.
2. **Eliminated 2× full-screen overdraw (`scripts/ui/td35_theme.gd`):**
   - Replaced the 3-layer stack with a single tinted `workshop_backdrop.png` `TextureRect` (`modulate = Color(0.73, 0.718, 0.709, 1.0)`), saving ~5.06M shaded pixels/frame.
3. **Reduced shadow blur passes (`scripts/presentation/board_skin.gd`):**
   - Tuned `BLUR_LAYERS` from `6` to `3` and `HALO_LAYERS` from `8` to `6`.
4. **Timer label dirty check (`scripts/game/game_screen.gd`):**
   - Updated `_timer_label.text` and `_update_timer_style()` only when the formatted string changes.

## 3. Samsung Galaxy M31 (`SM-M315F`) Measurements

Each phase measured over `n = 120` frames via `PT06B_PERF` on-device (`Vulkan 1.1.177 - Forward Mobile - ARM Mali-G72`).

### Baseline (Commit `8713e6b` + probe counters only)

| Level | Phase | Avg FPS | p50 (ms) | p95 (ms) | p99 (ms) | `draws_b` | `draws_c` | `proc_us` | `lay_us` | Touch Lat p50 / p95 (ms) | Mem (MB) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `a06` | idle | 39.6 | 25.00 | 29.70 | 31.08 | 120 | 120 | 1120.7 | 147.2 | — | 50.66 |
| `a06` | active | 38.7 | 25.00 | 32.81 | 36.35 | 120 | 120 | 1252.4 | 141.9 | 30.85 / 33.86 | 50.67 |
| `a13` | idle | 40.0 | 25.00 | 26.17 | 26.83 | 120 | 120 | 960.3 | 112.5 | — | 55.06 |
| `a13` | active | 37.4 | 25.00 | 35.29 | 37.38 | 120 | 120 | 1071.1 | 115.1 | 29.10 / 41.04 | 55.07 |
| `a19` | idle | 37.4 | 25.91 | 33.33 | 38.69 | 120 | 120 | 1046.0 | 138.5 | — | 54.75 |
| `a19` | active | 38.1 | 25.76 | 32.30 | 34.80 | 120 | 120 | 1124.7 | 128.9 | 28.46 / 33.92 | 54.75 |
| `a25` | idle | 38.9 | 25.00 | 32.77 | 33.33 | 120 | 120 | 834.9 | 101.7 | — | 56.86 |
| `a25` | active | 39.4 | 25.00 | 27.78 | 34.00 | 120 | 120 | 1022.2 | 104.7 | 26.24 / 33.85 | 56.86 |
| `a28` | idle | 39.2 | 25.00 | 32.77 | 33.33 | 120 | 120 | 1052.6 | 110.9 | — | 59.13 |
| `a28` | active | 37.6 | 25.09 | 33.60 | 42.78 | 120 | 120 | 1219.4 | 111.0 | 28.83 / 36.16 | 59.13 |
| `a30` | idle | 37.9 | 25.00 | 33.33 | 40.23 | 120 | 120 | 1112.6 | 97.6 | — | 59.95 |
| `a30` | active | 37.4 | 25.17 | 35.71 | 40.86 | 120 | 120 | 1191.8 | 96.6 | 26.26 / 39.60 | 59.95 |

### Post-Optimization (Opt3)

| Level | Phase | Avg FPS | p50 (ms) | p95 (ms) | p99 (ms) | `draws_b` | `draws_c` | `proc_us` | `lay_us` | Touch Lat p50 / p95 (ms) | Mem (MB) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `a06` | idle | **53.8** | 17.18 | **27.14** | 30.29 | **0** | **0** | 228.5 | 24.8 | — | 50.87 |
| `a06` | active | **54.8** | 16.67 | **30.06** | 30.50 | **1** | **0** | 659.6 | 24.1 | **16.64** / 33.44 | 50.87 |
| `a13` | idle | **48.7** | 20.37 | **28.13** | 29.27 | **0** | **0** | 239.2 | 24.0 | — | 55.11 |
| `a13` | active | **46.2** | 21.67 | **28.05** | 34.63 | **1** | **0** | 813.4 | 26.4 | **16.85** / 33.78 | 55.12 |
| `a19` | idle | **55.3** | 16.67 | **27.61** | 32.88 | **0** | **0** | 243.5 | 26.4 | — | 54.83 |
| `a19` | active | **52.8** | 18.06 | **25.00** | 30.84 | **1** | **0** | 723.4 | 25.8 | **16.68** / 33.26 | 54.84 |
| `a25` | idle | **52.0** | 18.06 | **27.31** | 30.96 | **0** | **0** | 265.4 | 27.0 | — | 56.90 |
| `a25` | active | **46.0** | 21.68 | **29.73** | 34.65 | **1** | 120 | 599.9 | 20.9 | **17.33** / 33.71 | 56.91 |
| `a28` | idle | **47.2** | 20.83 | **28.19** | 31.16 | **0** | **0** | 247.8 | 22.4 | — | 59.13 |
| `a28` | active | **44.8** | 22.67 | **28.60** | 29.14 | **1** | 120 | 659.9 | 22.1 | **18.14** / 33.77 | 59.13 |
| `a30` | idle | **47.1** | 20.83 | **27.48** | 32.01 | **0** | **0** | 312.1 | 25.6 | — | 59.85 |
| `a30` | active | **47.0** | 21.86 | **28.07** | 30.93 | **1** | 120 | 673.4 | 18.8 | **18.83** / 33.26 | 59.86 |

## 4. Target Assessment

- **p95 ≤ 33.3 ms interim threshold:** **MET** on all 6 levels (idle `27.14–28.19 ms`, active `25.00–30.06 ms`, vs baseline up to `35.71 ms`).
- **60 FPS target:** **NOT MET** (sustained 44.8–55.3 FPS on Mali-G72 MP3 at native 1080×2340 `canvas_items`; CPU `_process` is only `0.23–0.81 ms`, so the remaining ~18–21 ms is Mali-G72 GPU fill-rate).
- **Input latency:** Improved from `26.2–30.9 ms` p50 down to **`16.6–18.8 ms`** p50 (~1 frame).
- **Memory:** Neutral (`50.87–59.86 MB`, ≤ 7.8 KB delta per 120 frames).
