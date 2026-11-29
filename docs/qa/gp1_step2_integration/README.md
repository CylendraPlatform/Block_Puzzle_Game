# GP-1 step 2: stacked PR integration readiness (#33, #34, #35)

## Quality fixes before merge (M1, M2, M4, M5): resolved

Committed on #35 after `ab0ed5c`; the commit is titled "fix(gp1): close review findings M1, M2, M4, M5 before merge".

| Finding | Fix | Regression coverage | Break check (fix reverted) |
|---|---|---|---|
| **M1:** final door pulsed twice | The win presentation skips any door still pulsing for the winning exit, so `door_pulsed` and its haptic tick fire once per door per event (`board_view_v2.gd`, `_advance_feedback`). | `test_gp1_geometry`: per-door pulse counts for A, B and C played through the view, plus the proto A exit case | 6 failures, e.g. `{red_right: 2}` against a wanted `{red_right: 1}` |
| **M2:** flash under pieces | Skinned flashes are drawn by the fx layer (`flash_layer()`, the board's last child): above the sprites and lip, and under GameScreen's cards. Unskinned drawing is unchanged. | `test_gp1_geometry` (layer order); `test_gp1_isolation` (the win card is later than the flash layer); `shot_gp1_route` pixel check, ring luminance gain 0.36–0.40 at all three sizes | 1 failure ("skinned: flashes are drawn by the fx layer") |
| **M4:** silent piece loss | `_add_piece` validates the outline: it must have area, triangulate, and cover every cell's centre. If not, the piece is drawn cell by cell and counted in `fallback_shapes`. A failed side-face merge falls back to the shifted body, and a degenerate shape now counts in `bad_polygons` (`board_skin.gd`). | `test_gp1_geometry`: empty, collinear and partial (one-cell) outlines; full piece build at every cell size 20–130 px in 0.5 px steps; piece checks at all four view sizes | 7 failures |
| **M5:** navigation untested | Tests only. | `test_gp1_isolation`: <br>• Play and Levels after Gate Prototype each reset the context to Classic; <br>• Levels on a prototype screen goes to the menu; <br>• each later GameScreen opens Classic on the Classic store; <br>• Classic progress is unchanged. | without `take()` on Play: 3 failures; with Levels always going to the level select: 1 failure |

**Evidence (desktop):** every test ran with `user://` redirected to a sandbox, `%APPDATA%/BlockPuzzleTestSandbox`. That was done with a local, git-excluded `override.cfg`. The real user data was unchanged before and after.

| Run | Result |
|---|---|
| `test_gp1_geometry` | exit code 0, 2,138 checks, 0 failures |
| `test_gp1_isolation` | exit code 0, 88 checks, 0 failures |
| `test_appearance`, `test_game_screen`, `test_m1_2_view` | exit code 0 |
| Full regression (`regression.log`, 32 scripts) | `TOTAL_FAILED_SCRIPTS=0 of 32`; `test_classic_equivalence` 81,771 states, 0 failures |
| `shot_gp1_route` (windowed) | exit code 0, 33 screenshots, 0 failures; A, B and C won in par at 360x800, 393x852 and 411x891 |
| `test_layout` (windowed) | exit code 0, 85 screenshots, 0 failures |

**Still open, as agreed:**
- **M3** (skin build cost): needs Galaxy M31 profiling.
- **M6** (older tests write desktop files): a separate test-isolation PR. In the sandbox those writes stayed out of real data.

## Final review gate (2026-11-29)

**Verdict:** no critical or high findings. CI is green on every PR head.
- **Blocking:** only B1, owner approval. No PR has a review yet.
- **Medium findings:** listed below; none blocks a merge.
- **Merged:** nothing.

### Exact SHAs and CI

| PR | Branch | Head SHA | Base | CI run | `headless` | `classic-compat` |
|---|---|---|---|---|---|---|
| #33 | `feat/gp1-pearl-pieces` | `6cf37f11b2e0861a2e6ad3d288e2f45cadf950af` | `main` (`36c0d17`) | 46167706626 | pass (9m38s) | pass (12m59s) |
| #34 | `feat/gp1-pearl-motion` | `7dbc8c5792f9c9a1a7a5f6121a7158b2ff316616` | `feat/gp1-pearl-pieces` | run on `7dbc8c5` | pass (9m40s) | pass (10m45s) |
| #35 | `feat/gp1-pearl-route` | `ab0ed5c6bee9ef7dac9476c415da961bf724c733` | `feat/gp1-pearl-motion` | 46225905382 | pass (12m46s) | pass (19m42s) |

- **State:** all three are drafts and mergeable, with no reviews.
- **#33's CI:** it predates the retarget, but its tested base has the same files as `main` (see section 1).

**Local evidence at `ab0ed5c`:**
- full regression: 32 of 32 scripts exit code 0 (`regression.log`);
- windowed route smoke run: 30 screenshots, 0 failures, at 360x800, 393x852 and 411x891;
- the B2 breakage checks fail as intended (see "B2 fix").

### Independent reviews

**How they were done:**
- one reviewer agent per PR, each reading the whole stack;
- reading only: no Godot, no tests;
- I checked the findings below against the code.

**Critical: none. High: none.**

**Medium:**

| # | PR | Finding | Where (at `ab0ed5c`) | Still at head | Blocks merge |
|---|---|---|---|---|---|
| M1 | #34 | **Last door pulses twice on a winning move.** Its exit pulse fires, then the win presentation pulses every door again, including that one. The haptic tick fires twice for that door. | `scripts/game/board_view_v2.gd:380-387` (exit pulse) and `:445-449` (win stagger) | yes | no (feel only) |
| M2 | #33 | **Event flashes are drawn under the piece sprites.** The board draws them (`_draw_dynamic`), and the piece sprites are child nodes drawn above. On a skinned board a reveal flash at a piece's centre is mostly hidden. A, B and C have no hidden pieces, so the prototype route can't show it today. | `scripts/game/board_view_v2.gd:754-758`; flashes added at `:281` | yes | no (unreachable now) |
| M3 | #33 | **Skin build cost on level load and layout.** The lifted-piece drawing data is built eagerly for every piece. The desktop bench measured 6.5 ms median and 19.7 ms max per level build; a mid-range phone may hitch on load or rotation. No device data. | `scripts/presentation/board_skin.gd` (`_build_pieces`, `_build_piece`) | yes | no (needs M31 profiling) |
| M4 | #33 | **A shape could drop silently.** `_poly` returns silently for fewer than 3 points, and only triangulation failures are counted. The piece checks run on A, B and C at two of four view sizes; the cell-size sweep added in #35 covers outlines only. | `scripts/presentation/board_skin.gd` (`_poly`); `test/test_gp1_geometry.gd` (`_pieces`) | yes | no |
| M5 | #35 | **Launch-context paths untested.** No test covers Play or Levels after a prototype launch (`main_menu.gd:69,73`), or Levels on a prototype screen going to the menu (`game_screen.gd`, `_on_levels`). | `test/test_gp1_isolation.gd` (`_menu`, `_play_all`) | yes | no |
| M6 | pre-existing (not in the stack) | **Older regression tests write real desktop files in `user://`:** <br>• `test_services` makes purchases that write `user://entitlements.save` (coins, remove-ads), then deletes it, and clears `user://analytics.log`; <br>• `test_v2_session` overwrites `user://pilot_v2.save` with `PilotCatalog.save_index(3)`; <br>• `test_td36_benchmarks` overwrites `user://td36_qa.save` with `Td36Catalog.save_index(0)`. | `test/test_services.gd:31-54`, `test/test_v2_session.gd:134`, `test/test_td36_benchmarks.gd:85` | yes | no (separate PR) |

**Rejected:** the #35 reviewer said the stand-in Classic store "could not see a leak through
`Progress`". The B2 breakage check shows it does. When GameScreen was changed to use
`Progress.get_store()` for the prototype, the stand-in received `progress_v2.save`,
`progress.save` and their backups, and the test failed with exit code 4.

**Low (not tracked):**
- `Settings.save_path` is a plain public var. Tests restore it on the normal path only, so a
  crash leaves it redirected for that test process only.
- `_exit_gate` falls back to the engine's private `PuzzleEngine._geometry`.

### Classic progress and rules

- **Unchanged files:** `scripts/core/rules.gd`, `puzzle_engine.gd`, `progress_store.gd`,
  `catalog.gd`, `scripts/services/*` and `levels/` (100 files). `project.godot` still has
  `engine="legacy"`.
- **Additive changes:**
  - `campaign_catalog.gd`: a new `GATE_PROTO` branch only;
  - `settings.gd`: the optional `appearance` key and the `save_path` seam.
- **GameScreen on Classic:** the same store, analytics, ads and level select as before.
  Prototype-only branches are gated on `_campaign`.
- **Tests:** `test_classic_equivalence` (81,771 states) and `validate_all` (100 levels) pass at
  `ab0ed5c`.

### Real data in regression and breakage tests

**Classic progress:** no test writes it.
- **Read only:** `progress.save` and `progress_v2.save` are read for digests by
  `test_progress_store` and `test_m1_2_sequencing`.
- **Temp copies:** the Catalog and store tests compile the legacy Catalog into temporary folders.

**Settings and prototype progress:** after B2, no test writes `settings.save` or `gate_proto/`.
The GP-1 tests delete only `user://gp1_*` paths.

**Breakage tests:**
- **This audit's checks:** they land in the stand-in store or in test files, and the real folder
  matched its snapshot afterwards.
- **The 2d incident:** the earlier mutation run was restored from a snapshot.

**Exception (M6, pre-existing):** `entitlements.save`, `analytics.log`, `pilot_v2.save` and
`td36_qa.save` on the desktop.
- **Where it applies:** no device is involved, and CI runners start empty.

### Old Godot processes

| PID | Parent | Started | Command | Action |
|---|---|---|---|---|
| 39892 | 38708 (bash subshell) | 2026-11-25 16:09:32 | `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://test/test_m1_1_phase_a.gd` | terminated |
| 37580 | 39892 | 2026-11-25 16:09:32 | `Godot_v4.7.2-stable_win64.exe … test_m1_1_phase_a.gd` (about 42,500 CPU-seconds) | terminated |
| 50396 | 50696 (bash loop) | 2026-11-25 22:40:25 | `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://test/test_m1_1_fixes.gd` | **left running** |
| 29604 | 50396 | 2026-11-25 22:40:25 | `Godot_v4.7.2-stable_win64.exe … test_m1_1_fixes.gd` (about 39,500 CPU-seconds) | **left running** |

- **Where they came from:** both pairs were background subshells started by a Claude Code
  shell on 25 November. No editor or GP-1 test was involved.
- **Why the second pair is still running:** its parent, bash 50696, is a loop
  (`for t in test_m1_1_fixes test_m1_1_phase_d test_v2_solver test_v2_pilot`). Killing only
  50396 and 29604 would start three more old tests.
- **To clean up:** terminate bash 50696 first, then 50396 and 29604. That needs owner approval.

### Recommended merge order (after owner approval)

1. **#33**, as a merge commit. Then change #34's base to `main`, and close and reopen it to run
   CI. `headless` and `classic-compat` must pass.
2. **#34**, as a merge commit. Then change #35's base to `main`, and close and reopen it. CI must
   pass, and the windowed `test_layout` and `shot_gp1_route` runs locally.
3. **#35**, as a merge commit. The push to `main` reruns CI, and it must pass.

**Rules for the sequence:**
- Do not squash: that breaks the stack.
- Do not stop between merges: #33 and #34 carry rendering bugs that only #35 fixes.

**Follow-ups, none blocking:**
- **M1 and M2** could go into #35 before merge, or into a small follow-up.
- **M3** needs Galaxy M31 profiling once exclusive device access is confirmed.
- **M4 and M5** are test additions.
- **M6** is a separate test-hygiene PR outside the GP-1 stack.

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
