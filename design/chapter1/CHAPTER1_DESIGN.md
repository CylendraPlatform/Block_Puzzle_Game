# Chapter 1 design: 20-level matrix and Levels 01-05 specification

Status: **design proposal for owner review**. Nothing here is in a campaign, a save or a
build. Only Levels 01-05 have been checked by the solver; Levels 06-20 are concepts.

Inputs: `design/gate_proto/GAME_DESIGN_SPEC.md` (rule, gate grammar, quality bar),
`design/gate_proto/LEVEL_C_REVIEW.md` (teaching ladder), owner decisions of 2026-12-11.

## Owner decisions applied

| Decision | Where it shows |
|---|---|
| Walls approved, used sparingly and only for a real spatial challenge | 02 (2 walls), 13, 14, 19; every other level has none |
| Two gates for one colour approved for Level 17 if the choice is real | 17, with its own gate-quality rule (section 5) |
| Prototypes A, B, C are Levels 01, 05, 15 | unchanged puzzles, new ids only |
| Chapter 1 progress in an isolated store under `user://chapter1/` | section 6; Classic progress is not read, written or migrated |
| GP-1 merge sequence accepted; no merge authorised | Chapter 1 implementation starts only after GP-1 is merged |

## 1. Evidence labels

Every number in this document carries one of these labels.

- **Solver-proven:** `SolverV2` minimum, replayed through `PuzzleEngine`, checked by
  `test/proto_gates_check.gd`. Only Levels 01-05 (and 15, the prototype C).
- **Target:** a design intention. Not proven, may change when the level is authored.
- **Unmeasured:** human difficulty. No playtest has been run for any Chapter 1 level.

## 2. Findings from checking the matrix

The first matrix (audit of 2026-12-11) was tested where it could be. Three concepts did not
hold up and were replaced, not forced:

1. **Old 04 "Tight and Loose" (red I3v + red I2h sharing one 2-cell door) is rejected.** Every
   start position on 5x5 was tried (scratch search, solver and metrics per layout): no layout
   makes the two pieces block each other. Two pieces of one colour behind one door only give
   independent or one-way puzzles. Replaced by **"Crossing"** (two colours, mutual block).
2. **A same-colour pair behind one 1-cell door cannot block both ways** on 5x5 without walls
   (same exhaustive search: 0 layouts). "Make Way" (Level 03) keeps its one-way block on
   purpose, because that is its lesson; it is marked as a tutorial level (section 4).
3. **Old 02 "End First" (one bar, one 1-cell door, no obstacle) was a twin of Level 01:** a
   single piece with no obstacle always solves in 2 moves (line up, leave). Its lesson (a bar
   leaves a 1-cell door end-first) is folded into the new **02 "Around the Stone"**, which adds
   walls.
4. **Old 08 "Wide Berth" is at risk** for the same reason as finding 2 (two same-colour pieces,
   one door). It stays as a concept, but it must pass the genuine-interaction check through its
   third piece (yellow); if it cannot, it is replaced when 06-10 are authored.
5. **Readability (desktop render, not a device):** see section 7. Seven columns give 41.8 px
   cells at 360x800, so 7 columns is the chapter's maximum width.

## 3. Chapter 1 matrix

Shape names: **dot** (1x1), **I2v/I2h** (2-cell bar, vertical/horizontal), **I3v/I3h**,
**O4** (2x2), **L3** (3-cell L, 2x2 box), **L4** (4-cell L, 2 wide x 3 tall), **T4** (3 wide x 2
tall). Gates: side and cells, 0-based (`R r2-3` = right edge, rows 2-3; `B c1` = bottom edge,
column 1). What fits where: `GAME_DESIGN_SPEC.md` section 2.

Every gate below fits its block, accepts one colour, does not overlap another gate on its edge
and does not share a corner with another gate (grammar, spec section 3). For Levels 06-20 the
start positions and the wall cells marked "set when authored" are fixed in that level's batch,
by hand and checked by the solver, so they can follow the evidence.

### 3.1 Layout

