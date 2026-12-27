extends SceneTree
## PT-15A Verifier: Validates a61-a65 schema, BoardSkin, PuzzleEngine witness replay,
## and HintService entries in data/hints_pt15a.json. Pass --check for non-writing verification.

func _initialize() -> void:
	var check_only := "--check" in OS.get_cmdline_user_args() or "--check" in OS.get_cmdline_args()
	print("== verify_pt15a (check_only=%s) ==" % str(check_only))
	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15a.json"))
	if not (w_arr is Array):
		push_error("Cannot load witnesses_pt15a.json")
		quit(1)
		return
	var h_tbl: Dictionary = {}
	if FileAccess.file_exists("res://data/hints_pt15a.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/hints_pt15a.json"))
		if parsed is Dictionary:
			h_tbl = parsed
	if h_tbl.is_empty():
		h_tbl = {"rules_version": HintService.RULES_VERSION, "levels": {}}

	if check_only and str(h_tbl.get("rules_version", "")) != HintService.RULES_VERSION:
		push_error("hints_pt15a.json rules_version mismatch: got '%s', expected '%s'" % [str(h_tbl.get("rules_version", "")), HintService.RULES_VERSION])
		quit(7)
		return

	var levels_map: Dictionary = h_tbl.get("levels", {})
	var skin := BoardSkin.new()
	var geo := BoardGeometry.new()
	var target_ids := {"a61": true, "a62": true, "a63": true, "a64": true, "a65": true}
	var seen_ids := {}

	for item in (w_arr as Array):
		var lid := str(item["id"])
		if not target_ids.has(lid):
			continue
		seen_ids[lid] = true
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
		var init_exits := 0
		for la in PuzzleEngine.legal_actions(defn, cur):
			if la.kind == PuzzleAction.EXIT:
				init_exits += 1
		if init_exits != 0:
			push_error("%s has %d immediate initial exits (expected 0)" % [lid, init_exits])
			quit(4)
			return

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

		var expected_digest := HintService.definition_digest(defn)
		if check_only:
			var stored: Dictionary = levels_map.get(lid, {})
			if str(stored.get("definition_digest", "")) != expected_digest:
				push_error("%s stored hint digest mismatch" % lid)
				quit(7)
				return
			var stored_states: Dictionary = stored.get("states", {})
			if stored_states.size() != states_map.size():
				push_error("%s stored hint state count mismatch" % lid)
				quit(7)
				return
			for k in states_map.keys():
				if not stored_states.has(k):
					push_error("%s missing stored hint state at %s" % [lid, k])
					quit(7)
					return
				var st_entry: Dictionary = stored_states[k]
				var ex_entry: Dictionary = states_map[k]
				if int(st_entry.get("steps_to_win", -1)) != int(ex_entry.get("steps_to_win", -2)) or JSON.stringify(st_entry.get("action", {}), "", true) != JSON.stringify(JSON.parse_string(JSON.stringify(ex_entry.get("action", {}))), "", true):
					push_error("%s stored hint state mismatch at %s" % [lid, k])
					quit(7)
					return
		else:
			levels_map[lid] = {
				"definition_digest": expected_digest,
				"optimality_status": str(item.get("optimality_status", "BOUNDED_SUBOPTIMAL")),
				"states": states_map,
				"verified_solution_steps": witness.size()
			}
		print("  PASS  %s: schema OK, BoardSkin OK, %d-step PuzzleEngine replay OK, %d hint states" % [lid, witness.size(), states_map.size()])

	if seen_ids.size() != target_ids.size():
		push_error("Missing target levels")
		quit(8)
		return

	if not check_only:
		h_tbl["rules_version"] = HintService.RULES_VERSION
		h_tbl["levels"] = levels_map
		var f := FileAccess.open("res://data/hints_pt15a.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(h_tbl, "  ", true) + "\n")
		f.close()
		print("Updated res://data/hints_pt15a.json for a61-a65")
	quit(0)
