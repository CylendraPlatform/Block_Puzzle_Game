extends SceneTree
## WP-B5: Progression & Economy Integrity Verification (isolated profile).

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
	print("== test_pt06b_progression_economy ==")
	var test_dir := "user://test_pt06b_econ/"
	_clean_dir(test_dir)

	var cat := CampaignCatalog.build_commercial()
	var levels: Array = cat.get("levels", [])
	var chapters: Array = cat.get("chapters", [])
	_ok(levels.size() == 30 and chapters.size() == 3, "Commercial catalog has 30 levels and 3 chapters")

	var ps := ProgressStore.open_configured(test_dir, {"dual_write_v1": false, "allow_v1_fallback": false, "commercial_strict": true})
	var es := EconomyStore.open(test_dir)
	var init_bal := es.balance

	# 1 & 2. Sequential unlock across all 30 levels + chapter boundaries (a01..a30)
	_ok(CampaignProgress.is_level_playable(ps, CampaignCatalog.COMMERCIAL, chapters, "a01"), "a01 playable initially")
	_ok(not CampaignProgress.is_level_playable(ps, CampaignCatalog.COMMERCIAL, chapters, "a02"), "a02 locked initially")

	var prev_bal := init_bal
	for i in range(levels.size()):
		var entry: Dictionary = levels[i]
		var lid := str(entry["id"])
		var lpath := str(entry["path"])
		_ok(FileAccess.file_exists(lpath), "%s level file exists at %s" % [lid, lpath])
		_ok(CampaignProgress.is_level_playable(ps, CampaignCatalog.COMMERCIAL, chapters, lid), "%s unlocked in sequence" % lid)

		# Simulate optional challenge soft-miss (2 stars) on challenge levels a10, a19, a20, a30
		var stars := 2 if lid in ["a10", "a19", "a20", "a30"] else 3
		var sr := ps.record_confirmed_completion(CampaignCatalog.COMMERCIAL, lid, i, stars)
		if str(sr.get("status", "")) != "saved":
			print("    DEBUG sr=", sr, " warnings=", ps.warnings)
		_ok(str(sr.get("status", "")) == "saved" and ps.stars(CampaignCatalog.COMMERCIAL, lid) == stars, "%s completion saved (%d stars)" % [lid, stars])

		var cr := es.credit_level_reward(lid, stars)
		var delta := int(cr.get("delta", 0))
		_ok(delta > 0 and es.balance == prev_bal + delta, "%s first clear credits coins (+%d)" % [lid, delta])
		prev_bal = es.balance

		# 4. Replay at same/lower stars cannot duplicate rewards
		var dup := es.credit_level_reward(lid, stars)
		_ok(int(dup.get("delta", -1)) == 0 and es.balance == prev_bal, "%s replay at %d stars pays 0 delta (no duplication)" % [lid, stars])

		# 7. Optional challenge miss on a10/a19/a20 still unlocks next level
		if i + 1 < levels.size():
			var next_id := str(levels[i + 1]["id"])
			_ok(CampaignProgress.is_level_playable(ps, CampaignCatalog.COMMERCIAL, chapters, next_id), "%s unlocks %s (even after optional challenge miss)" % [lid, next_id])

	# Replay a19 with 3 stars -> pays only 3rd-star delta
	var bal_before_delta := es.balance
	var cr_delta := es.credit_level_reward("a19", 3)
	_ok(int(cr_delta.get("delta", 0)) > 0 and es.balance > bal_before_delta, "a19 upgrade 2->3 stars credits 3rd-star delta")
	var cr_dup3 := es.credit_level_reward("a19", 3)
	_ok(int(cr_dup3.get("delta", -1)) == 0, "a19 replay at 3 stars pays 0 delta")

	# 5. Hints debit coins correctly
	var bal_before_hint := es.balance
	var hint_cost := EconomyConfig.HINT_COST
	var hres := es.spend_hint("a01", {"source": "pt06b_test"})
	_ok(str(hres.get("status", "")) == "ok" and es.balance == bal_before_hint - hint_cost, "Hint debits exactly %d coins (new balance=%d)" % [hint_cost, es.balance])

	# 6. Save / reload preserves progress & economy
	var expected_bal := es.balance
	var ps2 := ProgressStore.open_configured(test_dir, {"dual_write_v1": false, "allow_v1_fallback": false, "commercial_strict": true})
	var es2 := EconomyStore.open(test_dir)
	_ok(es2.balance == expected_bal, "Reloaded EconomyStore preserves balance (%d == %d)" % [es2.balance, expected_bal])
	_ok(ps2.stars(CampaignCatalog.COMMERCIAL, "a01") == 3 and ps2.stars(CampaignCatalog.COMMERCIAL, "a30") == 2, "Reloaded ProgressStore preserves stars")
	_ok(ps2.unlocked(CampaignCatalog.COMMERCIAL) >= 30, "Reloaded ProgressStore preserves unlocked count (%d >= 30)" % ps2.unlocked(CampaignCatalog.COMMERCIAL))

	# 8. Player experience route isolation (no Classic or diagnostic routes leak when DevAccess is off)
	ProjectSettings.set_setting("gameplay/hide_dev_routes", true)
	ProjectSettings.set_setting("gameplay/commercial_campaign", true)
	_ok(not DevAccess.enabled(), "DevAccess.enabled() is false when hide_dev_routes=true")
	_ok(GameRoute.is_commercial_enabled(), "GameRoute.is_commercial_enabled() is true")
	_ok(not GameLaunch.alpha30_preview(0), "alpha30_preview blocked when DevAccess off")
	_ok(not GameLaunch.depth_pilot(0), "depth_pilot blocked when DevAccess off")
	_ok(not GameLaunch.gate_proto(), "gate_proto blocked when DevAccess off")
	_ok(not GameLaunch.chapter1(0), "chapter1 blocked when DevAccess off")
	_ok(not GameLaunch.advanced_qa(0), "advanced_qa blocked when DevAccess off")
	_ok(not GameLaunch.challenge_qa("ch1-01", {}), "challenge_qa blocked when DevAccess off")

	_clean_dir(test_dir)
	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
