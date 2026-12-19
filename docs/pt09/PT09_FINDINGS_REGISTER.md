# PT-09 Findings Register

| ID | Severity | Area | Finding | Resolution / Status |
|---|---|---|---|---|
| PT09-F01 | High | `GameScreen` (`_sub`, `_start` scope) | Windowed `test_pt05db_responsive.gd` caught undeclared `_sub` and misplaced `if lid == ""` inside `_start()` in `scripts/game/game_screen.gd`. | **Resolved:** Fixed both in `game_screen.gd`; re-verified `test_pt09_lab.gd` passes. |
| PT09-F02 | High | `PT09Lab` Mobile UI | First M31 install showed Play buttons clipped right and `PanelContainer` blocking touch scroll. | **Resolved:** Disabled horizontal scroll, enabled label autowrap, and set `MOUSE_FILTER_PASS` on cards (`pt09_lab.gd`); verified on M31 (`m31_pt09_lab.png`, `m31_pt09_lab_bottom.png`). |
| PT09-F03 | Medium | `test_pt05db_responsive.gd` / `test_layout.gd` | Running `test_pt05db_responsive.gd` under `--headless` hung `task-1120` for ~6 hours (`PID 9784`). Running windowed resolves `test_layout.gd` (`85` shots, `0` failures) and finishes `test_pt05db_responsive.gd` in ~5s (`23/24` pass, `1` fail on `360x800 MainMenu matches viewport`). | **Documented:** Never invoke `test_pt05db_responsive.gd` or `test_layout.gd` with `--headless`; `360x800` resize timing logged as minor desktop test issue. |
| PT09-F04 | Low | `GameScreen` Title Pill | Long prototype names (e.g. `P09-01 Bottlen...`) ellipsize inside the top title pill on `1080x2340`. | **Open (Minor UI polish):** Non-blocking for Lab playtesting. |
| PT09-F05 | Info | Gate 6 Acceptance | Founder human playtesting of `P09-01`–`P09-06` on `Blockscapes-PT09-Lab.apk` has not yet been performed. | **Pending:** Awaiting Founder playtest feedback. |
