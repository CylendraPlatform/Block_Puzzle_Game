extends SceneTree
## R3-03 Desktop Visual Evidence (windowed SubViewport renders, not device QA).
## Captures all 9 required screens at 360x800, 393x852, and 720x1560 into build/qa/r3_03/.
##   godot --path . --script res://test/shot_campaign_map.gd

const SIZES := [
	{"name": "360x800", "size": Vector2i(360, 800), "insets": Vector4(0, 96, 0, 48)},
	{"name": "393x852", "size": Vector2i(393, 852), "insets": Vector4(0, 100, 0, 56)},
	{"name": "720x1560", "size": Vector2i(720, 1560), "insets": Vector4(0, 56, 0, 0)},
]
const ROOT := "user://r303_shots_store/"
const OUT_DIR := "res://build/qa/r3_03/"

var _shots := 0
var _fails := 0
var _progress: Node

func _ok(c: bool, m: String) -> void:
	if c:
		print("  PASS  ", m)
	else:
		print("  FAIL  ", m)
		_fails += 1

func _rm_tree(path: String) -> void:
	var abs_p := ProjectSettings.globalize_path(path)
	if not DirAccess.dir_exists_absolute(abs_p):
		return
	for d in DirAccess.get_directories_at(abs_p):
		_rm_tree(path.path_join(d) + "/")
	for f in DirAccess.get_files_at(abs_p):
		DirAccess.remove_absolute(abs_p.path_join(f))
	DirAccess.remove_absolute(abs_p)

func _initialize() -> void:
	print("== shot_campaign_map ==")
	_progress = root.get_node("Progress")
	_run()

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_rm_tree(ROOT)
	var old_dir := GameLaunch.campaign_store_dir
	var old_flag := bool(ProjectSettings.get_setting(GameRoute.COMMERCIAL_SETTING, false))
	var old_sim: bool = SafeArea.use_simulation
	var old_insets: Vector4 = SafeArea.simulate_insets
	SafeArea.use_simulation = true

	for sz in SIZES:
		var sname: String = sz["name"]
		var vsize: Vector2i = sz["size"]
		SafeArea.simulate_insets = sz["insets"]
		var vp := SubViewport.new()
		vp.size = vsize
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.gui_embed_subwindows = true
		root.add_child(vp)

		# 1. MainMenu with flag disabled
		ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, false)
		await _snap(vp, "res://scenes/MainMenu.tscn", "%s_01_menu_flag_off.png" % sname)

		# 2. MainMenu with flag enabled
		ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, true)
		await _snap(vp, "res://scenes/MainMenu.tscn", "%s_02_menu_flag_on.png" % sname)

		# 3. CampaignMap fresh
		GameLaunch.campaign_store_dir = ROOT + sname + "_fresh/"
		_progress.reset_commercial_store()
		await _snap(vp, "res://scenes/CampaignMap.tscn", "%s_03_map_fresh.png" % sname)

		# 4. CampaignMap partial (ch1-01=3, ch1-02=2)
		var st = _progress.store_for(CampaignCatalog.COMMERCIAL)
		st.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-01", 0, 3)
		st.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-02", 1, 2)
		await _snap(vp, "res://scenes/CampaignMap.tscn", "%s_04_map_partial.png" % sname)

		# 5. CampaignMap completed
		GameLaunch.campaign_store_dir = ROOT + sname + "_complete/"
		_progress.reset_commercial_store()
		var st_done = _progress.store_for(CampaignCatalog.COMMERCIAL)
		for i in 5:
			st_done.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-%02d" % (i + 1), i, 3 if i < 3 else 2)
		await _snap(vp, "res://scenes/CampaignMap.tscn", "%s_05_map_complete.png" % sname)

		# 6. GameScreen opened from CampaignMap + 7. Victory saved + 8. Save failure + 9. Map after return
		GameLaunch.campaign_store_dir = ROOT + sname + "_flow/"
		_progress.reset_commercial_store()
		GameLaunch.commercial("ch1-01")
		var gs: Node = load("res://scenes/GameScreen.tscn").instantiate()
		vp.add_child(gs)
		while not gs.is_node_ready():
			await process_frame
		await _wait_frames(3)
		_save_vp(vp, "%s_06_game_from_map.png" % sname)

		# Solve ch1-01 -> 7. Victory saved
		var solved := SolverV2.solve(gs._definition, gs._session.state, 50000)
		var witness: Array = solved["witness"]
		for i in witness.size():
			gs._on_commit(witness[i])
			gs._board.reconcile()
			if i < witness.size() - 1:
				gs._session.input_locked = false
				gs._board.set_locked(false)
		gs._process(0.016)
		await _wait_frames(3)
		_save_vp(vp, "%s_07_victory_saved.png" % sname)
		vp.remove_child(gs)
		gs.free()

		# 8. Save failure recovery state
		GameLaunch.commercial("ch1-02")
		var gs_fail: Node = load("res://scenes/GameScreen.tscn").instantiate()
		vp.add_child(gs_fail)
		while not gs_fail.is_node_ready():
			await process_frame
		var fst = _progress.store_for(CampaignCatalog.COMMERCIAL)
		fst._crash_at = "progress_v2.save:open"
		var sol2 := SolverV2.solve(gs_fail._definition, gs_fail._session.state, 50000)
		var w2: Array = sol2["witness"]
		for i in w2.size():
			gs_fail._on_commit(w2[i])
			gs_fail._board.reconcile()
			if i < w2.size() - 1:
				gs_fail._session.input_locked = false
				gs_fail._board.set_locked(false)
		gs_fail._process(0.016)
		fst._crash_at = ""
		await _wait_frames(3)
		_save_vp(vp, "%s_08_save_failure.png" % sname)
		vp.remove_child(gs_fail)
		gs_fail.free()

		# 9. CampaignMap after returning from gameplay
		await _snap(vp, "res://scenes/CampaignMap.tscn", "%s_09_map_after_return.png" % sname)

		root.remove_child(vp)
		vp.free()

	SafeArea.use_simulation = old_sim
	SafeArea.simulate_insets = old_insets
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, old_flag)
	GameLaunch.campaign_store_dir = old_dir
	_progress.reset_commercial_store()
	_rm_tree(ROOT)
	_ok(_shots == 27, "captured all 27 screenshots (9 screens x 3 sizes)")
	print("== done: shots=%d, %d failure(s) ==" % [_shots, _fails])
	quit(1 if _fails > 0 else 0)

func _snap(vp: SubViewport, scene_path: String, file_name: String) -> void:
	var n: Node = load(scene_path).instantiate()
	vp.add_child(n)
	while not n.is_node_ready():
		await process_frame
	await _wait_frames(3)
	_save_vp(vp, file_name)
	vp.remove_child(n)
	n.free()

func _wait_frames(count: int) -> void:
	for _i in count:
		await process_frame

func _save_vp(vp: SubViewport, file_name: String) -> void:
	var img := vp.get_texture().get_image()
	_ok(img != null and img.get_width() > 0, "rendered %s (%dx%d)" % [file_name, img.get_width() if img else 0, img.get_height() if img else 0])
	var out_path := ProjectSettings.globalize_path(OUT_DIR + file_name)
	img.save_png(out_path)
	_shots += 1
