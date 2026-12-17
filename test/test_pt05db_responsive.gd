extends SceneTree
## PT-05D-B-RV1 Responsive Verification across 320x690, 360x800, 393x873, and 412x915.
## Must run windowed (NOT --headless).

const SIZES := [
	Vector2i(320, 690),
	Vector2i(360, 800),
	Vector2i(393, 873),
	Vector2i(412, 915),
]
const ROOT := "user://test_pt05db_resp/"
var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  %s" % msg)
	else:
		_fails += 1
		print("  FAIL  %s" % msg)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("== test_pt05db_responsive ==")
	var prev_dir := GameLaunch.campaign_store_dir
	var prev_comm := GameRoute.is_commercial_enabled()
	var prev_eng: Variant = ProjectSettings.get_setting(GameRoute.ENGINE_SETTING, GameRoute.LEGACY)
	var prev_hide := bool(ProjectSettings.get_setting("gameplay/hide_dev_routes", false))

	var abs_root := ProjectSettings.globalize_path(ROOT)
	DirAccess.make_dir_recursive_absolute(abs_root)
	var d := DirAccess.open(abs_root)
	if d != null:
		for fn in d.get_files():
			d.remove(fn)
	GameLaunch.campaign_store_dir = ROOT
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, true)
	ProjectSettings.set_setting(GameRoute.ENGINE_SETTING, GameRoute.V2)
	ProjectSettings.set_setting("gameplay/hide_dev_routes", true)
	var prog := root.get_node_or_null("Progress")
	prog.reload_commercial_store()
	prog.reload_economy_store()
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	SafeArea.use_simulation = true
	SafeArea.simulate_insets = Vector4(0, 24, 0, 16)

	for sz in SIZES:
		root.size = sz
		DisplayServer.window_set_size(sz)
		for _i in 10:
			await process_frame
			if root.get_visible_rect().size == Vector2(sz):
				break

		# 1. MainMenu
		var menu: Control = load(GameRoute.MENU_SCENE).instantiate()
		root.add_child(menu)
		await process_frame
		await process_frame
		_ok(menu.size.x == sz.x and menu.size.y == sz.y, "%dx%d MainMenu matches viewport" % [sz.x, sz.y])
		menu.queue_free()
		await process_frame

		# 2. CampaignMap
		var map: Control = load(GameRoute.CAMPAIGN_MAP_SCENE).instantiate()
		root.add_child(map)
		await process_frame
		await process_frame
		_ok(map._world_title_lbl.text == "Sunlit Workshop", "%dx%d CampaignMap World 1 visible" % [sz.x, sz.y])
		map.queue_free()
		await process_frame

		# 3. Standard Gameplay (a01)
		GameLaunch.commercial("a01")
		var gs: Control = load(GameRoute.V2_SCENE).instantiate()
		root.add_child(gs)
		for _f in 6:
			await process_frame
		gs._board._layout()
		var br: Rect2 = gs._board.board_rect()
		var fr: Rect2 = gs._board.frame_rect()
		var cell_px: float = br.size.x / 5.0
		_ok(br.size.x >= 160.0 and gs._board.global_position.y + fr.position.y >= gs._moves.global_position.y and gs._board.global_position.y + fr.end.y <= gs._hint_btn.global_position.y + 4.0,
			"%dx%d Standard a01 board=(%.1fx%.1f) cell=%.1fpx" % [sz.x, sz.y, br.size.x, br.size.y, cell_px])
		print("  MEASURED %dx%d | board=%.1fx%.1f | frame=%.1fx%.1f | cell=%.1fpx" % [sz.x, sz.y, br.size.x, br.size.y, fr.size.x, fr.size.y, cell_px])
		gs.queue_free()
		await process_frame

		# 4. RV5-R1 Locked Gate, Cue Typography & Concise Instruction Card Check (a11 + a27)
		GameLaunch.commercial("a11")
		var gs_lock: Control = load(GameRoute.V2_SCENE).instantiate()
		root.add_child(gs_lock)
		for _f in 6:
			await process_frame
		if gs_lock._board != null and gs_lock._board.gate_notes().size() > 0:
			_ok(gs_lock._gate_card.visible and gs_lock._gate_rows.get_child_count() == gs_lock._board.gate_notes().size(),
				"%dx%d Locked gate renders structured _gate_rows (%d)" % [sz.x, sz.y, gs_lock._gate_rows.get_child_count()])
			_ok(gs_lock._gate_card.global_position.y >= gs_lock._board.global_position.y + gs_lock._board.frame_rect().end.y - 2.0,
				"%dx%d Instruction card stays below board frame" % [sz.x, sz.y])
		_ok(gs_lock._board.CUE_MIN_RADIUS >= 11.0 and gs_lock._board.CUE_MAX_RADIUS >= 24.0,
			"%dx%d Cue max radius >= 24.0 for mobile readability" % [sz.x, sz.y])
		var sample_cnt: String = gs_lock._format_instruction_line("Top door locked until its count reaches 0 (2 left); it counts down once when red block 4 leaves; once when red block 5 leaves.")
		_ok(sample_cnt == "Top door: 2 left — -1 when red block 4 leaves, red block 5 leaves.", "%dx%d Concise counter formatting" % [sz.x, sz.y])
		gs_lock.queue_free()
		await process_frame

	# Unlock a01..a26 in the isolated test store so Level 27 (a27) loads genuinely.
	var comm_store: ProgressStore = prog.store_for(CampaignCatalog.COMMERCIAL)
	var comm_entries: Array = CampaignCatalog.levels(CampaignCatalog.COMMERCIAL)
	for i in comm_entries.size():
		var eid := str(comm_entries[i].get("id", ""))
		if eid == "a27":
			break
		comm_store.record_confirmed_completion(CampaignCatalog.COMMERCIAL, eid, i, 3)

	for sz in SIZES:
		root.size = sz
		DisplayServer.window_set_size(sz)
		for _i in 10:
			await process_frame
			if root.get_visible_rect().size == Vector2(sz):
				break
		GameLaunch.commercial("a27")
		var gs_long: Control = load(GameRoute.V2_SCENE).instantiate()
		root.add_child(gs_long)
		for _f in 6:
			await process_frame
		_ok(gs_long._gate_rows.get_child_count() >= 2 and gs_long._gate_note_box.size.y <= sz.y * gs_long.NOTE_MAX_SHARE + 2.0,
			"%dx%d Level 27 multi-condition instruction card fits within NOTE_MAX_SHARE (rows=%d box_y=%.1f cap=%.1f)" % [sz.x, sz.y, gs_long._gate_rows.get_child_count(), gs_long._gate_note_box.size.y, sz.y * gs_long.NOTE_MAX_SHARE])
		gs_long.queue_free()
		await process_frame

	GameLaunch.campaign_store_dir = prev_dir
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, prev_comm)
	ProjectSettings.set_setting(GameRoute.ENGINE_SETTING, prev_eng)
	ProjectSettings.set_setting("gameplay/hide_dev_routes", prev_hide)
	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
