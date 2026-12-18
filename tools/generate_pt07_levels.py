#!/usr/bin/env python3
"""PT-07: Generate and solve Levels 31-33 (irregular playable geometry via board.voids)."""
from __future__ import annotations
import json
from pathlib import Path
from level_factory import solve_bounded


def level_31() -> dict:
    # 7x7 Stepped Alcove: top-right 3x2 void + bottom-left 2x2 void (39 playable cells)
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
            {"id": "r1", "color": "red", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "pos": [1, 1], "required": True, "reveal": "visible"},
            {"id": "b1", "color": "blue", "cells": [[0, 0], [1, 0], [1, 1]], "pos": [1, 3], "required": True, "reveal": "visible"},
            {"id": "g1", "color": "green", "cells": [[0, 0], [1, 0]], "pos": [4, 2], "required": True, "reveal": "visible"},
            {"id": "y1", "color": "yellow", "cells": [[0, 0], [0, 1], [0, 2]], "pos": [0, 1], "required": True, "reveal": "visible"},
            {"id": "p1", "color": "purple", "cells": [[0, 0], [1, 0]], "pos": [3, 4], "required": True, "reveal": "visible"},
            {"id": "r2", "color": "red", "cells": [[0, 0]], "pos": [5, 4], "required": True, "reveal": "visible"},
            {"id": "b2", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [4, 5], "required": True, "reveal": "visible"},
            {"id": "g2", "color": "green", "cells": [[0, 0]], "pos": [2, 5], "required": True, "reveal": "visible"},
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


def level_32() -> dict:
    # 8x7 Twin Chambers connected by a 2-cell-tall narrow bridge at x=3..4, y=2..3 (46 playable cells)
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
            {"id": "y1", "color": "yellow", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "pos": [0, 1], "required": True, "reveal": "visible"},
            {"id": "r1", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [0, 4], "required": True, "reveal": "visible"},
            {"id": "b1", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [0, 0], "required": True, "reveal": "visible"},
            {"id": "g1", "color": "green", "cells": [[0, 0], [1, 0]], "pos": [1, 5], "required": True, "reveal": "visible"},
            {"id": "p1", "color": "purple", "cells": [[0, 0], [0, 1]], "pos": [5, 1], "required": True, "reveal": "visible"},
            {"id": "b2", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [6, 0], "required": True, "reveal": "visible"},
            {"id": "r2", "color": "red", "cells": [[0, 0], [0, 1], [1, 1]], "pos": [5, 4], "required": True, "reveal": "visible"},
            {"id": "g2", "color": "green", "cells": [[0, 0]], "pos": [7, 3], "required": True, "reveal": "visible"},
            {"id": "y2", "color": "yellow", "cells": [[0, 0], [1, 0]], "pos": [5, 6], "required": True, "reveal": "visible"},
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


def level_33() -> dict:
    # 8x8 Observatory Cross: four 2x2 corner cutouts (48 playable cells)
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
            {"id": "y1", "color": "yellow", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "pos": [2, 2], "required": True, "reveal": "visible"},
            {"id": "r1", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [4, 0], "required": True, "reveal": "visible"},
            {"id": "b1", "color": "blue", "cells": [[0, 0], [0, 1], [0, 2]], "pos": [0, 2], "required": True, "reveal": "visible"},
            {"id": "g1", "color": "green", "cells": [[0, 0], [1, 0]], "pos": [2, 0], "required": True, "reveal": "visible"},
            {"id": "p1", "color": "purple", "cells": [[0, 0], [1, 0]], "pos": [4, 4], "required": True, "reveal": "visible"},
            {"id": "r2", "color": "red", "cells": [[0, 0], [0, 1]], "pos": [6, 3], "required": True, "reveal": "visible"},
            {"id": "b2", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [2, 6], "required": True, "reveal": "visible"},
            {"id": "g2", "color": "green", "cells": [[0, 0], [1, 0]], "pos": [3, 5], "required": True, "reveal": "hidden"},
            {"id": "y2", "color": "yellow", "cells": [[0, 0]], "pos": [3, 7], "required": True, "reveal": "visible"},
            {"id": "p2", "color": "purple", "cells": [[0, 0]], "pos": [1, 4], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_top", "side": "top", "lo": 2, "hi": 5, "accept": ["yellow"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 2, "hi": 5, "accept": ["red", "blue", "green"], "initial_state": "open", "color_schedule": ["red", "blue", "green"]},
            {"id": "g_left", "side": "left", "lo": 2, "hi": 5, "accept": ["purple"], "initial_state": "locked", "counter": {"remaining": 2}},
            {"id": "g_bot", "side": "bottom", "lo": 2, "hi": 5, "accept": ["green", "blue"], "initial_state": "locked", "unlock_when": {"type": "piece_exited", "piece_id": "y1"}},
        ],
        "blockers": [{"id": "blk_top", "cell": [3, 1]}],
        "triggers": [
            {"id": "t_blk", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk_top"}},
            {"id": "t_rev", "when": {"event": "piece_exited", "piece_id": "p1"}, "effect": {"type": "reveal_piece", "piece_id": "g2"}},
            {"id": "t_c1", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "g_left"}},
            {"id": "t_c2", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "decrement_counter", "gate_id": "g_left"}},
        ],
        "goals": {"all_required_pieces_exited": True},
    }


def main() -> int:
    repo = Path(__file__).resolve().parent.parent
    out_dir = repo / "levels_v2/pt07"
    out_dir.mkdir(parents=True, exist_ok=True)
    levels = [level_31(), level_32(), level_33()]
    witnesses = []
    for defn in levels:
        p = out_dir / f"{defn['id']}.json"
        p.write_text(json.dumps(defn, indent=2) + "\n", encoding="utf-8")
        res = solve_bounded(defn, weight=0.0, max_states=15000)
        opt = "PROVEN_OPTIMAL" if res["status"] == "SOLVED" else "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN"
        if res["status"] != "SOLVED":
            for w, ms_cap in ((1.5, 50000), (3.0, 120000), (5.0, 150000)):
                cand = solve_bounded(defn, weight=w, max_states=ms_cap)
                if cand["status"] == "SOLVED":
                    res = cand
                    break
        defn["authored_metrics"] = {"par": len(res["witness"])}
        p.write_text(json.dumps(defn, indent=2) + "\n", encoding="utf-8")
        print(f"{defn['id']} ({defn['name']}): status={res['status']} steps={len(res['witness'])} explored={res['explored']} opt={opt} ms={res['ms']}")
        witnesses.append({
            "id": defn["id"],
            "name": defn["name"],
            "path": f"res://levels_v2/pt07/{defn['id']}.json",
            "status": res["status"],
            "verified_solution_steps": len(res["witness"]),
            "optimality_status": opt,
            "witness": res["witness"],
        })
    (repo / "data/witnesses_pt07.json").write_text(json.dumps(witnesses, indent=2) + "\n", encoding="utf-8")
    return 0 if all(w["status"] == "SOLVED" for w in witnesses) else 1


if __name__ == "__main__":
    raise SystemExit(main())
