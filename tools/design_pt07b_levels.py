#!/usr/bin/env python3
"""PT-07B: Candidate Density Engineering & Spatial Dependency Search for Levels 31-33."""
from __future__ import annotations
import json
from pathlib import Path
from level_factory import solve_bounded
from analyze_alpha30_difficulty import _make_engine


def a31_cand_a() -> dict:
    # 7x7 Stepped Alcove: 10 voids + 1 wall = 38 playable cells.
    # 24 occupied cells = 63.2% occupancy (14 free cells), 0 immediate exits, fixed gates.
    voids = [
        [4, 0], [5, 0], [6, 0],
        [4, 1], [5, 1], [6, 1],
        [0, 5], [1, 5],
        [0, 6], [1, 6],
    ]
    return {
        "schema_version": 2,
        "id": "a31",
        "name": "Stepped Alcove",
        "board": {"cols": 7, "rows": 7, "walls": [[3, 2]], "voids": voids},
        "pieces": [
            # Red 2x2 at (1,1) -> wants bottom red gate (lo=2, hi=5), blocked below by b1 & g2
            {"id": "r1", "color": "red", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "pos": [1, 1], "required": True, "reveal": "visible"},
            # Yellow 1x3 vertical at (0,1)..(0,3) -> wants top yellow gate (lo=0, hi=3), blocked at (0,0) by b2!
            {"id": "y1", "color": "yellow", "cells": [[0, 0], [0, 1], [0, 2]], "pos": [0, 1], "required": True, "reveal": "visible"},
            # Blue 2x1 horizontal at (0,0)..(1,0) -> wants left blue gate (lo=1, hi=4), blocked by y1!
            {"id": "b2", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [0, 0], "required": True, "reveal": "visible"},
            # Green 2x1 at (2,0)..(3,0) -> wants right green gate (lo=2, hi=4), must drop down!
            {"id": "g1", "color": "green", "cells": [[0, 0], [1, 0]], "pos": [2, 0], "required": True, "reveal": "visible"},
            # Blue L-piece at (1,3),(2,3),(2,4) -> wants left blue gate (lo=1, hi=4), blocked by y1 & wall(3,2)
            {"id": "b1", "color": "blue", "cells": [[0, 0], [1, 0], [1, 1]], "pos": [1, 3], "required": True, "reveal": "visible"},
            # Purple 2x1 at (4,2)..(5,2) -> wants left purple/blue? No, right purple gate (lo=2, hi=4), blocked at (6,2) by y2!
            {"id": "p1", "color": "purple", "cells": [[0, 0], [1, 0]], "pos": [4, 2], "required": True, "reveal": "visible"},
            # Yellow 1x2 at (6,2)..(6,3) -> wants top yellow gate (lo=0, hi=3), must thread left!
            {"id": "y2", "color": "yellow", "cells": [[0, 0], [0, 1]], "pos": [6, 2], "required": True, "reveal": "visible"},
            # Green 1x2 at (5,3)..(5,4) -> wants right green gate (lo=2, hi=4), blocked by y2!
            {"id": "g2", "color": "green", "cells": [[0, 0], [0, 1]], "pos": [5, 3], "required": True, "reveal": "visible"},
            # Red 2x1 at (3,4)..(4,4) -> wants bottom red gate (lo=2, hi=5), blocked at (3,5)/(4,5) by p2/r2!
            {"id": "r2", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [3, 4], "required": True, "reveal": "visible"},
            # Purple 2x1 at (2,5)..(3,5) -> wants right gate (lo=2, hi=4)
            {"id": "p2", "color": "purple", "cells": [[0, 0], [1, 0]], "pos": [2, 5], "required": True, "reveal": "visible"},
            # Red 2x1 at (4,5)..(5,5) -> wants bottom red gate (lo=2, hi=5), blocked at (4,6)/(5,6) by b3!
            {"id": "r3", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [4, 5], "required": True, "reveal": "visible"},
            # Blue 2x1 at (4,6)..(5,6) -> wants left blue gate (lo=1, hi=4)
            {"id": "b3", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [4, 6], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_top", "side": "top", "lo": 0, "hi": 3, "accept": ["yellow"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 2, "hi": 4, "accept": ["purple", "green"], "initial_state": "open"},
            {"id": "g_bot", "side": "bottom", "lo": 2, "hi": 5, "accept": ["red"], "initial_state": "open"},
            {"id": "g_left", "side": "left", "lo": 1, "hi": 4, "accept": ["blue"], "initial_state": "locked", "unlock_when": {"type": "piece_exited", "piece_id": "p1"}},
        ],
        "blockers": [],
        "triggers": [],
        "goals": {"all_required_pieces_exited": True},
    }


def a32_cand_a() -> dict:
    # 8x7 Twin Chambers: 10 voids + 1 wall = 45 playable cells.
    # 28 occupied cells = 62.2% occupancy (17 free cells), 0 immediate exits, fixed gates.
    voids = [
        [3, 0], [4, 0], [3, 1], [4, 1],
        [3, 4], [4, 4], [3, 5], [4, 5], [3, 6], [4, 6],
    ]
    return {
        "schema_version": 2,
        "id": "a32",
        "name": "Twin Chambers",
        "board": {"cols": 8, "rows": 7, "walls": [[0, 5]], "voids": voids},
        "pieces": [
            # Left chamber (20 playable cells, 14 occupied!):
            # y1 (2x2) at (0,1) -> wants right gate (must cross bridge!)
            {"id": "y1", "color": "yellow", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "pos": [0, 1], "required": True, "reveal": "visible"},
            # b1 (2x1) at (0,0) -> wants top-right blue gate (must cross bridge!)
            {"id": "b1", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [0, 0], "required": True, "reveal": "visible"},
            # r1 (1x2) at (2,0) -> wants bottom-right red gate (blocks bridge y=2? No, (2,0),(2,1)!)
            {"id": "r1", "color": "red", "cells": [[0, 0], [0, 1]], "pos": [2, 0], "required": True, "reveal": "visible"},
            # g1 (2x1) at (0,4) -> wants bottom-left green gate, blocked by p2 at (1,5)!
            {"id": "g1", "color": "green", "cells": [[0, 0], [1, 0]], "pos": [0, 4], "required": True, "reveal": "visible"},
            # p2 (2x1) at (1,5) -> wants right purple gate (must cross bridge!)
            {"id": "p2", "color": "purple", "cells": [[0, 0], [1, 0]], "pos": [1, 5], "required": True, "reveal": "visible"},
            # g3 (2x1) at (0,6) -> wants bottom-left green gate, blocked at (2,6) by r3? No, (0,6),(1,6) CAN exit g_bot_l!
            # Block g_bot_l with y3 (2x1) at (0,6) -> y3 wants g_right (must cross bridge!)
            {"id": "y3", "color": "yellow", "cells": [[0, 0], [1, 0]], "pos": [0, 6], "required": True, "reveal": "visible"},
            # Right chamber (21 playable cells, 14 occupied!):
            # p1 (1x2) at (5,1) -> wants g_right (lo=1, hi=4), blocked at (7,1)/(7,2) by b2 & g2!
            {"id": "p1", "color": "purple", "cells": [[0, 0], [0, 1]], "pos": [5, 1], "required": True, "reveal": "visible"},
            # b2 (2x1) at (5,0) -> wants g_top_r (lo=5, hi=7)? No, put g2/r4 blocking top!
            # Actually: b2 at (5,2) (1x2) -> blocked at top by y2 at (5,0)!
            {"id": "b2", "color": "blue", "cells": [[0, 0], [0, 1]], "pos": [6, 2], "required": True, "reveal": "visible"},
            # y2 (2x1) at (5,0) -> blocks b2 & p1 from top, wants g_right (must drop down!)
            {"id": "y2", "color": "yellow", "cells": [[0, 0], [1, 0]], "pos": [5, 0], "required": True, "reveal": "visible"},
            # g2 (1x2) at (7,1) -> blocks g_right (y=1..2), wants g_bot_l (must cross bridge!)
            {"id": "g2", "color": "green", "cells": [[0, 0], [0, 1]], "pos": [7, 1], "required": True, "reveal": "visible"},
            # r2 (L-piece) at (5,4),(5,5),(6,5) -> wants g_bot_r (locked by p1!), blocked at (5,6) by b3!
            {"id": "r2", "color": "red", "cells": [[0, 0], [0, 1], [1, 1]], "pos": [5, 4], "required": True, "reveal": "visible"},
            # b3 (2x1) at (5,6) -> blocks g_bot_r, wants g_top_r!
            {"id": "b3", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [5, 6], "required": True, "reveal": "visible"},
            # g4 (1x2) at (7,4) -> blocks g_right (y=4), wants g_bot_l!
            {"id": "g4", "color": "green", "cells": [[0, 0], [0, 1]], "pos": [7, 4], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_top_r", "side": "top", "lo": 5, "hi": 7, "accept": ["blue"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 1, "hi": 4, "accept": ["yellow", "purple"], "initial_state": "open"},
            {"id": "g_bot_l", "side": "bottom", "lo": 0, "hi": 2, "accept": ["green"], "initial_state": "open"},
            {"id": "g_bot_r", "side": "bottom", "lo": 5, "hi": 7, "accept": ["red"], "initial_state": "locked", "unlock_when": {"type": "piece_exited", "piece_id": "p1"}},
        ],
        "blockers": [{"id": "blk_bridge", "cell": [4, 2]}],
        "triggers": [
            {"id": "t_bridge", "when": {"event": "piece_exited", "piece_id": "b2"}, "effect": {"type": "remove_blocker", "blocker_id": "blk_bridge"}}
        ],
        "goals": {"all_required_pieces_exited": True},
    }


def a33_cand_a() -> dict:
    # 8x8 Observatory Cross: 16 voids + 2 walls = 46 playable cells.
    # 29 occupied cells = 63.0% occupancy (17 free cells), 0 immediate exits, 100% FIXED gates!
    voids = [
        [0, 0], [1, 0], [0, 1], [1, 1],
        [6, 0], [7, 0], [6, 1], [7, 1],
        [0, 6], [1, 6], [0, 7], [1, 7],
        [6, 6], [7, 6], [6, 7], [7, 7],
    ]
    return {
        "schema_version": 2,
        "id": "a33",
        "name": "Observatory Cross",
        "board": {"cols": 8, "rows": 8, "walls": [[2, 5], [5, 5]], "voids": voids},
        "pieces": [
            # Top arm (x=2..5, y=0..1):
            # g1 (2x1) at (2,0) -> wants g_bot (green), blocks g_top!
            {"id": "g1", "color": "green", "cells": [[0, 0], [1, 0]], "pos": [2, 0], "required": True, "reveal": "visible"},
            # r1 (2x1) at (4,0) -> wants g_right (red), blocks g_top!
            {"id": "r1", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [4, 0], "required": True, "reveal": "visible"},
            # p3 (2x1) at (4,1) -> wants g_left (purple)
            {"id": "p3", "color": "purple", "cells": [[0, 0], [1, 0]], "pos": [4, 1], "required": True, "reveal": "visible"},
            # Hub (x=2..5, y=2..4):
            # y1 (2x2) at (2,2) -> wants g_top (yellow), blocked by blk_top(3,1), g1, p3!
            {"id": "y1", "color": "yellow", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "pos": [2, 2], "required": True, "reveal": "visible"},
            # b3 (1x2) at (4,2) -> wants g_bot (blue, locked by y1!)
            {"id": "b3", "color": "blue", "cells": [[0, 0], [0, 1]], "pos": [4, 2], "required": True, "reveal": "visible"},
            # p1 (2x1) at (4,4) -> wants g_left (purple, counter 2!)
            {"id": "p1", "color": "purple", "cells": [[0, 0], [1, 0]], "pos": [4, 4], "required": True, "reveal": "visible"},
            # Left arm (x=0..1, y=2..5):
            # b1 (1x3) at (0,2)..(0,4) -> wants g_bot (blue), blocks g_left!
            {"id": "b1", "color": "blue", "cells": [[0, 0], [0, 1], [0, 2]], "pos": [0, 2], "required": True, "reveal": "visible"},
            # y3 (1x2) at (1,2)..(1,3) -> wants g_top (yellow)
            {"id": "y3", "color": "yellow", "cells": [[0, 0], [0, 1]], "pos": [1, 2], "required": True, "reveal": "visible"},
            # p2 (1x1) at (1,4) -> wants g_left
            {"id": "p2", "color": "purple", "cells": [[0, 0]], "pos": [1, 4], "required": True, "reveal": "visible"},
            # Right arm (x=6..7, y=2..5):
            # b4 (1x2) at (7,2)..(7,3) -> blocks g_right! wants g_bot (blue)
            {"id": "b4", "color": "blue", "cells": [[0, 0], [0, 1]], "pos": [7, 2], "required": True, "reveal": "visible"},
            # r2 (1x2) at (6,3)..(6,4) -> wants g_right (red), blocked by b4/y4!
            {"id": "r2", "color": "red", "cells": [[0, 0], [0, 1]], "pos": [6, 3], "required": True, "reveal": "visible"},
            # y4 (1x2) at (7,4)..(7,5) -> blocks g_right! wants g_top
            {"id": "y4", "color": "yellow", "cells": [[0, 0], [0, 1]], "pos": [7, 4], "required": True, "reveal": "visible"},
            # Bottom arm (x=2..5, y=5..7):
            # g2 (2x1) at (3,5) -> wants g_bot (green)
            {"id": "g2", "color": "green", "cells": [[0, 0], [1, 0]], "pos": [3, 5], "required": True, "reveal": "visible"},
            # b2 (2x1) at (2,6) -> wants g_bot (blue)
            {"id": "b2", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [2, 6], "required": True, "reveal": "visible"},
            # r3 (2x1) at (2,7) -> blocks g_bot! wants g_right (red)
            {"id": "r3", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [2, 7], "required": True, "reveal": "visible"},
            # y2 (2x1) at (4,7) -> blocks g_bot! wants g_top (yellow)
            {"id": "y2", "color": "yellow", "cells": [[0, 0], [1, 0]], "pos": [4, 7], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_top", "side": "top", "lo": 2, "hi": 5, "accept": ["yellow"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 2, "hi": 5, "accept": ["red"], "initial_state": "open"},
            {"id": "g_left", "side": "left", "lo": 2, "hi": 5, "accept": ["purple"], "initial_state": "locked", "counter": {"remaining": 2}},
            {"id": "g_bot", "side": "bottom", "lo": 2, "hi": 5, "accept": ["green", "blue"], "initial_state": "locked", "unlock_when": {"type": "piece_exited", "piece_id": "y1"}},
        ],
        "blockers": [{"id": "blk_top", "cell": [3, 1]}],
        "triggers": [
            {"id": "t_blk", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk_top"}},
            {"id": "t_c1", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "g_left"}},
            {"id": "t_c2", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "decrement_counter", "gate_id": "g_left"}},
        ],
        "goals": {"all_required_pieces_exited": True},
    }


def eval_cand(defn: dict) -> None:
    cols, rows = defn["board"]["cols"], defn["board"]["rows"]
    playable = cols * rows - len(defn["board"].get("voids", [])) - len(defn["board"].get("walls", []))
    occ = sum(len(p["cells"]) for p in defn["pieces"])
    start, legal_actions, _, _ = _make_engine(defn)
    init_exits = [a for a in legal_actions(start) if a[0] == "exit"]
    res = {"status": "UNKNOWN", "witness": [], "explored": 0, "ms": 0}
    for w, cap in ((1.5, 40000), (3.0, 100000), (5.0, 150000)):
        cand = solve_bounded(defn, weight=w, max_states=cap)
        if cand["status"] == "SOLVED":
            res = cand
            break
    ne = sum(1 for a in res["witness"] if a[0] == "move")
    print(f"{defn['id']}: status={res['status']} playable={playable} occ={occ} ({occ/playable:.1%}) free={playable-occ} init_exits={len(init_exits)} steps={len(res['witness'])} ne={ne} explored={res['explored']} ms={res['ms']}")


if __name__ == "__main__":
    for fn in (a31_cand_a, a32_cand_a, a33_cand_a):
        eval_cand(fn())
