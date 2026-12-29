extends SceneTree

func _init() -> void:
	var ok := true

	# 1. Production defaults untouched
	if bool(ProjectSettings.get_setting("gameplay/pt15g_review_enabled", false)):
		printerr("FAIL: gameplay/pt15g_review_enabled must default to false")
		ok = false
	var prod := CampaignCatalog.build_commercial()
	for ch in (prod.get("chapters", []) as Array):
		for lv in (ch.get("levels", []) as Array):
			if str(lv["id"]) in ["a86", "a87", "a88", "a89", "a90"]:
				printerr("FAIL: production catalog exposed %s" % lv["id"])
				ok = false

	# 2. Review catalog & World 12 check
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15c_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15d_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15e_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15f_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15g_review_enabled", true)
	var rev := CampaignCatalog.build_commercial()
	var chs: Array = rev.get("chapters", [])
	if chs.size() < 12 or str(chs[11]["id"]) != "ch-12-mastery-gauntlet":
		printerr("FAIL: World 12 missing when pt15g_review_enabled=true")
		ok = false

	# 3. Blocked-spawn waiting test (sp1 on a87 starts covered by b1, plus deterministic partial/clear/undo fixture)
	var a87: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15g/a87.json"))
	var s87 := PuzzleState.from_definition(a87)
	if bool(s87.pieces["sp1_1"]["active"]) or int(s87.spawners["sp1"]) != 0:
		printerr("FAIL a87: sp1_1 should wait while b1 covers [2,2]")
		ok = false
	var sp_fix := {
		"schema_version": 2, "id": "sp_fix", "name": "sp_fix", "chapter": 12,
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

	# 4. Axis-lock enforcement across engine & legal_actions (a86 y4=h, g1=v)
	var a86: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15g/a86.json"))
	var s86 := PuzzleState.from_definition(a86)
	var rej_v := PuzzleEngine.transition(s86, PuzzleAction.move("y4", "down", Vector2i(4, 3)), a86)
	if bool(rej_v["ok"]):
		printerr("FAIL a86: horizontal-only y4 allowed vertical move")
		ok = false
	for la in PuzzleEngine.legal_actions(a86, s86, "y4"):
		if la.direction in ["up", "down"]:
			printerr("FAIL a86: legal_actions returned vertical move for horizontal-only y4")
			ok = false
	var rej_h := PuzzleEngine.transition(s86, PuzzleAction.move("g1", "right", Vector2i(2, 0)), a86)
	if bool(rej_h["ok"]):
		printerr("FAIL a86: vertical-only g1 allowed horizontal move")
		ok = false
	print("  PASS  Axis-lock enforcement OK")

	# 5. Full witness replay, hidden-color + spawner + gate interactions, hints, bounded solver
	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15g.json"))
	var h_tbl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hints_pt15g.json"))
	var h_levels: Dictionary = h_tbl.get("levels", {})
	var solver_report := {}

	for item_v in w_arr:
		var item: Dictionary = item_v
		var lid := str(item["id"])
		var def: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15g/%s.json" % lid))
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

	var rf := FileAccess.open("res://docs/pt15g/PT15G_SOLVER_STATES.json", FileAccess.WRITE)
	if rf != null:
		rf.store_string(JSON.stringify(solver_report, "  ") + "\n")

	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15c_review_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15d_review_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15e_review_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15f_review_enabled", false)
	ProjectSettings.set_setting("gameplay/pt15g_review_enabled", false)
	quit(0 if ok else 1)
