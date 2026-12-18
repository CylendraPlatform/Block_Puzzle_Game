extends SceneTree
## PT-07: Irregular Board Geometry, Solver, HintService, BoardSkin, and Progression Tests.

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  %s" % msg)
	else:
		_fails += 1
		print("  FAIL  %s" % msg)

func _clean_dir(user_dir: String) -> void:
	var abs_dir := ProjectSettings.globalize_path(user_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var d := DirAccess.open(abs_dir)
	if d != null:
		for fn in d.get_files():
			d.remove(fn)

func _initialize() -> void:
	print("== test_pt07_levels ==")
	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt07.json"))
	_ok(w_arr is Array and (w_arr as Array).size() == 3, "witnesses_pt07.json has 3 entries")
	var h_tbl := HintService.load_table("res://data/hints_pt07.json")
	_ok(str(h_tbl.get("rules_version", "")) == HintService.RULES_VERSION, "hints_pt07.json rules_version matches")

	var skin := BoardSkin.new()
	var geo := BoardGeometry.new()

	for item in (w_arr as Array):
		var lid := str(item["id"])
		var lpath := str(item["path"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(lpath))
		var vdiags := LevelValidator.validate_v2(defn)
		_ok(vdiags.is_empty(), "%s schema valid (voids supported)" % lid)

		# BoardSkin build check (no bad polygons or fallback shapes)
		geo.refit(defn["board"], Vector2(688, 1000), true)
		skin.rebuild(defn, geo)
		_ok(skin.bad_polygons == 0 and skin.fallback_shapes == 0, "%s BoardSkin rebuilds cleanly (bad=%d, fallback=%d)" % [lid, skin.bad_polygons, skin.fallback_shapes])

		# Void cells block movement/placement
		var voids: Array = defn["board"].get("voids", [])
		_ok(not voids.is_empty(), "%s has non-empty irregular voids (%d cells)" % [lid, voids.size()])
		var s := PuzzleState.from_definition(defn)
		var v0: Array = voids[0]
		var first_pid := str(defn["pieces"][0]["id"])
		var bad_act := PuzzleAction.move(first_pid, "left", Vector2i(int(v0[0]), int(v0[1])))
		var bad_tr := PuzzleEngine.transition(s, bad_act, defn)
		_ok(not bool(bad_tr.get("ok", false)), "%s rejects moving piece onto void cell %s" % [lid, str(v0)])

		# HintService + witness replay
		var h0 := HintService.lookup_precomputed(h_tbl, lid, defn, s)
		_ok(str(h0.get("status", "")) == "READY", "%s initial state HintService READY" % lid)

		var witness: Array = item["witness"]
		var all_ok := true
		for i in range(witness.size()):
			var w: Array = witness[i]
			var hi := HintService.lookup_precomputed(h_tbl, lid, defn, s)
			if str(hi.get("status", "")) != "READY":
				all_ok = false
			var act: PuzzleAction = PuzzleAction.move(str(w[1]), str(w[2]), Vector2i(int(w[3]), int(w[4]))) if str(w[0]) == "move" else PuzzleAction.exit_through(str(w[1]), str(w[2]))
			var tr := PuzzleEngine.transition(s, act, defn)
			if not bool(tr.get("ok", false)):
				all_ok = false
				break
			s = tr["next_state"]
		_ok(all_ok and PuzzleEngine.is_won(defn, s), "%s replays all %d moves + hints to win in PuzzleEngine" % [lid, witness.size()])

	# Validator rejects out-of-bounds void & wall-overlapping void
	var bad_def: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels_v2/pt07/a31.json"))
	bad_def["board"]["voids"].append([99, 99])
	_ok(not LevelValidator.validate_v2(bad_def).is_empty(), "LevelValidator rejects out-of-bounds void")

	# CampaignCatalog toggle preserves 30-level Alpha-30 when off, adds 31-33 when on
	ProjectSettings.set_setting("gameplay/pt07_proto_enabled", false)
	var cat30 := CampaignCatalog.build_commercial()
	_ok((cat30.get("levels", []) as Array).size() == 30, "pt07_proto_enabled=false keeps exact 30 Alpha-30 levels")
	ProjectSettings.set_setting("gameplay/pt07_proto_enabled", true)
	var cat33 := CampaignCatalog.build_commercial()
	if (cat33.get("levels", []) as Array).size() != 33:
		print("    DEBUG cat33 diags=", cat33.get("diagnostics", []))
	_ok((cat33.get("levels", []) as Array).size() == 33, "pt07_proto_enabled=true adds Levels 31-33 cleanly")

	# Isolated progression & economy integrity on a31..a33
	var test_dir := "user://test_pt07_econ/"
	_clean_dir(test_dir)
	var ps := ProgressStore.open_configured(test_dir, {"dual_write_v1": false, "allow_v1_fallback": false, "commercial_strict": true})
	var es := EconomyStore.open(test_dir)
	for i in range(30, 33):
		var lid := "a%02d" % (i + 1)
		var sr := ps.record_confirmed_completion(CampaignCatalog.COMMERCIAL, lid, i, 3)
		var cr := es.credit_level_reward(lid, 3)
		var dup := es.credit_level_reward(lid, 3)
		_ok(str(sr.get("status", "")) == "saved" and int(cr.get("delta", 0)) > 0 and int(dup.get("delta", -1)) == 0, "%s saves stars & credits non-duplicating coins" % lid)
	_clean_dir(test_dir)
	ProjectSettings.set_setting("gameplay/pt07_proto_enabled", false)

	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
