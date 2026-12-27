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
		print("SAVED ", path, " ", img.get_size())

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

	var out := ProjectSettings.globalize_path("res://docs/pt15b_r1/screenshots")
	DirAccess.make_dir_recursive_absolute(out)
	var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15b/p15b_01.json"))
	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15b.json"))
	var witness: Array = w_arr[0]["witness"]
	var st: Node = root.get_node_or_null("Settings")
	if st != null:
		st.custom_level = defn
		st.set_meta("pt15b_lab_return", true)

	var scr: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(scr)
	current_scene = scr
	for _f in 6:
		await process_frame
	scr._board._layout()
	print("scr size=", scr.size, " board_pos=", scr._board.global_position, " board_size=", scr._board.size, " board_rect=", scr._board.board_rect())
	print("title_pos=", scr._title.global_position, " title_vis=", scr._title.visible, " gate_note_size=", scr._gate_note.size if scr.get("_gate_note") else Vector2.ZERO)

	await _snap(out.path_join("after_p15b_01.png"))

	var p_colors := {}
	for p in (defn["pieces"] as Array):
		p_colors[str(p["id"])] = str(p["color"])
	var color_totals := {}
	for p in (defn["pieces"] as Array):
		var c := str(p["color"])
		color_totals[c] = int(color_totals.get(c, 0)) + 1
	var exits := {"red": 0, "blue": 0, "green": 0, "yellow": 0}

	for w in witness:
		var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
		scr._session.commit(act)
		if act.kind == PuzzleAction.EXIT:
			var col := str(p_colors.get(act.piece_id, ""))
			exits[col] = int(exits.get(col, 0)) + 1
			if col in ["red", "blue", "green"] and exits[col] == int(color_totals[col]):
				scr._board.show_state(scr._definition, scr._session.state, false)
				scr._refresh()
				var stage_idx := 1 if col == "red" else (2 if col == "blue" else 3)
				await _snap(out.path_join("stage_%d_%s_done.png" % [stage_idx, col]))

	quit(0)
