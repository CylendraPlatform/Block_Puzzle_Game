extends SceneTree
## PT-03 End-to-End UI & Gameplay Integration Test:
## MainMenu -> LocalShopModal -> CampaignMap -> GameScreen (Hint, OI-3 2-star cap, Victory Coins).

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
	print("== test_pt03_ui_integration ==")
	var iso_dir := "user://test_pt03_ui_campaign/"
	_rm_tree(ProjectSettings.globalize_path(iso_dir))
	GameLaunch.campaign_store_dir = iso_dir
	ProjectSettings.set_setting("gameplay/commercial_campaign", true)

	var prog := root.get_node_or_null("Progress")
	_ok(prog != null, "Progress autoload present")
	prog.reload_commercial_store()
	var econ: EconomyStore = prog.reload_economy_store()
	_ok(econ != null and econ.balance == 100, "fresh commercial economy starts at 100 coins")

	# 1. MainMenu shows Coins & Shop
	var mm: Control = load(GameRoute.MENU_SCENE).instantiate()
	root.add_child(mm)
	await process_frame
	_ok(mm.find_children("*", "Button", true, false).any(func(b: Node) -> bool: return (b as Button).text == "Shop"), "MainMenu shows Shop button")
	_ok(mm.find_children("*", "Label", true, false).any(func(l: Node) -> bool: return (l as Label).text == "Coins: 100"), "MainMenu shows real Coins: 100")

	# 2. LocalShopModal purchase Extra Time (+15s) for 50c
	var shop_card := LocalShopModal.open(mm)
	await process_frame
	var buy_btns := shop_card.find_children("*", "Button", true, false).filter(func(b: Node) -> bool: return (b as Button).text.begins_with("Buy"))
	_ok(buy_btns.size() == 2, "LocalShopModal shows 2 booster Buy buttons")
	(buy_btns[0] as Button).emit_signal("pressed")
	await process_frame
	_ok(econ.balance == 50 and econ.booster_count(EconomyConfig.BOOSTER_EXTRA_TIME) == 1, "Shop purchase debits 50c and adds +15s booster (bal=50)")
	mm.queue_free()
	await process_frame

	# 3. CampaignMap shows 50c and Shop
	var cm: Control = load(GameRoute.CAMPAIGN_MAP_SCENE).instantiate()
	root.add_child(cm)
	await process_frame
	_ok(cm._coin_lbl.text == "50c" and cm._shop_btn != null, "CampaignMap shows real 50c balance and Shop")
	cm.queue_free()
	await process_frame

	# 4. GameScreen commercial ch1-01: Hint (30c), untimed booster disabled, OI-3 2-star cap, Victory +15 Coins
	_ok(GameLaunch.commercial("ch1-01"), "GameLaunch.commercial('ch1-01') succeeds")
	var gs: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(gs)
	await process_frame
	await process_frame
	_ok(gs._assist_bar.visible and gs._coin_lbl.text == "50c", "GameScreen assist bar shows 50c")
	_ok(gs._extra_time_btn.disabled and gs._freeze_btn.disabled, "untimed level keeps timed boosters disabled")
	gs._on_hint()
	_ok(econ.balance == 20 and gs._hint_used_in_attempt and gs._assist_note.visible, "Hint debits 30c (bal=20) and shows hint note")
	gs._on_hint()
	_ok(econ.balance == 20, "re-tapping Hint on same state does NOT double-charge")
	# Commit the hinted move -> clears hint note
	var act1: PuzzleAction = gs._active_hint["action"]
	gs._on_commit(act1)
	_ok(not gs._assist_note.visible, "committing move clears stale hint note")
	# Solve ch1-01 with second move
	gs._board.set_locked(false)
	gs._session.input_locked = false
	var next_h := HintService.lookup_precomputed(gs._hint_table, "ch1-01", gs._definition, gs._session.state)
	_ok(next_h["status"] == "READY", "second state of ch1-01 also has precomputed hint")
	gs._on_commit(next_h["action"])
	_ok(gs._session.is_won() and gs._earned == 2, "OI-3: hinted optimal win capped at 2 stars (got %d)" % gs._earned)
	_ok(gs._earned_coins == 15 and econ.balance == 35, "2-star clear awards +15 coins (bal=35)")
	gs._board.reconcile()
	await process_frame
	_ok(gs._win_coins.visible and gs._win_coins.text == "+15 Coins", "Victory modal displays +15 Coins")
	gs.queue_free()
	await process_frame

	ProjectSettings.set_setting("gameplay/commercial_campaign", false)
	GameLaunch.campaign_store_dir = "user://campaign/"
	prog.reset_commercial_store()
	prog.reset_economy_store()
	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
