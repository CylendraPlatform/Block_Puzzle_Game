extends SceneTree
## PT-11: Opening Sequence Difficulty Lab Verification Suite.
## Verifies P11-A and P11-B (schema, BoardSkin + custom ThemeTokens, 0 init exits,
## 0 multicolor gates, PuzzleEngine replay, HintService, PT11Lab.tscn, PT09/PT10/Alpha30 preservation).

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  %s" % msg)
	else:
		_fails += 1
		print("  FAIL  %s" % msg)

func _initialize() -> void:
	print("== test_pt11_lab ==")
	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt11.json"))
	_ok(w_arr is Array and (w_arr as Array).size() == 2, "witnesses_pt11.json has 2 entries")
	var h_tbl := HintService.load_table("res://data/hints_pt11.json")
	_ok(str(h_tbl.get("rules_version", "")) == HintService.RULES_VERSION, "hints_pt11.json rules_version matches")

	var geo := BoardGeometry.new()
	for item in (w_arr as Array):
		var lid := str(item["id"])
		var lpath := str(item["path"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(lpath))
		_ok(LevelValidator.validate_v2(defn).is_empty(), "%s schema valid" % lid)

		var tok := ThemeTokens.pt09_theme(lid)
		_ok(tok != null, "%s has distinct ThemeTokens" % lid)
		if tok != null:
			var skin := BoardSkin.new(tok)
			geo.refit(defn["board"], Vector2(688, 1000), true)
			skin.rebuild(defn, geo)
			_ok(skin.bad_polygons == 0 and skin.fallback_shapes == 0, "%s BoardSkin clean (%s)" % [lid, tok.display_name])

		var multi_gates := 0
		for g in (defn.get("gates", []) as Array):
			if (g.get("accept", []) as Array).size() > 1:
				multi_gates += 1
		_ok(multi_gates == 0, "%s has 0 multicolor gates" % lid)

		var s := PuzzleState.from_definition(defn)
		var init_exits := 0
		for a in PuzzleEngine.legal_actions(defn, s):
			if a.kind == PuzzleAction.EXIT:
				init_exits += 1
		_ok(init_exits == 0, "%s has 0 immediate start exits" % lid)

		var h0 := HintService.lookup_precomputed(h_tbl, lid, defn, s)
		_ok(str(h0.get("status", "")) == "READY", "%s initial HintService READY" % lid)

		var witness: Array = item["witness"]
		var all_ok := true
		for i in range(witness.size()):
			var w: Array = witness[i]
			var hi := HintService.lookup_precomputed(h_tbl, lid, defn, s)
			if str(hi.get("status", "")) != "READY":
				all_ok = false
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			var tr := PuzzleEngine.transition(s, act, defn)
			if not bool(tr.get("ok", false)):
				all_ok = false
				break
			s = tr["next_state"]
		_ok(all_ok and PuzzleEngine.is_won(defn, s), "%s replays all %d moves + hints to win" % [lid, witness.size()])

	_ok((load(GameRoute.PT09_LAB_SCENE) as PackedScene) != null, "PT09Lab.tscn preserved")
	_ok((load(GameRoute.PT10_LAB_SCENE) as PackedScene) != null, "PT10Lab.tscn preserved")
	_ok((load(GameRoute.PT11_LAB_SCENE) as PackedScene) != null, "PT11Lab.tscn loads cleanly")

	ProjectSettings.set_setting("gameplay/pt07_proto_enabled", false)
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", false)
	_ok((CampaignCatalog.build_commercial().get("levels", []) as Array).size() == 30, "Commercial Alpha-30 catalog preserved")

	if _fails == 0:
		print("ALL test_pt11_lab PASSED")
		quit(0)
	else:
		print("FAILED test_pt11_lab (%d failures)" % _fails)
		quit(1)
