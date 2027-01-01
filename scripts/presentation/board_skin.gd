class_name BoardSkin
extends RefCounted
## Static board layers for a themed board (GP-1 step 2a: Carved Pearl board and openings).
##
## The skin never writes PuzzleState or sees actions: it gets a level definition and the shared
## BoardGeometry, and builds its draw operations once per level, view size or theme:
##   base - page shadows, slab side, recessed well, cell dimples, walls (behind the pieces);
##   doors - per opening, one prebuilt look per colour and lock state the gate can take: the
##          channel tint, threshold strip, chevron or locked bar, and colour symbols (R2, D8).
##          The view's doors layer replays the look GateLook derives from the shown state, so a
##          colour-switching, locked or counter gate always shows its live state;
##   lip  - the frame top face with every opening cut out, its bevel, and the shadow it casts
##          into the recess (drawn over the pieces, so a piece leaving through an opening
##          passes under the frame lip).
## Two Layer nodes replay those lists. They only redraw when the board is rebuilt, so the
## per-frame cost is the engine replaying retained canvas commands; no polygon is built and
## nothing is allocated per frame. All colours and ratios come from ThemeTokens, so another
## theme (Midnight Glass) is a new token set, not new board code.

const CORNER_SEGMENTS := 6
const BLUR_LAYERS := 3
const HALO_LAYERS := 6

var tokens: ThemeTokens
## Diagnostics for tests and the benchmark.
var rebuilds := 0
var last_build_usec := 0
## Shapes left out of the last build because they were degenerate or could not be triangulated
## (must stay 0).
var bad_polygons := 0
## Shapes drawn with a simpler safe fallback in the last build because the full shape failed: a
## piece whose outline failed is drawn cell by cell, a side face that failed is the body shifted
## down (must stay 0; a piece never disappears).
var fallback_shapes := 0
## Built shapes (local coordinates of the board view).
var recess: Array[PackedVector2Array] = []
var lip: Array[PackedVector2Array] = []
var openings: Array[Rect2] = []
## Per opening, in the same order as `openings` (GP-1 step 2c feedback looks, drawn by the
## view): the gate id, the door colour, the threshold strip, and the halo layers of the door
## pulse (innermost first). `well_rim` is the closed well outline for the win glow.
var gate_ids: Array[String] = []
var door_colors: Array[Color] = []
var thresholds: Array[PackedVector2Array] = []
var halos: Array = []
## Per opening (R2): where a locked door's bar and padlock sit, on the channel floor.
var lock_points: Array[Vector2] = []
var well_rim := PackedVector2Array()
var well_shape := PackedVector2Array()
var _base_ops: Array[Dictionary] = []
var _lip_ops: Array[Dictionary] = []
var _piece_ops := {}
var _piece_lifted_ops := {}
var _piece_hidden_ops := {}
var _piece_hidden_lifted_ops := {}
var _piece_hidden_anchors := {}
var _piece_axis_arrows := {}
var _piece_bodies := {}
var _tex_cache := {}
## One record per opening: its gate, geometry, and prebuilt ops per look (door_key).
var _doors: Array[Dictionary] = []

func _init(theme_tokens: ThemeTokens = null) -> void:
	tokens = theme_tokens if theme_tokens != null else ThemeTokens.carved_pearl()

## One retained sprite per piece (GP-1 step 2b). Its drawing is built once per level and
## layout in the piece's own coordinates (origin = top-left of the piece's `pos` cell); the
## view only moves it, fades it and toggles the lifted look, so a moving piece costs a
## transform update, not a redraw.
class PieceSprite extends Node2D:
	var skin: BoardSkin
	var piece_id := ""
	var lifted := false:
		set(value):
			if value != lifted:
				lifted = value
				queue_redraw()
	var obscured := false:
		set(value):
			if value != obscured:
				obscured = value
				queue_redraw()
	var draws := 0
	func _draw() -> void:
		draws += 1
		if skin != null:
			skin.draw_piece(self, piece_id, lifted, obscured)

## A node that replays one of the skin's layers.
class Layer extends Node2D:
	var skin: BoardSkin
	var is_lip := false
	var draws := 0
	func _draw() -> void:
		draws += 1
		if skin != null:
			skin.draw_layer(self, is_lip)

func draw_layer(item: CanvasItem, is_lip: bool) -> void:
	_replay(item, _lip_ops if is_lip else _base_ops)

func draw_piece(item: CanvasItem, piece_id: String, lifted: bool, obscured: bool = false) -> void:
	if obscured:
		var htable := _piece_hidden_lifted_ops if lifted else _piece_hidden_ops
		if htable.has(piece_id):
			_replay(item, htable[piece_id])
		if _piece_hidden_anchors.has(piece_id):
			var info: Dictionary = _piece_hidden_anchors[piece_id]
			var centre: Vector2 = info["centre"]
			var cell_px: float = float(info["cell"])
			var font := ThemeDB.fallback_font
			var fs := maxi(12, int(cell_px * 0.48))
			var sz := font.get_string_size("?", HORIZONTAL_ALIGNMENT_CENTER, -1, fs)
			var asc := font.get_ascent(fs)
			var pos := centre + Vector2(-sz.x * 0.5, asc * 0.36)
			item.draw_string(font, pos + Vector2(1.5, 1.5), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.05, 0.07, 0.12, 0.75))
			item.draw_string(font, pos, "?", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.98, 0.99, 1.0, 0.96))
		_draw_axis_arrows(item, piece_id)
		return
	var table := _piece_lifted_ops if lifted else _piece_ops
	if table.has(piece_id):
		_replay(item, table[piece_id])
	_draw_axis_arrows(item, piece_id)

func _draw_axis_arrows(item: CanvasItem, piece_id: String) -> void:
	if not _piece_axis_arrows.has(piece_id):
		return
	var info: Dictionary = _piece_axis_arrows[piece_id]
	var centre: Vector2 = info["centre"]
	var c: float = float(info["cell"])
	var ax: String = str(info["axis"])
	var span := c * 0.28
	var head := c * 0.11
	var w := maxf(2.0, c * 0.055)
	var shadow := Color(0.05, 0.07, 0.12, 0.72)
	var fg := Color(0.98, 0.99, 1.0, 0.95)
	if ax == "h":
		var l := centre + Vector2(-span, 0)
		var r := centre + Vector2(span, 0)
		for pass_i in 2:
			var off := Vector2(1.4, 1.4) if pass_i == 0 else Vector2.ZERO
			var col := shadow if pass_i == 0 else fg
			item.draw_line(l + off, r + off, col, w, true)
			item.draw_line(l + off, l + Vector2(head, -head * 0.8) + off, col, w, true)
			item.draw_line(l + off, l + Vector2(head, head * 0.8) + off, col, w, true)
			item.draw_line(r + off, r + Vector2(-head, -head * 0.8) + off, col, w, true)
			item.draw_line(r + off, r + Vector2(-head, head * 0.8) + off, col, w, true)
	elif ax == "v":
		var u := centre + Vector2(0, -span)
		var d := centre + Vector2(0, span)
		for pass_i in 2:
			var off := Vector2(1.4, 1.4) if pass_i == 0 else Vector2.ZERO
			var col := shadow if pass_i == 0 else fg
			item.draw_line(u + off, d + off, col, w, true)
			item.draw_line(u + off, u + Vector2(-head * 0.8, head) + off, col, w, true)
			item.draw_line(u + off, u + Vector2(head * 0.8, head) + off, col, w, true)
			item.draw_line(d + off, d + Vector2(-head * 0.8, -head) + off, col, w, true)
			item.draw_line(d + off, d + Vector2(head * 0.8, -head) + off, col, w, true)

func _replay(item: CanvasItem, ops: Array) -> void:
	for op in ops:
		match int(op["t"]):
			0:
				item.draw_polygon(op["p"], op["c"])
			1:
				item.draw_polyline_colors(op["p"], op["c"], float(op["w"]), true)
			2:
				item.draw_line(op["a"], op["b"], op["c"], float(op["w"]), true)
			3:
				item.draw_texture_rect(op["tex"], op["r"], false, op.get("mod", Color.WHITE))

