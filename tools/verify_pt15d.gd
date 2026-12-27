extends SceneTree
## PT-15D Verifier: Validates a71-a75 schemas, BoardSkin, PuzzleEngine witness replay,
## and HintService entries in data/hints_pt15d.json. Pass --check for non-writing verification.

func _initialize() -> void:
	var check_only := "--check" in OS.get_cmdline_user_args() or "--check" in OS.get_cmdline_args()
	print("== verify_pt15d (check_only=%s) ==" % str(check_only))
	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15d.json"))
	if not (w_arr is Array) or (w_arr as Array).size() != 5:
		push_error("Cannot load 5 entries from witnesses_pt15d.json")
		quit(1)
		return
	var h_tbl: Dictionary = {}
	if FileAccess.file_exists("res://data/hints_pt15d.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/hints_pt15d.json"))
		if parsed is Dictionary:
			h_tbl = parsed
	if h_tbl.is_empty():
		h_tbl = {"rules_version": HintService.RULES_VERSION, "levels": {}}

	if check_only and str(h_tbl.get("rules_version", "")) != HintService.RULES_VERSION:
		push_error("hints_pt15d.json rules_version mismatch")
		quit(7)
		return

	var levels_map: Dictionary = h_tbl.get("levels", {})
	var skin := BoardSkin.new()
	var geo := BoardGeometry.new()

	for item_v in (w_arr as Array):
		var item: Dictionary = item_v
		var lid := str(item["id"])
		var lpath := "res://levels_v2/pt15d/%s.json" % lid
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
				push_error("%s step %d transition failed" % [lid, i])
				quit(5)
				return
			cur = tr["next_state"]
		if not PuzzleEngine.is_won(defn, cur):
			push_error("%s did not reach won state" % lid)
			quit(6)
			return
		var expected_digest := HintService.definition_digest(defn)
		if check_only:
			var stored: Dictionary = levels_map.get(lid, {})
			if str(stored.get("definition_digest", "")) != expected_digest or (stored.get("states", {}) as Dictionary).size() != states_map.size():
				push_error("%s hints_pt15d.json digest/count mismatch" % lid)
				quit(8)
				return
		else:
			levels_map[lid] = {"definition_digest": expected_digest, "states": states_map}
		print("  PASS  %s: LevelValidator OK, BoardSkin OK (bad=0, fallback=0), %d steps won" % [lid, witness.size()])

	if not check_only:
		h_tbl["rules_version"] = HintService.RULES_VERSION
		h_tbl["levels"] = levels_map
		var fa := FileAccess.open("res://data/hints_pt15d.json", FileAccess.WRITE)
		fa.store_string(JSON.stringify(h_tbl, "\t") + "\n")
		fa.close()
		print("Wrote res://data/hints_pt15d.json")
	quit(0)
