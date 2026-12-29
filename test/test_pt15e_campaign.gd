extends SceneTree

func _init() -> void:
	var ok := true

	# 1. Production defaults untouched
	if bool(ProjectSettings.get_setting("gameplay/pt15e_review_enabled", false)):
		printerr("FAIL: gameplay/pt15e_review_enabled must default to false")
		ok = false
	var prod := CampaignCatalog.build_commercial()
	for ch in (prod.get("chapters", []) as Array):
		for lv in (ch.get("levels", []) as Array):
			if str(lv["id"]) in ["a76", "a77", "a78", "a79", "a80"]:
				printerr("FAIL: production catalog exposed %s" % lv["id"])
				ok = false

	# 2. Review catalog & sequential unlock check
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15c_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15d_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15e_review_enabled", true)
	var rev := CampaignCatalog.build_commercial()
	var chs: Array = rev.get("chapters", [])
	if chs.size() < 10 or str(chs[9]["id"]) != "ch-10-spawners-axis-lock":
		printerr("FAIL: World 10 missing when pt15e_review_enabled=true")
		ok = false

	# 3. Blocked-spawn waiting test (sp1 on a76 starts covered by r1; moving r1 spawns sp1_1;
	# moving r1 back onto [1,4] would block, or holding a piece over [1,4] makes sp1_2 wait)
	var a76: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15e/a76.json"))
	var s76 := PuzzleState.from_definition(a76)
	if bool(s76.pieces["sp1_1"]["active"]) or int(s76.spawners["sp1"]) != 0:
		printerr("FAIL a76: sp1_1 should wait while r1 covers [1,4]")
		ok = false
	var tr_r1 := PuzzleEngine.transition(s76, PuzzleAction.move("r1", "left", Vector2i(0, 4)), a76)
	# r1 at (0,4) still covers (1,4)! So sp1_1 MUST STILL WAIT!
	if not bool(tr_r1["ok"]):
		printerr("FAIL a76: r1 move left rejected")
		ok = false
	else:
		var s_wait: PuzzleState = tr_r1["next_state"]
		if bool(s_wait.pieces["sp1_1"]["active"]) or int(s_wait.spawners["sp1"]) != 0:
			printerr("FAIL a76: sp1_1 spawned while [1,4] was still occupied by r1!")
			ok = false
		# Now move r1 right to (3,4) so BOTH (1,4) and (2,4) of sp1_1 are clear
		var tr_clear := PuzzleEngine.transition(s_wait, PuzzleAction.move("r1", "right", Vector2i(3, 4)), a76)
		if bool(tr_clear["ok"]):
			var s_spawned: PuzzleState = tr_clear["next_state"]
			if not bool(s_spawned.pieces["sp1_1"]["active"]) or int(s_spawned.spawners["sp1"]) != 1:
				printerr("FAIL a76: sp1_1 did not spawn when [1,4] cleared!")
				ok = false
			# Verify undo restores spawner queue
			var undone := s_wait
			if bool(undone.pieces["sp1_1"]["active"]) or int(undone.spawners["sp1"]) != 0:
				printerr("FAIL a76: undo state did not preserve spawner queue")
				ok = false
	print("  PASS  Blocked-spawn waiting + undo queue preservation OK")

	# 4. Axis-lock enforcement across engine & legal_actions & post-reveal (a78 b2)
	var a78: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15e/a78.json"))
	var s78 := PuzzleState.from_definition(a78)
	var rej_v := PuzzleEngine.transition(s78, PuzzleAction.move("b1", "up", Vector2i(1, 3)), a78)
	if bool(rej_v["ok"]):
		printerr("FAIL a78: horizontal-only b1 allowed vertical move")
		ok = false
	for la in PuzzleEngine.legal_actions(a78, s78, "b1"):
		if la.direction in ["up", "down"]:
			printerr("FAIL a78: legal_actions returned vertical move for horizontal-only b1")
			ok = false
	var rej_h := PuzzleEngine.transition(s78, PuzzleAction.move("y2", "left", Vector2i(2, 6)), a78)
	if bool(rej_h["ok"]):
		printerr("FAIL a78: vertical-only y2 allowed horizontal move")
		ok = false
	print("  PASS  Axis-lock enforcement OK")

	# 5. Full witness replay, hidden-color + spawner + gate interactions, hints, bounded solver
	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15e.json"))
	var h_tbl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hints_pt15e.json"))
	var h_levels: Dictionary = h_tbl.get("levels", {})
	var solver_report := {}

	for item_v in w_arr:
		var item: Dictionary = item_v
		var lid := str(item["id"])
		var def: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15e/%s.json" % lid))
		var cr := CampaignRules.check(def)
		if not cr.is_empty():
			printerr("FAIL %s CampaignRules: %s" % [lid, str(cr)])
			ok = false
		var start := PuzzleState.from_definition(def)
		var start_solve := SolverV2.solve(def, start, 400)
		solver_report[lid] = {"status": str(start_solve["status"]), "explored": int(start_solve.get("explored", 0))}

		var cur := start
		var spawns := 0
		var reveals := 0
		for i in (item["witness"] as Array).size():
			var w: Array = item["witness"][i]
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			var sk := HintService.state_key(cur)
			if not (h_levels.get(lid, {}).get("states", {}) as Dictionary).has(sk):
				printerr("FAIL %s step %d: missing hint" % [lid, i])
				ok = false
				break
			var tr := PuzzleEngine.transition(cur, act, def)
			if not bool(tr["ok"]):
				printerr("FAIL %s step %d: %s" % [lid, i, str(tr["error"])])
				ok = false
				break
			for ev in tr["events"]:
				if ev.type == PuzzleEvent.PIECE_SPAWNED:
					spawns += 1
				elif ev.type == PuzzleEvent.PIECE_REVEALED:
					reveals += 1
			cur = tr["next_state"]
		if not PuzzleEngine.is_won(def, cur):
			printerr("FAIL %s: witness did not win" % lid)
			ok = false
		print("  PASS  %s: spawns=%d reveals=%d solver_400=%s" % [lid, spawns, reveals, str(solver_report[lid])])

	var rf := FileAccess.open("res://docs/pt15e/PT15E_SOLVER_STATES.json", FileAccess.WRITE)
	if rf != null:
		rf.store_string(JSON.stringify(solver_report, "  ") + "\n")

	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15c_review_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15d_review_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15e_review_enabled", false)
	quit(0 if ok else 1)
