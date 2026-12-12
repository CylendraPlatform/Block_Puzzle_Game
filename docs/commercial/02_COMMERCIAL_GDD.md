# 02 — Commercial Game Design Document

Status: DRAFT for owner review · Baseline: owner decisions D1–D10 (2026-12-12) · Code baseline: `origin/main` 8b62f3f

Evidence labels used in this pack: **VERIFIED** = seen in code or a test run, with a citation; **INFERRED** = reasoned from code without a run; **UNVERIFIED** = stated only by a document, or an assumption. Design targets in this document are proposals, not measurements.

## 1. Product summary

An original sliding-block puzzle for Android. The player slides coloured blocks across a grid and out through doors (gates) of the matching colour. Each level is a deterministic, solver-verified puzzle with a proven shortest solution.

The commercial product has two separate modes:

| Mode | Engine | Content | Status |
|---|---|---|---|
| **Classic** | legacy (`gameplay/engine="legacy"`, `project.godot:34`) | the existing 100 levels, unchanged | shipped behaviour, VERIFIED |
| **Campaign** (new) | PuzzleEngine v2 through its own player-facing route (D3) | at least 100 new original levels in 10 chapters | to build |

Classic and its saved progress are preserved (D3). Moving Classic to v2 is a separate, future owner decision.

## 2. Design pillars

1. **Fair puzzles.** Every mandatory level is solvable without purchases, hints or boosters (D5). Every level has a solver-proven shortest solution (par).
2. **Readable state.** The board shows exactly the authoritative `PuzzleState`: gate colour, locked or open, counter values (D8). Colour is never the only cue.
3. **Mastery over pressure.** No universal move limit and no universal fail state (D5). Pressure is opt-in through optional challenges.
4. **Respectful economy.** One soft currency, coins, earned by playing (D7). Nothing is sold at launch. Failure is never manufactured to drive spending.
5. **Original content.** Each level teaches or combines an idea; near-duplicates are rejected by tooling and review.

## 3. Core loop

1. Pick a level from the chapter map.
2. Read the board, plan, slide pieces. Undo and Restart are always free.
3. Win when every required piece has exited. Stars are awarded against par.
4. Earn coins: first clear, new best star tier, chapter clear.
5. Optionally replay for 3 stars, or take an optional challenge.
6. Spend coins on hints when stuck. Hints never reset progress (D6).

## 4. Scoring and challenges (D5)

Three separate concepts. None of them is a universal move limit.

### 4.1 Par stars (every level)
- **Par** is the shortest solution proven by `SolverV2` (BFS). The formula exists (VERIFIED, `scripts/core/catalog.gd:80-87`): 3 stars when `moves <= par`; 2 stars up to `par + max(2, ceil(par/2))`; otherwise 1 star.
- Moves are counted by `ClassicScore` (VERIFIED, `scripts/core/classic_score.gd`): Undo does not refund a move, Restart resets the count. The campaign keeps this rule (proposal) so par cannot be reached by undoing; the UI must state it, because QA on PR #37 found players lose a star after an Undo without being told.
- A win always gives at least 1 star. Stored stars never decrease (best-ever; VERIFIED `ProgressStore.record_completion`, `progress_store.gd:59`).

### 4.2 Optional move-budget challenge
- A separate optional level field (proposed `challenge.move_budget`). It is not in the schema yet, and the validator rejects unknown fields today (VERIFIED `level_validator.gd:550`), so it needs a schema change with validator and solver support.
- Entered by choice from the level card. Exceeding the budget ends the challenge attempt only; the player may continue the same board in normal mode.
- Tracked separately from stars and never required for progress.

### 4.3 Optional timer challenge
- Timers are session state, not puzzle definition: the validator rejects `rules.timer_seconds` (VERIFIED `level_validator.gd:154-155`). A timer challenge is therefore a session policy attached by the campaign catalog, never a level-file rule.
- Same rules as 4.2: opt-in, never required, never resets progress.
- Mechanic-driven failure (for example a timer bomb) is outside launch scope.

### 4.4 Booster- and hint-assisted scoring
- An attempt in which a gameplay-altering booster was used is capped at **2 stars** (proposal). It can never award perfect stars automatically (D5).
- Proposal: an attempt in which a hint was shown is also capped at 2 stars, so 3 stars always mean an unassisted solve. The owner may relax this; open item OI-3 in `DECISIONS_REGISTER.md`.
- The attempt record stores `assisted: true` so local analytics can separate assisted wins.

## 5. Hints (D6)

- Each campaign level ships a precomputed, solver-verified solution path produced offline by the content pipeline.
- **On path:** when the current state's canonical hash equals a state on the stored path, the hint highlights the next move from the path.
- **Off path:** the hint offers *Rewind to the last on-path state*. Rewind is applied as ordinary undo steps through the session history, so it is reversible in the same way any undo is, and it never resets level progress, stars or coins.
- No unbounded live search on the device. A capped, time-limited local search from the current state may be added only if profiling (D9) shows it fits a fixed budget on reference hardware.

## 6. Boosters (D7)

Boosters are optional, cost coins, and act only through deterministic engine actions, so the solver, undo, replay and state hash stay consistent.

| Booster (proposal) | Engine semantics | Star cap |
|---|---|---|
| Clear blocker | applies the existing `remove_blocker` effect (`scripts/core/effects.gd`) to one chosen blocker | 2 |
| Reveal piece | applies the existing `reveal_piece` effect to one hidden piece | 2 |

Rules: a booster is recorded as an action in the session history and is undoable; each level has an allow-list so a booster cannot remove the lesson; the level must remain solvable with and without the booster (checked offline by the solver); no booster skips a level.

## 7. Campaign structure

- 10 chapters, at least 100 levels (blueprint in `05_CHAPTER_BLUEPRINT_100_LEVELS.md`). Chapter 1 levels 01–05 already exist on draft PR #37 (dev route only).
- Chapter map with linear unlock inside a chapter. The next chapter unlocks when the current chapter's mandatory levels are won; stars are not required.
- Each chapter introduces at most one new mechanic, with a first-time explanation card and a pure teaching level before any combination.
- Relief (deliberately easier) levels follow difficulty peaks.

## 8. Accessibility and readability

- A colour-blind symbol for every colour, on pieces and gates. Glyphs exist for six colours in the Pearl theme; pieces show them since GP-1 PR #33 (VERIFIED in the earlier audit).
- Gates drawn from live state: open; locked (lock symbol and dimming); counter badge with the current value; colour-switch gate showing its current colour and symbol, plus a next-colour cue (D8).
- Touch targets of at least 48 dp: boards stay at 7 columns or fewer, and single-cell pieces stay off 7-column boards (41.8 px cells at 360 px width, from `design/chapter1/CHAPTER1_DESIGN.md` on PR #36/#37).
- English-only UI (CLAUDE.md golden rule).

## 9. Out of scope for the first commercial release

Real billing, real ads and remote analytics (D7; they also require the G2 escalation in D2). Lives or energy. Selling coins. Live-ops (daily challenge, leagues). New engine mechanics beyond the existing eight (sticky pieces, joined locks, rotation). Moving Classic to v2.

## 10. Acceptance for this document

- Owner confirms section 4.4 (star caps, OI-3) and section 7 (chapter unlock rule, OI-4).
- Every requirement here is traced in `TRACEABILITY_MATRIX.md` to a roadmap item (06) and a QA gate (07).
