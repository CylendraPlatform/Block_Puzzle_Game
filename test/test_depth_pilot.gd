extends SceneTree
## PT-04D Depth Pilot Isolated Route, BoardSkin Rendering & Witness Verification.

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
		_fails += 1

func _initialize() -> void:
	print("== test_depth_pilot ==")
	var cat := CampaignCatalog.build(CampaignCatalog.DEPTH_PILOT)
	_ok((cat["levels"] as Array).size() == 3 and (cat["diagnostics"] as PackedStringArray).is_empty(), "DEPTH_PILOT catalog has 3 valid levels")

	DevAccess.force = 0
	ProjectSettings.set_setting("gameplay/depth_pilot_enabled", false)
	_ok(not GameLaunch.depth_pilot(0), "depth_pilot rejected when DevAccess=0 and depth_pilot_enabled=false")

	ProjectSettings.set_setting("gameplay/depth_pilot_enabled", true)
	var py_path := "C:/Users/derma/.gemini/antigravity/brain/f1bd02bd-84fe-4573-99a3-70604ffa36e7/scratch/pt04d_logs/py_witnesses.json"
	var py_res: Array = JSON.parse_string(FileAccess.get_file_as_string(py_path))

	for idx in [0, 1, 2]:
		_ok(GameLaunch.depth_pilot(idx), "GameLaunch.depth_pilot(%d) allowed" % idx)
		var gs: Control = load(GameRoute.V2_SCENE).instantiate()
		root.add_child(gs)
		await process_frame
		await process_frame
		_ok(gs._campaign == CampaignCatalog.DEPTH_PILOT and gs._session != null, "dp-%02d opens on GameScreen via DEPTH_PILOT" % (idx + 1))
		_ok(not gs._assist_bar.visible, "dp-%02d keeps commercial assist/wallet bar hidden" % (idx + 1))
		var witness: Array = py_res[idx]["witness"]
		for w in witness:
			gs._board.set_locked(false)
			gs._session.input_locked = false
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			gs._on_commit(act)
		_ok(gs._session.is_won() and gs._score.moves == witness.size(), "dp-%02d solves on GameScreen in %d moves" % [idx + 1, witness.size()])
		gs.queue_free()
		await process_frame

	ProjectSettings.set_setting("gameplay/depth_pilot_enabled", false)
	DevAccess.force = -1
	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
