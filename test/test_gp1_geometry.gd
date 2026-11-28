extends SceneTree
## GP-1 step 2a: the Carved Pearl static board (BoardSkin) on the shared BoardGeometry.
## For prototype levels A, B and C at four board-area sizes (the GameScreen board area on
## 360x800, 393x852 and 411x891 phones, and the Galaxy M31 canvas):
##   1. openings: one per gate, exactly over cells lo..hi with the posts on the cell lines, the
##      frame solid next to every other edge cell and at the corners, no full-edge opening;
##   2. shapes: every frame (lip) and recess polygon triangulates, nothing is dropped;
##   3. touch mapping: every cell centre maps back to its cell, the frame band maps off the board;
##   4. rebuilds: only when the level or the layout changes, never per frame;
##   5. gate alignment through the real input path: every authored solution of A, B and C is
##      played on the skinned view; each exit is one drag through BoardViewV2._gui_input that
##      commits exactly one EXIT through the right gate; from every position on the way, a long
##      drag of a piece that is not lined up with a door commits no EXIT;
##   4b. pieces (step 2b): one sprite per piece whose top face covers exactly its cells, inset
##      only on free sides (seamless joins); it sits on its cell, under the frame lip; a resting
##      sprite is never redrawn; dragging lifts it, release drops it, an exit fades and hides it;
##   6. no skin = the original layout (frame ratio) and no skin layers or piece sprites;
##   7. user:// is unchanged (no progress, save or setting is read or written).
## Reads the design levels only (res://design/gate_proto/levels/, a .gdignore folder).
##   godot --headless --path . --script res://test/test_gp1_geometry.gd

const LEVEL_DIR := "res://design/gate_proto/levels/"
const LEVELS := ["proto_a", "proto_b", "proto_c"]
## Board areas: GameScreen on 360x800, 393x852, 411x891, and the M31 canvas.
const VIEWS := [Vector2(331, 504), Vector2(362, 537), Vector2(378, 561), Vector2(662, 983)]
const EXIT_DIR := {"left": "left", "right": "right", "top": "up", "bottom": "down"}

var _checks := 0
var _failures := 0

func _ok(c: bool, m: String) -> void:
	_checks += 1
	if not c:
		_failures += 1
		print("  FAIL  ", m)

func _initialize() -> void:
	print("== test_gp1_geometry ==")
	var user_before := _user_snapshot()
	var view := BoardViewV2.new()
	view.center_vertically = true
	root.add_child(view)
	view.set_skin(BoardSkin.new(ThemeTokens.carved_pearl()))
	var levels := {}
	for name in LEVELS:
		var defn := _load(name)
		if not defn.is_empty():
			levels[name] = defn
	_ok(levels.size() == 3, "three prototype levels load (%d)" % levels.size())
	if levels.size() != 3:
		quit(_failures)
		return
	var before := _checks
	for name in LEVELS:
		for size in VIEWS:
			_openings(view, levels[name], size, "%s @%s" % [name, size])
	print("  openings, shapes, touch: %d check(s)" % (_checks - before))
	before = _checks
	_rebuilds(view, levels)
	print("  rebuilds: %d check(s)" % (_checks - before))
	before = _checks
	for name in LEVELS:
		for size in [VIEWS[0], VIEWS[3]]:
			_pieces(view, levels[name], size, "%s @%s" % [name, size])
	_piece_motion(view, levels["proto_a"])
	print("  pieces: %d check(s)" % (_checks - before))
	before = _checks
	var committed: Array = []
	var record := func(a: PuzzleAction) -> void: committed.append(a)
	view.commit_requested.connect(record)
	for name in LEVELS:
		for size in [VIEWS[0], VIEWS[3]]:
			_play(view, levels[name], size, committed, "%s @%s" % [name, size])
	view.commit_requested.disconnect(record)
	print("  gate alignment through _gui_input: %d check(s)" % (_checks - before))
	before = _checks
	_unskinned(levels["proto_a"])
	view.set_skin(null)
	_ok(view.geometry.frame_ratio == BoardGeometry.FRAME_RATIO, "removing the skin restores the Classic frame ratio")
	_ok(not view.skin_layers()[0].visible and not view.skin_layers()[1].visible, "removing the skin hides both layers")
	print("  unskinned: %d check(s)" % (_checks - before))
	view.queue_free()
	var user_after := _user_snapshot()
	_ok(user_after == user_before, "user:// unchanged (no progress, save or setting written)")
	if user_after != user_before:
		for line in user_after:
			if not user_before.has(line):
				print("    changed: ", line)
	print("== done: %d check(s), %d failure(s) ==" % [_checks, _failures])
	quit(_failures)

