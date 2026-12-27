extends SceneTree
## PT-15D Campaign & Sequential-Gate Tests (a71-a75):
## - Production defaults unchanged without pt15d_review_enabled
## - World 9 (a71-a75) locked until a70 completed, unlocked after a70 completed
## - CampaignMap navigation for a71-a75
## - All 5 levels a71-a75: 1 open gate at start, partial vs full color completion,
##   exact 1-gate unlock per completed color, Undo, Restart, HintService validity.

const TEST_DIR := "user://test_pt15d_prog/"
var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  %s" % msg)
	else:
		_fails += 1
		push_error("FAIL: %s" % msg)

func _is_open(st: PuzzleState, gid: String) -> bool:
	return str(st.gates.get(gid, {}).get("mode", "")) == "OPEN"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("== test_pt15d_campaign ==")
	var prev_dir := GameLaunch.campaign_store_dir
	var prev_comm := GameRoute.is_commercial_enabled()
	var prev_eng: Variant = ProjectSettings.get_setting(GameRoute.ENGINE_SETTING, GameRoute.LEGACY)
	var prev_pt08 := bool(ProjectSettings.get_setting("gameplay/pt08_campaign_enabled", false))
	var prev_pt15a := bool(ProjectSettings.get_setting("gameplay/pt15a_pilot_enabled", false))
	var prev_pt15c := bool(ProjectSettings.get_setting("gameplay/pt15c_review_enabled", false))
	var prev_pt15d := bool(ProjectSettings.get_setting("gameplay/pt15d_review_enabled", false))
	var prev_hide := bool(ProjectSettings.get_setting("gameplay/hide_dev_routes", false))

	# 1. Production defaults unchanged
	_ok(not prev_pt15d, "Default gameplay/pt15d_review_enabled is false")
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15c_review_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15d_review_enabled", false)
	var prod_comm := CampaignCatalog.build_commercial()
	_ok(bool(prod_comm.get("ok", false)) and (prod_comm.get("chapters", []) as Array).size() == 3,
		"Production default chapters = 3 (got %d)" % (prod_comm.get("chapters", []) as Array).size())

	# 2. Isolated store with pt15d_review_enabled = true -> 9 worlds, 75 levels
	var abs_dir := ProjectSettings.globalize_path(TEST_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var d := DirAccess.open(abs_dir)
	if d != null:
		for fn in d.get_files():
			d.remove(fn)

	GameLaunch.campaign_store_dir = TEST_DIR
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, true)
	ProjectSettings.set_setting(GameRoute.ENGINE_SETTING, GameRoute.V2)
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15c_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15d_review_enabled", true)
	ProjectSettings.set_setting("gameplay/hide_dev_routes", true)
	var prog := root.get_node_or_null("Progress")
	var store: ProgressStore = prog.reload_commercial_store()
	prog.reload_economy_store()

	var cmap: Control = load(GameRoute.CAMPAIGN_MAP_SCENE).instantiate()
	root.add_child(cmap)
	await process_frame
	_ok(cmap._chapters.size() == 9, "CampaignMap exposes 9 worlds (got %d)" % cmap._chapters.size())
	var total_lvls := 0
	for ch in cmap._chapters:
		total_lvls += (ch.get("levels", []) as Array).size()
	_ok(total_lvls == 75, "CampaignMap exposes 75 levels total (got %d)" % total_lvls)
	_ok(not CampaignProgress.is_chapter_unlocked(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "ch-09-sequential-complexity"),
		"World 9 locked before completing a70")
	_ok(not CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a71"),
		"a71 locked before completing a70")

	for i in range(1, 70):
		store.record_completion(CampaignCatalog.COMMERCIAL, "a%02d" % i, i - 1, 3)
	_ok(not CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a71"),
		"a71 still locked after a69 (requires a70)")

	store.record_completion(CampaignCatalog.COMMERCIAL, "a70", 69, 3)
	_ok(CampaignProgress.is_chapter_unlocked(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "ch-09-sequential-complexity"),
		"World 9 unlocks after completing a70")
	_ok(CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a71"),
		"a71 unlocks after completing a70")
	_ok(not CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a72"),
		"a72 stays locked until a71 completed")

	for i in range(71, 75):
		store.record_completion(CampaignCatalog.COMMERCIAL, "a%02d" % i, i - 1, 3)
	cmap.refresh()
	await process_frame
	var nav_targets: Array[String] = []
	GameRoute.navigate_hook = func(path: String) -> void:
		nav_targets.append(path)
	for lid in ["a71", "a72", "a73", "a74", "a75"]:
		nav_targets.clear()
		cmap._on_level_pressed(lid)
		_ok(nav_targets.size() == 1 and nav_targets[0] == GameRoute.V2_SCENE, "CampaignMap _on_level_pressed(%s) routes to GameScreen" % lid)
	GameRoute.navigate_hook = Callable()
	cmap.queue_free()
	await process_frame

	# 3. Verify all 5 levels a71-a75 sequential gate rules, Undo, Restart, HintService
	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15d.json"))
	var h_tbl := HintService.load_table("res://data/hints_pt15d.json")
	for item_v in w_arr:
		var item: Dictionary = item_v
		var lid := str(item["id"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15d/%s.json" % lid))
		var witness: Array = item["witness"]
		var sess := PuzzleSessionV2.open(defn)
		_ok(sess != null and sess.state != null, "%s opens cleanly" % lid)

		var gates: Array = defn["gates"]
		var open_cnt := 0
		for g in gates:
			if _is_open(sess.state, str(g["id"])):
				open_cnt += 1
		_ok(open_cnt == 1 and _is_open(sess.state, str(gates[0]["id"])), "%s starts with exactly 1 open gate (%s)" % [lid, str(gates[0]["id"])])

		var color_totals := {}
		for p in (defn["pieces"] as Array):
			var c := str(p["color"])
			color_totals[c] = int(color_totals.get(c, 0)) + 1
		var p_colors := {}
		for p in (defn["pieces"] as Array):
			p_colors[str(p["id"])] = str(p["color"])
		var exits := {}
		var tested_undo := false

		for i in range(witness.size()):
			var h := HintService.lookup_precomputed(h_tbl, lid, defn, sess.state)
			_ok(str(h.get("status", "")) == "READY", "%s Hint READY at step %d" % [lid, i])
			if str(h.get("status", "")) == "READY":
				var h_act: PuzzleAction = h["action"]
				if h_act.kind == PuzzleAction.EXIT:
					_ok(_is_open(sess.state, h_act.gate_id), "%s Hint never suggests locked gate (%s)" % [lid, h_act.gate_id])

			var w: Array = witness[i]
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			var res := sess.commit(act)
			_ok(bool(res.get("ok", false)), "%s step %d legal" % [lid, i])

			if act.kind == PuzzleAction.EXIT:
				var col := str(p_colors.get(act.piece_id, ""))
				exits[col] = int(exits.get(col, 0)) + 1
				var tot := int(color_totals.get(col, 0))
				var next_gid := ""
				for g in gates:
					var uw: Dictionary = g.get("unlock_when", {})
					if str(uw.get("color", "")) == col:
						next_gid = str(g["id"])
						break
				if next_gid != "":
					if int(exits[col]) < tot:
						_ok(not _is_open(sess.state, next_gid), "%s partial %s (%d/%d) keeps %s locked" % [lid, col, int(exits[col]), tot, next_gid])
					elif int(exits[col]) == tot:
						_ok(_is_open(sess.state, next_gid), "%s full %s (%d/%d) unlocks %s" % [lid, col, int(exits[col]), tot, next_gid])
						if not tested_undo:
							tested_undo = true
							_ok(sess.undo() and not _is_open(sess.state, next_gid), "%s Undo re-locks %s" % [lid, next_gid])
							var re := sess.commit(act)
							_ok(bool(re.get("ok", false)) and _is_open(sess.state, next_gid), "%s re-apply unlocks %s" % [lid, next_gid])

		_ok(sess.is_won(), "%s reaches won state" % lid)
		sess.restart()
		_ok(_is_open(sess.state, str(gates[0]["id"])) and not _is_open(sess.state, str(gates[1]["id"])), "%s Restart restores initial gates" % lid)

	GameLaunch.campaign_store_dir = prev_dir
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, prev_comm)
	ProjectSettings.set_setting(GameRoute.ENGINE_SETTING, prev_eng)
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", prev_pt08)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", prev_pt15a)
	ProjectSettings.set_setting("gameplay/pt15c_review_enabled", prev_pt15c)
	ProjectSettings.set_setting("gameplay/pt15d_review_enabled", prev_pt15d)
	ProjectSettings.set_setting("gameplay/hide_dev_routes", prev_hide)
	prog.reload_commercial_store()
	var d2 := DirAccess.open(abs_dir)
	if d2 != null:
		for fn in d2.get_files():
			d2.remove(fn)

	print("test_pt15d_campaign failures=%d" % _fails)
	quit(0 if _fails == 0 else 1)
