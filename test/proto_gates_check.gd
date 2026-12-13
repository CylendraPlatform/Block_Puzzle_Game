extends SceneTree
## Positioned-gate proof-of-concept levels (design proposal, not shipped content).
## Reads design/gate_proto/levels/*.json (a .gdignore folder: not imported, not exported, not
## in any campaign or save) and for each level checks:
##   - it loads as a schema-v2 definition with no diagnostics;
##   - SolverV2 solves it and its minimum equals authored_metrics.par;
##   - the authored solution replays through PuzzleEngine.transition and wins in par moves;
##   - every gate is binding: widening that gate to its full edge makes the minimum shorter,
##     and widening all gates does too (gate position, not decoration, sets the puzzle);
##   - PuzzleMetrics agrees on the minimum; every gate is reachable; the optimal-sequence count
##     is complete; in multi-piece levels the pieces are proven to depend on each other and to
##     interact; no block can exit on move 1;
##   - gate grammar (spec section 3): 1-3 cells, one colour per gate, one gate per colour, no
##     overlap on an edge, no two gates sharing a corner, and every required block fits through
##     a gate of its colour.
## Exit code = number of failures.
##   godot --headless --path . --script res://test/proto_gates_check.gd
## Another design folder (Chapter 1) is checked the same way, without the prototype count:
##   godot --headless --path . --script res://test/proto_gates_check.gd -- res://design/chapter1/levels/
## Every level's file name must match its id (`ch1-03` is `ch1_03.json`).
## Tutorial waiver (design/chapter1/CHAPTER1_DESIGN.md section 4): a level whose
## authored_metrics.tier is "tutorial" skips only the genuine-interaction check, and only if it
## is ch1-01 to ch1-04, in the Chapter 1 folder, under its own file name. Any other level that
## sets a tier fails. Waivers are printed (WAIVED) and counted in the summary line.

const DIR := "res://design/gate_proto/levels/"
const CHAPTER1_DIR := "res://design/chapter1/levels/"
const TUTORIAL_IDS := ["ch1-01", "ch1-02", "ch1-03", "ch1-04"]
const ALLOWED := "allowed"
const NO_TIER := "none"

var _fails := 0
var _passes := 0
var _waivers := 0
var _dir := DIR

func _ok(c: bool, m: String) -> void:
	print("  %s  %s" % ["PASS" if c else "FAIL", m])
	if c:
		_passes += 1
	else:
		_fails += 1

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_dir = args[0]
	print("== proto_gates_check %s ==" % _dir)
	var files := DirAccess.get_files_at(_dir)
	files.sort()
	var count := 0
	for f in files:
		if f.ends_with(".json"):
			count += 1
			_check(f)
	if _dir == DIR:
		_ok(count == 3, "three prototype levels found (%d)" % count)
	else:
		_ok(count > 0, "levels found in %s (%d)" % [_dir, count])
	# The playable copies (GP-1 step 2d for the prototypes; Chapter 1 build) must equal the
	# design files byte for byte.
	var playable := {_norm(DIR): "res://levels_v2/gate_proto/", _norm(CHAPTER1_DIR): "res://levels_v2/chapter1/"}
	if playable.has(_norm(_dir)):
		var copies: String = playable[_norm(_dir)]
		for f in files:
			if f.ends_with(".json"):
				var copy := copies + f
				_ok(FileAccess.file_exists(copy) and FileAccess.get_file_as_bytes(copy) == FileAccess.get_file_as_bytes(_dir + f), "%s%s equals the design level" % [copies.trim_prefix("res://"), f])
	_policy_self_test()
	_waiver_self_test()
	print("== done: %d failure(s), %d waiver(s), %d pass(es) ==" % [_fails, _waivers, _passes])
	quit(_fails)

func _check(file: String) -> void:
	_check_raw(JSON.parse_string(FileAccess.get_file_as_string(_dir + file)), file, _dir)

