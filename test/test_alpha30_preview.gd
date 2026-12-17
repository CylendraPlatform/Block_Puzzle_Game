extends SceneTree
## PT-05A Alpha 30-Level Preview Route, Isolation & Representative Gameplay Verification.

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
		_fails += 1

func _initialize() -> void:
	print("== test_alpha30_preview ==")
	var cat := CampaignCatalog.build(CampaignCatalog.ALPHA30_PREVIEW)
	_ok((cat["levels"] as Array).size() == 30 and (cat["diagnostics"] as PackedStringArray).is_empty(), "ALPHA30_PREVIEW catalog has 30 valid levels")

	DevAccess.force = 0
	ProjectSettings.set_setting("gameplay/alpha30_preview_enabled", false)
	_ok(not GameLaunch.alpha30_preview(0), "alpha30_preview rejected when DevAccess=0 and alpha30_preview_enabled=false")

	ProjectSettings.set_setting("gameplay/alpha30_preview_enabled", true)
	var w_res: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_alpha30.json"))
	var h_tbl := HintService.load_table("res://data/hints_alpha30.json")
	_ok(str(h_tbl.get("rules_version", "")) == HintService.RULES_VERSION and (h_tbl.get("levels", {}) as Dictionary).size() == 30, "hints_alpha30.json covers all 30 levels")

	for idx in [2, 13, 21, 29]: # a03, a14, a22, a30
		_ok(GameLaunch.alpha30_preview(idx), "GameLaunch.alpha30_preview(%d) allowed" % idx)
		var gs: Control = load(GameRoute.V2_SCENE).instantiate()
		root.add_child(gs)
		await process_frame
		await process_frame
		_ok(gs._campaign == CampaignCatalog.ALPHA30_PREVIEW and gs._session != null, "a%02d opens on GameScreen via ALPHA30_PREVIEW" % (idx + 1))
		_ok(not gs._assist_bar.visible, "a%02d keeps commercial wallet/assist bar hidden" % (idx + 1))
		var witness: Array = w_res[idx]["witness"]
		for w in witness:
			gs._board.set_locked(false)
			gs._session.input_locked = false
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			gs._on_commit(act)
		_ok(gs._session.is_won() and gs._score.moves == witness.size(), "a%02d solves on GameScreen in %d moves" % [idx + 1, witness.size()])
		gs.queue_free()
		await process_frame

	ProjectSettings.set_setting("gameplay/alpha30_preview_enabled", false)
	DevAccess.force = -1
	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
