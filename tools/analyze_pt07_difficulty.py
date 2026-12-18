#!/usr/bin/env python3
"""PT-07: Compute comparative difficulty metrics for Levels 31-33 vs Alpha-30 baseline."""
from __future__ import annotations
import json
from pathlib import Path
from analyze_alpha30_difficulty import _make_engine
from level_factory import level_fingerprint


def analyze_level(defn: dict, witness_entry: dict) -> dict:
    cols, rows = defn["board"]["cols"], defn["board"]["rows"]
    walls = len(defn["board"].get("walls", []))
    voids = len(defn["board"].get("voids", []))
    playable = cols * rows - walls - voids
    occ_cells = sum(len(p["cells"]) for p in defn["pieces"])
    occupancy = occ_cells / max(1, playable)
    free_cells = playable - occ_cells

    witness = [tuple(a) for a in witness_entry["witness"]]
    non_exit = sum(1 for a in witness if a[0] == "move")
    start, legal_actions, apply_action, can_still_win = _make_engine(defn)

    cur = start
    branch_counts = []
    decision_pts = 0
    dead_checks = 0
    dead_hits = 0
    sample_steps = {0, len(witness) // 3, (2 * len(witness)) // 3}

    for step_idx, act in enumerate(witness):
        acts = legal_actions(cur)
        branch_counts.append(len(acts))
        active_pids = {a[1] for a in acts}
        exits_avail = [a for a in acts if a[0] == "exit"]
        if len(active_pids) >= 2 or len(exits_avail) >= 2:
            decision_pts += 1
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
                if not can_still_win(apply_action(cur, alt), max_states=350):
                    dead_hits += 1
        cur = apply_action(cur, act)

    avg_branch = sum(branch_counts) / max(1, len(branch_counts))
    dead_rate = (dead_hits / dead_checks) if dead_checks > 0 else 0.0
    fp = level_fingerprint(defn)
    mechs = sorted([t.split(":")[1] for t in fp if t.startswith("mech:")])

    # Transparent cognitive complexity formula:
    # C = non_exit_moves + 1.5*mechanics_count + 4.0*occupancy + 3.0*dead_end_rate + 0.3*decision_pts
    cog = non_exit + 1.5 * len(mechs) + 4.0 * occupancy + 3.0 * dead_rate + 0.3 * decision_pts

    return {
        "id": defn["id"],
        "name": defn["name"],
        "board": f"{cols}x{rows}",
        "playable_cells": playable,
        "voids": voids,
        "walls": walls,
        "pieces": len(defn["pieces"]),
        "occupancy": round(occupancy, 2),
        "free_cells": free_cells,
        "mechanics": mechs,
        "steps": len(witness),
        "non_exit": non_exit,
        "avg_branch": round(avg_branch, 1),
        "decision_pts": decision_pts,
        "dead_end_rate": round(dead_rate, 2),
        "cognitive_complexity": round(cog, 2),
        "fp": fp,
    }


def main() -> int:
    repo = Path(__file__).resolve().parent.parent
    w_pt07 = {w["id"]: w for w in json.loads((repo / "data/witnesses_pt07.json").read_text(encoding="utf-8"))}
    a30_data = json.loads((repo / "data/alpha30_difficulty_analysis.json").read_text(encoding="utf-8"))["levels"]
    a21_30 = [r for r in a30_data if int(r["id"][1:]) >= 21]

    pt07_rows = []
    for lid in ("a31", "a32", "a33"):
        defn = json.loads((repo / f"levels_v2/pt07/{lid}.json").read_text(encoding="utf-8"))
        pt07_rows.append(analyze_level(defn, w_pt07[lid]))

    # Pairwise Jaccard among a31-a33
    sims = []
    for i in range(len(pt07_rows)):
        for j in range(i + 1, len(pt07_rows)):
            f1, f2 = pt07_rows[i]["fp"], pt07_rows[j]["fp"]
            sims.append((pt07_rows[i]["id"], pt07_rows[j]["id"], round(len(f1 & f2) / max(1, len(f1 | f2)), 2)))

    avg_a30_occ = sum(r["occupancy"] for r in a30_data) / len(a30_data)
    avg_a21_occ = sum(r["occupancy"] for r in a21_30) / len(a21_30)
    avg_a30_dead = sum(r["dead_end_rate"] for r in a30_data) / len(a30_data)
    print(f"Alpha-30 avg occ={avg_a30_occ:.2f}, a21-30 avg occ={avg_a21_occ:.2f}, Alpha-30 avg dead={avg_a30_dead:.2f}")
    print(f"PT-07 pairwise Jaccard similarities: {sims}")
    for r in pt07_rows:
        print(f"{r['id']} ({r['name']}) | playable={r['playable_cells']} (voids={r['voids']}) | occ={r['occupancy']:.2f} | free={r['free_cells']} | steps={r['steps']} (ne={r['non_exit']}) | br={r['avg_branch']} | dp={r['decision_pts']} | dead={r['dead_end_rate']:.2f} | cog={r['cognitive_complexity']}")
        del r["fp"]
    (repo / "data/pt07_difficulty_analysis.json").write_text(json.dumps({"levels": pt07_rows, "pairwise_similarity": sims}, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
