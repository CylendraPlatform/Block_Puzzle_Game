extends SceneTree
## GP-1 step 2a evidence renders: the Carved Pearl static board for prototype levels A, B and C
## (desktop window, not an Android device capture). Writes build/qa/gp1_step2a/<size>_<level>.png
## for 360x800, 393x852, 411x891 and the Galaxy M31 canvas (720x1560), and logs how long each
## board build took. The board sits in the area GameScreen gives it between its top bar and its
## bottom actions; the HUD itself is not drawn here (the route comes in a later step). Reads the
## design levels only; no save, progress or setting is read or written.
##   godot --path . --script res://test/shot_gp1.gd

const LEVEL_DIR := "res://design/gate_proto/levels/"
const LEVELS := ["proto_a", "proto_b", "proto_c"]
const SIZES := [
	{"name": "360x800", "size": Vector2i(360, 800)},
	{"name": "393x852", "size": Vector2i(393, 852)},
	{"name": "411x891", "size": Vector2i(411, 891)},
	{"name": "m31-720x1560", "size": Vector2i(720, 1560)},
]
## Board area inside the window, as fractions of the height (GameScreen's top bar and bottom
## actions take about this much on a phone).
const TOP_FRACTION := 0.17
const BOTTOM_FRACTION := 0.20
const SIDE_MARGIN := 0.04

var _shots := 0
var _fails := 0

func _initialize() -> void:
	print("== shot_gp1 ==")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var out := ProjectSettings.globalize_path("res://build/qa/gp1_step2a")
	DirAccess.make_dir_recursive_absolute(out)
	var tokens := ThemeTokens.carved_pearl()
	var page := ColorRect.new()
	page.color = tokens.page
	root.add_child(page)
	var view := BoardViewV2.new()
	view.center_vertically = true
	view.set_skin(BoardSkin.new(tokens))
	root.add_child(view)
	for case in SIZES:
		var px: Vector2i = case["size"]
		root.size = px
		DisplayServer.window_set_size(px)
		for _i in 10:
			await process_frame
			if root.get_visible_rect().size == Vector2(px):
				break
		if root.get_visible_rect().size != Vector2(px):
			print("  FAIL  window is %s, wanted %s" % [root.get_visible_rect().size, px])
			_fails += 1
			continue
		page.size = Vector2(px)
		var side := px.x * SIDE_MARGIN
		view.position = Vector2(side, px.y * TOP_FRACTION)
		view.size = Vector2(px.x - side * 2.0, px.y * (1.0 - TOP_FRACTION - BOTTOM_FRACTION))
		for level in LEVELS:
			var defn := _load(level)
			if defn.is_empty():
				_fails += 1
				continue
			view.show_state(defn, PuzzleState.from_definition(defn))
			await process_frame
			await process_frame
			print("  BUILD %s %s: %d us, %d ops, cell %.1f px, %d dropped shapes" % [case["name"], level, view.skin.last_build_usec, view.skin.op_count(), view.geometry.cell, view.skin.bad_polygons])
			if view.skin.bad_polygons > 0:
				_fails += 1
			await _shot(out, "%s_%s.png" % [case["name"], level])
		# Mid-drag: proto C's blue T (cells from (1,4)) held and pulled 0.45 cell to the left.
		var proto_c := _load("proto_c")
		view.show_state(proto_c, PuzzleState.from_definition(proto_c))
		await process_frame
		var grab := view.cell_center(Vector2i(2, 4))
		view._gui_input(_touch(grab, true))
		view._gui_input(_drag(grab + Vector2(-view._cell * 0.45, 0)))
		await process_frame
		await process_frame
		await _shot(out, "%s_proto_c_dragging.png" % case["name"])
		view._gui_input(_touch(grab + Vector2(-view._cell * 0.45, 0), false))
		await process_frame
	print("== screenshots: %d  failures: %d ==" % [_shots, _fails])
	quit(_fails)

func _load(level: String) -> Dictionary:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(LEVEL_DIR + level + ".json"))
	var loaded := LevelLoader.load_definition(raw if raw is Dictionary else {})
	if not bool(loaded.get("ok", false)):
		print("  FAIL  %s does not load" % level)
		return {}
	return loaded["definition"]

func _touch(pos: Vector2, pressed: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.position = pos
	e.pressed = pressed
	return e

func _drag(pos: Vector2) -> InputEventScreenDrag:
	var e := InputEventScreenDrag.new()
	e.position = pos
	return e

func _shot(dir: String, file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img == null:
		print("  FAIL  empty ", file_name)
		_fails += 1
		return
	var path := dir.path_join(file_name)
	if img.save_png(path) == OK:
		_shots += 1
		print("  SHOT  ", path, " ", img.get_width(), "x", img.get_height())
	else:
		print("  FAIL  could not save ", file_name)
		_fails += 1
