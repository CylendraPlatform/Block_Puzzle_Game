extends SceneTree
## PT-06-A Alpha-30 Quality Gate Verification.
## Verifies schema, PuzzleEngine witness replay, HintService digest & initial hint,
## challenge move-budget solvability without boosters, and color_schedule coverage.

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  %s" % msg)
	else:
		_fails += 1
		print("  FAIL  %s" % msg)

func _initialize() -> void:
	print("== test_pt06a_alpha30_quality_gate ==")
	var cat := CampaignCatalog.build_commercial()
	_ok((cat.get("diagnostics", []) as Array).is_empty() and (cat.get("levels", []) as Array).size() == 30, "COMMERCIAL catalog builds 30 levels cleanly")
	_ok((cat.get("chapters", []) as Array).size() == 3, "COMMERCIAL catalog has 3 chapters")

	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_alpha30.json"))
	_ok(w_arr is Array and (w_arr as Array).size() == 30, "witnesses_alpha30.json has 30 entries")
	var w_map := {}
	for item in (w_arr as Array):
		w_map[str(item["id"])] = item

	var h_tbl := HintService.load_table("res://data/hints_alpha30.json")
	_ok(str(h_tbl.get("rules_version", "")) == HintService.RULES_VERSION, "hints_alpha30.json rules_version matches")

	var cycle_count := 0
	var levels: Array = cat.get("levels", [])
	for entry in levels:
		var lid := str(entry["id"])
		var lpath := str(entry["path"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(lpath))
		var vdiags := LevelValidator.validate_v2(defn)
		_ok(vdiags.is_empty(), "%s schema valid" % lid)

		for g in defn.get("gates", []):
			if g is Dictionary and g.has("color_schedule"):
				cycle_count += 1

		var w_item: Dictionary = w_map.get(lid, {})
		var witness: Array = w_item.get("witness", [])
		_ok(not witness.is_empty(), "%s has non-empty solver witness (%d steps)" % [lid, witness.size()])

		var s := PuzzleState.from_definition(defn)
		var hint_res := HintService.lookup_precomputed(h_tbl, lid, defn, s)
		_ok(str(hint_res.get("status", "")) == "READY", "%s initial state has valid HintService hint" % lid)

		var step_ok := true
		for w in witness:
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			var tr := PuzzleEngine.transition(s, act, defn)
			if not bool(tr.get("ok", false)):
				step_ok = false
				break
			s = tr["next_state"]
		_ok(step_ok and PuzzleEngine.is_won(defn, s), "%s witness replays to win via PuzzleEngine" % lid)

		var ch_cfg: Dictionary = entry.get("challenge", {})
		_ok(not bool(ch_cfg.get("hard_fail", false)), "%s mandatory level has hard_fail=false" % lid)
		if int(ch_cfg.get("move_budget", 0)) > 0:
			var mb := int(ch_cfg["move_budget"])
			_ok(witness.size() <= mb, "%s witness (%d) fits move_budget (%d) without boosters" % [lid, witness.size(), mb])

	_ok(cycle_count >= 2, "Alpha-30 includes >=2 color_schedule gates (found %d)" % cycle_count)
	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