## All checks for one level document `raw`, read from `file` in folder `dir`.
func _check_raw(raw: Variant, file: String, dir: String) -> void:
	var loaded := LevelLoader.load_definition(raw if raw is Dictionary else {})
	print("-- %s" % file)
	_ok(bool(loaded["ok"]) and str(loaded["source"]) == "v2", "%s loads as schema v2 (%s)" % [file, loaded.get("diagnostics", [])])
	if not bool(loaded["ok"]):
		return
	var defn: Dictionary = loaded["definition"]
	var metrics: Dictionary = defn.get("authored_metrics", {})
	_ok(file == _file_for(str(defn.get("id", ""))), "%s file name matches level id %s" % [file, defn.get("id", "")])
	# Campaign content rules (R2 M-05 hidden-piece reveal, M-06 deprecated blocker counter).
	var campaign := CampaignRules.check(defn)
	_ok(campaign.is_empty(), "%s meets the campaign content rules (%s)" % [file, campaign])
	var waiver := _waiver_status(defn, file, dir)
	if waiver != NO_TIER:
		_ok(waiver == ALLOWED, "%s tier %s is allowed (%s)" % [file, metrics.get("tier"), waiver])
	var par := int(metrics.get("par", -1))
	var start := PuzzleState.from_definition(defn)
	var solved := SolverV2.solve(defn, start, 500000)
	_ok(str(solved["status"]) == PuzzleEngine.SOLVED, "%s solved (%s, %d states)" % [file, solved["status"], solved["explored_states"]])
	var minimum := int(solved["solution_length"])
	_ok(minimum == par, "%s SolverV2 minimum %d == authored par %d" % [file, minimum, par])
	print("     solver witness: %s" % ", ".join(_texts(solved["witness"])))
	_ok(_replay(defn, metrics.get("solution", [])) == par, "%s authored solution replays and wins in %d moves" % [file, par])
	var m := PuzzleMetrics.evaluate(defn, 500000)
	print("     optimal sequences: %d (complete %s), dependency_proven %s, genuine_multi_piece %s, branching %s" % [m["shortest_path_count"], m["shortest_path_count_complete"], m["dependency_proven"], m["genuine_multi_piece"], m["branching"]])
	_ok(int(m["solution_length"]) == par, "%s PuzzleMetrics agrees on the minimum" % file)
	_ok((m["unreachable_gates"] as Array).is_empty(), "%s every gate reachable (unreachable: %s)" % [file, m["unreachable_gates"]])
	_ok(bool(m["shortest_path_count_complete"]), "%s optimal-sequence count is complete (%d)" % [file, m["shortest_path_count"]])
	if _required_count(defn) > 1:
		_ok(bool(m["dependency_proven"]), "%s pieces proven to depend on each other" % file)
		# Only the genuine-interaction check can be waived, and only for an allowed tutorial.
		if waiver == ALLOWED and not bool(m["genuine_multi_piece"]):
			_waivers += 1
			print("  WAIVED  %s genuine multi-piece interaction (tutorial tier)" % file)
		else:
			_ok(bool(m["genuine_multi_piece"]), "%s genuine multi-piece interaction" % file)
	var first_exit := false
	for a in PuzzleEngine.legal_actions(defn, start):
		first_exit = first_exit or (a as PuzzleAction).kind == PuzzleAction.EXIT
	_ok(not first_exit, "%s no block can exit on move 1" % file)
	_policy(defn, file)
	var all_wide := _widened(defn, -1)
	var wide_min := int(SolverV2.solve(all_wide, PuzzleState.from_definition(all_wide), 500000)["solution_length"])
	_ok(wide_min >= 0 and wide_min < par, "%s all gates full-edge: minimum %d < %d (positions matter)" % [file, wide_min, par])
	for i in (defn["gates"] as Array).size():
		var one := _widened(defn, i)
		var one_min := int(SolverV2.solve(one, PuzzleState.from_definition(one), 500000)["solution_length"])
		_ok(one_min >= 0 and one_min < par, "%s gate %s full-edge alone: minimum %d < %d (gate is binding)" % [file, defn["gates"][i]["id"], one_min, par])

