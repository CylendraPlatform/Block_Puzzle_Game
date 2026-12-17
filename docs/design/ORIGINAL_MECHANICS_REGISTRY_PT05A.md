# Original Mechanic Innovation Candidate Registry (PT-05A Research)

**Status:** Research & Prioritization Only (no engine implementation in PT-05A; admission requires separate schema, solver, `BoardSkin`, and `CampaignRules` verification).

| Mechanic | Player Value | Novelty | Teaching | Visual Readability | Engine Impact | Solver Impact | Compatibility | Repeat Combo Potential | Priority |
|---|---|---|---|---|---|---|---|---|---|
| **Linked Blocks** (paired pieces moving together) | High | High | Low-Med | High (chain/bridge cue) | Low (`PuzzleEngine.transition`) | Low (same state space, fewer legal moves) | High | Very High | **P1** |
| **One-Way Tiles** (directional floor arrows) | High | Med | Low | High (floor arrow) | Low (`move` path check) | Low (prunes branching!) | High | High | **P1** |
| **Multi-Stage / Layered Pieces** (ice/shell requiring 2nd unlock) | High | Med | Low-Med | High (shell badge) | Med (piece state field) | Med | High | High | **P2** |
| **Portals** (paired board teleporters) | Med-High | High | Med | Med (matching glyphs) | Med (slide continuity) | Med-High | Med | High | **P2** |
| **Color Transformation Pad** (tile recolors passing piece) | High | High | Med | Med (colorblind symbol required) | Med | Med-High | Med | High | **P3** |
| **Moving Walls / Pistons** (toggle on move parity) | Med | High | High | Med-Low (clutter risk) | High | High | Low-Med | Med | **P3** |
| **Rotation** (90-degree piece pivot) | Med | Med | High (touch UX) | Med | High (touch gestures) | Very High (4x branching) | Low | Med | **Defer** |
| **Magnetic Interactions** (attract/repel adjacent) | Med | High | High | Low-Med | High | High | Low | Med | **Defer** |
