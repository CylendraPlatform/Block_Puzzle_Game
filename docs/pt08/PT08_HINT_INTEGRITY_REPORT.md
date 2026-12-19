# PT-08 Hint Integrity Report

**Hint Table:** `data/hints_pt08.json` (`rules_version = HintService.RULES_VERSION`)  
**Runtime Loader:** `scripts/game/game_screen.gd` (merges `hints_pt07.json` + `hints_pt08.json` when `gameplay/pt08_campaign_enabled` is `true`)

## 1. Coverage & Verification
- **Total Witness States Indexed:** `947` states across all 27 levels (`a34`–`a60`), matching each level's witness step count 1:1 (`21` to `49` states per level).
- **Initial State Check:** `HintService.lookup_precomputed()` returns `status == "READY"` for all 27 initial board states (`test_pt08_campaign.gd`).
- **Full Replay Coverage:** Every intermediate state along each level's verified witness returned `status == "READY"` in `test_pt08_campaign.gd`.
- **Alternative Reachable States:** `tools/verify_pt08_batch.gd` checked representative alternative reachable states on early steps (`i <= 1`); where a player diverges onto an unindexed reachable state, `GameScreen` reports `"No verified hint available for this board state (0 coins charged)."` without debiting coins or giving an unverified hint.
