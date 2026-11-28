extends SceneTree
## GP-1 step 2d desktop smoke run of the Gate Prototype route (desktop window, not an Android
## device). For 360x800, 393x852 and 411x891: opens the main menu in dev mode, presses "Gate
## Prototype" (a real scene change to GameScreen), and plays A, B and C to their win cards with
## drags sent to the board's _gui_input (the authored solutions), in real time. Saves a shot of
## the dev menu, each level at its start and mid-solution, and each win card to
## build/qa/gp1_step2d/. Every level must be won and every win saved to user://gate_proto/.
## user://gate_proto/ and user://settings.save are restored as found.
##   godot --path . --script res://test/shot_gp1_route.gd

## Phone sizes with the safe-area insets test_layout.gd simulates for them.
const SIZES := [
	{"name": "360x800", "size": Vector2i(360, 800), "insets": Vector4(0, 96, 0, 48)},
	{"name": "393x852", "size": Vector2i(393, 852), "insets": Vector4(0, 100, 0, 56)},
	{"name": "411x891", "size": Vector2i(411, 891), "insets": Vector4(0, 100, 0, 56)},
]
const PROTO := "user://gate_proto/"
const MAX_WAIT := 240

var _shots := 0
var _fails := 0
var _out := ""

func _initialize() -> void:
	print("== shot_gp1_route ==")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	SafeArea.use_simulation = true
	_out = ProjectSettings.globalize_path("res://build/qa/gp1_step2d")
	DirAccess.make_dir_recursive_absolute(_out)
	var settings_bytes := FileAccess.get_file_as_bytes("user://settings.save") if FileAccess.file_exists("user://settings.save") else PackedByteArray()
	var proto_existed := DirAccess.dir_exists_absolute(PROTO)
	var proto_files := {}
	if proto_existed:
		for f in DirAccess.get_files_at(PROTO):
			proto_files[f] = FileAccess.get_file_as_bytes(PROTO + f)
	DevAccess.force = 1
	for case in SIZES:
		_wipe_proto()
		await _run_size(case)
	DevAccess.force = -1
	_wipe_proto()
	if not proto_existed:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PROTO.trim_suffix("/")))
	for name in proto_files.keys():
		var pf := FileAccess.open(PROTO + str(name), FileAccess.WRITE)
		pf.store_buffer(proto_files[name])
		pf.close()
	if not settings_bytes.is_empty():
		var sf := FileAccess.open("user://settings.save", FileAccess.WRITE)
		sf.store_buffer(settings_bytes)
		sf.close()
	print("== screenshots: %d  failures: %d ==" % [_shots, _fails])
	quit(_fails)

func _run_size(case: Dictionary) -> void:
	var px: Vector2i = case["size"]
	var tag: String = case["name"]
	SafeArea.simulate_insets = case["insets"]
	root.size = px
	DisplayServer.window_set_size(px)
	for _i in 10:
		await process_frame
		if root.get_visible_rect().size == Vector2(px):
			break
	change_scene_to_file("res://scenes/MainMenu.tscn")
	var menu := await _scene("MainMenu")
	if menu == null:
		return
	await _settle(4)
	await _shot("%s_menu_dev.png" % tag)
	var button := _find_button(menu, "Gate Prototype")
	if button == null:
		_fail("%s: no Gate Prototype button" % tag)
		return
	button.pressed.emit()
	var screen := await _scene("GameScreen")
	if screen == null:
		return
	await _settle(6)
	for i in 3:
		var letter := String.chr(97 + i)
		if screen._index != i or screen._board.skin == null:
			_fail("%s: level %d not open on the Pearl board (index %d)" % [tag, i, screen._index])
			return
		await _shot("%s_proto_%s_start.png" % [tag, letter])
		var steps: Array = screen._definition.get("authored_metrics", {}).get("solution", [])
		for k in steps.size():
			if not await _play_step(screen, steps[k]):
				_fail("%s: proto %s step %d (%s) was not committed" % [tag, letter, k, steps[k]])
				return
			if k == steps.size() / 2 - 1 or (steps.size() == 2 and k == 0):
				await _shot("%s_proto_%s_mid.png" % [tag, letter])
		for _w in MAX_WAIT:
			if screen._win_layer.visible:
				break
			await process_frame
		if not screen._win_layer.visible or screen._save_status != "saved":
			_fail("%s: proto %s win card %s, save %s" % [tag, letter, screen._win_layer.visible, screen._save_status])
			return
		await _settle(3)
		await _shot("%s_proto_%s_win.png" % [tag, letter])
		print("  WON   %s proto %s in %d moves, stars %d, saved" % [tag, letter, screen._score.moves, screen._earned])
		if i < 2:
			screen._on_next()
			await _settle(6)
	var store := ProgressStore.open(PROTO, 0)
	if store.unlocked(CampaignCatalog.GATE_PROTO) < 3:
		_fail("%s: gate_proto store unlocked %d" % [tag, store.unlocked(CampaignCatalog.GATE_PROTO)])

