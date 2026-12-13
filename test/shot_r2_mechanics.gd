extends SceneTree
## R2 visual evidence (desktop window, not a device test). Opens the real GameScreen on the
## isolated Chapter 1 route (Carved Pearl board, gate note under the board), loads each advanced
## benchmark level and the unlock_when fixture, plays them through the screen's own commit and
## Undo handlers, and writes build/qa/r2/<size>_<scene>.png at three view sizes.
## Pixel checks: each door's threshold strip is sampled in the captured frame and compared with
## the colour the live state asks for (current phase, locked or open).
## Colour-blind renders (Machado 2009 protanopia, deuteranopia, tritanopia) of the switching and
## unlock_when scenes are written for 393x852 as <size>_<scene>_<cvd>.png.
## Progress and settings go to throwaway user:// paths that are removed at the end; the rest of
## user:// is hashed before and after and must not change.
##   godot --path . --script res://test/shot_r2_mechanics.gd

const R2 := preload("res://test/test_r2_state_rendering.gd")
const SIZES := [
	{"name": "360x800", "size": Vector2i(360, 800), "insets": Vector4(0, 96, 0, 48)},
	{"name": "393x852", "size": Vector2i(393, 852), "insets": Vector4(0, 100, 0, 56)},
	{"name": "720x1560", "size": Vector2i(720, 1560), "insets": Vector4(0, 56, 0, 0)},
]
const CVD_SIZE := "393x852"
const STORE := "user://r2_qa_ch1/"
const SETTINGS := "user://r2_qa_settings.cfg"
const STRIP_TOLERANCE := 0.05
const NO_LANDING := Vector2i(-99, -99)
const SETTLE_SECONDS := 0.8

var _shots := 0
var _checks := 0
var _fails := 0
var _out := ""
var _size_name := ""

func _ok(c: bool, m: String) -> void:
	_checks += 1
	if not c:
		_fails += 1
		print("  FAIL  ", m)
	else:
		print("  PASS  ", m)

func _initialize() -> void:
	print("== shot_r2_mechanics ==")
	var settings := root.get_node("Settings")
	var saved_path: String = settings.save_path
	var saved_dir := GameLaunch.chapter1_store_dir
	var before := _user_digest()
	settings.save_path = SETTINGS
	GameLaunch.chapter1_store_dir = STORE
	SafeArea.use_simulation = true
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	_out = ProjectSettings.globalize_path("res://build/qa/r2")
	DirAccess.make_dir_recursive_absolute(_out)
	for case in SIZES:
		SafeArea.simulate_insets = case["insets"]
		root.size = case["size"]
		DisplayServer.window_set_size(case["size"])
		for _i in 10:
			await process_frame
			if root.get_visible_rect().size == Vector2(case["size"]):
				break
		if root.get_visible_rect().size != Vector2(case["size"]):
			_ok(false, "window is %s, wanted %s" % [root.get_visible_rect().size, case["size"]])
			continue
		_size_name = case["name"]
		await _switching()
		await _counter()
		await _hidden()
		await _unlock_when()
		await _cue_layout()
	settings.save_path = saved_path
	GameLaunch.chapter1_store_dir = saved_dir
	_remove_dir(STORE)
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS + suffix))
	_ok(_user_digest() == before, "the rest of user:// is unchanged")
	print("== screenshots: %d  checks: %d  failures: %d ==" % [_shots, _checks, _fails])
	quit(_fails)

# ------------------------------------------------------------------------------ scenes

func _read(path: String) -> Dictionary:
	var loaded := LevelLoader.load_definition(JSON.parse_string(FileAccess.get_file_as_string(path)))
	_ok(bool(loaded["ok"]), "loads " + path)
	return loaded.get("definition", {})

func _open(defn: Dictionary, title: String) -> Node:
	GameLaunch.chapter1(0)
	var node: Node = load("res://scenes/GameScreen.tscn").instantiate()
	root.add_child(node)
	for _i in 3:
		await process_frame
	node._start(defn)
	node._title.text = title
	await _settle(node)
	return node

## Drains the presentation queue, then lets the exit slide and fades finish.
func _settle(node: Node) -> void:
	node._board.fast_forward()
	await create_timer(SETTLE_SECONDS).timeout
	for _i in 2:
		await process_frame

