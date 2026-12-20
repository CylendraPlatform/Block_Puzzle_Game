# PT-12A — Campaign Quality & Progression Audit

**Phase:** PT-12A (Read-Only Audit)  
**Project:** Blockscapes (`CylendraPlatform/Block_Puzzle_Game`)  
**Engine:** Godot 4.7.2  
**Branch / Commit:** `feat/pt-11-opening-sequence-difficulty` @ `517cdfdba68b6da00fe17a1ddccb59236517a1af`  
**Audit Scope:** Existing 60-level commercial campaign (`a01`–`a60`), progression/economy integrity, and campaign UX.

---

## Executive Summary

### 1. Current Campaign Readiness
- **Technical Integrity: PASS (0 P0 Defects).** All 60 campaign levels (`a01`–`a60`) have valid schemas, verified solution witnesses, and precomputed hints. Automated progression and economy checks (`test_pt06b_progression_economy.gd` and `test_pt08_campaign.gd`) pass with exit code `0`.
- **Player Experience & Pacing: NOT READY FOR RELEASE (Multiple P1 Defects).** While mechanically functional, the 60-level campaign exhibits severe structural and gate-topology repetition in Worlds 4–6 (`a31`–`a60`), a pacing dip in World 2 (`a11`–`a20`), and a difficulty plateau from Level 31 to Level 60.

### 2. Top Five Problems
1. **P1 — Severe Structural & Gate Repetition in Worlds 4–6 (`a31`–`a60`):** `30/30` levels in Worlds 4–6 include multicolor gates (`multi_gates = 10` per world), `15` level pairs share a **Jaccard similarity of `1.000`** on structural fingerprints, and almost all share `7x7` or `8x8` `B+L+R+T` four-sided gate topologies (`10` consecutive identical `dims + gate_sides` pairs in Worlds 4–6).
2. **P1 — World 2 (`a11`–`a20`) Pacing Regression / Immediate-Exit Looseness:** Average immediate exits jump from `0.2` in World 1 to `1.2` in World 2, and initial legal moves jump from `16.5` to `35.2` (with `26.0` average free cells and `2.1` one-move exits), making World 2 looser than World 1.
3. **P1 — Worlds 4–6 Difficulty Plateau (`a31`–`a60`):** Initial occupancy (`0.644 -> 0.640 -> 0.670`), average free cells (`14.9 -> 14.9 -> 15.2`), and initial legal moves (`13.3 -> 12.8 -> 12.9`) plateau across 30 levels rather than escalating toward Level 60, and lack PT-10/PT-11 style front-loaded openings.
4. **P2 — Consecutive Rectangular Clusters in Worlds 1–3 (`a01`–`a30`):** Consecutive levels share identical footprints and gate sides (`a05`–`a07` on `6x6 B+L+R+R+T`; `a22`–`a24` on `7x7 B+B+L+R+T`), alongside high structural similarity (`a20 <-> a22` at `0.947`, `a11 <-> a19` at `0.933`, `a05 <-> a06` at `0.933`). World 3 also retains `2` cycling gates.
5. **P2/P3 — Campaign Map UX Polish:** Previously observed on Galaxy M31 (`PT08-F03`), long world titles (such as `World 5 — Interdependent Reasoning (41–50)`) overflow the `CampaignMap` title pill width, and exiting a level back to `CampaignMap` resets the map view to World 1 rather than staying on the played world.

### 3. Highest-Value Improvements
1. **De-duplicate & Differentiate Worlds 4–6 (`a31`–`a60`):** Replace `B+L+R+T` + mandatory multicolor-gate defaults with varied fixed-color gate topologies (2–3 gates, asymmetric placements) and distinct internal void/chamber silhouettes.
2. **Introduce Front-Loaded Openings in Milestone / Late Levels:** Apply PT-10 (`P10-A`) and PT-11 (`P11-A`/`P11-B`) provisional design insights—higher initial occupancy and multi-step opening locks—to World 5–6 milestones (`a50`, `a55`–`a60`).
3. **Tighten World 2 (`a11`–`a20`) Immediate Exits:** Reduce trivial `init_ex` (`1.2`) and excessive free space (`26.0`) in World 2 so progression from World 1 feels smoother.
4. **Fix `CampaignMap` UX Friction:** Preserve the last-played world on return from gameplay and wrap/truncate or widen the world title pill.

