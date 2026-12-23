# PT-13B3 Findings Register

| ID | Severity | Area | Status | Details |
|---|---|---|---|---|
| **F13B3-01** | **Low** | Classic Equivalence Runtime | **Open (Documented)** | `test/test_classic_equivalence.gd` timed out `>190s` in PT-13B1; `validate_all.gd` (`EXIT 0`, `41.72s`) verified all 100 Classic levels. |
| **F13B3-02** | **Info** | `a15 -> a16` Transition | **Deferred to PT-13B4** | `a16`–`a20` remain unchanged (`0.265`–`0.426` occ, `0` voids) per PT-13B3 scope; bridging W2→W3 requires PT-13B4. |
| **F13B3-03** | **Info** | Human Playtesting | **Pending Founder Playtest** | `a11`–`a15` verified in Godot `PuzzleEngine` and on Galaxy M31, but human enjoyment/difficulty ratings remain pending. |
