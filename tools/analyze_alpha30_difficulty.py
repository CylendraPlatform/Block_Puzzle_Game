#!/usr/bin/env python3
"""WP-B3: Alpha-30 Difficulty & Gameplay Quality Analyzer.
Computes verified solution length, branching factor, decision points,
dead-end/recovery rate, mechanic interactions, move-budget fairness,
and pairwise structural similarity for levels a01..a30.
"""
from __future__ import annotations
import json
from math import lcm
from pathlib import Path
from typing import Dict, List, Set, Tuple

from level_factory import level_fingerprint, solve_bounded

CHALLENGE_CFGS = {
    "a10": {"time_limit_sec": 90, "move_budget": 0, "hard_fail": False},
    "a19": {"time_limit_sec": 0, "move_budget": 14, "hard_fail": False},
    "a20": {"time_limit_sec": 120, "move_budget": 0, "hard_fail": False},
    "a30": {"time_limit_sec": 150, "move_budget": 42, "hard_fail": False},
}


def _make_engine(defn: dict):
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

    def can_still_win(st, max_states=1500):
        # Quick bounded check from intermediate state
        from collections import deque
        def is_won(s):
            return all((not active) or (not pieces_meta[pid].get("required", True)) for pid, _, _, active, _ in s[0])
        if is_won(st):
            return True
        seen = {st}
        q = deque([st])
        exp = 0
        while q and exp < max_states:
            cur = q.popleft()
            exp += 1
            for a in legal_actions(cur):
                nxt = apply_action(cur, a)
                if is_won(nxt):
                    return True
                if nxt not in seen:
                    seen.add(nxt)
                    q.append(nxt)
        return False

    return start, legal_actions, apply_action, can_still_win


def classify_tier(idx: int, steps: int, non_exit: int, mechs: List[str], branch: float) -> str:
    if steps <= 6 and not mechs:
        return "Introductory"
    if steps <= 11 and len(mechs) <= 1:
        return "Developing"
    if steps >= 18 or len(mechs) >= 3 or "color_schedule" in mechs:
        return "Advanced"
    return "Challenging"


def main() -> int:
    repo_root = Path(__file__).resolve().parent.parent
    witnesses = {w["id"]: w for w in json.loads((repo_root / "data/witnesses_alpha30.json").read_text(encoding="utf-8"))}
    fps: List[Tuple[str, Set[str]]] = []
    rows = []

    for i in range(1, 31):
        lid = f"a{i:02d}"
        defn = json.loads((repo_root / f"levels_v2/alpha30/{lid}.json").read_text(encoding="utf-8"))
        w_entry = witnesses[lid]
        witness = [tuple(a) for a in w_entry["witness"]]

        start, legal_actions, apply_action, can_still_win = _make_engine(defn)
        cur = start
        branch_counts = []
        decision_pts = 0
        dead_checks = 0
        dead_hits = 0

        for step_idx, act in enumerate(witness):
            acts = legal_actions(cur)
            branch_counts.append(len(acts))
            active_pids = {a[1] for a in acts}
            exits_avail = [a for a in acts if a[0] == "exit"]
            if len(active_pids) >= 2 or len(exits_avail) >= 2:
                decision_pts += 1

            # Sample up to 2 alternative actions on 3 representative steps (start, 1/3, 2/3)
            sample_steps = {0, len(witness) // 3, (2 * len(witness)) // 3}
            alts = [a for a in acts if a != act]
            if step_idx in sample_steps and alts:
                seen_p = set()
                picked = []
                for a in alts:
                    if a[1] not in seen_p:
                        seen_p.add(a[1])
                        picked.append(a)
                    if len(picked) >= 2:
                        break
                for alt in picked:
                    dead_checks += 1
                    nxt_alt = apply_action(cur, alt)
                    if not can_still_win(nxt_alt, max_states=350):
                        dead_hits += 1

            cur = apply_action(cur, act)

        fp = level_fingerprint(defn)
        fps.append((lid, fp))
        mechs = w_entry["mechanics"]
        avg_branch = sum(branch_counts) / max(1, len(branch_counts))
        dead_rate = (dead_hits / dead_checks) if dead_checks > 0 else 0.0
        tier = classify_tier(i, w_entry["verified_solution_steps"], w_entry["non_exit_moves"], mechs, avg_branch)
        ch = CHALLENGE_CFGS.get(lid, {})
        mb = ch.get("move_budget", 0)
        mb_margin = (mb - w_entry["verified_solution_steps"]) if mb > 0 else None

        rows.append({
            "id": lid,
            "name": w_entry["name"],
            "board": w_entry["board"],
            "pieces": w_entry["pieces"],
            "occupancy": w_entry["occupancy"],
            "mechanics": mechs,
            "steps": w_entry["verified_solution_steps"],
            "non_exit": w_entry["non_exit_moves"],
            "optimality": w_entry["optimality_status"],
            "init_exits": w_entry["init_exits"],
            "avg_branch": round(avg_branch, 1),
            "decision_pts": decision_pts,
            "dead_end_rate": round(dead_rate, 2),
            "move_budget": mb,
            "mb_margin": mb_margin,
            "time_limit": ch.get("time_limit_sec", 0),
            "tier": tier,
        })

    # Similarity pairs >= 0.75
    sim_pairs = []
    for a in range(len(fps)):
        for b in range(a + 1, len(fps)):
            id1, f1 = fps[a]
            id2, f2 = fps[b]
            jac = len(f1 & f2) / max(1, len(f1 | f2))
            if jac >= 0.75:
                sim_pairs.append((id1, id2, round(jac, 2)))

    out = {"levels": rows, "similar_pairs_ge_075": sim_pairs}
    (repo_root / "data/alpha30_difficulty_analysis.json").write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8")
    print(f"Analyzed {len(rows)} levels; similar_pairs(>=0.75)={sim_pairs}")
    for r in rows:
        print(f"{r['id']} | {r['tier']:11s} | steps={r['steps']:2d} (ne={r['non_exit']:2d}) | br={r['avg_branch']:4.1f} | dp={r['decision_pts']:2d} | dead={r['dead_end_rate']:.2f} | mechs={','.join(r['mechanics']) or 'base'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
