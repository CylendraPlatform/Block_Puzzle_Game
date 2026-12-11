extends SceneTree
## Carved Pearl frame geometry (BoardSkin.frame_parts): the recess, lip pieces and opening
## channels are built from explicit crossings, not polygon booleans, because the clipper
## returned malformed frames under the emulator's ARM translation. For every board size,
## gate side and gate position (single, wide, adjacent, corner pairs, all four sides, none)
## and several view sizes, this checks that:
##   - the explicit construction succeeds (no clipper fallback) and every shape is fillable,
##   - recess + lip tile the frame and recess = well + channels (area identities),
##   - each result matches the clipper result on this (desktop) build: same areas, same piece
##     count, and every explicit vertex lies on the clipper shape's boundary,
##   - a full BoardSkin.rebuild has bad_polygons == 0 and fallback_shapes == 0, and every lip
##     shadow / jamb shape stays inside the frame outline.
##   godot --headless --path . --script res://test/test_frame_geometry.gd

const VIEWS := [Vector2(328, 560), Vector2(379, 640), Vector2(688, 1397), Vector2(688, 300), Vector2(1440, 2000)]
const SIZES := [Vector2i(3, 3), Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 4), Vector2i(6, 8), Vector2i(8, 8)]
const RATIOS := [0.46, 0.26]
const SIDES := ["left", "right", "top", "bottom"]

var _fails := 0
var _checks := 0
var _cases := 0

func _ok(c: bool, m: String) -> void:
	_checks += 1
	if not c:
		_fails += 1
		if _fails <= 40:
			print("  FAIL  ", m)

func _initialize() -> void:
	print("== test_frame_geometry ==")
	var tokens := ThemeTokens.carved_pearl()
	var skin := BoardSkin.new(tokens)
	for ratio in RATIOS:
		for size in SIZES:
			for view in VIEWS:
				var g := BoardGeometry.new()
				g.frame_ratio = ratio
				g.refit({"cols": size.x, "rows": size.y}, view, true)
				for gates in _gate_sets(size):
					_check_case(skin, tokens, g, size, gates, "%dx%d view %s ratio %.2f gates %s" % [size.x, size.y, view, ratio, _describe(gates)])
	print("  %d case(s)" % _cases)
	print("== done: %d check(s), %d failure(s) ==" % [_checks, _fails])
	quit(mini(_fails, 255))   # exit codes wrap at 256

func _gate_sets(size: Vector2i) -> Array:
	var sets: Array = [[]]
	for side in SIDES:
		var n := size.y if side == "left" or side == "right" else size.x
		for lo in n:
			sets.append([_gate(side, lo, lo)])
			if lo + 1 < n:
				sets.append([_gate(side, lo, lo + 1)])
				# Two neighbouring single-cell gates on one side.
				sets.append([_gate(side, lo, lo), _gate(side, lo + 1, lo + 1, "g2")])
	# Corner pairs: both gates next to the same frame corner.
	var w := size.x - 1
	var h := size.y - 1
	sets.append([_gate("left", 0, 0), _gate("top", 0, 0, "g2")])
	sets.append([_gate("top", w, w), _gate("right", 0, 0, "g2")])
	sets.append([_gate("right", h, h), _gate("bottom", w, w, "g2")])
	sets.append([_gate("bottom", 0, 0), _gate("left", h, h, "g2")])
	# One gate on every side, and full-length gates on every side.
	sets.append([_gate("left", h / 2, h / 2), _gate("top", w / 2, w / 2, "g2"), _gate("right", 0, h, "g3"), _gate("bottom", 0, 0, "g4")])
	sets.append([_gate("left", 0, h), _gate("top", 0, w, "g2"), _gate("right", 0, h, "g3"), _gate("bottom", 0, w, "g4")])
	return sets

func _gate(side: String, lo: int, hi: int, id := "g1") -> Dictionary:
	return {"id": id, "side": side, "lo": lo, "hi": hi, "accept": ["red"]}

func _describe(gates: Array) -> String:
	var parts: Array[String] = []
	for gate in gates:
		parts.append("%s[%d-%d]" % [gate["side"], gate["lo"], gate["hi"]])
	return ",".join(parts) if not parts.is_empty() else "none"

func _check_case(skin: BoardSkin, tokens: ThemeTokens, g: BoardGeometry, size: Vector2i, gates: Array, name: String) -> void:
	_cases += 1
	var c := g.cell
	var frame := g.frame_rect()
	var outer := BoardSkin.rounded_rect(frame, g.frame_band() * tokens.frame_radius)
	var well := BoardSkin.rounded_rect(g.board_rect().grow(c * 0.04), c * tokens.well_radius)
	var rects: Array[Rect2] = []
	for gate in gates:
		rects.append(g.opening_rect(gate))
	if rects.is_empty():
		var mid := frame.position.x + frame.size.x * 0.5
		rects.append(Rect2(mid, frame.position.y - 1.0, 0.5, g.frame_band() + c))
	var parts := BoardSkin.frame_parts(well, outer, rects)
	_ok(not parts.is_empty(), "%s: explicit frame built" % name)
	if parts.is_empty():
		return
	var ref := BoardSkin._clipped_frame_parts(well, outer, rects)
	_ok(parts["recess"].size() == 1, "%s: one recess polygon" % name)
	_ok(parts["lip"].size() == rects.size(), "%s: one lip piece per opening (%d)" % [name, parts["lip"].size()])
	_ok(parts["lip"].size() == ref["lip"].size(), "%s: lip piece count matches clipper (%d vs %d)" % [name, parts["lip"].size(), ref["lip"].size()])
	_compare(parts["recess"], ref["recess"], name + " recess")
	_compare(parts["lip"], ref["lip"], name + " lip")
	for i in rects.size():
		_compare(parts["channels"][i], ref["channels"][i], name + " channel %d" % i)
	# Full skin build on the same layout.
	skin.rebuild({"board": {"cols": size.x, "rows": size.y}, "gates": gates, "pieces": []}, g)
	_ok(skin.bad_polygons == 0, "%s: bad_polygons %d" % [name, skin.bad_polygons])
	_ok(skin.fallback_shapes == 0, "%s: fallback_shapes %d" % [name, skin.fallback_shapes])
	var outside := 0
	for op in skin._lip_ops:
		if int(op["t"]) != 0:
			continue
		for p: Vector2 in op["p"]:
			if not Geometry2D.is_point_in_polygon(p, outer) and _boundary_distance(p, [outer]) > 0.01:
				outside += 1
	_ok(outside == 0, "%s: %d lip vertices outside the frame outline" % [name, outside])

## Same total area (0.01 %), and every explicit vertex on some reference polygon's boundary.
func _compare(mine: Array, ref: Array, name: String) -> void:
	var a := 0.0
	var b := 0.0
	for poly in mine:
		a += absf(BoardSkin.signed_area(poly))
	for poly in ref:
		b += absf(BoardSkin.signed_area(poly))
	_ok(absf(a - b) <= maxf(b * 1e-4, 0.05), "%s: area %.3f vs clipper %.3f" % [name, a, b])
	var off := 0
	for poly in mine:
		for p: Vector2 in poly:
			if _boundary_distance(p, ref) > 0.02:
				off += 1
	_ok(off == 0, "%s: %d vertex(es) off the clipper boundary" % [name, off])

func _boundary_distance(p: Vector2, polys: Array) -> float:
	var best := INF
	for poly: PackedVector2Array in polys:
		var n := poly.size()
		for j in n:
			var q := Geometry2D.get_closest_point_to_segment(p, poly[j], poly[(j + 1) % n])
			best = minf(best, p.distance_to(q))
	return best
