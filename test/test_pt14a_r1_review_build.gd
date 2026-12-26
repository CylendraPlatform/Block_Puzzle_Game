extends SceneTree
## PT-14A-R1 Verification: Confirms normal project defaults remain unchanged, and
## verifies the full in-game route MainMenu -> CampaignMap (Worlds 1-6, a01-a60)
## -> GameScreen for a31, pilot levels (a37,a39,a40,a45,a48,a50), and a60
## inside an isolated test store while preserving normal unlock rules.

const TEST_DIR := "user://test_pt14a_r1/"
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
	print("== test_pt14a_r1_review_build ==")
	# 1. Verify normal project defaults are unchanged
	_ok(str(ProjectSettings.get_setting("gameplay/engine", "legacy")) == "legacy", "Default gameplay/engine remains legacy")
	_ok(not bool(ProjectSettings.get_setting("gameplay/commercial_campaign", false)), "Default gameplay/commercial_campaign remains false")
	_ok(not bool(ProjectSettings.get_setting("gameplay/pt08_campaign_enabled", false)), "Default gameplay/pt08_campaign_enabled remains false")

	# 2. Isolated test store setup (never touch user://)
	var prev_dir := GameLaunch.campaign_store_dir
	var prev_comm := GameRoute.is_commercial_enabled()
	var prev_eng: Variant = ProjectSettings.get_setting(GameRoute.ENGINE_SETTING, GameRoute.LEGACY)
	var prev_pt08 := bool(ProjectSettings.get_setting("gameplay/pt08_campaign_enabled", false))
	var prev_hide := bool(ProjectSettings.get_setting("gameplay/hide_dev_routes", false))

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
	ProjectSettings.set_setting("gameplay/hide_dev_routes", true)
	var prog := root.get_node_or_null("Progress")
	var store: ProgressStore = prog.reload_commercial_store()
	prog.reload_economy_store()

	# 3. Verify MainMenu -> CampaignMap route via navigate_hook
	var nav_targets: Array[String] = []
	GameRoute.navigate_hook = func(path: String) -> void:
		nav_targets.append(path)

	var menu: Control = load(GameRoute.MENU_SCENE).instantiate()
	root.add_child(menu)
	await process_frame
	menu._on_campaign()
	_ok(nav_targets.size() == 1 and nav_targets[0] == GameRoute.CAMPAIGN_MAP_SCENE, "MainMenu Campaign button routes to CampaignMap")
	menu.queue_free()
	await process_frame

	# 4. Load CampaignMap and verify Worlds 1-6 and all 60 levels + normal unlock rules on fresh store
	var cmap: Control = load(GameRoute.CAMPAIGN_MAP_SCENE).instantiate()
	root.add_child(cmap)
	await process_frame
	_ok(cmap._chapters.size() == 6, "CampaignMap exposes 6 worlds (got %d)" % cmap._chapters.size())
	var total_lvls := 0
	for ch in cmap._chapters:
		total_lvls += (ch.get("levels", []) as Array).size()
	_ok(total_lvls == 60, "CampaignMap exposes 60 levels total (got %d)" % total_lvls)
	_ok(CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a01"), "Fresh store: a01 unlocked")
	_ok(not CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a02"), "Fresh store: a02 locked (normal unlock rules preserved)")
	_ok(not CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, cmap._chapters, "a31"), "Fresh store: a31 locked (normal unlock rules preserved)")

	# 5. Unlock sequentially in isolated test store and verify CampaignMap -> GameScreen navigation for 31, pilot levels, 60
	for i in range(1, 60):
		store.record_completion(CampaignCatalog.COMMERCIAL, "a%02d" % i, i - 1, 3)
	cmap.refresh()
	await process_frame

	for lid in ["a31", "a37", "a39", "a40", "a45", "a48", "a50", "a60"]:
		nav_targets.clear()
		cmap._on_level_pressed(lid)
		_ok(nav_targets.size() == 1 and nav_targets[0] == GameRoute.V2_SCENE, "CampaignMap _on_level_pressed(%s) routes to GameScreen" % lid)
		var gs: Control = load(GameRoute.V2_SCENE).instantiate()
		root.add_child(gs)
		await process_frame
		_ok(str(gs._definition.get("id", "")) == lid and gs._board != null, "GameScreen loaded %s cleanly" % lid)
		gs.queue_free()
		await process_frame

	cmap.queue_free()
	await process_frame

	# Cleanup & restore settings
	GameRoute.navigate_hook = Callable()
	GameLaunch.campaign_store_dir = prev_dir
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, prev_comm)
	ProjectSettings.set_setting(GameRoute.ENGINE_SETTING, prev_eng)
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", prev_pt08)
	ProjectSettings.set_setting("gameplay/hide_dev_routes", prev_hide)
	prog.reload_commercial_store()
	prog.reload_economy_store()

	print("test_pt14a_r1_review_build failures=%d" % _fails)
	quit(0 if _fails == 0 else 1)
