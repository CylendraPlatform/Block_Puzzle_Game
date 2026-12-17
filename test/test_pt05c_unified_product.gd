extends SceneTree
## PT-05C Unified Product End-to-End Acceptance & Legacy Retirement Test.

const ROOT := "user://test_pt05c/"
var _fails := 0
var _progress: Node

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  %s" % msg)
	else:
		_fails += 1
		print("  FAIL  %s" % msg)

func _rm_tree(abs_dir: String) -> void:
	if not DirAccess.dir_exists_absolute(abs_dir):
		return
	for f in DirAccess.get_files_at(abs_dir):
		DirAccess.remove_absolute(abs_dir + "/" + f)
	for d in DirAccess.get_directories_at(abs_dir):
		_rm_tree(abs_dir + "/" + d)
	DirAccess.remove_absolute(abs_dir)

func _find_buttons(node: Node, out := {}) -> Dictionary:
	if node is Button:
		var b := node as Button
		var key := b.text if b.text != "" else b.tooltip_text
		out[key] = b
	for c in node.get_children():
		_find_buttons(c, out)
	return out

func _find_labels(node: Node, out: Array = []) -> Array:
	if node is Label:
		out.append((node as Label).text)
	for c in node.get_children():
		_find_labels(c, out)
	return out

func _solve_current(gs: Control) -> void:
	var st: PuzzleState = gs._session.state
	var sol: Dictionary = SolverV2.solve(gs._definition, st, 8000, 1500)
	var witness: Array = sol.get("witness", [])
	for i in witness.size():
		gs._on_commit(witness[i])
		gs._board.reconcile()
		if i < witness.size() - 1:
			gs._session.input_locked = false
			gs._board.set_locked(false)
	gs._process(0.016)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("== test_pt05c_unified_product ==")
	var prev_dir := GameLaunch.campaign_store_dir
	var prev_comm := GameRoute.is_commercial_enabled()
	var prev_eng: Variant = ProjectSettings.get_setting(GameRoute.ENGINE_SETTING, GameRoute.LEGACY)
	var prev_hide := bool(ProjectSettings.get_setting("gameplay/hide_dev_routes", false))

	_rm_tree(ProjectSettings.globalize_path(ROOT))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	GameLaunch.campaign_store_dir = ROOT
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, true)
	ProjectSettings.set_setting(GameRoute.ENGINE_SETTING, GameRoute.V2)
	ProjectSettings.set_setting("gameplay/hide_dev_routes", true)

	_progress = root.get_node_or_null("Progress")
	_progress.reload_commercial_store()
	var econ: EconomyStore = _progress.reload_economy_store()
	_ok(econ != null and econ.balance == 100, "1. Fresh unified launch initializes wallet at 100 coins")

	# Legacy & diagnostic launch gates
	_ok(not GameLaunch.gate_proto(), "Legacy gate_proto() blocked when hide_dev_routes=true")
	_ok(not GameLaunch.chapter1(), "Legacy chapter1() blocked when hide_dev_routes=true")
	_ok(not GameLaunch.alpha30_preview(0), "Diagnostic alpha30_preview() blocked when hide_dev_routes=true")
	_ok(not GameLaunch.depth_pilot(0), "Diagnostic depth_pilot() blocked when hide_dev_routes=true")
	_ok(not GameLaunch.advanced_qa(0), "Diagnostic advanced_qa() blocked when hide_dev_routes=true")

	# MainMenu surface check
	var menu: Control = load(GameRoute.MENU_SCENE).instantiate()
	root.add_child(menu)
	await process_frame
	var mbtns := _find_buttons(menu)
	var mlabels := _find_labels(menu)
	_ok(mbtns.has("Play") and mbtns.has("Campaign") and mbtns.has("Shop") and mbtns.has("Settings"), "2. MainMenu shows Play, Campaign, Shop, Settings")
	_ok(not mbtns.has("Levels") and not mbtns.has("Editor") and not mbtns.has("Depth A (6x6)") and not mbtns.has("A: Teach (a03)"), "MainMenu hides Levels and all dev/diagnostic routes")
	_ok("100" in mlabels, "MainMenu displays actual initialized wallet (100)")

	# Play -> GameLaunch.commercial("a01")
	GameRoute.navigate_hook = func(_p: String) -> void: pass
	(mbtns["Play"] as Button).pressed.emit()
	var req := GameLaunch.take_request()
	_ok(str(req["campaign"]) == CampaignCatalog.COMMERCIAL and str(req["level_id"]) == "a01", "3. Play opens a01 in COMMERCIAL campaign")
	GameRoute.navigate_hook = Callable()
	menu.queue_free()
	await process_frame

	# Complete a01 -> 3 stars + 25 coins -> Next -> a02
	GameLaunch.commercial("a01")
	var gs: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(gs)
	await process_frame
	await _solve_current(gs)
	_ok(gs._save_status == "saved" and gs._earned == 3, "4-5. a01 completion saved with 3 stars")
	_ok(_progress.economy().balance == 125, "6. Confirmed coin reward credited (100 -> 125)")
	_ok(gs._win_layer.visible and not gs._next.disabled, "7. Victory modal visible with Next enabled")
	_ok(gs._win_star_row.earned == 3 and gs._win_coins.text == "+25 Coins", "Victory shows 3 earned stars and +25 Coins reward")
	gs._on_next()
	_ok(str(gs._entry.get("id", "")) == "a02", "8. Next opens a02")
	gs.queue_free()
	await process_frame

	# CampaignMap reflects a01 completed, a02 unlocked, 125c wallet, and World 1->2->3 navigation
	var map: Control = load(GameRoute.CAMPAIGN_MAP_SCENE).instantiate()
	root.add_child(map)
	await process_frame
	_ok(map._level_buttons.size() == 30, "9. CampaignMap shows all 30 unified Alpha levels")
	_ok(not (map._level_buttons["a01"] as Button).disabled and not (map._level_buttons["a02"] as Button).disabled and (map._level_buttons["a03"] as Button).disabled, "CampaignMap shows a01/a02 playable and a03 locked")
	_ok(map._resume_id == "a02", "CampaignMap resume target is a02")
	_ok(map._world_title_lbl.text == "Sunlit Workshop" and map._prev_world_btn.disabled and not map._next_world_btn.disabled, "World 1 shows Sunlit Workshop with prev disabled")
	map._switch_world(1)
	_ok(map._world_title_lbl.text == "Coastal Harbor" and map._locked_banner.visible and not map._prev_world_btn.disabled, "World 2 shows Coastal Harbor with locked banner")
	map._switch_world(1)
	_ok(map._world_title_lbl.text == "Twilight Observatory" and map._locked_banner.visible and map._next_world_btn.disabled, "World 3 shows Twilight Observatory with next disabled")

	# Shop displays 125c and purchases Extra Time (-50c -> 75c)
	var shop_overlay := LocalShopModal.open(map)
	await process_frame
	var shop_labels := _find_labels(shop_overlay)
	_ok("Coins: 125" in shop_labels, "10. Shop displays same confirmed wallet (Coins: 125)")
	# Find first "Buy 50c" button (Extra Time)
	var buy_btns: Array[Button] = []
	var queue: Array[Node] = [shop_overlay]
	while not queue.is_empty():
		var cur: Node = queue.pop_front()
		if cur is Button and (cur as Button).text == "Buy 50c":
			buy_btns.append(cur as Button)
		for ch in cur.get_children():
			queue.append(ch)
	_ok(buy_btns.size() == 2, "Shop has 2 booster purchase buttons")
	buy_btns[0].pressed.emit()
	_ok(_progress.economy().balance == 75 and _progress.economy().booster_count(EconomyConfig.BOOSTER_EXTRA_TIME) == 1, "11. Shop purchase debits 50c (75c) and grants Extra Time (1)")
	map.queue_free()
	await process_frame

	# Settings hides dev rows in player build
	var settings_ui := Control.new()
	settings_ui.set_script(load("res://scripts/ui/settings_ui.gd"))
	root.add_child(settings_ui)
	await process_frame
	var set_labels := _find_labels(settings_ui)
	_ok("Sound Effects" in set_labels and "Haptics" in set_labels, "Settings shows Sound Effects and Haptics")
	_ok(not ("Music" in set_labels) and not ("Share Analytics" in set_labels) and not ("Remove Ads (dev simulation, no charge)" in set_labels), "Settings hides Music, Analytics, and Remove Ads simulation")
	settings_ui.queue_free()
	await process_frame

	# Cold restart preserves progress & economy
	var p_reopen: ProgressStore = _progress.reload_commercial_store()
	var e_reopen: EconomyStore = _progress.reload_economy_store()
	_ok(p_reopen.stars(CampaignCatalog.COMMERCIAL, "a01") == 3 and e_reopen.balance == 75 and e_reopen.booster_count(EconomyConfig.BOOSTER_EXTRA_TIME) == 1, "12. Cold restart preserves 3 stars on a01, 75 coins, and 1 Extra Time booster")

	# Restore settings
	GameLaunch.campaign_store_dir = prev_dir
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, prev_comm)
	ProjectSettings.set_setting(GameRoute.ENGINE_SETTING, prev_eng)
	ProjectSettings.set_setting("gameplay/hide_dev_routes", prev_hide)
	_progress.reload_commercial_store()
	_progress.reload_economy_store()
	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
