# PT-13B5 Onboarding Assessment (`a01`–`a05`)

**Evidence Boundary:** Assessments below reflect structural/solver metrics and M31 visual inspection. Real-user first-time player comprehension remains a hypothesis pending human playtesting.

---

## 1. Educational Progression Across `a01`–`a05`

| Level | Core Concept Taught | Immediate Exits | Witness Steps | Recovery Margin (`VIABLE / Total`) | Assessment |
|---|---|---:|---:|---|---|
| **a01** | Dragging a block to its matching-color gate | `2` | `2` | `9 / 9` (`100%`) | Zero ambiguity; player can exit either `r1` or `b1` immediately. |
| **a02** | Matching 3 colors across `L+R+T` gates | `2` | `4` | `10 / 10` (`100%`) | Reinforces color/direction matching with `1` non-exit slide. |
| **a03** | Aligning `b1` to its gate and clearing space for `g1`/`r1`/`r2` | `0` | `8` | `14 / 14` (`100%` slides) | Introduces `0` immediate exits (`2` steps to 1st exit: `b1` slides right and exits, then `g1`/`r1`/`r2` clear) with zero traps. |
| **a04** | Clearing space for larger `L`-pieces (`6x5`) | `0` | `9` | `10 / 10` (`100%`) | Teaches progressive space liberation (`3` steps to 1st exit). |
| **a05** | Combining 4 colors, 2 voids, and 5 pieces (`6x6`) | `0` | `11` | `13 / 13` (`100%`) | Bridges into `a06` (`6x6`, `0.382` occ, `13` steps, `0` init exits). |

---

## 2. Global UX Recommendation (Outside PT-13B5 Scope)

Per PT-13B5 protected scope, no global UI or tutorial overlay was modified. As noted in PT-13A (`F-07`), adding a lightweight first-launch drag cue on `a01` remains recommended for a future UI pass.
