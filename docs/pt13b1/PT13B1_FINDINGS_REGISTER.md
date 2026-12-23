# PT-13B1 Findings Register

| ID | Severity | Area | Status | Details |
|---|---|---|---|---|
| **F13B1-01** | **Low** | Classic Equivalence Runtime | **Open (Documented)** | `test/test_classic_equivalence.gd` timed out after `>190s` in headless mode; `test/validate_all.gd` (`EXIT 0`, `40.57s`) verified all 100 Classic levels. |
| **F13B1-02** | **Info** | `a25 -> a26` Transition | **Deferred to PT-13B2** | `a26`–`a30` remain unchanged (`0.413`–`0.455` occ, `0` voids) per PT-13B1 scope; completing the W3→W4 bridge requires PT-13B2. |
| **F13B1-03** | **Info** | Human Playtesting | **Pending Founder Playtest** | `a21`–`a25` verified in Godot `PuzzleEngine` and on Galaxy M31, but human enjoyment/difficulty ratings remain pending. |
