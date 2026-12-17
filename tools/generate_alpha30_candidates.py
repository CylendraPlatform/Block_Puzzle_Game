#!/usr/bin/env python3
"""Authors the 30-level Alpha candidate set (a01..a30) into levels_v2/alpha30/."""
import json
from pathlib import Path


def L(lid, name, cols, rows, walls, pieces, gates, blockers=None, triggers=None, par=8, prompt=""):
    d = {
        "schema_version": 2,
        "id": lid,
        "name": name,
        "board": {"cols": cols, "rows": rows, "walls": walls},
        "pieces": pieces,
        "gates": gates,
        "goals": {"all_required_pieces_exited": True},
        "authored_metrics": {"par": par, "prompt": prompt},
    }
    if blockers:
        d["blockers"] = blockers
    if triggers:
        d["triggers"] = triggers
    return d


def P(pid, color, cells, pos, reveal="visible"):
    return {"id": pid, "color": color, "cells": cells, "pos": pos, "required": True, "reveal": reveal}


def G(gid, side, lo, hi, accept, state="open", counter=None, unlock_when=None):
    g = {"id": gid, "side": side, "lo": lo, "hi": hi, "accept": accept, "initial_state": state}
    if counter is not None:
        g["counter"] = {"remaining": counter}
    if unlock_when is not None:
        g["unlock_when"] = unlock_when
    return g


DOT = [[0, 0]]
H2 = [[0, 0], [1, 0]]
V2 = [[0, 0], [0, 1]]
SQ = [[0, 0], [1, 0], [0, 1], [1, 1]]
L3 = [[0, 0], [1, 0], [0, 1]]
J3 = [[0, 0], [0, 1], [1, 1]]


