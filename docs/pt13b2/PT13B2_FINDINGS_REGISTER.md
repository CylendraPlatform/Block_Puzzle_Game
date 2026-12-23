# PT-13B2 Findings Register

| ID | Severity | Area | Status | Details |
|---|---|---|---|---|
| **F13B2-01** | **Low** | `BoardSkin` L4 Polygon (`cols=6`) | **Resolved in PT-13B2** | `BoardSkin` triangulation failed (`bad=2`) on `L4` (`[[1,0],[0,1],[1,1]]`) at `cols=6`; `a26`, `a28`, `a30` were regenerated without `L4` (`bad=0`, `fallback=0`). |
| **F13B2-02** | **Medium** | `a27` `b2` Fallback at `320x690` | **Open (Accepted Fallback)** | `test_pt05db_responsive.gd` logs `BoardSkin: outline of piece b2 failed at cell 41.41 px; drawn cell by cell` at `320x690` (`m31_a27.png` at `1080x2340` renders cleanly). |
| **F13B2-03** | **Low** | Classic Equivalence Runtime | **Open (Documented)** | `test/test_classic_equivalence.gd` timed out `>190s` in PT-13B1; `validate_all.gd` (`EXIT 0`, `41.52s`) verified all 100 Classic levels. |
| **F13B2-04** | **Info** | Human Playtesting | **Pending Founder Playtest** | `a26`–`a30` verified in Godot `PuzzleEngine` and on Galaxy M31, but human enjoyment/difficulty smoothness across `a21`–`a31` remains pending. |
