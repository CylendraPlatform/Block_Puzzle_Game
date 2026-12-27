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

	if witness.is_empty():
		scr.queue_free()
		await process_frame
		return

	var p_colors := {}
	var color_totals := {}
	for p in (defn["pieces"] as Array):
		var pid := str(p["id"])
		var c := str(p["color"])
		p_colors[pid] = c
		color_totals[c] = int(color_totals.get(c, 0)) + 1
	var order: Array = []
	for g in (defn["gates"] as Array):
		var acc: Array = g.get("accept", [])
		if not acc.is_empty():
			order.append(str(acc[0]))
	var exits := {}
	var stage := 0

	for w in witness:
		var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
		scr._session.commit(act)
		if act.kind == PuzzleAction.EXIT:
			var col := str(p_colors.get(act.piece_id, ""))
			exits[col] = int(exits.get(col, 0)) + 1
			if stage < 3 and col == str(order[stage]) and int(exits[col]) == int(color_totals[col]):
				stage += 1
				scr._board.show_state(scr._definition, scr._session.state, false)
				scr._refresh()
				await _snap(out.path_join("%s_stage%d.png" % [lid, stage]))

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

	var out := ProjectSettings.globalize_path("res://docs/pt15c/screenshots")
	DirAccess.make_dir_recursive_absolute(out)

	var a65: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15a/a65.json"))
	await _capture_level(a65, [], out, "a65")

	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15c.json"))
	for item_v in w_arr:
		var item: Dictionary = item_v
		var lid := str(item["id"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15c/%s.json" % lid))
		await _capture_level(defn, item["witness"], out, lid)

	quit(0)