func op_count() -> int:
	var n := _base_ops.size() + _lip_ops.size()
	for id in _piece_ops.keys():
		n += (_piece_ops[id] as Array).size()
	for door in _doors:
		for look in (door["looks"] as Dictionary).values():
			n += (look as Array).size()
	return n

## Index of a gate in `openings` and the lists beside it, or -1.
func gate_index(gate_id: String) -> int:
	return gate_ids.find(gate_id)

func piece_ids() -> Array:
	return _piece_ops.keys()

## The top-face polygon of a piece, in its own coordinates (tests).
func piece_body(piece_id: String) -> PackedVector2Array:
	return _piece_bodies.get(piece_id, PackedVector2Array())

## Builds both layers for `definition` laid out by `g`.
func rebuild(definition: Dictionary, g: BoardGeometry) -> void:
	var started := Time.get_ticks_usec()
	_base_ops.clear()
	_lip_ops.clear()
	recess.clear()
	lip.clear()
	openings.clear()
	gate_ids.clear()
	door_colors.clear()
	thresholds.clear()
	halos.clear()
	lock_points.clear()
	_doors.clear()
	bad_polygons = 0
	fallback_shapes = 0
	var c := g.cell
	var f := g.frame_band()
	var frame := g.frame_rect()
	var outer := rounded_rect(frame, f * tokens.frame_radius)
	var well := rounded_rect(g.board_rect().grow(c * 0.04), c * tokens.well_radius)
	var gates: Array = []
	for gate in definition.get("gates", []):
		if typeof(gate) == TYPE_DICTIONARY and g.opening_rect(gate).has_area():
			gates.append(gate)
			openings.append(g.opening_rect(gate))
			gate_ids.append(str(gate.get("id", "")))
			var layers: Array[PackedVector2Array] = []
			for i in HALO_LAYERS:
				var grow := c * tokens.pulse_blur * float(i) / float(HALO_LAYERS - 1)
				layers.append(rounded_rect(g.opening_rect(gate, 0.0).grow(grow), c * 0.08 + grow))
			halos.append(layers)
	# Recess = well plus one channel per opening, inside the frame. Lip = frame minus recess.
	var cut_rects: Array[Rect2] = openings.duplicate()
	if openings.is_empty():
		# No opening: a hairline slit keeps the lip a simple polygon (draw_polygon has no holes).
		var mid := frame.position.x + frame.size.x * 0.5
		cut_rects.append(Rect2(mid, frame.position.y - 1.0, 0.5, f + c))
	var parts := frame_parts(well, outer, cut_rects)
	if parts.is_empty():
		fallback_shapes += 1
		push_warning("BoardSkin: explicit frame construction failed at cell %.2f px; using polygon clipping" % c)
		parts = _clipped_frame_parts(well, outer, cut_rects)
	well_shape = well
	well_rim = well.duplicate()
	if well_rim.size() > 0:
		well_rim.append(well_rim[0])
	recess.assign(parts["recess"])
	lip.assign(parts["lip"])
	var channels: Array = parts["channels"]
	_build_base(definition, g, outer, gates, channels)
	_build_lip(g, outer)
	_build_pieces(definition, c)
	rebuilds += 1
	last_build_usec = Time.get_ticks_usec() - started

func _build_base(definition: Dictionary, g: BoardGeometry, outer: PackedVector2Array, gates: Array, channels: Array) -> void:
	var t := tokens
	var c := g.cell
	var frame := g.frame_rect()
	var d := c * t.tray_thickness
	# 1. slab shadows on the page: soft ambient, then a tight contact shadow.
	_soft(_base_ops, frame, g.frame_band() * t.frame_radius, Vector2(c * 0.05, c * 0.26), c * 0.34, Color(t.shadow, 0.30))
	_soft(_base_ops, frame, g.frame_band() * t.frame_radius, Vector2(0, d + c * 0.03), c * 0.06, Color(t.shadow, 0.35))
	# 2. slab side (the board's thickness shows below the frame).
	_poly(_base_ops, shifted(outer, Vector2(0, d)), [t.tray_side])
	# 3. recessed floor and cell dimples.
	for poly in recess:
		_poly(_base_ops, poly, vgrad(poly, frame.position.y, frame.end.y, t.floor_top, t.floor_bot))
	var inset := c * t.cell_inset
	var board: Dictionary = definition.get("board", {})
	var walls := {}
	for wall in board.get("walls", []):
		if typeof(wall) == TYPE_ARRAY and wall.size() == 2:
			walls[Vector2i(int(wall[0]), int(wall[1]))] = true
	var voids := {}
	for vcell in board.get("voids", []):
		if typeof(vcell) == TYPE_ARRAY and vcell.size() == 2:
			voids[Vector2i(int(vcell[0]), int(vcell[1]))] = true
	var floor_tex := _tex("res://assets/art08/board/materials/floor.png")
	var stone_tex := _tex("res://assets/art08/board/materials/stone.png")
	for y in g.rows:
		for x in g.cols:
			var coord := Vector2i(x, y)
			if voids.has(coord):
				# Carved exterior void cutout: matches the raised board frame so the playable
				# well reads as an intentional non-rectangular silhouette.
				var vrect := Rect2(g.cell_px(coord), Vector2(c, c)).grow(0.5)
				var vpoly := rect_poly(vrect)
				_poly(_base_ops, vpoly, vgrad(vpoly, frame.position.y, frame.end.y, t.tray_top, t.tray_bot))
				var bev := c * 0.055
				if x > 0 and not voids.has(Vector2i(x - 1, y)):
					_line(_base_ops, vrect.position, Vector2(vrect.position.x, vrect.end.y), Color(t.tray_side, 0.75), bev)
				if x < g.cols - 1 and not voids.has(Vector2i(x + 1, y)):
					_line(_base_ops, Vector2(vrect.end.x, vrect.position.y), vrect.end, Color(t.tray_hi, 0.75), bev)
				if y > 0 and not voids.has(Vector2i(x, y - 1)):
					_line(_base_ops, vrect.position, Vector2(vrect.end.x, vrect.position.y), Color(t.tray_side, 0.75), bev)
				if y < g.rows - 1 and not voids.has(Vector2i(x, y + 1)):
					_line(_base_ops, Vector2(vrect.position.x, vrect.end.y), vrect.end, Color(t.tray_hi, 0.75), bev)
				continue
			var rect := Rect2(g.cell_px(coord), Vector2(c, c)).grow(-inset)
			var tile := rounded_rect(rect, c * t.cell_radius)
			if walls.has(coord):
				var w_rect := rect.grow(inset * 0.35)
				var w_tile := rounded_rect(w_rect, c * (t.cell_radius * 0.85))
				_poly(_base_ops, w_tile, vgrad(w_tile, w_rect.position.y, w_rect.end.y, Color(0.54, 0.59, 0.68, 1.0), Color(0.32, 0.36, 0.44, 1.0)))
				if stone_tex != null:
					_tex_rect(_base_ops, stone_tex, w_rect, Color(0.95, 0.96, 1.0, 0.55))
				var wb := clampf(c * 0.06, 2.0, 4.0)
				_line(_base_ops, w_rect.position + Vector2(wb * 0.5, wb * 0.5), Vector2(w_rect.end.x - wb * 0.5, w_rect.position.y + wb * 0.5), Color(0.92, 0.95, 1.0, 0.85), wb)
				_line(_base_ops, w_rect.position + Vector2(wb * 0.5, wb * 0.5), Vector2(w_rect.position.x + wb * 0.5, w_rect.end.y - wb * 0.5), Color(0.92, 0.95, 1.0, 0.85), wb)
				_line(_base_ops, Vector2(w_rect.position.x + wb * 0.5, w_rect.end.y - wb * 0.5), w_rect.end - Vector2(wb * 0.5, wb * 0.5), Color(0.10, 0.12, 0.18, 0.85), wb)
				_line(_base_ops, Vector2(w_rect.end.x - wb * 0.5, w_rect.position.y + wb * 0.5), w_rect.end - Vector2(wb * 0.5, wb * 0.5), Color(0.10, 0.12, 0.18, 0.85), wb)
				var x_pad := c * 0.24
				var x_w := clampf(c * 0.05, 1.8, 3.2)
				_line(_base_ops, w_rect.position + Vector2(x_pad, x_pad), w_rect.end - Vector2(x_pad, x_pad), Color(0.94, 0.96, 1.0, 0.50), x_w)
				_line(_base_ops, Vector2(w_rect.end.x - x_pad, w_rect.position.y + x_pad), Vector2(w_rect.position.x + x_pad, w_rect.end.y - x_pad), Color(0.94, 0.96, 1.0, 0.50), x_w)
				continue
			_poly(_base_ops, tile, vgrad(tile, rect.position.y, rect.end.y, t.cell_hi, t.cell))
			if floor_tex != null:
				_tex_rect(_base_ops, floor_tex, rect, Color(1, 1, 1, 0.24))
			var r := c * t.cell_radius
			var w := c * 0.035
			_line(_base_ops, rect.position + Vector2(r, w * 0.5), Vector2(rect.end.x - r, rect.position.y + w * 0.5), Color(0, 0, 0, 0.22), w)
			_line(_base_ops, Vector2(rect.position.x + r, rect.end.y - w * 0.5), rect.end - Vector2(r, w * 0.5), Color(1, 1, 1, 0.10), w)
	# 4. one channel per opening.
	for i in gates.size():
		_build_channel(gates[i], openings[i], g, channels[i])

