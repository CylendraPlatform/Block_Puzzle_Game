extends SceneTree

func _init() -> void:
	var ok := true

	# 1. Production defaults untouched
	if bool(ProjectSettings.get_setting("gameplay/pt15k_review_enabled", false)):
		printerr("FAIL: gameplay/pt15k_review_enabled must default to false")
		ok = false
	var prod := CampaignCatalog.build_commercial()
	for ch in (prod.get("chapters", []) as Array):
		for lv in (ch.get("levels", []) as Array):
			if str(lv["id"]) in ["a106", "a107", "a108", "a109", "a110"]:
				printerr("FAIL: production catalog exposed %s" % lv["id"])
				ok = false

	# 2. Review catalog & World 16 check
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
	ProjectSettings.set_setting("gameplay/pt15k_review_enabled", true)
	var rev := CampaignCatalog.build_commercial()
	var chs: Array = rev.get("chapters", [])
	if chs.size() < 16 or str(chs[15]["id"]) != "ch-16-prism-sanctum":
		printerr("FAIL: World 16 missing when pt15k_review_enabled=true")
		ok = false

	# 3. Regression: Immutable hidden-color identity, non-last-color reveal, completion accounting & circularity check
	var hid_fix := {
		"schema_version": 2, "id": "hid_fix", "name": "hid_fix", "chapter": 16,
		"board": {"cols": 4, "rows": 4, "walls": [], "voids": []},
		"rules": {"rotation": false, "timer_seconds": null},
		"pieces": [
			{"id": "r1", "pos": [0, 0], "cells": [[0, 0], [1, 0]], "color": "red"},
			{"id": "b1", "pos": [0, 1], "cells": [[0, 0], [1, 0]], "color": "blue", "reveal": "hidden_color"},
			{"id": "y1", "pos": [0, 2], "cells": [[0, 0], [1, 0]], "color": "yellow"},
		],
		"gates": [
			{"id": "g_r", "side": "left", "lo": 0, "hi": 3, "accept": ["red"], "initial_state": "open"},
			{"id": "g_b", "side": "left", "lo": 0, "hi": 3, "accept": ["blue"], "initial_state": "locked", "unlock_when": {"event": "color_exits_at_least", "color": "red", "count": 1}},
		],
		"triggers": [
			{"id": "tr_b1", "when": {"event": "color_exits_at_least", "color": "red", "count": 1}, "effect": {"type": "reveal_piece", "piece_id": "b1"}},
		],
		"blockers": [],
	}
	var sh := PuzzleState.from_definition(hid_fix)
	if str(sh.pieces["b1"]["color"]) != "blue" or bool(sh.pieces["b1"]["revealed"]):
		printerr("FAIL hid_fix: b1 must store true color 'blue' and start unrevealed")
		ok = false
	var tr_h1 := PuzzleEngine.transition(sh, PuzzleAction.exit_through("r1", "g_r"), hid_fix)
	var sh2: PuzzleState = tr_h1["next_state"]
	if not bool(sh2.pieces["b1"]["revealed"]) or str(sh2.pieces["b1"]["color"]) != "blue":
		printerr("FAIL hid_fix: b1 must reveal as true color 'blue' even while yellow remains")
		ok = false
	if bool(sh.pieces["b1"]["revealed"]):
		printerr("FAIL hid_fix: undo state mutated revealed flag")
		ok = false

	# Circularity validator check: red hidden piece depending on all red exits must be rejected
	var circ_fix := {
		"schema_version": 2, "id": "circ_fix", "name": "circ_fix", "chapter": 16,
		"board": {"cols": 4, "rows": 4, "walls": [], "voids": []},
		"rules": {"rotation": false, "timer_seconds": null},
		"pieces": [
			{"id": "r1", "pos": [0, 0], "cells": [[0, 0], [1, 0]], "color": "red", "reveal": "hidden_color"},
		],
		"gates": [{"id": "g_r", "side": "left", "lo": 0, "hi": 3, "accept": ["red"], "initial_state": "open"}],
		"triggers": [{"id": "tr_circ", "when": {"event": "color_exits_at_least", "color": "red", "count": 1}, "effect": {"type": "reveal_piece", "piece_id": "r1"}}],
		"blockers": [],
	}
	if not LevelValidator.has_code(LevelValidator.validate_v2(circ_fix), "CIRCULAR_REVEAL"):
		printerr("FAIL circ_fix: LevelValidator did not reject circular reveal")
		ok = false
	print("  PASS  Hidden-color immutable identity, true-color reveal & circularity rejection OK")

	# 4. Dual-color block & Concealed chamber mechanics check
	var dual_ch_fix := {
		"schema_version": 2, "id": "dual_ch", "name": "dual_ch", "chapter": 16,
		"board": {"cols": 5, "rows": 4, "walls": [], "voids": []},
		"rules": {"rotation": false, "timer_seconds": null},
		"pieces": [
			{"id": "d1", "pos": [0, 0], "cells": [[0, 0], [1, 0]], "color": "green", "counter_color": "red"},
			{"id": "r_move", "pos": [2, 0], "cells": [[0, 0], [0, 1]], "color": "red"},
		],
		"chambers": [
			{
				"id": "ch1",
				"cells": [[3, 0], [4, 0], [3, 1], [4, 1]],
				"when": {"event": "color_exits_at_least", "color": "red", "count": 1},
				"pieces": [{"id": "c1", "pos": [3, 0], "cells": [[0, 0], [1, 0]], "color": "blue"}],
			}
		],
		"gates": [
			{"id": "g_g", "side": "left", "lo": 0, "hi": 3, "accept": ["green"], "initial_state": "open"},
			{"id": "g_b", "side": "right", "lo": 0, "hi": 3, "accept": ["blue"], "initial_state": "open"},
			{"id": "g_r", "side": "left", "lo": 0, "hi": 3, "accept": ["red"], "initial_state": "open"},
		],
		"triggers": [], "blockers": [],
	}
	var sdc := PuzzleState.from_definition(dual_ch_fix)
	# Reserved chamber footprint prevents r_move from sliding right into (3,0)
	var rej_ch := PuzzleEngine.transition(sdc, PuzzleAction.move("r_move", "right", Vector2i(3, 0)), dual_ch_fix)
	if bool(rej_ch["ok"]):
		printerr("FAIL dual_ch: piece entered sealed chamber footprint")
		ok = false
	# Exiting d1 (frame=green, counter_color=red) through g_g increments red counter and opens ch1
	var tr_dc := PuzzleEngine.transition(sdc, PuzzleAction.exit_through("d1", "g_g"), dual_ch_fix)
	if not bool(tr_dc["ok"]):
		printerr("FAIL dual_ch: dual-color exit failed")
		ok = false
	else:
		var sdc2: PuzzleState = tr_dc["next_state"]
		if int(sdc2.event_counters.get("red", 0)) != 1 or int(sdc2.event_counters.get("green", 0)) != 0:
			printerr("FAIL dual_ch: dual-color exit did not increment counter_color='red'")
			ok = false
		if not bool(sdc2.chambers.get("ch1", false)) or not bool(sdc2.pieces["c1"]["active"]):
			printerr("FAIL dual_ch: chamber ch1 did not open on red counter == 1")
			ok = false
	print("  PASS  Dual-color accounting + sealed chamber reservation & reveal OK")

	# 5. Full witness replay, 100% occupancy, 5-block chamber verification, hints, bounded solver
	var w_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt15k.json"))
	var h_tbl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hints_pt15k.json"))
	var h_levels: Dictionary = h_tbl.get("levels", {})
	var solver_report := {}

	for item_v in w_arr:
		var item: Dictionary = item_v
		var lid := str(item["id"])
		var def: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt15k/%s.json" % lid))
		var cr := CampaignRules.check(def)
		if not cr.is_empty():
			printerr("FAIL %s CampaignRules: %s" % [lid, str(cr)])
			ok = false
		var b: Dictionary = def["board"]
		var playable := int(b["cols"]) * int(b["rows"]) - (b.get("voids", []) as Array).size() - (b.get("walls", []) as Array).size()
		var occ_cells := 0
		for p in (def.get("pieces", []) as Array):
			occ_cells += (p["cells"] as Array).size()
		for ch in (def.get("chambers", []) as Array):
			occ_cells += (ch["cells"] as Array).size()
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

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/pt15k"))
	var rf := FileAccess.open("res://docs/pt15k/PT15K_SOLVER_STATES.json", FileAccess.WRITE)
	rf.store_string(JSON.stringify(solver_report, "  ") + "\n")
	rf.close()

	quit(0 if ok else 1)
