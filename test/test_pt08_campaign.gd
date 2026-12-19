extends SceneTree
## PT-08: Campaign Expansion (Levels 34-60) Verification Suite.
## Checks schema, BoardSkin, 0-init-exit, PuzzleEngine replay, HintService,
## CampaignCatalog 60-level toggle, sequential unlock, stars/coins, and save/reload.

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
	print("== test_pt08_campaign ==")
	var w_arr: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/witnesses_pt08.json"))
	_ok(w_arr is Array and (w_arr as Array).size() == 27, "witnesses_pt08.json has 27 entries (a34-a60)")
	var h_tbl := HintService.load_table("res://data/hints_pt08.json")
	_ok(str(h_tbl.get("rules_version", "")) == HintService.RULES_VERSION, "hints_pt08.json rules_version matches")

	var skin := BoardSkin.new()
	var geo := BoardGeometry.new()

	for item in (w_arr as Array):
		var lid := str(item["id"])
		var lpath := str(item["path"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(lpath))
		var vdiags := LevelValidator.validate_v2(defn)
		_ok(vdiags.is_empty(), "%s schema valid" % lid)

		geo.refit(defn["board"], Vector2(688, 1000), true)
		skin.rebuild(defn, geo)
		_ok(skin.bad_polygons == 0 and skin.fallback_shapes == 0, "%s BoardSkin clean (bad=%d fallback=%d)" % [lid, skin.bad_polygons, skin.fallback_shapes])

		var s := PuzzleState.from_definition(defn)
		var init_acts := PuzzleEngine.legal_actions(defn, s)
		var init_exits := 0
		for a in init_acts:
			if a.kind == PuzzleAction.EXIT:
				init_exits += 1
		_ok(init_exits == 0, "%s has 0 immediate start exits" % lid)

		var h0 := HintService.lookup_precomputed(h_tbl, lid, defn, s)
		_ok(str(h0.get("status", "")) == "READY", "%s initial HintService READY" % lid)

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
		_ok(all_ok and PuzzleEngine.is_won(defn, s), "%s replays all %d moves + hints to win" % [lid, witness.size()])

	# Toggle off: 30 levels preserved
	ProjectSettings.set_setting("gameplay/pt07_proto_enabled", false)
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", false)
	var cat30 := CampaignCatalog.build_commercial()
	_ok((cat30.get("levels", []) as Array).size() == 30, "pt08_campaign_enabled=false preserves 30 Alpha-30 levels")

	# Toggle on: 60 levels across 6 chapters
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", true)
	var cat60 := CampaignCatalog.build_commercial()
	var chapters: Array = cat60.get("chapters", [])
	var lvls: Array = cat60.get("levels", [])
	var diags: PackedStringArray = cat60.get("diagnostics", PackedStringArray())
	_ok(diags.is_empty(), "pt08_campaign_enabled=true has 0 catalog diagnostics (got %s)" % str(diags))
	_ok(chapters.size() == 6 and lvls.size() == 60, "pt08_campaign_enabled=true builds 6 worlds, 60 levels")

	# Progression, anti-duplication, and save/reload in isolated profile
	var iso := "user://pt08_prog_test/"
	_clean_dir(iso)
	var store := ProgressStore.open_configured(iso, {"dual_write_v1": false, "allow_v1_fallback": false, "commercial_strict": true})
	var es := EconomyStore.open(iso)
	_ok(not CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, chapters, "a34"), "a34 locked initially")
	for n in range(1, 60):
		var cur_id := "a%02d" % n
		if n in [1, 30, 31, 33, 34, 40, 41, 50, 51]:
			_ok(CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, chapters, cur_id), "%s unlocked sequentially" % cur_id)
		store.record_confirmed_completion(CampaignCatalog.COMMERCIAL, cur_id, n - 1, 3)
		var cr := es.credit_level_reward(cur_id, 3)
		if n == 34:
			_ok(int(cr.get("delta", 0)) > 0, "a34 first completion awards coins (%d)" % int(cr.get("delta", 0)))
			var dup := es.credit_level_reward(cur_id, 3)
			_ok(int(dup.get("delta", -1)) == 0, "a34 replay does not duplicate coins")
	_ok(CampaignProgress.is_level_playable(store, CampaignCatalog.COMMERCIAL, chapters, "a60"), "a60 unlocked after a59 completion")
	var sr60 := store.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "a60", 59, 3)
	_ok(str(sr60.get("status", "")) == "saved", "PT-08 progress saves cleanly")

	var reloaded := ProgressStore.open_configured(iso, {"dual_write_v1": false, "allow_v1_fallback": false, "commercial_strict": true})
	_ok(CampaignProgress.is_level_completed(reloaded, CampaignCatalog.COMMERCIAL, "a60") and reloaded.stars(CampaignCatalog.COMMERCIAL, "a60") == 3, "a60 completion and stars persist across reload")
	_clean_dir(iso)

	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", false)
	if _fails == 0:
		print("ALL test_pt08_campaign PASSED")
		quit(0)
	else:
		print("FAILED test_pt08_campaign (%d failures)" % _fails)
		quit(1)
