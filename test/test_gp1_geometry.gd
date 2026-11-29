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
##      sprite is never redrawn; dragging lifts it, release drops it, an exit hides it;
##   4c. feedback (step 2c): sprites are cropped to the frame and every authored exit ends fully
##      cropped and pulses its own door; the aligned threshold lights only for a door the dragged
##      piece can use; a press into an obstacle gives a little and bumps; a released move eases
##      on from the finger; a winning exit pulses every door and holds the transition until done;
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
		for size in VIEWS:
			_pieces(view, levels[name], size, "%s @%s" % [name, size])
	_piece_motion(view, levels["proto_a"], levels["proto_c"])
	_outline_sweep(levels)
	_piece_build_sweep(levels)
	_piece_fallback()
	for name in LEVELS:
		_pulse_once(view, levels[name], name)
	_flash_layer(view, levels["proto_a"])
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
		_ok(sprite.visible and view.sprite_origin(id).is_equal_approx(view.geometry.cell_px(pos)), "%s: %s sprite sits on its cell" % [tag, id])
		_ok(not sprite.lifted, "%s: %s rests unlifted" % [tag, id])
		var clip := sprite.get_parent() as Control
		_ok(clip != null and clip.get_index() < view.skin_layers()[1].get_index(), "%s: %s is drawn under the frame lip (child order)" % [tag, id])
		# Layering is child order only: a z_index would rank over GameScreen's modal cards.
		_ok(sprite.z_index == 0 and clip != null and clip.z_index == 0 and view.skin_layers()[1].z_index == 0 and view._fx.z_index == 0, "%s: %s and the board layers use no z_index" % [tag, id])
		_ok(clip != null and clip.clip_contents and clip.mouse_filter == Control.MOUSE_FILTER_IGNORE and view.piece_clip_rect().is_equal_approx(view.frame_rect()), "%s: %s is cropped to the frame and takes no input" % [tag, id])

## Drag, release, exit and rest on proto A: the sprite follows the finger lifted, drops back,
## fades out while exiting, then hides; no sprite redraws while nothing changes.
func _piece_motion(view: BoardViewV2, defn: Dictionary, crowded: Dictionary) -> void:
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
	_ok(sprite.lifted and sprite.z_index == 0 and sprite.get_index() == sprite.get_parent().get_child_count() - 1, "the dragged piece is lifted and drawn last among the pieces")
	_ok(view.sprite_origin("red").y > view.geometry.cell_px(Vector2i(1, 0)).y + 1.0, "the dragged sprite follows the finger")
	view._gui_input(_touch(start + Vector2(0, view._cell * 0.6), false))
	view._process(1.0 / 60.0)
	_ok(not sprite.lifted, "releasing drops the piece back")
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
	var pulsed: Array = []
	var on_pulse := func(gid: String) -> void: pulsed.append(gid)
	view.door_pulsed.connect(on_pulse)
	view.note_exit("red", exit.direction)
	view.show_state(defn, after, true)
	view._process(0.1)
	_ok(sprite.visible and sprite.modulate.a == 1.0, "the exiting piece stays opaque (it is cropped, not faded)")
	_ok(view.sprite_origin("red").x > view.geometry.cell_px(Vector2i(1, 2)).x, "the exiting piece slides towards its door")
	_ok(view.transition_active(), "a winning exit holds the transition for the win presentation")
	for _i in 30:
		view._process(1.0 / 60.0)
	_ok(not sprite.visible, "the piece is hidden once its exit has played")
	_ok(pulsed.size() >= 1 and pulsed[0] == exit.gate_id, "the exit pulses its own door first (%s)" % [pulsed])
	var gates: int = view.skin.gate_ids.size()
	for _i in 60:
		view._process(1.0 / 60.0)
	# One pulse per door per event: the exit pulses its door; the win pulses every other door and
	# never the exit's door a second time (no double haptic tick).
	_ok(pulsed.size() == gates and pulsed.count(exit.gate_id) == 1, "the win pulses every door once, the exit's door not twice (%s, %d doors)" % [pulsed, gates])
	_ok(not view.transition_active() and view.active_pulses().is_empty(), "the win presentation ends (transition released, no pulse left)")
	view.door_pulsed.disconnect(on_pulse)
	view.show_state(defn, state)
	_feedback(view, defn, aligned)
	var start_c := PuzzleState.from_definition(crowded)
	_press(view, crowded, start_c)
	_eased_release(view, crowded, start_c)

