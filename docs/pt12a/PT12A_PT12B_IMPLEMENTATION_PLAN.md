# PT-12A — Proposed PT-12B Implementation Plan

**Status:** PROPOSAL ONLY — **STOP GATE ACTIVE** (Do not execute PT-12B without explicit Founder approval)

---

## 1. Strategic Goal
Transform the existing 60-level campaign from a technically valid but repetitive prototype-derived progression into a cohesive, varied, and engaging commercial campaign—without initiating another open-ended research lab or expanding to Levels 61–100.

---

## 2. Level-by-Level Disposition Recommendation (Levels 1–60)

| Disposition | Target Levels | Count | Rationale & Planned Action |
|---|---|---:|---|
| **Retain Unchanged** | `a01`–`a04`, `a08`–`a10`, `a21`, `a25`, `a28` | ~10–14 | Clean introductory and mid-campaign levels without consecutive duplicate footprints or severe pacing defects. |
| **Lightly Adjust** | `a05`–`a07`, `a11`–`a20` (W2), `a22`–`a24`, `a26`–`a27`, `a29`–`a30` | ~18–22 | Break consecutive `dims + gate_sides` streaks (`a05`–`a07`, `a22`–`a24`) and tighten W2 (`a11`–`a20`) turn-1 immediate exits (`init_ex` `1.2 -> <= 0.3`) while keeping core board sizes approachable. |
| **Substantially Redesign** | `a31`–`a60` (prioritizing the `15` Jaccard `1.000` pairs, `10` consecutive `B+L+R+T` pairs, and milestones `a40`, `a50`, `a60`) | ~24–30 | Eliminate universal multicolor-gate default (`30/30 -> <= 5/30` only where strategically justified); introduce varied 2–3 sided fixed-color gate topologies, distinct internal chamber/void silhouettes, and PT-10/PT-11 style front-loaded openings in W5–W6. |
| **Replace Only If Necessary** | Any W5–W6 level whose layout cannot support fixed-color routing without full rebuild | TBD (<= 6) | Prefer targeted redesign of existing slots; only replace from scratch if solver/hint verification fails on fixed-color conversion. |

---

## 3. Prioritized Execution Phases for PT-12B

1. **Phase 1 — Campaign UX & Navigation Fixes (0.5 day):**
   - Fix `CampaignMap` world-persistence on return from gameplay (`PT12A-F05`).
   - Fix world title pill overflow (`PT12A-F06`).
2. **Phase 2 — Worlds 1–3 Pacing & De-duplication (1.0 day):**
   - Tighten World 2 (`a11`–`a20`) immediate-exit looseness (`PT12A-F02`).
   - Break consecutive identical footprint/gate clusters in `a05`–`a07` and `a22`–`a30` (`PT12A-F04`).
3. **Phase 3 — Worlds 4–6 Redesign & De-duplication (2.5–3.0 days):**
   - Convert Worlds 4–6 (`a31`–`a60`) away from uniform `B+L+R+T` + 100% multicolor gates (`PT12A-F01`).
   - Break all `15` Jaccard `1.000` duplicate pairs.
   - Escalate W5–W6 opening difficulty (`a45`–`a60`, especially `a50` and `a60`) using front-loaded spatial constraints (`PT12A-F03`).
4. **Phase 4 — Verification & Device QA (1.0 day):**
   - Re-generate and Godot-replay-verify all 60 witnesses and hints.
   - Run `test_pt06b_progression_economy.gd`, `test_pt08_campaign.gd`, `test_rules.gd`, `validate_all.gd`, `test_services.gd`, `test_drag.gd`, and responsive layout checks.
   - Build diagnostic APK and verify on Samsung Galaxy M31.

---

## 4. Estimated Engineering Cost & Risks

- **Total Estimated Effort:** **5–6 engineering days** (bounded to Levels 1–60 and `CampaignMap` UX).
- **Key Risks & Mitigations:**
  - *Witness/Hint Staleness:* Every modified level must regenerate its witness and precomputed hints and pass Godot `PuzzleEngine` replay.
  - *Save Compatibility:* Level IDs (`a01`–`a60`) and save schema remain unchanged so existing player progress is preserved.
  - *Difficulty Calibration:* Automated metrics (`occ`, `init_ex`, `1mv_ex`, `min_steps`) guide structure, but final difficulty acceptance remains with Founder playtesting.

---

## 5. Stop Gate

**PT-12A is complete.** Execution of **PT-12B** is **BLOCKED** pending explicit Founder approval of this scope, level disposition plan, and engineering estimate.
