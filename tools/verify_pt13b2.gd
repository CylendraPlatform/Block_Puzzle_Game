extends SceneTree
## PT-13B2 Verifier: Validates a26-a30 schema, BoardSkin, PuzzleEngine witness replay,
## and updates ONLY a26-a30 entries in data/hints_alpha30.json.

func _initialize() -> void:
	print("== verify_pt13b2 ==")
	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_alpha30.json"))
	if not (w_arr is Array):
		push_error("Cannot load witnesses_alpha30.json")
		quit(1)
		return
	var h_tbl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hints_alpha30.json"))
	if not (h_tbl is Dictionary) or not (h_tbl.get("levels") is Dictionary):
		push_error("Cannot load hints_alpha30.json")
		quit(1)
		return

	var levels_map: Dictionary = h_tbl["levels"]
	var skin := BoardSkin.new()
	var geo := BoardGeometry.new()
	var target_ids := {"a26": true, "a27": true, "a28": true, "a29": true, "a30": true}

	for item in (w_arr as Array):
		var lid := str(item["id"])
		if not target_ids.has(lid):
			continue
		var lpath := str(item["path"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(lpath))
		var vdiags := LevelValidator.validate_v2(defn)
		if not vdiags.is_empty():
			push_error("%s failed LevelValidator: %s" % [lid, str(vdiags)])
			quit(2)
			return
		geo.refit(defn["board"], Vector2(688, 1000), true)
		skin.rebuild(defn, geo)
		if skin.bad_polygons != 0 or skin.fallback_shapes != 0:
			push_error("%s BoardSkin failed: bad=%d fallback=%d" % [lid, skin.bad_polygons, skin.fallback_shapes])
			quit(3)
			return

		var cur := PuzzleState.from_definition(defn)
		var states_map := {}
		var witness: Array = item["witness"]
		for i in range(witness.size()):
			var w: Array = witness[i]
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			var legal := false
			for la in PuzzleEngine.legal_actions(defn, cur):
				if la.canonical_text() == act.canonical_text():
					legal = true
					break
			if not legal:
				push_error("%s step %d illegal in PuzzleEngine: %s" % [lid, i, str(w)])
				quit(4)
				return
			var sk := HintService.state_key(cur)
			states_map[sk] = {
				"action": HintService.serialize_action(act),
				"steps_to_win": witness.size() - i
			}
			var tr := PuzzleEngine.transition(cur, act, defn)
			if not bool(tr.get("ok", false)):
				push_error("%s step %d transition failed: %s" % [lid, i, str(tr.get("error", {}))])
				quit(4)
				return
			cur = tr["next_state"]
		if not PuzzleEngine.is_won(defn, cur):
			push_error("%s witness did not reach won state" % lid)
			quit(5)
			return

		levels_map[lid] = {
			"definition_digest": HintService.definition_digest(defn),
			"optimality_status": str(item.get("optimality_status", "BOUNDED_SUBOPTIMAL")),
			"states": states_map,
			"verified_solution_steps": witness.size()
		}
		print("  PASS  %s: schema OK, BoardSkin OK, %d-step PuzzleEngine replay OK, %d hint states" % [lid, witness.size(), states_map.size()])

	h_tbl["levels"] = levels_map
	var f := FileAccess.open("res://data/hints_alpha30.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(h_tbl, "  ", true) + "\n")
	f.close()
	print("Updated res://data/hints_alpha30.json for a26-a30")
	quit(0)
