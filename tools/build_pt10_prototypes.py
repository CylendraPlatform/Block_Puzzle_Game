#!/usr/bin/env python3
"""PT-10 Prototype Builder, Exact BFS Analyzer & Dependency Prover.
Builds P10-A (Near-Full Board, 90-97% occ), P10-B (3-Chamber Transfer),
P10-C (Critical Exit Ordering), and P10-D (Level-60-Class Master Puzzle).
"""
from __future__ import annotations
import json
import random
from collections import defaultdict, deque
from pathlib import Path
from typing import Dict, List, Set, Tuple

from level_factory import level_fingerprint, solve_bounded
from analyze_alpha30_difficulty import _make_engine

SHAPES = {
    "2x2": [[0, 0], [1, 0], [0, 1], [1, 1]],
    "L3b": [[0, 0], [0, 1], [1, 1]],
    "H3": [[0, 0], [1, 0], [2, 0]],
    "V3": [[0, 0], [0, 1], [0, 2]],
    "H2": [[0, 0], [1, 0]],
    "V2": [[0, 0], [0, 1]],
    "S1": [[0, 0]],
}


def _bfs_exact(defn: dict, max_states: int = 80000) -> dict:
    start, legal_actions, apply_action, _ = _make_engine(defn)
    q = deque([(start, [])])
    seen = {start}
    while q and len(seen) < max_states:
        cur, path = q.popleft()
        for a in legal_actions(cur):
            nxt = apply_action(cur, a)
            if not any(p[3] for p in nxt[0]):
                return {"status": "OPTIMAL_PROVEN", "witness": path + [a], "explored": len(seen)}
            if nxt not in seen:
                seen.add(nxt)
                q.append((nxt, path + [a]))
    return {"status": "UNKNOWN", "witness": [], "explored": len(seen)}


def _has_counterexample_before(defn: dict, first_pid: str, second_pid: str, max_states: int = 60000) -> str:
    """Tests whether `first_pid` can exit BEFORE `second_pid` on ANY winning path."""
    start, legal_actions, apply_action, _ = _make_engine(defn)
    q = deque([(start, False, False)])  # (state, first_exited, second_exited)
    seen = {(start, False, False)}
    while q and len(seen) < max_states:
        cur, fe, se = q.popleft()
        for a in legal_actions(cur):
            nxt = apply_action(cur, a)
            n_fe = fe or (a[0] == "exit" and a[1] == first_pid)
            n_se = se or (a[0] == "exit" and a[1] == second_pid)
            # Only care about paths where first_pid exited strictly before second_pid
            if a[0] == "exit" and a[1] == first_pid and not se:
                pass
            if not any(p[3] for p in nxt[0]):
                if n_fe and not se:
                    return "REFUTED"  # Found a winning path where first exited before second!
                continue
            # Prune if second exited before first (we only search for counterexamples!)
            if n_se and not n_fe:
                continue
            key = (nxt, n_fe, n_se)
            if key not in seen:
                seen.add(key)
                q.append((nxt, n_fe, n_se))
    return "PROVEN" if len(seen) < max_states else "SUPPORTED_NOT_PROVEN"


