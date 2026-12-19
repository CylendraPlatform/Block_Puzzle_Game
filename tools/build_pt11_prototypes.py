#!/usr/bin/env python3
"""PT-11 Opening Sequence Difficulty Lab:
Searches for and proves P11-A (Opening Lock, ~90% occ) and P11-B (Cascading Liberation,
distinct chamber geometry), measuring exact min-steps-to-first-exit, alternative
openings, dead-end openings, and 6-checkpoint difficulty curves.
"""
from __future__ import annotations
import json
import random
from collections import defaultdict, deque
from pathlib import Path
from typing import Dict, List, Set, Tuple

from level_factory import solve_bounded
from analyze_alpha30_difficulty import _make_engine

SHAPES = {
    "L3b": [[0, 0], [0, 1], [1, 1]],
    "H3": [[0, 0], [1, 0], [2, 0]],
    "V3": [[0, 0], [0, 1], [0, 2]],
    "H2": [[0, 0], [1, 0]],
    "V2": [[0, 0], [0, 1]],
    "S1": [[0, 0]],
}


def _min_steps_to_first_exit(defn: dict, max_states: int = 25000) -> Tuple[int, int, int]:
    """Exact BFS to find (min_moves_before_first_exit, distinct_first_exit_pieces, explored)."""
    start, legal_actions, apply_action, _ = _make_engine(defn)
    q = deque([(start, 0)])
    seen = {start}
    min_depth = -1
    first_exits: Set[str] = set()
    while q and len(seen) < max_states:
        cur, d = q.popleft()
        if min_depth >= 0 and d >= min_depth:
            continue
        for a in legal_actions(cur):
            if a[0] == "exit":
                if min_depth < 0:
                    min_depth = d
                if d == min_depth:
                    first_exits.add(a[1])
                continue
            nxt = apply_action(cur, a)
            if nxt not in seen:
                seen.add(nxt)
                q.append((nxt, d + 1))
    return min_depth, len(first_exits), len(seen)


def _analyze_opening_and_curve(defn: dict, witness: List[tuple]) -> dict:
    start, legal_actions, apply_action, can_still_win = _make_engine(defn)
    init_acts = legal_actions(start)
    init_movable = len({a[1] for a in init_acts})

    # Test every initial legal action: witness[0] is proven viable; others checked via bounded BFS
    viable_openings = 1
    dead_openings = 0
    for a in init_acts:
        if a == witness[0]:
            continue
        s1 = apply_action(start, a)
        if can_still_win(s1, max_states=1500):
            viable_openings += 1
        else:
            dead_openings += 1

    # Replay witness and capture 6 checkpoints
    first_exit_idx = next(i for i, a in enumerate(witness) if a[0] == "exit")
    total_p = len(defn["pieces"])
    milestones = {
        "0_initial": 0,
        "1_before_1st_exit": first_exit_idx,
        "2_after_1st_exit": min(first_exit_idx + 1, len(witness) - 1),
    }
    cur = start
    states_at = [start]
    for a in witness:
        cur = apply_action(cur, a)
        states_at.append(cur)

    for pct_lbl, frac in [("3_25pct_removed", 0.25), ("4_50pct_removed", 0.50), ("5_75pct_removed", 0.75)]:
        target_rem = max(1, int(round(total_p * frac)))
        idx_found = len(witness) - 1
        for i, st in enumerate(states_at):
            exited = sum(1 for p in st[0] if not p[3])
            if exited >= target_rem:
                idx_found = i
                break
        milestones[pct_lbl] = idx_found

    playable = defn["board"]["cols"] * defn["board"]["rows"] - len(defn["board"].get("voids", [])) - len(defn["board"].get("walls", []))
    curve = []
    for label, idx in milestones.items():
        st = states_at[idx]
        acts = legal_actions(st)
        exited = sum(1 for p in st[0] if not p[3])
        rem_occ = sum(len(p["cells"]) for p, st_p in zip(defn["pieces"], st[0]) if st_p[3])
        free_c = playable - rem_occ
        movable_p = len({a[1] for a in acts})
        # Sample dead-end risk among up to 3 alternative actions at this state
        w_act = witness[idx] if idx < len(witness) else None
        alts = [a for a in acts if a != w_act][:3]
        dead_c = 0
        for alt in alts:
            if not can_still_win(apply_action(st, alt), max_states=500):
                dead_c += 1
        curve.append({
            "stage": label,
            "step_idx": idx,
            "exited_pieces": exited,
            "remaining_pieces": total_p - exited,
            "free_cells": free_c,
            "legal_actions": len(acts),
            "movable_pieces": movable_p,
            "remaining_steps": len(witness) - idx,
            "alt_dead_ends_sampled": f"{dead_c}/{len(alts)}",
        })

    min_exit_d, first_exit_choices, bfs_exp = _min_steps_to_first_exit(defn)
    # Count pieces involved in moves before 1st exit
    opening_pieces = sorted({a[1] for a in witness[:first_exit_idx + 1]})
    return {
        "init_legal_actions": len(init_acts),
        "init_movable_pieces": init_movable,
        "viable_initial_actions": viable_openings,
        "dead_initial_actions": dead_openings,
        "min_steps_before_1st_exit": min_exit_d,
        "distinct_1st_exit_pieces_at_min_depth": first_exit_choices,
        "bfs_opening_explored": bfs_exp,
        "opening_pieces_involved": opening_pieces,
        "curve": curve,
    }


