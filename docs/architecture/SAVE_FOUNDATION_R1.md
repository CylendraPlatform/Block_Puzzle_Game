# R1 Save Foundation

Status: draft for owner review. Scope: persistence only. This PR adds no wallet, boosters,
economy, real IAP, ads or remote analytics. It does not change the Classic 100 level
definitions, puzzle mechanics, the solver, level design, release signing or the
`gameplay/engine` flag. No save format changes, so no migration runs.

## 1. What changed

| Area | Before R1 | After R1 |
|---|---|---|
| Shared helper | none (ProgressStore had its own atomic writer) | `scripts/core/atomic_file.gd` (`AtomicFile`), used by all four writers below |
| `progress_v2.save` / `progress.save` via ProgressStore | atomic, seq-based recovery | same semantics; the writer now calls `AtomicFile.write`. Fault seam is `"<file>:<step>"` |
| `progress.save` via Catalog (live Classic route, legacy engine) | `FileAccess.open(WRITE)` in place. Two writes per win (`save_unlocked`, then `set_stars`). `save_unlocked` could lower `unlocked` | atomic. One write per win (`Catalog.record_win`). `unlocked` never decreases, stars only go up, and nothing is written when nothing changed. Errors are returned. Reads fall back to a valid `.bak` (R1-F01) |
| `settings.save` | written in place, errors ignored | atomic. `save()` returns `Error` and sets `last_save_error`. Load falls back to `.bak` |
| `entitlements.save` | written in place, errors ignored | atomic. A grant returns `Error`. `purchase_result(id, success)` is `true` only for a grant confirmed on disk (R1-F02); an unconfirmed one reports `false` and `simulated_unconfirmed`. Load falls back to `.bak` through the same fail-closed classification |
| Progress interface | callers opened isolated stores themselves | `Progress.store_for(campaign)`: Classic gets the main store; Chapter 1 and Gate Prototype get their own folders; anything else gets `null` |
| Win label (legacy route) | always "N / 3 Stars" | "N / 3 Stars (save not confirmed)" when the save was not confirmed |

