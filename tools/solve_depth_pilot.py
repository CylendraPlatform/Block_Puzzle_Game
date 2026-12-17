#!/usr/bin/env python3
"""Fast Python BFS/Best-First witness finder for PT-04D Depth Pilot levels.
Mirrors PuzzleEngine v2 slide, exit, unlock_when, counter, remove_blocker, and reveal_piece.
"""
from __future__ import annotations
import heapq, json, time
from pathlib import Path
from typing import Dict, List, Tuple


def load_level(path: str) -> dict:
    root = Path(__file__).resolve().parent.parent
    return json.loads((root / path).read_text(encoding="utf-8"))


def solve_level(defn: dict, max_states: int = 250000) -> dict:
    t0 = time.perf_counter()
    cols, rows = defn["board"]["cols"], defn["board"]["rows"]
    walls = {tuple(w) for w in defn["board"].get("walls", [])}

    pieces_meta = {p["id"]: p for p in defn["pieces"]}
    gates_meta = {g["id"]: g for g in defn["gates"]}
    triggers = defn.get("triggers", [])

    # State representation:
    # positions: tuple of (pid, x, y, active, revealed)
    # gates: tuple of (gid, mode, counter)
    # blockers: tuple of (bid, active)
    p_ids = [p["id"] for p in defn["pieces"]]
    g_ids = [g["id"] for g in defn["gates"]]
    b_ids = [b["id"] for b in defn.get("blockers", [])]
    b_cells = {b["id"]: tuple(b["cell"]) for b in defn.get("blockers", [])}

    init_p = tuple((p["id"], p["pos"][0], p["pos"][1], True, p.get("reveal", "visible") != "hidden") for p in defn["pieces"])
    init_g = []
    for g in defn["gates"]:
        rem = g.get("counter", {}).get("remaining", -1)
        mode = "OPEN"
        if g.get("initial_state", "open") == "locked":
            mode = "OPEN" if ("counter" in g and rem == 0) else "LOCKED"
        init_g.append((g["id"], mode, rem))
    init_g = tuple(init_g)
    init_b = tuple((b["id"], True) for b in defn.get("blockers", []))

    start = (init_p, init_g, init_b)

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
        p_map = {p[0]: p for p in st[0]}
        g_map = {g[0]: g for g in st[1]}
        for pid, x, y, act, rev in st[0]:
            if not act or not rev:
                continue
            occ = occupied_map(st, pid)
            cells = pieces_meta[pid]["cells"]
            col = pieces_meta[pid]["color"]
            # Check exits first
            for gid in g_ids:
                gm = gates_meta[gid]
                _, gmode, _ = g_map[gid]
                if gmode != "OPEN" or col not in gm["accept"]:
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
            # Moves
            for dname, dx, dy in (("left", -1, 0), ("right", 1, 0), ("up", 0, -1), ("down", 0, 1)):
                step = 1
                while True:
                    nx, ny = x + dx * step, y + dy * step
                    ok = True
                    for cx, cy in cells:
                        tx, ty = nx + cx, ny + cy
                        if tx < 0 or tx >= cols or ty < 0 or ty >= rows or (tx, ty) in occ:
                            ok = False
                            break
                    if not ok:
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
            _, pid, _, nx, ny = act
            p_list[p_idx[pid]][1] = nx
            p_list[p_idx[pid]][2] = ny
        else:
            _, pid, _ = act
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
                        bi = b_idx[eff["blocker_id"]]
                        b_list[bi][1] = False
                    elif et == "reveal_piece":
                        pi = p_idx[eff["piece_id"]]
                        p_list[pi][4] = True
            for gi, g in enumerate(g_list):
                gm = gates_meta[g[0]]
                uw = gm.get("unlock_when")
                if uw and uw.get("type") == "piece_exited" and uw.get("piece_id") == pid:
                    g[1] = "OPEN"
        return (tuple(tuple(x) for x in p_list), tuple(tuple(x) for x in g_list), tuple(tuple(x) for x in b_list))

    def heuristic(st):
        rem_pieces = sum(1 for _, _, _, act, _ in st[0] if act)
        locked_gates = sum(1 for _, m, _ in st[1] if m != "OPEN")
        active_blk = sum(1 for _, act in st[2] if act)
        return rem_pieces * 2 + locked_gates * 2 + active_blk

    # Greedy best-first / weighted A* (w=3) for fast deep witness discovery
    pq = []
    counter = 0
    heapq.heappush(pq, (heuristic(start), 0, counter, start))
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
                "id": defn["id"],
                "status": "SOLVED",
                "explored": explored,
                "length": len(chain),
                "non_exit": sum(1 for a in chain if a[0] == "move"),
                "ms": int((time.perf_counter() - t0) * 1000),
                "witness": chain,
            }
        for act in legal_actions(cur):
            nxt = apply_action(cur, act)
            if nxt not in parent:
                parent[nxt] = (cur, act)
                counter += 1
                ng = g_cost + 1
                heapq.heappush(pq, (ng + 3 * heuristic(nxt), ng, counter, nxt))
    return {"id": defn["id"], "status": "UNKNOWN", "explored": explored, "ms": int((time.perf_counter() - t0) * 1000)}


if __name__ == "__main__":
    out = []
    for p in ["levels_v2/depth_pilot/dp_01.json", "levels_v2/depth_pilot/dp_02.json", "levels_v2/depth_pilot/dp_03.json"]:
        out.append(solve_level(load_level(p)))
    print(json.dumps(out, indent=2))
