# PT-15B Sequential Color-Completion Gate — Rule Specification

**Prototype Level:** `levels_v2/pt15b/p15b_01.json` ("Sequential Vault")  
**Branch:** `feat/pt-15b-sequential-color-gate-proto`  
**Baseline:** `b500be6f63922ca4be7a555aaa5e8414b8a76884`

## 1. Engine Audit & Data-Driven Rule Definition
- **Engine Support:** `PuzzleEngine` (`scripts/core/puzzle_engine.gd`), `Conditions` (`scripts/core/conditions.gd`), `PuzzleState` (`scripts/core/puzzle_state.gd`), `GateRules`, `GateLook`, and `HintService` already support `unlock_when` with `{"event": "color_exits_at_least", "color": "<color>", "count": <N_c>}` without modifying core puzzle rules or save/economy schemas.
- **Precise Definition of "Full Color Completion":** Given a level where color `c` has `N_c` active pieces in `definition["pieces"]`, color `c` is complete if and only if `int(state.event_counters.get(c, 0)) >= N_c` (i.e., every piece of color `c` has exited the board). Exiting `< N_c` pieces does not satisfy the condition.

## 2. Sequential Gate Chain (`p15b_01`)
1. **Start State (`t=0`):** Exactly one gate (`g_red`, `top: 2..4`, `red`) is `"open"`. All other gates (`g_blue`, `g_green`, `g_yellow`) are `"locked"`.
2. **Unlock Chain:**
   - Completing `red` (`3/3` exits) unlocks **only** `g_blue` (`right: 2..4`, `blue`).
   - Completing `blue` (`3/3` exits) unlocks **only** `g_green` (`bottom: 2..4`, `green`).
   - Completing `green` (`2/2` exits) unlocks **only** `g_yellow` (`left: 2..4`, `yellow`).
3. **Persistence & Monotonicity:** Previously unlocked gates remain `"open"`.
4. **Undo, Restart & Hints:** `PuzzleState` tracks `gates` and `event_counters`; `PuzzleSessionV2.undo()` and `restart()` restore gate locks and color counts cleanly. `HintService.state_key(state)` includes `gates` and `event_counters`, so hints never suggest exits through locked gates.
5. **Visual Indicators:** `BoardViewV2` / `GateLook` displays padlocks on locked gates and an instruction card listing each locked gate's required color and live progress (`0 so far` -> `N_c`).
