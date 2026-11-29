# GP-1 step 2: stacked PR integration readiness (#33, #34, #35)

Audit date 2026-11-29. Nothing was merged or signed, and no PR was retargeted beyond #33's base
change the owner approved. The only push is the B2 fix to #35's branch. No device was used.

**Verdict: not ready to merge yet.** One blocking finding is left:
- **B1:** none of the three PRs has a review.

**B2 is fixed:** three tests used to rewrite the live prototype and settings files in `user://`. The fix is a follow-up commit on #35; see "B2 fix" below.

The code, CI and rendering checks below are green.

## 1. PR #33 (step 2b, pieces)

| Item | Value |
|---|---|
| Head | `feat/gp1-pearl-pieces` @ `6cf37f11b2e0861a2e6ad3d288e2f45cadf950af` |
| Base | `main` @ `36c0d17` (merge of #32) |
| Commits not in main | 1: `6cf37f1 feat(presentation): Carved Pearl pieces (GP-1 step 2b)` |
| Diff vs main | 27 files, +514 / −5 |
| Mergeable | yes, no conflicts; still a draft |
| Reviews | **none** (`reviewDecision` empty) |
| CI | Godot CI run 46167706626 on `6cf37f1`: `headless` pass (9m38s), `classic-compat` pass (12m59s) |

- **Files:**
  - 19 PNGs in `design/gate_proto/gp1_step2b/` and 3 files in `docs/qa/gp1_step2b/`;
  - `scripts/game/board_view_v2.gd` (+72), `scripts/presentation/board_skin.gd` (+181),
    `scripts/presentation/theme_tokens.gd` (+4);
  - `test/shot_gp1.gd` and `test/test_gp1_geometry.gd`.
- **CI timing:** the CI run is from 2026-11-28, before the retarget, when the base was
  `feat/gp1-pearl-static` @ `c800652`. Changing a PR's base does not start the workflow: it
  listens to `pull_request` with the default types, and `edited` is not one of them.
- **Why that run still covers the main merge:** `git diff origin/main c800652` is empty, so
  `main` and the tested base hold the same tree. The merge that run tested has the same files
  as a merge into `main` today.
- **CI for the record:** to get a run against `main` itself, close and reopen the PR. Reopening
  triggers the workflow; re-running the old run does not, because it reuses the old merge ref.

## 2. Issues in #33 (and #34) that only #35 fixes

| Issue | Introduced | Fixed |
|---|---|---|
| **Frame lip over the win card:** the frame lip draws above GameScreen's win card (`_skin_lip.z_index = 2`, and `z_index` ranks across the whole canvas) | #33 (`board_view_v2.gd`) | #35 |
| **Effects over the win card:** the effects layer draws above it too (`_fx.z_index = 3`) | #34 | #35 |
| **Held piece raised by `z_index`:** the held piece used `z_index = 1` | #33 | #35 (child order) |
| **Pieces drawn as single cells:** `piece_outline` unions touching cell rectangles, and at about 10 % of cell sizes the merge fails. L, T and bar pieces then draw as one cell, seen at 411x891 | #33 (`board_skin.gd`) | #35 (connectors, `_connected_order`) |

**Can players see these at #33 or #34?**
- **No.** No shipping screen enables the skin before #35. At `6cf37f1` and `7dbc8c5`, only
  `board_view_v2.gd` and `board_skin.gd` reference the skin. `game_screen.gd` first does in
  `d9dee2a`. Classic and the other v2 screens draw unskinned.
- **But don't stop part-way:** merge the stack back to back, and don't cut a build from a
  `main` that has #33 or #34 without #35.

## 3. Full stack rendering at 360x800, 393x852, 411x891

**Setup:** rerun on #35 head `d9dee2a`, the whole stack. Windows 10 desktop, Godot 4.7.2,
NVIDIA RTX 2060, Forward Mobile.

`test/shot_gp1_route.gd` (windowed, simulated safe-area insets):
- exit code 0, 30 screenshots, 0 failures;
- at each size: the real menu, then Gate Prototype, then A, B and C, each won in par
  (2 / 6 / 9 moves, 3 stars, saved).

**Visual check:**
- **411x891, C mid-game:** red L, green bar and yellow bar draw whole; this is the size where
  the outline bug showed.
- **360x800, C win card:** the card draws above the dimmed board.
- **393x852, B mid-game:** pieces whole, gates cut at their positions.

**Limits:**
- Long titles are cut with an ellipsis ("Prototype C — Turn the …"). This is cosmetic and not
  blocking.
- This is desktop rendering only. It is not device or frame-rate evidence.

## 4. Prototype progress stays apart from Classic

Rerun on `d9dee2a`:
- `test_gp1_isolation`: exit code 0, 68 checks, 0 failures;
- `test_appearance`: exit code 0, 21 checks, 0 failures.

**What they show:**
- prototype wins are saved only to `user://gate_proto/`;
- no analytics events are logged and no interstitial is shown;
- Classic does not list `proto-*`;
- a plain GameScreen is Classic and unskinned;
- every other `user://` file is byte-identical afterwards.

**Desktop `user://` after the rerun:**
- the folder was copied before the run and compared after (`diff -r`);
- identical except Godot's own rotating `logs/`;
- Classic `progress_v2.save` unchanged.

## 5. Safe merge order and CI after each retarget

**Settings checked:** `main` has no branch protection, so no review or check is enforced by
GitHub. `delete_branch_on_merge` is false, so GitHub will **not** retarget the next PR for
you. All three merge methods are allowed.

1. **Merge #33 with a merge commit**, as #32 was. Do not squash or rebase.
   - A squash gives `main` a commit #34 does not contain. #34's diff would then show the 2b
     changes again, and fixing that needs a rebase and force push, which are not allowed here.
   - With a merge commit, `main`'s tree after the merge equals `6cf37f1`'s tree. #34's
     earlier CI then covers the same files.
2. **Change #34's base to `main`**, then close and reopen #34 to trigger CI.
   - **Required:** `headless` and `classic-compat` pass.
   - The diff shows only `7dbc8c5`'s 26 files.
3. **Merge #34 with a merge commit.**
4. **Change #35's base to `main`**, then close and reopen it.
   - **Required:** `headless` and `classic-compat` pass, and the diff is only #35's own commits (`d9dee2a` and the B2 fix).
   - **Also run locally** (CI has no display): `test_layout` and `shot_gp1_route` windowed, and
     the full regression.
5. **Merge #35 with a merge commit.** The `push` to `main` runs Godot CI once more; it must pass.

**Before each merge:** an approving review (B1), and `gameplay/engine` still `legacy`.

## 6. Tests and real progress directories (B2, blocking)

**Already safe:**
- No test runs on a device, and CI runners start with an empty `user://`.
- These tests write only to their own temporary folders:
  - `test_layout`: `layout_qa_progress/`;
  - `shot_pearl`: `pearl_qa_progress/`;
  - `test_classic_score`: `m13c_classic_score/`;
  - `test_game_screen`: `m13c_game_screen/`;
  - `test_progress_store`: one folder per case.

**Blocking:** three step 2d tests operate on the live desktop folders the app itself uses.

**`test_gp1_isolation`, `test_appearance`, `shot_gp1_route`:**
- **What they do:**
  - they delete the files in `user://gate_proto/`, the real prototype store path, and rewrite
    `user://settings.save`;
  - they put the old bytes back at the end, from memory.
- **The risk:** a crash, timeout or kill mid-test loses both. GDScript has no `finally`.
- **Already seen:** an orphaned run after `TaskStop` did this earlier in step 2d.

**`test_gp1_isolation` keeps the real Classic store loaded while it plays the prototypes
(line 47).**
- **Why:** this is on purpose. It is how the test notices a prototype win landing in Classic.
- **The cost:** a regression writes into the developer's real Classic `progress_v2.save`.
- **Already seen:** the step 2d mutation check did exactly that, and the file was restored from
  a snapshot.

A second, minor point: the check at line 122 says "with the real store", but that GameScreen
uses a temporary store (`CLASSIC_TMP`).

**Status: fixed on #35** (see "B2 fix" below). The original proposal follows.

**Proposed fix, a follow-up commit on #35; no rule, level or save-format change:**
- `GameLaunch.PROTO_STORE_DIR` becomes a static var, and the tests point it at
  `user://gp1_test_proto/`.
- `Settings.SAVE_PATH` becomes a var, and the tests point it at a test file.
- `test_gp1_isolation` swaps in a sentinel Classic store (`user://gp1_iso_sentinel/`) for the
  whole run. It asserts the sentinel stays empty, and keeps the `user://` digest check, so a
  leak is still caught.
- Rerun the mutation "prototype on the real store": it must still fail, now in the sentinel
  only.

## 7–10. Standing constraints

| Constraint | State at `d9dee2a` |
|---|---|
| `gameplay/engine` | `legacy` (`project.godot:34`) |
| Classic levels | `git diff origin/main d9dee2a -- levels/` empty: all 100 unchanged |
| Classic progress | `progress_store.gd`, `catalog.gd`, `rules.gd`, `level.gd` and autoloads unchanged |
| Settings file | one new key, `appearance`; older builds ignore it |
| v2 / new campaign | not activated; the Gate Prototype button exists only in dev builds |
| Signing | `export_presets.cfg` changes only `include_filter` (adds `levels_v2/gate_proto/*.json`); no keystore in the tree |
| Galaxy M31 | not used; waits for exclusive ADB access |
| Merge | nothing merged; every merge waits for explicit owner approval |

## Blocking findings

- **B1. No reviews.** #33, #34 and #35 have no reviews, and `main` has no protection that
  requires one.
  - **Owner action:** review and approve each PR before its merge.
- **B2. Step 2d tests touch the live prototype and settings files** (section 6).
  - **Fixed on #35;** see "B2 fix".

## B2 fix

**Code:**
- **`GameLaunch.proto_store_dir`:** a static var, default `PROTO_STORE_DIR` (`user://gate_proto/`). `open_proto_store()` uses it.
- **`Settings.save_path`:** a var, default `SAVE_PATH` (`user://settings.save`). `_load()` and `save()` use it.
- **No behaviour change:** both default to the old paths, so the game behaves exactly as before. No rule, level or save-format change.

**Tests:**
- **`test_gp1_isolation`:**
  - It redirects three things for the whole run:
    - the prototype store, to `user://gp1_test_proto/`;
    - `settings.save`, to `user://gp1_test_settings.save`;
    - the Classic store, to a stand-in at `user://gp1_iso_sentinel/`.
  - **New check:** the stand-in receives nothing.
  - **Digest check:** it now covers the real `settings.save` and `gate_proto/` too.
  - **Cleanup:** it deletes its own `user://gp1_*` folders. The helper asserts it only ever deletes `user://gp1_*` paths.
- **`test_appearance` and `shot_gp1_route`:**
  - same redirection of the prototype store and `settings.save`;
  - test-only paths deleted at the end;
  - `test_appearance` checks that the real files are byte-identical.

**Evidence** (desktop; the real `user://` folder was copied before and compared after every run):

| Run | Result |
|---|---|
| `test_gp1_isolation` | exit code 0, 68 checks, 0 failures |
| `test_appearance` | exit code 0, 21 checks, 0 failures |
| `shot_gp1_route` (windowed) | exit code 0, 30 screenshots, 0 failures; A, B and C won in par at all three sizes |
| Break: GameScreen records prototype wins in the Classic store | exit code 4. The leak is caught in the stand-in store (`progress_v2.save`, `progress.save` and backups written there). Real progress is untouched |
| Break: `Settings.save()` writes the real path | exit code 4, including "the real settings.save and gate_proto/ are untouched" |
| Full regression (`regression.log`) | 32 scripts on `d9dee2a` plus the fix, all exit code 0 (`TOTAL_FAILED_SCRIPTS=0 of 32`); includes `validate_all` (100 levels) and `test_classic_equivalence` (81,771 states, 0 failures) |
| Real `user://` after all runs | identical except Godot's `logs/`; no `gp1_*` leftovers |

**Only after the break:** the settings break created a real `settings.save`, which did not
exist before. It was deleted, and the folder then matched the snapshot.

**Not blocking, note for the merge:**
- #33's CI predates the retarget; it still covers the same files as a merge into `main`.
- Use merge commits, not squash.
- #33 and #34 carry latent rendering bugs that only #35 fixes. They cannot be reached in the
  game, but merge all three together.