The `progress.save` format is unchanged. Its read path changed in R1-F01: every Catalog read
(`load_progress`, `load_unlocked`, `get_stars`, and the read inside each write) uses validated
primary-then-`.bak` recovery. Older binaries still read the primary only. `test_progress_store`
models them with the pre-R1 `catalog.gd`, frozen byte for byte in
`test/fixtures/legacy/catalog_pre_r1.gd.txt`: sha256
`77f6d40ea81c690b6f95d929d8ce22f63f2c3173ac719ea984d5a41934adfea0`, byte-identical (`cmp`) to
`scripts/core/catalog.gd` at `main` `527ab5c` and at the R1 base `f6daeaa^`; that file was last
changed on main by `9e7b710` (Phase D). The `.txt` extension keeps Godot from registering a
second `class_name Catalog`.
- During R1-F01, `test_progress_store` failed once ("reproduced: with progress.save absent the
  legacy Catalog shows no progress"), because it compiled the live Catalog, which now reads the
  `.bak`. Only the source the model is compiled from changed. That assertion and its expected
  value are unchanged.
- Added checks: the live Catalog reads exactly what the pre-R1 Catalog reads for the same four
  primary-only files, and in the same crash layout it recovers the `.bak` (unlocked 36).

**Validation (R1-F01 review).** A copy counts as valid only when it has the shape the game ever wrote:
- Classic progress (`Catalog.is_valid_progress`): a JSON object, `unlocked` a whole number from 0 to 10^9,
  `stars` (absent before Phase D) an object of whole numbers in the same range.
- Entitlements (`IAP.is_valid_entitlements`): a JSON object with at least one of `format`,
  `entitlements`, `coins` (so `{}` is invalid); `format` (absent in format 1) a
  number, `entitlements` an object, `coins` a number or an object. Values still go through the
  fail-closed classification, so a valid shape can never yield `VERIFIED_PURCHASE`.

Malformed copies are never loaded and never copied to `.bak`. Both writers of `progress.save`
(Catalog and ProgressStore's startup resync) use `Catalog.is_valid_progress` and call
`AtomicFile.keep_invalid` first.

## 2. Write ordering (`AtomicFile.write`)

1. Write `X.tmp`, flush, check the file error, then read it back. It must equal the text
   byte for byte.
2. If the current `X` exists and passes `is_valid`, copy it to `X.bak`. `X` stays in place.
   A corrupt `X` is never copied over a good `X.bak`.
3. Rename `X.tmp` over `X`.
4. Read `X` back. It must equal the text.

The function returns `OK` only after step 4. Any other result is a failure, and every caller
reports it: a push_warning, an `Error` return, the win label, or `simulated_unconfirmed`. The wording is "not confirmed", never "not saved": after a failure the disk holds either the previous state or the new one (see `after_rename`), never a mix.

The live file is never deleted or moved first, so an older binary that only reads `X` never
finds it missing.

Platform note: rename is atomic on POSIX (Android). On Windows (desktop dev only), Godot's
rename replaces the target but is not documented as atomic.

## 3. Recovery semantics, per file

| File | Reader | Order | `.tmp` used? | On total failure |
|---|---|---|---|---|
| `progress_v2.save` | ProgressStore | primary, `.bak`, `.tmp` by highest valid checksummed `seq`, then max-merged with `progress.save` (+`.bak`/`.tmp`) | yes, only if its checksum and seq validate | legacy merge, else a fresh state (warning recorded) |
| `progress.save` | Catalog (legacy route) | primary, `.bak` (validated, R1-F01) | no | `load_source = "unreadable"`, defaults in memory only, warning. Nothing on disk changes on load. Before the next write replaces an invalid copy, its exact bytes are kept as `progress.save[.bak].unreadable-<sha256>`; if that copy fails, the write is refused. At startup the `Progress` autoload rewrites `progress.save` from v2 only when it differs from v2 (with v2 empty, unreadable copies are left byte-identical); that rewrite also keeps the invalid copies' bytes first |
| `settings.save` | Settings | primary, `.bak` | no | defaults |
| `entitlements.save` | IAP | primary, `.bak` (validated shape) | no | nothing granted |

**Self-healing.**
- ProgressStore rewrites the primary after recovering from `.bak` or `.tmp`. If that rewrite
  fails, the recovered state is still returned and the `.bak` is not touched.
- Catalog, Settings and IAP do not rewrite on load. The next successful save replaces the
  damaged primary. Because a damaged primary is never copied to `.bak`, that write leaves the
  valid `.bak` untouched, and it builds on the recovered state.
- Catalog keeps the bytes of any invalid copy before a write replaces it (see table), so an
  unreadable save is never silently reset or destroyed. ProgressStore's migration max-merges
  `progress.save`, `.tmp` and `.bak`, so it recovers the same progress Catalog does.

**Repeated recovery** is idempotent. A second load of the same files gives the same state and
writes nothing (tested by md5).

**Unconfirmed writes are never applied.** `read_valid` never reads `X.tmp`, because the caller
of that write was already told it failed. ProgressStore is the exception: it may adopt a
`.tmp`, but only one carrying a valid checksum and a higher `seq`.

**`after_rename` is a conservative failure.** If the process stops after the rename but before
the confirmation, the new data is on disk, but the caller was told the save failed.
- The next load sees the new data (no rollback).
- A retry writes the same state again (no duplicate effect: Catalog and ProgressStore merges
  are max/upgrade-only; IAP grants are not retried automatically).
- IAP: `purchase_result` reports `false` and the grant is marked `unconfirmed_grant(id)`. It
  applies for the session; the Settings button shows "Not saved: retry", never "Test-owned".
  A retry that is confirmed reports `true` and clears the mark.

## 4. Schema compatibility matrix

No schema changes. Fixtures in `test/fixtures/saves/` are byte-level copies of each historical
format, and their sha256 hashes are recorded below.

| Fixture | Format | sha256 (prefix) | Result under R1 |
|---|---|---|---|
| `legacy_progress.save` | Catalog v1 `{"unlocked":36,"stars":{...}}` | `5590c950` | ProgressStore migrates exactly (unlocked 36, stars 3/2/1); file bytes unchanged. Catalog loads it unchanged |
| `progress_v2.save` | v2 (save_version 2, seq 2, checksum) | `097c1d57` | loads as `primary`, Classic + Chapter 1 intact, no write |
| `settings_pre_gp1.save` | settings without `appearance` | `6ca563ec` | loads; appearance = default; no write |
| `settings_gp1.save` | settings with `appearance` | `1811fca2` | loads unchanged |
| `entitlements_format1.save` | format 1 (bool entitlements, int coins) | `78a3a3c5` | `LEGACY_UNVERIFIED`, not honoured, 600 legacy coins, 0 spendable; no write |
| `entitlements_format2.save` | format 2 (provenance) | `79cc36ed` | `test_only` kept; an on-disk `verified_purchase` claim loads as `LEGACY_UNVERIFIED` (SEC-IAP-001) |

**Downgrade.** An older build reads the same files. The `.bak` and `.tmp` siblings are ignored
by older Catalog, Settings and IAP code.

## 5. Failure-injection results (`test/test_save_foundation.gd`, 223 checks)

Steps: `open` (before the tmp file is created), `mid_tmp` (during the tmp write), `after_tmp`
(after the flush, before replacement), `mid_backup` / `after_backup` (during the backup and
replacement), `after_rename` (after replacement, before confirmation), recovery, and repeated
recovery.

| Scenario | Result |
|---|---|
| AtomicFile, every step, existing file | failure reported. The previous file is the committed copy, except `after_rename`, where the new one is. The next save succeeds with a valid `.bak` |
| AtomicFile, every step, first save (tested separately from replacement) | nothing half-written is ever read. `mid_backup` has no backup to make, so the save completes |
| Backup failure with a valid save present | the fault is really injected (a torn `.bak` is on disk) and reported; the previous save stays committed; the next save replaces the torn `.bak`. A real copy failure (a directory in the `.bak` path) is also reported, with the previous save untouched |
| Crash after replacement, before confirmation (`after_rename`) | AtomicFile, ProgressStore, Settings and IAP each report failure ("not confirmed"). The new state is committed and is what every reload returns; the older `.bak` (lower `seq` for ProgressStore) never wins. Retries are idempotent: same bytes, same progress, an IAP grant present exactly once |
| Torn primary / torn `.bak` / leftover `.tmp` | `.bak` is used. A torn primary is never copied over a good `.bak`. Both torn: nothing is accepted. `.tmp` is never applied |
| ProgressStore, each step for both `progress_v2.save` and `progress.save` | failure reported. Relaunch keeps every completion; a second relaunch is stable |
| ProgressStore recovery interrupted (self-heal cannot create its tmp) | full progress returned, `.bak` byte-identical. The next load heals; the third load is md5-identical (idempotent) |
| Catalog `record_win` at every step + retry | failure reported, previous file untouched (or the confirmed win kept after `after_rename`). The retry saves exactly once. A repeated or worse win writes nothing / lowers nothing |
| Catalog recovery (R1-F01) | corrupt primary + valid `.bak` holding the historical fixture: unlocked 36 and stars 3/2/1 load from the backup, repeatedly, with nothing written. The next win builds on it (unlocked 37, stars kept), never overwrites the `.bak`, and keeps the corrupt bytes. Missing primary: backup used. Parseable-but-malformed primary: backup used. Both invalid: `unreadable`, defaults in memory, no disk change on load; the bytes of both copies are kept exactly once; if keeping fails, the save is refused. ProgressStore migration of the same layout gives the same progress. Startup resync: never copies a malformed primary over the valid `.bak`; over two unreadable copies it keeps both first (or, with v2 empty, writes nothing) |
| Catalog validation | 11 malformed shapes rejected (including `1e30`); 4 historical shapes accepted (`{"unlocked": n}` from before Phase D, empty stars, floats such as `36.0`, the fixture) |
| IAP purchase result (R1-F02) | `after_tmp` (before rename) and `after_rename` (before confirmation), for `remove_ads` and `coins_small`: `purchase_result` is `false`, `simulated_unconfirmed`. The flag is set before `products_changed` and `purchase_result` fire. The grant applies in memory, marked unconfirmed. On reload: absent after `after_tmp`, present after `after_rename`; legacy records stay unverified. The retry reports `true`. Release build: still blocked. Settings shows "Not saved: retry", then "Test-owned" |
| Entitlement validation | 5 malformed shapes rejected (including `{}`) (the backup loads, fail-closed); formats 1 and 2 accepted |
| Test completeness | 17 sections, each ending with a sentinel that `_run` checks (17 checks), plus a total-count check (222 checks before it: 205 behavioural + 17 sentinels; 223 printed including itself). Mutation-tested: an injected early return and an injected script error in `_settings` each fail the run (exit 2, naming the section) |
| `AtomicFile.keep_invalid` | a different file already under the kept name is never overwritten (`ERR_ALREADY_EXISTS`, write refused, original intact); a torn `.part` from a crash is never trusted (copy goes to `.part`, is verified, then renamed); repeated preservation adds and changes nothing; a real copy failure refuses the write with both originals intact; on the startup resync the failure is recorded in the store warnings and `progress.save` is not rewritten |
| Settings screen, live | the screen built by its own `_ready`, driven by a real `pressed` signal: `after_rename` shows "Not saved: retry" (enabled), the confirmed retry "Test-owned" (disabled); a release build builds no purchase button |
| Settings screen, windowed (`test/shot_settings_unconfirmed.gd`, not in CI) | a real 720x1280 window; screenshots in `build/qa/r1_f02/` (not committed); the check fails unless the button area is actually drawn |
| Settings failure, then restart | previous settings load. The next save succeeds. Torn primary loads `.bak`, repeatedly, without writing |
| IAP failure, then restart | previous entitlements load. The next grant is saved as `TEST_ONLY`. Torn primary loads `.bak` with the same classification. Both torn: nothing granted. Release mode: nothing honoured or grantable; the fault seam cannot unlock a release purchase |
| Cross-campaign recovery | a torn Chapter 1 primary recovers Chapter 1 only (from its own `.bak`), imports nothing from Classic or Gate Prototype, and writes nothing in their folders. The same holds for Classic recovery. Repeated recovery writes nothing |
| Historical fixtures, no implicit upgrade | every fixture loads without being rewritten (SHA-256 checked). A later test grant on a format-1 file keeps the legacy records `LEGACY_UNVERIFIED` and untrusted, also after reload |
| Isolation via `Progress.store_for` | Classic, Chapter 1 and Gate Prototype map to separate folders; an unknown campaign gets `null`. A Chapter 1 save writes nothing in the Classic or Gate folders, and vice versa |
| Real user data | all six real save paths are SHA-256-identical before and after the run (hashes printed in the log). Tests use `user://r1_test/` only |

## 6. Call sites

- `game.gd::_on_won` → `Catalog.record_win`
- `game_screen.gd` and `chapter1_select.gd` → `Progress.store_for`
- `Settings.save()` (all setters)
- `IAP._grant_test_only` / `purchase()`; `settings_ui.gd` shop button (`unconfirmed_grant`)
- `AtomicFile.keep_invalid` before every `progress.save` write (Catalog and ProgressStore)

**Writers outside R1 scope** (unchanged, not save-critical):
- `editor.gd` (`custom_level.json`)
- `analytics.gd` (`analytics.log`, local only)
- pilot / td36 QA stores (`pilot_v2.save`, `td36_qa.save`; dev routes)

## 7. Rollback plan

Revert the PR (a normal revert commit, no force-push). The formats are unchanged, so:
- files written by R1 load in the pre-R1 build;
- leftover `.bak` / `.tmp` / `.unreadable-*` siblings are ignored by the pre-R1 Catalog, Settings
  and IAP code (the `.unreadable-*` copies can be deleted by hand once inspected);
- pre-R1 ProgressStore already reads its own `.bak` / `.tmp`.

No data migration has to be undone. No user file is deleted by R1 or by the revert.

## 8. QG-SAVE evidence

See the PR description for the commands, exit codes and CI run links. Local headless runs use
Godot 4.7.2 on Windows 10. CI runs on ubuntu-latest. `test_classic_equivalence` (~25 min) runs
in the CI `classic-compat` job only.
