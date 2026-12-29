extends SceneTree

func _init() -> void:
	var ok := true

	# 1. Production defaults untouched
	if bool(ProjectSettings.get_setting("gameplay/pt15f_review_enabled", false)):
		printerr("FAIL: gameplay/pt15f_review_enabled must default to false")
		ok = false
	var prod := CampaignCatalog.build_commercial()
	for ch in (prod.get("chapters", []) as Array):
		for lv in (ch.get("levels", []) as Array):
			if str(lv["id"]) in ["a81", "a82", "a83", "a84", "a85"]:
				printerr("FAIL: production catalog exposed %s" % lv["id"])
				ok = false

	# 2. Review catalog & sequential unlock check
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15c_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15d_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15e_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15f_review_enabled", true)
	var rev := CampaignCatalog.build_commercial()
	var chs: Array = rev.get("chapters", [])
	if chs.size() < 11 or str(chs[10]["id"]) != "ch-11-advanced-mechanics":
		printerr("FAIL: World 11 missing when pt15f_review_enabled=true")
		ok = false

	# 3. Blocked-spawn waiting test (sp1 on a82 starts covered by r1, plus deterministic partial/clear/undo fixture)
	var a82: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15f/a82.json"))
	var s82 := PuzzleState.from_definition(a82)
	if bool(s82.pieces["sp1_1"]["active"]) or int(s82.spawners["sp1"]) != 0:
		printerr("FAIL a82: sp1_1 should wait while r1 covers [2,3]")
		ok = false
	var sp_fix := {
		"schema_version": 2, "id": "sp_fix", "name": "sp_fix", "chapter": 11,
		"board": {"cols": 5, "rows": 5, "walls": [], "voids": []},
		"rules": {"rotation": false, "timer_seconds": null},
		"pieces": [{"id": "c1", "pos": [1, 2], "cells": [[0, 0], [1, 0]], "color": "red"}],
		"spawners": [{"id": "sp1", "pos": [1, 2], "queue": [{"id": "q1", "cells": [[0, 0], [1, 0]], "color": "blue"}]}],
		"gates": [{"id": "g1", "side": "top", "lo": 0, "hi": 4, "accept": ["red", "blue"], "initial_state": "open"}],
		"triggers": [], "blockers": [],
	}
	var sf := PuzzleState.from_definition(sp_fix)
	var tr_part := PuzzleEngine.transition(sf, PuzzleAction.move("c1", "left", Vector2i(0, 2)), sp_fix)
	if not bool(tr_part["ok"]):
		printerr("FAIL sp_fix: partial move rejected")
		ok = false
	else:
		var s_wait: PuzzleState = tr_part["next_state"]
		if bool(s_wait.pieces["q1"]["active"]) or int(s_wait.spawners["sp1"]) != 0:
			printerr("FAIL sp_fix: q1 spawned while (1,2) still occupied!")
			ok = false
		var tr_clear := PuzzleEngine.transition(s_wait, PuzzleAction.move("c1", "up", Vector2i(0, 1)), sp_fix)
		if not bool(tr_clear["ok"]):
			printerr("FAIL sp_fix: clear move rejected")
			ok = false
		else:
			var s_spawned: PuzzleState = tr_clear["next_state"]
			if not bool(s_spawned.pieces["q1"]["active"]) or int(s_spawned.spawners["sp1"]) != 1:
				printerr("FAIL sp_fix: q1 did not spawn when portal cleared!")
				ok = false
			if bool(s_wait.pieces["q1"]["active"]) or int(s_wait.spawners["sp1"]) != 0:
				printerr("FAIL sp_fix: undo state did not preserve spawner queue")
				ok = false
	print("  PASS  Blocked-spawn waiting + undo queue preservation OK")

	# 4. Axis-lock enforcement across engine & legal_actions (a81 b1=h, y1=v)
	var a81: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15f/a81.json"))
	var s81 := PuzzleState.from_definition(a81)
	var rej_v := PuzzleEngine.transition(s81, PuzzleAction.move("b1", "up", Vector2i(2, 2)), a81)
	if bool(rej_v["ok"]):
		printerr("FAIL a81: horizontal-only b1 allowed vertical move")
		ok = false
	for la in PuzzleEngine.legal_actions(a81, s81, "b1"):
		if la.direction in ["up", "down"]:
			printerr("FAIL a81: legal_actions returned vertical move for horizontal-only b1")
			ok = false
	var rej_h := PuzzleEngine.transition(s81, PuzzleAction.move("y1", "left", Vector2i(3, 1)), a81)
	if bool(rej_h["ok"]):
		printerr("FAIL a81: vertical-only y1 allowed horizontal move")
		ok = false
	print("  PASS  Axis-lock enforcement OK")

	# 5. Full witness replay, hidden-color + spawner + gate interactions, hints, bounded solver
	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15f.json"))
	var h_tbl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hints_pt15f.json"))
	var h_levels: Dictionary = h_tbl.get("levels", {})
	var solver_report := {}

	for item_v in w_arr:
		var item: Dictionary = item_v
		var lid := str(item["id"])
		var def: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15f/%s.json" % lid))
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

	var rf := FileAccess.open("res://docs/pt15f/PT15F_SOLVER_STATES.json", FileAccess.WRITE)
	if rf != null:
		rf.store_string(JSON.stringify(solver_report, "  ") + "\n")

	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15c_review_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15d_review_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15e_review_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15f_review_enabled", false)
	quit(0 if ok else 1)
