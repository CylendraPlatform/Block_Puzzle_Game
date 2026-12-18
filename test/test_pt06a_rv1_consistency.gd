extends SceneTree
## PT-06-A-RV1: F01 Color Schedule Solver Equivalence & F02 Move-Budget Fairness.

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  %s" % msg)
	else:
		_fails += 1
		print("  FAIL  %s" % msg)

func _check_snapshot(lid: String, step_label: String, defn: Dictionary, state: PuzzleState, expected: Dictionary) -> void:
	var legal := PuzzleEngine.legal_actions(defn, state)
	_ok(legal.size() == int(expected["legal_count"]), "%s [%s] legal_actions count (%d == %d)" % [lid, step_label, legal.size(), int(expected["legal_count"])])
	if expected.has("legal_actions"):
		var live_acts: Array[String] = []
		for a in legal:
			live_acts.append(a.canonical_text())
		live_acts.sort()
		var exp_acts: Array[String] = []
		for s_act in (expected["legal_actions"] as Array):
			exp_acts.append(str(s_act))
		exp_acts.sort()
		_ok(live_acts == exp_acts, "%s [%s] legal_actions canonical set matches" % [lid, step_label])

	var exp_pieces: Dictionary = expected["pieces"]
	for pid in exp_pieces.keys():
		var ep: Dictionary = exp_pieces[pid]
		var gp: Dictionary = state.pieces[pid]
		var epos: Array = ep["pos"]
		var pos_ok: bool = (not bool(ep["active"])) or gp["pos"] == Vector2i(int(epos[0]), int(epos[1]))
		_ok(pos_ok and bool(gp["active"]) == bool(ep["active"]) and bool(gp.get("revealed", true)) == bool(ep["revealed"]),
			"%s [%s] piece %s matches pos/active/revealed" % [lid, step_label, pid])

	var exp_gates: Dictionary = expected["gates"]
	var gate_defs := {}
	for g in defn.get("gates", []):
		gate_defs[str(g["id"])] = g
	for gid in exp_gates.keys():
		var eg: Dictionary = exp_gates[gid]
		var gg: Dictionary = state.gates[gid]
		_ok(str(gg["mode"]) == str(eg["mode"]) and int(gg.get("counter_remaining", -1)) == int(eg["counter_remaining"]),
			"%s [%s] gate %s mode/counter matches" % [lid, step_label, gid])
		var exp_col := str(eg.get("scheduled_color", ""))
		if not exp_col.is_empty():
			var live_col := GateRules.scheduled_color(gate_defs[gid], int(gg.get("phase", 0)))
			_ok(live_col == exp_col, "%s [%s] gate %s color=%s (expected %s)" % [lid, step_label, gid, live_col, exp_col])

	var exp_blk: Dictionary = expected.get("blockers", {})
	for bid in exp_blk.keys():
		_ok(bool(state.blockers[bid]["active"]) == bool(exp_blk[bid]), "%s [%s] blocker %s active=%s" % [lid, step_label, bid, str(exp_blk[bid])])

func _test_f01_equivalence() -> void:
	print("-- F01: Color Schedule Solver Equivalence --")
	var trace_path := "res://test/fixtures/pt06a_rv1_equiv_traces.json"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--traces="):
			trace_path = arg.substr("--traces=".length())
	var raw := FileAccess.get_file_as_string(trace_path)
	var traces: Variant = JSON.parse_string(raw)
	_ok(traces is Array and (traces as Array).size() == 3, "Loaded 3 Python solver step traces")
	if not (traces is Array):
		return

	for item in (traces as Array):
		var lid := str(item["id"])
		var defn: Dictionary = item["definition"]
		var vdiags := LevelValidator.validate_v2(defn)
		_ok(vdiags.is_empty(), "%s schema valid in LevelValidator" % lid)
		var state := PuzzleState.from_definition(defn)
		_check_snapshot(lid, "init", defn, state, item["initial"])
		var steps: Array = item["steps"]
		for i in range(steps.size()):
			var st_entry: Dictionary = steps[i]
			var w: Array = st_entry["action"]
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			var tr := PuzzleEngine.transition(state, act, defn)
			_ok(bool(tr.get("ok", false)), "%s step %d (%s) legal in PuzzleEngine" % [lid, i, act.canonical_text()])
			state = tr["next_state"]
			_check_snapshot(lid, "step_%d" % i, defn, state, st_entry["expected"])
		_ok(PuzzleEngine.is_won(defn, state), "%s reaches PuzzleEngine.is_won() at final step" % lid)

	# Repeated-cycle boundary check: 3-color gate wraps cleanly across period 3 -> 0 -> 1 -> 2 -> 0
	var cyc_defn: Dictionary = (traces as Array)[2]["definition"]
	var s_cyc := PuzzleState.from_definition(cyc_defn)
	for step_idx in range(6):
		var expected_cols := ["red", "green", "blue", "red", "green", "blue"]
		var live := GateRules.scheduled_color(cyc_defn["gates"][0], int(s_cyc.gates["gcyc"]["phase"]))
		_ok(live == expected_cols[step_idx], "Repeated cycle step %d gate color == %s" % [step_idx, expected_cols[step_idx]])
		var mv := PuzzleAction.move("y1", "left", Vector2i(3, 4)) if (step_idx % 2 == 0) else PuzzleAction.move("y1", "right", Vector2i(4, 4))
		var tr2 := PuzzleEngine.transition(s_cyc, mv, cyc_defn)
		_ok(bool(tr2.get("ok", false)), "Repeated cycle move %d accepted" % step_idx)
		s_cyc = tr2["next_state"]

