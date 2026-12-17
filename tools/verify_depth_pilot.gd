extends SceneTree
## PT-04D Depth Pilot Godot PuzzleEngine Witness Replay & Hint Table Generator.
## Replays the Python A* witnesses through actual PuzzleEngine.transition()
## and writes res://data/hints_depth_pilot.json.

func _initialize() -> void:
	print("== verify_depth_pilot ==")
	var py_path := "res://data/witnesses_depth_pilot.json"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--witnesses="):
			py_path = arg.substr("--witnesses=".length())
	var py_res: Array = JSON.parse_string(FileAccess.get_file_as_string(py_path))
	var files := [
		"res://levels_v2/depth_pilot/dp_01.json",
		"res://levels_v2/depth_pilot/dp_02.json",
		"res://levels_v2/depth_pilot/dp_03.json",
	]
	var out_levels := {}
	for i in range(files.size()):
		var p: String = files[i]
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(p))
		var vdiags := LevelValidator.validate_v2(defn)
		if not vdiags.is_empty():
			print("INVALID ", p, " -> ", vdiags)
			quit(1)
			return
		var cols: int = int(defn["board"]["cols"])
		var rows: int = int(defn["board"]["rows"])
		var walls: int = (defn["board"].get("walls", []) as Array).size()
		var playable := cols * rows - walls
		var occupied := 0
		var shapes := {}
		for pc in defn["pieces"]:
			var cs: Array = pc["cells"]
			occupied += cs.size()
			shapes[str(cs)] = true
		var s0 := PuzzleState.from_definition(defn)
		var direct_exits := 0
		for act in PuzzleEngine.legal_actions(defn, s0):
			if (act as PuzzleAction).kind == PuzzleAction.EXIT:
				direct_exits += 1

		var witness_raw: Array = py_res[i]["witness"]
		var cur := s0.duplicate()
		var states_map := {}
		var non_exits := 0
		for step_idx in range(witness_raw.size()):
			var w: Array = witness_raw[step_idx]
			var act: PuzzleAction = null
			if str(w[0]) == "move":
				act = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4])))
				non_exits += 1
			else:
				act = PuzzleAction.exit_through(str(w[1]), str(w[2]))
			var sk := HintService.state_key(cur)
			states_map[sk] = {
				"action": HintService.serialize_action(act),
				"steps_to_win": witness_raw.size() - step_idx,
			}
			var tr := PuzzleEngine.transition(cur, act, defn)
			if not bool(tr.get("ok", false)):
				print("WITNESS_FAIL on ", defn["id"], " at step ", step_idx, " action=", act.canonical_text())
				quit(2)
				return
			cur = tr["next_state"]
		if not PuzzleEngine.is_won(defn, cur):
			print("NOT_WON on ", defn["id"])
			quit(3)
			return
		out_levels[str(defn["id"])] = {
			"definition_digest": HintService.definition_digest(defn),
			"verified_solution_steps": witness_raw.size(),
			"optimality_status": "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN",
			"states": states_map,
		}
		print("%s | %dx%d (playable=%d, occ=%.2f) | pieces=%d (shapes=%d) | gates=%d | init_exits=%d | witness_len=%d (non_exit=%d) | PuzzleEngine_VERIFIED=true | hints=%d" % [
			str(defn["id"]), cols, rows, playable, float(occupied) / float(playable),
			(defn["pieces"] as Array).size(), shapes.size(), (defn["gates"] as Array).size(),
			direct_exits, witness_raw.size(), non_exits, states_map.size()
		])

	var f := FileAccess.open("res://data/hints_depth_pilot.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({
		"rules_version": HintService.RULES_VERSION,
		"generated_by": "tools/verify_depth_pilot.gd",
		"levels": out_levels,
	}, "  "))
	f.close()
	print("Wrote res://data/hints_depth_pilot.json")
	quit(0)