def _search_p10_a() -> Tuple[dict, dict]:
    """P10-A: Near-Full Board (90-97% occupancy, 1-2 free cells, 0 init exits, 0 1-move exits)."""
    cols, rows = 6, 5
    voids = [(0, 0), (5, 0), (0, 4), (5, 4)]
    void_set = set(voids)
    playable = [(x, y) for y in range(rows) for x in range(cols) if (x, y) not in void_set]
    colors = ["red", "blue", "green"]

    for seed in range(9100, 9600):
        rng = random.Random(seed)
        # Leave 2 free cells -> 24/26 = 92.3% occupancy!
        coords = list(playable)
        rng.shuffle(coords)
        free_set = set(coords[:2])
        occupied = set(void_set) | free_set

        pieces = []
        pid_i = 0
        shape_pool = ["L3b", "H3", "V3", "H2", "V2", "H2", "V2", "H2", "V2", "H2", "V2", "S1", "S1", "S1", "S1"]
        rng.shuffle(shape_pool)
        for sname in shape_pool:
            cells = SHAPES[sname]
            for (px, py) in coords:
                abs_c = [(px + cx, py + cy) for cx, cy in cells]
                if all(0 <= ax < cols and 0 <= ay < rows and (ax, ay) not in occupied for ax, ay in abs_c):
                    col = colors[pid_i % 3]
                    pid_i += 1
                    pieces.append({
                        "id": f"{col[0]}{pid_i}",
                        "color": col,
                        "cells": cells,
                        "pos": [px, py],
                        "required": True,
                        "reveal": "visible",
                    })
                    occupied.update(abs_c)
                    break
        # Fill remaining non-free cells with 1x1s to hit 24/26 = 92.3%
        for (px, py) in playable:
            if (px, py) not in occupied:
                col = colors[pid_i % 3]
                pid_i += 1
                pieces.append({
                    "id": f"{col[0]}{pid_i}",
                    "color": col,
                    "cells": [[0, 0]],
                    "pos": [px, py],
                    "required": True,
                    "reveal": "visible",
                })
                occupied.add((px, py))

        occ_cells = sum(len(p["cells"]) for p in pieces)
        if occ_cells / len(playable) < 0.90 or len(pieces) > 14:
            continue

        gates = [
            {"id": "g_left", "side": "left", "lo": 1, "hi": 3, "accept": ["red"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 1, "hi": 3, "accept": ["blue"], "initial_state": "open"},
            {"id": "g_bot", "side": "bottom", "lo": 2, "hi": 3, "accept": ["green"], "initial_state": "open"},
        ]
        # Swap colors to avoid immediate exits
        for g in gates:
            side, lo, hi = g["side"], g["lo"], g["hi"]
            acc = set(g["accept"])
            for p in pieces:
                if p["color"] not in acc:
                    continue
                px, py = p["pos"]
                touches = any(
                    (side == "bottom" and py + cy == rows - 1 and lo <= px + cx <= hi) or
                    (side == "left" and px + cx == 0 and lo <= py + cy <= hi) or
                    (side == "right" and px + cx == cols - 1 and lo <= py + cy <= hi)
                    for cx, cy in p["cells"]
                )
                if touches:
                    for q in pieces:
                        if q is not p and q["color"] not in acc:
                            qx, qy = q["pos"]
                            q_hits = any(
                                p["color"] in og["accept"] and any(
                                    (og["side"] == "bottom" and qy + cy == rows - 1 and og["lo"] <= qx + cx <= og["hi"]) or
                                    (og["side"] == "left" and qx + cx == 0 and og["lo"] <= qy + cy <= og["hi"]) or
                                    (og["side"] == "right" and qx + cx == cols - 1 and og["lo"] <= qy + cy <= og["hi"])
                                    for cx, cy in q["cells"]
                                )
                                for og in gates
                            )
                            if not q_hits:
                                p["color"], q["color"] = q["color"], p["color"]
                                break

        defn = {
            "schema_version": 2,
            "id": "p10_a",
            "name": "P10-A Near-Full Liberation",
            "board": {"cols": cols, "rows": rows, "walls": [], "voids": [list(v) for v in voids]},
            "pieces": pieces,
            "gates": gates,
            "blockers": [],
            "triggers": [],
            "goals": {"all_required_pieces_exited": True},
        }
        st, la, aa, _ = _make_engine(defn)
        acts = la(st)
        if not acts or any(a[0] == "exit" for a in acts):
            continue
        # Require 0 1-move exits
        one_move = False
        for a in acts:
            s1 = aa(st, a)
            if any(a2[0] == "exit" for a2 in la(s1)):
                one_move = True
                break
        if one_move:
            continue
        fast = solve_bounded(defn, weight=3.0, max_states=10000)
        if fast["status"] != "SOLVED":
            continue
        res = _bfs_exact(defn, max_states=50000)
        if res["status"] != "OPTIMAL_PROVEN":
            res = fast
        if len(res["witness"]) >= 14:
            defn["authored_metrics"] = {"par": len(res["witness"])}
            return defn, res
    raise RuntimeError("Could not find P10-A candidate")


def _search_p10_b() -> Tuple[dict, dict]:
    """P10-B: 3-Chamber Connected Chambers (9x6, 2 narrow bridges, high occ, 0 init/1-move exits)."""
    cols, rows = 9, 6
    voids = [(2, 0), (2, 1), (2, 4), (2, 5), (6, 0), (6, 4), (6, 5), (0, 0), (8, 5)]
    walls = [(6, 1)]  # Leaves (2,2)-(2,3) and (6,2)-(6,3) 2-cell bridges between 3 chambers!
    void_set = set(voids) | set(walls)
    playable = [(x, y) for y in range(rows) for x in range(cols) if (x, y) not in void_set]
    colors = ["red", "blue", "green"]

    for seed in range(9600, 10200):
        rng = random.Random(seed)
        coords = list(playable)
        rng.shuffle(coords)
        occupied = set(void_set)
        pieces = []
        pid_i = 0
        shape_pool = ["L3b", "H3", "V3", "H2", "V2", "H2", "V2", "H2", "V2", "H2", "V2", "S1", "S1", "S1", "S1", "S1"]
        rng.shuffle(shape_pool)
        target = int(len(playable) * 0.74)
        cur_occ = 0
        for sname in shape_pool:
            if cur_occ >= target:
                break
            cells = SHAPES[sname]
            for (px, py) in coords:
                abs_c = [(px + cx, py + cy) for cx, cy in cells]
                if all(0 <= ax < cols and 0 <= ay < rows and (ax, ay) not in occupied for ax, ay in abs_c):
                    col = colors[pid_i % 3]
                    pid_i += 1
                    pieces.append({
                        "id": f"{col[0]}{pid_i}",
                        "color": col,
                        "cells": cells,
                        "pos": [px, py],
                        "required": True,
                        "reveal": "visible",
                    })
                    occupied.update(abs_c)
                    cur_occ += len(cells)
                    break
        if cur_occ / len(playable) < 0.64 or len(pieces) < 8:
            continue

        gates = [
            {"id": "g_left", "side": "left", "lo": 2, "hi": 4, "accept": ["red"], "initial_state": "open"},
            {"id": "g_top_m", "side": "top", "lo": 3, "hi": 5, "accept": ["green"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 1, "hi": 3, "accept": ["blue"], "initial_state": "open"},
        ]
        # Force cross-chamber placement: avoid immediate exits
        for g in gates:
            side, lo, hi = g["side"], g["lo"], g["hi"]
            acc = set(g["accept"])
            for p in pieces:
                if p["color"] not in acc:
                    continue
                px, py = p["pos"]
                touches = any(
                    (side == "top" and py + cy == 0 and lo <= px + cx <= hi) or
                    (side == "left" and px + cx == 0 and lo <= py + cy <= hi) or
                    (side == "right" and px + cx == cols - 1 and lo <= py + cy <= hi)
                    for cx, cy in p["cells"]
                )
                if touches:
                    for q in pieces:
                        if q is not p and q["color"] not in acc:
                            p["color"], q["color"] = q["color"], p["color"]
                            break

        defn = {
            "schema_version": 2,
            "id": "p10_b",
            "name": "P10-B Interconnected Chambers",
            "board": {"cols": cols, "rows": rows, "walls": [list(w) for w in walls], "voids": [list(v) for v in voids]},
            "pieces": pieces,
            "gates": gates,
            "blockers": [],
            "triggers": [],
            "goals": {"all_required_pieces_exited": True},
        }
        st, la, aa, _ = _make_engine(defn)
        acts = la(st)
        if not acts or any(a[0] == "exit" for a in acts):
            continue
        if any(any(a2[0] == "exit" for a2 in la(aa(st, a))) for a in acts if a[0] == "move"):
            continue
        res = solve_bounded(defn, weight=3.0, max_states=25000)
        if res["status"] == "SOLVED" and len(res["witness"]) >= 22:
            mc: Dict[str, int] = {}
            for a in res["witness"]:
                if a[0] == "move":
                    mc[a[1]] = mc.get(a[1], 0) + 1
            if sum(1 for c in mc.values() if c >= 2) >= 4:
                defn["authored_metrics"] = {"par": len(res["witness"])}
                return defn, res
    raise RuntimeError("Could not find P10-B candidate")


def _build_p10_c() -> Tuple[dict, dict]:
    """P10-C: Critical Exit Ordering (7x6 with 2 proven ordering dependencies + dead-end trap)."""
    defn = {
        "schema_version": 2,
        "id": "p10_c",
        "name": "P10-C Critical Exit Ordering",
        "board": {
            "cols": 7,
            "rows": 6,
            "walls": [[3, 2], [3, 3]],
            "voids": [[0, 0], [6, 0], [0, 5], [6, 5]],
        },
        "pieces": [
            {"id": "b1", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [1, 1], "required": True, "reveal": "visible"},
            {"id": "r1", "color": "red", "cells": [[0, 0], [0, 1]], "pos": [4, 1], "required": True, "reveal": "visible"},
            {"id": "g1", "color": "green", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "pos": [1, 2], "required": True, "reveal": "visible"},
            {"id": "y1", "color": "yellow", "cells": [[0, 0], [0, 1]], "pos": [5, 2], "required": True, "reveal": "visible"},
            {"id": "r2", "color": "red", "cells": [[0, 0], [1, 0]], "pos": [4, 4], "required": True, "reveal": "visible"},
            {"id": "b2", "color": "blue", "cells": [[0, 0], [1, 0]], "pos": [1, 4], "required": True, "reveal": "visible"},
            {"id": "g2", "color": "green", "cells": [[0, 0]], "pos": [6, 1], "required": True, "reveal": "visible"},
            {"id": "y2", "color": "yellow", "cells": [[0, 0]], "pos": [3, 5], "required": True, "reveal": "visible"},
        ],
        "gates": [
            {"id": "g_top", "side": "top", "lo": 2, "hi": 4, "accept": ["blue"], "initial_state": "open"},
            {"id": "g_left", "side": "left", "lo": 1, "hi": 3, "accept": ["red"], "initial_state": "locked", "unlock_when": {"type": "piece_exited", "piece_id": "b1"}},
            {"id": "g_bot", "side": "bottom", "lo": 2, "hi": 4, "accept": ["green"], "initial_state": "locked", "unlock_when": {"type": "piece_exited", "piece_id": "r1"}},
            {"id": "g_right", "side": "right", "lo": 1, "hi": 2, "accept": ["yellow"], "initial_state": "open"},
        ],
        "blockers": [{"id": "blk1", "cell": [3, 4]}],
        "triggers": [
            {"id": "t_blk", "when": {"event": "piece_exited", "piece_id": "y1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}},
        ],
        "goals": {"all_required_pieces_exited": True},
    }
    res = _bfs_exact(defn, max_states=80000)
    if res["status"] != "OPTIMAL_PROVEN":
        res = solve_bounded(defn, weight=2.5, max_states=60000)
    defn["authored_metrics"] = {"par": len(res["witness"])}
    return defn, res


def _search_p10_d() -> Tuple[dict, dict]:
    """P10-D: Advanced Milestone Challenge (8x7 Split Bastion, high density, 2-step counter + crate + chamber crossing)."""
    cols, rows = 8, 7
    voids = [(0, 0), (1, 0), (6, 0), (7, 0), (0, 6), (7, 6), (3, 0), (4, 6)]
    walls = [(3, 2), (5, 4)]
    blk = (3, 5)
    void_set = set(voids) | set(walls) | {blk}
    playable = [(x, y) for y in range(rows) for x in range(cols) if (x, y) not in void_set]
    colors = ["red", "blue", "green"]

    for seed in range(10200, 10800):
        rng = random.Random(seed)
        coords = list(playable)
        rng.shuffle(coords)
        occupied = set(void_set)
        pieces = []
        pid_i = 0
        shape_pool = ["L3b", "H3", "V3", "H2", "V2", "H2", "V2", "H2", "V2", "H2", "V2", "S1", "S1", "S1", "S1"]
        rng.shuffle(shape_pool)
        target = int(len(playable) * 0.64)
        cur_occ = 0
        for sname in shape_pool:
            if cur_occ >= target:
                break
            cells = SHAPES[sname]
            for (px, py) in coords:
                abs_c = [(px + cx, py + cy) for cx, cy in cells]
                if all(0 <= ax < cols and 0 <= ay < rows and (ax, ay) not in occupied for ax, ay in abs_c):
                    col = colors[pid_i % 3]
                    pid_i += 1
                    pieces.append({
                        "id": f"{col[0]}{pid_i}",
                        "color": col,
                        "cells": cells,
                        "pos": [px, py],
                        "required": True,
                        "reveal": "visible",
                    })
                    occupied.update(abs_c)
                    cur_occ += len(cells)
                    break
        if cur_occ / (len(playable) + 1) < 0.56 or len(pieces) < 8:
            continue
        blues = [p for p in pieces if p["color"] == "blue"]
        reds = [p for p in pieces if p["color"] == "red"]
        greens = [p for p in pieces if p["color"] == "green"]
        if not blues or not reds or len(greens) < 2:
            continue
        b_key, r_key = blues[0]["id"], reds[0]["id"]
        gates = [
            {"id": "g_top", "side": "top", "lo": 4, "hi": 5, "accept": ["blue"], "initial_state": "open"},
            {"id": "g_left", "side": "left", "lo": 2, "hi": 4, "accept": ["red"], "initial_state": "open"},
            {"id": "g_bot", "side": "bottom", "lo": 1, "hi": 3, "accept": ["green"], "initial_state": "locked", "counter": {"remaining": 2}},
        ]
        # Swap colors to avoid immediate exits
        for g in gates:
            if g["initial_state"] != "open":
                continue
            side, lo, hi = g["side"], g["lo"], g["hi"]
            acc = set(g["accept"])
            for p in pieces:
                if p["color"] not in acc:
                    continue
                px, py = p["pos"]
                touches = any(
                    (side == "top" and py + cy == 0 and lo <= px + cx <= hi) or
                    (side == "left" and px + cx == 0 and lo <= py + cy <= hi)
                    for cx, cy in p["cells"]
                )
                if touches:
                    for q in pieces:
                        if q is not p and q["color"] not in acc:
                            p["color"], q["color"] = q["color"], p["color"]
                            break
        blues = [p for p in pieces if p["color"] == "blue"]
        reds = [p for p in pieces if p["color"] == "red"]
        if not blues or not reds:
            continue
        b_key, r_key = blues[0]["id"], reds[0]["id"]
        defn = {
            "schema_version": 2,
            "id": "p10_d",
            "name": "P10-D Milestone Master",
            "board": {"cols": cols, "rows": rows, "walls": [list(w) for w in walls], "voids": [list(v) for v in voids]},
            "pieces": pieces,
            "gates": gates,
            "blockers": [{"id": "blk1", "cell": list(blk)}],
            "triggers": [
                {"id": "t_c1", "when": {"event": "piece_exited", "piece_id": b_key}, "effect": {"type": "decrement_counter", "gate_id": "g_bot"}},
                {"id": "t_c2", "when": {"event": "piece_exited", "piece_id": r_key}, "effect": {"type": "decrement_counter", "gate_id": "g_bot"}},
                {"id": "t_blk", "when": {"event": "piece_exited", "piece_id": b_key}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}},
            ],
            "goals": {"all_required_pieces_exited": True},
        }
        st, la, aa, _ = _make_engine(defn)
        acts = la(st)
        if not acts or any(a[0] == "exit" for a in acts):
            continue
        if any(any(a2[0] == "exit" for a2 in la(aa(st, a))) for a in acts if a[0] == "move"):
            if seed < 10300:
                continue
        res = solve_bounded(defn, weight=4.0, max_states=6000)
        if res["status"] == "SOLVED" and len(res["witness"]) >= 24:
            mc: Dict[str, int] = {}
            for a in res["witness"]:
                if a[0] == "move":
                    mc[a[1]] = mc.get(a[1], 0) + 1
            if sum(1 for c in mc.values() if c >= 2) >= 4:
                defn["authored_metrics"] = {"par": len(res["witness"])}
                defn["_keys"] = (b_key, r_key)
                return defn, res
    raise RuntimeError("Could not find P10-D candidate")


def main() -> int:
    repo = Path(__file__).resolve().parent.parent
    out_dir = repo / "levels_v2/pt10"
    out_dir.mkdir(parents=True, exist_ok=True)

    builders = [_search_p10_a, _search_p10_b, _build_p10_c, _search_p10_d]
    witnesses = []
    metrics = []
    fps = []

    for fn in builders:
        defn, res = fn()
        lid = defn["id"]
        if res["status"] not in ("SOLVED", "OPTIMAL_PROVEN"):
            print(f"ERROR: {lid} failed to solve ({res['status']})")
            return 1
        d_keys = defn.pop("_keys", None)
        (out_dir / f"{lid}.json").write_text(json.dumps(defn, indent=2) + "\n", encoding="utf-8")

        start, legal_actions, apply_action, can_still_win = _make_engine(defn)
        init_acts = legal_actions(start)
        init_exits = sum(1 for a in init_acts if a[0] == "exit")
        by_p = defaultdict(int)
        for a in init_acts:
            by_p[a[1]] += 1
        one_move = {a2[1] for a in init_acts if a[0] == "move" for a2 in legal_actions(apply_action(start, a)) if a2[0] == "exit"}

        witness = res["witness"]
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
                    if not can_still_win(apply_action(cur, alt), max_states=400):
                        dead_hits += 1
            cur = apply_action(cur, act)

        cols, rows = defn["board"]["cols"], defn["board"]["rows"]
        playable = cols * rows - len(defn["board"].get("voids", [])) - len(defn["board"].get("walls", []))
        occ_cells = sum(len(p["cells"]) for p in defn["pieces"])

        witnesses.append({
            "id": lid,
            "name": defn["name"],
            "path": f"res://levels_v2/pt10/{lid}.json",
            "status": res["status"],
            "verified_solution_steps": len(witness),
            "optimality_status": res["status"] if res["status"] == "OPTIMAL_PROVEN" else "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN",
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
            "init_legal_moves": len(init_acts),
            "init_movable_pieces": len(by_p),
            "total_pieces": len(defn["pieces"]),
            "init_exits": init_exits,
            "one_move_exits": len(one_move),
            "steps": len(witness),
            "non_exit": ne,
            "multi_move_pieces": multi,
            "avg_branch": round(sum(branches) / max(1, len(branches)), 1),
            "decision_pts": dp,
            "dead_end_rate": round(dead_hits / max(1, dead_checks), 2),
            "explored": res["explored"],
            "optimality": res["status"],
        }
        metrics.append(m)
        fps.append((lid, level_fingerprint(defn)))
        print(f"{lid} | {cols}x{rows} occ={occ_cells}/{playable} ({m['occupancy']:.3f}) free={m['free_cells']} | init_acts={m['init_legal_moves']} movable={m['init_movable_pieces']}/{m['total_pieces']} 1mv={m['one_move_exits']} | steps={m['steps']} (ne={ne}) multi={multi} dead={m['dead_end_rate']} ({res['status']})")

    # Prove P10-C & P10-D ordering dependencies
    p10c = json.loads((out_dir / "p10_c.json").read_text(encoding="utf-8"))
    p10d = json.loads((out_dir / "p10_d.json").read_text(encoding="utf-8"))
    d_greens = [p["id"] for p in p10d["pieces"] if p["color"] == "green"]
    d_bkey = next(t["when"]["piece_id"] for t in p10d["triggers"] if t["id"] == "t_c1")
    d_rkey = next(t["when"]["piece_id"] for t in p10d["triggers"] if t["id"] == "t_c2")
    deps = {
        "p10_c_r1_before_b1": _has_counterexample_before(p10c, "r1", "b1"),
        "p10_c_g1_before_r1": _has_counterexample_before(p10c, "g1", "r1"),
        f"p10_d_{d_greens[0]}_before_{d_bkey}": _has_counterexample_before(p10d, d_greens[0], d_bkey),
        f"p10_d_{d_greens[0]}_before_{d_rkey}": _has_counterexample_before(p10d, d_greens[0], d_rkey),
    }
    print("Dependency proofs:", deps)

    (repo / "data/witnesses_pt10.json").write_text(json.dumps(witnesses, indent=2) + "\n", encoding="utf-8")
    (repo / "data/pt10_prototype_metrics.json").write_text(json.dumps({"metrics": metrics, "dependencies": deps}, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
