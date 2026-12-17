extends SceneTree
## R3-03 Player-Facing Campaign Map & Main Menu integration tests.
##   godot --headless --path . --script res://test/test_campaign_map.gd

const ROOT := "user://r303_map_test/"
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
	print("== test_campaign_map ==")
	_progress = get_root().get_node("Progress")
	_run()

func _run() -> void:
	_rm_tree(ROOT)
	var old_dir := GameLaunch.campaign_store_dir
	var old_flag := bool(ProjectSettings.get_setting(GameRoute.COMMERCIAL_SETTING, false))
	GameLaunch.campaign_store_dir = ROOT + "campaign/"
	_progress.reset_commercial_store()

	await _main_menu_flag_gating()
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, true)
	await _main_menu_flag_enabled()
	await _campaign_map_states_and_launch()
	await _campaign_map_invalid_catalog_and_reload()

	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, old_flag)
	GameLaunch.campaign_store_dir = old_dir
	_progress.reset_commercial_store()
	GameRoute.navigate_hook = Callable()
	GameLaunch.clear()
	_rm_tree(ROOT)
	print("== done: %d failure(s) ==" % _fails)
	quit(1 if _fails > 0 else 0)

func _find_button(node: Node, text_match: String) -> Button:
	if node is Button and (node as Button).text == text_match:
		return node as Button
	for c in node.get_children():
		var found := _find_button(c, text_match)
		if found != null:
			return found
	return null

func _open_scene(path: String) -> Node:
	var n: Node = load(path).instantiate()
	get_root().add_child(n)
	while not n.is_node_ready():
		await process_frame
	return n

func _close_scene(n: Node) -> void:
	get_root().remove_child(n)
	n.free()

func _main_menu_flag_gating() -> void:
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, false)
	var menu := await _open_scene("res://scenes/MainMenu.tscn")
	_ok(_find_button(menu, "Campaign") == null, "MainMenu hides Campaign when flag is false")
	_ok(_find_button(menu, "Play") != null and _find_button(menu, "Levels") != null, "MainMenu keeps Classic Play and Levels")
	await _close_scene(menu)

func _main_menu_flag_enabled() -> void:
	var menu := await _open_scene("res://scenes/MainMenu.tscn")
	var camp_btn := _find_button(menu, "Campaign")
	_ok(camp_btn != null, "MainMenu shows Campaign when flag is true")
	var routes: Array = []
	GameRoute.navigate_hook = func(p: String) -> void: routes.append(p)
	camp_btn.pressed.emit()
	_ok(routes.size() == 1 and str(routes[0]) == GameRoute.CAMPAIGN_MAP_SCENE, "Campaign button routes to CampaignMap.tscn")
	# Unified Play launches COMMERCIAL (a01), never Classic
	var play_btn := _find_button(menu, "Play Level 1")
	if play_btn == null:
		play_btn = _find_button(menu, "Play")
	_ok(play_btn != null, "MainMenu shows Play when commercial_campaign=true")
	play_btn.pressed.emit()
	var req_play := GameLaunch.take_request()
	_ok(str(req_play["campaign"]) == CampaignCatalog.COMMERCIAL and str(req_play["level_id"]) == "a01", "Unified Play launches COMMERCIAL a01")
	GameRoute.navigate_hook = Callable()
	await _close_scene(menu)

func _campaign_map_states_and_launch() -> void:
	var map := await _open_scene("res://scenes/CampaignMap.tscn")
	_ok(map._level_buttons.size() == 30, "CampaignMap renders all 30 Alpha level nodes")
	_ok(not (map._level_buttons["a01"] as Button).disabled, "fresh: a01 available")
	_ok((map._level_buttons["a02"] as Button).disabled, "fresh: a02 locked")
	_ok(map._resume_id == "a01", "fresh: resume target is a01")

	# Locked level button activation does nothing
	var routes: Array = []
	GameRoute.navigate_hook = func(p: String) -> void: routes.append(p)
	map._on_level_pressed("a02")
	_ok(routes.is_empty(), "locked a02 cannot launch")

	# Complete a01, refresh map -> a02 available, a01 replayable with stars
	var st = _progress.store_for(CampaignCatalog.COMMERCIAL)
	st.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "a01", 0, 3)
	map.refresh()
	_ok(st.stars(CampaignCatalog.COMMERCIAL, "a01") == 3, "a01 records 3/3 best-ever stars")
	_ok(not (map._level_buttons["a01"] as Button).disabled, "completed a01 remains replayable")
	_ok(not (map._level_buttons["a02"] as Button).disabled, "a02 unlocked after a01")
	_ok(map._resume_id == "a02", "resume advances to a02")

	# Resume launches GameScreen with a02
	map._on_resume()
	_ok(routes.size() == 1 and str(routes[0]) == GameRoute.V2_SCENE, "Resume routes to GameScreen.tscn")
	var req := GameLaunch.take_request()
	_ok(str(req["campaign"]) == CampaignCatalog.COMMERCIAL and str(req["level_id"]) == "a02", "Resume sets COMMERCIAL + a02")

	# Complete remaining levels -> completion banner + Replay button
	var all_lvs: Array = CampaignCatalog.build_commercial()["levels"]
	for i in range(1, all_lvs.size()):
		st.record_confirmed_completion(CampaignCatalog.COMMERCIAL, str(all_lvs[i]["id"]), i, 2)
	map.refresh()
	_ok(map._resume_btn.text == "Replay", "all complete switches Resume button to Replay")
	GameRoute.navigate_hook = Callable()
	await _close_scene(map)

