extends SceneTree
## R3-02 Commercial Gameplay Integration & Save-State Hardening tests.
## Exercises real GameScreen.tscn lifecycle, feature-flag enforcement, stable-ID launch,
## locked/unknown rejection, truthful save-state UI, Next navigation, and Classic isolation.
##   godot --headless --path . --script res://test/test_commercial_gameplay.gd

const ROOT := "user://r302_gameplay_test/"
var _fails := 0
var _progress: Node

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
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
	print("== test_commercial_gameplay ==")
	_progress = get_root().get_node("Progress")
	_run()

func _run() -> void:
	_rm_tree(ROOT)
	var old_dir := GameLaunch.campaign_store_dir
	var old_flag := bool(ProjectSettings.get_setting(GameRoute.COMMERCIAL_SETTING, false))
	GameLaunch.campaign_store_dir = ROOT + "campaign/"
	_progress.reset_commercial_store()

	await _flag_disabled_blocks_launch()
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, true)
	await _rejects_invalid_and_locked_launches()
	await _end_to_end_win_and_next_navigation()
	await _save_state_ui_outcomes()
	await _r302_review_findings_red()

	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, old_flag)
	GameLaunch.campaign_store_dir = old_dir
	_progress.reset_commercial_store()
	_rm_tree(ROOT)
	print("== done: %d failure(s) ==" % _fails)
	quit(1 if _fails > 0 else 0)

func _open_gs() -> Node:
	var gs: Node = load("res://scenes/GameScreen.tscn").instantiate()
	get_root().add_child(gs)
	while not gs.is_node_ready():
		await process_frame
	return gs

func _close_gs(gs: Node) -> void:
	get_root().remove_child(gs)
	gs.free()

func _flag_disabled_blocks_launch() -> void:
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, false)
	var ok_req: bool = GameLaunch.commercial("a01")
	_ok(not ok_req, "GameLaunch.commercial refuses when feature flag is false")
	var req := GameLaunch.take_request()
	_ok(str(req["campaign"]) == CampaignCatalog.CLASSIC, "refused commercial launch leaves context as CLASSIC")

	# Even if context were forced, GameScreen consumes flag and fails closed
	GameLaunch.campaign = CampaignCatalog.COMMERCIAL
	GameLaunch.level_id = "a01"
	var gs := await _open_gs()
	_ok(gs._session == null, "GameScreen fails closed when commercial_campaign flag is false")
	await _close_gs(gs)

func _rejects_invalid_and_locked_launches() -> void:
	# Empty level_id rejected at launch creation (R302-F03)
	_ok(not GameLaunch.commercial(""), "GameLaunch.commercial('') rejected at request creation")
	GameLaunch.campaign = CampaignCatalog.COMMERCIAL
	GameLaunch.level_id = ""
	var gs0 := await _open_gs()
	_ok(gs0._session == null, "GameScreen rejects empty commercial level_id (no index clamping)")
	await _close_gs(gs0)

	# Unknown level_id
	GameLaunch.commercial("ch1-999")
	var gs1 := await _open_gs()
	_ok(gs1._session == null, "GameScreen rejects unknown commercial level_id")
	await _close_gs(gs1)

	# Locked level a02 on fresh store
	GameLaunch.commercial("a02")
	var gs2 := await _open_gs()
	_ok(gs2._session == null, "GameScreen rejects locked commercial level a02")
	await _close_gs(gs2)

func _solve_current(gs: Node) -> void:
	var lid := str(gs._entry.get("id", ""))
	var tbl := HintService.load_table()
	var st_cur: PuzzleState = gs._session.state
	var witness: Array = []
	var steps := 0
	while not PuzzleEngine.is_won(gs._definition, st_cur) and steps < 50:
		var h := HintService.lookup_precomputed(tbl, lid, gs._definition, st_cur)
		if h["status"] != "READY":
			witness.clear()
			break
		witness.append(h["action"])
		st_cur = PuzzleEngine.transition(st_cur, h["action"], gs._definition)["next_state"]
		steps += 1
	if witness.is_empty():
		var solved := SolverV2.solve(gs._definition, gs._session.state, 50000)
		_ok(str(solved["status"]) == PuzzleEngine.SOLVED, "solver finds solution for %s" % lid)
		witness = solved["witness"]
	else:
		_ok(true, "precomputed hints find solution for %s" % lid)
	for i in witness.size():
		gs._on_commit(witness[i])
		gs._board.reconcile()
		if i < witness.size() - 1:
			gs._session.input_locked = false
			gs._board.set_locked(false)
	gs._process(0.016)

