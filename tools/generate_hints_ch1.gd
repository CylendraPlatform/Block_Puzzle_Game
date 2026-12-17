extends SceneTree
## R5-a Offline Hint Generator for Commercial Chapter 1 (ch1_01..05).
## Produces res://levels_v2/chapter1/hints_ch1.json with verified PuzzleEngine transitions.

func _initialize() -> void:
	print("== generate_hints_ch1 ==")
	var comm := CampaignCatalog.build_commercial()
	if not bool(comm.get("ok", false)):
		push_error("Commercial catalog invalid: %s" % str(comm.get("diagnostics", [])))
		quit(1)
		return
	var out_levels := {}
	for entry in comm["levels"]:
		var lid := str(entry["id"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(entry["path"])))
		var s0 := PuzzleState.from_definition(defn)
		var res := SolverV2.solve(defn, s0, 100000, 30000)
		if str(res.get("status", "")) != PuzzleEngine.SOLVED:
			push_error("Cannot solve %s: %s" % [lid, str(res.get("status", ""))])
			quit(2)
			return
		var witness: Array = res["witness"]
		var states_map := {}
		var cur := s0.duplicate()
		for i in range(witness.size()):
			var act: PuzzleAction = witness[i]
			var sk := HintService.state_key(cur)
			states_map[sk] = {
				"action": HintService.serialize_action(act),
				"steps_to_win": witness.size() - i,
			}
			# Also precompute 1-step legal neighbors from this optimal path state (bounded).
			for alt in PuzzleEngine.legal_actions(defn, cur):
				var tr_alt := PuzzleEngine.transition(cur, alt, defn)
				if not bool(tr_alt.get("ok", false)):
					continue
				var s_alt: PuzzleState = tr_alt["next_state"]
				if PuzzleEngine.is_won(defn, s_alt):
					continue
				var sk_alt := HintService.state_key(s_alt)
				if states_map.has(sk_alt):
					continue
				var sub := SolverV2.solve(defn, s_alt, 3000, 150)
				if str(sub.get("status", "")) == PuzzleEngine.SOLVED and (sub["witness"] as Array).size() > 0:
					var sub_w: Array = sub["witness"]
					states_map[sk_alt] = {
						"action": HintService.serialize_action(sub_w[0]),
						"steps_to_win": sub_w.size(),
					}
			var tr := PuzzleEngine.transition(cur, act, defn)
			if not bool(tr.get("ok", false)):
				push_error("Witness transition failed for %s at step %d" % [lid, i])
				quit(3)
				return
			cur = tr["next_state"]
		out_levels[lid] = {
			"definition_digest": HintService.definition_digest(defn),
			"verified_solution_steps": witness.size(),
			"optimality_status": "PROVEN_OPTIMAL",
			"states": states_map,
		}
		print("  OK  %s: optimal=%d precomputed_states=%d" % [lid, witness.size(), states_map.size()])

	var payload := {
		"rules_version": HintService.RULES_VERSION,
		"generated_by": "tools/generate_hints_ch1.gd",
		"levels": out_levels,
	}
	var f := FileAccess.open(HintService.TABLE_PATH, FileAccess.WRITE)
	if f == null:
		push_error("Failed to write %s" % HintService.TABLE_PATH)
		quit(4)
		return
	f.store_string(JSON.stringify(payload, "  "))
	f.close()
	print("Wrote %s" % HintService.TABLE_PATH)
	quit(0)
