# M-06 Assessment: blocker `counter_remaining`

Status: **owner decision recorded: alternative B** (see section 6). Not implemented in PR #42.
Until the removal lands, the OI-5 position holds: the field stays in the schema, and new
commercial campaign content may not use it. Base: `main` `a3490fe`, branch
`feat/r2-state-true-rendering`.

## 1. What the field does today (VERIFIED)

A blocker may set `counter_remaining` (a whole number ≥ 0; absent means -1). The validator checks
it, `PuzzleState` stores it, and the engine's integrity check verifies it. It is part of the
canonical state text, so it feeds the state hash and the solver's search key.

No effect or rule ever changes it. `decrement_counter` targets gates only. A blocker is removed
only by `remove_blocker`, whatever its counter says. The field is dead data: a level author who
sets it gets no behaviour, and the board shows nothing for it.

## 2. What R2 changed

- `CampaignRules.check` reports `DEPRECATED_FIELD` for any blocker that sets it.
  `proto_gates_check` runs that check, so CI rejects it in the gate prototype and Chapter 1
  folders and in any campaign folder added to that check later.
- `LevelValidator` still accepts it; only a comment marks it deprecated. Every existing file
  still parses, and the runtime is unchanged.
- `test_r2_state_rendering` covers both behaviours: the validator and engine still accept the
  field, and it is never decremented, even across a full solved run.

## 3. Inventory

| Kind | Location | Use |
|---|---|---|
| Validator | `scripts/core/level_validator.gd`: `BLOCKER_FIELDS`, the blocker check (~line 444) | accepts the field, requires a whole number ≥ 0 |
| State | `scripts/core/puzzle_state.gd`: `from_definition` (~60-66), `duplicate` (~97), canonical lines (~131) | stores it, copies it, writes `blocker <id> active=<0/1> counter=<n>` into the canonical text |
| Engine | `scripts/core/puzzle_engine.gd`: `_state_problem` (~439-441), expected blockers (~483-494) | integrity check against the definition |
| Campaign rule | `scripts/core/campaign_rules.gd` | `DEPRECATED_FIELD` (new in R2) |
| Tests | `test/test_m1_1_phase_a.gd:92` (an out-of-range counter is rejected), `test/test_v2_solver.gd:193` (sentinel -1 in a hand-built state), `test/test_r2_state_rendering.gd` (`_blocker_counter_deprecation`) | |
| Level files | none. No file under `levels_v2/` sets it (checked by `test_r2_state_rendering`); Classic `levels/` has no blockers | |
| Saves | none. Progress saves store level ids, stars and moves; they never store `PuzzleState` | |
| Docs | `TECHNICAL_DESIGN_v2.0.md`, `architecture/M1_1_EFFECT_RUNTIME_DESIGN.md`, `roadmap/M1_2_VISUAL_INTEGRATION_PLAN.md`, `research/GAP_ANALYSIS.md`, and the commercial pack (01, 03, 06, 07, 08, decisions, traceability) | describe the field |

## 4. The two alternatives

### A. Implement decrement semantics

Blockers would count down and disappear at 0, like counter gates.

Work needed:
- a new effect (for example `decrement_blocker`), or a widened `decrement_counter` with a target
  kind. Either one changes the effect schema;
- validator rules for the new effect and its target;
- engine resolution, including a cascade rule for a blocker reaching 0, and the integrity check;
- solver: no structural change, because the counter is already in the search key;
- rendering: a count on the blocker tile, with the same tests M-03 has for gates;
- tests at the same depth as M-03;
- a tutorial level and a first-time card (M-07), because it would be a new mechanic for players.

Compatibility: existing files are unaffected, since none sets the field. The state text and hash
are unchanged for levels without blockers or without the field. Hint tables (R5) are not built
yet, so nothing stored needs rebuilding.

Cost and risk: medium. It is a new mechanic, with the design, solver-cost and teaching cost that
any mechanic carries (D9). It is only worth doing if level design wants a counting blocker that a
counter gate cannot express.

### B. Remove the field in a later schema version

Work needed:
- a schema version bump, so the validator rejects the field for the new version and still
  accepts it for older versions, or strips it on load with a note;
- the state drops the field, so the canonical blocker line becomes `blocker <id> active=<0/1>`;
- the engine integrity check is updated;
- the two existing tests are updated, and the docs are revised.

Compatibility:
- Level files: none uses the field, so no file needs rewriting.
- Saves: unaffected (see the inventory).
- State hash and search key change for every level with a blocker, because the canonical line
  loses `counter=-1`. Anything keyed by those strings must be regenerated. Today that is nothing
  persistent: hint tables arrive in R5. Removing the field before R5 builds hint tables avoids
  any migration. After R5, every hint table for a level with a blocker would need rebuilding.
- Old builds reading new levels: a new-version file without the field still loads in an old
  build (absent means -1). An old build would reject a file at the new schema version if the
  loader checks versions strictly, so the version bump needs the usual "newer content needs a
  newer app" handling.

Cost and risk: low, if done before R5. The risk grows once hint tables or other persistent data
key on the state text.

## 5. Recommendation

Keep the OI-5 position through R2 and R3: the field stays, and campaign content may not use it.
Decide before R5 starts building hint tables.

- If no planned level needs a counting blocker, take **B** in the same schema bump as other
  R5-era changes. It is cheap and removes a field that suggests behaviour the engine does not
  have.
- If level design wants counting blockers, take **A** as a full new mechanic, scheduled like any
  other (tutorial, tests, solver cost), not as a quick fix.

## 6. Owner decision (recorded in PR #42 review)

**Alternative B.** Remove the unused blocker `counter_remaining` field in a separately reviewed
compatibility and schema change, **before R5 hint-table generation**.

- It is **not** removed in PR #42. This PR records the decision only.
- Through R3 the existing position stays: the field is deprecated, still parsed and validated,
  and `CampaignRules` rejects it in new campaign content (`DEPRECATED_FIELD`).
- The removal is its own change with its own review. Scope as in section 4 B: schema version
  bump, loader handling of older files, canonical blocker line without `counter=`, engine
  integrity check, the two tests, the docs. It must land before any hint table or other
  persistent data is keyed on state text.
- Alternative A (decrement semantics) is not planned.
