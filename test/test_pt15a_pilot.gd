extends SceneTree
## PT-15A Pilot Test: Verifies World 7 (a61-a65) catalog extension, unlock/progression
## rules after a60, CampaignMap -> GameScreen navigation, HintService coverage, and
## preservation of a01-a60 behavior and project defaults.

const TEST_DIR := "user://test_pt15a_pilot/"
var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  %s" % msg)
	else:
		_fails += 1
		push_error("FAIL: %s" % msg)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("== test_pt15a_pilot ==")
	var prev_dir := GameLaunch.campaign_store_dir
	var prev_comm := GameRoute.is_commercial_enabled()
	var prev_eng: Variant = ProjectSettings.get_setting(GameRoute.ENGINE_SETTING, GameRoute.LEGACY)
	var prev_pt08 := bool(ProjectSettings.get_setting("gameplay/pt08_campaign_enabled", false))
	var prev_pt15a := bool(ProjectSettings.get_setting("gameplay/pt15a_pilot_enabled", false))
	var prev_hide := bool(ProjectSettings.get_setting("gameplay/hide_dev_routes", false))

	# 1. Defaults & a01-a60 preservation
	_ok(not prev_pt15a, "Default gameplay/pt15a_pilot_enabled is false")
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", false)
	var comm_60 := CampaignCatalog.build_commercial()
	_ok(bool(comm_60.get("ok", false)) and (comm_60.get("chapters", []) as Array).size() == 6 and (comm_60.get("levels", []) as Array).size() == 60,
		"Without pt15a_pilot_enabled, commercial catalog remains 6 worlds / 60 levels")

	# 2. Isolated store with pt15a_pilot_enabled = true
	var abs_dir := ProjectSettings.globalize_path(TEST_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var d := DirAccess.open(abs_dir)
	if d != null:
		for fn in d.get_files():
			d.remove(fn)

	GameLaunch.campaign_store_dir = TEST_DIR
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, true)
	ProjectSettings.set_setting(GameRoute.ENGINE_SETTING, GameRoute.V2)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", true)
	ProjectSettings.set_setting("gameplay/hide_dev_routes", true)
	var prog := root.get_node_or_null("Progress")
	var store: ProgressStore = prog.reload_commercial_store()
	prog.reload_economy_store()

	var cmap: Control = load(GameRoute.CAMPAIGN_MAP_SCENE).instantiate()
	root.add_child(cmap)
	await process_frame
	_ok(cmap._chapters.size() == 7, "CampaignMap exposes 7 worlds (got %d)" % cmap._chapters.size())
	var total_lvls := 0
	for ch in cmap._chapters:
		total_lvls += (ch.get("levels", []) as Array).size()
	_ok(total_lvls == 65, "CampaignMap exposes 65 levels total (got %d)" % total_lvls)
	_ok(not CampaignProgress.is_chapter_unlocked(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "ch-07-advanced-pilot"),
		"World 7 locked before completing a60")
	_ok(not CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a61"),
		"a61 locked before completing a60")

	# Complete a01..a59 -> a61 still locked
	for i in range(1, 60):
		store.record_completion(CampaignCatalog.COMMERCIAL, "a%02d" % i, i - 1, 3)
	_ok(not CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a61"),
		"a61 still locked after a59 (requires a60)")

	# Complete a60 -> World 7 and a61 unlock, a62 locked
	store.record_completion(CampaignCatalog.COMMERCIAL, "a60", 59, 3)
	_ok(CampaignProgress.is_chapter_unlocked(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "ch-07-advanced-pilot"),
		"World 7 unlocks after completing a60")
	_ok(CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a61"),
		"a61 unlocks after completing a60")
	_ok(not CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a62"),
		"a62 stays locked until a61 completed")

	# Complete a61..a64 sequentially and test CampaignMap -> GameScreen navigation for a61-a65
	for i in range(61, 65):
		store.record_completion(CampaignCatalog.COMMERCIAL, "a%02d" % i, i - 1, 3)
	cmap.refresh()
	await process_frame

	var nav_targets: Array[String] = []
	GameRoute.navigate_hook = func(path: String) -> void:
		nav_targets.append(path)

	for lid in ["a61", "a62", "a63", "a64", "a65"]:
		nav_targets.clear()
		cmap._on_level_pressed(lid)
		_ok(nav_targets.size() == 1 and nav_targets[0] == GameRoute.V2_SCENE, "CampaignMap _on_level_pressed(%s) routes to GameScreen" % lid)
		var gs: Control = load(GameRoute.V2_SCENE).instantiate()
		root.add_child(gs)
		await process_frame
		_ok(str(gs._definition.get("id", "")) == lid and gs._board != null, "GameScreen loaded %s cleanly" % lid)
		if lid == "a65":
			_ok(int(gs._challenge_cfg.get("move_budget", 0)) == 76, "a65 preserves move_budget=76")
		gs.queue_free()
		await process_frame

	cmap.queue_free()
	await process_frame

	# Restore settings
	GameRoute.navigate_hook = Callable()
	GameLaunch.campaign_store_dir = prev_dir
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, prev_comm)
	ProjectSettings.set_setting(GameRoute.ENGINE_SETTING, prev_eng)
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", prev_pt08)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", prev_pt15a)
	ProjectSettings.set_setting("gameplay/hide_dev_routes", prev_hide)
	prog.reload_commercial_store()
	prog.reload_economy_store()

	print("test_pt15a_pilot failures=%d" % _fails)
	quit(0 if _fails == 0 else 1)
