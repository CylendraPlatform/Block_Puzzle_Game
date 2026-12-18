extends Node
## WP-B2 Performance Suite Runner for Galaxy M31 & desktop diagnostics.
## Activated only by `--perf_suite` or `debug/perf_suite=true`.

const TARGETS := [
	{"id": "a06", "idx": 5},
	{"id": "a13", "idx": 12},
	{"id": "a19", "idx": 18},
	{"id": "a25", "idx": 24},
	{"id": "a28", "idx": 27},
	{"id": "a30", "idx": 29},
]
const SETTLE_FRAMES := 20
const MEASURE_FRAMES := 120

func _ready() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	print("PT06B_PERF_START | device=%s | os=%s" % [OS.get_model_name(), OS.get_name()])
	var root := get_tree().root
	var gs_scene := load("res://scenes/GameScreen.tscn") as PackedScene
	for t in TARGETS:
		var lid := str(t["id"])
		var idx := int(t["idx"])
		GameLaunch.alpha30_preview(idx)
		var gs := gs_scene.instantiate()
		root.add_child(gs)
		for _i in SETTLE_FRAMES:
			await get_tree().process_frame

		var board: BoardViewV2 = gs._board
		if board == null or board.state == null:
			print("PT06B_PERF | level=%s | ERROR=board_null" % lid)
			gs.queue_free()
			await get_tree().process_frame
			continue

		# 1. Idle phase
		await _measure_phase(lid, "idle", board, false)

		# 2. Active phase (simulated drag back & forth on first movable piece)
		await _measure_phase(lid, "active", board, true)

		gs.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame

	print("PT06B_PERF_DONE")
	get_tree().quit(0)

func _measure_phase(lid: String, phase: String, board: BoardViewV2, simulate_drag: bool) -> void:
	board.reset_perf_counters()
	var samples_ms: Array[float] = []
	var touch_lats_ms: Array[float] = []
	var mem_start := OS.get_static_memory_usage()

	var drag_start_px := Vector2.ZERO
	var drag_delta := Vector2.ZERO
	if simulate_drag:
		var picked := _find_movable_piece_px(board)
		drag_start_px = picked["center"]
		drag_delta = picked["delta"]
		var press := InputEventScreenTouch.new()
		press.index = 0
		press.pressed = true
		press.position = drag_start_px
		board._gui_input(press)

	for f in MEASURE_FRAMES:
		if simulate_drag:
			var wave := sin(float(f) * 0.25)
			var drag := InputEventScreenDrag.new()
			drag.index = 0
			drag.position = drag_start_px + drag_delta * ((wave + 1.0) * 0.5)
			var t_in := Time.get_ticks_usec()
			board._gui_input(drag)
			await RenderingServer.frame_post_draw
			var t_out := Time.get_ticks_usec()
			touch_lats_ms.append(float(t_out - t_in) / 1000.0)
			samples_ms.append(get_process_delta_time() * 1000.0)
		else:
			await get_tree().process_frame
			samples_ms.append(get_process_delta_time() * 1000.0)

	if simulate_drag:
		var rel := InputEventScreenTouch.new()
		rel.index = 0
		rel.pressed = false
		rel.position = drag_start_px
		board._gui_input(rel)

	var mem_end := OS.get_static_memory_usage()
	samples_ms.sort()
	var n := samples_ms.size()
	var total_ms := 0.0
	for v in samples_ms:
		total_ms += v
	var p50 := samples_ms[mini(n - 1, int(floor(n * 0.50)))]
	var p95 := samples_ms[mini(n - 1, int(floor(n * 0.95)))]
	var p99 := samples_ms[mini(n - 1, int(floor(n * 0.99)))]
	var avg_fps := (float(n) * 1000.0) / maxf(1.0, total_ms)

	var lat_p50 := 0.0
	var lat_p95 := 0.0
	if not touch_lats_ms.is_empty():
		touch_lats_ms.sort()
		var ln := touch_lats_ms.size()
		lat_p50 = touch_lats_ms[mini(ln - 1, int(floor(ln * 0.50)))]
		lat_p95 = touch_lats_ms[mini(ln - 1, int(floor(ln * 0.95)))]

	var proc_us := float(board.perf_process_usec) / float(MEASURE_FRAMES)
	var lay_us := float(board.perf_layout_usec) / float(MEASURE_FRAMES)
	var mem_mb := float(mem_end) / (1024.0 * 1024.0)
	var mem_delta_kb := float(int(mem_end) - int(mem_start)) / 1024.0

	print("PT06B_PERF | level=%s | phase=%s | n=%d | p50=%.2fms | p95=%.2fms | p99=%.2fms | fps=%.1f | draws_b=%d | draws_c=%d | draws_d=%d | proc_us=%.1f | lay_us=%.1f | lat_p50=%.2fms | lat_p95=%.2fms | mem_mb=%.2f | mem_dkb=%.1f" % [
		lid, phase, n, p50, p95, p99, avg_fps,
		board.perf_board_draws, board.perf_cues_draws, board.perf_doors_draws,
		proc_us, lay_us, lat_p50, lat_p95, mem_mb, mem_delta_kb
	])

func _find_movable_piece_px(board: BoardViewV2) -> Dictionary:
	var acts := PuzzleEngine.legal_actions(board.definition, board.state)
	for a in acts:
		if a.kind == PuzzleAction.MOVE:
			var origin: Vector2i = board.state.pieces[a.piece_id]["pos"]
			var center := board.cell_center(origin)
			var target := board.cell_center(a.landing)
			return {"center": center, "delta": (target - center) * 0.5}
	return {"center": board.board_rect().get_center(), "delta": Vector2(board._cell * 0.4, 0)}