func _end_to_end_win_and_next_navigation() -> void:
	GameLaunch.commercial("a01")
	var gs := await _open_gs()
	_ok(gs._session != null and str(gs._entry.get("id", "")) == "a01", "GameScreen opens a01")
	_ok(int(gs._entry.get("par", 0)) == 4, "a01 par is 4")
	await _solve_current(gs)
	_ok(gs._save_status == "saved", "a01 win saved")
	_ok(gs._win_layer.visible and "3 / 3 Stars" in gs._win_stars.text, "win card shows 3 / 3 Stars")
	_ok(not gs._next.disabled, "Next enabled after a01 saved")

	# Next advances to a02
	gs._on_next()
	_ok(gs._session != null and str(gs._entry.get("id", "")) == "a02", "Next launches authorized a02")
	await _close_gs(gs)

	# Replay completed a01
	GameLaunch.commercial("a01")
	var gs_rep := await _open_gs()
	_ok(gs_rep._session != null and str(gs_rep._entry.get("id", "")) == "a01", "completed a01 remains replayable")
	await _close_gs(gs_rep)

	# Complete ch1-02..ch3-03 in store and test end-of-campaign Next on ch3-04
	var st = _progress.store_for(CampaignCatalog.COMMERCIAL)
	var all_lvs: Array = CampaignCatalog.build_commercial()["levels"]
	for i in range(1, all_lvs.size() - 1):
		st.record_confirmed_completion(CampaignCatalog.COMMERCIAL, str(all_lvs[i]["id"]), i, 3)
	var last_id := str(all_lvs[-1]["id"])
	GameLaunch.commercial(last_id)
	var gs_end := await _open_gs()
	_ok(gs_end._session != null and str(gs_end._entry.get("id", "")) == last_id, "GameScreen opens %s" % last_id)
	await _solve_current(gs_end)
	_ok(gs_end._save_status == "saved", "%s win saved" % last_id)
	var nav_routes: Array = []
	GameRoute.navigate_hook = func(p: String) -> void: nav_routes.append(p)
	gs_end._on_next()
	GameRoute.navigate_hook = Callable()
	_ok(not gs_end._win_layer.visible and "complete" in gs_end._title.text.to_lower(), "Next at end of campaign shows completion state without wrapping")
	_ok(nav_routes.size() == 1 and str(nav_routes[0]) == GameRoute.CAMPAIGN_MAP_SCENE, "Next at end of campaign returns to CampaignMap")
	await _close_gs(gs_end)