func _test_f02_fairness() -> void:
	print("-- F02: Move-Budget Fairness (a19 & a30) --")
	var cat := CampaignCatalog.build_commercial()
	var by_id := {}
	for e in (cat.get("levels", []) as Array):
		by_id[str(e["id"])] = e

	var e19: Dictionary = by_id["a19"]
	var e30: Dictionary = by_id["a30"]
	var c19: Dictionary = e19["challenge"]
	var c30: Dictionary = e30["challenge"]
	_ok(int(c19.get("move_budget", 0)) == 14 and not bool(c19.get("hard_fail", true)), "a19 configured as soft move_budget=14, hard_fail=false")
	_ok(int(c30.get("move_budget", 0)) == 42 and int(c30.get("time_limit_sec", 0)) == 150 and not bool(c30.get("hard_fail", true)), "a30 configured as soft time=150s + move_budget=42, hard_fail=false")

	# 1. Meeting vs exceeding move_budget on a19 (without boosters)
	var cs := ChallengeSession.new()
	cs.start(c19)
	_ok(not cs.hard_fail_enabled and cs.mode == "move_budget", "a19 ChallengeSession runs in soft move_budget mode")
	for m in range(1, 15):
		cs.on_commit(m, m == 14)
	_ok(cs.state == ChallengeSession.State.WON and not cs.bonus_moves_missed and cs.apply_star_rule(3, false) == 3, "a19 at 14 moves wins with 3 stars")

	cs.start(c19)
	for m in range(1, 18):
		cs.on_commit(m, m == 17)
	_ok(cs.state == ChallengeSession.State.WON and not cs.is_failed() and cs.bonus_moves_missed, "a19 exceeding budget (17/14) still wins (soft budget)")
	_ok(cs.apply_star_rule(3, false) == 2 and cs.challenge_outcome_text() == "Optional challenge target missed", "a19 exceeding budget caps stars at 2 and reports optional miss")

	# 2. Exceeding move_budget on a30 (without boosters)
	cs.start(c30)
	for m in range(1, 46):
		cs.on_commit(m, m == 45)
	_ok(cs.state == ChallengeSession.State.WON and not cs.is_failed() and cs.bonus_moves_missed and cs.apply_star_rule(3, false) == 2, "a30 exceeding budget (45/42) still wins with 2-star cap")

	# 3. Verify progression & economy settlement on a19 2-star win -> replay 3-star win
	var test_dir := "user://test_pt06a_rv1_fairness/"
	var abs_dir := ProjectSettings.globalize_path(test_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var d := DirAccess.open(abs_dir)
	if d != null:
		for fn in d.get_files():
			d.remove(fn)

	var ps := ProgressStore.open_configured(test_dir, {"dual_write_v1": false, "allow_v1_fallback": false, "commercial_strict": true})
	var es := EconomyStore.open(test_dir)
	var entries: Array = cat.get("levels", [])
	for i in range(18): # a01..a18
		ps.record_confirmed_completion(CampaignCatalog.COMMERCIAL, str(entries[i]["id"]), i, 3)
	var r_soft := ps.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "a19", 18, 2)
	_ok(str(r_soft.get("status", "")) == "saved" and ps.stars(CampaignCatalog.COMMERCIAL, "a19") == 2, "a19 2-star soft-miss win persists cleanly")
	_ok(CampaignProgress.is_level_playable(ps, CampaignCatalog.COMMERCIAL, cat.get("chapters", []), "a20"), "a20 unlocks immediately after a19 2-star soft-miss win (OI-4)")
	var cr2 := es.credit_level_reward("a19", 2)
	var cr3 := es.credit_level_reward("a19", 3)
	_ok(int(cr2.get("delta", 0)) > 0 and int(cr3.get("delta", 0)) > 0, "Economy credits 2-star reward first and 3rd-star delta on replay within budget")

func _initialize() -> void:
	print("== test_pt06a_rv1_consistency ==")
	_test_f01_equivalence()
	_test_f02_fairness()
	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
