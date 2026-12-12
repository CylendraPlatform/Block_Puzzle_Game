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
| `progress.save` via Catalog (live Classic route, legacy engine) | `FileAccess.open(WRITE)` in place. Two writes per win (`save_unlocked`, then `set_stars`). `save_unlocked` could lower `unlocked` | atomic. One write per win (`Catalog.record_win`). `unlocked` never decreases, stars only go up, and nothing is written when nothing changed. Errors are returned |
| `settings.save` | written in place, errors ignored | atomic. `save()` returns `Error` and sets `last_save_error`. Load falls back to `.bak` |
| `entitlements.save` | written in place, errors ignored | atomic. A grant returns `Error`; `purchase()` reports `simulated_unconfirmed` on failure. Load falls back to `.bak` through the same fail-closed classification |
| Progress interface | callers opened isolated stores themselves | `Progress.store_for(campaign)`: Classic gets the main store; Chapter 1 and Gate Prototype get their own folders; anything else gets `null` |
| Win label (legacy route) | always "N / 3 Stars" | "N / 3 Stars (save not confirmed)" when the save was not confirmed |

Read semantics of `Catalog.load_progress()` are unchanged on purpose. `test_progress_store`
compiles the real `catalog.gd` to model an older binary reading `progress.save`, so the
format and read path must stay byte-compatible.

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
| `progress.save` | Catalog (legacy route) | primary only (unchanged) | no | defaults. At startup, the `Progress` autoload rewrites `progress.save` from v2 before the main scene loads, so a damaged file is healed from v2 |
| `settings.save` | Settings | primary, `.bak` | no | defaults |
| `entitlements.save` | IAP | primary, `.bak` | no | nothing granted |

**Self-healing.**
- ProgressStore rewrites the primary after recovering from `.bak` or `.tmp`. If that rewrite
  fails, the recovered state is still returned and the `.bak` is not touched.
- Settings and IAP do not rewrite on load. The next successful save replaces the damaged
  primary.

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

## 5. Failure-injection results (`test/test_save_foundation.gd`, 139 checks)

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
- `IAP._grant_test_only` / `purchase()`

**Writers outside R1 scope** (unchanged, not save-critical):
- `editor.gd` (`custom_level.json`)
- `analytics.gd` (`analytics.log`, local only)
- pilot / td36 QA stores (`pilot_v2.save`, `td36_qa.save`; dev routes)

## 7. Rollback plan

Revert the PR (a normal revert commit, no force-push). The formats are unchanged, so:
- files written by R1 load in the pre-R1 build;
- leftover `.bak` / `.tmp` siblings are ignored by the pre-R1 Catalog, Settings and IAP code;
- pre-R1 ProgressStore already reads its own `.bak` / `.tmp`.

No data migration has to be undone. No user file is deleted by R1 or by the revert.

## 8. QG-SAVE evidence

See the PR description for the commands, exit codes and CI run links. Local headless runs use
Godot 4.7.2 on Windows 10. CI runs on ubuntu-latest. `test_classic_equivalence` (~25 min) runs
in the CI `classic-compat` job only.