func _load(name: String) -> Dictionary:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(LEVEL_DIR + name + ".json"))
	var loaded := LevelLoader.load_definition(raw if raw is Dictionary else {})
	_ok(bool(loaded.get("ok", false)) and str(loaded.get("source", "")) == "v2", "%s loads as schema v2" % name)
	return loaded.get("definition", {}) if bool(loaded.get("ok", false)) else {}

func _layout(view: BoardViewV2, defn: Dictionary, size: Vector2, state: PuzzleState = null) -> void:
	view.size = size
	view.show_state(defn, state if state != null else PuzzleState.from_definition(defn))
	view._layout()

# ---------------------------------------------------------------- 1-3: openings, shapes, touch

func _openings(view: BoardViewV2, defn: Dictionary, size: Vector2, tag: String) -> void:
	_layout(view, defn, size)
	var g := view.geometry
	var skin := view.skin
	var c := g.cell
	var f := g.frame_band()
	_ok(is_equal_approx(f, c * 0.46), "%s: Pearl frame band is 0.46 cells" % tag)
	var fr := g.frame_rect()
	_ok(fr.position.x >= -0.01 and fr.end.x <= size.x + 0.01 and fr.position.y >= -0.01 and fr.end.y <= size.y + 0.01, "%s: the frame stays inside the view" % tag)
	_ok(skin.bad_polygons == 0, "%s: no shape dropped (%d)" % [tag, skin.bad_polygons])
	_ok(not skin.lip.is_empty() and not skin.recess.is_empty(), "%s: frame and recess built" % tag)
	for poly in skin.lip + skin.recess:
		_ok(not Geometry2D.triangulate_polygon(poly).is_empty(), "%s: a frame / recess polygon triangulates" % tag)
	var gates: Array = defn.get("gates", [])
	_ok(skin.openings.size() == gates.size(), "%s: one opening per gate (%d of %d)" % [tag, skin.openings.size(), gates.size()])
	var inset := c * BoardGeometry.OPENING_INSET
	for side in ["left", "right", "top", "bottom"]:
		var length: int = g.rows if side in ["left", "right"] else g.cols
		var open_cells := {}
		for gate in gates:
			if str(gate["side"]) != side:
				continue
			_ok(int(gate["hi"]) - int(gate["lo"]) + 1 < length, "%s: gate %s is shorter than its edge" % [tag, gate["id"]])
			for i in range(int(gate["lo"]), int(gate["hi"]) + 1):
				open_cells[i] = true
			# Posts on the cell lines: solid on the line itself, open just inside it.
			var lo := float(int(gate["lo"])) * c
			var hi := float(int(gate["hi"]) + 1) * c
			_ok(_is_open(g, skin, side, lo + inset * 2.0), "%s: %s is open just inside its first cell line" % [tag, gate["id"]])
			_ok(_is_open(g, skin, side, hi - inset * 2.0), "%s: %s is open just inside its last cell line" % [tag, gate["id"]])
			_ok(not _is_open(g, skin, side, lo + inset * 0.4), "%s: %s has a post on its first cell line" % [tag, gate["id"]])
			_ok(not _is_open(g, skin, side, hi - inset * 0.4), "%s: %s has a post on its last cell line" % [tag, gate["id"]])
		var opened := 0
		for i in length:
			var is_open := _is_open(g, skin, side, (float(i) + 0.5) * c)
			if is_open:
				opened += 1
			_ok(is_open == open_cells.has(i), "%s: %s edge cell %d is %s" % [tag, side, i, "open" if open_cells.has(i) else "solid frame"])
		_ok(opened < length, "%s: no full-edge opening on the %s edge" % [tag, side])
	for corner in [fr.position + Vector2(f, f) * 0.5, Vector2(fr.end.x - f * 0.5, fr.position.y + f * 0.5), fr.end - Vector2(f, f) * 0.5, Vector2(fr.position.x + f * 0.5, fr.end.y - f * 0.5)]:
		_ok(_in_any(skin.lip, corner), "%s: frame corner %s is solid" % [tag, corner])
	for y in g.rows:
		for x in g.cols:
			var cell := Vector2i(x, y)
			_ok(view.cell_at(view.cell_center(cell)) == cell, "%s: cell %s maps back" % [tag, cell])
	var board := g.board_rect()
	for probe in [Vector2(board.position.x - f * 0.5, board.get_center().y), Vector2(board.end.x + f * 0.5, board.get_center().y), Vector2(board.get_center().x, board.position.y - f * 0.5), Vector2(board.get_center().x, board.end.y + f * 0.5)]:
		var hit := view.cell_at(probe)
		_ok(hit.x < 0 or hit.y < 0 or hit.x >= g.cols or hit.y >= g.rows, "%s: frame band point %s maps off the board" % [tag, probe])

