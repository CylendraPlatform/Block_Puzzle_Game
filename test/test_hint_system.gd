extends SceneTree
## R5-a / R5-b Hint Service & OI-3 2-star cap TDD suite.

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
		_fails += 1

func _initialize() -> void:
	print("== test_hint_system ==")
	var table := HintService.load_table()
	_ok(not table.is_empty() and str(table.get("rules_version", "")) == HintService.RULES_VERSION, "loads hints_ch1.json with matching rules_version")

	var comm := CampaignCatalog.build_commercial()
	_ok(bool(comm.get("ok", false)), "commercial catalog valid")
	for entry in comm["levels"]:
		var lid := str(entry["id"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(entry["path"])))
		var st := PuzzleState.from_definition(defn)
		var res := HintService.lookup_precomputed(table, lid, defn, st)
		_ok(res["status"] == "READY" and res["action"] is PuzzleAction, "%s initial state has READY precomputed hint" % lid)
		_ok(HintService.is_hint_still_valid(res, st, lid), "%s hint valid for current state" % lid)
		# Commit the hinted move -> previous hint becomes stale
		var tr := PuzzleEngine.transition(st, res["action"], defn)
		_ok(bool(tr.get("ok", false)), "%s hinted move is legal in PuzzleEngine" % lid)
		var next_st: PuzzleState = tr["next_state"]
		_ok(not HintService.is_hint_still_valid(res, next_st, lid), "%s hint invalidated after move" % lid)

	# Digest mismatch & rules mismatch -> UNKNOWN
	var e0: Dictionary = comm["levels"][0]
	var defn0: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(e0["path"])))
	var st0 := PuzzleState.from_definition(defn0)
	var bad_defn := defn0.duplicate(true)
	bad_defn["name"] = "Modified"
	_ok(HintService.lookup_precomputed(table, str(e0["id"]), bad_defn, st0)["status"] == "UNKNOWN", "definition digest mismatch returns UNKNOWN")

	var bad_tbl := table.duplicate(true)
	bad_tbl["rules_version"] = "v999"
	_ok(HintService.lookup_precomputed(bad_tbl, str(e0["id"]), defn0, st0)["status"] == "UNKNOWN", "rules_version mismatch returns UNKNOWN")

	# Cancelled Semaphore -> UNKNOWN
	var sem := Semaphore.new()
	sem.post()
	var c_res := HintService.request_hint(table, str(e0["id"]), defn0, st0, true, 1000, 100, sem)
	_ok(c_res["status"] == "UNKNOWN" and str(c_res.get("reason", "")) == "cancelled", "cancelled hint request returns UNKNOWN")

	# Zero-budget runtime fallback on empty table -> UNKNOWN (no coin debit)
	var u_res := HintService.request_hint({}, str(e0["id"]), defn0, st0, true, 0, 10)
	_ok(u_res["status"] == "UNKNOWN", "budget-exhausted runtime hint returns UNKNOWN")

	# OI-3 2-star cap when hint used vs no cap without hint
	var cs := ChallengeSession.new()
	cs.start({})
	_ok(cs.apply_star_rule(3, true) == 2 and cs.apply_star_rule(1, true) == 1, "OI-3: hint caps 3->2 stars and preserves >=1")
	_ok(cs.apply_star_rule(3, false) == 3, "without hint, 3 stars preserved")

	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