## Plays an exit of `piece_id` (no landing) or its move to `landing`, through GameScreen._on_commit.
func _play(node: Node, piece_id: String, landing := NO_LANDING) -> void:
	var chosen: PuzzleAction = null
	for a in PuzzleEngine.legal_actions(node._definition, node._session.state, piece_id):
		var action := a as PuzzleAction
		if (landing == NO_LANDING and action.kind == PuzzleAction.EXIT) or (action.kind == PuzzleAction.MOVE and action.landing == landing):
			chosen = action
	_ok(chosen != null, "%s: %s has the action to play" % [_size_name, piece_id])
	if chosen != null:
		node._on_commit(chosen)
	await _settle(node)

func _undo(node: Node) -> void:
	node._on_undo()
	await _settle(node)

func _close(node: Node) -> void:
	node.queue_free()
	await process_frame

func _switching() -> void:
	var node: Node = await _open(_read("res://levels_v2/benchmark_advanced/adv_003.json"), "R2 colour switch")
	await _capture(node, "adv003_phase0", true)
	await _play(node, "red", Vector2i(3, 0))
	await _capture(node, "adv003_phase1", true)
	await _play(node, "red", Vector2i(2, 0))
	await _capture(node, "adv003_phase2", true)
	await _undo(node)
	await _capture(node, "adv003_undo_phase1", false)
	await _close(node)

func _counter() -> void:
	var node: Node = await _open(_read("res://levels_v2/benchmark_advanced/adv_001.json"), "R2 counter gate")
	await _capture(node, "adv001_locked_2", false)
	await _play(node, "r1")
	await _capture(node, "adv001_locked_1", false)
	await _play(node, "r2")
	await _capture(node, "adv001_unlocked", false)
	await _undo(node)
	await _capture(node, "adv001_undo_locked_1", false)
	await _close(node)

func _hidden() -> void:
	var node: Node = await _open(_read("res://levels_v2/benchmark_advanced/adv_002.json"), "R2 hidden block")
	await _capture(node, "adv002_hidden", false)
	await _play(node, "blue")
	await _capture(node, "adv002_revealed", false)
	await _close(node)

func _unlock_when() -> void:
	var node: Node = await _open(R2.UNLOCK_WHEN_LEVEL.duplicate(true), "R2 unlock_when")
	await _capture(node, "unlock_when_start", true)
	await _play(node, "a")
	await _capture(node, "unlock_when_a_left", false)
	await _play(node, "b")
	await _capture(node, "unlock_when_a_b_left", true)
	await _close(node)

## R2-V01: a nested row beside its door, a long nested condition and a five-step counter in
## their compact form, a short row; then a met leaf and Undo.
func _cue_layout() -> void:
	var node: Node = await _open(R2.CUE_LAYOUT_LEVEL.duplicate(true), "R2 cue layout")
	await _capture(node, "cue_layout_start", true)
	await _play(node, "a")
	await _capture(node, "cue_layout_a_left", false)
	await _undo(node)
	await _capture(node, "cue_layout_undo", false)
	await _close(node)

# ------------------------------------------------------------------------------ capture

func _capture(node: Node, scene: String, cvd: bool) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img == null:
		_ok(false, "%s %s: empty frame" % [_size_name, scene])
		return
	_save(img, "%s_%s.png" % [_size_name, scene])
	_check_layout(node, scene)
	# Pieces cast their shadow over the strip of a door they sit next to, so the strip colour
	# is read from a second frame with only the piece layer hidden.
	node._board._piece_clip.visible = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	_check_strips(node, root.get_texture().get_image(), scene)
	node._board._piece_clip.visible = true
	if cvd and _size_name == CVD_SIZE:
		for kind in R2.CVD:
			_save(_simulate(img, R2.CVD[kind]), "%s_%s_%s.png" % [_size_name, scene, kind])

## The real screen's chips: the board-level layout rules (test_r2_state_rendering), and in
## window coordinates every chip clear of the HUD bar and the note, and inside the window.
func _check_layout(node: Node, scene: String) -> void:
	var board: BoardViewV2 = node._board
	var why := R2._layout_problem(board, node._definition)
	_ok(why == "", "%s %s: chips on the band, clear of corners, doors, board and each other, beside their doors %s" % [_size_name, scene, why])
	var xf := board.get_global_transform_with_canvas()
	var hud: Control = node._title.get_parent().get_parent()
	var keep_out := [hud.get_global_rect()]
	if node._gate_note_box.visible:
		keep_out.append(node._gate_note_box.get_global_rect())
		_ok(node._gate_note_box.size.y <= root.get_visible_rect().size.y * node.NOTE_MAX_SHARE + 1.0, "%s %s: note area %.0f px, within its cap (it scrolls past that)" % [_size_name, scene, node._gate_note_box.size.y])
	var window := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	var clear := true
	var chips := 0
	for item in board.cue_plan():
		if not item.has("rect"):
			continue
		chips += 1
		var at: Rect2 = xf * (item["rect"] as Rect2)
		clear = clear and window.encloses(at)
		for area in keep_out:
			clear = clear and not at.intersects(area)
	_ok(clear, "%s %s: %d chips inside the window, clear of the HUD and the note" % [_size_name, scene, chips])