### 4. Recommended Next Implementation Scope (PT-12B)
- **Retain Unchanged:** Majority of World 1 (`a01`–`a10`, with light de-duplication check on `a05`–`a07` if desired) and verified non-duplicate levels in World 3 (`a21`–`a30`).
- **Lightly Adjust:** World 2 (`a11`–`a20`) immediate-exit tightness and consecutive duplicate clusters in Worlds 1–3 (`a05`–`a07`, `a22`–`a24`).
- **Substantially Redesign:** Repeated Jaccard `1.000` / uniform `B+L+R+T` multicolor levels in Worlds 4–6 (`a31`–`a60`), prioritizing milestone levels (`a40`, `a50`, `a60`) and consecutive pairs.
- **UX Polish:** `CampaignMap` world persistence and title pill layout.

### 5. Estimated Effort & Risks
- **Estimated Effort:** ~4–6 engineering days (1 day UX & World 2 adjustments, 2–3 days Worlds 4–6 targeted redesign & witness/hint generation, 1 day full Godot regression + Galaxy M31 verification).
- **Primary Risks:** Modifying level files invalidates precomputed witnesses/hints (mitigated by re-running solver + Godot replay verification); changing board/gate topologies could affect star/move budgets (mitigated by preserving save-slot compatibility and running `test_pt06b_progression_economy.gd` and `test_pt08_campaign.gd`).

---

## World-by-World Snapshot (Observed Metrics)

| World | Levels | Avg Occ | Avg Free Cells | Avg Init Moves | Avg Init Exits | Avg 1-Move Exits | Avg Witness Steps | Avg Non-Exit Moves | Avg Multi-Move Pieces | Multicolor Gates | Cycling Gates | Levels w/ Voids |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| W1 | `a01`–`a10` | 0.340 | 19.7 | 16.5 | 0.2 | 1.1 | 11.7 | 6.8 | 1.8 | 0 | 0 | 0/10 |
| W2 | `a11`–`a20` | 0.341 | 26.0 | 35.2 | 1.2 | 2.1 | 15.8 | 8.2 | 2.1 | 0 | 0 | 0/10 |
| W3 | `a21`–`a30` | 0.408 | 26.9 | 35.7 | 0.5 | 1.7 | 26.5 | 15.7 | 4.4 | 2 | 2 | 0/10 |
| W4 | `a31`–`a40` | 0.644 | 14.9 | 13.3 | 0.0 | 0.3 | 31.8 | 20.5 | 6.2 | 10 | 0 | 10/10 |
| W5 | `a41`–`a50` | 0.640 | 14.9 | 12.8 | 0.0 | 0.1 | 36.1 | 24.9 | 6.9 | 10 | 0 | 10/10 |
| W6 | `a51`–`a60` | 0.670 | 15.2 | 12.9 | 0.0 | 0.6 | 38.4 | 24.5 | 7.4 | 10 | 0 | 10/10 |

Full per-level inventory is recorded in [PT12A_LEVEL_INVENTORY.csv](file:///D:/Block_Puzzle_Game_AG/docs/pt12a/PT12A_LEVEL_INVENTORY.csv).

---

## Deliverable Index
1. [PT12A_CAMPAIGN_AUDIT.md](file:///D:/Block_Puzzle_Game_AG/docs/pt12a/PT12A_CAMPAIGN_AUDIT.md) — Executive summary & campaign readiness
2. [PT12A_LEVEL_INVENTORY.csv](file:///D:/Block_Puzzle_Game_AG/docs/pt12a/PT12A_LEVEL_INVENTORY.csv) — Complete 60-level structural and solver metrics
3. [PT12A_REPETITION_MATRIX.md](file:///D:/Block_Puzzle_Game_AG/docs/pt12a/PT12A_REPETITION_MATRIX.md) — Structural similarity, consecutive clusters, and gate-topology repetition
4. [PT12A_DIFFICULTY_PROGRESSION.md](file:///D:/Block_Puzzle_Game_AG/docs/pt12a/PT12A_DIFFICULTY_PROGRESSION.md) — Pacing analysis across Worlds 1–6 and PT-10/PT-11 comparisons
5. [PT12A_GAMEPLAY_INTEGRITY.md](file:///D:/Block_Puzzle_Game_AG/docs/pt12a/PT12A_GAMEPLAY_INTEGRITY.md) — Schema, witness, hint, progression, and economy verification
6. [PT12A_FINDINGS_REGISTER.md](file:///D:/Block_Puzzle_Game_AG/docs/pt12a/PT12A_FINDINGS_REGISTER.md) — Prioritized P0–P3 findings register
7. [PT12A_PT12B_IMPLEMENTATION_PLAN.md](file:///D:/Block_Puzzle_Game_AG/docs/pt12a/PT12A_PT12B_IMPLEMENTATION_PLAN.md) — Bounded PT-12B remediation plan & Founder stop gate
