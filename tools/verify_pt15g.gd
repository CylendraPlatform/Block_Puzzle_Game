extends SceneTree

func _init() -> void:
	var check_only := false
	for a in OS.get_cmdline_user_args():
		if a == "--check":
			check_only = true

	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15g.json"))
	if typeof(w_arr) != TYPE_ARRAY:
		push_error("Cannot parse res://data/witnesses_pt15g.json")
		quit(1)
		return

	var h_tbl: Dictionary = {}
	if FileAccess.file_exists("res://data/hints_pt15g.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/hints_pt15g.json"))
		if parsed is Dictionary:
			h_tbl = parsed
	if h_tbl.is_empty():
		h_tbl = {"rules_version": HintService.RULES_VERSION, "levels": {}}

	if check_only and str(h_tbl.get("rules_version", "")) != HintService.RULES_VERSION:
		push_error("hints_pt15g.json rules_version mismatch")
		quit(7)
		return

	var levels_map: Dictionary = h_tbl.get("levels", {})
	var skin := BoardSkin.new()
	var geo := BoardGeometry.new()

	for item_v in (w_arr as Array):
		var item: Dictionary = item_v
		var lid := str(item["id"])
		var lpath := "res://levels_v2/pt15g/%s.json" % lid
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
				quit(5)
				return
			cur = tr["next_state"]
		if not PuzzleEngine.is_won(defn, cur):
			push_error("%s did not reach won state" % lid)
			quit(6)
			return

		if check_only:
			var existing_states: Dictionary = levels_map.get(lid, {}).get("states", {})
			if existing_states.size() != states_map.size():
				push_error("%s hint state count mismatch (%d vs %d)" % [lid, existing_states.size(), states_map.size()])
				quit(8)
				return
		else:
			levels_map[lid] = {"states": states_map}

		print("  PASS  %s: LevelValidator OK, BoardSkin OK (bad=0, fallback=0), %d steps won" % [lid, witness.size()])

	if not check_only:
		h_tbl["rules_version"] = HintService.RULES_VERSION
		h_tbl["levels"] = levels_map
		var f := FileAccess.open("res://data/hints_pt15g.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(h_tbl, "  ") + "\n")
		f.close()
		print("Wrote res://data/hints_pt15g.json")
	quit(0)