## Each door's threshold strip, sampled in the captured frame, has the colour the live state asks
## for. The door symbol sits over the strip's middle, so the samples are taken a quarter of the
## strip's length either side of it, on its centre line.
func _check_strips(node: Node, img: Image, scene: String) -> void:
	var board: BoardViewV2 = node._board
	var shown := board.shown_state()
	var xf := board.get_global_transform_with_canvas()
	for i in board.skin.thresholds.size():
		var box := Rect2(board.skin.thresholds[i][0], Vector2.ZERO)
		for p in board.skin.thresholds[i]:
			box = box.expand(p)
		var along := Vector2(box.size.x, 0.0) if box.size.x > box.size.y else Vector2(0.0, box.size.y)
		var want := board.skin.live_door_colour(i, node._definition, shown)
		for side in [-0.25, 0.25]:
			var at: Vector2 = xf * (box.get_center() + along * side)
			var px := Vector2i(roundi(at.x), roundi(at.y))
			var inside := Rect2i(Vector2i.ZERO, img.get_size()).has_point(px)
			var got := img.get_pixelv(px) if inside else Color.BLACK
			var diff := maxf(maxf(absf(got.r - want.r), absf(got.g - want.g)), absf(got.b - want.b))
			_ok(inside and diff <= STRIP_TOLERANCE, "%s %s: door %s strip at %s is %s, state wants %s (diff %.3f)" % [_size_name, scene, board.skin.gate_ids[i], px, got.to_html(false), want.to_html(false), diff])

func _save(img: Image, file_name: String) -> void:
	var path := _out.path_join(file_name)
	if img.save_png(path) == OK:
		_shots += 1
		print("  SHOT  ", path)
	else:
		_ok(false, "could not save " + file_name)

## Per-pixel colour-blind simulation with lookup tables for the sRGB transfer curves.
func _simulate(src: Image, m: Array) -> Image:
	var img := src.duplicate() as Image
	img.convert(Image.FORMAT_RGB8)
	var lin := PackedFloat32Array()
	lin.resize(256)
	for v in 256:
		var f := v / 255.0
		lin[v] = f / 12.92 if f <= 0.04045 else pow((f + 0.055) / 1.055, 2.4)
	var steps := 4096
	var enc := PackedByteArray()
	enc.resize(steps + 1)
	for k in steps + 1:
		var f := k / float(steps)
		enc[k] = clampi(roundi((f * 12.92 if f <= 0.0031308 else 1.055 * pow(f, 1.0 / 2.4) - 0.055) * 255.0), 0, 255)
	var data := img.get_data()
	for o in range(0, data.size(), 3):
		var r := lin[data[o]]
		var g := lin[data[o + 1]]
		var b := lin[data[o + 2]]
		for c in 3:
			var row: Array = m[c]
			var v := clampf(row[0] * r + row[1] * g + row[2] * b, 0.0, 1.0)
			data[o + c] = enc[roundi(v * steps)]
	return Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGB8, data)

# ------------------------------------------------------------------------------ user:// guard

func _user_digest() -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	_digest_dir(ctx, "user://")
	return ctx.finish().hex_encode()

## Hashes every user:// file except this script's throwaway paths and engine logs and caches.
func _digest_dir(ctx: HashingContext, dir: String) -> void:
	for f in DirAccess.get_files_at(dir):
		var path := dir.path_join(f)
		if path.begins_with("user://r2_qa_"):
			continue
		ctx.update(path.to_utf8_buffer())
		ctx.update(FileAccess.get_file_as_bytes(path))
	for d in DirAccess.get_directories_at(dir):
		var sub := dir.path_join(d)
		if not sub.begins_with("user://r2_qa_") and not d in ["logs", "shader_cache", "vulkan"]:
			_digest_dir(ctx, sub)

func _remove_dir(dir: String) -> void:
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir.path_join(f)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dir.trim_suffix("/")))
