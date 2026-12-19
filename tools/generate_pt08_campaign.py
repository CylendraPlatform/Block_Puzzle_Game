#!/usr/bin/env python3
"""PT-08 Level Factory: Multi-candidate seeded generator for Levels 34-60.
Generates irregular silhouettes, packs polyominoes to high density with
0 immediate start exits, enforces temporary displacement & structural
diversity, and verifies solvability via level_factory.solve_bounded.
"""
from __future__ import annotations
import argparse
import json
import random
from pathlib import Path
from typing import Dict, List, Set, Tuple

from level_factory import level_fingerprint, solve_bounded
from analyze_alpha30_difficulty import _make_engine

COLORS = ["red", "blue", "green", "yellow", "purple"]
SHAPES = {
    "2x2": [[0, 0], [1, 0], [0, 1], [1, 1]],
    "L3b": [[0, 0], [0, 1], [1, 1]],
    "H3": [[0, 0], [1, 0], [2, 0]],
    "V3": [[0, 0], [0, 1], [0, 2]],
    "H2": [[0, 0], [1, 0]],
    "V2": [[0, 0], [0, 1]],
    "S1": [[0, 0]],
}

SILHOUETTES = [
    ("Stepped Funnel", 7, 7, [(x, y) for x in range(5, 7) for y in range(0, 2)] + [(x, y) for x in range(0, 2) for y in range(5, 7)]),
    ("T-Junction", 7, 7, [(x, y) for x in range(0, 2) for y in range(4, 7)] + [(x, y) for x in range(5, 7) for y in range(4, 7)]),
    ("Narrow Bridge", 8, 7, [(x, y) for x in (3, 4) for y in (0, 1, 4, 5, 6)]),
    ("Offset Chambers", 8, 7, [(x, y) for x in (3, 4) for y in (0, 1, 2, 5, 6)]),
    ("U-Channel", 7, 7, [(x, y) for x in range(2, 5) for y in range(0, 3)]),
    ("Zigzag Hall", 8, 7, [(x, y) for x in range(0, 3) for y in range(0, 2)] + [(x, y) for x in range(5, 8) for y in range(5, 7)]),
    ("Asymmetric Cross", 8, 8, [(x, y) for x in (0, 1) for y in (0, 1)] + [(x, y) for x in (6, 7) for y in (0, 1)] + [(x, y) for x in (0, 1) for y in (6, 7)] + [(x, y) for x in (6, 7) for y in (6, 7)]),
    ("Twin Bays", 8, 8, [(x, y) for x in (3, 4) for y in (0, 1, 6, 7)] + [(0, 0), (0, 7), (7, 0), (7, 7)]),
    ("S-Corridor", 8, 8, [(x, y) for x in range(0, 4) for y in (2, 3)] + [(x, y) for x in range(4, 8) for y in (4, 5)]),
    ("Citadel Vault", 8, 8, [(x, y) for x in (0, 7) for y in (0, 1, 6, 7)] + [(3, 3), (4, 4)]),
]

BATCH_SPECS = {
    "A": {"range": range(34, 41), "min_occ": 0.54, "min_ne": 12, "min_steps": 20, "min_multi": 2, "mechs": "bottleneck"},
    "B": {"range": range(41, 51), "min_occ": 0.58, "min_ne": 15, "min_steps": 24, "min_multi": 3, "mechs": "interdependent"},
    "C": {"range": range(51, 61), "min_occ": 0.60, "min_ne": 18, "min_steps": 28, "min_multi": 4, "mechs": "mastery"},
}


def _exposed_gates(cols: int, rows: int, void_set: Set[Tuple[int, int]], colors_needed: List[str], rng: random.Random) -> List[dict]:
    # Find contiguous playable spans on each outer side
    candidates = []
    for side in ("top", "bottom", "left", "right"):
        length = cols if side in ("top", "bottom") else rows
        fixed = 0 if side == "top" else (rows - 1 if side == "bottom" else (0 if side == "left" else cols - 1))
        playable_idx = []
        for k in range(length):
            coord = (k, fixed) if side in ("top", "bottom") else (fixed, k)
            if coord not in void_set:
                playable_idx.append(k)
        if len(playable_idx) >= 2:
            # Split into contiguous segments
            segs = []
            cur = [playable_idx[0]]
            for idx in playable_idx[1:]:
                if idx == cur[-1] + 1:
                    cur.append(idx)
                else:
                    segs.append(cur)
                    cur = [idx]
            segs.append(cur)
            best = max(segs, key=len)
            if len(best) >= 2:
                lo = best[0]
                hi = best[-1]
                # Trim to 2-4 width for tighter routing
                if hi - lo + 1 > 4:
                    mid = (lo + hi) // 2
                    lo = max(best[0], mid - 1)
                    hi = min(best[-1], lo + 3)
                candidates.append((side, lo, hi))
    rng.shuffle(candidates)
    gates = []
    # Assign colors across up to 4 sides
    n_gates = min(4, len(candidates))
    col_buckets: List[List[str]] = [[] for _ in range(n_gates)]
    for i, c in enumerate(colors_needed):
        col_buckets[i % n_gates].append(c)
    for i in range(n_gates):
        side, lo, hi = candidates[i]
        gates.append({
            "id": f"g_{side}",
            "side": side,
            "lo": lo,
            "hi": hi,
            "accept": sorted(set(col_buckets[i])),
            "initial_state": "open",
        })
    return gates