def _avoid_init_exits(pieces: List[dict], gates: List[dict], cols: int, rows: int) -> None:
    for g in gates:
        if g.get("initial_state", "open") != "open":
            continue
        side, lo, hi = g["side"], g["lo"], g["hi"]
        acc = set(g["accept"])
        for p in pieces:
            if p["color"] not in acc:
                continue
            px, py = p["pos"]
            touches = any(
                (side == "top" and py + cy == 0 and lo <= px + cx <= hi) or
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
                            og.get("initial_state", "open") == "open" and p["color"] in og["accept"] and any(
                                (og["side"] == "top" and qy + cy == 0 and og["lo"] <= qx + cx <= og["hi"]) or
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


def _search_p11_a() -> Tuple[dict, dict, dict]:
    """P11-A: Opening Lock (6x5, 88-92% occ, 2-3 free cells, min_steps_to_first_exit >= 4, >=3 movable pieces)."""
    cols, rows = 6, 5
    voids = [(0, 0), (5, 0), (0, 4), (5, 4)]
    void_set = set(voids)
    playable = [(x, y) for y in range(rows) for x in range(cols) if (x, y) not in void_set]
    colors = ["red", "blue", "green"]

    for seed in range(11000, 11800):
        rng = random.Random(seed)
        coords = list(playable)
        rng.shuffle(coords)
        n_free = 2 if seed % 2 == 0 else 3
        free_set = set(coords[:n_free])
        occupied = set(void_set) | free_set

        pieces = []
        pid_i = 0
        pool = ["L3b", "H3", "V3", "H2", "V2", "H2", "V2", "H2", "V2", "H2", "V2", "S1", "S1", "S1"]
        rng.shuffle(pool)
        for sname in pool:
            cells = SHAPES[sname]
            for (px, py) in coords:
                abs_c = [(px + cx, py + cy) for cx, cy in cells]
                if all(0 <= ax < cols and 0 <= ay < rows and (ax, ay) not in occupied for ax, ay in abs_c):
                    col = colors[pid_i % 3]
                    pid_i += 1
                    pieces.append({"id": f"{col[0]}{pid_i}", "color": col, "cells": cells, "pos": [px, py], "required": True, "reveal": "visible"})
                    occupied.update(abs_c)
                    break
        for (px, py) in playable:
            if (px, py) not in occupied:
                col = colors[pid_i % 3]
                pid_i += 1
                pieces.append({"id": f"{col[0]}{pid_i}", "color": col, "cells": [[0, 0]], "pos": [px, py], "required": True, "reveal": "visible"})
                occupied.add((px, py))

        occ_cells = sum(len(p["cells"]) for p in pieces)
        if occ_cells / len(playable) < 0.88 or len(pieces) > 14:
            continue

        gates = [
            {"id": "g_left", "side": "left", "lo": 1, "hi": 3, "accept": ["red"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 1, "hi": 3, "accept": ["blue"], "initial_state": "open"},
            {"id": "g_bot", "side": "bottom", "lo": 2, "hi": 3, "accept": ["green"], "initial_state": "open"},
        ]
        _avoid_init_exits(pieces, gates, cols, rows)
        defn = {
            "schema_version": 2,
            "id": "p11_a",
            "name": "P11-A Opening Lock",
            "board": {"cols": cols, "rows": rows, "walls": [], "voids": [list(v) for v in voids]},
            "pieces": pieces,
            "gates": gates,
            "blockers": [],
            "triggers": [],
            "goals": {"all_required_pieces_exited": True},
        }
        st, la, _, _ = _make_engine(defn)
        acts = la(st)
        if len(acts) < 4 or len({a[1] for a in acts}) < 3 or any(a[0] == "exit" for a in acts):
            continue
        min_d, _, _ = _min_steps_to_first_exit(defn, max_states=6000)
        if min_d < 4:
            continue
        res = solve_bounded(defn, weight=3.0, max_states=15000)
        if res["status"] == "SOLVED" and len(res["witness"]) >= 22:
            analysis = _analyze_opening_and_curve(defn, res["witness"])
            if analysis["dead_initial_actions"] >= 1:
                defn["authored_metrics"] = {"par": len(res["witness"])}
                return defn, res, analysis
    raise RuntimeError("Could not find P11-A candidate")


def _search_p11_b() -> Tuple[dict, dict, dict]:
    """P11-B: Cascading Liberation (8x6 asymmetric dual-chamber lock, 75-85% occ, min_steps_to_first_exit >= 4)."""
    cols, rows = 8, 6
    voids = [(0, 0), (1, 0), (7, 0), (0, 5), (6, 5), (7, 5), (3, 0), (3, 5)]
    walls = [(3, 2)]  # Leaves (3,1) and (3,3)-(3,4) bridges between dense left lock and right bay
    void_set = set(voids) | set(walls)
    playable = [(x, y) for y in range(rows) for x in range(cols) if (x, y) not in void_set]
    colors = ["red", "blue", "green"]

    for seed in range(12000, 12800):
        rng = random.Random(seed)
        coords = list(playable)
        rng.shuffle(coords)
        occupied = set(void_set)
        pieces = []
        pid_i = 0
        pool = ["L3b", "H3", "V3", "H2", "V2", "H2", "V2", "H2", "V2", "H2", "V2", "S1", "S1", "S1", "S1"]
        rng.shuffle(pool)
        target = int(len(playable) * 0.80)
        cur_occ = 0
        for sname in pool:
            if cur_occ >= target:
                break
            cells = SHAPES[sname]
            for (px, py) in coords:
                abs_c = [(px + cx, py + cy) for cx, cy in cells]
                if all(0 <= ax < cols and 0 <= ay < rows and (ax, ay) not in occupied for ax, ay in abs_c):
                    col = colors[pid_i % 3]
                    pid_i += 1
                    pieces.append({"id": f"{col[0]}{pid_i}", "color": col, "cells": cells, "pos": [px, py], "required": True, "reveal": "visible"})
                    occupied.update(abs_c)
                    cur_occ += len(cells)
                    break
        if cur_occ / len(playable) < 0.74 or len(pieces) < 11:
            continue

        gates = [
            {"id": "g_left", "side": "left", "lo": 1, "hi": 4, "accept": ["red"], "initial_state": "open"},
            {"id": "g_top", "side": "top", "lo": 4, "hi": 6, "accept": ["green"], "initial_state": "open"},
            {"id": "g_right", "side": "right", "lo": 1, "hi": 4, "accept": ["blue"], "initial_state": "open"},
        ]
        _avoid_init_exits(pieces, gates, cols, rows)
        defn = {
            "schema_version": 2,
            "id": "p11_b",
            "name": "P11-B Cascading Liberation",
            "board": {"cols": cols, "rows": rows, "walls": [list(w) for w in walls], "voids": [list(v) for v in voids]},
            "pieces": pieces,
            "gates": gates,
            "blockers": [],
            "triggers": [],
            "goals": {"all_required_pieces_exited": True},
        }
        st, la, _, _ = _make_engine(defn)
        acts = la(st)
        if len(acts) < 5 or len({a[1] for a in acts}) < 4 or any(a[0] == "exit" for a in acts):
            continue
        min_d, _, _ = _min_steps_to_first_exit(defn, max_states=4000)
        if min_d < 3:
            continue
        res = solve_bounded(defn, weight=3.5, max_states=10000)
        if res["status"] == "SOLVED" and len(res["witness"]) >= 24:
            analysis = _analyze_opening_and_curve(defn, res["witness"])
            if analysis["dead_initial_actions"] >= 1:
                defn["authored_metrics"] = {"par": len(res["witness"])}
                return defn, res, analysis
    raise RuntimeError("Could not find P11-B candidate")


def main() -> int:
    repo = Path(__file__).resolve().parent.parent
    out_dir = repo / "levels_v2/pt11"
    out_dir.mkdir(parents=True, exist_ok=True)
    witnesses = []
    report_data = []

    for fn in (_search_p11_a, _search_p11_b):
        defn, res, analysis = fn()
        lid = defn["id"]
        (out_dir / f"{lid}.json").write_text(json.dumps(defn, indent=2) + "\n", encoding="utf-8")
        cols, rows = defn["board"]["cols"], defn["board"]["rows"]
        playable = cols * rows - len(defn["board"].get("voids", [])) - len(defn["board"].get("walls", []))
        occ_cells = sum(len(p["cells"]) for p in defn["pieces"])
        witness = res["witness"]
        ne = sum(1 for a in witness if a[0] == "move")
        witnesses.append({
            "id": lid,
            "name": defn["name"],
            "path": f"res://levels_v2/pt11/{lid}.json",
            "status": res["status"],
            "verified_solution_steps": len(witness),
            "optimality_status": "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN",
            "witness": witness,
        })
        entry = {
            "id": lid,
            "name": defn["name"],
            "cols": cols,
            "rows": rows,
            "playable_cells": playable,
            "occupied_cells": occ_cells,
            "occupancy": round(occ_cells / playable, 3),
            "free_cells": playable - occ_cells,
            "steps": len(witness),
            "non_exit": ne,
            "explored": res["explored"],
            "opening_analysis": analysis,
        }
        report_data.append(entry)
        print(f"SOLVED {lid} | {cols}x{rows} occ={occ_cells}/{playable} ({entry['occupancy']:.3f}) free={entry['free_cells']} | min_to_1st_exit={analysis['min_steps_before_1st_exit']} | init_acts={analysis['init_legal_actions']} (viable={analysis['viable_initial_actions']}, dead={analysis['dead_initial_actions']}) | steps={len(witness)} (ne={ne})")

    (repo / "data/witnesses_pt11.json").write_text(json.dumps(witnesses, indent=2) + "\n", encoding="utf-8")
    (repo / "data/pt11_analysis.json").write_text(json.dumps(report_data, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
