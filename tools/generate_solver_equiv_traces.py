#!/usr/bin/env python3
"""Deterministic Python solver-vs-PuzzleEngine trace generator (WP-B1 / PT-06-A-RV1).
Uses repo-relative paths only. Generates step-by-step state snapshots and sorted
canonical legal_actions for a25, a28, and test/fixtures/rv1_cyc3_equiv.json.
"""
from __future__ import annotations
import argparse
import hashlib
import json
from math import lcm
from pathlib import Path
from typing import Dict, List, Tuple

from level_factory import solve_bounded


def _action_canonical(act: Tuple) -> str:
    if act[0] == "move":
        return f"move {act[1]} {act[2]} {act[3]},{act[4]}"
    return f"exit {act[1]} {act[2]}"


def _build_trace(defn: dict) -> dict:
    cols, rows = defn["board"]["cols"], defn["board"]["rows"]
    walls = {tuple(w) for w in defn["board"].get("walls", [])}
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
    state = (init_p, tuple(init_g), tuple((b["id"], True) for b in defn.get("blockers", [])), 0)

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

    def snapshot(st):
        acts = sorted(_action_canonical(a) for a in legal_actions(st))
        pieces_out = {
            pid: {"pos": [x, y], "active": act, "revealed": rev}
            for pid, x, y, act, rev in st[0]
        }
        gates_out = {}
        for gid, mode, rem in st[1]:
            g_entry = {"mode": mode, "counter_remaining": rem}
            sched = gates_meta[gid].get("color_schedule")
            if sched:
                g_entry["scheduled_color"] = sched[st[3] % len(sched)]
            gates_out[gid] = g_entry
        blockers_out = {bid: act for bid, act in st[2]}
        return {
            "legal_count": len(acts),
            "legal_actions": acts,
            "pieces": pieces_out,
            "gates": gates_out,
            "blockers": blockers_out,
        }

    res = solve_bounded(defn, weight=0.0, max_states=5000)
    if res["status"] != "SOLVED":
        res15 = solve_bounded(defn, weight=1.5, max_states=15000)
        res30 = solve_bounded(defn, weight=3.0, max_states=40000)
        res = res15 if (res15["status"] == "SOLVED" and (res30["status"] != "SOLVED" or len(res15["witness"]) <= len(res30["witness"]))) else res30
    assert res["status"] == "SOLVED", f"Failed to solve {defn['id']}"

    init_snap = snapshot(state)
    steps_out = []
    for act in res["witness"]:
        state = apply_action(state, act)
        steps_out.append({
            "action": list(act),
            "expected": snapshot(state),
        })

    return {
        "id": defn["id"],
        "definition": defn,
        "initial": init_snap,
        "steps": steps_out,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default="test/fixtures/pt06a_rv1_equiv_traces.json")
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent
    inputs = [
        repo_root / "levels_v2/alpha30/a25.json",
        repo_root / "levels_v2/alpha30/a28.json",
        repo_root / "test/fixtures/rv1_cyc3_equiv.json",
    ]
    traces = [_build_trace(json.loads(p.read_text(encoding="utf-8"))) for p in inputs]
    out_path = repo_root / args.out
    out_path.parent.mkdir(parents=True, exist_ok=True)
    payload = json.dumps(traces, indent=2) + "\n"
    out_path.write_text(payload, encoding="utf-8")
    digest = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    print(f"Wrote {len(traces)} traces to {args.out} (sha256={digest})")
    for t in traces:
        print(f"  {t['id']}: steps={len(t['steps'])}, init_legal={t['initial']['legal_count']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
