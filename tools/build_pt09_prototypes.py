#!/usr/bin/env python3
"""PT-09 Prototype Builder & Solver:
Constructs the 6 authored puzzle archetypes (P09-01 .. P09-06), verifies 0 immediate
start exits, solves each with level_factory.solve_bounded, and computes metrics.
"""
from __future__ import annotations
import json
from pathlib import Path
from typing import Dict, List

from level_factory import level_fingerprint, solve_bounded
from analyze_alpha30_difficulty import _make_engine


def _prototypes() -> List[dict]:
    # P09-01: Bottleneck Conflict (9x5 horizontal hourglass)
    p01 = {
        "schema_version": 2,
        "id": "p09_01",
        "name": "P09-01 Bottleneck Conflict",
        "board": {
            "cols": 9,
            "rows": 5,
            "walls": [],
            "voids": [[3, 0], [4, 0], [5, 0], [4, 1], [3, 4], [4, 4], [5, 4]],
        },
        "pieces": [
            {"id": "b1", "color": "blue", "cells": [[0, 0], [0, 1]], "pos": [0, 1], "required": True, "reveal": "visible"},
            {"id": "r1", "color": "red", "cells": [[0, 0], [0, 1]], "pos": [1, 1], "required": True, "reveal": "visible"},
            {"id": "b2", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [1, 3], "required": True, "reveal": "visible"},
            {"id": "r2", "color": "red", "cells": [[0, 0]], "pos": [3, 2], "required": True, "reveal": "visible"},
            {"id": "y1", "color": "yellow", "cells": [[0, 0], [0, 1]], "pos": [5, 1], "required": True, "reveal": "visible"},
            {"id": "r3", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [5, 3], "required": True, "reveal": "visible"},
            {"id": "b3", "color": "blue", "cells": [[0, 0], [0, 1]], "pos": [7, 0], "required": True, "reveal": "visible"},
            {"id": "y2", "color": "yellow", "cells": [[0, 0]], "pos": [6, 2], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_left", "side": "left", "lo": 1, "hi": 3, "accept": ["red"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 1, "hi": 3, "accept": ["blue"], "initial_state": "open"},
            {"id": "g_bot", "side": "bottom", "lo": 7, "hi": 8, "accept": ["yellow"], "initial_state": "open"},
        ],
        "blockers": [],
        "triggers": [],
        "goals": {"all_required_pieces_exited": True},
    }

    # P09-02: Connected Chambers (9x6 twin chambers separated at x=4 with 2 narrow doorways y=1 and y=4)
    p02 = {
        "schema_version": 2,
        "id": "p09_02",
        "name": "P09-02 Connected Chambers",
        "board": {
            "cols": 9,
            "rows": 6,
            "walls": [[4, 1], [4, 2]],
            "voids": [[4, 0], [4, 5], [0, 0], [0, 5]],
        },
        "pieces": [
            {"id": "g1", "color": "green", "cells": [[0, 0], [0, 1], [1, 1]], "pos": [1, 1], "required": True, "reveal": "visible"},
            {"id": "b1", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [2, 0], "required": True, "reveal": "visible"},
            {"id": "r1", "color": "red", "cells": [[0, 0], [0, 1]], "pos": [3, 2], "required": True, "reveal": "visible"},
            {"id": "g2", "color": "green", "cells": [[0, 0]], "pos": [1, 4], "required": True, "reveal": "visible"},
            {"id": "r2", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [5, 1], "required": True, "reveal": "visible"},
            {"id": "b2", "color": "blue", "cells": [[0, 0], [0, 1]], "pos": [7, 2], "required": True, "reveal": "visible"},
            {"id": "r3", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [5, 4], "required": True, "reveal": "visible"},
            {"id": "b3", "color": "blue", "cells": [[0, 0]], "pos": [6, 2], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_top_l", "side": "top", "lo": 1, "hi": 3, "accept": ["red"], "initial_state": "open"},
            {"id": "g_right_r", "side": "right", "lo": 1, "hi": 2, "accept": ["blue"], "initial_state": "open"},
            {"id": "g_bot_r", "side": "bottom", "lo": 6, "hi": 8, "accept": ["green"], "initial_state": "open"},
        ],
        "blockers": [],
        "triggers": [],
        "goals": {"all_required_pieces_exited": True},
    }

    # P09-03: Path Liberation (6x9 tall shaft with side alcove & locked side gate)
    p03 = {
        "schema_version": 2,
        "id": "p09_03",
        "name": "P09-03 Path Liberation",
        "board": {
            "cols": 6,
            "rows": 9,
            "walls": [[2, 4]],
            "voids": [[0, 0], [0, 1], [5, 0], [5, 1], [0, 7], [0, 8], [5, 7], [5, 8]],
        },
        "pieces": [
            {"id": "y1", "color": "yellow", "cells": [[0, 0], [1, 0]], "pos": [2, 1], "required": True, "reveal": "visible"},
            {"id": "g1", "color": "green", "cells": [[0, 0], [0, 1], [1, 1]], "pos": [0, 2], "required": True, "reveal": "visible"},
            {"id": "r1", "color": "red", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "pos": [2, 2], "required": True, "reveal": "visible"},
            {"id": "y2", "color": "yellow", "cells": [[0, 0], [0, 1]], "pos": [4, 2], "required": True, "reveal": "visible"},
            {"id": "g2", "color": "green", "cells": [[0, 0], [1, 0]], "pos": [0, 5], "required": True, "reveal": "visible"},
            {"id": "r2", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [2, 7], "required": True, "reveal": "visible"},
            {"id": "y3", "color": "yellow", "cells": [[0, 0]], "pos": [2, 6], "required": True, "reveal": "visible"},
            {"id": "g3", "color": "green", "cells": [[0, 0]], "pos": [4, 7], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_top", "side": "top", "lo": 1, "hi": 4, "accept": ["red"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 3, "hi": 5, "accept": ["green"], "initial_state": "locked", "unlock_when": {"type": "piece_exited", "piece_id": "r1"}},
            {"id": "g_bot", "side": "bottom", "lo": 1, "hi": 4, "accept": ["yellow"], "initial_state": "open"},
        ],
        "blockers": [],
        "triggers": [],
        "goals": {"all_required_pieces_exited": True},
    }

    # P09-04: Shared Staging Space (8x6 compact hall with two 1x2 staging pockets)
    p04 = {
        "schema_version": 2,
        "id": "p09_04",
        "name": "P09-04 Shared Staging Space",
        "board": {
            "cols": 8,
            "rows": 6,
            "walls": [[3, 2], [4, 3]],
            "voids": [[0, 0], [1, 0], [6, 0], [7, 0], [0, 5], [1, 5], [6, 5], [7, 5]],
        },
        "pieces": [
            {"id": "b1", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [2, 0], "required": True, "reveal": "visible"},
            {"id": "p1", "color": "purple", "cells": [[0, 0], [1, 0]], "pos": [4, 0], "required": True, "reveal": "visible"},
            {"id": "r1", "color": "red", "cells": [[0, 0], [0, 1]], "pos": [0, 2], "required": True, "reveal": "visible"},
            {"id": "b2", "color": "blue", "cells": [[0, 0], [0, 1]], "pos": [2, 2], "required": True, "reveal": "visible"},
            {"id": "p2", "color": "purple", "cells": [[0, 0], [0, 1]], "pos": [5, 2], "required": True, "reveal": "visible"},
            {"id": "r2", "color": "red", "cells": [[0, 0], [0, 1]], "pos": [7, 2], "required": True, "reveal": "visible"},
            {"id": "b3", "color": "blue", "cells": [[0, 0]], "pos": [1, 4], "required": True, "reveal": "visible"},
            {"id": "p3", "color": "purple", "cells": [[0, 0]], "pos": [6, 4], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_left", "side": "left", "lo": 1, "hi": 3, "accept": ["purple"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 1, "hi": 3, "accept": ["blue"], "initial_state": "open"},
            {"id": "g_bot", "side": "bottom", "lo": 3, "hi": 4, "accept": ["red"], "initial_state": "open"},
        ],
        "blockers": [],
        "triggers": [],
        "goals": {"all_required_pieces_exited": True},
    }

    # P09-05: Asymmetric Route Planning (9x7 strong L-peninsula)
    p05 = {
        "schema_version": 2,
        "id": "p09_05",
        "name": "P09-05 Asymmetric Route Planning",
        "board": {
            "cols": 9,
            "rows": 7,
            "walls": [],
            "voids": [
                [5, 0], [6, 0], [7, 0], [8, 0],
                [5, 1], [6, 1], [7, 1], [8, 1],
                [5, 2], [6, 2], [7, 2], [8, 2],
                [0, 5], [1, 5], [2, 5],
                [0, 6], [1, 6], [2, 6],
            ],
        },
        "pieces": [
            {"id": "g1", "color": "green", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "pos": [1, 1], "required": True, "reveal": "visible"},
            {"id": "y1", "color": "yellow", "cells": [[0, 0], [0, 1]], "pos": [0, 2], "required": True, "reveal": "visible"},
            {"id": "r1", "color": "red", "cells": [[0, 0], [0, 1], [1, 1]], "pos": [3, 1], "required": True, "reveal": "visible"},
            {"id": "r2", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [4, 3], "required": True, "reveal": "visible"},
            {"id": "y2", "color": "yellow", "cells": [[0, 0], [1, 0]], "pos": [6, 3], "required": True, "reveal": "visible"},
            {"id": "g2", "color": "green", "cells": [[0, 0], [0, 1]], "pos": [7, 4], "required": True, "reveal": "visible"},
            {"id": "r3", "color": "red", "cells": [[0, 0]], "pos": [7, 6], "required": True, "reveal": "visible"},
            {"id": "y3", "color": "yellow", "cells": [[0, 0]], "pos": [5, 6], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_top", "side": "top", "lo": 1, "hi": 3, "accept": ["red"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 4, "hi": 5, "accept": ["yellow"], "initial_state": "open"},
            {"id": "g_bot", "side": "bottom", "lo": 5, "hi": 7, "accept": ["green"], "initial_state": "open"},
        ],
        "blockers": [],
        "triggers": [],
        "goals": {"all_required_pieces_exited": True},
    }

    # P09-06: Multi-Stage Master Puzzle (7x7 Split Bastion with blocker + unlock_when + 3 phases)
    p06 = {
        "schema_version": 2,
        "id": "p09_06",
        "name": "P09-06 Multi-Stage Master Puzzle",
        "board": {
            "cols": 7,
            "rows": 7,
            "walls": [[3, 3]],
            "voids": [[0, 0], [1, 0], [5, 0], [6, 0], [0, 6], [6, 6]],
        },
        "pieces": [
            {"id": "b1", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [2, 1], "required": True, "reveal": "visible"},
            {"id": "r1", "color": "red", "cells": [[0, 0], [0, 1]], "pos": [4, 1], "required": True, "reveal": "visible"},
            {"id": "g1", "color": "green", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "pos": [1, 2], "required": True, "reveal": "visible"},
            {"id": "r2", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [4, 5], "required": True, "reveal": "visible"},
            {"id": "b2", "color": "blue", "cells": [[0, 0], [0, 1]], "pos": [5, 2], "required": True, "reveal": "visible"},
            {"id": "g2", "color": "green", "cells": [[0, 0], [1, 0]], "pos": [2, 6], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_left", "side": "left", "lo": 2, "hi": 4, "accept": ["red"], "initial_state": "open"},
            {"id": "g_top", "side": "top", "lo": 3, "hi": 4, "accept": ["blue"], "initial_state": "open"},
            {"id": "g_bot", "side": "bottom", "lo": 2, "hi": 4, "accept": ["green"], "initial_state": "locked", "unlock_when": {"type": "piece_exited", "piece_id": "r1"}},
        ],
        "blockers": [
            {"id": "blk1", "cell": [3, 5]}
        ],
        "triggers": [
            {"id": "t_blk", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}},
        ],
        "goals": {"all_required_pieces_exited": True},
    }
    return [p01, p02, p03, p04, p05, p06]


def main() -> int:
    repo = Path(__file__).resolve().parent.parent
    out_dir = repo / "levels_v2/pt09"
    out_dir.mkdir(parents=True, exist_ok=True)
    witnesses = []
    metrics = []
    fps = []

    for defn in _prototypes():
        lid = defn["id"]
        start, legal_actions, apply_action, can_still_win = _make_engine(defn)
        init_exits = [a for a in legal_actions(start) if a[0] == "exit"]
        if init_exits:
            print(f"ERROR: {lid} has immediate start exits: {init_exits}")
            return 1

        res = solve_bounded(defn, weight=3.0, max_states=25000)
        if res["status"] != "SOLVED":
            res = solve_bounded(defn, weight=5.0, max_states=40000)
        if res["status"] != "SOLVED":
            res = solve_bounded(defn, weight=1.5, max_states=80000)
        if res["status"] != "SOLVED":
            print(f"ERROR: {lid} unsolved ({res['status']}, explored={res['explored']})")
            return 2

        witness = res["witness"]
        defn_out = dict(defn)
        defn_out["authored_metrics"] = {"par": len(witness)}
        (out_dir / f"{lid}.json").write_text(json.dumps(defn_out, indent=2) + "\n", encoding="utf-8")

        ne = sum(1 for a in witness if a[0] == "move")
        mc: Dict[str, int] = {}
        for a in witness:
            if a[0] == "move":
                mc[a[1]] = mc.get(a[1], 0) + 1
        multi = sum(1 for c in mc.values() if c >= 2)

        cur = start
        branches = []
        dp = 0
        dead_checks = 0
        dead_hits = 0
        sample_steps = {0, len(witness) // 3, (2 * len(witness)) // 3}
        for idx, act in enumerate(witness):
            acts = legal_actions(cur)
            branches.append(len(acts))
            if len({a[1] for a in acts}) >= 2:
                dp += 1
            if idx in sample_steps:
                alts = [a for a in acts if a != act]
                for alt in alts[:3]:
                    dead_checks += 1
                    if not can_still_win(apply_action(cur, alt), max_states=300):
                        dead_hits += 1
            cur = apply_action(cur, act)

        cols, rows = defn["board"]["cols"], defn["board"]["rows"]
        playable = cols * rows - len(defn["board"].get("voids", [])) - len(defn["board"].get("walls", []))
        occ_cells = sum(len(p["cells"]) for p in defn["pieces"])

        witnesses.append({
            "id": lid,
            "name": defn["name"],
            "path": f"res://levels_v2/pt09/{lid}.json",
            "status": "SOLVED",
            "verified_solution_steps": len(witness),
            "optimality_status": "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN",
            "witness": witness,
        })
        m = {
            "id": lid,
            "name": defn["name"],
            "cols": cols,
            "rows": rows,
            "playable_cells": playable,
            "occupied_cells": occ_cells,
            "occupancy": round(occ_cells / max(1, playable), 3),
            "free_cells": playable - occ_cells,
            "steps": len(witness),
            "non_exit": ne,
            "multi_move_pieces": multi,
            "avg_branch": round(sum(branches) / max(1, len(branches)), 1),
            "decision_pts": dp,
            "dead_end_rate": round(dead_hits / max(1, dead_checks), 2),
            "explored": res["explored"],
            "gates_count": len(defn["gates"]),
            "multicolor_gates": sum(1 for g in defn["gates"] if len(g["accept"]) > 1),
        }
        metrics.append(m)
        fps.append((lid, level_fingerprint(defn_out)))
        print(f"SOLVED {lid} | {cols}x{rows} play={playable} occ={m['occupancy']:.2f} | steps={m['steps']} (ne={ne}) | multi={multi} | gates={m['gates_count']} (multi_col={m['multicolor_gates']}) | exp={m['explored']}")

    # Pairwise structural Jaccard among P09-01..06
    max_jac = 0.0
    for i in range(len(fps)):
        for j in range(i + 1, len(fps)):
            jac = len(fps[i][1] & fps[j][1]) / max(1, len(fps[i][1] | fps[j][1]))
            max_jac = max(max_jac, jac)
    print(f"Max pairwise fingerprint Jaccard across P09-01..06: {max_jac:.3f}")

    (repo / "data/witnesses_pt09.json").write_text(json.dumps(witnesses, indent=2) + "\n", encoding="utf-8")
    (repo / "data/pt09_prototype_metrics.json").write_text(json.dumps(metrics, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