## Step 2c aligned hint on proto A: the aligned door's threshold lights only while the dragged
## piece can leave through it, and goes off on another axis or on release.
func _feedback(view: BoardViewV2, defn: Dictionary, aligned: PuzzleState) -> void:
	view.show_state(defn, aligned)
	view._process(1.0 / 60.0)
	var exit := _engine_exit(defn, aligned, "red")
	var grab := view.cell_center(Vector2i(aligned.pieces["red"]["pos"]))
	view._gui_input(_touch(grab, true))
	view._process(BoardViewV2.ALIGN_FADE * 0.5)
	var half := float(view.alignment().get(exit.gate_id, 0.0))
	view._process(BoardViewV2.ALIGN_FADE)
	_ok(half > 0.2 and half < 0.8 and is_equal_approx(float(view.alignment()[exit.gate_id]), 1.0), "the aligned door's threshold fades in over %.0f ms (%.2f, then 1)" % [BoardViewV2.ALIGN_FADE * 1000.0, half])
	var others := 0
	for gid in view.skin.gate_ids:
		if gid != exit.gate_id and float(view.alignment().get(gid, 0.0)) > 0.0:
			others += 1
	_ok(others == 0, "no other threshold lights")
	# Dragging along another axis turns the hint off; so does releasing.
	var across := "up" if exit.direction == "left" or exit.direction == "right" else "left"
	view._gui_input(_drag_event(grab + Vector2(view._dir(across)) * view._cell * 0.3))
	view._process(BoardViewV2.ALIGN_FADE * 1.1)
	_ok(float(view.alignment().get(exit.gate_id, 0.0)) == 0.0, "dragging along another axis turns the hint off")
	view._gui_input(_touch(grab, false))
	view.reconcile()

## A press into an obstacle (a piece and a direction with no legal move or exit) gives a little
## (rubber), bumps on release for BUMP_TIME, then settles back on its cell.
func _press(view: BoardViewV2, defn: Dictionary, aligned: PuzzleState) -> void:
	_layout(view, defn, VIEWS[3], aligned)
	view._process(1.0 / 60.0)
	var pick := _blocked(defn, aligned)
	_ok(pick.size() == 2, "proto C has a piece pressed against a wall or the frame")
	if pick.size() != 2:
		return
	var id: String = pick[0]
	var dir: String = pick[1]
	var rest := view.geometry.cell_px(Vector2i(aligned.pieces[id]["pos"]))
	var offsets: Array = PuzzleEngine._geometry(defn)[id]["offsets"]
	var start := view.cell_center(Vector2i(aligned.pieces[id]["pos"]) + offsets[0])
	var bumps := [0]
	var on_bump := func() -> void: bumps[0] += 1
	view.bumped.connect(on_bump)
	view._gui_input(_touch(start, true))
	view._gui_input(_drag_event(start + Vector2(view._dir(dir)) * view._cell))
	view._process(1.0 / 60.0)
	var give := (view.sprite_origin(id) - rest).dot(Vector2(view._dir(dir)))
	_ok(give > 0.5 and give <= view._cell * BoardViewV2.RUBBER + 0.01, "a press into the obstacle gives %.1f px (rubber, at most %.1f)" % [give, view._cell * BoardViewV2.RUBBER])
	view._gui_input(_touch(start + Vector2(view._dir(dir)) * view._cell, false))
	view._process(BoardViewV2.BUMP_TIME * 0.5)
	_ok(not view._bump.is_empty(), "releasing the press starts a bump")
	view._process(BoardViewV2.BUMP_TIME)
	_ok(view._bump.is_empty(), "the bump lasts %.0f ms" % (BoardViewV2.BUMP_TIME * 1000.0))
	for _i in 60:
		view._process(1.0 / 60.0)
	_ok(view.sprite_origin(id).distance_to(rest) < 0.5, "the pressed piece settles back on its cell")
	view.bumped.disconnect(on_bump)

