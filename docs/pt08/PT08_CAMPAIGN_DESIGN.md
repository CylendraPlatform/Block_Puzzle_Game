# PT-08 Campaign Design (Levels 34–60)

**Branch:** `feat/pt-08-advanced-campaign-34-60`  
**Base Commit:** `86c940546b1ea01670e0b9345cfb48c7736368f6` (`feat/pt-07b-strategic-puzzle-depth`)  
**Status:** Engineering Complete (Founder Gameplay Acceptance Pending)

## 1. Mission & Design Philosophy
PT-08 expands the Blockscapes commercial campaign from 33 to 60 levels (`a34`–`a60` in `levels_v2/pt08/`). Following Founder feedback on PT-07B (`a31`–`a33`) that perceived difficulty gains were modest, PT-08 eliminates trivial immediate-exit starts (`init_exits == 0`), uses 100% fixed-color gates (zero cycling-gate waiting), and requires multi-move piece displacement (`multi_move_pieces >= 2..4`), shared staging space, and gate/counter ordering dependencies.

## 2. World Architecture (60-Level Commercial Catalog)
Enabled via `gameplay/pt08_campaign_enabled` in `CampaignCatalog._default_commercial_chapters()` (`scripts/core/campaign_catalog.gd`):
- **Worlds 1–3 (`a01`–`a30`)**: Preserved unmodified Alpha-30 campaign.
- **World 4 — Bottleneck Mastery (31–40)** (`ch-04-bottlenecks`): Integrates PT-07B `a31`–`a33` and PT-08 Batch A `a34`–`a40`. Milestone challenges: `a33` (`move_budget: 56`, non-blocking) and `a40` (`move_budget: 52`, non-blocking).
- **World 5 — Interdependent Reasoning (41–50)** (`ch-05-interdependent`): PT-08 Batch B `a41`–`a50`, introducing 2-step counter-locked gates (`counter.remaining = 2` with `trigger` pairs) and tighter staging corridors. Milestone challenge: `a50` (`move_budget: 64`, non-blocking).
- **World 6 — Multi-Step Mastery (51–60)** (`ch-06-mastery`): PT-08 Batch C `a51`–`a60`, culminating in **Level 60 (`a60`, Citadel Vault)** (`53` playable cells, `49` witness steps, `33` non-exit moves, `8` displaced pieces, `move_budget: 72`, non-blocking).

## 3. Feature Flag & Compatibility
- `gameplay/pt08_campaign_enabled` defaults to `false` in `project.godot` so Alpha-30 30-level and PT-07 3-level regression gates remain unaffected.
- In the diagnostic APK (`custom_features="player_diag"`), `CampaignMap` and `GameScreen` unlock `a31`–`a60` directly for Founder playtesting while normal player progression enforces sequential unlock across all 60 levels (`test_pt08_campaign.gd`).