## Records one door and builds its look for every colour set and lock state the gate can take
## (R2): a colour-switching gate gets one look per scheduled colour, a lockable gate a locked
## look beside the open one. Nothing door-coloured is in the static base, so the doors layer
## shows the live state by replaying a prebuilt list.
func _build_channel(gate: Dictionary, rect: Rect2, g: BoardGeometry, chans: Array) -> void:
	_doors.append({"gate": gate, "rect": rect, "g": g, "chans": chans, "looks": {}})
	var i := _doors.size() - 1
	var sets: Array = []
	if GateRules.is_color_switching(gate):
		for colour in gate["color_schedule"]:
			if not sets.has([str(colour)]):
				sets.append([str(colour)])
	else:
		var accepts: Array = []
		for colour in gate.get("accept", []):
			accepts.append(str(colour))
		sets.append(accepts)
	var lock_states := [false, true] if str(gate.get("initial_state", "open")) == "locked" else [false]
	for colours in sets:
		for locked in lock_states:
			_door_look(i, colours, locked)
	# Shape and anchor lists beside `openings`, independent of the look.
	thresholds.append(_doors[i]["strip"])
	door_colors.append(door_colour(sets[0], false))
	lock_points.append(_doors[i]["lock_point"])

## Door tint for an accepted colour set: the colour itself, neutral when several colours are
## accepted (each then shows its own symbol), dimmed and desaturated while locked.
func door_colour(colours: Array, locked: bool) -> Color:
	var door: Color = tokens.piece_color(str(colours[0])) if colours.size() == 1 else tokens.tray_bot
	if locked:
		door = door.darkened(0.55)
		door.s *= 0.38
	return door

## Look key of a door: its accepted colours, lock state, and mode.
static func door_key(colours: Array, locked: bool, mode: String = "") -> String:
	var m := mode if mode != "" else ("LOCKED" if locked else "OPEN")
	return ",".join(PackedStringArray(colours)) + ("|locked" if locked else ("|closed" if m == "CLOSED" else ""))

## Prebuilt ops of door `i` for a look (built now if the look was not foreseen).
func door_ops(i: int, colours: Array, locked: bool, mode: String = "") -> Array:
	var key := door_key(colours, locked, mode)
	if not (_doors[i]["looks"] as Dictionary).has(key):
		_door_look(i, colours, locked, mode)
	return _doors[i]["looks"][key]

## Look of every door in `shown`, by gate id: what draw_doors replays (tests compare it with state).
func door_plan(definition: Dictionary, shown: PuzzleState) -> Dictionary:
	var plan := {}
	for door in _doors:
		var look := GateLook.describe(definition, door["gate"], shown)
		var m := str(look.get("mode", "OPEN"))
		plan[str(look["id"])] = {"key": door_key(look["colours"], bool(look["locked"]), m), "colours": look["colours"], "locked": bool(look["locked"]), "mode": m}
	return plan

## Replays each door's look for `shown` (the view's doors layer).
func draw_doors(item: CanvasItem, definition: Dictionary, shown: PuzzleState) -> void:
	if shown == null:
		return
	for i in _doors.size():
		var look := GateLook.describe(definition, _doors[i]["gate"], shown)
		_replay(item, door_ops(i, look["colours"], bool(look["locked"]), str(look.get("mode", "OPEN"))))

## Current tint of door `i` in `shown` (door pulses follow the live colour).
func live_door_colour(i: int, definition: Dictionary, shown: PuzzleState) -> Color:
	if shown == null or i < 0 or i >= _doors.size():
		return door_colors[i] if i >= 0 and i < door_colors.size() else Color.WHITE
	var look := GateLook.describe(definition, _doors[i]["gate"], shown)
	return door_colour(look["colours"], bool(look["locked"]))

func _door_look(i: int, colours: Array, locked: bool, mode: String = "") -> void:
	var ops: Array[Dictionary] = []
	var m := mode if mode != "" else ("LOCKED" if locked else "OPEN")
	_build_door(ops, _doors[i], colours if not colours.is_empty() else ["red"], locked, m)
	_doors[i]["looks"][door_key(colours, locked, m)] = ops

