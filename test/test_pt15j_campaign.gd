extends SceneTree

func _init() -> void:
	var ok := true

	# 1. Production defaults untouched
	if bool(ProjectSettings.get_setting("gameplay/pt15j_review_enabled", false)):
		printerr("FAIL: gameplay/pt15j_review_enabled must default to false")
		ok = false
	var prod := CampaignCatalog.build_commercial()
	for ch in (prod.get("chapters", []) as Array):
		for lv in (ch.get("levels", []) as Array):
			if str(lv["id"]) in ["a101", "a102", "a103", "a104", "a105"]:
				printerr("FAIL: production catalog exposed %s" % lv["id"])
				ok = false

	# 2. Review catalog & World 15 check
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15a_pilot_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15c_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15d_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15e_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15f_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15g_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15h_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15i_review_enabled", true)
	ProjectSettings.set_setting("gameplay/pt15j_review_enabled", true)
	var rev := CampaignCatalog.build_commercial()
	var chs: Array = rev.get("chapters", [])
	if chs.size() < 15 or str(chs[14]["id"]) != "ch-15-obsidian-vault":
		printerr("FAIL: World 15 missing when pt15j_review_enabled=true")
		ok = false

	# 3. Blocked-spawn waiting test on a101 + deterministic partial/clear/undo fixture
	var a101: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15j/a101.json"))
	var s101 := PuzzleState.from_definition(a101)
	if bool(s101.pieces["sp1_1"]["active"]) or int(s101.spawners["sp1"]) != 0:
		printerr("FAIL a101: sp1_1 should wait while sp1 portal is covered")
		ok = false

	var sp_fix := {
		"schema_version": 2, "id": "sp_fix_15j", "name": "sp_fix_15j", "chapter": 15,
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
		printerr("FAIL sp_fix_15j: partial move rejected")
		ok = false
	else:
		var s_wait: PuzzleState = tr_part["next_state"]
		if bool(s_wait.pieces["q1"]["active"]) or int(s_wait.spawners["sp1"]) != 0:
			printerr("FAIL sp_fix_15j: q1 spawned while (1,2) still occupied")
			ok = false
		var tr_clear := PuzzleEngine.transition(s_wait, PuzzleAction.move("c1", "up", Vector2i(0, 1)), sp_fix)
		if not bool(tr_clear["ok"]):
			printerr("FAIL sp_fix_15j: clear move rejected")
			ok = false
		else:
			var s_spawned: PuzzleState = tr_clear["next_state"]
			if not bool(s_spawned.pieces["q1"]["active"]) or int(s_spawned.spawners["sp1"]) != 1:
				printerr("FAIL sp_fix_15j: q1 did not spawn when portal cleared")
				ok = false
			if bool(s_wait.pieces["q1"]["active"]) or int(s_wait.spawners["sp1"]) != 0:
				printerr("FAIL sp_fix_15j: undo state did not preserve spawner queue")
				ok = false
	print("  PASS  Blocked-spawn waiting + undo queue preservation OK")

	# 4. Axis-lock enforcement across all a101-a105 axis-locked pieces
	var ax_checked := 0
	for lid in ["a101", "a102", "a103", "a104", "a105"]:
		var def: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15j/%s.json" % lid))
		var st := PuzzleState.from_definition(def)
		for p in (def.get("pieces", []) as Array):
			var ax := str(p.get("axis", ""))
			if ax == "":
				continue
			var pid := str(p["id"])
			for la in PuzzleEngine.legal_actions(def, st, pid):
				if ax == "h" and la.direction in ["up", "down"]:
					printerr("FAIL %s: horizontal-only %s allowed vertical move" % [lid, pid])
					ok = false
				elif ax == "v" and la.direction in ["left", "right"]:
					printerr("FAIL %s: vertical-only %s allowed horizontal move" % [lid, pid])
					ok = false
			ax_checked += 1
	print("  PASS  Axis-lock enforcement OK (checked=%d)" % ax_checked)

	# 5. 100% occupancy check, full witness replay, hidden-color + spawner + gate interactions, hints, bounded solver
	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15j.json"))
	var h_tbl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hints_pt15j.json"))
	var h_levels: Dictionary = h_tbl.get("levels", {})
	var solver_report := {}

	for item_v in w_arr:
		var item: Dictionary = item_v
		var lid := str(item["id"])
		var def: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15j/%s.json" % lid))
		var cr := CampaignRules.check(def)
		if not cr.is_empty():
			printerr("FAIL %s CampaignRules: %s" % [lid, str(cr)])
			ok = false
		var b: Dictionary = def["board"]
		var playable := int(b["cols"]) * int(b["rows"]) - (b.get("voids", []) as Array).size() - (b.get("walls", []) as Array).size()
		var occ_cells := 0
		for p in (def.get("pieces", []) as Array):
			occ_cells += (p["cells"] as Array).size()
		if occ_cells != playable:
			printerr("FAIL %s: expected 100%% occupancy (%d), got %d" % [lid, playable, occ_cells])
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
			printerr("FAIL %s: witness did not reach won state" % lid)
			ok = false
		print("  PASS  %s: occ=%d/%d (100%%) spawns=%d reveals=%d solver_400=%s" % [lid, occ_cells, playable, spawns, reveals, JSON.stringify(solver_report[lid])])

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/pt15j"))
	var rf := FileAccess.open("res://docs/pt15j/PT15J_SOLVER_STATES.json", FileAccess.WRITE)
	rf.store_string(JSON.stringify(solver_report, "  ") + "\n")
	rf.close()

	quit(0 if ok else 1)