def _build_candidate(level_num: int, cand_idx: int, spec: dict) -> dict:
    seed = 8000 + level_num * 100 + cand_idx
    rng = random.Random(seed)
    sil_idx = (level_num - 34 + cand_idx) % len(SILHOUETTES)
    if level_num == 60:
        sil_idx = len(SILHOUETTES) - 1  # Citadel Vault for Level 60 milestone
    sil_name, cols, rows, raw_voids = SILHOUETTES[sil_idx]
    void_set = set(raw_voids)
    playable_coords = [(x, y) for y in range(rows) for x in range(cols) if (x, y) not in void_set]

    # Place 1-2 interior walls away from outer edges
    interior = [(x, y) for (x, y) in playable_coords if 1 <= x <= cols - 2 and 1 <= y <= rows - 2]
    rng.shuffle(interior)
    n_walls = 1 if (level_num < 45 or cand_idx % 2 == 1) else 2
    walls = interior[:n_walls]
    occupied = set(void_set) | set(walls)

    # Pack pieces greedily from large shapes down to 1x1s
    shape_pool = ["2x2", "L3b", "H3", "V3", "H2", "V2", "H2", "V2", "H2", "V2", "S1", "S1", "S1"]
    if level_num >= 41:
        shape_pool = ["2x2", "L3b", "H3", "V3", "H2", "V2", "H2", "V2", "H2", "V2", "H2", "V2", "S1", "S1", "S1", "S1"]
    occ_pad = 0.08 if cand_idx < 60 else 0.04
    target_occ = int(len(playable_coords) * (spec["min_occ"] + occ_pad))
    pieces = []
    used_colors: List[str] = []
    coords_shuffled = list(playable_coords)
    rng.shuffle(coords_shuffled)

    pid_counter = 0
    cur_occ = 0
    for sname in shape_pool:
        if cur_occ >= target_occ:
            break
        cells = SHAPES[sname]
        placed = False
        for (px, py) in coords_shuffled:
            abs_c = [(px + cx, py + cy) for cx, cy in cells]
            if all(0 <= ax < cols and 0 <= ay < rows and (ax, ay) not in occupied for ax, ay in abs_c):
                col = COLORS[pid_counter % len(COLORS)]
                pid_counter += 1
                pid = f"{col[0]}{pid_counter}"
                pieces.append({
                    "id": pid,
                    "color": col,
                    "cells": cells,
                    "pos": [px, py],
                    "required": True,
                    "reveal": "visible",
                })
                occupied.update(abs_c)
                cur_occ += len(cells)
                if col not in used_colors:
                    used_colors.append(col)
                placed = True
                break
        if not placed and sname == "S1":
            continue

    gates = _exposed_gates(cols, rows, void_set, used_colors, rng)
    if len(gates) < 2 or len(pieces) < 7:
        return {}

    triggers = []
    blockers = []
    # Add strategic unlock_when / counter / blocker dependencies for Batch A/B/C
    if len(pieces) >= 4 and len(gates) >= 3:
        # Lock one gate until an obstructed piece exits
        g_lock = gates[-1]
        g_lock["initial_state"] = "locked"
        key_pid = pieces[min(2, len(pieces) - 1)]["id"]
        if spec["mechs"] == "bottleneck":
            g_lock["unlock_when"] = {"type": "piece_exited", "piece_id": key_pid}
        else:
            # Counter 2 on Batch B/C
            g_lock["counter"] = {"remaining": 2}
            p_a = pieces[1]["id"]
            p_b = pieces[2]["id"]
            triggers.append({"id": "t_c1", "when": {"event": "piece_exited", "piece_id": p_a}, "effect": {"type": "decrement_counter", "gate_id": g_lock["id"]}})
            triggers.append({"id": "t_c2", "when": {"event": "piece_exited", "piece_id": p_b}, "effect": {"type": "decrement_counter", "gate_id": g_lock["id"]}})

    if spec["mechs"] in ("interdependent", "mastery"):
        # Add 1 blocker in an empty cell near center
        free_cells = [c for c in playable_coords if c not in occupied and 1 <= c[0] <= cols - 2 and 1 <= c[1] <= rows - 2]
        if free_cells:
            bcell = rng.choice(free_cells)
            blockers.append({"id": "blk1", "cell": [bcell[0], bcell[1]]})
            triggers.append({"id": "t_blk", "when": {"event": "piece_exited", "piece_id": pieces[0]["id"]}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}})

    if spec["mechs"] == "mastery" and len(pieces) >= 8:
        # 1 hidden piece revealed by another piece exit
        pieces[-1]["reveal"] = "hidden"
        triggers.append({"id": "t_rev", "when": {"event": "piece_exited", "piece_id": pieces[min(3, len(pieces) - 2)]["id"]}, "effect": {"type": "reveal_piece", "piece_id": pieces[-1]["id"]}})

    # Swap colors if a piece starts touching an open gate of its own color (avoid trivial init_exit)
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
                        q_hits_p_gate = any(
                            og.get("initial_state", "open") == "open" and p["color"] in og["accept"] and any(
                                (og["side"] == "top" and qy + cy == 0 and og["lo"] <= qx + cx <= og["hi"]) or
                                (og["side"] == "bottom" and qy + cy == rows - 1 and og["lo"] <= qx + cx <= og["hi"]) or
                                (og["side"] == "left" and qx + cx == 0 and og["lo"] <= qy + cy <= og["hi"]) or
                                (og["side"] == "right" and qx + cx == cols - 1 and og["lo"] <= qy + cy <= og["hi"])
                                for cx, cy in q["cells"]
                            )
                            for og in gates
                        )
                        if not q_hits_p_gate:
                            p["color"], q["color"] = q["color"], p["color"]
                            break

    return {
        "schema_version": 2,
        "id": f"a{level_num:02d}",
        "name": f"{sil_name} {level_num}",
        "board": {"cols": cols, "rows": rows, "walls": [[w[0], w[1]] for w in walls], "voids": [[v[0], v[1]] for v in raw_voids]},
        "pieces": pieces,
        "gates": gates,
        "blockers": blockers,
        "triggers": triggers,
        "goals": {"all_required_pieces_exited": True},
        "_seed": seed,
        "_silhouette": sil_name,
    }


