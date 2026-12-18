#!/usr/bin/env python3
"""Reusable PT-05A Level Factory (witness search, simplification, similarity, admission report).
Repo-relative paths only (PT04D-F01); accurate optimality_status labels (PT04D-F02).
"""
from __future__ import annotations
import argparse, heapq, json, time
from math import lcm
from pathlib import Path
from typing import Dict, List, Set, Tuple


def solve_bounded(defn: dict, weight: float = 3.0, max_states: int = 200000) -> dict:
    t0 = time.perf_counter()
    cols, rows = defn["board"]["cols"], defn["board"]["rows"]
    walls = {tuple(w) for w in defn["board"].get("walls", [])} | {tuple(v) for v in defn["board"].get("voids", [])}
    pieces_meta = {p["id"]: p for p in defn["pieces"]}
    gates_meta = {g["id"]: g for g in defn["gates"]}
    triggers = defn.get("triggers", [])
    g_ids = [g["id"] for g in defn["gates"]]
    b_cells = {b["id"]: tuple(b["cell"]) for b in defn.get("blockers", [])}
    schedules = [len(g["color_schedule"]) for g in defn["gates"] if g.get("color_schedule")]
    phase_mod = 1
    for sl in schedules:
        phase_mod = lcm(phase_mod, sl)
    has_cycle = len(schedules) > 0

    init_p = tuple((p["id"], p["pos"][0], p["pos"][1], True, p.get("reveal", "visible") != "hidden") for p in defn["pieces"])
    init_g = []
    for g in defn["gates"]:
        rem = g.get("counter", {}).get("remaining", -1)
        mode = "OPEN"
        if g.get("initial_state", "open") == "locked":
            mode = "OPEN" if ("counter" in g and rem == 0) else "LOCKED"
        init_g.append((g["id"], mode, rem))
    start = (init_p, tuple(init_g), tuple((b["id"], True) for b in defn.get("blockers", [])), 0)

    def is_won(st):
        return all((not active) or (not pieces_meta[pid].get("required", True)) for pid, _, _, active, _ in st[0])

    def occupied_map(st, skip_pid=None):
        occ = set(walls)
        for bid, act in st[2]:
            if act:
                occ.add(b_cells[bid])
        for pid, x, y, act, _ in st[0]:
            if act and pid != skip_pid:
                for cx, cy in pieces_meta[pid]["cells"]:
                    occ.add((x + cx, y + cy))
        return occ

    def legal_actions(st):
        acts = []
        g_map = {g[0]: g for g in st[1]}
        for pid, x, y, act, rev in st[0]:
            if not act or not rev:
                continue
            occ = occupied_map(st, pid)
            cells = pieces_meta[pid]["cells"]
            col = pieces_meta[pid]["color"]
            for gid in g_ids:
                gm = gates_meta[gid]
                if g_map[gid][1] != "OPEN":
                    continue
                if gm.get("color_schedule"):
                    sched = gm["color_schedule"]
                    if col != sched[st[3] % len(sched)]:
                        continue
                elif col not in gm["accept"]:
                    continue
                side, lo, hi = gm["side"], gm["lo"], gm["hi"]
                abs_cells = [(x + cx, y + cy) for cx, cy in cells]
                if side == "left" and all(lo <= cy <= hi for _, cy in abs_cells):
                    if all(all((nx, cy) not in occ for nx in range(0, cx)) for cx, cy in abs_cells):
                        acts.append(("exit", pid, gid))
                elif side == "right" and all(lo <= cy <= hi for _, cy in abs_cells):
                    if all(all((nx, cy) not in occ for nx in range(cx + 1, cols)) for cx, cy in abs_cells):
                        acts.append(("exit", pid, gid))
                elif side == "top" and all(lo <= cx <= hi for cx, _ in abs_cells):
                    if all(all((cx, ny) not in occ for ny in range(0, cy)) for cx, cy in abs_cells):
                        acts.append(("exit", pid, gid))
                elif side == "bottom" and all(lo <= cx <= hi for cx, _ in abs_cells):
                    if all(all((cx, ny) not in occ for ny in range(cy + 1, rows)) for cx, cy in abs_cells):
                        acts.append(("exit", pid, gid))
            for dname, dx, dy in (("left", -1, 0), ("right", 1, 0), ("up", 0, -1), ("down", 0, 1)):
                step = 1
                while True:
                    nx, ny = x + dx * step, y + dy * step
                    if any(nx + cx < 0 or nx + cx >= cols or ny + cy < 0 or ny + cy >= rows or (nx + cx, ny + cy) in occ for cx, cy in cells):
                        break
                    acts.append(("move", pid, dname, nx, ny))
                    step += 1
        return acts

    def apply_action(st, act):
        p_list = [list(x) for x in st[0]]
        g_list = [list(x) for x in st[1]]
        b_list = [list(x) for x in st[2]]
        p_idx = {p[0]: i for i, p in enumerate(p_list)}
        g_idx = {g[0]: i for i, g in enumerate(g_list)}
        b_idx = {b[0]: i for i, b in enumerate(b_list)}
        if act[0] == "move":
            p_list[p_idx[act[1]]][1] = act[3]
            p_list[p_idx[act[1]]][2] = act[4]
        else:
            pid = act[1]
            p_list[p_idx[pid]][3] = False
            for tr in triggers:
                w = tr.get("when", {})
                if w.get("event") == "piece_exited" and w.get("piece_id") == pid:
                    eff = tr.get("effect", {})
                    et = eff.get("type")
                    if et == "decrement_counter":
                        gi = g_idx[eff["gate_id"]]
                        if g_list[gi][2] > 0:
                            g_list[gi][2] -= 1
                            if g_list[gi][2] == 0:
                                g_list[gi][1] = "OPEN"
                    elif et == "remove_blocker":
                        b_list[b_idx[eff["blocker_id"]]][1] = False
                    elif et == "reveal_piece":
                        p_list[p_idx[eff["piece_id"]]][4] = True
            for g in g_list:
                uw = gates_meta[g[0]].get("unlock_when")
                if uw and uw.get("type") == "piece_exited" and uw.get("piece_id") == pid:
                    g[1] = "OPEN"
        next_phase = (st[3] + 1) % phase_mod if has_cycle else 0
        return (tuple(tuple(x) for x in p_list), tuple(tuple(x) for x in g_list), tuple(tuple(x) for x in b_list), next_phase)

    def heuristic(st):
        rem = sum(1 for _, _, _, a, _ in st[0] if a)
        locked = sum(1 for _, m, _ in st[1] if m != "OPEN")
        blk = sum(1 for _, a in st[2] if a)
        return rem * 2 + locked * 2 + blk

    init_exits = sum(1 for a in legal_actions(start) if a[0] == "exit")
    pq = []
    cnt = 0
    heapq.heappush(pq, (heuristic(start) * weight, 0, cnt, start))
    parent = {start: None}
    explored = 0
    while pq and explored < max_states:
        _, g_cost, _, cur = heapq.heappop(pq)
        explored += 1
        if is_won(cur):
            chain = []
            node = cur
            while parent[node] is not None:
                prev, act = parent[node]
                chain.append(act)
                node = prev
            chain.reverse()
            return {
                "status": "SOLVED",
                "explored": explored,
                "init_exits": init_exits,
                "witness": chain,
                "ms": int((time.perf_counter() - t0) * 1000),
            }
        for act in legal_actions(cur):
            nxt = apply_action(cur, act)
            if nxt not in parent:
                parent[nxt] = (cur, act)
                cnt += 1
                ng = g_cost + 1
                heapq.heappush(pq, (ng + weight * heuristic(nxt), ng, cnt, nxt))
    return {"status": "UNKNOWN", "explored": explored, "init_exits": init_exits, "witness": [], "ms": int((time.perf_counter() - t0) * 1000)}


