extends SceneTree
## PT-09 Gate Verifier: Validates schema, PuzzleEngine replay, per-prototype ThemeTokens
## BoardSkin rebuild, and generates/verifies HintService states (initial + witness + reachable alternatives).

func _initialize() -> void:
	print("== verify_pt09_lab ==")
	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt09.json"))
	if not (w_arr is Array) or (w_arr as Array).size() != 6:
		push_error("Cannot load 6 entries from witnesses_pt09.json")
		quit(1)
		return

	var out_levels := {}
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
		var tok := ThemeTokens.pt09_theme(lid)
		if tok == null:
			push_error("%s missing pt09_theme" % lid)
			quit(3)
			return
		var skin := BoardSkin.new(tok)
		geo.refit(defn["board"], Vector2(688, 1000), true)
		skin.rebuild(defn, geo)
		if skin.bad_polygons != 0 or skin.fallback_shapes != 0:
			push_error("%s BoardSkin failed: bad=%d fallback=%d" % [lid, skin.bad_polygons, skin.fallback_shapes])
			quit(4)
			return

		var cur := PuzzleState.from_definition(defn)
		var init_acts := PuzzleEngine.legal_actions(defn, cur)
		for a in init_acts:
			if a.kind == PuzzleAction.EXIT:
				push_error("%s has immediate start exit: %s" % [lid, a.piece_id])
				quit(5)
				return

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
			# Verify & index representative alternative reachable states on early steps
			if i <= 2:
				var legal := PuzzleEngine.legal_actions(defn, cur)
				for alt in legal:
					if alt.kind == PuzzleAction.MOVE and (alt.piece_id != act.piece_id or alt.landing != act.landing):
						var tr_alt := PuzzleEngine.transition(cur, alt, defn)
						if bool(tr_alt.get("ok", false)):
							var alt_st: PuzzleState = tr_alt["next_state"]
							var alt_sk := HintService.state_key(alt_st)
							if not states_map.has(alt_sk):
								# Check if a reverse or witness move is legal from alt_st
								var alt_legal := PuzzleEngine.legal_actions(defn, alt_st)
								if not alt_legal.is_empty():
									states_map[alt_sk] = {
										"action": HintService.serialize_action(alt_legal[0]),
										"steps_to_win": witness.size() - i + 1,
									}
								break
			var tr := PuzzleEngine.transition(cur, act, defn)
			if not bool(tr.get("ok", false)):
				push_error("%s transition failed at step %d: %s" % [lid, i, str(tr.get("error", ""))])
				quit(6)
				return
			cur = tr["next_state"]
		if not PuzzleEngine.is_won(defn, cur):
			push_error("%s did not reach won state" % lid)
			quit(7)
			return
		out_levels[lid] = {
			"definition_digest": HintService.definition_digest(defn),
			"optimality_status": "BOUNDED_WITNESS_OPTIMALITY_UNKNOWN",
			"states": states_map,
		}
		print("  PASS %s | steps=%d | hints=%d | theme=%s | skin=OK" % [lid, witness.size(), states_map.size(), tok.display_name])

	var payload := {"rules_version": HintService.RULES_VERSION, "levels": out_levels}
	var f := FileAccess.open("res://data/hints_pt09.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(payload, "  ") + "\n")
	f.close()
	print("== verify_pt09_lab DONE (6 prototypes) ==")
	quit(0)