## One door look: channel floor tinted by the door, the threshold strip, then either the exit
## chevron (open) or a bar across the channel (locked/closed; the view puts its padlock on locked),
## and one colour symbol per accepted colour on the channel floor.
func _build_door(ops: Array[Dictionary], record: Dictionary, colours: Array, locked: bool, mode: String = "OPEN") -> void:
	var gate: Dictionary = record["gate"]
	var rect: Rect2 = record["rect"]
	var g: BoardGeometry = record["g"]
	var chans: Array = record["chans"]
	var t := tokens
	var c := g.cell
	var door := door_colour(colours, locked)
	var side := str(gate.get("side", ""))
	var board := g.board_rect()
	var frame := g.frame_rect()
	var outward := Vector2(_side_dir(side))
	# Distance from the board edge (0) to the frame's outer edge (1) along the exit axis.
	var inner_edge := _edge(board, side)
	var outer_edge := _edge(frame, side)
	var depth := absf(outer_edge - inner_edge)
	var floor_in := t.floor_bot.lerp(door, 0.30)
	var floor_out := floor_in.lerp(t.hole, 0.80)
	for chan: PackedVector2Array in chans:
		var cols := PackedColorArray()
		for p in chan:
			var along := p.x if outward.x != 0.0 else p.y
			var k := clampf(absf(along - inner_edge) / maxf(depth, 0.001), 0.0, 1.0)
			cols.append(floor_in.lerp(floor_out, k))
		_poly(ops, chan, cols)
	# Threshold strip on the board edge, full door colour.
	var th := c * t.strip_width
	var e := c * 0.07
	var strip: Rect2
	match side:
		"left":
			strip = Rect2(board.position.x - th - c * 0.03, rect.position.y + e, th, rect.size.y - e * 2.0)
		"right":
			strip = Rect2(board.end.x + c * 0.03, rect.position.y + e, th, rect.size.y - e * 2.0)
		"top":
			strip = Rect2(rect.position.x + e, board.position.y - th - c * 0.03, rect.size.x - e * 2.0, th)
		_:
			strip = Rect2(rect.position.x + e, board.end.y + c * 0.03, rect.size.x - e * 2.0, th)
	_poly(ops, rounded_rect(strip, th * 0.5), [door])
	record["strip"] = rounded_rect(strip, th * 0.5)
	var across := Vector2(absf(outward.y), absf(outward.x))
	var base_pt := rect.get_center() * across + Vector2(inner_edge, inner_edge) * outward.abs()
	var k2 := c * 0.10
	record["lock_point"] = base_pt + outward * depth * 0.68

	# ART-09 gate artwork (HD-F04: module length = 1 cell pitch, repeated across gate span)
	var gate_color := str(colours[0]) if colours.size() == 1 else ""
	var is_horiz := (side == "top" or side == "bottom")
	var is_closed_unlocked := (not locked and mode == "CLOSED")
	if locked or is_closed_unlocked:
		# A bar across the channel: locked uses dark steel + gold trim; closed-unlocked uses slate shutter.
		var bar_len := (rect.size * across).length() - c * 0.14
		var bar_w := c * (0.16 if locked else 0.13)
		var mid: Vector2 = record["lock_point"]
		var bar := Rect2(mid - (across * bar_len + outward.abs() * bar_w) * 0.5, across * bar_len + outward.abs() * bar_w)
		_poly(ops, rounded_rect(bar, bar_w * 0.5), [Color("#F5B82E") if (locked and not is_horiz) else (t.wall if locked else Color("#9AA4BA"))])
		_poly(ops, rounded_rect(bar.grow(-c * 0.025), bar_w * 0.35), [Color("#252836") if locked else Color("#464D63")])
	else:
		# One chevron pointing out.
		var tip := base_pt + outward * (depth * 0.70 + k2)
		var back := base_pt + outward * (depth * 0.70 - k2 * 0.6)
		_poly(ops, PackedVector2Array([tip, back + across * k2, back - across * k2]), [Color(door.lerp(Color.WHITE, 0.65), 0.95)])

	if gate_color in ["red", "blue", "yellow", "green", "purple"]:
		var g_dir := "horizontal" if is_horiz else "vertical"
		var g_state := "closed" if ((locked or is_closed_unlocked) and is_horiz) else "open"
		var g_path := "res://assets/art08/gates/%s/%s_%s.png" % [g_dir, gate_color, g_state]
		var g_tex := _gate_atlas(g_path, is_horiz)
		if g_tex != null:
			var span := maxi(1, int(round((rect.size * across).length() / maxf(c, 1.0))))
			var thick := clampf(depth * 0.92, c * 0.34, c * 0.52)
			var g_mod := Color(0.38, 0.38, 0.45, 0.95) if locked else (Color(0.84, 0.86, 0.92, 0.92) if is_closed_unlocked else Color.WHITE)
			for m in span:
				var mod_rect: Rect2
				if is_horiz:
					var mx := rect.position.x + float(m) * c
					var my := (board.position.y - thick * 0.65) if side == "top" else (board.end.y - thick * 0.35)
					mod_rect = Rect2(mx, my, c, thick)
				else:
					var my := rect.position.y + float(m) * c
					var mx := (board.position.x - thick * 0.65) if side == "left" else (board.end.x - thick * 0.35)
					mod_rect = Rect2(mx, my, thick, c)
				_tex_rect(ops, g_tex, mod_rect, g_mod)
	# One colour symbol per accepted colour, side by side across the channel floor. A single
	# colour keeps the original pale-on-tint look; several colours each draw in their own colour.
	var r := c * 0.075
	for k in colours.size():
		var offset := (float(k) - float(colours.size() - 1) * 0.5) * r * 2.6
		var tint: Color = door.lerp(Color.WHITE, 0.75) if colours.size() == 1 else t.piece_color(str(colours[k])).lerp(Color.WHITE, 0.25)
		_poly(ops, glyph(ThemeTokens.glyph_for(str(colours[k])), base_pt + outward * depth * 0.30 + across * offset, r), [Color(tint, 0.85)])

func _build_lip(g: BoardGeometry, outer: PackedVector2Array) -> void:
	var t := tokens
	var c := g.cell
	var frame := g.frame_rect()
	var d := c * t.tray_thickness
	# The shadow and jamb shapes are the shifted lip clipped to the convex frame outline only:
	# the part that falls on the lip itself is painted over by the opaque lip face drawn next,
	# so what shows is exactly the part inside the recess, without a general polygon boolean.
	# Shadow the frame casts into the recess (light from the top-left), over the pieces.
	for spec in [[Vector2(c * 0.012, c * 0.04), 0.20], [Vector2(c * 0.025, c * 0.08), 0.30], [Vector2(c * 0.04, c * 0.13), 0.14]]:
		for poly in lip:
			var part := clip_convex(shifted(poly, spec[0]), outer)
			if part.size() >= 3:
				_poly(_lip_ops, part, [Color(t.shadow, float(spec[1]))])
	# South-facing jambs inside the recess show the frame's thickness.
	for poly in lip:
		var part := clip_convex(shifted(poly, Vector2(0, d)), outer)
		if part.size() >= 3:
			_poly(_lip_ops, part, [t.tray_side])
	# Frame top face and a double bevel (wide soft, then narrow crisp).
	for poly in lip:
		_poly(_lip_ops, poly, vgrad(poly, frame.position.y, frame.end.y, t.tray_top, t.tray_bot))
	for poly in lip:
		_bevel(poly, c * 0.12, Color(t.tray_hi, 0.22), Color(t.tray_side, 0.20))
		_bevel(poly, c * 0.04, Color(t.tray_hi, 0.85), Color(t.tray_side, 0.55))

# ---------------------------------------------------------------- pieces

## Every piece of the definition, at rest and lifted. Built in piece coordinates, so a piece
## sprite never needs a redraw while it moves.
func _build_pieces(definition: Dictionary, c: float) -> void:
	_piece_ops.clear()
	_piece_lifted_ops.clear()
	_piece_hidden_ops.clear()
	_piece_hidden_lifted_ops.clear()
	_piece_hidden_anchors.clear()
	_piece_axis_arrows.clear()
	_piece_bodies.clear()
	var all_pieces: Array = []
	for piece in definition.get("pieces", []):
		all_pieces.append(piece)
	for sp in definition.get("spawners", []):
		if typeof(sp) == TYPE_DICTIONARY:
			for qp in sp.get("queue", []):
				all_pieces.append(qp)
	for ch in definition.get("chambers", []):
		if typeof(ch) == TYPE_DICTIONARY:
			for cp in ch.get("pieces", []):
				all_pieces.append(cp)
	for piece in all_pieces:
		if typeof(piece) != TYPE_DICTIONARY:
			continue
		var id := str(piece.get("id", ""))
		var cells: Array[Vector2i] = []
		for cell in piece.get("cells", []):
			if typeof(cell) == TYPE_ARRAY and cell.size() == 2:
				cells.append(Vector2i(int(cell[0]), int(cell[1])))
		if id == "" or cells.is_empty():
			continue
		var body := piece_outline(cells, c, c * tokens.piece_inset, c * tokens.piece_radius)
		var ax := str(piece.get("axis", "both"))
		var pcol := str(piece.get("color", ""))
		var ccol := str(piece.get("counter_color", pcol))
		_add_piece(id, cells, pcol, c, body, str(piece.get("reveal", "visible")) == "hidden_color", ax, ccol)