## New-campaign gate grammar (GAME_DESIGN_SPEC.md section 3) and a usable gate per block.
func _policy(defn: Dictionary, file: String) -> void:
	var cols := int(defn["board"]["cols"])
	var rows := int(defn["board"]["rows"])
	var gates: Array = defn["gates"]
	var colors := {}
	for g in gates:
		var span := int(g["hi"]) - int(g["lo"]) + 1
		_ok(span >= 1 and span <= 3, "%s gate %s is 1-3 cells wide (%d)" % [file, g["id"], span])
		_ok((g["accept"] as Array).size() == 1, "%s gate %s accepts exactly one colour" % [file, g["id"]])
		colors[str(g["accept"][0])] = int(colors.get(str(g["accept"][0]), 0)) + 1
	for c in colors.keys():
		_ok(int(colors[c]) == 1, "%s one gate for %s (%d)" % [file, c, colors[c]])
	for i in gates.size():
		for j in range(i + 1, gates.size()):
			var a: Dictionary = gates[i]
			var b: Dictionary = gates[j]
			if a["side"] == b["side"]:
				_ok(int(a["hi"]) < int(b["lo"]) or int(b["hi"]) < int(a["lo"]), "%s gates %s and %s do not overlap" % [file, a["id"], b["id"]])
	var corner := {}
	for g in gates:
		for cell in _corner_cells(g, cols, rows):
			_ok(not corner.has(cell), "%s gate %s does not meet %s at corner %s" % [file, g["id"], corner.get(cell, ""), cell])
			corner[cell] = g["id"]
	for p in defn["pieces"]:
		if not bool(p.get("required", true)):
			continue
		var size := _extent(p["cells"])
		var usable := false
		for g in gates:
			if not (g["accept"] as Array).has(p["color"]):
				continue
			var need := size.y if str(g["side"]) in ["left", "right"] else size.x
			usable = usable or need <= int(g["hi"]) - int(g["lo"]) + 1
		_ok(usable, "%s piece %s (%dx%d) fits through a gate of its colour" % [file, p["id"], size.x, size.y])

## The grammar checks must reject a level that breaks them: a 4-cell gate, a second red gate
## overlapping the first, a 1-cell blue gate sharing the bottom-right corner with it, and a 2x2
## blue square too big for that gate. Expected: 5 violations, counted then discarded.
func _policy_self_test() -> void:
	var bad := {
		"board": {"cols": 5, "rows": 5},
		"pieces": [
			{"id": "tall", "color": "red", "cells": [[0, 0], [0, 1], [0, 2], [0, 3]], "required": true},
			{"id": "square", "color": "blue", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "required": true},
		],
		"gates": [
			{"id": "wide", "side": "bottom", "lo": 1, "hi": 4, "accept": ["red"]},
			{"id": "twin", "side": "bottom", "lo": 0, "hi": 1, "accept": ["red"]},
			{"id": "corner", "side": "right", "lo": 4, "hi": 4, "accept": ["blue"]},
		],
	}
	var before := _fails
	print("-- grammar self-test (FAIL lines below are expected)")
	_policy(bad, "self-test")
	var caught := _fails - before
	_fails = before
	# wide > 3 cells; red has 2 gates; wide / twin overlap; wide / corner share (4,4); the
	# square (2 tall) cannot pass the 1-cell blue gate. The tall red bar fits (1 wide at the bottom).
	_ok(caught == 5, "grammar checks catch the 5 planted violations (%d)" % caught)

