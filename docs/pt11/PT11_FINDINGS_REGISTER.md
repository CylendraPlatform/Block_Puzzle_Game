# PT-11 Findings Register

| ID | Severity | Area | Finding | Resolution / Status |
|---|---|---|---|---|
| PT11-F01 | Info | Opening Reversibility | Bounded A* (`8k` states) proved all Turn-0 slides (`6/6` on `P11-A`, `9/9` on `P11-B`) remain recoverable rather than creating unrecoverable Turn-0 traps. | **Disclosed honestly:** Recorded in `PT11_OPENING_DEPENDENCY_ANALYSIS.md` (`REFUTED` for Turn-0 dead ends; `PROVEN` for `5`-step and `3`-step minimum depth before 1st exit). |
| PT11-F02 | Info | Shallow BFS Dead-End Sampling | `500`-state unweighted BFS in `build_pt11_prototypes.py` is too shallow to prove dead ends on 20–40 step boards. | **Mitigated:** Excluded shallow `3/3` claim from `PT11_DIFFICULTY_CURVES.md` and ran `8k` bounded A* check instead. |
| PT11-F03 | Low | `GameScreen` Title Pill | Long names (`P11-A Opening ...`, `P11-B Cascadin...`) ellipsize inside the top title pill on `1080x2340`. | **Open (Minor UI polish):** Non-blocking for Lab playtesting. |
| PT11-F04 | Info | Gate 15 Acceptance | Founder human playtesting of `P11-A` and `P11-B` on `Blockscapes-PT11-Lab.apk` is pending. | **Pending.** |