## Records one piece's rest and lifted drawing. If its outline is unusable (empty, degenerate or
## not triangulable) the piece is still drawn, cell by cell, so it can never disappear.
func _add_piece(id: String, cells: Array[Vector2i], color_name: String, c: float, body: PackedVector2Array, with_hidden_color: bool = false, axis: String = "both", counter_color_name: String = "") -> void:
	var rest: Array[Dictionary] = []
	var lifted: Array[Dictionary] = []
	var hrest: Array[Dictionary] = []
	var hlifted: Array[Dictionary] = []
	var hide_glyph := (axis == "h" or axis == "v")
	var cc := counter_color_name if counter_color_name != "" else color_name
	if is_drawable(body) and covers_cells(body, cells, c):
		_piece_bodies[id] = body
		_build_piece(rest, body, cells, color_name, c, 1.0, false, hide_glyph, cc)
		_build_piece(lifted, body, cells, color_name, c, tokens.lift_shadow, false, hide_glyph, cc)
		if with_hidden_color:
			_build_piece(hrest, body, cells, color_name, c, 1.0, true, true, cc)
			_build_piece(hlifted, body, cells, color_name, c, tokens.lift_shadow, true, true, cc)
	else:
		fallback_shapes += 1
		push_warning("BoardSkin: outline of piece %s failed at cell %.2f px; drawn cell by cell" % [id, c])
		var box := Rect2(Vector2(cells[0]) * c, Vector2(c, c))
		for cell in cells:
			box = box.merge(Rect2(Vector2(cell) * c, Vector2(c, c)))
		_piece_bodies[id] = rect_poly(box)
		_build_cell_piece(rest, cells, color_name, c, 1.0, false, cc)
		_build_cell_piece(lifted, cells, color_name, c, tokens.lift_shadow, false, cc)
		if with_hidden_color:
			_build_cell_piece(hrest, cells, color_name, c, 1.0, true)
			_build_cell_piece(hlifted, cells, color_name, c, tokens.lift_shadow, true)
	_piece_ops[id] = rest
	_piece_lifted_ops[id] = lifted
	if with_hidden_color:
		_piece_hidden_ops[id] = hrest
		_piece_hidden_lifted_ops[id] = hlifted
		var anchor := _anchor_cell(cells)
		_piece_hidden_anchors[id] = {"centre": (Vector2(anchor) + Vector2(0.5, 0.5)) * c, "cell": c}
	if axis == "h" or axis == "v":
		var a_cell := _anchor_cell(cells)
		_piece_axis_arrows[id] = {"axis": axis, "centre": (Vector2(a_cell) + Vector2(0.5, 0.5)) * c, "cell": c}

## A shape the renderer can fill: at least a triangle with real area that triangulates.
static func is_drawable(poly: PackedVector2Array) -> bool:
	return poly.size() >= 3 and absf(signed_area(poly)) > 0.5 and not Geometry2D.triangulate_polygon(poly).is_empty()

## True when the outline contains every cell's centre: a merge that kept only part of the piece
## (the 411x891 single-cell bug) is caught here and drawn by the fallback instead.
static func covers_cells(poly: PackedVector2Array, cells: Array[Vector2i], c: float) -> bool:
	for cell in cells:
		if not Geometry2D.is_point_in_polygon((Vector2(cell) + Vector2(0.5, 0.5)) * c, poly):
			return false
	return true

## Safe fallback look: each cell as its own inset rectangle (inset only on free sides, so the
## cells still meet), with a contact shadow, a side face and a flat top. No polygon union.
static func _anchor_cell(cells: Array[Vector2i]) -> Vector2i:
	var anchor := cells[0]
	var best := -1
	var sorted_cells := cells.duplicate()
	sorted_cells.sort()
	for cell in sorted_cells:
		var n := 0
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if cells.has(cell + d):
				n += 1
		if n > best:
			best = n
			anchor = cell
	return anchor

func _build_cell_piece(ops: Array[Dictionary], cells: Array[Vector2i], color_name: String, c: float, shadow_scale: float, hidden_mode: bool = false, counter_color_name: String = "") -> void:
	var t := tokens
	var col := Color(0.34, 0.38, 0.46) if hidden_mode else t.piece_color(color_name)
	var h := c * t.piece_thickness
	var inset := c * t.piece_inset
	var occupied := {}
	for cell in cells:
		occupied[cell] = true
	var tops: Array[PackedVector2Array] = []
	for cell in cells:
		var l := 0.0 if occupied.has(cell + Vector2i.LEFT) else inset
		var r := 0.0 if occupied.has(cell + Vector2i.RIGHT) else inset
		var u := 0.0 if occupied.has(cell + Vector2i.UP) else inset
		var d := 0.0 if occupied.has(cell + Vector2i.DOWN) else inset
		tops.append(rect_poly(Rect2(Vector2(cell) * c + Vector2(l, u), Vector2(c - l - r, c - u - d))))
	for top in tops:
		_soft_poly(ops, top, Vector2(c * 0.02, h + c * 0.03) * shadow_scale, c * 0.05 * shadow_scale, Color(t.shadow, 0.50))
	# Every side face before any top face, so a lower cell's top covers the upper cell's side.
	for top in tops:
		_poly(ops, shifted(top, Vector2(0, h)), [col.lerp(Color.BLACK, 0.36)])
	for top in tops:
		_poly(ops, top, [col.lerp(Color.WHITE, 0.10)])
	if not hidden_mode and counter_color_name != "" and counter_color_name != color_name:
		var inner_col := t.piece_color(counter_color_name)
		for cell in cells:
			var ir := Rect2(Vector2(cell) * c, Vector2(c, c)).grow(-c * 0.28)
			_poly(ops, rect_poly(ir.grow(c * 0.03)), [Color(0.12, 0.14, 0.20, 0.90)])
			_poly(ops, rect_poly(ir), [inner_col])

## One extruded enamel piece: ambient and contact shadow, side face, top face with a vertical
## gradient, a soft sheen, a bevel, a specular lip on its upward edges and an embossed glyph.
## `shadow_scale` grows the shadow offset and blur (1.5 while the piece is dragged).
func _build_piece(ops: Array[Dictionary], body: PackedVector2Array, cells: Array[Vector2i], color_name: String, c: float, shadow_scale: float, hidden_mode: bool = false, skip_glyph: bool = false, counter_color_name: String = "") -> void:
	var t := tokens
	var col := Color(0.34, 0.38, 0.46) if hidden_mode else t.piece_color(color_name)
	var h := c * t.piece_thickness
	var top := INF
	var bottom := -INF
	for p in body:
		top = minf(top, p.y)
		bottom = maxf(bottom, p.y)
	# Shadows on the cells below.
	_soft_poly(ops, body, Vector2(c * 0.05, h + c * 0.14) * shadow_scale, c * 0.18 * shadow_scale, Color(t.shadow, 0.28))
	_soft_poly(ops, body, Vector2(c * 0.02, h + c * 0.03) * shadow_scale, c * 0.05 * shadow_scale, Color(t.shadow, 0.50))
	# Side face: the body swept down by its thickness, darker.
	var side := col.lerp(Color.BLACK, 0.36)
	var swept := body
	for k in [0.34, 0.67, 1.0]:
		var merged := _largest(Geometry2D.merge_polygons(swept, shifted(body, Vector2(0, h * k))))
		if merged.size() < 3:
			# A failed merge would lose the side face: keep the body shifted down instead.
			fallback_shapes += 1
			swept = shifted(body, Vector2(0, h))
			break
		swept = merged
	_poly(ops, swept, [side])
	var lower := Geometry2D.clip_polygons(shifted(body, Vector2(0, h)), shifted(body, Vector2(0, h * 0.5)))
	for part in lower:
		_poly(ops, part, [Color(0, 0, 0, 0.12)])
	# Top face.
	_poly(ops, body, vgrad(body, top, bottom, col.lerp(Color.WHITE, 0.20), col.lerp(Color.BLACK, 0.05)))
	var unit_tex := null if hidden_mode else _tex("res://assets/art08/board/unit_%s.png" % color_name)
	if unit_tex != null:
		for cell in cells:
			var cr := Rect2(Vector2(cell) * c, Vector2(c, c)).grow(-c * 0.14)
			_tex_rect(ops, unit_tex, cr, Color(1, 1, 1, 0.26))
	# Soft sheen along the top of every arm (light from above), two nested bands.
	for inner in Geometry2D.offset_polygon(body, -c * 0.10, Geometry2D.JOIN_ROUND):
		for depth in [0.34, 0.20]:
			for band in Geometry2D.clip_polygons(inner, shifted(inner, Vector2(0, c * depth))):
				if signed_area(band) * signed_area(inner) > 0.0:
					_poly(ops, band, [Color(1, 1, 1, 0.10)])
	# Bevel (light from the top-left) and the specular lip along upward edges.
	_bevel_into(ops, body, c * 0.05, Color(1, 1, 1, 0.60), Color(col.lerp(Color.BLACK, 0.45), 0.45))
	for inset in Geometry2D.offset_polygon(body, -c * 0.035, Geometry2D.JOIN_ROUND):
		_edges_facing(ops, inset, Vector2.UP, c * 0.035, Color(1, 1, 1, 0.55))
	# Dual-color interior core when counter_color differs from frame color.
	if not hidden_mode and counter_color_name != "" and counter_color_name != color_name:
		var inner_col := t.piece_color(counter_color_name)
		for cell in cells:
			var ir := Rect2(Vector2(cell) * c, Vector2(c, c)).grow(-c * 0.27)
			_poly(ops, rect_poly(ir.grow(c * 0.035)), [Color(0.10, 0.12, 0.18, 0.92)])
			_poly(ops, rect_poly(ir), [inner_col.lerp(Color.WHITE, 0.12)])
	# Embossed glyph on the cell with the most neighbours (skipped when color is hidden or axis-locked).
	if not hidden_mode and not skip_glyph:
		var anchor := _anchor_cell(cells)
		var centre := (Vector2(anchor) + Vector2(0.5, 0.5)) * c
		var r := c * 0.13
		var e := maxf(1.0, c * 0.012)
		var kind := ThemeTokens.glyph_for(color_name)
		_poly(ops, glyph(kind, centre + Vector2(e, e), r), [Color(col.lerp(Color.BLACK, 0.35), 0.45)])
		_poly(ops, glyph(kind, centre - Vector2(e, e) * 0.5, r), [Color(col.lerp(Color.WHITE, 0.45), 0.55)])

