extends SceneTree
## PT-04 Entry Corrections Behavioral RED/GREEN Suite (RV1-F01, RV1-F02, RV1-F03).

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
		_fails += 1

func _rm_tree(abs_dir: String) -> void:
	if not DirAccess.dir_exists_absolute(abs_dir):
		return
	var d := DirAccess.open(abs_dir)
	if d == null:
		return
	d.list_dir_begin()
	var n := d.get_next()
	while n != "":
		if n != "." and n != "..":
			var p := abs_dir.path_join(n)
			if d.current_is_dir():
				_rm_tree(p)
			else:
				DirAccess.remove_absolute(p)
		n = d.get_next()
	DirAccess.remove_absolute(abs_dir)

func _initialize() -> void:
	print("== test_pt04_rv1_entry ==")
	var iso_dir := "user://test_pt04_entry/"
	_rm_tree(ProjectSettings.globalize_path(iso_dir))
	GameLaunch.campaign_store_dir = iso_dir
	ProjectSettings.set_setting("gameplay/commercial_campaign", true)
	var prog := root.get_node_or_null("Progress")
	prog.reload_commercial_store()
	var econ: EconomyStore = prog.reload_economy_store()

	# RV1-F01: Interrupted hint recovery across cold GameScreen reopen
	# Simulate paid hint where app terminated before mark_hint_delivered()
	var comm := CampaignCatalog.build_commercial()
	var e0: Dictionary = comm["levels"][0]
	var defn0: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(e0["path"])))
	var st0 := PuzzleState.from_definition(defn0)
	var sk0 := HintService.state_key(st0)
	var h0 := HintService.lookup_precomputed(HintService.load_table(), str(e0["id"]), defn0, st0)
	var req_id := EconomyStore.hint_request_id(str(e0["id"]), sk0)
	var sp: Dictionary = econ.spend_hint_for_request(req_id, str(e0["id"]), sk0, HintService.serialize_action(h0["action"]), int(h0["steps_to_win"]))
	_ok(sp["status"] == "ok" and econ.balance == 70, "RV1-F01 setup: paid 30c for hint (bal=70, delivered=false)")

	# Reject conflicting payload for same request_id
	var conflict: Dictionary = econ.spend_hint_for_request(req_id, "ch1-02", "other_state", {"kind": "move"}, 1)
	_ok(conflict["status"] == "conflicting_request" and econ.balance == 70, "RV1-F01: conflicting hint payload rejected")

	# Cold reopen Progress.economy() + GameScreen on ch1-01 -> restores paid hint without charging again
	prog.reset_economy_store()
	econ = prog.economy()
	_ok(econ.balance == 70, "RV1-F01: cold reopen preserves bal=70")
	GameLaunch.commercial("ch1-01")
	var gs: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(gs)
	await process_frame
	await process_frame
	_ok(gs._hint_used_in_attempt and gs._assist_note.visible and econ.balance == 70, "RV1-F01: GameScreen restores undelivered paid hint on cold reopen without duplicate charge")
	_ok(bool(econ.delivered_hints[req_id].get("delivered", false)), "RV1-F01: restored hint marked delivered=true")
	gs.queue_free()
	await process_frame

	# RV1-F02: Booster delivery commitment failure does NOT grant free effect
	econ.purchase_booster(EconomyConfig.BOOSTER_EXTRA_TIME, 1) # bal=20, inv=1
	var cs_t := ChallengeSession.new()
	cs_t.start({"time_limit_sec": 30, "hard_fail": false, "mandatory": true})
	var res_b: Dictionary = econ.reserve_booster(EconomyConfig.BOOSTER_EXTRA_TIME, "ch1-01", "tx_fail_deliv")
	_ok(res_b["status"] == "ok", "RV1-F02 setup: reserved booster")
	var del_fail: Dictionary = econ.mark_booster_delivered("tx_fail_deliv", "open")
	_ok(del_fail["status"] == "failed", "RV1-F02: mark_booster_delivered returns failed on fault")
	var rel_ok: Dictionary = econ.release_booster("tx_fail_deliv")
	_ok(rel_ok["status"] == "ok" and econ.booster_count(EconomyConfig.BOOSTER_EXTRA_TIME) == 1, "RV1-F02: failed delivery marker releases booster safely (inv=1)")

	# RV1-F03: Pre-RV1 format compatibility inspection & synthetic dry-run migration
	var pre_rv1 := {
		"save_version": 1,
		"economy_version": "1.0.0",
		"seq": 3,
		"balance": 85,
		"rewarded_stars": {"ch1-01": 2},
		"chapter_rewarded": {},
		"inventory": {"extra_time": 1, "freeze_timer": 0},
		"pending_reservations": {},
		"ledger": [{"seq": 1, "tx_id": "init_balance", "kind": "starting_balance", "delta": 100, "balance_after": 100, "meta": {}}],
	}
	var pre_core := {
		"save_version": 1,
		"economy_version": "1.0.0",
		"seq": 3,
		"balance": 85,
		"rewarded_stars": pre_rv1["rewarded_stars"],
		"chapter_rewarded": pre_rv1["chapter_rewarded"],
		"inventory": pre_rv1["inventory"],
		"pending_reservations": pre_rv1["pending_reservations"],
		"ledger": pre_rv1["ledger"],
	}
	pre_rv1["checksum"] = JSON.stringify(EconomyStore._norm_json(pre_core), "", true).sha256_text()
	var compat := EconomyStore.inspect_compatibility(JSON.stringify(pre_rv1))
	_ok(compat["format"] == "pre_rv1_v1" and compat["compatible"] == false, "RV1-F03: detects pre_rv1_v1 format distinctly from corrupt")
	var mig := EconomyStore.dry_run_migrate_pre_rv1(JSON.stringify(pre_rv1))
	_ok(mig["ok"] == true and EconomyStore.is_valid_json(str(mig["json"])) and int(mig["balance"]) == 85, "RV1-F03: synthetic dry-run migration preserves bal=85 and passes RV1 validation")

	ProjectSettings.set_setting("gameplay/commercial_campaign", false)
	GameLaunch.campaign_store_dir = "user://campaign/"
	prog.reset_commercial_store()
	prog.reset_economy_store()
	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
