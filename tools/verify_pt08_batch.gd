extends SceneTree
## PT-08 Gate Verifier: Validates schema, PuzzleEngine replay, BoardSkin,
## and generates/verifies HintService states (initial + reachable alternatives).

func _initialize() -> void:
	print("== verify_pt08_batch ==")
	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt08.json"))
	if not (w_arr is Array):
		push_error("Cannot load witnesses_pt08.json")
		quit(1)
		return

	var out_levels := {}
	var skin := BoardSkin.new()
	var geo := BoardGeometry.new()

	for item in (w_arr as Array):
		var lid := str(item["id"])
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
			var sk := HintService.state_key(cur)
			states_map[sk] = {
				"action": HintService.serialize_action(act),
				"steps_to_win": witness.size() - i,
			}
			# Also verify 1 representative alternative reachable state on first 2 steps
			if i <= 1:
				for alt in PuzzleEngine.legal_actions(defn, cur):
					if alt.canonical_text() == act.canonical_text():
						continue
					var tr_alt := PuzzleEngine.transition(cur, alt, defn)
					if bool(tr_alt.get("ok", false)):
						var s_alt: PuzzleState = tr_alt["next_state"]
						if not PuzzleEngine.is_won(defn, s_alt):
							var sub := SolverV2.solve(defn, s_alt, 1500, 100)
							if str(sub.get("status", "")) == PuzzleEngine.SOLVED and (sub["witness"] as Array).size() > 0:
								var sub_w: Array = sub["witness"]
								states_map[HintService.state_key(s_alt)] = {
									"action": HintService.serialize_action(sub_w[0]),
									"steps_to_win": sub_w.size(),
								}
								break
			var tr := PuzzleEngine.transition(cur, act, defn)
			if not bool(tr.get("ok", false)):
				push_error("%s step %d illegal in PuzzleEngine: %s" % [lid, i, str(tr.get("error", {}))])
				quit(4)
				return
			cur = tr["next_state"]
		if not PuzzleEngine.is_won(defn, cur):
			push_error("%s did not reach win in PuzzleEngine" % lid)
			quit(5)
			return
		out_levels[lid] = {
			"definition_digest": HintService.definition_digest(defn),
			"optimality_status": str(item.get("optimality_status", "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN")),
			"states": states_map,
		}
		print("  PASS %s | steps=%d | hints=%d | skin=OK" % [lid, witness.size(), states_map.size()])

	var doc := {
		"generated_by": "tools/verify_pt08_batch.gd",
		"rules_version": HintService.RULES_VERSION,
		"levels": out_levels,
	}
	var f := FileAccess.open("res://data/hints_pt08.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(doc, "  ") + "\n")
	f.close()
	print("== verify_pt08_batch DONE (%d levels) ==" % out_levels.size())
	quit(0)
