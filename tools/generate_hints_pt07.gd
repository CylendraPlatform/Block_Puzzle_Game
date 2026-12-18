extends SceneTree
## PT-07: Generate res://data/hints_pt07.json from verified witnesses_pt07.json.

func _initialize() -> void:
	print("== generate_hints_pt07 ==")
	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt07.json"))
	if not (w_arr is Array):
		push_error("Cannot load witnesses_pt07.json")
		quit(1)
		return
	var out_levels := {}
	for item in (w_arr as Array):
		var lid := str(item["id"])
		var lpath := str(item["path"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(lpath))
		var vdiags := LevelValidator.validate_v2(defn)
		if not vdiags.is_empty():
			push_error("%s failed validation: %s" % [lid, str(vdiags)])
			quit(2)
			return
		var cur := PuzzleState.from_definition(defn)
		var states_map := {}
		var witness: Array = item["witness"]
		for i in range(witness.size()):
			var w: Array = witness[i]
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			var sk := HintService.state_key(cur)
			states_map[sk] = {
				"action": HintService.serialize_action(act),
				"steps_to_win": witness.size() - i,
			}
			var tr := PuzzleEngine.transition(cur, act, defn)
			if not bool(tr.get("ok", false)):
				push_error("%s step %d illegal in PuzzleEngine: %s" % [lid, i, str(tr.get("error", {}))])
				quit(3)
				return
			cur = tr["next_state"]
		if not PuzzleEngine.is_won(defn, cur):
			push_error("%s did not reach win" % lid)
			quit(4)
			return
		out_levels[lid] = {
			"definition_digest": HintService.definition_digest(defn),
			"optimality_status": str(item.get("optimality_status", "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN")),
			"states": states_map,
		}
		print("  OK %s: %d hint states" % [lid, states_map.size()])

	var doc := {
		"generated_by": "tools/generate_hints_pt07.gd",
		"rules_version": HintService.RULES_VERSION,
		"levels": out_levels,
	}
	var f := FileAccess.open("res://data/hints_pt07.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(doc, "  ") + "\n")
	f.close()
	print("Wrote res://data/hints_pt07.json")
	quit(0)