## The outline of a piece's top face in piece coordinates: each cell inset only on sides
## without a neighbour (so joins are seamless), then convex corners rounded by `radius` and
## concave corners softened slightly.
static func piece_outline(cells: Array[Vector2i], c: float, inset: float, radius: float) -> PackedVector2Array:
	var occupied := {}
	for cell in cells:
		occupied[cell] = true
	# Rectangles that only touch can stay apart after Clipper's float-to-int rounding at some cell
	# sizes (seen at the 411x891 board area: an L drawn as one cell), so each joined pair is also
	# bridged by a thin connector straddling the shared side, limited to the span both cells
	# cover. The connector lies inside the piece, so the outline is unchanged.
	if cells.is_empty():
		return PackedVector2Array()
	var seam := maxf(0.5, c * 0.01)
	var boxes := {}
	for cell in cells:
		var x0 := float(cell.x) * c + (0.0 if occupied.has(cell + Vector2i.LEFT) else inset)
		var y0 := float(cell.y) * c + (0.0 if occupied.has(cell + Vector2i.UP) else inset)
		var x1 := float(cell.x + 1) * c - (0.0 if occupied.has(cell + Vector2i.RIGHT) else inset)
		var y1 := float(cell.y + 1) * c - (0.0 if occupied.has(cell + Vector2i.DOWN) else inset)
		boxes[cell] = Rect2(x0, y0, x1 - x0, y1 - y0)
	var rects: Array[PackedVector2Array] = []
	for cell in _connected_order(cells, occupied):
		var box: Rect2 = boxes[cell]
		rects.append(rect_poly(box))
		if occupied.has(cell + Vector2i.RIGHT):
			var other: Rect2 = boxes[cell + Vector2i.RIGHT]
			var top := maxf(box.position.y, other.position.y)
			var bottom := minf(box.end.y, other.end.y)
			rects.append(rect_poly(Rect2(box.end.x - seam, top, seam * 2.0, bottom - top)))
		if occupied.has(cell + Vector2i.DOWN):
			var other: Rect2 = boxes[cell + Vector2i.DOWN]
			var left := maxf(box.position.x, other.position.x)
			var right := minf(box.end.x, other.end.x)
			rects.append(rect_poly(Rect2(left, box.end.y - seam, right - left, seam * 2.0)))
	var shape := PackedVector2Array()
	for rect in rects:
		shape = rect if shape.is_empty() else _largest(Geometry2D.merge_polygons(shape, rect))
	var soft := radius * 0.35
	shape = _largest(Geometry2D.offset_polygon(shape, soft, Geometry2D.JOIN_ROUND))
	shape = _largest(Geometry2D.offset_polygon(shape, -soft - radius, Geometry2D.JOIN_ROUND))
	shape = _largest(Geometry2D.offset_polygon(shape, radius, Geometry2D.JOIN_ROUND))
	return shape