| # | Name | Board | Pieces | Gates (width) | Walls |
|---|---|---|---|---|---|
| 01 | First Door (proto A) | 5x5 | red I2v | red R r2-3 (2) | none |
| 02 | Around the Stone | 5x5 | blue I3h | blue R r0 (1) | (0,1), (1,1) |
| 03 | Make Way | 5x5 | red I2v, red dot | red B c2 (1) | none |
| 04 | Crossing | 5x5 | red I2v, blue I2h | red B c1 (1), blue R r1 (1) | none |
| 05 | Who Goes First (proto B) | 5x5 | red I2h, red dot, blue I2v | red T c3-4 (2), blue L r3-4 (2) | none |
| 06 | Three Lanes | 6x6 | red I3v, blue I2h, green dot | red B c3 (1), blue R r2 (1), green T c1 (1) | none |
| 07 | Square Peg | 6x6 | purple O4, orange I2v, blue dot | purple B c1-2 (2), orange L r4-5 (2), blue R r1 (1) | none |
| 08 | Wide Berth (at risk) | 6x6 | green I3h, green dot, yellow I2v | green T c2-4 (3), yellow R r3-4 (2) | none |
| 09 | Hook | 6x6 | red L3, green I2v | red R r3-4 (2), green T c1 (1) | none |
| 10 | T-Junction | 6x6 | blue T4, yellow I2v, orange dot | blue T c2-4 (3), yellow B c0 (1), orange L r3 (1) | none |
| 11 | Sideways | 6x6 | blue T4, red L3, green dot | blue L r1-2 (2), red B c4-5 (2), green T c0 (1) | none |
| 12 | Step Aside | 6x6 | green I3v, yellow I2h, red dot | green B c4 (1), yellow L r2 (1), red R r5 (1) | none |
| 13 | Deadlock | 6x6 | red L4, green I3v | red B c3-4 (2), green T c1 (1) | at most 1, set when authored, only if the solver shows the lock needs it |
| 14 | Waiting Room | 6 wide x 7 tall | purple O4, red L3, orange I2v, blue dot | purple T c0-1 (2), red R r0-1 (2), orange B c5 (1), blue L r6 (1) | at most 3, set when authored, forming one parking bay |
| 15 | Turn the Corner (proto C) | 6x6 | red L3, blue T4, green I3v, yellow I2h | red B c4-5 (2), blue L r2-3 (2), green T c1 (1), yellow R r4 (1) | none |
| 16 | Interlock | 6x6 | blue T4, red L4, yellow dot | blue R r1-2 (2), red B c0-1 (2), yellow T c3 (1) | none |
| 17 | Two Ways Out | 7x7 | red I3v, blue T4, yellow I2h, green dot | **red T c5 (1) and red L r0-2 (3)**, blue B c2-4 (3), yellow R r4 (1), green B c6 (1) | none |
| 18 | Gridlock | 7x7 | 5 pieces (6 at most): red L3, blue I3v, green T4, yellow I2h, orange O4 | red T c0-1 (2), blue B c3 (1), green R r1-2 (2), yellow L r4 (1), orange B c5-6 (2) | none |
| 19 | Keyhole | 7x7 | purple O4, blue I3v, green I3h, yellow I2h | purple L r2-3 (2), blue T c1 (1), green R r1 (1), yellow R r5 (1) | (3,0), (3,1), (3,2), (3,4), (3,5), (3,6): an inner wall with one gap at (3,3) |
| 20 | Clockwork | 7 wide x 8 tall | red L4, blue T4, green I3v, yellow I2h, orange I2v, purple O4 | red B c0-1 (2), blue T c2-4 (3), green B c5 (1), yellow L r3 (1), orange R r1-2 (2), purple R r5-6 (2) | none |

### 3.2 Intent and progression

Par for 01-05 and 15 is **solver-proven**; for the rest it is a **target**. Difficulty is a
target on a 1-10 scale; human difficulty is **unmeasured** everywhere.