## Whether the frame is cut at `along` pixels along `side`, sampled in the middle of the band.
func _is_open(g: BoardGeometry, skin: BoardSkin, side: String, along: float) -> bool:
	var board := g.board_rect()
	var mid := g.frame_band() * 0.5
	var p: Vector2
	match side:
		"left":
			p = Vector2(board.position.x - mid, board.position.y + along)
		"right":
			p = Vector2(board.end.x + mid, board.position.y + along)
		"top":
			p = Vector2(board.position.x + along, board.position.y - mid)
		_:
			p = Vector2(board.position.x + along, board.end.y + mid)
	return _in_any(skin.recess, p) and not _in_any(skin.lip, p)

func _in_any(polys: Array, p: Vector2) -> bool:
	for poly in polys:
		if Geometry2D.is_point_in_polygon(p, poly):
			return true
	return false

# ---------------------------------------------------------------- 4: rebuilds

func _rebuilds(view: BoardViewV2, levels: Dictionary) -> void:
	_layout(view, levels["proto_a"], VIEWS[1])
	var n := view.skin.rebuilds
	for _i in 30:
		view._process(1.0 / 60.0)
	_ok(view.skin.rebuilds == n, "no rebuild across 30 frames of the same level and size (%d)" % (view.skin.rebuilds - n))
	view.size = VIEWS[2]
	view._layout()
	_ok(view.skin.rebuilds == n + 1, "a resize rebuilds once")
	view.show_state(levels["proto_b"], PuzzleState.from_definition(levels["proto_b"]))
	view._layout()
	view._layout()
	_ok(view.skin.rebuilds == n + 2, "a new level rebuilds once")

# ---------------------------------------------------------------- 4b: pieces (step 2b)

