extends SceneTree

func _init() -> void:
	var ok := true
	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15d.json"))
	var witnesses := {}
	for item in w_arr:
		witnesses[str(item["id"])] = item["witness"]

	var h_tbl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hints_pt15d.json"))
	var h_levels: Dictionary = h_tbl.get("levels", {})
	var expected_hidden := {
		"a71": ["b2"],
		"a72": ["g2", "y3"],
		"a73": ["r2", "y2"],
		"a74": ["b3", "g2"],
		"a75": ["y3", "b2", "g3"],
	}

	var solver_report := {}

	for lid in ["a71", "a72", "a73", "a74", "a75"]:
		var def: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15d/%s.json" % lid))
		var vdiags := LevelValidator.validate_v2(def)
		if not vdiags.is_empty():
			printerr("FAIL %s LevelValidator: %s" % [lid, str(vdiags)])
			ok = false
			continue
		var cr := CampaignRules.check(def)
		if not cr.is_empty():
			printerr("FAIL %s CampaignRules: %s" % [lid, str(cr)])
			ok = false

		var start := PuzzleState.from_definition(def)
		# 1. Verify hidden_color start state & legal moves vs illegal exits
		for pid in expected_hidden[lid]:
			if bool(start.pieces[pid]["revealed"]):
				printerr("FAIL %s: %s should start unrevealed" % [lid, pid])
				ok = false
			var legal := PuzzleEngine.legal_actions(def, start, pid)
			for act in legal:
				if act.kind == PuzzleAction.EXIT:
					printerr("FAIL %s: unrevealed %s has illegal EXIT action" % [lid, pid])
					ok = false
			var gate_id := str(def["gates"][0]["id"])
			var rej := PuzzleEngine.transition(start, PuzzleAction.exit_through(pid, gate_id), def)
			if bool(rej["ok"]):
				printerr("FAIL %s: unrevealed %s was allowed to EXIT" % [lid, pid])
				ok = false

		# Check BoardSkin obscured ops & GateLook notes
		var skin := BoardSkin.new()
		var geo := BoardGeometry.new()
		geo.refit(def["board"], Vector2(688, 1000), true)
		skin.rebuild(def, geo)
		if skin.bad_polygons != 0 or skin.fallback_shapes != 0:
			printerr("FAIL %s BoardSkin: bad=%d fallback=%d" % [lid, skin.bad_polygons, skin.fallback_shapes])
			ok = false
		var notes := GateLook.notes(def, start)
		var has_hc_note := false
		for n in notes:
			if "hidden-color" in n:
				has_hc_note = true
		if not has_hc_note:
			printerr("FAIL %s: GateLook.notes missing hidden-color explanation: %s" % [lid, str(notes)])
			ok = false

		# Bounded solver at start (max 400 states)
		var start_solve := SolverV2.solve(def, start, 400)
		var level_solver := {
			"start": {"status": str(start_solve["status"]), "explored": int(start_solve.get("explored", 0))},
			"reveals": []
		}

		# 2. Replay witness, checking partial vs full reveal, undo, hints, and post-reveal solver
		var cur := start
		var history: Array = [start.duplicate()]
		var wsteps: Array = witnesses[lid]
		var reveal_events_seen := 0
		for i in wsteps.size():
			var w: Array = wsteps[i]
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			var sk := HintService.state_key(cur)
			var lhints: Dictionary = h_levels.get(lid, {}).get("states", {})
			if not lhints.has(sk):
				printerr("FAIL %s step %d: missing hint for state %s" % [lid, i, sk])
				ok = false
				break
			var prev_revealed := {}
			for pid in expected_hidden[lid]:
				prev_revealed[pid] = bool(cur.pieces[pid]["revealed"])

			var tr := PuzzleEngine.transition(cur, act, def)
			if not bool(tr["ok"]):
				printerr("FAIL %s step %d transition: %s" % [lid, i, tr["error"]])
				ok = false
				break
			var nxt: PuzzleState = tr["next_state"]
			var newly_revealed: Array = []
			for ev in tr["events"]:
				if ev.type == PuzzleEvent.PIECE_REVEALED:
					reveal_events_seen += 1
					newly_revealed.append(ev.subject_id)

			if not newly_revealed.is_empty():
				var undone: PuzzleState = history[history.size() - 1]
				for rpid in newly_revealed:
					if bool(undone.pieces[rpid]["revealed"]):
						printerr("FAIL %s step %d: undo state had %s revealed" % [lid, i, rpid])
						ok = false
					if not bool(nxt.pieces[rpid]["revealed"]):
						printerr("FAIL %s step %d: next state did not reveal %s" % [lid, i, rpid])
						ok = false
				var post_solve := SolverV2.solve(def, nxt, 400)
				level_solver["reveals"].append({
					"step": i + 1,
					"revealed": newly_revealed,
					"status": str(post_solve["status"]),
					"explored": int(post_solve.get("explored", 0)),
				})

			for pid in expected_hidden[lid]:
				if bool(nxt.pieces[pid]["revealed"]) and not bool(prev_revealed[pid]):
					var cond_ok := false
					for trig in def.get("triggers", []):
						if str(trig["effect"].get("piece_id", "")) == pid and Conditions.satisfied(trig["when"], nxt):
							cond_ok = true
					if not cond_ok:
						printerr("FAIL %s step %d: %s revealed without trigger condition!" % [lid, i, pid])
						ok = false

			cur = nxt
			history.append(cur.duplicate())

		if not PuzzleEngine.is_won(def, cur):
			printerr("FAIL %s: witness did not win" % lid)
			ok = false
		if reveal_events_seen != (expected_hidden[lid] as Array).size():
			printerr("FAIL %s: expected %d reveal events, got %d" % [lid, expected_hidden[lid].size(), reveal_events_seen])
			ok = false
		solver_report[lid] = level_solver
		print("  PASS  %s: hidden=%s reveals=%d start_solver=%s" % [lid, str(expected_hidden[lid]), reveal_events_seen, str(level_solver["start"])])

	var rf := FileAccess.open("res://docs/pt15d_r2/PT15D_R2_SOLVER_STATES.json", FileAccess.WRITE)
	if rf != null:
		rf.store_string(JSON.stringify(solver_report, "  ") + "\n")
	quit(0 if ok else 1)