func _save_state_ui_outcomes() -> void:
	# 1. Failed save + Retry Save
	var st = _progress.store_for(CampaignCatalog.COMMERCIAL)
	GameLaunch.commercial("a01")
	var gs := await _open_gs()
	st._crash_at = "progress_v2.save:open"
	await _solve_current(gs)
	st._crash_at = ""
	_ok(gs._save_status == "failed", "failed write sets _save_status='failed'")
	_ok(gs._retry.visible and gs._next.disabled and gs._save_note.visible, "failed: Retry visible, Next disabled, note visible")
	gs._on_retry_save()
	_ok(gs._save_status == "saved" and not gs._retry.visible and not gs._next.disabled, "Retry Save recovers to saved and enables Next")
	await _close_gs(gs)

	# 2. Unresolved save
	GameLaunch.commercial("a01")
	var gs_un := await _open_gs()
	st._crash_at = "progress_v2.save:after_tmp"
	st._fail_tmp_cleanup = true
	await _solve_current(gs_un)
	st._crash_at = ""
	st._fail_tmp_cleanup = false
	_ok(gs_un._save_status == "unresolved", "cleanup failure sets _save_status='unresolved'")
	_ok(gs_un._next.disabled and not gs_un._retry.visible and gs_un._save_note.visible, "unresolved: Next disabled, Retry hidden, note visible")
	await _close_gs(gs_un)
	_progress.reset_commercial_store()

	# 3. Read-only newer save
	var ro_dir := ROOT + "ro_camp/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ro_dir))
	var nf := FileAccess.open(ro_dir + "progress_v2.save", FileAccess.WRITE)
	nf.store_string('{"save_version": 99, "seq": 5, "campaigns": {"campaign": {"unlocked": 1, "stars": {"a01": 3}}}}')
	nf.close()
	GameLaunch.campaign_store_dir = ro_dir
	_progress.reset_commercial_store()
	GameLaunch.commercial("a01")
	var gs_ro := await _open_gs()
	await _solve_current(gs_ro)
	_ok(gs_ro._save_status == "read_only", "newer save sets _save_status='read_only'")
	_ok(gs_ro._next.disabled and not gs_ro._retry.visible and gs_ro._save_note.visible, "read_only: Next disabled, Retry hidden, note visible")
	await _close_gs(gs_ro)