| # | Core idea | Diff (target) | Par | Expected dependencies | Why it is different |
|---|---|---|---|---|---|
| 01 | The exit is a place: line up first | 1 | **2 (proven)** | none | First positioned door |
| 02 | Walls do not move; a bar leaves a 1-cell door end-first | 1 | **3 (proven)** | none (one piece) | First wall, first non-red colour, end-on exit |
| 03 | Blocks are obstacles; one colour can share a door | 2 | **4 (proven)** | dot before bar (one-way, proven) | First block in another block's way |
| 04 | Two colours, two doors, each block across the other's way | 3 | **5 (proven)** | mutual (proven) | First mutual block |
| 05 | Order across three blocks | 3 | **6 (proven)** | proven chain | First three-piece order puzzle |
| 06 | Three single-file lanes form a loop; one sidestep breaks it | 4 | 6-7 | 3-piece cycle | First loop of three |
| 07 | One big block sits in two lanes | 4 | 6-8 | O4 before two others | First O4 |
| 08 | Tight vs loose: one 3-cell door, two shapes | 3 (easier level) | 5-6 | must be genuine through yellow, or replaced | Door width as forgiveness |
| 09 | An L needs a 2-cell side door; its foot closes a column | 5 | 5-7 | L and bar mutual | First irregular shape |
| 10 | A T leaves upward through a 3-cell door | 5 | 6-8 | T waits for two pieces | First T, first 3-cell door |
| 11 | The same T leaves sideways through 2 cells | 6 | 7-9 | T arm and L foot interlock | The exit side changes the width needed |
| 12 | Parking: move to a cell that is not on your own way out | 6 | 7-8 | yellow parks, then returns | Parking on its own |
| 13 | Two pieces each close the other's way out | 6 | 6-7 | 2-piece mutual lock | The proto C key idea alone (LEVEL_C_REVIEW) |
| 14 | One parking bay, two blocks that want it | 7 | 9-11 | order decides who parks | Scarce parking |
| 15 | Shape lock, parking and order together | 7 | **9 (proven)** | proven | The combination level |
| 16 | Two nested shapes must come apart in one order | 6 (easier level) | 6-8 | T and L | Spatial puzzle rather than ordering |
| 17 | Choosing a door: the near one blocks others, the far one costs moves | 8 | 10-12 | depends on the choice | A real door choice (section 5) |
| 18 | A chain four pieces deep with two parkings | 8 | 12-15 | depth 4 | Hardest pure ordering |
| 19 | Only flat pieces fit through the gap, so the route sets the order | 9 | 12-15 | gap-driven | Walls as the main obstacle |
| 20 | Every idea in the chapter together | 9-10 | 15-18 | full mesh | Finale, every shape once |

The difficulty line is a sawtooth: 08 and 16 are easier levels before harder runs. Piece counts
stay at 1-4 up to Level 16 and at most 6 after it; a level gets harder by its idea, not by
adding pieces.

## 4. Acceptance criteria (every level)

Objective checks, run by
`godot --headless --path . --script res://test/proto_gates_check.gd -- res://design/chapter1/levels/`
(exit code = number of failures):

1. Loads as schema v2 through `LevelLoader` with no diagnostics (validator clean).
2. `SolverV2` solves it within 500,000 states, and its minimum **equals the authored par**.
3. The authored solution replays through `PuzzleEngine.transition` and wins in par moves.
4. `PuzzleMetrics` agrees on the minimum; **every gate is reachable**; the optimal-sequence
   count is complete.
