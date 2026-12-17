# PT-04 Economy Format Compatibility Analysis & Migration Proposal (`RV1-F03`)

## 1. Exact Format Comparison
- **Pre-RV1 (`e4f93d7`, `save_version: 1`):**
  - Checksum payload fields: `save_version`, `economy_version`, `seq`, `balance`, `rewarded_stars`, `chapter_rewarded`, `inventory`, `pending_reservations`, `ledger`.
  - Lacks `last_tx_id` and `delivered_hints`.
- **RV1 (`157562e`, `save_version: 1`):**
  - Checksum payload fields: all pre-RV1 fields **plus** `last_tx_id` and `delivered_hints`.

## 2. Fail-Closed Runtime Policy
- `EconomyStore.inspect_compatibility(text)` distinguishes `"pre_rv1_v1"` from `"corrupt"` and `"rv1_v1"`.
- On encountering `"pre_rv1_v1"`, `EconomyStore._load()` fails closed (`read_only = true`, `last_error = "incompatible_pre_rv1_format"`), **never** resets the wallet to `100` coins, and **never** silently migrates live player data without explicit Founder authorization.

## 3. Proposed Versioned Migration (For Founder Approval)
- Bump `SAVE_VERSION` to `2` if live migration is authorized, or run `EconomyStore.dry_run_migrate_pre_rv1(text)` (verified on synthetic copies in `test_pt04_rv1_entry.gd`) which:
  1. Preserves `seq`, `balance`, `rewarded_stars`, `chapter_rewarded`, `inventory`, `pending_reservations`, and `ledger`.
  2. Sets `last_tx_id` from the latest ledger entry (or `"migrated_pre_rv1"`).
  3. Initializes `delivered_hints = {}` and recomputes the RV1 SHA-256 `checksum`.