func _r302_review_findings_red() -> void:
	# R302-F03: GameLaunch.commercial("") rejected, GameLaunch.clear() exists, GameRoute.go returns Error
	_ok(not GameLaunch.commercial(""), "F03: GameLaunch.commercial('') rejected")
	GameLaunch.commercial("a01")
	GameLaunch.clear()
	_ok(str(GameLaunch.take_request()["campaign"]) == CampaignCatalog.CLASSIC, "F03: GameLaunch.clear() resets to CLASSIC")
	var go_err: Error = GameRoute.go(self, "res://scenes/NonExistent_Scene_XYZ.tscn")
	_ok(go_err != OK, "F03: GameRoute.go returns non-OK Error on missing scene")

	# R302-F01: Progress.reload_commercial_store() recovers after unresolved
	GameLaunch.campaign_store_dir = ROOT + "f01_reload/"
	_progress.reset_commercial_store()
	var st = _progress.store_for(CampaignCatalog.COMMERCIAL)
	st.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "a01", 0, 2)
	st._crash_at = "progress_v2.save:after_tmp"
	st._fail_tmp_cleanup = true
	st.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "a02", 1, 3)
	st._crash_at = ""
	st._fail_tmp_cleanup = false
	_ok(st.read_only, "F01: cached store is read_only after unresolved")
	var reloaded = _progress.reload_commercial_store()
	_ok(reloaded != null and not reloaded.read_only and reloaded.stars(CampaignCatalog.COMMERCIAL, "a01") == 2 and reloaded.stars(CampaignCatalog.COMMERCIAL, "a02") == 0, "F01: reload_commercial_store recovers writable store without promoting .tmp")

	# R302-F02: Confirmation modal Retry button hidden & non-executable on unresolved / read_only, and Leave Anyway skips hidden retry
	GameLaunch.commercial("a01")
	var gs_u := await _open_gs()
	var ust = _progress.store_for(CampaignCatalog.COMMERCIAL)
	ust._crash_at = "progress_v2.save:after_tmp"
	ust._fail_tmp_cleanup = true
	await _solve_current(gs_u)
	ust._crash_at = ""
	ust._fail_tmp_cleanup = false
	gs_u._on_restart()
	_ok(gs_u._confirm_layer.visible, "F02: confirm modal opens on Restart with unresolved save")
	_ok(not gs_u._confirm_retry.visible, "F02: confirm Retry hidden on unresolved")
	var nav_called := false
	gs_u._confirm_action = func() -> void: nav_called = true
	gs_u._on_confirm_retry()
	_ok(not nav_called, "F02: _on_confirm_retry does not execute navigation when unresolved")
	await _close_gs(gs_u)
	_progress.reload_commercial_store()

	# R302-F05: Replay save failure message does not claim unlocked level became locked
	GameLaunch.commercial("a01")
	var gs_rep := await _open_gs()
	var fst = _progress.store_for(CampaignCatalog.COMMERCIAL)
	fst._crash_at = "progress_v2.save:open"
	await _solve_current(gs_rep)
	fst._crash_at = ""
	_ok("previous progress is preserved" in gs_rep._save_note.text.to_lower(), "F05: replay save failure keeps previous progress wording")
	_ok(not ("stays locked" in gs_rep._save_note.text.to_lower()), "F05: replay save failure does not say stays locked")
	await _close_gs(gs_rep)

	# R302-F04: CampaignProgress.completion_state distinguishes chapter_complete vs campaign_complete
	var chs: Array = CampaignCatalog.build_commercial()["chapters"]
	var cs1 := CampaignProgress.completion_state(_progress.store_for(CampaignCatalog.COMMERCIAL), CampaignCatalog.COMMERCIAL, chs, "a01")
	_ok(str(cs1.get("next_level_id", "")) == "a02" and not bool(cs1.get("campaign_complete", true)), "F04: completion_state after a01 has next a02")

	# R303-F01: Obsolete store reference retained across reload_commercial_store() cannot write
	var old_store = _progress.store_for(CampaignCatalog.COMMERCIAL)
	var new_store = _progress.reload_commercial_store()
	_ok(old_store != new_store, "R303-F01: reload returns fresh store instance")
	var old_res: Dictionary = old_store.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "a02", 1, 3)
	_ok(str(old_res.get("status", "")) != "saved" and old_store.read_only, "R303-F01: obsolete store retained across reload cannot overwrite confirmed data")

	# R303-F02: GameScreen._on_next() does not announce 'Chapter complete!' when chapter_complete == false (e.g., replay in now-locked chapter)
	var locked_ch_synth := [
		{"id": "ch0", "title": "Pre", "levels": [{"id": "ch0-01", "title": "Pre 1", "file": "res://levels_v2/chapter1/ch1_01_intro.json", "mandatory": true, "par": 3}]},
		{"id": "ch1", "title": "Chapter 1", "levels": [{"id": "ch1-01", "title": "Intro", "file": "res://levels_v2/chapter1/ch1_01_intro.json", "mandatory": true, "par": 3}, {"id": "ch1-02", "title": "L2", "file": "res://levels_v2/chapter1/ch1_02_pair.json", "mandatory": true, "par": 4}]},
	]
	GameLaunch.commercial("ch1-01")
	var gs_locked := await _open_gs()
	gs_locked._chapters = locked_ch_synth
	gs_locked._recorded = true
	gs_locked._save_status = "saved"
	var routes_f02: Array = []
	GameRoute.navigate_hook = func(p: String) -> void: routes_f02.append(p)
	gs_locked._on_next()
	GameRoute.navigate_hook = Callable()
	_ok(not ("chapter complete" in gs_locked._title.text.to_lower()) and not ("campaign complete" in gs_locked._title.text.to_lower()), "R303-F02: _on_next does not announce Chapter/Campaign complete when chapter_complete is false (got: %s)" % gs_locked._title.text)
	await _close_gs(gs_locked)

	# R304-F01: Changing campaign_store_dir and calling store_for() must invalidate the superseded store
	var prev_cdir := GameLaunch.campaign_store_dir
	var st_a = _progress.store_for(CampaignCatalog.COMMERCIAL)
	GameLaunch.campaign_store_dir = prev_cdir.trim_suffix("/") + "_alt/"
	var st_b = _progress.store_for(CampaignCatalog.COMMERCIAL)
	_ok(st_a != st_b and st_a.read_only, "R304-F01: store_for() replacement invalidates superseded commercial store")
	GameLaunch.campaign_store_dir = prev_cdir
	_progress.reload_commercial_store()