5. **No block can exit on move 1.** No exception: Levels 01-05 all pass it.
6. **Every gate is binding:** widening it alone to its full edge makes the minimum shorter,
   and widening all gates does too. (Level 17's red pair: section 5.)
7. Gate grammar: 1-3 cells, one colour per gate, one gate per colour (17 excepted), no
   overlap, no shared corner, every required block fits a gate of its colour.
8. Multi-piece levels: **pieces proven to depend on each other**, and **genuine multi-piece
   interaction** (at least two pieces each blocked by another, at least one exit delayed).
   **Tutorial exception:** a level with `"tier": "tutorial"` in `authored_metrics` may skip the
   genuine-interaction check, and nothing else. The checker enforces the limits:
   - the waiver is allowed only for ids `ch1-01` to `ch1-04`, only under the matching file name
     (`ch1_03.json` for `ch1-03`), and only in `design/chapter1/levels/`;
   - any other level that sets a tier fails, including `ch1-05` to `ch1-20` and the
     prototypes, and so does a file whose name does not match its id (no impersonation);
   - solvability, par, replay, reachability, the dependency check, no exit on move 1, gate
     binding and the grammar all still apply to tutorial levels;
   - each waiver prints a `WAIVED` line and is counted in the summary line
     (`== done: F failure(s), W waiver(s), P pass(es) ==`), apart from passes and failures.
   Today 02 and 03 are marked tutorial and only 03 uses the waiver. CI requires exactly
   one waiver in Chapter 1, so a new one needs a spec change.
   The checker's waiver self-test proves these limits on every run: 13 rule cases, and six
   whole-level runs of planted levels (eligible, a later level, an impersonator, a prototype,
   a wrong par, a full-edge gate).

Recorded for every level (not pass or fail, but reviewed): optimal-sequence count, branching
per step, the dependency table, the structural fingerprint, explored states and check time.

Review thresholds:

9. **Similarity:** `PuzzleMetrics.similarity` with the previous level below 0.80 (its
   near-duplicate line). A pair above 0.70 is reviewed by hand and the difference written down.
10. **Solver budget:** `SolverV2` and `PuzzleMetrics` each finish within their 500,000-state
    caps, and the check of one level takes under 60 s on the desktop. A level that needs more
    is simplified, not given a bigger cap.
11. **Shortcut review:** the authored intent names the insight. The solver witness is read
    against it, and when a level has more than 30 optimal sequences,
    `test/proto_level_analysis.gd` counts its distinct plans. More than 3 distinct plans, or a
    witness that skips the intended insight, means the level is reworked. (Proto C has 65
    sequences but 3 plans, which differ only in where yellow parks: LEVEL_C_REVIEW.)

Human playtest (after the checks, before a batch is accepted; the owner sets the panel):

12. At least 5 players new to the levels, on a phone. Record the solve rate without hints, the
    moves used against par, the time, and whether they can say what the level taught.
    Proposed bar: 01-04 solved by every player; 05 by at least 4 of 5; nobody stuck for more
    than 3 minutes on 01-05. Solver metrics do not replace this.

## 5. Level 17: the gate rule for two doors of one colour

Under the single-gate rule, one of two red doors that is not on the shortest route would count
as decoration. For Level 17 the check becomes a **choice check**:

- Both red doors are reachable, and each one is used by at least one solution within par + 2
  moves: each is a real route, not a trap with no way through.
- Removing either red door changes the level: the minimum rises, or the set of exit orders in
  optimal solutions changes. A door that changes nothing is decoration and fails.
- The choice costs something both ways: the plan through the near door and the plan through the
  far door each delay a different piece, as the dependency table records.
- Every other gate in the level is still checked as binding (criterion 6).

The checker learns this rule when Level 17 is authored (the 16-20 batch), with a planted
counter-example, the way the grammar self-test works today.

## 6. Levels 01-05: implementation-ready specification

### 6.1 Level files

The checked design files for 02-04 are in `design/chapter1/levels/` (inside a `.gdignore`
folder: not imported, not exported). Levels 01 and 05 are the prototype files
`design/gate_proto/levels/proto_a.json` and `proto_b.json`; when Chapter 1 is built they are
copied with only `id` and `name` changed (`ch1-01`, `ch1-05`) and checked again.

Coordinates are `[x, y]` (x = column, y = row) from the top-left. Moves are
`[piece, direction, [landing x, y]]` or `[piece, "exit"]`; each counts as one move.

**Level 01 "First Door"** (proto A, unchanged)
```
    0 1 2 3 4
 0  . R . . .
 1  . R . . .
 2  . . . . . |  red door: right edge, rows 2-3
 3  . . . . . |
 4  . . . . .
```
Solution (2): red down to (1,2); red exits right.

**Level 02 "Around the Stone"** (`ch1_02.json`)
```
    0 1 2 3 4
 0  . . . . . |  blue door: right edge, row 0
 1  # # . . .
 2  . . . . .
 3  B B B . .
 4  . . . . .
```
Blue I3h at (0,3); walls at (0,1) and (1,1). Solution (3): blue right to (2,3); blue up to
(2,0); blue exits right. The stones stop the bar at row 2 where it starts, and it can only
leave end-first along row 0.

**Level 03 "Make Way"** (`ch1_03.json`, tutorial tier)
```
    0 1 2 3 4
 0  R . . . .
 1  R r . . .
 2  . . . . .
 3  . . . . .
 4  . . . . .
        -  red door: bottom edge, column 2
```
Red I2v at (0,0); red dot at (1,1). Solution (4): dot right to (2,1); dot exits down; bar right
to (2,0); bar exits down. Taking the bar around the dot instead costs a move.

**Level 04 "Crossing"** (`ch1_04.json`)
```
    0 1 2 3 4
 0  . . . . .
 1  . . R . . |  blue door: right edge, row 1
 2  b b R . .
 3  . . . . .
 4  . . . . .
      -  red door: bottom edge, column 1
```
Red I2v at (2,1); blue I2h at (0,2). Solution (5): blue up to (0,1); red down to (2,2); blue
exits right; red left to (1,2); red exits down. The red bar stands across blue's row; the blue
bar lies across red's way to column 1.

**Level 05 "Who Goes First"** (proto B, unchanged). Solution (6): see `proto_b.json`.

### 6.2 Measured results

2026-12-11, Windows 10, Godot 4.7.2 headless, desktop. Commands and results (after the waiver
was hardened):
- `proto_gates_check.gd -- res://design/chapter1/levels/` (02-04 plus the self-tests):
  exit code 0, `0 failure(s), 1 waiver(s), 87 pass(es)`.
- `proto_gates_check.gd` with no argument (prototypes A, B, C plus the self-tests):
  exit code 0, `0 failure(s), 0 waiver(s), 103 pass(es)`; `three prototype levels found (3)` passes as before.

CI (`.github/workflows/godot-ci.yml`, `headless` job) runs both commands, fails on any
failure, and requires the prototype run to report the three-level count and 0 waivers and the
Chapter 1 run to report exactly 1 waiver.

| Level | Par (proven) | Optimal sequences | All gates full-edge | Each gate full-edge alone | Dependencies (PuzzleMetrics) | Similarity to previous |
|---|---|---|---|---|---|---|
| 01 | 2 | 1 | 1 | 1 | none (one piece) | - |
| 02 | 3 | 1 | 1 | 1 | none (one piece) | 0.35 |
| 03 | 4 | 1 | 2 | 2 | bar blocked by dot; genuine: no (waived, tutorial) | 0.25 |
| 04 | 5 | 16 | 2 | 3 (red), 4 (blue) | each bar blocked by the other; genuine: yes | 0.75 (reviewed below) |
| 05 | 6 | 11 | 3 | 4 (red), 5 (blue) | proven chain; genuine: yes | 0.65 |

- **03 to 04, similarity 0.75:** both are 5x5 with dominoes, and both fingerprints have the
  generic pattern "mixed". The puzzles differ in kind: 03 is a one-way block with one colour and
  one door; 04 is a mutual block with two colours and two doors.
- **Level 04's 16 optimal sequences:** two plans (blue moves first, or red does) times
  interleavings. No layout of this concept on 5x5 has fewer than 16, and none needs more than
  5 moves (exhaustive search). That suits a fourth level, which should feel forgiving.
- **Solver cost (PuzzleMetrics, desktop):** 01 3 ms, 02 7 ms, 03 0.5 s, 04 0.5 s, 05 13.7 s
  (the optimal-sequence count dominates). Proto C's full check is the slowest of the five
  prototype-era levels; the 60 s budget (criterion 10) must be measured for 6x6 and 7x7 levels
  as they are authored.

### 6.3 Build plan (after GP-1 is merged)

No engine or rule change: the shared `PuzzleEngine`, `BoardGeometry` and Carved Pearl skin.

1. `levels_v2/chapter1/ch1_01.json` to `ch1_05.json`: the five checked files (01 and 05 with new
   ids). The checker gains a playable-copy equality check for this folder, as `gate_proto` has
   on the GP-1 branch.
2. `CampaignCatalog`: a `CHAPTER_1` branch beside `GATE_PROTO`, listing the five files in order.
3. Progress: `ProgressStore.open("user://chapter1/")`, the same seam `GameLaunch` uses for
   `user://gate_proto/`. Classic's `progress.save` and `progress_v2.save` are not read or
   written, and nothing is migrated.
4. Route: the existing developer-only Gate Prototype entry gains Chapter 1; nothing is
   activated for players. `gameplay/engine` stays `legacy`.
5. Tests: the chapter check in CI; an isolation test proving that playing Chapter 1 leaves the
   Classic save digests unchanged (as `test_gp1_isolation` does for the prototype); every test
   on a `user://` sandbox only.
6. QA: windowed playthrough of each solution at 360x800, 393x852 and 411x891, then the human
   playtest (criterion 12). A device run needs owner approval for the Galaxy M31.

Rollback: delete `levels_v2/chapter1/`, the catalog branch and the route entry; nothing else
depends on them. `user://chapter1/` can be left or removed without touching Classic data.

Levels 06-20 are not authored until 01-05 are playable, reviewed and accepted.

## 7. Readability check (desktop render, not a device)

A scratch copy of `test/shot_gp1.gd` rendered mock 7x7 and 7x8 boards (six colours, every shape,
a wall pair) in the board area GameScreen gives, on `main` (GP-1 step 2a: Carved Pearl frame and
doors; pieces are drawn flat because the Pearl pieces are in #33). Windowed, exit code 0, 8
screenshots, 0 dropped shapes.

| Screen | Cell size, 7 columns (measured) |
|---|---|
| 360x800 | 41.8 px |
| 393x852 | 45.7 px |
| 411x891 | 47.7 px |
| Galaxy M31 canvas, 720x1560 (desktop window) | 83.6 px |

- The board is width-limited: 7x8 has the same cell size as 7x7, so 8 rows cost nothing.
- 7 columns is the chapter's maximum. At 360x800 a 1-cell piece on a 7-column board is a
  41.8 px target, under the 48 dp touch guideline. Keep dots off 7-column boards where possible
  (17 has one; it is reviewed when 17 is authored).
- All six colours have a glyph (`ThemeTokens.GLYPHS`: circle, square, triangle, diamond, star,
  hexagon), and the glyphs are drawn on the door channels on `main`. Piece glyphs arrive with
  #33; their size on 7-column boards is checked again after GP-1 is merged.
- No device was used. Phone readability still needs a device check.