def build_all():
    levels = [
        # --- BATCH A: 1..10 (World 1: Sunlit Workshop) ---
        L("a01", "First Slide", 5, 5, [],
          [P("r1", "red", V2, [1, 0]), P("b1", "blue", H2, [0, 3])],
          [G("gr", "right", 2, 3, ["red"]), G("gb", "bottom", 2, 3, ["blue"])], par=4,
          prompt="Slide blocks to their matching gates."),
        L("a02", "Two-Way Lane", 5, 5, [],
          [P("r1", "red", L3, [0, 0]), P("b1", "blue", V2, [2, 0]), P("g1", "green", DOT, [2, 3])],
          [G("gr", "right", 0, 1, ["red"]), G("gb", "bottom", 0, 1, ["blue"]), G("gg", "left", 3, 4, ["green"])], par=6,
          prompt="Clear the center lane so each shape can pass."),
        L("a03", "Pillar Bend", 5, 5, [[2, 2]],
          [P("r1", "red", H2, [0, 1]), P("b1", "blue", V2, [2, 0]), P("g1", "green", J3, [0, 3]), P("y1", "yellow", DOT, [4, 2])],
          [G("gr", "right", 3, 4, ["red"]), G("gb", "left", 0, 1, ["blue"]), G("gg", "top", 3, 4, ["green"]), G("gy", "bottom", 0, 1, ["yellow"])], par=8,
          prompt="Route around the center pillar."),
        L("a04", "Corner Swap", 5, 5, [[1, 1], [3, 3]],
          [P("r1", "red", V2, [0, 0]), P("b1", "blue", H2, [2, 0]), P("g1", "green", DOT, [2, 2]), P("y1", "yellow", H2, [0, 4])],
          [G("gr", "right", 0, 1, ["red"]), G("gb", "bottom", 0, 1, ["blue"]), G("gg", "top", 0, 1, ["green"]), G("gy", "right", 2, 2, ["yellow"])], par=9,
          prompt="Trade corners around two diagonal pillars."),
        L("a05", "Boxed In", 6, 6, [[2, 3]],
          [P("r1", "red", SQ, [0, 0]), P("b1", "blue", V2, [2, 0]), P("g1", "green", H2, [3, 0]), P("y1", "yellow", L3, [4, 2]), P("p1", "purple", DOT, [1, 4])],
          [G("gr", "right", 4, 5, ["red"]), G("gb", "bottom", 0, 1, ["blue"]), G("gg", "left", 0, 1, ["green"]), G("gy", "top", 0, 1, ["yellow"]), G("gp", "right", 0, 1, ["purple"])], par=11,
          prompt="Free the 2x2 square by shifting the outer pieces."),
        L("a06", "Twin Doors", 5, 5, [[2, 0]],
          [P("r1", "red", H2, [0, 2]), P("b1", "blue", V2, [2, 1]), P("g1", "green", DOT, [0, 0]), P("y1", "yellow", DOT, [4, 4])],
          [G("gr", "right", 2, 2, ["red"]), G("gb", "bottom", 2, 2, ["blue"]), G("gg", "bottom", 0, 0, ["green"]), G("gy", "top", 4, 4, ["yellow"])], par=6,
          prompt="A quick breather: line up the twin doors."),
        L("a07", "Zigzag Bench", 6, 6, [[1, 2], [4, 3]],
          [P("r1", "red", L3, [0, 0]), P("b1", "blue", H2, [2, 0]), P("g1", "green", V2, [5, 0]), P("y1", "yellow", DOT, [2, 2]), P("p1", "purple", H2, [0, 5]), P("r2", "red", DOT, [5, 5])],
          [G("gr", "right", 1, 2, ["red"]), G("gb", "bottom", 0, 1, ["blue"]), G("gg", "left", 0, 1, ["green"]), G("gy", "top", 3, 4, ["yellow"]), G("gp", "right", 4, 5, ["purple"])], par=12,
          prompt="Thread pieces through the zigzag corridor."),
        L("a08", "Cross-Traffic", 6, 6, [[2, 2]],
          [P("r1", "red", H2, [0, 1]), P("b1", "blue", V2, [3, 0]), P("g1", "green", J3, [0, 3]), P("y1", "yellow", SQ, [4, 4]), P("p1", "purple", DOT, [1, 0]), P("b2", "blue", DOT, [3, 4])],
          [G("gr", "right", 3, 4, ["red"]), G("gb", "left", 0, 1, ["blue"]), G("gg", "top", 4, 5, ["green"]), G("gy", "left", 4, 5, ["yellow"]), G("gp", "bottom", 2, 3, ["purple"])], par=13,
          prompt="Coordinate vertical and horizontal traffic."),
        L("a09", "Tight Corner", 6, 6, [[1, 1], [4, 4]],
          [P("r1", "red", SQ, [2, 0]), P("b1", "blue", L3, [0, 2]), P("g1", "green", H2, [4, 0]), P("y1", "yellow", V2, [5, 2]), P("p1", "purple", DOT, [2, 3]), P("r2", "red", DOT, [0, 5]), P("g2", "green", H2, [2, 5])],
          [G("gr", "bottom", 0, 1, ["red"]), G("gb", "right", 2, 3, ["blue"]), G("gg", "left", 0, 1, ["green"]), G("gy", "top", 0, 1, ["yellow"]), G("gp", "right", 0, 1, ["purple"])], par=15,
          prompt="Rotate pieces around the tight corner pillars."),
        L("a10", "Workshop Master", 6, 6, [[2, 2], [3, 3]],
          [P("r1", "red", L3, [0, 0]), P("b1", "blue", V2, [2, 0]), P("g1", "green", H2, [3, 0]), P("r2", "red", SQ, [4, 1]), P("b2", "blue", DOT, [1, 2]), P("g2", "green", J3, [0, 4]), P("r3", "red", H2, [3, 5])],
          [G("gr", "right", 3, 4, ["red"]), G("gb", "bottom", 0, 1, ["blue"]), G("gg", "top", 4, 5, ["green"])], par=18,
          prompt="World 1 finale: untangle every block in the yard."),

        # --- BATCH B: 11..20 (World 2: Coastal Harbor) ---
        L("a11", "Harbor Latch", 6, 6, [[2, 1]],
          [P("r1", "red", H2, [0, 3]), P("b1", "blue", V2, [3, 2]), P("g1", "green", DOT, [0, 0]), P("y1", "yellow", H2, [4, 0]), P("p1", "purple", DOT, [2, 5]), P("b2", "blue", DOT, [5, 5])],
          [G("gr", "left", 3, 3, ["red"]), G("gb", "right", 2, 3, ["blue"], "locked", unlock_when={"type": "piece_exited", "piece_id": "r1"}), G("gg", "bottom", 0, 1, ["green"]), G("gy", "left", 0, 1, ["yellow"]), G("gp", "top", 2, 3, ["purple"])], par=12,
          prompt="Send the red barge out to unlatch the blue gate."),
        L("a12", "Double Latch", 6, 6, [[1, 2], [4, 2]],
          [P("r1", "red", V2, [0, 0]), P("b1", "blue", H2, [2, 0]), P("g1", "green", L3, [4, 3]), P("y1", "yellow", DOT, [2, 3]), P("p1", "purple", H2, [0, 5]), P("r2", "red", DOT, [5, 0]), P("b2", "blue", DOT, [3, 5])],
          [G("gr", "bottom", 0, 1, ["red"]), G("gb", "left", 0, 1, ["blue"], "locked", unlock_when={"type": "piece_exited", "piece_id": "r1"}), G("gg", "top", 3, 4, ["green"], "locked", unlock_when={"type": "piece_exited", "piece_id": "b1"}), G("gy", "right", 4, 5, ["yellow"]), G("gp", "right", 0, 1, ["purple"])], par=14,
          prompt="Unlock the harbor gates in sequence."),
        L("a13", "Tide Counter", 6, 6, [[3, 2]],
          [P("b1", "blue", DOT, [1, 0]), P("b2", "blue", DOT, [1, 1]), P("g1", "green", H2, [2, 4]), P("r1", "red", V2, [0, 2]), P("y1", "yellow", H2, [4, 0]), P("p1", "purple", DOT, [5, 3]), P("r2", "red", DOT, [0, 5])],
          [G("gb", "left", 0, 1, ["blue"]), G("gg", "bottom", 2, 3, ["green"], "locked", counter=2), G("gr", "top", 0, 1, ["red"]), G("gy", "right", 0, 1, ["yellow"]), G("gp", "left", 4, 5, ["purple"])],
          triggers=[{"id": "t1", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "decrement_counter", "gate_id": "gg"}}, {"id": "t2", "when": {"event": "piece_exited", "piece_id": "b2"}, "effect": {"type": "decrement_counter", "gate_id": "gg"}}],
          par=15, prompt="Clear both blue buoys to drop the tide gate."),
        L("a14", "Breakwater", 7, 7, [[3, 1], [3, 4]],
          [P("r1", "red", H2, [0, 0]), P("r2", "red", DOT, [2, 2]), P("b1", "blue", V2, [0, 2]), P("g1", "green", L3, [4, 0]), P("y1", "yellow", SQ, [5, 2]), P("p1", "purple", H2, [1, 5]), P("b2", "blue", DOT, [4, 5]), P("g2", "green", DOT, [6, 6])],
          [G("gr", "left", 4, 5, ["red"]), G("gb", "top", 0, 1, ["blue"], "locked", counter=2), G("gg", "right", 0, 1, ["green"]), G("gy", "bottom", 5, 6, ["yellow"], "locked", unlock_when={"type": "piece_exited", "piece_id": "g1"}), G("gp", "right", 4, 5, ["purple"])],
          triggers=[{"id": "t1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}, {"id": "t2", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}],
          par=19, prompt="Coordinate the breakwater locks and counter gate."),
        L("a15", "Driftwood Pier", 6, 6, [[1, 3]],
          [P("r1", "red", DOT, [1, 0]), P("y1", "yellow", V2, [3, 1]), P("b1", "blue", H2, [0, 1]), P("g1", "green", L3, [4, 0]), P("p1", "purple", DOT, [0, 5]), P("b2", "blue", H2, [4, 5]), P("r2", "red", DOT, [2, 4])],
          [G("gr", "left", 0, 0, ["red"]), G("gy", "bottom", 3, 3, ["yellow"]), G("gb", "top", 0, 1, ["blue"]), G("gg", "right", 0, 1, ["green"]), G("gp", "bottom", 0, 1, ["purple"])],
          blockers=[{"id": "blk1", "cell": [3, 4]}],
          triggers=[{"id": "tb1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}}],
          par=14, prompt="Clear the red skiff to remove the driftwood blocker."),
        L("a16", "Twin Reefs", 7, 7, [[2, 2], [4, 4]],
          [P("r1", "red", H2, [0, 0]), P("b1", "blue", V2, [6, 0]), P("g1", "green", DOT, [3, 1]), P("y1", "yellow", H2, [0, 3]), P("p1", "purple", SQ, [1, 4]), P("r2", "red", DOT, [5, 2]), P("b2", "blue", H2, [4, 6]), P("g2", "green", DOT, [0, 6]), P("y2", "yellow", DOT, [6, 5])],
          [G("gr", "left", 0, 1, ["red"]), G("gb", "right", 0, 1, ["blue"]), G("gg", "top", 3, 4, ["green"]), G("gy", "bottom", 0, 1, ["yellow"]), G("gp", "right", 4, 5, ["purple"])],
          blockers=[{"id": "blk1", "cell": [3, 3]}, {"id": "blk2", "cell": [5, 4]}],
          triggers=[{"id": "tb1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}}, {"id": "tb2", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk2"}}],
          par=20, prompt="Haul away both reef blockers to open the channel."),
        L("a17", "Foggy Hold", 6, 6, [[1, 1]],
          [P("b1", "blue", DOT, [0, 2]), P("r1", "red", H2, [2, 0]), P("g1", "green", DOT, [3, 3], "hidden"), P("y1", "yellow", V2, [5, 1]), P("p1", "purple", H2, [0, 5]), P("b2", "blue", DOT, [4, 5]), P("r2", "red", DOT, [2, 2])],
          [G("gb", "top", 0, 0, ["blue"]), G("gr", "right", 0, 1, ["red"]), G("gg", "bottom", 3, 3, ["green"]), G("gy", "left", 2, 3, ["yellow"]), G("gp", "right", 4, 5, ["purple"])],
          blockers=[{"id": "blk1", "cell": [3, 4]}],
          triggers=[{"id": "tr1", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "reveal_piece", "piece_id": "g1"}}, {"id": "tb1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}}],
          par=15, prompt="Reveal the hidden crate in the fog and clear its lane."),
        L("a18", "Cargo Vault", 7, 7, [[2, 3], [4, 2]],
          [P("r1", "red", H2, [0, 0]), P("r2", "red", DOT, [3, 0]), P("b1", "blue", V2, [0, 2]), P("g1", "green", L3, [5, 0]), P("y1", "yellow", H2, [1, 5]), P("p1", "purple", DOT, [6, 6], "hidden"), P("b2", "blue", DOT, [3, 4]), P("g2", "green", DOT, [5, 4]), P("r3", "red", DOT, [0, 6])],
          [G("gr", "left", 0, 1, ["red"]), G("gb", "top", 0, 1, ["blue"], "locked", counter=2), G("gg", "right", 0, 1, ["green"]), G("gy", "bottom", 1, 2, ["yellow"]), G("gp", "bottom", 6, 6, ["purple"], "locked", unlock_when={"type": "piece_exited", "piece_id": "g1"})],
          triggers=[{"id": "tc1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}, {"id": "tc2", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}, {"id": "trv", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "reveal_piece", "piece_id": "p1"}}],
          par=21, prompt="Open the cargo vault counter and reveal the hidden core."),
        L("a19", "Calm Mooring", 6, 6, [[2, 2]],
          [P("r1", "red", H2, [0, 0]), P("b1", "blue", V2, [5, 0]), P("g1", "green", DOT, [0, 4]), P("y1", "yellow", H2, [3, 5]), P("p1", "purple", DOT, [3, 1]), P("b2", "blue", DOT, [1, 3])],
          [G("gr", "top", 0, 1, ["red"]), G("gb", "right", 0, 1, ["blue"], "locked", unlock_when={"type": "piece_exited", "piece_id": "r1"}), G("gg", "left", 4, 5, ["green"]), G("gy", "bottom", 3, 4, ["yellow"]), G("gp", "top", 3, 4, ["purple"])],
          par=10, prompt="A calm recovery puzzle before the harbor finale."),
        L("a20", "Lockkeeper Pier", 7, 7, [[3, 2], [3, 4]],
          [P("red_1", "red", H2, [0, 0]), P("red_2", "red", DOT, [2, 1]), P("blue_v", "blue", V2, [0, 2]), P("green_h", "green", H2, [1, 3]), P("yellow_l", "yellow", L3, [4, 0]), P("blue_sq", "blue", SQ, [5, 2]), P("green_v", "green", V2, [4, 4]), P("yellow_dot", "yellow", DOT, [0, 5]), P("red_h2", "red", H2, [1, 6]), P("purple_core", "purple", DOT, [6, 6], "hidden")],
          [G("red_left", "left", 4, 5, ["red"]), G("blue_top", "top", 0, 1, ["blue"], "locked", counter=2), G("green_right", "right", 0, 1, ["green"]), G("yellow_bottom", "bottom", 4, 5, ["yellow"]), G("purple_bottom", "bottom", 6, 6, ["purple"], "locked", unlock_when={"type": "piece_exited", "piece_id": "yellow_l"})],
          blockers=[{"id": "b_pier", "cell": [5, 6]}],
          triggers=[{"id": "t_r1", "when": {"event": "piece_exited", "piece_id": "red_1"}, "effect": {"type": "decrement_counter", "gate_id": "blue_top"}}, {"id": "t_r2", "when": {"event": "piece_exited", "piece_id": "red_2"}, "effect": {"type": "decrement_counter", "gate_id": "blue_top"}}, {"id": "t_rev", "when": {"event": "piece_exited", "piece_id": "blue_sq"}, "effect": {"type": "reveal_piece", "piece_id": "purple_core"}}, {"id": "t_unb", "when": {"event": "piece_exited", "piece_id": "green_v"}, "effect": {"type": "remove_blocker", "blocker_id": "b_pier"}}],
          par=29, prompt="World 2 finale: master locks, counters, blockers, and fog."),

        # --- BATCH C: 21..30 (World 3: Twilight Observatory) ---
        L("a21", "Meridian Gate", 7, 7, [[1, 1], [5, 1], [3, 4]],
          [P("r1", "red", H2, [2, 0]), P("r2", "red", DOT, [0, 3]), P("b1", "blue", V2, [0, 0]), P("g1", "green", L3, [3, 1]), P("y1", "yellow", H2, [4, 3]), P("p1", "purple", V2, [6, 2]), P("b2", "blue", H2, [1, 5]), P("g2", "green", DOT, [5, 5]), P("r3", "red", DOT, [2, 3]), P("y2", "yellow", DOT, [0, 6])],
          [G("gr", "right", 2, 3, ["red"]), G("gb", "top", 2, 3, ["blue"], "locked", counter=2), G("gg", "left", 2, 3, ["green"]), G("gy", "bottom", 4, 5, ["yellow"]), G("gp", "right", 4, 5, ["purple"])],
          blockers=[{"id": "blk1", "cell": [3, 5]}],
          triggers=[{"id": "tc1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}, {"id": "tc2", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}, {"id": "tb1", "when": {"event": "piece_exited", "piece_id": "p1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}}],
          par=23, prompt="Align the meridian counter and clear the observatory floor."),
        L("a22", "Starlight Vault", 7, 7, [[2, 2], [4, 4]],
          [P("r1", "red", L3, [0, 0]), P("b1", "blue", H2, [3, 0]), P("g1", "green", V2, [6, 0]), P("y1", "yellow", SQ, [0, 3]), P("p1", "purple", DOT, [3, 3], "hidden"), P("r2", "red", H2, [4, 2]), P("b2", "blue", DOT, [2, 5]), P("g2", "green", H2, [4, 6]), P("y2", "yellow", DOT, [6, 4]), P("p2", "purple", DOT, [0, 6])],
          [G("gr", "top", 0, 1, ["red"]), G("gb", "left", 0, 1, ["blue"], "locked", unlock_when={"type": "piece_exited", "piece_id": "r1"}), G("gg", "right", 0, 1, ["green"]), G("gy", "bottom", 0, 1, ["yellow"]), G("gp", "bottom", 3, 3, ["purple"])],
          blockers=[{"id": "blk1", "cell": [3, 5]}],
          triggers=[{"id": "trv", "when": {"event": "piece_exited", "piece_id": "g1"}, "effect": {"type": "reveal_piece", "piece_id": "p1"}}, {"id": "tb1", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}}],
          par=22, prompt="Unlatch the starlight vault to reveal the hidden core."),
        L("a23", "Relay Tower", 7, 7, [[0, 3], [3, 2], [6, 3]],
          [P("r1", "red", H2, [1, 0]), P("r2", "red", DOT, [5, 0]), P("b1", "blue", V2, [0, 1]), P("g1", "green", H2, [2, 1]), P("y1", "yellow", V2, [5, 1]), P("p1", "purple", DOT, [1, 3]), P("b2", "blue", H2, [1, 4]), P("g2", "green", DOT, [4, 4]), P("y2", "yellow", H2, [4, 5]), P("r3", "red", DOT, [0, 6]), P("p2", "purple", H2, [2, 6])],
          [G("gr", "right", 1, 2, ["red"]), G("gb", "top", 2, 3, ["blue"], "locked", counter=2), G("gg", "left", 1, 2, ["green"], "locked", unlock_when={"type": "piece_exited", "piece_id": "b1"}), G("gy", "bottom", 1, 2, ["yellow"]), G("gp", "bottom", 4, 5, ["purple"], "locked", unlock_when={"type": "piece_exited", "piece_id": "y1"})],
          triggers=[{"id": "tc1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}, {"id": "tc2", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}],
          par=25, prompt="Chain the relay unlocks across the tower."),
        L("a24", "Eclipse Corridor", 7, 7, [[0, 0], [6, 0], [0, 6], [6, 6]],
          [P("r1", "red", H2, [1, 0]), P("r2", "red", DOT, [4, 0]), P("b1", "blue", V2, [0, 1]), P("g1", "green", H2, [2, 1]), P("y1", "yellow", V2, [5, 1]), P("p1", "purple", DOT, [1, 3]), P("b2", "blue", H2, [1, 4]), P("g2", "green", DOT, [4, 3]), P("y2", "yellow", H2, [4, 4]), P("r3", "red", DOT, [0, 5]), P("p2", "purple", H2, [2, 6])],
          [G("gr", "right", 2, 3, ["red"]), G("gb", "top", 2, 3, ["blue"], "locked", counter=2), G("gg", "left", 2, 3, ["green"]), G("gy", "bottom", 1, 2, ["yellow"]), G("gp", "bottom", 4, 5, ["purple"])],
          blockers=[{"id": "blk1", "cell": [3, 2]}, {"id": "blk2", "cell": [4, 5]}],
          triggers=[{"id": "tc1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}, {"id": "tc2", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}, {"id": "tb1", "when": {"event": "piece_exited", "piece_id": "p1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}}, {"id": "tb2", "when": {"event": "piece_exited", "piece_id": "y1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk2"}}],
          par=28, prompt="Navigate the walled eclipse corridor."),
        L("a25", "Zenith Terrace", 6, 6, [[1, 1], [4, 4]],
          [P("r1", "red", H2, [2, 0]), P("b1", "blue", V2, [0, 2]), P("g1", "green", DOT, [3, 3], "hidden"), P("y1", "yellow", H2, [4, 1]), P("p1", "purple", DOT, [1, 4]), P("b2", "blue", DOT, [5, 3]), P("r2", "red", DOT, [2, 5])],
          [G("gr", "top", 2, 3, ["red"]), G("gb", "left", 2, 3, ["blue"], "locked", unlock_when={"type": "piece_exited", "piece_id": "r1"}), G("gg", "bottom", 3, 3, ["green"]), G("gy", "right", 0, 1, ["yellow"]), G("gp", "left", 4, 5, ["purple"])],
          triggers=[{"id": "trv", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "reveal_piece", "piece_id": "g1"}}],
          par=13, prompt="A terrace breather before the final climb."),
        L("a26", "Astrolabe Ring", 7, 7, [[1, 2], [5, 2], [1, 4], [5, 4]],
          [P("r1", "red", DOT, [0, 0]), P("r2", "red", DOT, [6, 0]), P("r3", "red", DOT, [3, 1]), P("b1", "blue", H2, [1, 0]), P("g1", "green", V2, [0, 2]), P("y1", "yellow", SQ, [2, 2]), P("p1", "purple", DOT, [3, 5], "hidden"), P("b2", "blue", H2, [4, 0]), P("g2", "green", V2, [6, 2]), P("y2", "yellow", H2, [2, 6]), P("p2", "purple", DOT, [0, 6])],
          [G("gr", "top", 0, 1, ["red"]), G("gb", "right", 2, 3, ["blue"]), G("gg", "left", 2, 3, ["green"]), G("gy", "bottom", 2, 4, ["yellow"], "locked", counter=3), G("gp", "bottom", 0, 1, ["purple"])],
          blockers=[{"id": "blk1", "cell": [3, 4]}],
          triggers=[{"id": "tc1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "decrement_counter", "gate_id": "gy"}}, {"id": "tc2", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "gy"}}, {"id": "tc3", "when": {"event": "piece_exited", "piece_id": "r3"}, "effect": {"type": "decrement_counter", "gate_id": "gy"}}, {"id": "tb1", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}}, {"id": "trv", "when": {"event": "piece_exited", "piece_id": "g1"}, "effect": {"type": "reveal_piece", "piece_id": "p1"}}],
          par=27, prompt="Three red keys open the astrolabe ring."),
        L("a27", "Nebula Lock", 7, 7, [[0, 0], [6, 0], [3, 3], [0, 6], [6, 6]],
          [P("r1", "red", H2, [1, 0]), P("r2", "red", DOT, [4, 0]), P("b1", "blue", V2, [0, 1]), P("g1", "green", L3, [2, 1]), P("y1", "yellow", V2, [5, 1]), P("p1", "purple", DOT, [1, 3]), P("b2", "blue", H2, [1, 4]), P("g2", "green", DOT, [4, 3]), P("y2", "yellow", H2, [4, 4]), P("r3", "red", DOT, [0, 5]), P("p2", "purple", H2, [2, 6]), P("g3", "green", DOT, [5, 5])],
          [G("gr", "right", 2, 3, ["red"]), G("gb", "top", 2, 3, ["blue"], "locked", counter=2), G("gg", "left", 2, 3, ["green"], "locked", unlock_when={"type": "piece_exited", "piece_id": "b1"}), G("gy", "bottom", 1, 2, ["yellow"], "locked", unlock_when={"type": "piece_exited", "piece_id": "g1"}), G("gp", "bottom", 4, 5, ["purple"])],
          blockers=[{"id": "blk1", "cell": [3, 5]}],
          triggers=[{"id": "tc1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}, {"id": "tc2", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "gb"}}, {"id": "tb1", "when": {"event": "piece_exited", "piece_id": "p1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}}],
          par=30, prompt="Disentangle the nebula lock dependencies."),
        L("a28", "Quiet Dome", 7, 7, [[2, 1], [4, 1], [3, 5]],
          [P("r1", "red", H2, [0, 0]), P("b1", "blue", V2, [6, 0]), P("g1", "green", DOT, [3, 3], "hidden"), P("y1", "yellow", SQ, [1, 3]), P("p1", "purple", H2, [4, 3]), P("r2", "red", DOT, [0, 6]), P("b2", "blue", H2, [4, 6]), P("g2", "green", DOT, [3, 0])],
          [G("gr", "left", 0, 1, ["red"]), G("gb", "right", 0, 1, ["blue"]), G("gg", "top", 3, 3, ["green"]), G("gy", "bottom", 1, 2, ["yellow"]), G("gp", "right", 3, 4, ["purple"])],
          blockers=[{"id": "blk1", "cell": [3, 2]}],
          triggers=[{"id": "tb1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk1"}}, {"id": "trv", "when": {"event": "piece_exited", "piece_id": "b1"}, "effect": {"type": "reveal_piece", "piece_id": "g1"}}],
          par=17, prompt="A quiet dome breather before the final two."),
        L("a29", "Grand Bastion", 7, 7, [[0, 0], [6, 0], [3, 3], [0, 6], [6, 6]],
          [P("r1", "red", H2, [1, 0]), P("r2", "red", DOT, [4, 0]), P("b1", "blue", V2, [0, 1]), P("g1", "green", H2, [2, 1]), P("y1", "yellow", V2, [5, 1]), P("p1", "purple", DOT, [1, 2]), P("b2", "blue", H2, [1, 4]), P("g2", "green", DOT, [4, 3]), P("y2", "yellow", H2, [4, 4]), P("r3", "red", DOT, [0, 5]), P("p2", "purple", H2, [2, 6]), P("g_hid", "green", DOT, [5, 5], "hidden")],
          [G("red_right", "right", 2, 3, ["red"]), G("blue_top", "top", 2, 3, ["blue"], "locked", counter=2), G("green_left", "left", 2, 3, ["green"]), G("yellow_bottom", "bottom", 1, 2, ["yellow"], "locked", unlock_when={"type": "piece_exited", "piece_id": "b1"}), G("purple_bottom", "bottom", 4, 5, ["purple"])],
          blockers=[{"id": "blk_1", "cell": [3, 2]}, {"id": "blk_2", "cell": [4, 5]}],
          triggers=[{"id": "tr_r1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "decrement_counter", "gate_id": "blue_top"}}, {"id": "tr_r2", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "blue_top"}}, {"id": "tr_blk1", "when": {"event": "piece_exited", "piece_id": "p1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk_1"}}, {"id": "tr_blk2", "when": {"event": "piece_exited", "piece_id": "y1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk_2"}}, {"id": "tr_rev", "when": {"event": "piece_exited", "piece_id": "b2"}, "effect": {"type": "reveal_piece", "piece_id": "g_hid"}}],
          par=33, prompt="Master the irregular bastion."),
        L("a30", "Observatory Zenith", 7, 7, [[0, 0], [6, 0], [3, 3], [0, 6], [6, 6]],
          [P("r1", "red", H2, [1, 0]), P("r2", "red", DOT, [4, 0]), P("r3", "red", DOT, [0, 5]), P("b1", "blue", V2, [0, 1]), P("b2", "blue", H2, [1, 4]), P("g1", "green", H2, [2, 1]), P("g2", "green", DOT, [4, 3]), P("g_hid", "green", DOT, [5, 5], "hidden"), P("y1", "yellow", V2, [5, 1]), P("y2", "yellow", H2, [4, 4]), P("p1", "purple", DOT, [1, 2]), P("p2", "purple", H2, [2, 6]), P("b3", "blue", DOT, [3, 0])],
          [G("red_right", "right", 2, 3, ["red"]), G("blue_top", "top", 2, 3, ["blue"], "locked", counter=3), G("green_left", "left", 2, 3, ["green"]), G("yellow_bottom", "bottom", 1, 2, ["yellow"], "locked", unlock_when={"type": "piece_exited", "piece_id": "b1"}), G("purple_bottom", "bottom", 4, 5, ["purple"])],
          blockers=[{"id": "blk_1", "cell": [3, 2]}, {"id": "blk_2", "cell": [4, 5]}],
          triggers=[{"id": "tr_r1", "when": {"event": "piece_exited", "piece_id": "r1"}, "effect": {"type": "decrement_counter", "gate_id": "blue_top"}}, {"id": "tr_r2", "when": {"event": "piece_exited", "piece_id": "r2"}, "effect": {"type": "decrement_counter", "gate_id": "blue_top"}}, {"id": "tr_r3", "when": {"event": "piece_exited", "piece_id": "r3"}, "effect": {"type": "decrement_counter", "gate_id": "blue_top"}}, {"id": "tr_blk1", "when": {"event": "piece_exited", "piece_id": "p1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk_1"}}, {"id": "tr_blk2", "when": {"event": "piece_exited", "piece_id": "y1"}, "effect": {"type": "remove_blocker", "blocker_id": "blk_2"}}, {"id": "tr_rev", "when": {"event": "piece_exited", "piece_id": "b2"}, "effect": {"type": "reveal_piece", "piece_id": "g_hid"}}],
          par=36, prompt="Alpha finale: three red keys, twin blockers, lock, and hidden core."),
    ]
    return levels


if __name__ == "__main__":
    root = Path(__file__).resolve().parent.parent / "levels_v2" / "alpha30"
    root.mkdir(parents=True, exist_ok=True)
    for lv in build_all():
        (root / f"{lv['id']}.json").write_text(json.dumps(lv, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {len(build_all())} levels to {root}")