## The cells in breadth-first order from the first one, so each cell touches one already
## merged (the input order of a level file need not). Disconnected cells keep their order last.
static func _connected_order(cells: Array[Vector2i], occupied: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var seen := {}
	var queue: Array[Vector2i] = [cells[0]]
	seen[cells[0]] = true
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		out.append(cell)
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + d
			if occupied.has(next) and not seen.has(next):
				seen[next] = true
				queue.append(next)
	for cell in cells:
		if not seen.has(cell):
			out.append(cell)
	return out

## A blurred copy of `poly` approximated by BLUR_LAYERS stacked translucent offsets.
func _soft_poly(ops: Array[Dictionary], poly: PackedVector2Array, offset: Vector2, blur: float, color: Color) -> void:
	for i in BLUR_LAYERS:
		var grow := blur * (float(i) / float(BLUR_LAYERS - 1) - 0.5)
		for layer in (Geometry2D.offset_polygon(poly, grow, Geometry2D.JOIN_ROUND) if absf(grow) > 0.01 else [poly]):
			if Geometry2D.triangulate_polygon(layer).is_empty():
				continue
			ops.append({"t": 0, "p": shifted(layer, offset), "c": PackedColorArray([Color(color, color.a / float(BLUR_LAYERS))])})

## Lines just inside `poly` along every edge whose outward normal points within 60 degrees
## of `toward`.
func _edges_facing(ops: Array[Dictionary], poly: PackedVector2Array, toward: Vector2, width: float, color: Color) -> void:
	var orient := 1.0 if signed_area(poly) > 0.0 else -1.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var dir := b - a
		if dir.length() < 0.01:
			continue
		var n := Vector2(dir.y, -dir.x).normalized() * orient
		if n.dot(toward) < 0.5:
			continue
		_line(ops, a - n * width * 0.5, b - n * width * 0.5, color, width)

## Light from the top-left: a highlight along edges facing up or left, a shade along edges
## facing down or right, each drawn just inside the polygon.
func _bevel(poly: PackedVector2Array, width: float, hi: Color, lo: Color) -> void:
	_bevel_into(_lip_ops, poly, width, hi, lo)

func _bevel_into(ops: Array[Dictionary], poly: PackedVector2Array, width: float, hi: Color, lo: Color) -> void:
	var orient := 1.0 if signed_area(poly) > 0.0 else -1.0
	var light := Vector2(-1, -1).normalized()
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var dir := b - a
		if dir.length() < 0.01:
			continue
		var n := Vector2(dir.y, -dir.x).normalized() * orient   # outward normal
		var facing := n.dot(light)
		if absf(facing) < 0.15:
			continue
		var inward := -n * width * 0.5
		var col := hi if facing > 0.0 else lo
		col.a *= minf(1.0, absf(facing) * 1.4)
		_line(ops, a + inward, b + inward, col, width)

# ---------------------------------------------------------------- frame construction (static)
#
# The frame is built from the convex well and frame outlines and the rectangular openings
# with explicit crossings, not with polygon booleans. The general clipper drops arc vertices
# and misplaces crossings when the ARM build runs under an x86 emulator's ARM translation
# (rounded outlines lose every other vertex); rectangle-only booleans were unaffected. This
# construction uses only segment intersections and vertex walks, so it gives the same
# polygons on every platform, and every result is validated before use.

## Recess, lip pieces and per-rect channel floors for `rects` cut through the band between
## the convex clockwise loops `well` (inside) and `outer`. Each rect must start inside the
## well and end outside the frame, and the rects must not overlap. Returns {} when any of
## that fails or a result does not validate, so the caller can fall back.
static func frame_parts(well: PackedVector2Array, outer: PackedVector2Array, rects: Array[Rect2]) -> Dictionary:
	if rects.is_empty() or well.size() < 3 or outer.size() < 3:
		return {}
	var spans: Array = []
	for i in rects.size():
		var span := _channel_span(well, outer, rects[i])
		if span.is_empty():
			return {}
		span["index"] = i
		spans.append(span)
	spans.sort_custom(func(a, b): return float(a["aw"]) < float(b["aw"]))
	if not _spans_ordered(spans, "aw", "bw", well.size()) or not _spans_ordered(spans, "ao", "bo", outer.size()):
		return {}
	var recess_poly := PackedVector2Array()
	var lips: Array[PackedVector2Array] = []
	var channels: Array = []
	channels.resize(rects.size())
	var m := spans.size()
	for k in m:
		var s: Dictionary = spans[k]
		var nxt: Dictionary = spans[(k + 1) % m]
		_add_points(recess_poly, [s["pw"], s["po"]])
		_add_points(recess_poly, _between(outer, s["ao"], s["bo"]))
		_add_points(recess_poly, [s["qo"], s["qw"]])
		_add_points(recess_poly, _between(well, s["bw"], nxt["aw"]))
		var piece := PackedVector2Array()
		_add_points(piece, [s["qo"]])
		_add_points(piece, _between(outer, s["bo"], nxt["ao"]))
		_add_points(piece, [nxt["po"], nxt["pw"]])
		var back := _between(well, s["bw"], nxt["aw"])
		back.reverse()
		_add_points(piece, back)
		_add_points(piece, [s["qw"]])
		lips.append(_closed(piece))
		var chan := PackedVector2Array()
		_add_points(chan, [s["pw"], s["po"]])
		_add_points(chan, _between(outer, s["ao"], s["bo"]))
		_add_points(chan, [s["qo"], s["qw"]])
		var inner := _between(well, s["aw"], s["bw"])
		inner.reverse()
		_add_points(chan, inner)
		var chans: Array[PackedVector2Array] = [_closed(chan)]
		channels[int(s["index"])] = chans
	recess_poly = _closed(recess_poly)
	# Validation: every shape fillable and clockwise, and the pieces tile the frame exactly.
	var lip_area := 0.0
	for poly in lips:
		if not is_drawable(poly) or signed_area(poly) <= 0.0:
			return {}
		lip_area += signed_area(poly)
	var chan_area := 0.0
	for chans in channels:
		for poly in chans:
			if not is_drawable(poly) or signed_area(poly) <= 0.0:
				return {}
			chan_area += signed_area(poly)
	if not is_drawable(recess_poly) or signed_area(recess_poly) <= 0.0:
		return {}
	var tol := signed_area(outer) * 1e-6 + 0.01
	if absf(signed_area(recess_poly) + lip_area - signed_area(outer)) > tol:
		return {}
	if absf(signed_area(recess_poly) - signed_area(well) - chan_area) > tol:
		return {}
	var recess_list: Array[PackedVector2Array] = [recess_poly]
	return {"recess": recess_list, "lip": lips, "channels": channels}

## The old clipper-based construction, kept only as the fallback when frame_parts() refuses.
static func _clipped_frame_parts(well: PackedVector2Array, outer: PackedVector2Array, rects: Array[Rect2]) -> Dictionary:
	var cut := well
	for rect in rects:
		cut = _largest(Geometry2D.merge_polygons(cut, rect_poly(rect)))
	var recess_list: Array[PackedVector2Array] = []
	var lips: Array[PackedVector2Array] = []
	for poly in Geometry2D.intersect_polygons(cut, outer):
		recess_list.append(poly)
	for poly in Geometry2D.clip_polygons(outer, cut):
		lips.append(poly)
	var channels: Array = []
	for rect in rects:
		var chans: Array[PackedVector2Array] = []
		for hole_part in Geometry2D.intersect_polygons(rect_poly(rect), outer):
			for chan in Geometry2D.clip_polygons(hole_part, well):
				chans.append(chan)
		channels.append(chans)
	return {"recess": recess_list, "lip": lips, "channels": channels}

## Where a rect's two side edges cross the well and the frame. "a" is the side met first
## walking the well clockwise. Params are edge index + fraction along the edge.
static func _channel_span(well: PackedVector2Array, outer: PackedVector2Array, rect: Rect2) -> Dictionary:
	var corners := rect_poly(rect)
	var inside: Array[bool] = []
	for p in corners:
		inside.append(Geometry2D.is_point_in_polygon(p, well))
	var sides: Array = []
	for k in 4:
		var p := corners[k]
		var q := corners[(k + 1) % 4]
		if inside[k] == inside[(k + 1) % 4]:
			continue
		var from := p if inside[k] else q
		var to := q if inside[k] else p
		if not Geometry2D.is_point_in_polygon(from, outer) or Geometry2D.is_point_in_polygon(to, outer):
			return {}
		var hw := _crossing(well, from, to)
		var ho := _crossing(outer, from, to)
		if hw.is_empty() or ho.is_empty():
			return {}
		sides.append([hw, ho])
	if sides.size() != 2:
		return {}
	var n := float(well.size())
	var first: Array = sides[0]
	var second: Array = sides[1]
	if fposmod(float(second[0][0]) - float(first[0][0]), n) > n * 0.5:
		first = sides[1]
		second = sides[0]
	return {"aw": first[0][0], "pw": first[0][1], "ao": first[1][0], "po": first[1][1],
		"bw": second[0][0], "qw": second[0][1], "bo": second[1][0], "qo": second[1][1]}

## The single crossing of segment from-to with a closed loop: [param, point], or [] if the
## segment crosses it zero or several times.
static func _crossing(poly: PackedVector2Array, from: Vector2, to: Vector2) -> Array:
	var found: Array = []
	var n := poly.size()
	for j in n:
		var a := poly[j]
		var b := poly[(j + 1) % n]
		var hit: Variant = Geometry2D.segment_intersects_segment(a, b, from, to)
		if hit == null:
			continue
		var pt: Vector2 = hit
		var dup := false
		for f in found:
			if (f[1] as Vector2).distance_to(pt) < 1e-4:
				dup = true
		if not dup:
			found.append([float(j) + clampf(a.distance_to(pt) / maxf(a.distance_to(b), 1e-9), 0.0, 0.999999), pt])
	return found[0] if found.size() == 1 else []

## True when the spans, in their order, are disjoint and wind once round a loop of n edges.
static func _spans_ordered(spans: Array, a: String, b: String, n: int) -> bool:
	var total := 0.0
	var m := spans.size()
	for k in m:
		var inside := fposmod(float(spans[k][b]) - float(spans[k][a]), float(n))
		var gap := fposmod(float(spans[(k + 1) % m][a]) - float(spans[k][b]), float(n))
		if inside <= 0.0 or (m > 1 and gap <= 0.0):
			return false
		total += inside + gap
	return absf(total - float(n)) < 1e-6 if m > 1 else true

## Loop vertices strictly after param `from` up to param `to`, walking clockwise.
static func _between(poly: PackedVector2Array, from: float, to: float) -> PackedVector2Array:
	var n := poly.size()
	var i0 := int(floor(from))
	var count := posmod(int(floor(to)) - i0, n)
	if count == 0 and to < from:
		count = n
	var out := PackedVector2Array()
	for k in range(1, count + 1):
		out.append(poly[(i0 + k) % n])
	return out

static func _add_points(out: PackedVector2Array, pts) -> void:
	for p: Vector2 in pts:
		if out.is_empty() or out[out.size() - 1].distance_to(p) > 1e-3:
			out.append(p)

static func _closed(poly: PackedVector2Array) -> PackedVector2Array:
	while poly.size() > 1 and poly[0].distance_to(poly[poly.size() - 1]) <= 1e-3:
		poly.remove_at(poly.size() - 1)
	return poly

## Sutherland-Hodgman: `subject` clipped to the convex clockwise loop `clip`. Exact for a
## connected result, which is all the lip shadows need.
static func clip_convex(subject: PackedVector2Array, clip: PackedVector2Array) -> PackedVector2Array:
	var out := subject
	var n := clip.size()
	for i in n:
		if out.size() < 3:
			return PackedVector2Array()
		var a := clip[i]
		var e := clip[(i + 1) % n] - a
		var input := out
		out = PackedVector2Array()
		var m := input.size()
		for j in m:
			var p := input[j]
			var q := input[(j + 1) % m]
			var dp := e.cross(p - a)
			var dq := e.cross(q - a)
			if dp >= -1e-6:
				_add_points(out, [p])
			if (dp >= -1e-6) != (dq >= -1e-6):
				_add_points(out, [p + (q - p) * clampf(dp / (dp - dq), 0.0, 1.0)])
	return _closed(out)

# ---------------------------------------------------------------- shape helpers (static)

## Rounded rectangle, clockwise on screen (positive signed area in y-down coordinates).
static func rounded_rect(rect: Rect2, radius: float) -> PackedVector2Array:
	var r := clampf(radius, 0.0, minf(rect.size.x, rect.size.y) * 0.5)
	var pts := PackedVector2Array()
	var centres := [rect.position + Vector2(r, r), Vector2(rect.end.x - r, rect.position.y + r),
		rect.end - Vector2(r, r), Vector2(rect.position.x + r, rect.end.y - r)]
	var starts := [PI, PI * 1.5, 0.0, PI * 0.5]
	for k in 4:
		for s in CORNER_SEGMENTS + 1:
			var a: float = starts[k] + (PI * 0.5) * float(s) / float(CORNER_SEGMENTS)
			var p: Vector2 = centres[k] + Vector2(cos(a), sin(a)) * r
			# A side exactly 2 r long makes two corners meet: skip the repeated point, or the
			# polygon cannot be triangulated.
			if pts.is_empty() or pts[pts.size() - 1].distance_to(p) > 0.01:
				pts.append(p)
	if pts.size() > 1 and pts[0].distance_to(pts[pts.size() - 1]) <= 0.01:
		pts.remove_at(pts.size() - 1)
	return pts

static func rect_poly(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])

