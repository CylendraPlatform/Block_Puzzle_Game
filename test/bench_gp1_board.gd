extends SceneTree
## GP-1 step 2a benchmark (desktop, windowed; not a device measurement and not FPS).
## Prototype levels A, B and C at the Galaxy M31 board area, the current unskinned board
## (baseline) against the Carved Pearl skin. Per redraw it records:
##   - script time of BoardViewV2._draw() (the part that runs every frame),
##   - how often the skin layers redraw (must be 0 after the first frame: they are retained),
##   - the engine's draw calls and primitives for the frame (a rough GPU-side cost proxy),
## and once per level the skin build time. Modes are interleaved over ROUNDS rounds.
##   godot --path . --script res://test/bench_gp1_board.gd

const VIEW_SIZE := Vector2(662, 983)
const LEVEL_DIR := "res://design/gate_proto/levels/"
const LEVELS := ["proto_a", "proto_b", "proto_c"]
const FRAMES := 120
const ROUNDS := 5

class TimedView extends BoardViewV2:
	var draw_usec := 0
	var draws := 0
	func _draw() -> void:
		var t := Time.get_ticks_usec()
		super._draw()
		draw_usec += Time.get_ticks_usec() - t
		draws += 1

func _initialize() -> void:
	print("== bench_gp1_board (%s, %s) ==" % [OS.get_processor_name(), RenderingServer.get_video_adapter_name()])
	root.size = Vector2i(720, 1560)
	var page := ColorRect.new()
	page.color = ThemeTokens.carved_pearl().page
	page.size = Vector2(720, 1560)
	root.add_child(page)
	var results := {"plain": [], "pearl": []}
	var builds: Array = []
	for round_i in ROUNDS:
		for mode in (["plain", "pearl"] if round_i % 2 == 0 else ["pearl", "plain"]):
			for level in LEVELS:
				var row: Dictionary = await _measure(level, mode == "pearl")
				results[mode].append(row)
				if mode == "pearl":
					builds.append(row["build_us"])
	for mode in ["plain", "pearl"]:
		var rows: Array = results[mode]
		var draw_us: Array = rows.map(func(r): return r["draw_us"])
		print("%s: _draw us/redraw median %.1f (min %.1f, max %.1f); draw calls/frame median %d; primitives/frame median %d; skin layer redraws while timed: %d" % [
			mode, _median(draw_us), _min(draw_us), _max(draw_us),
			int(_median(rows.map(func(r): return r["calls"]))), int(_median(rows.map(func(r): return r["prims"]))),
			rows.reduce(func(acc, r): return acc + int(r["layer_draws"]), 0)])
		for level in LEVELS:
			var mine: Array = rows.filter(func(r): return r["level"] == level)
			print("  %s %s: _draw median %.1f us, draw calls %d, primitives %d" % [mode, level, _median(mine.map(func(r): return r["draw_us"])), int(_median(mine.map(func(r): return r["calls"]))), int(_median(mine.map(func(r): return r["prims"])))])
	print("pearl skin build us/level: median %.0f, max %.0f (n=%d)" % [_median(builds), _max(builds), builds.size()])
	quit(0)

func _measure(level: String, skinned: bool) -> Dictionary:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(LEVEL_DIR + level + ".json"))
	var defn: Dictionary = LevelLoader.load_definition(raw if raw is Dictionary else {})["definition"]
	var view := TimedView.new()
	view.center_vertically = true
	view.position = Vector2(29, 265)
	view.size = VIEW_SIZE
	root.add_child(view)
	if skinned:
		view.set_skin(BoardSkin.new(ThemeTokens.carved_pearl()))
	view.show_state(defn, PuzzleState.from_definition(defn))
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var layer_before := _layer_draws(view)
	view.draw_usec = 0
	view.draws = 0
	var calls: Array = []
	var prims: Array = []
	for _i in FRAMES:
		view.queue_redraw()
		await RenderingServer.frame_post_draw
		calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		prims.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var row := {"level": level, "draw_us": float(view.draw_usec) / maxf(1.0, float(view.draws)),
		"calls": _median(calls), "prims": _median(prims), "layer_draws": _layer_draws(view) - layer_before,
		"build_us": float(view.skin.last_build_usec) if skinned else 0.0}
	view.queue_free()
	await process_frame
	return row

func _layer_draws(view: BoardViewV2) -> int:
	var n := 0
	for layer in view.skin_layers():
		if layer != null:
			n += layer.draws
	return n

func _median(values: Array) -> float:
	var v := values.duplicate()
	v.sort()
	return float(v[v.size() / 2]) if not v.is_empty() else 0.0

func _min(values: Array) -> float:
	return float(values.min()) if not values.is_empty() else 0.0

func _max(values: Array) -> float:
	return float(values.max()) if not values.is_empty() else 0.0