## A released move eases on from the finger instead of snapping to the landing.
func _eased_release(view: BoardViewV2, defn: Dictionary, aligned: PuzzleState) -> void:
	_layout(view, defn, VIEWS[3], aligned)
	view._process(1.0 / 60.0)
	var move := _first_move(defn, aligned)
	_ok(move != null, "proto C has a legal move")
	if move == null:
		return
	var origin: Vector2i = aligned.pieces[move.piece_id]["pos"]
	var moffs: Array = PuzzleEngine._geometry(defn)[move.piece_id]["offsets"]
	var mstart := view.cell_center(origin + moffs[0])
	var cells := float(absi(move.landing.x - origin.x) + absi(move.landing.y - origin.y)) - 0.3
	var mend := mstart + Vector2(view._dir(move.direction)) * view._cell * cells
	view._gui_input(_touch(mstart, true))
	view._gui_input(_drag_event(mend))
	view._gui_input(_touch(mend, false))
	var next: PuzzleState = PuzzleEngine.transition(aligned, move, defn)["next_state"]
	view.show_state(defn, next)
	view._process(1.0 / 60.0)
	var landing := view.geometry.cell_px(move.landing)
	var first := view.sprite_origin(move.piece_id).distance_to(landing)
	_ok(first > 1.0 and first < view._cell * 0.35, "a released move eases on from the finger (%.1f px to go)" % first)
	for _i in 60:
		view._process(1.0 / 60.0)
	_ok(view.sprite_origin(move.piece_id).distance_to(landing) < 0.5, "the released piece lands on its cell")
	view.reconcile()

## Every piece of A, B and C at every cell size from 20 to 130 px in 0.1 px steps: the outline
## covers each cell centre and each join. (The fixed board areas above missed a size where
## touching cell rectangles did not merge, so proto C's L drew as one cell at 411x891.)
func _outline_sweep(levels: Dictionary) -> void:
	var tokens := ThemeTokens.carved_pearl()
	for name in LEVELS:
		for piece in levels[name].get("pieces", []):
			var cells: Array[Vector2i] = []
			var occupied := {}
			for cell in piece["cells"]:
				var v := Vector2i(int(cell[0]), int(cell[1]))
				cells.append(v)
				occupied[v] = true
			var bad: Array = []
			var drift: Array = []
			for step in range(200, 1301):
				var c := float(step) * 0.1
				var body := BoardSkin.piece_outline(cells, c, c * tokens.piece_inset, c * tokens.piece_radius)
				# Wherever the old merge gave a whole outline, the seam must not change the shape
				# (no spur, no moved corner): each lies within 1 px of the other.
				var legacy := _legacy_outline(cells, c, c * tokens.piece_inset, c * tokens.piece_radius)
				if legacy.size() >= 3 and _covers_cells(legacy, cells, c) and body.size() >= 3:
					if not _within(body, legacy, 1.0) or not _within(legacy, body, 1.0):
						drift.append(c)
				var ok := body.size() >= 3
				for cell in cells:
					var centre := (Vector2(cell) + Vector2(0.5, 0.5)) * c
					ok = ok and Geometry2D.is_point_in_polygon(centre, body)
					for d in [Vector2i.RIGHT, Vector2i.DOWN]:
						if occupied.has(cell + d):
							ok = ok and Geometry2D.is_point_in_polygon(centre + Vector2(d) * c * 0.5, body)
				if not ok:
					bad.append(c)
			_ok(bad.is_empty(), "%s %s: outline whole at every cell size 20-130 px (%d bad, first %s)" % [name, piece["id"], bad.size(), bad.slice(0, 3)])
			_ok(drift.is_empty(), "%s %s: outline matches the pre-fix shape within 1 px wherever that was whole (%d off, first %s)" % [name, piece["id"], drift.size(), drift.slice(0, 3)])

## Every piece of A, B and C is built whole (no dropped shape, no fallback) at every cell size
## from 20 to 130 px in 0.5 px steps, the full drawing, not only the outline.
func _piece_build_sweep(levels: Dictionary) -> void:
	var skin := BoardSkin.new(ThemeTokens.carved_pearl())
	for name in LEVELS:
		var bad: Array = []
		for step in range(40, 261):
			var c := float(step) * 0.5
			skin.bad_polygons = 0
			skin.fallback_shapes = 0
			skin._build_pieces(levels[name], c)
			var whole := skin.bad_polygons == 0 and skin.fallback_shapes == 0
			for piece in levels[name].get("pieces", []):
				whole = whole and (skin._piece_ops.get(str(piece["id"]), []) as Array).size() > 0
			if not whole:
				bad.append(c)
		_ok(bad.is_empty(), "%s: every piece fully built at every cell size 20-130 px (%d bad, first %s)" % [name, bad.size(), bad.slice(0, 3)])