## One sprite per piece; its top face covers exactly the piece's cells, inset only on free
## sides (seamless joins), rounded; it sits on the piece's cell and is lit only when dragged.
func _pieces(view: BoardViewV2, defn: Dictionary, size: Vector2, tag: String) -> void:
	_layout(view, defn, size)
	view._process(0.0)
	var c := view.geometry.cell
	var inset := c * view.skin.tokens.piece_inset
	var sprites := view.piece_sprites()
	var pieces: Array = defn.get("pieces", [])
	_ok(sprites.size() == pieces.size(), "%s: one sprite per piece (%d of %d)" % [tag, sprites.size(), pieces.size()])
	_ok(view.skin.bad_polygons == 0, "%s: no piece shape dropped" % tag)
	for piece in pieces:
		var id := str(piece["id"])
		var body := view.skin.piece_body(id)
		_ok(body.size() >= 3 and not Geometry2D.triangulate_polygon(body).is_empty(), "%s: %s body triangulates" % [tag, id])
		var cells := {}
		for cell in piece["cells"]:
			cells[Vector2i(int(cell[0]), int(cell[1]))] = true
		for cell in cells.keys():
			var centre := (Vector2(cell) + Vector2(0.5, 0.5)) * c
			_ok(Geometry2D.is_point_in_polygon(centre, body), "%s: %s covers cell %s" % [tag, id, cell])
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var edge := centre + Vector2(d) * c * 0.5
				if cells.has(cell + d):
					_ok(Geometry2D.is_point_in_polygon(edge, body), "%s: %s join %s-%s is seamless" % [tag, id, cell, cell + d])
				else:
					var inside := edge - Vector2(d) * (inset + 1.0)
					var outside := edge - Vector2(d) * (inset - 1.0)
					_ok(Geometry2D.is_point_in_polygon(inside, body) and not Geometry2D.is_point_in_polygon(outside, body), "%s: %s free side %s of %s is inset %.1f px" % [tag, id, d, cell, inset])
		var sprite: BoardSkin.PieceSprite = sprites.get(id)
		if sprite == null:
			continue
		var pos := Vector2i(int(piece["pos"][0]), int(piece["pos"][1]))
		_ok(sprite.visible and sprite.position.is_equal_approx(view.geometry.cell_px(pos)), "%s: %s sprite sits on its cell" % [tag, id])
		_ok(not sprite.lifted and sprite.z_index == 0, "%s: %s rests unlifted" % [tag, id])
		_ok(sprite.get_index() < view.skin_layers()[1].get_index() and view.skin_layers()[1].z_index > sprite.z_index, "%s: %s is drawn under the frame lip" % [tag, id])

## Drag, release, exit and rest on proto A: the sprite follows the finger lifted, drops back,
## fades out while exiting, then hides; no sprite redraws while nothing changes.
func _piece_motion(view: BoardViewV2, defn: Dictionary) -> void:
	_layout(view, defn, VIEWS[3])
	view._process(0.0)
	var sprite: BoardSkin.PieceSprite = view.piece_sprites()["red"]
	var draws := sprite.draws
	for _i in 30:
		view._process(1.0 / 60.0)
	_ok(sprite.draws == draws, "a resting piece sprite is not redrawn across 30 frames")
	var start := view.cell_center(Vector2i(1, 0))
	view._gui_input(_touch(start, true))
	view._gui_input(_drag_event(start + Vector2(0, view._cell * 0.6)))
	view._process(1.0 / 60.0)
	_ok(sprite.lifted and sprite.z_index == 1, "the dragged piece is lifted above the others")
	_ok(sprite.position.y > view.geometry.cell_px(Vector2i(1, 0)).y + 1.0, "the dragged sprite follows the finger")
	view._gui_input(_touch(start + Vector2(0, view._cell * 0.6), false))
	view._process(1.0 / 60.0)
	_ok(not sprite.lifted and sprite.z_index == 0, "releasing drops the piece back")
	# Exit: as GameScreen does it, note the exit, install the next state, let time run.
	var state := view.state
	var aligned := PuzzleState.from_definition(defn)
	for item in PuzzleEngine.legal_actions(defn, aligned, "red"):
		var a := item as PuzzleAction
		if a != null and a.kind == PuzzleAction.MOVE and a.landing == Vector2i(1, 2):
			aligned = PuzzleEngine.transition(aligned, a, defn)["next_state"]
	view.show_state(defn, aligned)
	view._process(1.0 / 60.0)
	var exit := _engine_exit(defn, aligned, "red")
	_ok(exit != null, "proto A: red can exit once lined up")
	if exit == null:
		return
	var after: PuzzleState = PuzzleEngine.transition(aligned, exit, defn)["next_state"]
	view.note_exit("red", exit.direction)
	view.show_state(defn, after, true)
	view._process(0.1)
	_ok(sprite.visible and sprite.modulate.a < 1.0 and sprite.modulate.a > 0.0, "the exiting piece fades while it slides out")
	_ok(sprite.position.x > view.geometry.cell_px(Vector2i(1, 2)).x, "the exiting piece slides towards its door")
	for _i in 30:
		view._process(1.0 / 60.0)
	_ok(not sprite.visible, "the piece is hidden once its exit has played")
	view.show_state(defn, state)

