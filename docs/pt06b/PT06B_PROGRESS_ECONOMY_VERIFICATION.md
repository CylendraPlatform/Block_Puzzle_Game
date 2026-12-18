# PT-06-B — Progression & Economy Integrity Verification (WP-B5)

**Verdict:** PASS  
**Date:** 2026-12-18  
**Test Script:** `test/test_pt06b_progression_economy.gd` (isolated `user://test_pt06b_econ/` + isolated `APPDATA`)

## 1. Verification Summary

| Check | Requirement | Result | Evidence |
|---|---|---|---|
| 1. Campaign route access | All 30 levels (`a01`–`a30`) accessible via `CampaignCatalog.COMMERCIAL` | PASS | `levels.size() == 30`, `chapters.size() == 3`, all 30 `.json` files verified present |
| 2. Sequential unlock | Completing level `i` unlocks `i+1` across all 30 levels & 3 chapter boundaries | PASS | `a01` playable initially, `a02` locked; each completion unlocks exact next level |
| 3. Stars & rewards | Stars & coins reflect actual challenge results | PASS | 3-star clears credit +25 coins; 2-star soft-miss clears (`a10`, `a19`, `a20`, `a30`) credit +15 coins |
| 4. Anti-duplication | Replaying a level cannot duplicate rewards; upgrading stars pays delta only | PASS | Replay at same stars pays `0` delta; `a19` 2→3 star upgrade pays delta only, then `0` on replay |
| 5. Hint debit | Hints debit `EconomyConfig.HINT_COST` (`30`) coins accurately | PASS | `spend_hint("a01")` returns `status="ok"`, balance `820 -> 790` |
| 6. Save / reload | Reloading `ProgressStore` & `EconomyStore` preserves stars, unlocks, balance | PASS | Reopened stores match `balance=790`, `a01=3 stars`, `a30=2 stars`, `unlocked=30` |
| 7. Optional challenge miss | `hard_fail=false` challenge misses do not block mandatory progression | PASS | 2-star soft-miss on `a10`, `a19`, `a20` unlocks `a11`, `a20`, `a21` respectively |
| 8. Route isolation | No Classic mode or diagnostic routes leak when `DevAccess` is disabled | PASS | `alpha30_preview`, `depth_pilot`, `gate_proto`, `chapter1`, `advanced_qa`, `challenge_qa` all fail closed |

## 2. Defect Found & Fixed During WP-B5

- **Finding:** `ProgressStore.unlocked(campaign)` and `ProgressStore.stars(campaign, level_id)` previously called `_campaign(campaign)`, which mutated `campaigns[campaign]` in memory on read-only queries. When called before the first `record_confirmed_completion` on a campaign, `_persisted_matches_current_campaigns()` detected a mismatch between in-memory `campaigns` and disk `campaigns` and locked the store `read_only` (`stale_conflict`).
- **Fix (`scripts/core/progress_store.gd`):** Made `unlocked()` and `stars()` pure non-mutating reads. Verified with `test_pt06b_progression_economy.gd`, `test_progress_store.gd`, `test_save_foundation.gd`, and `test_pt06a_rv1_consistency.gd` (all 0 failures).
