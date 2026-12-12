# 02 — Commercial Game Design Document

Status: DRAFT rev 2 (owner review of PR #40) · Baseline: owner decisions D1–D10 and OI-1…OI-11 (`DECISIONS_REGISTER.md`) · Code baseline: `origin/main` 8b62f3f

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
3. **Mastery over pressure.** No universal move limit and no universal fail state (D5). Pressure is opt-in through optional challenges. No challenge is made frustrating to drive spending.
4. **Respectful economy.** One soft currency, coins, earned by playing (D7). Nothing is sold at launch. Running out of coins never blocks progress.
5. **The player's route is valid.** A solution that differs from the stored one is never called wrong (§5).
6. **Original content.** Each level teaches or combines an idea; near-duplicates are rejected by tooling and review.

## 3. Core loop

1. Pick a level from the chapter map.
2. Read the board, plan, slide pieces. Undo and Restart are always free.
3. Win when every required piece has exited. Stars are awarded against par.
4. Earn coins: first clear, new best star tier, chapter clear, optional challenges.
5. Optionally replay for 3 stars, or take an optional challenge.
6. When stuck: a free dead-end check and rewind, or a paid hint for the next move (§5).

## 4. Scoring and challenges (D5)

Three separate concepts. None of them is a universal move limit.

### 4.1 Par stars (every level)
- **Par** is the shortest solution proven by `SolverV2` (BFS). The formula exists (VERIFIED, `scripts/core/catalog.gd:80-87`): 3 stars when `moves <= par`; 2 stars up to `par + max(2, ceil(par/2))`; otherwise 1 star.
- **Undo scoring (OI-2, approved):** Classic-compatible. Moves are counted by `ClassicScore` (VERIFIED, `scripts/core/classic_score.gd`): Undo does **not** refund a scoring move; Restart resets the count.
- **UI requirement:** the HUD shows the move count next to par; the first time the player presses Undo in the campaign, a one-line note explains "Undo keeps your move count. Restart resets it."; the level card states the rule. QA on PR #37 found players otherwise lose a star after Undo without knowing why.
- A win always gives at least 1 star. Stored stars never decrease (best-ever; VERIFIED `ProgressStore.record_completion`, `progress_store.gd:59`).

### 4.2 Optional move-budget challenge
- A separate optional level field (proposed `challenge.move_budget`). It is not in the schema yet, and the validator rejects unknown fields today (VERIFIED `level_validator.gd:550`), so it needs a schema change with validator and solver support.
- Entered by choice from the level card. Exceeding the budget ends the challenge attempt only; the player may continue the same board in normal mode.
- The budget is never below par and never tuned to be frustrating; it is tracked separately from stars and never required for progress.

### 4.3 Optional timer challenge
- Timers are session state, not puzzle definition: the validator rejects `rules.timer_seconds` (VERIFIED `level_validator.gd:154-155`). A timer challenge is therefore a session policy attached by the campaign catalog, never a level-file rule.
- Same rules as 4.2: opt-in, never required, never resets progress.
- Mechanic-driven failure (for example a timer bomb) is outside launch scope.

### 4.4 Assisted scoring (OI-3, approved)
- An attempt in which a **hint** was delivered, or a **gameplay-altering booster** was applied, is capped at **2 stars**. A 3-star result is always unassisted (D5, OI-3).
- The free dead-end check and rewind (§5) do not cap stars; they are equivalent to Undo.
- The attempt record stores `assisted: true` so local analytics can separate assisted wins.

## 5. Hints (D6, revised)

A single stored optimal solution cannot represent every valid player route. Hints therefore classify the player's **current state**, not the player's history, using offline-computed knowledge plus a strictly bounded on-device check.

### 5.1 Hint knowledge per level (computed offline by the content pipeline)

| Tier | When used | What ships with the level |
|---|---|---|
| **A — full solvable-state table** | the level's whole reachable state space fits the offline cap (**provisional until R8 profiling:** ≤ 20,000 reachable states) | every reachable **solvable** state, keyed by the solver's canonical state key, with its exact optimal distance to a win. Because the enumeration is complete, any reachable state missing from the table is a **proven dead end**. |
| **B — optimal-solution graph** | larger levels | every state on any optimal solution (the graph SolverV2 already explores when counting optimal solutions), with distances. |

Size budget, **provisional until R8 profiling:** ≤ 8 MB of hint data for all campaign levels, measured when the data is exported in R5-a. A level that cannot meet its tier's budget is simplified or deferred.

### 5.2 State classification at hint time

| Class | Meaning | How determined | What the player sees | Cost |
|---|---|---|---|---|
| **ON_OPTIMAL** | the state lies on a known optimal line (moves so far + remaining distance = par) | Tier A or B lookup | "Next step" highlight: a move to a child state with distance − 1. If several exist, prefer the one moving the piece the player moved last. | hint price |
| **SOLVABLE_OFF_PATH** | a win is still reachable, by a route longer than par or different from any stored line | Tier A lookup (finite distance); Tier B: bounded search reaches a stored state or a win | "Your route still works" plus a next-step highlight toward the nearest known solution. Never described as wrong. | hint price |
| **DEAD_END** | no win is reachable from this state | Tier A: reachable state absent from the table; Tier B: bounded search exhausts every reachable state without a win | "This position can't be solved. Rewind?" with the last solvable state named | free |
| **UNKNOWN** | not decidable within budget | Tier B bounded search hits its budget | "No hint found quickly." Offers rewind to the last state known to be solvable. | free (coins are not taken) |

Bounded on-device search: breadth-first from the current state, capped by state count and wall-clock time (**provisional until R8 profiling:** 5,000 states / 100 ms; final values from R8 measurements on reference hardware, ARM only with authorization). No unbounded live search (D6).

### 5.3 Rewind (optional and reversible)
- Rewind is offered, never forced. It moves the board back to the most recent state in this attempt's history that is known solvable (ON_OPTIMAL or SOLVABLE_OFF_PATH), using ordinary undo steps.
- Before rewinding, the current state is kept as a **return point**. "Return to where I was" stays available until the player makes a new move, so a rewind can always be reversed.
- Rewind never resets level progress, stars, coins or the move count (OI-2: undo steps do not refund moves).

## 6. Boosters (D7)

Boosters are optional, cost coins, and act only through deterministic engine actions, so the solver, undo, replay and state hash stay consistent. Purchase and application follow the transaction lifecycle in `04_GAME_ECONOMY_SPEC.md` §6, which guarantees no double application and no coin loss for a booster that was not delivered.

| Booster (proposal) | Engine semantics | Consumption rule | Star cap |
|---|---|---|---|
| Clear blocker | applies the existing `remove_blocker` effect (`scripts/core/effects.gd`) to one chosen blocker | charged only if the level is won with this booster's own application active; Restart, leaving the level, or winning after undoing it refunds it; Undo → Reapply in the same attempt costs nothing extra | 2 |
| Reveal piece | applies the existing `reveal_piece` effect to one hidden piece | charged when applied (the information has been delivered); Undo, Restart and Leave do not refund it | 2 |

Rules: a booster is recorded as an action in the session history; each level has an allow-list so a booster cannot remove the lesson; the level must remain solvable with and without the booster (checked offline); no booster skips a level. Re-applying the same booster kind after undoing it in the same attempt uses the existing purchase (no second charge).

## 7. Campaign structure

- 10 chapters × 10 levels is the baseline (OI-7). Allocation between chapters may change when playtests support it; the launch total stays at least 100 levels. Chapter 1 levels 01–05 exist on draft PR #37 (dev route only).
- Chapter map with linear unlock inside a chapter. **The next chapter unlocks when all mandatory levels of the current chapter are completed; stars are not required (OI-4).**
- Each chapter introduces at most one new mechanic, with a first-time explanation card and a pure teaching level before any combination.
- Relief (deliberately easier) levels follow difficulty peaks.

## 8. Accessibility and readability

- A colour-blind symbol for every colour, on pieces and gates. Glyphs exist for six colours in the Pearl theme; pieces show them since GP-1 PR #33 (VERIFIED in the earlier audit).
- Gates drawn from live state: open; locked (lock symbol and dimming); counter badge with the current value; colour-switch gate showing its current colour and symbol, plus a next-colour cue (D8).
- Touch targets of at least 48 dp: boards stay at 7 columns or fewer, and single-cell pieces stay off 7-column boards (41.8 px cells at 360 px width, from `design/chapter1/CHAPTER1_DESIGN.md` on PR #36/#37).
- English-only UI (CLAUDE.md golden rule).

## 9. Out of scope for the first commercial release

Real billing, real ads and remote analytics (D7; they also require the G2 escalation in D2). Lives or energy. Selling coins. Wallet caps (OI-6). Live-ops (daily challenge, leagues). New engine mechanics beyond the existing eight (sticky pieces, joined locks, rotation). Moving Classic to v2. Coin sinks beyond hints and boosters are planned but deferred until the economy is playtested (OI-6, `04` §7).

## 10. Acceptance for this document

- Every requirement here is traced in `TRACEABILITY_MATRIX.md` to a roadmap item (06) and a QA gate (07).
- OI-2, OI-3, OI-4 and OI-7 are approved and reflected in §4.1, §4.4 and §7.
