# PT-12B1 — Level Design Report (Levels `a31`–`a35`)

**Branch:** `feat/pt-12b1-levels-a31-a35` (from `517cdfdba68b6da00fe17a1ddccb59236517a1af`)  
**Scope:** Levels `a31`–`a35` only (`a01`–`a30` and `a36`–`a60` preserved untouched)

---

## 1. Design Objectives & Structural Identity

Each level in `a31`–`a35` was redesigned from the ground up with **fixed-color gates only** (`0` multicolor gates, `0` cycling gates) and **no identical grid + gate-side topology across consecutive levels**:

| Level | Name | Dims | Playable | Voids / Walls | Gate Topology (Fixed-Color) | Intended Experience |
|---|---|---|---:|---|---|---|
| `a31` | Alcove Lock | `6x6` | 29 | 6 voids, 1 wall | `B+L+R` (3 gates: Yellow, Red, Blue) | Introduce a meaningful opening dependency (`3` moves before 1st exit) |
| `a32` | Pocket Staging | `7x6` | 35 | 6 voids, 1 wall | `L+R+T` (3 gates: Red, Yellow, Green) | Add constrained staging space with tight pocket routing |
| `a33` | Split Corridor | `7x7` | 41 | 7 voids, 1 wall | `B+R+T+T` (4 gates: Green, Purple, Blue, Red) | Combine spatial dependencies with central spine geometry (`move_budget: 56`) |
| `a34` | Interlock Chambers | `8x7` | 42 | 12 voids, 2 walls | `B+L+R+T` (4 gates: Blue, Red, Green, Yellow) | Multi-piece planning across twin chambers (`5` moves before 1st exit) |
| `a35` | Mastery Citadel | `7x7` | 43 | 6 voids, 0 walls | `B+R+R+T` (4 gates: Blue, Green, Yellow, Red) | High-occupancy (`86.0%`) mastery challenge (`7` moves before 1st exit) |

---

## 2. Before / After Comparison (`a31`–`a35`)

| Level | Before Gate Sides | After Gate Sides | Before Multicolor Gates | After Multicolor Gates | Before Occ | After Occ |
|---|---|---|---:|---:|---:|---:|
| `a31` | `B+L+R+T` | `B+L+R` | 1 | **0** | 0.737 | **0.793** |
| `a32` | `B+B+R+T` | `L+R+T` | 1 | **0** | 0.644 | **0.800** |
| `a33` | `B+L+R+T` | `B+R+T+T` | 1 | **0** | 0.739 | **0.805** |
| `a34` | `B+L+R+T` | `B+L+R+T` | 1 | **0** | 0.549 | **0.810** |
| `a35` | `B+L+R+T` | `B+R+R+T` | 1 | **0** | 0.650 | **0.860** |

---

## 3. Campaign Navigation Fixes Included in Scope

1. **World Persistence on Return ([campaign_map.gd](file:///D:/Block_Puzzle_Game_AG/scripts/ui/campaign_map.gd)):** Added `static var _sticky_world_idx: int = -1` updated on `_switch_world` and `_on_level_pressed`, restored in `refresh()`, and cleared on `_on_back()` so exiting a level returns to the played world rather than snapping back to World 1.
2. **World 4–6 Title Pill Sizing ([campaign_map.gd](file:///D:/Block_Puzzle_Game_AG/scripts/ui/campaign_map.gd)):** Extended `WORLD_NAMES` with concise titles (`Bottleneck Mastery`, `Interdependent Paths`, `Multi-Step Mastery`) and enabled `AUTOWRAP_WORD_SMART` on `_world_title_lbl`.
