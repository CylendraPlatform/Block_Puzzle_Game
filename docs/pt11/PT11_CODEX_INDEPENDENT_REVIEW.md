# PT-11 Independent Codex Review

**Reviewer:** OpenAI Codex CLI (`codex exec --sandbox read-only`)  
**Log:** `build/logs/pt11_codex_review.txt`  
**Note:** Captured separately from implementation team self-checks.

---

## Verdict: CONDITIONAL PASS

### Findings
- **Opening dependencies: CONDITIONAL**
  - Exact BFS evidence supports no immediate exits and minimum first-exit depths of 5 moves (`P11-A`) and 3 moves (`P11-B`).
  - Claims are appropriately limited where necessary (witness-based opening pieces, optimality marked unknown).
  - *Follow-up applied:* Reconciled `viable_initial_actions` / `dead_initial_actions` terminology in `PT11_OPENING_DEPENDENCY_ANALYSIS.md` (`1.5k` unweighted BFS screen vs. `8k` bounded A* recoverability).
- **Difficulty-curve evidence: CONDITIONAL**
  - Checkpoint data is internally consistent (`free_cells` increases monotonically, remaining pieces/steps decrease), demonstrating space liberation; human difficulty perception remains pending Founder playtesting.
- **Solver, hints, and fairness: CONDITIONAL PASS**
  - Both levels are validator-clean, have zero immediate exits, replayable witnesses, and isolated/free PT-11 hints.
  - *Follow-up applied:* Stated the finite `95`-state hint-table coverage limitation directly in `PT11_SOLVER_AND_HINT_EVIDENCE.md`.
- **Regression and isolation: PASS**
  - `PT09Lab`, `PT10Lab`, `a01`–`a60`, Classic, and commercial economy/save isolation are preserved.
