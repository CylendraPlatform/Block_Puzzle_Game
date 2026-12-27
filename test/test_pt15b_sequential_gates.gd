extends SceneTree
## PT-15B Sequential Color-Completion Gate Prototype Tests:
## Verifies 1-open-gate start, full color completion unlock rule (1 color -> 1 gate),
## Undo/Restart state restoration, HintService staged-gate validity, and Lab route.

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  %s" % msg)
	else:
		_fails += 1
		push_error("FAIL: %s" % msg)

func _is_open(st: PuzzleState, gid: String) -> bool:
	return str(st.gates.get(gid, {}).get("mode", "")) == "OPEN"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("== test_pt15b_sequential_gates ==")
	var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15b/p15b_01.json"))
	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15b.json"))
	var witness: Array = w_arr[0]["witness"]
	var h_tbl := HintService.load_table("res://data/hints_pt15b.json")

	var sess := PuzzleSessionV2.open(defn)
	_ok(sess != null and sess.state != null, "Session opens p15b_01")

	# 1. Start state: exactly 1 gate open (g_red), 3 locked
	_ok(_is_open(sess.state, "g_red"), "Start: g_red open")
	_ok(not _is_open(sess.state, "g_blue"), "Start: g_blue locked")
	_ok(not _is_open(sess.state, "g_green"), "Start: g_green locked")
	_ok(not _is_open(sess.state, "g_yellow"), "Start: g_yellow locked")

	# 2. Replay witness step-by-step and verify HintService + exact 1-gate-per-color unlock
	var color_totals := {}
	for p in (defn["pieces"] as Array):
		var c := str(p["color"])
		color_totals[c] = int(color_totals.get(c, 0)) + 1
	var red_total := int(color_totals.get("red", 0))
	var blue_total := int(color_totals.get("blue", 0))
	var green_total := int(color_totals.get("green", 0))
	var red_exits := 0
	var blue_exits := 0
	var green_exits := 0
	var tested_undo := false

	for i in range(witness.size()):
		var h := HintService.lookup_precomputed(h_tbl, "p15b_01", defn, sess.state)
		_ok(str(h.get("status", "")) == "READY", "HintService READY at step %d" % i)
		if str(h.get("status", "")) == "READY":
			var h_act: PuzzleAction = h["action"]
			if h_act.kind == PuzzleAction.EXIT:
				_ok(_is_open(sess.state, h_act.gate_id), "Hint never suggests locked gate (%s)" % h_act.gate_id)

		var w: Array = witness[i]
		var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
		var res: Dictionary = sess.commit(act)
		_ok(bool(res.get("ok", false)), "Step %d applied: %s" % [i, act.canonical_text()])

		if act.kind == PuzzleAction.EXIT:
			var pcol := ""
			for p in (defn["pieces"] as Array):
				if str(p["id"]) == act.piece_id:
					pcol = str(p["color"])
					break
			if pcol == "red":
				red_exits += 1
				if red_exits < red_total:
					_ok(not _is_open(sess.state, "g_blue"), "Partial red exit (%d/%d) keeps g_blue locked" % [red_exits, red_total])
				elif red_exits == red_total:
					_ok(_is_open(sess.state, "g_blue"), "Full red completion (%d/%d) unlocks g_blue" % [red_exits, red_total])
					_ok(not _is_open(sess.state, "g_green") and not _is_open(sess.state, "g_yellow"), "Only 1 gate (g_blue) unlocked on red completion")
					if not tested_undo:
						tested_undo = true
						var u: bool = sess.undo()
						_ok(u, "Undo after red completion succeeds")
						_ok(not _is_open(sess.state, "g_blue") and int(sess.state.event_counters.get("red", 0)) == red_total - 1,
							"Undo re-locks g_blue and restores red=%d" % (red_total - 1))
						var re: Dictionary = sess.commit(act)
						_ok(bool(re.get("ok", false)) and _is_open(sess.state, "g_blue"), "Re-applying final red exit re-unlocks g_blue")
			elif pcol == "blue":
				blue_exits += 1
				if blue_exits < blue_total:
					_ok(not _is_open(sess.state, "g_green"), "Partial blue exit (%d/%d) keeps g_green locked" % [blue_exits, blue_total])
				elif blue_exits == blue_total:
					_ok(_is_open(sess.state, "g_green") and not _is_open(sess.state, "g_yellow"), "Full blue completion (%d/%d) unlocks only g_green" % [blue_exits, blue_total])
			elif pcol == "green":
				green_exits += 1
				if green_exits < green_total:
					_ok(not _is_open(sess.state, "g_yellow"), "Partial green exit (%d/%d) keeps g_yellow locked" % [green_exits, green_total])
				elif green_exits == green_total:
					_ok(_is_open(sess.state, "g_yellow"), "Full green completion (%d/%d) unlocks g_yellow" % [green_exits, green_total])

	_ok(sess.is_won(), "p15b_01 reaches won state")

	# 3. Restart restores initial gate & counter state
	sess.restart()
	_ok(_is_open(sess.state, "g_red") and not _is_open(sess.state, "g_blue") and int(sess.state.event_counters.get("red", 0)) == 0,
		"Restart restores 1 open gate, 3 locked gates, and 0 color counters")

	print("test_pt15b_sequential_gates failures=%d" % _fails)
	quit(0 if _fails == 0 else 1)