def _evaluate_candidate(defn: dict, spec: dict, existing_fps: List[Tuple[str, Set[str]]]) -> dict | None:
    if not defn:
        return None
    cols, rows = defn["board"]["cols"], defn["board"]["rows"]
    playable = cols * rows - len(defn["board"].get("voids", [])) - len(defn["board"].get("walls", []))
    occ_cells = sum(len(p["cells"]) for p in defn["pieces"])
    occ = occ_cells / max(1, playable)
    if occ < spec["min_occ"]:
        return None

    start, legal_actions, apply_action, can_still_win = _make_engine(defn)
    init_acts = legal_actions(start)
    init_exits = [a for a in init_acts if a[0] == "exit"]
    if len(init_exits) > 0:
        return None  # Reject trivial immediate-exit starts!

    fp = level_fingerprint(defn) | {f"sil:{defn.get('_silhouette', '')}"}
    for g in defn["gates"]:
        fp.add(f"gspan:{g['side']}:{g['lo']}-{g['hi']}")
    for w in defn["board"].get("walls", []):
        fp.add(f"w:{w[0]},{w[1]}")
    for p in defn["pieces"][:5]:
        fp.add(f"pos:{p['pos'][0]},{p['pos'][1]}:{len(p['cells'])}")
    for _, prev_fp in existing_fps:
        jac = len(fp & prev_fp) / max(1, len(fp | prev_fp))
        if jac >= 0.85:
            return None

    res = solve_bounded(defn, weight=4.0, max_states=10000)
    if res["status"] != "SOLVED":
        res = solve_bounded(defn, weight=6.0, max_states=15000)
    if res["status"] != "SOLVED":
        return None

    witness = res["witness"]
    ne = sum(1 for a in witness if a[0] == "move")
    if len(witness) < spec["min_steps"] or ne < spec["min_ne"]:
        return None

    # Count pieces that move >= 2 times (temporary displacement / repositioning)
    move_counts: Dict[str, int] = {}
    for a in witness:
        if a[0] == "move":
            move_counts[a[1]] = move_counts.get(a[1], 0) + 1
    multi_move = sum(1 for c in move_counts.values() if c >= 2)
    if multi_move < spec["min_multi"]:
        return None

    # Compute branching, decision points, and dead-end sample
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
            for alt in alts[:2]:
                dead_checks += 1
                if not can_still_win(apply_action(cur, alt), max_states=250):
                    dead_hits += 1
        cur = apply_action(cur, act)

    score = multi_move * 3.0 + ne + occ * 10.0
    return {
        "defn": defn,
        "fp": fp,
        "score": score,
        "metrics": {
            "id": defn["id"],
            "name": defn["name"],
            "silhouette": defn["_silhouette"],
            "seed": defn["_seed"],
            "playable_cells": playable,
            "occupied_cells": occ_cells,
            "occupancy": round(occ, 3),
            "free_cells": playable - occ_cells,
            "steps": len(witness),
            "non_exit": ne,
            "multi_move_pieces": multi_move,
            "avg_branch": round(sum(branches) / max(1, len(branches)), 1),
            "decision_pts": dp,
            "dead_end_rate": round(dead_hits / max(1, dead_checks), 2),
            "explored": res["explored"],
        },
        "witness": witness,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--batch", choices=["A", "B", "C"], required=True)
    parser.add_argument("--force", action="store_true")
    args = parser.parse_args()

    repo = Path(__file__).resolve().parent.parent
    out_dir = repo / "levels_v2/pt08"
    out_dir.mkdir(parents=True, exist_ok=True)
    w_path = repo / "data/witnesses_pt08.json"
    p_path = repo / "data/pt08_factory_provenance.json"

    witnesses = {w["id"]: w for w in json.loads(w_path.read_text(encoding="utf-8"))} if w_path.exists() else {}
    prov = {x["id"]: x for x in json.loads(p_path.read_text(encoding="utf-8"))} if p_path.exists() else {}

    # Load existing fingerprints from alpha30 + pt07 + prior pt08
    existing_fps: List[Tuple[str, Set[str]]] = []
    for folder in (repo / "levels_v2/alpha30", repo / "levels_v2/pt07", out_dir):
        if folder.exists():
            for jf in sorted(folder.glob("*.json")):
                d = json.loads(jf.read_text(encoding="utf-8"))
                if d["id"] not in {f"a{n:02d}" for n in BATCH_SPECS[args.batch]["range"]}:
                    existing_fps.append((d["id"], level_fingerprint(d)))

    spec = BATCH_SPECS[args.batch]
    for n in spec["range"]:
        lid = f"a{n:02d}"
        if not args.force and (out_dir / f"{lid}.json").exists() and lid in witnesses and lid in prov:
            print(f"{lid} already verified; skipping")
            continue
        best = None
        valid_count = 0
        tested = 0
        for cand_idx in range(300):
            tested += 1
            raw = _build_candidate(n, cand_idx, spec)
            ev = _evaluate_candidate(raw, spec, existing_fps)
            if ev is not None:
                valid_count += 1
                if best is None or ev["score"] > best["score"]:
                    best = ev
                if valid_count >= 3 or (cand_idx >= 25 and best is not None):
                    break
        if best is None:
            print(f"ERROR: Could not find valid candidate for {lid} after {tested} attempts")
            return 1

        defn = dict(best["defn"])
        defn.pop("_seed", None)
        defn.pop("_silhouette", None)
        defn["authored_metrics"] = {"par": len(best["witness"])}
        (out_dir / f"{lid}.json").write_text(json.dumps(defn, indent=2) + "\n", encoding="utf-8")
        witnesses[lid] = {
            "id": lid,
            "name": defn["name"],
            "path": f"res://levels_v2/pt08/{lid}.json",
            "status": "SOLVED",
            "verified_solution_steps": len(best["witness"]),
            "optimality_status": "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN",
            "witness": best["witness"],
        }
        m = best["metrics"]
        m["candidates_tested"] = tested
        prov[lid] = m
        existing_fps.append((lid, best["fp"]))
        print(f"{lid} ({m['silhouette']}) | occ={m['occupancy']:.2f} | free={m['free_cells']} | steps={m['steps']} (ne={m['non_exit']}) | multi={m['multi_move_pieces']} | dp={m['decision_pts']} | seed={m['seed']}")
        w_list = [witnesses[k] for k in sorted(witnesses.keys())]
        p_list = [prov[k] for k in sorted(prov.keys())]
        w_path.write_text(json.dumps(w_list, indent=2) + "\n", encoding="utf-8")
        p_path.write_text(json.dumps(p_list, indent=2) + "\n", encoding="utf-8")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
