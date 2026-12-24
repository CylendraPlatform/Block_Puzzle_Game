# PT-13B5 Findings Register

| ID | Severity | Area | Status | Details |
|---|---|---|---|---|
| **F13B5-01** | **Low** | Classic Equivalence Runtime | **Open (Documented)** | `test/test_classic_equivalence.gd` timed out `>190s` in PT-13B1; `validate_all.gd` (`EXIT 0`, `50.89s`) verified all 100 Classic levels. |
| **F13B5-02** | **Info** | First-Launch Drag Cue | **Recommended (Out of Scope)** | Global UI/tutorial overlay changes were outside PT-13B5 scope; `a01`–`a02` were simplified for immediate visual clarity (`2` and `4` steps). |
| **F13B5-03** | **Info** | Human Playtesting | **Pending Founder Playtest** | `a01`–`a05` verified in Godot `PuzzleEngine` and on Galaxy M31, but human onboarding enjoyment/comprehension remains pending. |
