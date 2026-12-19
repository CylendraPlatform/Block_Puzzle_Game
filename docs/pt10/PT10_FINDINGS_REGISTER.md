# PT-10 Findings Register

| ID | Severity | Area | Finding | Resolution / Status |
|---|---|---|---|---|
| PT10-F01 | High | `p10_d` Trigger Schema | `verify_pt10_lab.gd` flagged `effect.by` on `decrement_counter` as unsupported in schema v2. | **Resolved:** Removed `by` field from `p10_d.json` and `build_pt10_prototypes.py`; `LevelValidator.validate_v2()` passes with 0 diagnostics. |
| PT10-F02 | High | `p10_c` Start Exits | `verify_pt10_lab.gd` caught `y1` immediate exit on `p10_c`. | **Resolved:** Adjusted `g_right` span (`lo=1, hi=2`) and `g2` position (`[6,1]`); `p10_c` now has `0` immediate exits and `26` verified steps. |
| PT10-F03 | Info | `test_pt05db_responsive.gd` | Previously reported `360x800 MainMenu matches viewport` failure passed cleanly (`0 failure(s)`) in windowed PT-10 run. | **Resolved / Verified.** |
| PT10-F04 | Low | `GameScreen` Title Pill | Long prototype names (`P10-A Near-Full...`) ellipsize inside the top title pill on `1080x2340`. | **Open (Minor UI polish):** Non-blocking for Lab playtesting. |
| PT10-F05 | Info | Founder Acceptance | Human playtesting of `P10-A`–`P10-D` on `Blockscapes-PT10-Lab.apk` is pending. | **Pending:** Gate 17 awaits Founder playtest. |