static func shifted(poly: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in poly:
		out.append(p + by)
	return out

static func signed_area(poly: PackedVector2Array) -> float:
	var s := 0.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		s += a.x * b.y - b.x * a.y
	return s * 0.5

static func vgrad(poly: PackedVector2Array, top: float, bottom: float, c0: Color, c1: Color) -> PackedColorArray:
	var cols := PackedColorArray()
	for p in poly:
		cols.append(c0.lerp(c1, clampf((p.y - top) / maxf(bottom - top, 0.001), 0.0, 1.0)))
	return cols

static func glyph(kind: String, centre: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	match kind:
		"square":
			return rounded_rect(Rect2(centre - Vector2(r, r) * 0.85, Vector2(r, r) * 1.7), r * 0.2)
		"triangle":
			return PackedVector2Array([centre + Vector2(0, -r), centre + Vector2(r * 1.05, r * 0.8), centre + Vector2(-r * 1.05, r * 0.8)])
		"diamond":
			return PackedVector2Array([centre + Vector2(0, -r * 1.1), centre + Vector2(r, 0), centre + Vector2(0, r * 1.1), centre + Vector2(-r, 0)])
		"star":
			for i in 10:
				var a := -PI * 0.5 + PI * float(i) / 5.0
				pts.append(centre + Vector2(cos(a), sin(a)) * (r * 1.1 if i % 2 == 0 else r * 0.48))
			return pts
		"hexagon":
			for i in 6:
				var a := PI * float(i) / 3.0
				pts.append(centre + Vector2(cos(a), sin(a)) * r)
			return pts
	for i in 16:
		var a := TAU * float(i) / 16.0
		pts.append(centre + Vector2(cos(a), sin(a)) * r)
	return pts

static func _side_dir(side: String) -> Vector2i:
	match side:
		"left":
			return Vector2i(-1, 0)
		"right":
			return Vector2i(1, 0)
		"top":
			return Vector2i(0, -1)
	return Vector2i(0, 1)

## The coordinate of a rect's edge on `side` (x for left / right, y for top / bottom).
static func _edge(rect: Rect2, side: String) -> float:
	match side:
		"left":
			return rect.position.x
		"right":
			return rect.end.x
		"top":
			return rect.position.y
	return rect.end.y

static func _largest(polys: Array) -> PackedVector2Array:
	var best := PackedVector2Array()
	var best_area := -1.0
	for poly in polys:
		var area := absf(signed_area(poly))
		if area > best_area:
			best_area = area
			best = poly
	return best

# ---------------------------------------------------------------- op recording

func _poly(ops: Array[Dictionary], pts: PackedVector2Array, cols) -> void:
	if pts.size() < 3:
		bad_polygons += 1   # a degenerate shape is a dropped shape too, never silent
		return
	if Geometry2D.triangulate_polygon(pts).is_empty():
		bad_polygons += 1   # tests require zero: the renderer would drop this shape
		return
	var colors := PackedColorArray(cols)
	ops.append({"t": 0, "p": pts, "c": colors})
	if colors[0].a < 0.99:
		return   # an outline would double the alpha along a translucent edge
	# draw_polygon is not antialiased: a 1 px antialiased outline in the same colours smooths it.
	var loop := pts.duplicate()
	loop.append(pts[0])
	var loop_cols := PackedColorArray()
	for i in loop.size():
		loop_cols.append(colors[i % colors.size()])
	ops.append({"t": 1, "p": loop, "c": loop_cols, "w": 1.0})

func _line(ops: Array[Dictionary], a: Vector2, b: Vector2, color: Color, width: float) -> void:
	ops.append({"t": 2, "a": a, "b": b, "c": color, "w": width})

func _tex_rect(ops: Array[Dictionary], tex: Texture2D, r: Rect2, mod: Color = Color.WHITE) -> void:
	if tex != null:
		ops.append({"t": 3, "tex": tex, "r": r, "mod": mod})

func _tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	var t: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_tex_cache[path] = t
	return t

func _gate_atlas(path: String, is_horiz: bool) -> Texture2D:
	var key := "atlas|%s|%s" % [path, str(is_horiz)]
	if _tex_cache.has(key):
		return _tex_cache[key]
	var base := _tex(path)
	if base == null:
		_tex_cache[key] = null
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = base
	atlas.region = Rect2(52, 2, 95, 51) if is_horiz else Rect2(2, 52, 51, 95)
	_tex_cache[key] = atlas
	return atlas

## A blurred rounded-rect shadow approximated by BLUR_LAYERS stacked translucent shapes.
func _soft(ops: Array[Dictionary], rect: Rect2, radius: float, offset: Vector2, blur: float, color: Color) -> void:
	for i in BLUR_LAYERS:
		var grow := blur * (float(i) / float(BLUR_LAYERS - 1) - 0.5)
		var layer := rounded_rect(rect.grow(grow), radius + grow)
		ops.append({"t": 0, "p": shifted(layer, offset), "c": PackedColorArray([Color(color, color.a / float(BLUR_LAYERS))])})
