# PT-03 Economy Transaction Architecture

**Status:** Approved for PT-03 (`CL-1 Light`, HIGH-risk persistence)  
**Location:** `user://campaign/economy_journal.json` (with `.bak` backup)  
**Separation:** Strictly isolated from Classic (`user://progress_v2.save`), entitlements (`user://entitlements.save`, format 2), and QA stores (`user://challenge_qa/`, `user://advanced_qa/`).

## 1. Single-Journal Recoverable Design

Independent atomic writes across separate wallet, ledger, and reward files cannot provide cross-file atomicity. Therefore, `EconomyStore` persists all offline commercial economy state in a single authoritative JSON journal (`user://campaign/economy_journal.json`) written through `AtomicFile`:

- `save_version`: `1` (unsupported newer versions fail closed with `read_only = true` and zero writes)
- `economy_version`: `"1.0.0"`
- `seq`: monotonically increasing transaction sequence number
- `balance`: non-negative integer coin balance (initialized once at `100` for a fresh commercial campaign)
- `rewarded_stars`: `{level_id: int}` tracking highest rewarded star tier (`0..3`) per level
- `chapter_rewarded`: `{chapter_id: bool}` tracking one-time chapter completion bonuses (`+50`)
- `inventory`: `{"extra_time": int, "freeze_timer": int}`
- `pending_reservations`: `{tx_id: {"item": str, "amount": int, "level_id": str, "effect_delivered": bool}}` for in-flight booster activation before settlement/release
- `delivered_hints`: `{request_id: {"level_id": str, "state_key": str, "action": dict, "steps_to_win": int, "delivered": bool}}` for idempotent hint delivery
- `ledger`: **bounded rolling audit log** retaining up to the latest `2,000` entries (`MAX_LEDGER_ENTRIES = 2000`) of `{seq, tx_id, kind, delta, balance_after, meta}`. Authoritative idempotency state (`rewarded_stars`, `chapter_rewarded`, `delivered_hints`, `balance`, `inventory`) is stored independently of the ledger so compaction never loses idempotency.

## 2. Recovery & Crash Semantics

1. **No automatic `.tmp` promotion:** Following commercial recovery policy, `AtomicFile.read_valid()` ignores `.tmp` files; an interrupted write never becomes confirmed balance or inventory on cold restart.
2. **Primary + `.bak` validation:** On `open()`, `EconomyStore` validates `save_version`, `seq`, required fields, and SHA-256 checksum. If primary is corrupt or missing, valid `.bak` is recovered.
3. **Idempotent reward reconciliation (`RewardEngine`):**
   - `ProgressStore` commits level completion first (`user://campaign/progress_v2.save`).
   - `RewardEngine.reconcile(progress_store, catalog)` computes positive star-tier deltas (`1★=10`, `2★=+5`, `3★=+10`) and chapter completion bonuses (`+50`) against `rewarded_stars` and `chapter_rewarded`.
   - If the process crashes after `ProgressStore` commit but before `EconomyStore` commit, the next cold restart reconciles the unclaimed confirmed reward automatically without duplicate credit.
4. **Safe purchase & booster reservation:**
   - Purchasing a booster debits `balance` and increments `inventory` in one atomic journal commit.
   - Activating a booster reserves 1 unit (`reserve`); winning/committing settles it (`settle`), while backing out before first input or cancelling releases it (`release`).
   - Hints never debit coins on failed, `UNKNOWN`, cancelled, or stale-state outcomes.