def level_fingerprint(defn: dict) -> Set[str]:
    cols, rows = defn["board"]["cols"], defn["board"]["rows"]
    walls = len(defn["board"].get("walls", []))
    tokens = {f"dim:{cols}x{rows}", f"walls:{walls > 0}", f"pieces:{len(defn['pieces'])}", f"gates:{len(defn['gates'])}"}
    for p in defn["pieces"]:
        tokens.add(f"shape:{len(p['cells'])}:{sorted(tuple(c) for c in p['cells'])}")
    for g in defn["gates"]:
        tokens.add(f"gside:{g['side']}")
        if "counter" in g:
            tokens.add("mech:counter")
        if "unlock_when" in g:
            tokens.add("mech:unlock_when")
        if "color_schedule" in g:
            tokens.add("mech:color_schedule")
    if defn.get("blockers"):
        tokens.add("mech:blocker")
    for p in defn["pieces"]:
        if p.get("reveal", "visible") == "hidden":
            tokens.add("mech:hidden")
    return tokens


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--dir", default="levels_v2/alpha30")
    parser.add_argument("--out-witnesses", default="data/witnesses_alpha30.json")
    parser.add_argument("--out-report", default="docs/design/ALPHA30_ADMISSION_REPORT.md")
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent
    lvl_dir = repo_root / args.dir
    files = sorted(lvl_dir.glob("*.json"))
    results = []
    fps: List[Tuple[str, Set[str]]] = []

    for f in files:
        defn = json.loads(f.read_text(encoding="utf-8"))
        # 1) Try exact BFS (weight=0 -> pure Dijkstra/BFS) up to 5k states to prove optimality on small levels
        res = solve_bounded(defn, weight=0.0, max_states=5000)
        opt_status = "PROVEN_OPTIMAL" if res["status"] == "SOLVED" else "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN"
        if res["status"] != "SOLVED":
            # 2) Weighted A* (w=1.5 then w=3.0) to avoid inflated witnesses
            res15 = solve_bounded(defn, weight=1.5, max_states=15000)
            res30 = solve_bounded(defn, weight=3.0, max_states=40000)
            if res15["status"] == "SOLVED" and (res30["status"] != "SOLVED" or len(res15["witness"]) <= len(res30["witness"])):
                res = res15
            else:
                res = res30

        cols, rows = defn["board"]["cols"], defn["board"]["rows"]
        walls = len(defn["board"].get("walls", []))
        playable = cols * rows - walls
        occ_cells = sum(len(p["cells"]) for p in defn["pieces"])
        shapes = len({str(p["cells"]) for p in defn["pieces"]})
        witness = res["witness"]
        non_exit = sum(1 for a in witness if a[0] == "move")
        fp = level_fingerprint(defn)
        fps.append((defn["id"], fp))
        mechs = sorted([t.split(":")[1] for t in fp if t.startswith("mech:")])
        results.append({
            "id": defn["id"],
            "name": defn["name"],
            "path": f"res://{args.dir}/{f.name}",
            "board": f"{cols}x{rows}",
            "playable_cells": playable,
            "walls": walls,
            "pieces": len(defn["pieces"]),
            "shape_diversity": shapes,
            "occupancy": round(occ_cells / playable, 2),
            "gates": len(defn["gates"]),
            "init_exits": res["init_exits"],
            "mechanics": mechs,
            "status": res["status"],
            "verified_solution_steps": len(witness),
            "non_exit_moves": non_exit,
            "optimality_status": opt_status,
            "explored": res["explored"],
            "ms": res["ms"],
            "witness": witness,
        })
        print(f"{defn['id']} | {cols}x{rows} | p={len(defn['pieces'])} | {res['status']} | steps={len(witness)} (non_exit={non_exit}) | {opt_status} | {res['ms']}ms")

    # Similarity check
    max_sim = 0.0
    sim_pairs = []
    for i in range(len(fps)):
        for j in range(i + 1, len(fps)):
            id1, f1 = fps[i]
            id2, f2 = fps[j]
            jac = len(f1 & f2) / max(1, len(f1 | f2))
            if jac > max_sim:
                max_sim = jac
            if jac >= 0.90:
                sim_pairs.append((id1, id2, round(jac, 2)))

    out_w = repo_root / args.out_witnesses
    out_w.parent.mkdir(parents=True, exist_ok=True)
    out_w.write_text(json.dumps(results, indent=2), encoding="utf-8")

    # Write concise admission report
    lines = [
        "# Alpha 30-Level Content Admission Report (PT-05A)",
        "",
        f"- **Levels evaluated:** {len(results)}",
        f"- **Solved:** {sum(1 for r in results if r['status'] == 'SOLVED')}/{len(results)}",
        f"- **Max structural Jaccard similarity:** {max_sim:.2f} (flagged >=0.90 pairs: {sim_pairs})",
        "",
        "| ID | Name | Board | Pieces (Shapes) | Occ | Init Exits | Mechanics | Steps (Non-Exit) | Optimality |",
        "|---|---|---|---|---:|---:|---|---|---|",
    ]
    for r in results:
        lines.append(
            f"| `{r['id']}` | {r['name']} | {r['board']} (w={r['walls']}) | {r['pieces']} ({r['shape_diversity']}) | {r['occupancy']:.2f} | {r['init_exits']} | {', '.join(r['mechanics']) or 'base'} | {r['verified_solution_steps']} ({r['non_exit_moves']}) | {r['optimality_status']} |"
        )
    out_r = repo_root / args.out_report
    out_r.parent.mkdir(parents=True, exist_ok=True)
    out_r.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return 0 if all(r["status"] == "SOLVED" for r in results) else 1


if __name__ == "__main__":
    raise SystemExit(main())
