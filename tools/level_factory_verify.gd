extends SceneTree
## PT-05A Level Factory Godot Verification & Hint Table Generator.
## Validates all levels in witnesses JSON via LevelValidator, replays every witness
## through PuzzleEngine.transition(), and writes res://data/hints_alpha30.json.

func _initialize() -> void:
	print("== level_factory_verify ==")
	var w_path := "res://data/witnesses_alpha30.json"
	var h_out := "res://data/hints_alpha30.json"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--witnesses="):
			w_path = arg.substr("--witnesses=".length())
		elif arg.begins_with("--hints-out="):
			h_out = arg.substr("--hints-out=".length())

	var entries: Array = JSON.parse_string(FileAccess.get_file_as_string(w_path))
	var out_levels := {}
	var fails := 0
	for item in entries:
		var d: Dictionary = item
		var lid := str(d["id"])
		var lpath := str(d["path"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(lpath))
		var vdiags := LevelValidator.validate_v2(defn)
		if not vdiags.is_empty():
			print("  FAIL  %s schema: %s" % [lid, str(vdiags)])
			fails += 1
			continue
		var s0 := PuzzleState.from_definition(defn)
		var cur := s0.duplicate()
		var witness: Array = d["witness"]
		var states_map := {}
		var step_ok := true
		for i in range(witness.size()):
			var w: Array = witness[i]
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			states_map[HintService.state_key(cur)] = {
				"action": HintService.serialize_action(act),
				"steps_to_win": witness.size() - i,
			}
			var tr := PuzzleEngine.transition(cur, act, defn)
			if not bool(tr.get("ok", false)):
				print("  FAIL  %s step %d illegal: %s" % [lid, i, act.canonical_text()])
				step_ok = false
				fails += 1
				break
			cur = tr["next_state"]
		if step_ok and not PuzzleEngine.is_won(defn, cur):
			print("  FAIL  %s witness did not reach win" % lid)
			fails += 1
			continue
		if step_ok:
			out_levels[lid] = {
				"definition_digest": HintService.definition_digest(defn),
				"verified_solution_steps": witness.size(),
				"optimality_status": str(d.get("optimality_status", "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN")),
				"states": states_map,
			}
			print("  PASS  %s verified (%d steps, %s)" % [lid, witness.size(), str(d.get("optimality_status", ""))])

	var f := FileAccess.open(h_out, FileAccess.WRITE)
	f.store_string(JSON.stringify({
		"rules_version": HintService.RULES_VERSION,
		"generated_by": "tools/level_factory_verify.gd",
		"levels": out_levels,
	}, "  "))
	f.close()
	print("Wrote %s (%d levels, %d failures)" % [h_out, out_levels.size(), fails])
	quit(fails)