## One authored step as a drag through the board's input path; true once it is committed and
## the board has unlocked again.
func _play_step(screen: Control, step: Array) -> bool:
	var board: BoardViewV2 = screen._board
	var defn: Dictionary = screen._definition
	var state: PuzzleState = screen._session.state
	var id := str(step[0])
	var offsets: Array = PuzzleEngine._geometry(defn)[id]["offsets"]
	var grab: Vector2i = state.pieces[id]["pos"] + offsets[0]
	var direction := str(step[1])
	var cells := 0.0
	if direction == "exit":
		for item in PuzzleEngine.legal_actions(defn, state, id):
			if (item as PuzzleAction).kind == PuzzleAction.EXIT:
				direction = (item as PuzzleAction).direction
		var max_dist := 0
		for item in PuzzleEngine.legal_actions(defn, state, id):
			var a := item as PuzzleAction
			if a.kind == PuzzleAction.MOVE and a.direction == direction:
				max_dist = maxi(max_dist, absi(a.landing.x - state.pieces[id]["pos"].x) + absi(a.landing.y - state.pieces[id]["pos"].y))
		cells = float(max_dist) + BoardViewV2.EXIT_PAST + 0.4
	else:
		var landing := Vector2i(int(step[2][0]), int(step[2][1]))
		var from: Vector2i = state.pieces[id]["pos"]
		cells = float(absi(landing.x - from.x) + absi(landing.y - from.y))
	var moves_before: int = screen._score.moves
	var start := board.cell_center(grab)
	var finish := start + Vector2(board._dir(direction)) * board._cell * cells
	board._gui_input(_touch(start, true))
	for k in 6:
		board._gui_input(_drag_event(start.lerp(finish, float(k + 1) / 6.0)))
		await process_frame
	board._gui_input(_touch(finish, false))
	for _w in MAX_WAIT:
		await process_frame
		if screen._score.moves > moves_before and not screen._session.input_locked:
			return true
	return screen._score.moves > moves_before

func _scene(name: String) -> Control:
	for _w in MAX_WAIT:
		await process_frame
		var cur := current_scene
		if cur != null and cur.name == name and cur.is_node_ready():
			return cur as Control
	_fail("scene %s did not open (current %s)" % [name, current_scene.name if current_scene else "none"])
	return null

func _settle(frames: int) -> void:
	for _i in frames:
		await process_frame

func _touch(pos: Vector2, pressed: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.position = pos
	e.pressed = pressed
	return e

func _drag_event(pos: Vector2) -> InputEventScreenDrag:
	var e := InputEventScreenDrag.new()
	e.position = pos
	return e

func _find_button(n: Node, text: String) -> Button:
	if n is Button and (n as Button).text == text:
		return n
	for child in n.get_children():
		var found := _find_button(child, text)
		if found != null:
			return found
	return null

func _wipe_proto() -> void:
	if DirAccess.dir_exists_absolute(PROTO):
		for f in DirAccess.get_files_at(PROTO):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(PROTO + f))

func _fail(message: String) -> void:
	print("  FAIL  ", message)
	_fails += 1

func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img == null:
		_fail("empty " + file_name)
		return
	var path := _out.path_join(file_name)
	if img.save_png(path) == OK:
		_shots += 1
		print("  SHOT  ", path)
	else:
		_fail("could not save " + file_name)