func _campaign_map_invalid_catalog_and_reload() -> void:
	var map := await _open_scene("res://scenes/CampaignMap.tscn")
	map._catalog_override = []
	map.refresh()
	_ok(map._status_card.visible and map._resume_btn.disabled, "invalid catalog blocks map safely")
	map._catalog_override = null

	# Reload after stale_conflict
	var st = _progress.store_for(CampaignCatalog.COMMERCIAL)
	st.read_only = true
	map.refresh()
	_ok(map._status_card.visible and map._reload_btn.visible, "read_only store shows recovery banner + Reload")
	map._on_reload_storage()
	_ok(not _progress.store_for(CampaignCatalog.COMMERCIAL).read_only, "Reload button restores writable authoritative store")
	await _close_scene(map)

	await _campaign_map_optional_wording()
	await _real_navigation_and_dev_hiding()

func _campaign_map_optional_wording() -> void:
	# R303-F03: Optional unfinished levels must NOT show "All Available Levels Complete!"
	var prev_dir := GameLaunch.campaign_store_dir
	GameLaunch.campaign_store_dir = "user://campaign_opt_test_%d/" % Time.get_ticks_usec()
	var st = _progress.reload_commercial_store()
	var base_ch: Dictionary = CampaignCatalog.build_commercial()["chapters"][0].duplicate(true)
	var base_levels: Array = (base_ch["levels"] as Array).slice(0, 2)
	base_levels[1] = (base_levels[1] as Dictionary).duplicate(true)
	base_levels[1]["mandatory"] = false
	base_ch["levels"] = base_levels
	var opt_chapters := [base_ch]
	st.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "a01", 0, 3)
	var map := await _open_scene("res://scenes/CampaignMap.tscn")
	map._catalog_override = opt_chapters
	map.refresh()
	var all_labels := _collect_label_texts(map)
	_ok("Mandatory Campaign Complete!" in all_labels and not ("All Available Levels Complete!" in all_labels), "R303-F03: does not claim All Available Levels Complete when optional level is unfinished")
	st.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "a02", 1, 3)
	map.refresh()
	all_labels = _collect_label_texts(map)
	_ok("All Available Levels Complete!" in all_labels, "R303-F03: shows All Available Levels Complete when mandatory and optional levels are all finished")
	await _close_scene(map)
	GameLaunch.campaign_store_dir = prev_dir
	_progress.reload_commercial_store()

func _real_navigation_and_dev_hiding() -> void:
	# R303-F04 + Sec 5 + R304-F02: Real SceneTree navigation & un-bypassable dev-route hiding
	ProjectSettings.set_setting("gameplay/hide_dev_routes", true)
	DevAccess.force = 1
	_ok(not DevAccess.enabled(), "R304-F02: DevAccess.force=1 cannot bypass gameplay/hide_dev_routes=true")
	DevAccess.force = -1
	_ok(not DevAccess.enabled(), "Sec 5: DevAccess.enabled() is false when gameplay/hide_dev_routes=true")
	var menu := await _open_scene("res://scenes/MainMenu.tscn")
	var btns := _find_buttons(menu)
	_ok(btns.has("Campaign") and not btns.has("Editor") and not btns.has("Gate Prototype"), "Sec 5: MainMenu hides dev buttons when hide_dev_routes=true")
	# Real SceneTree transition: MainMenu -> CampaignMap
	btns["Campaign"].pressed.emit()
	await process_frame
	await process_frame
	_ok(current_scene != null and current_scene.scene_file_path == GameRoute.CAMPAIGN_MAP_SCENE, "R303-F04: real transition MainMenu -> CampaignMap")
	if current_scene != null and current_scene.scene_file_path == GameRoute.CAMPAIGN_MAP_SCENE:
		var map_node = current_scene
		if map_node._level_buttons.has("a01"):
			map_node._level_buttons["a01"].pressed.emit()
			await process_frame
			await process_frame
			_ok(current_scene != null and current_scene.scene_file_path == GameRoute.V2_SCENE, "R303-F04: real transition CampaignMap -> GameScreen (a01)")
	ProjectSettings.set_setting("gameplay/hide_dev_routes", false)
	if current_scene != null:
		current_scene.queue_free()
		await process_frame

func _collect_label_texts(node: Node) -> Array:
	var out: Array = []
	if node is Label:
		out.append((node as Label).text)
	for c in node.get_children():
		out.append_array(_collect_label_texts(c))
	return out

func _find_buttons(node: Node) -> Dictionary:
	var out: Dictionary = {}
	if node is Button:
		out[(node as Button).text] = node
	for c in node.get_children():
		out.merge(_find_buttons(c))
	return out