## "allowed" when the level may use the tutorial waiver, "none" when it sets no tier, otherwise
## why its tier is refused. The id alone is not trusted: the file name and folder must agree.
func _waiver_status(defn: Dictionary, file: String, dir: String) -> String:
	var metrics: Dictionary = defn.get("authored_metrics", {})
	if not metrics.has("tier"):
		return NO_TIER
	var id := str(defn.get("id", ""))
	if str(metrics["tier"]) != "tutorial":
		return "unknown tier"
	if not TUTORIAL_IDS.has(id):
		return "only ch1-01 to ch1-04 may be tutorial, not %s" % id
	if file != _file_for(id):
		return "%s claims id %s" % [file, id]
	if _norm(dir) != _norm(CHAPTER1_DIR):
		return "tutorial levels live in %s" % CHAPTER1_DIR
	return ALLOWED

func _file_for(id: String) -> String:
	return id.replace("-", "_") + ".json"

func _norm(dir: String) -> String:
	return ProjectSettings.globalize_path(dir).simplify_path().trim_suffix("/")

## The waiver must stay narrow. Unit cases for _waiver_status, then whole-level runs of planted
## documents (counted, then discarded): an eligible tutorial is waived and passes; a later level,
## an impersonator and a prototype marked tutorial are rejected and not waived; a tutorial with a
## wrong par or a full-edge gate still fails those checks.
func _waiver_self_test() -> void:
	var cases := [
		["ch1-01", "ch1_01.json", CHAPTER1_DIR, "tutorial", ALLOWED],
		["ch1-03", "ch1_03.json", CHAPTER1_DIR, "tutorial", ALLOWED],
		["ch1-04", "ch1_04.json", CHAPTER1_DIR, "tutorial", ALLOWED],
		["ch1-03", "ch1_03.json", "res://design/chapter1/levels", "tutorial", ALLOWED],
		["ch1-05", "ch1_05.json", CHAPTER1_DIR, "tutorial", "rejected"],
		["ch1-07", "ch1_07.json", CHAPTER1_DIR, "tutorial", "rejected"],
		["ch1-20", "ch1_20.json", CHAPTER1_DIR, "tutorial", "rejected"],
		["ch1-02", "ch1_07.json", CHAPTER1_DIR, "tutorial", "rejected"],
		["ch1-03", "ch1_03.json", DIR, "tutorial", "rejected"],
		["proto-b", "proto_b.json", DIR, "tutorial", "rejected"],
		["ch1-03", "ch1_03.json", CHAPTER1_DIR, "easy", "rejected"],
		["ch1-03", "ch1_03.json", CHAPTER1_DIR, null, NO_TIER],
		["proto-b", "proto_b.json", DIR, null, NO_TIER],
	]
	for c in cases:
		var defn := {"id": c[0], "authored_metrics": {} if c[3] == null else {"tier": c[3]}}
		var got := _waiver_status(defn, c[1], c[2])
		var want: String = c[4]
		_ok(got == want if want != "rejected" else (got != ALLOWED and got != NO_TIER), "waiver rule: %s as %s in %s, tier %s -> %s" % [c[0], c[1], c[2], c[3], got])
	var tutorial: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CHAPTER1_DIR + "ch1_03.json"))
	var proto_a: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + "proto_a.json"))
	var later := tutorial.duplicate(true)
	later["id"] = "ch1-07"
	var proto_tutorial := proto_a.duplicate(true)
	proto_tutorial["authored_metrics"]["tier"] = "tutorial"
	var wrong_par := tutorial.duplicate(true)
	wrong_par["authored_metrics"]["par"] = 3
	var wide_gate := tutorial.duplicate(true)
	wide_gate["gates"][0]["lo"] = 0
	wide_gate["gates"][0]["hi"] = 4
	# [document, file, folder, wanted failures, wanted waivers]
	var runs := [
		[tutorial, "ch1_03.json", CHAPTER1_DIR, 0, 1],
		[later, "ch1_07.json", CHAPTER1_DIR, 2, 0],
		[tutorial, "ch1_07.json", CHAPTER1_DIR, 3, 0],
		[proto_tutorial, "proto_a.json", DIR, 1, 0],
		[wrong_par, "ch1_03.json", CHAPTER1_DIR, -1, 1],
		[wide_gate, "ch1_03.json", CHAPTER1_DIR, -1, 1],
	]
	print("-- waiver self-test (FAIL lines below are expected)")
	var results: Array = []
	for r in runs:
		var saved := [_fails, _passes, _waivers]
		_check_raw(r[0], r[1], r[2])
		results.append([r[1], int(r[3]), int(r[4]), _fails - saved[0], _waivers - saved[2]])
		_fails = saved[0]
		_passes = saved[1]
		_waivers = saved[2]
	for i in results.size():
		var res: Array = results[i]
		var fails_ok: bool = res[3] == res[1] if res[1] >= 0 else res[3] >= 1
		_ok(fails_ok and res[4] == res[2], "waiver run %d (%s): %d failure(s), %d waiver(s); wanted %s, %d" % [i + 1, res[0], res[3], res[4], "at least 1" if res[1] < 0 else str(res[1]), res[2]])