# ---------------------------------------------------------------- 5: gate alignment

func _play(view: BoardViewV2, defn: Dictionary, size: Vector2, committed: Array, tag: String) -> void:
	var state := PuzzleState.from_definition(defn)
	var solution: Array = defn.get("authored_metrics", {}).get("solution", [])
	_ok(not solution.is_empty(), "%s: has an authored solution" % tag)
	var exits_done := 0
	for step in solution:
		_misaligned_drags(view, defn, state, size, committed, tag)
		var id := str(step[0])
		if str(step[1]) == "exit":
			var exit := _engine_exit(defn, state, id)
			_ok(exit != null, "%s: engine offers %s's exit" % [tag, id])
			if exit == null:
				return
			committed.clear()
			_drag(view, defn, state, size, id, exit.direction, _max_dist(defn, state, id, exit.direction) + BoardViewV2.EXIT_PAST + 0.4)
			_ok(committed.size() == 1, "%s: %s exit drag commits exactly one action (%d)" % [tag, id, committed.size()])
			if committed.size() != 1:
				return
			var got := committed[0] as PuzzleAction
			_ok(got.kind == PuzzleAction.EXIT and got.piece_id == id and got.direction == exit.direction and got.gate_id == exit.gate_id, "%s: %s exits %s through %s" % [tag, id, exit.direction, exit.gate_id])
			_ok(EXIT_DIR.get(_gate_side(defn, got.gate_id), "") == got.direction, "%s: %s leaves on its gate's side" % [tag, id])
			state = _commit(defn, state, got)
			exits_done += 1
		else:
			var landing := Vector2i(int(step[2][0]), int(step[2][1]))
			var move: PuzzleAction = null
			for item in PuzzleEngine.legal_actions(defn, state, id):
				var a := item as PuzzleAction
				if a != null and a.kind == PuzzleAction.MOVE and a.direction == str(step[1]) and a.landing == landing:
					move = a
			_ok(move != null, "%s: solution move %s %s to %s is legal" % [tag, id, step[1], landing])
			if move == null:
				return
			state = _commit(defn, state, move)
		if state == null:
			return
	_ok(exits_done > 0 and PuzzleEngine.is_won(defn, state), "%s: the solution is played to a win (%d exits)" % [tag, exits_done])

## From `state`, every piece is dragged far towards each side in which the engine offers it no
## exit: no EXIT may be committed.
func _misaligned_drags(view: BoardViewV2, defn: Dictionary, state: PuzzleState, size: Vector2, committed: Array, tag: String) -> void:
	for id in state.pieces.keys():
		if not bool(state.pieces[id]["active"]):
			continue
		for dir in ["left", "right", "up", "down"]:
			var offered := false
			for item in PuzzleEngine.legal_actions(defn, state, id):
				var a := item as PuzzleAction
				if a != null and a.kind == PuzzleAction.EXIT and a.direction == dir:
					offered = true
			if offered:
				continue
			committed.clear()
			_drag(view, defn, state, size, str(id), dir, 7.0)
			var exits := committed.filter(func(a): return (a as PuzzleAction).kind == PuzzleAction.EXIT)
			_ok(exits.is_empty(), "%s: %s dragged %s while not lined up commits no EXIT" % [tag, id, dir])