## A piece whose outline fails is drawn cell by cell (counted, never silent); a degenerate shape
## counts as dropped.
func _piece_fallback() -> void:
	var skin := BoardSkin.new(ThemeTokens.carved_pearl())
	var c := 40.0
	var cells: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)]
	# "partial" is the 411x891 failure: a valid polygon that covers only one of the cells.
	var broken := {"empty": PackedVector2Array(), "collinear": PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(20, 0)]),
		"partial": BoardSkin.rect_poly(Rect2(2, 2, 36, 36))}
	for kind in broken.keys():
		skin.fallback_shapes = 0
		skin._add_piece("l_" + kind, cells, "red", c, broken[kind])
		var ops: Array = skin._piece_ops.get("l_" + kind, [])
		var lifted: Array = skin._piece_lifted_ops.get("l_" + kind, [])
		_ok(skin.fallback_shapes == 1, "%s outline: the fallback is counted (%d)" % [kind, skin.fallback_shapes])
		_ok(not ops.is_empty() and not lifted.is_empty(), "%s outline: the piece is still drawn at rest and lifted" % kind)
		var covered := true
		for cell in cells:
			var centre := (Vector2(cell) + Vector2(0.5, 0.5)) * c
			var hit := false
			for op in ops:
				if int(op["t"]) == 0 and Geometry2D.is_point_in_polygon(centre, op["p"]):
					hit = true
			covered = covered and hit
		_ok(covered, "%s outline: the fallback covers every cell of the piece" % kind)
		_ok(skin.piece_body("l_" + kind).size() >= 3, "%s outline: the piece keeps a body box (exit distance)" % kind)
	var ops2: Array[Dictionary] = []
	skin.bad_polygons = 0
	skin._poly(ops2, PackedVector2Array([Vector2(0, 0), Vector2(1, 1)]), [Color.WHITE])
	_ok(skin.bad_polygons == 1 and ops2.is_empty(), "a degenerate shape is counted as dropped, not skipped silently")

## Plays a level's authored solution through the skinned view as GameScreen does and counts
## door_pulsed: each exit pulses its door once; the win pulses every door once except the one
## still pulsing for the winning exit.
func _pulse_once(view: BoardViewV2, defn: Dictionary, name: String) -> void:
	var state := PuzzleState.from_definition(defn)
	_layout(view, defn, VIEWS[3], state)
	view.reconcile()
	view._process(0.0)
	var counts := {}
	var on_pulse := func(gid: String) -> void: counts[gid] = int(counts.get(gid, 0)) + 1
	view.door_pulsed.connect(on_pulse)
	var expected := {}
	var last_gate := ""
	for step in defn.get("authored_metrics", {}).get("solution", []):
		var id := str(step[0])
		var action: PuzzleAction = null
		if str(step[1]) == "exit":
			action = _engine_exit(defn, state, id)
		else:
			for item in PuzzleEngine.legal_actions(defn, state, id):
				var a := item as PuzzleAction
				if a.kind == PuzzleAction.MOVE and a.direction == str(step[1]) and a.landing == Vector2i(int(step[2][0]), int(step[2][1])):
					action = a
		if action == null:
			_ok(false, "%s: authored step %s is legal" % [name, step])
			break
		var after := _commit(defn, state, action)
		if after == null:
			break
		if action.kind == PuzzleAction.EXIT:
			view.note_exit(id, action.direction)
			view.show_state(defn, after, true)
			expected[action.gate_id] = int(expected.get(action.gate_id, 0)) + 1
			last_gate = action.gate_id
		else:
			view.show_state(defn, after)
		# Long enough for the exit slide and its pulse to finish before the next step.
		for _i in 45:
			view._process(1.0 / 60.0)
		state = after
	for _i in 90:
		view._process(1.0 / 60.0)
	view.door_pulsed.disconnect(on_pulse)
	for gid in view.skin.gate_ids:
		if gid != last_gate:
			expected[gid] = int(expected.get(gid, 0)) + 1
	_ok(PuzzleEngine.is_won(defn, state) and counts == expected, "%s: exactly one pulse per door per event (got %s, want %s)" % [name, counts, expected])
	_ok(not view.transition_active() and view.active_pulses().is_empty(), "%s: the win presentation ends" % name)

## Transition flashes (reveal, unlock, exit) draw on the fx layer: after the piece clip and the
## frame lip among the board's children, so above every piece; GameScreen's cards are later
## siblings of the whole board (checked in test_gp1_isolation). Unskinned, the view draws them.
func _flash_layer(view: BoardViewV2, defn: Dictionary) -> void:
	_layout(view, defn, VIEWS[3])
	view._process(0.0)
	var fx := view._fx
	_ok(view.flash_layer() == fx, "skinned: flashes are drawn by the fx layer")
	_ok(fx.get_index() == view.get_child_count() - 1 and fx.get_index() > view._piece_clip.get_index() and fx.get_index() > view.skin_layers()[1].get_index(), "skinned: the fx layer is the board's last child, above the pieces and the lip")
	var plain := BoardViewV2.new()
	root.add_child(plain)
	_ok(plain.flash_layer() == plain, "unskinned: the view draws its own flashes")
	plain.queue_free()

