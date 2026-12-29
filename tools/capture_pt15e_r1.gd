extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _snap(path: String) -> void:
	for _i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img != null:
		img.save_png(path)
		print("SAVED ", path)

func _capture_level(defn: Dictionary, witness: Array, out: String, lid: String) -> void:
	var st: Node = root.get_node_or_null("Settings")
	if st != null:
		st.custom_level = defn
	var scr: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(scr)
	current_scene = scr
	for _f in 6:
		await process_frame
	scr._board.set_skin(BoardSkin.new(ThemeRegistry.resolve("carved_pearl")))
	scr._title.text = "Level %s" % lid.substr(1)
	scr._board._layout()
	await _snap(out.path_join("%s_start.png" % lid))

	var total := witness.size()
	var checkpoints := [maxi(1, total / 3), maxi(2, (2 * total) / 3), maxi(3, total - 2)]
	var cap_idx := 0
	for i in total:
		var w: Array = witness[i]
		var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
		scr._session.commit(act)
		if cap_idx < checkpoints.size() and i + 1 == checkpoints[cap_idx]:
			cap_idx += 1
			scr._board.show_state(scr._definition, scr._session.state, false)
			scr._refresh()
			await _snap(out.path_join("%s_stage%d.png" % [lid, cap_idx]))

	scr.queue_free()
	await process_frame

func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	SafeArea.use_simulation = true
	SafeArea.simulate_insets = Vector4(0, 24, 0, 16)
	var sz := Vector2i(393, 873)
	root.size = sz
	DisplayServer.window_set_size(sz)
	for _i in 10:
		await process_frame
		if root.get_visible_rect().size == Vector2(sz):
			break

	var out := ProjectSettings.globalize_path("res://docs/pt15e_r1/screenshots")
	DirAccess.make_dir_recursive_absolute(out)

	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15e.json"))
	for item_v in w_arr:
		var item: Dictionary = item_v
		var lid := str(item["id"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15e/%s.json" % lid))
		await _capture_level(defn, item["witness"], out, lid)

	quit(0)