func _drag(view: BoardViewV2, defn: Dictionary, state: PuzzleState, size: Vector2, id: String, direction: String, cells: float) -> void:
	_layout(view, defn, size, state)
	var offsets: Array = PuzzleEngine._geometry(defn)[id]["offsets"]
	var grab: Vector2i = state.pieces[id]["pos"] + offsets[0]
	var start := view.cell_center(grab)
	var finish := start + Vector2(view._dir(direction)) * view._cell * cells
	view._gui_input(_touch(start, true))
	view._gui_input(_drag_event(start.lerp(finish, 0.5)))
	view._gui_input(_drag_event(finish))
	view._gui_input(_touch(finish, false))

func _engine_exit(defn: Dictionary, state: PuzzleState, id: String) -> PuzzleAction:
	for item in PuzzleEngine.legal_actions(defn, state, id):
		var a := item as PuzzleAction
		if a != null and a.kind == PuzzleAction.EXIT:
			return a
	return null

func _max_dist(defn: Dictionary, state: PuzzleState, id: String, direction: String) -> int:
	var origin: Vector2i = state.pieces[id]["pos"]
	var best := 0
	for item in PuzzleEngine.legal_actions(defn, state, id):
		var a := item as PuzzleAction
		if a != null and a.kind == PuzzleAction.MOVE and a.direction == direction:
			best = maxi(best, absi(a.landing.x - origin.x) + absi(a.landing.y - origin.y))
	return best

func _gate_side(defn: Dictionary, gate_id: String) -> String:
	for gate in defn.get("gates", []):
		if str(gate.get("id", "")) == gate_id:
			return str(gate.get("side", ""))
	return ""

func _commit(defn: Dictionary, state: PuzzleState, action: PuzzleAction) -> PuzzleState:
	var result := PuzzleEngine.transition(state, action, defn)
	_ok(bool(result["ok"]), "engine accepts %s %s" % [action.piece_id, action.direction])
	return result["next_state"] if bool(result["ok"]) else null

# ---------------------------------------------------------------- 6: unskinned

func _unskinned(defn: Dictionary) -> void:
	var plain := BoardViewV2.new()
	root.add_child(plain)
	plain.center_vertically = true
	_layout(plain, defn, VIEWS[1])
	var legacy := BoardGeometry.fit(defn["board"], VIEWS[1], true)
	_ok(plain.skin == null and plain.geometry.frame_ratio == BoardGeometry.FRAME_RATIO, "no skin: Classic frame ratio")
	_ok(plain.geometry.cell == legacy.cell and plain.geometry.origin == legacy.origin, "no skin: layout equals BoardGeometry.fit")
	_ok(plain.skin_layers()[0] == null and plain.get_child_count() == 0 and plain.piece_sprites().is_empty(), "no skin: no skin layers or piece sprites created")
	plain.queue_free()

# ---------------------------------------------------------------- helpers

func _user_snapshot() -> Array:
	var out: Array = []
	_walk("user://", out)
	out.sort()
	return out

func _walk(dir: String, out: Array) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		var path := dir.path_join(f)
		out.append("%s|%d|%d" % [path, FileAccess.get_size(path), FileAccess.get_modified_time(path)])
	for sub in d.get_directories():
		# user://logs holds Godot's own console log, which grows while any script runs.
		if dir == "user://" and sub == "logs":
			continue
		_walk(dir.path_join(sub), out)

func _touch(pos: Vector2, pressed: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.position = pos
	e.pressed = pressed
	return e

func _drag_event(pos: Vector2) -> InputEventScreenDrag:
	var e := InputEventScreenDrag.new()
	e.position = pos
	return e