## The step 2b outline (before the seam fix), kept as a shape reference.
func _legacy_outline(cells: Array[Vector2i], c: float, inset: float, radius: float) -> PackedVector2Array:
	var occupied := {}
	for cell in cells:
		occupied[cell] = true
	var shape := PackedVector2Array()
	for cell in cells:
		var x0 := float(cell.x) * c + (0.0 if occupied.has(cell + Vector2i.LEFT) else inset)
		var y0 := float(cell.y) * c + (0.0 if occupied.has(cell + Vector2i.UP) else inset)
		var x1 := float(cell.x + 1) * c - (0.0 if occupied.has(cell + Vector2i.RIGHT) else inset)
		var y1 := float(cell.y + 1) * c - (0.0 if occupied.has(cell + Vector2i.DOWN) else inset)
		var rect := BoardSkin.rect_poly(Rect2(x0, y0, x1 - x0, y1 - y0))
		shape = rect if shape.is_empty() else BoardSkin._largest(Geometry2D.merge_polygons(shape, rect))
	var soft := radius * 0.35
	shape = BoardSkin._largest(Geometry2D.offset_polygon(shape, soft, Geometry2D.JOIN_ROUND))
	shape = BoardSkin._largest(Geometry2D.offset_polygon(shape, -soft - radius, Geometry2D.JOIN_ROUND))
	return BoardSkin._largest(Geometry2D.offset_polygon(shape, radius, Geometry2D.JOIN_ROUND))

func _covers_cells(poly: PackedVector2Array, cells: Array[Vector2i], c: float) -> bool:
	for cell in cells:
		if not Geometry2D.is_point_in_polygon((Vector2(cell) + Vector2(0.5, 0.5)) * c, poly):
			return false
	return true

## True when `a` lies inside `b` grown by `px`.
func _within(a: PackedVector2Array, b: PackedVector2Array, px: float) -> bool:
	var grown := BoardSkin._largest(Geometry2D.offset_polygon(b, px, Geometry2D.JOIN_ROUND))
	for part in Geometry2D.clip_polygons(a, grown):
		if absf(BoardSkin.signed_area(part)) > 0.05:
			return false
	return true

## A piece and a direction in which the engine offers it no move and no exit.
func _blocked(defn: Dictionary, state: PuzzleState) -> Array:
	for id in state.pieces.keys():
		for dir in ["left", "right", "up", "down"]:
			var free := false
			for item in PuzzleEngine.legal_actions(defn, state, id):
				if (item as PuzzleAction).direction == dir:
					free = true
			if not free:
				return [str(id), dir]
	return []

func _first_move(defn: Dictionary, state: PuzzleState) -> PuzzleAction:
	for id in state.pieces.keys():
		for item in PuzzleEngine.legal_actions(defn, state, id):
			var a := item as PuzzleAction
			if a != null and a.kind == PuzzleAction.MOVE:
				return a
	return null

## An exit started from the drag release slides until the sprite, shadows included, is wholly
## past the frame's outer edge, where the clip box crops it.
func _exit_cropped(view: BoardViewV2, id: String, gate_id: String, tag: String) -> void:
	var item: Dictionary = view._exits.back() if not view._exits.is_empty() else {}
	_ok(str(item.get("gate", "")) == gate_id, "%s: %s's exit pulses door %s (%s)" % [tag, id, gate_id, item.get("gate", "")])
	var body := view.skin.piece_body(id)
	if item.is_empty() or body.is_empty():
		return
	var box := Rect2(body[0], Vector2.ZERO)
	for p in body:
		box = box.expand(p)
	var end: Vector2 = item["from"] + Vector2(view._dir(str(item["dir"]))) * float(item["dist"])
	var shown := Rect2(end + box.position, box.size).grow(view._cell * 0.3 - 0.5)
	_ok(not view.piece_clip_rect().intersects(shown), "%s: %s's exit ends with the sprite fully cropped" % [tag, id])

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
			view.note_exit(id, got.direction)
			_exit_cropped(view, id, got.gate_id, tag)
			view.reconcile()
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
