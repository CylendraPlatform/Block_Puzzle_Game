extends SceneTree
## PT-04 Vertical Slice Verification (14 levels: 6 + 4 + 4 across 3 worlds).

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
		_fails += 1

func _rm_tree(abs_dir: String) -> void:
	if not DirAccess.dir_exists_absolute(abs_dir):
		return
	var d := DirAccess.open(abs_dir)
	if d == null:
		return
	d.list_dir_begin()
	var n := d.get_next()
	while n != "":
		if n != "." and n != "..":
			var p := abs_dir.path_join(n)
			if d.current_is_dir():
				_rm_tree(p)
			else:
				DirAccess.remove_absolute(p)
		n = d.get_next()
	DirAccess.remove_absolute(abs_dir)

func _initialize() -> void:
	print("== test_pt04_vertical_slice ==")
	var comm := CampaignCatalog.build_commercial()
	_ok(bool(comm.get("ok", false)), "commercial catalog valid: %s" % str(comm.get("diagnostics", [])))
	var chs: Array = comm["chapters"]
	var lvs: Array = comm["levels"]
	_ok(chs.size() == 3 and lvs.size() == 30, "30-level Alpha campaign across 3 chapters (got %d chapters, %d levels)" % [chs.size(), lvs.size()])
	_ok((chs[0]["levels"] as Array).size() == 10 and (chs[1]["levels"] as Array).size() == 10 and (chs[2]["levels"] as Array).size() == 10, "10 + 10 + 10 chapter distribution")

	# Verify all 30 levels have precomputed hints that solve via PuzzleEngine
	var tbl := HintService.load_table()
	for entry in lvs:
		var lid := str(entry["id"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(entry["path"])))
		var s := PuzzleState.from_definition(defn)
		var steps := 0
		while not PuzzleEngine.is_won(defn, s) and steps < 50:
			var h := HintService.lookup_precomputed(tbl, lid, defn, s)
			if h["status"] != "READY":
				break
			var tr := PuzzleEngine.transition(s, h["action"], defn)
			if not bool(tr.get("ok", false)):
				break
			s = tr["next_state"]
			steps += 1
		_ok(PuzzleEngine.is_won(defn, s), "%s precomputed hints solve cleanly (%d steps)" % [lid, steps])

	# Verify CampaignMap renders all 14 level buttons + 3 chapter unlock flow
	var iso_dir := "user://test_pt04_slice/"
	_rm_tree(ProjectSettings.globalize_path(iso_dir))
	GameLaunch.campaign_store_dir = iso_dir
	ProjectSettings.set_setting("gameplay/commercial_campaign", true)
	var prog := root.get_node_or_null("Progress")
	var ps: ProgressStore = prog.reload_commercial_store()
	var econ: EconomyStore = prog.reload_economy_store()

	var cm: Control = load(GameRoute.CAMPAIGN_MAP_SCENE).instantiate()
	root.add_child(cm)
	await process_frame
	_ok(cm._level_buttons.size() == 30, "CampaignMap renders all 30 level nodes")
	_ok(not CampaignProgress.is_chapter_unlocked(ps, CampaignCatalog.COMMERCIAL, chs, "ch-02"), "ch-02 initially locked")

	# Clear ch-01 -> unlocks ch-02 and awards +50 chapter bonus
	for i in range(10):
		var lid := "a%02d" % (i + 1)
		ps.record_confirmed_completion(CampaignCatalog.COMMERCIAL, lid, i, 2)
		econ.credit_level_reward(lid, 2)
	_ok(CampaignProgress.is_chapter_unlocked(ps, CampaignCatalog.COMMERCIAL, chs, "ch-02"), "ch-02 unlocks after ch-01 mandatory clear")
	var c1_bonus := econ.credit_chapter_reward("ch-01")
	_ok(c1_bonus["status"] == "ok" and int(c1_bonus["delta"]) == 50, "ch-01 chapter completion awards +50")
	_ok(econ.credit_chapter_reward("ch-01")["status"] == "noop", "ch-01 chapter bonus cannot be double-claimed")

	# Verify a10 authored challenge timer loads on GameScreen
	_ok(GameLaunch.commercial("a10"), "GameLaunch.commercial('a10') succeeds")
	var gs6: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(gs6)
	await process_frame
	await process_frame
	_ok(gs6._timer_label.visible and gs6._timer_label.text == "01:30", "a10 authored 90s timer visible on GameScreen")
	gs6.queue_free()
	await process_frame

	cm.queue_free()
	await process_frame
	ProjectSettings.set_setting("gameplay/commercial_campaign", false)
	GameLaunch.campaign_store_dir = "user://campaign/"
	prog.reset_commercial_store()
	prog.reset_economy_store()
	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
