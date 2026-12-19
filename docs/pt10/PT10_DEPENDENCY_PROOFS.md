# PT-10 Dependency Proofs

**Search Tool:** `_has_counterexample_before()` in `tools/build_pt10_prototypes.py` (`max_states = 60000`)

## 1. Claimed Ordering Dependencies
| ID | Claimed Dependency | Rule-Invariant Proof | 60k Counterexample Search | Classification |
|---|---|---|---|---|
| `p10_c` Dep 1 | `r1` cannot exit before `b1` exits | `g_left` is the only gate accepting `red` and has `initial_state = "locked"`, `unlock_when: piece_exited(b1)` | `0` counterexamples found in `60,000` states (`SUPPORTED_NOT_PROVEN` by BFS cap) | **PROVEN** (by rule invariant; `SUPPORTED_NOT_PROVEN` by bounded BFS) |
| `p10_c` Dep 2 | `g1` cannot exit before `r1` exits | `g_bot` is the only gate accepting `green` and has `initial_state = "locked"`, `unlock_when: piece_exited(r1)` | `0` counterexamples found in `60,000` states | **PROVEN** (by rule invariant; `SUPPORTED_NOT_PROVEN` by bounded BFS) |
| `p10_d` Dep 1 | `g3` (and all green pieces) cannot exit before `b5` exits | `g_bot` is the only gate accepting `green` and has `counter: 2` decremented by `b5` and `r1` | `0` counterexamples found in `60,000` states | **PROVEN** (by rule invariant; `SUPPORTED_NOT_PROVEN` by bounded BFS) |
| `p10_d` Dep 2 | `g3` (and all green pieces) cannot exit before `r1` exits | `g_bot` requires both `b5` and `r1` triggers to reach `counter == 0` | `0` counterexamples found in `60,000` states | **PROVEN** (by rule invariant; `SUPPORTED_NOT_PROVEN` by bounded BFS) |

*Note: Bounded BFS (`60,000` states) could not exhaust all unreachable permutations before hitting its state cap, so the standalone search classifier recorded `SUPPORTED_NOT_PROVEN`, while `LevelValidator` + `PuzzleEngine` gate-lock invariants establish `PROVEN` for all four ordering constraints.*