## Board corners a gate's span touches, as "x,y".
func _corner_cells(g: Dictionary, cols: int, rows: int) -> Array:
	var out: Array = []
	var side := str(g["side"])
	var lo := int(g["lo"])
	var hi := int(g["hi"])
	var last := (rows if side in ["left", "right"] else cols) - 1
	var x_fixed := {"left": 0, "right": cols - 1}
	var y_fixed := {"top": 0, "bottom": rows - 1}
	for t in [0, last]:
		if lo <= t and t <= hi:
			out.append("%d,%d" % ([x_fixed[side], t] if side in ["left", "right"] else [t, y_fixed[side]]))
	return out

func _extent(cells: Array) -> Vector2i:
	var mx := 0
	var my := 0
	for c in cells:
		mx = maxi(mx, int(c[0]))
		my = maxi(my, int(c[1]))
	return Vector2i(mx + 1, my + 1)

func _required_count(defn: Dictionary) -> int:
	var n := 0
	for p in defn["pieces"]:
		n += int(bool(p.get("required", true)))
	return n

## A copy with gate `index` (or every gate, index -1) widened to its whole edge.
func _widened(defn: Dictionary, index: int) -> Dictionary:
	var copy: Dictionary = defn.duplicate(true)
	var cols := int(copy["board"]["cols"])
	var rows := int(copy["board"]["rows"])
	for i in (copy["gates"] as Array).size():
		if index >= 0 and i != index:
			continue
		var gate: Dictionary = copy["gates"][i]
		var side := str(gate["side"])
		gate["lo"] = 0
		gate["hi"] = (rows if side == "left" or side == "right" else cols) - 1
	return copy

## Replays [[piece, "exit"] | [piece, dir, [x, y]]] and returns the winning length, or -1.
func _replay(defn: Dictionary, solution: Array) -> int:
	var state := PuzzleState.from_definition(defn)
	for step in solution:
		var match_action: PuzzleAction = null
		for action in PuzzleEngine.legal_actions(defn, state, str(step[0])):
			var a := action as PuzzleAction
			if str(step[1]) == "exit" and a.kind == PuzzleAction.EXIT:
				match_action = a
			elif str(step[1]) != "exit" and a.kind == PuzzleAction.MOVE and a.direction == str(step[1]) and a.landing == Vector2i(int(step[2][0]), int(step[2][1])):
				match_action = a
		if match_action == null:
			print("     replay: no legal action for %s" % [step])
			return -1
		state = PuzzleEngine.transition(state, match_action, defn)["next_state"]
	return solution.size() if PuzzleEngine.is_won(defn, state) else -1

func _texts(witness: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for a in witness:
		var action := a as PuzzleAction
		out.append("%s exit %s" % [action.piece_id, action.gate_id] if action.kind == PuzzleAction.EXIT else "%s %s->%s" % [action.piece_id, action.direction, action.landing])
	return out
