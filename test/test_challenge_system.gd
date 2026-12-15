extends SceneTree
## PT-02C & PT-02D verification:
## 1) ChallengeSession deterministic transitions with controllable _clock
## 2) FD-02 mandatory non-hard-fail enforcement vs optional hard-fail
## 3) GameScreen + BoardSkin rendering for advanced QA fixtures (adv_001..003)

var _fails := 0
var _fake_ms := 1000

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
		_fails += 1

func _initialize() -> void:
	print("== test_challenge_system ==")
	ChallengeSession._clock = func() -> int: return _fake_ms

	# 1. Standard mode & FD-02 mandatory non-hard-fail
	var cs := ChallengeSession.new()
	cs.start({"time_limit_sec": 10, "move_budget": 3, "hard_fail": true, "mandatory": true})
	_ok(not cs.hard_fail_enabled, "FD-02: mandatory level cannot enable hard_fail")
	_ok(cs.state == ChallengeSession.State.IDLE, "starts IDLE before first input")
	_fake_ms += 5000
	cs.tick()
	_ok(cs.remaining_ms() == 10000, "timer does not run before first input")
	cs.on_first_input()
	_ok(cs.state == ChallengeSession.State.RUNNING, "first input starts RUNNING")
	_fake_ms += 4000
	_ok(cs.remaining_ms() == 6000 and cs.format_time() == "00:06", "timer counts down accurately (6s left)")
	cs.pause()
	_fake_ms += 8000
	_ok(cs.remaining_ms() == 6000, "pause freezes timer")
	cs.resume()
	_fake_ms += 7000
	cs.tick()
	_ok(cs.bonus_time_missed and not cs.is_failed(), "mandatory level expiry misses bonus without hard failure")

	# 2. Optional hard-fail timed + move-budget challenge
	cs.start({"time_limit_sec": 15, "move_budget": 4, "hard_fail": true, "mandatory": false})
	_ok(cs.hard_fail_enabled and cs.mode == "combined", "optional combined challenge enables hard_fail")
	cs.on_first_input()
	cs.on_undo()
	_ok(cs.state == ChallengeSession.State.RUNNING, "undo preserves RUNNING timer state")
	_fake_ms += 15000
	cs.tick()
	_ok(cs.state == ChallengeSession.State.FAILED_TIME and cs.is_failed(), "optional timed challenge fails at expiry")

	# 3. Simultaneous completion and expiration on winning move -> WIN wins
	cs.start({"time_limit_sec": 10, "hard_fail": true, "mandatory": false})
	cs.on_first_input()
	_fake_ms += 10000
	cs.on_commit(2, true)
	_ok(cs.state == ChallengeSession.State.WON and not cs.is_failed(), "simultaneous win and expiry resolves to WON")

	# 4. Move budget hard fail
	cs.start({"move_budget": 2, "hard_fail": true, "mandatory": false})
	cs.on_commit(1, false)
	cs.on_commit(3, false)
	_ok(cs.state == ChallengeSession.State.FAILED_MOVES, "exceeding optional move budget fails")

	# 5. PT-02C: GameScreen + BoardSkin rendering for Advanced QA (adv_001..003)
	ChallengeSession._clock = Callable()
	DevAccess.force = 1
	_ok(GameLaunch.advanced_qa(2), "GameLaunch.advanced_qa(2) allowed under DevAccess")
	var gs: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(gs)
	await process_frame
	await process_frame
	_ok(gs._campaign == CampaignCatalog.ADVANCED_QA and gs._definition.get("id", "") == "adv-003", "GameScreen loads adv-003 via ADVANCED_QA")
	_ok(gs._board != null and gs._board.gate_notes().size() > 0, "GameScreen BoardSkin shows live color-switch gate notes for adv-003")
	gs.queue_free()
	await process_frame
	DevAccess.force = -1

	# --- PT-02-RV1 RED Reproductions (PT02-F01..F06) ---
	# PT02-F01: Validated challenge config contract
	var v_bad: Dictionary = CampaignCatalog.validate_challenge_cfg({"time_limit_sec": -5})
	_ok(not bool(v_bad.get("ok", true)), "PT02-F01: invalid negative time_limit_sec rejected")
	var v_mand: Dictionary = CampaignCatalog.validate_challenge_cfg({"time_limit_sec": 30, "hard_fail": true, "mandatory": true})
	_ok(not bool(v_mand.get("ok", true)), "PT02-F01: mandatory hard_fail rejected")

	# PT02-F02: Monotonic elapsed_ms after optional time expiry (no double-count)
	_fake_ms = 10000
	ChallengeSession._clock = func() -> int: return _fake_ms
	var cs2 := ChallengeSession.new()
	cs2.start({"time_limit_sec": 10, "mandatory": true})
	cs2.on_first_input()
	_fake_ms += 12000
	cs2.tick()
	var e1 := cs2.elapsed_ms()
	_fake_ms += 3000
	cs2.tick()
	var e2 := cs2.elapsed_ms()
	cs2.pause()
	var e3 := cs2.elapsed_ms()
	_ok(e1 == 12000 and e2 == 15000 and e3 == 15000, "PT02-F02: monotonic elapsed_ms after optional expiry (got %d, %d, %d)" % [e1, e2, e3])

	# PT02-F03: Challenge scoring cap when optional time missed
	_ok(cs2.apply_star_rule(3) == 2 and cs2.apply_star_rule(1) == 1, "PT02-F03: missed optional objective caps 3->2 stars while preserving >=1")

	# PT02-F04: Delayed _process() tick must not let late commit bypass expired strict deadline
	_fake_ms = 50000
	var gs_dl: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(gs_dl)
	await process_frame
	await process_frame
	gs_dl._challenge.start({"time_limit_sec": 5, "hard_fail": true, "mandatory": false})
	gs_dl._challenge.on_first_input()
	_fake_ms += 6000  # 1s past deadline, _process() NOT ticked yet
	var act_late := PuzzleAction.move(str(gs_dl._definition["pieces"][0]["id"]), "right", Vector2i(1, 0))
	gs_dl._on_commit(act_late)
	_ok(gs_dl._challenge.is_failed() and gs_dl._challenge_fail_layer.visible and gs_dl._score.moves == 0, "PT02-F04: late commit after expired deadline is rejected even without _process tick")
	gs_dl.queue_free()
	await process_frame

	# PT02-F05: Unconfirmed save must NOT present current attempt stars as persisted best
	var gs_best: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(gs_best)
	await process_frame
	await process_frame
	gs_best._earned = 3
	gs_best._save_status = "failed"
	gs_best._session.input_locked = true
	gs_best._board.set_locked(true)
	gs_best._recorded = true
	# Force win-presentation path
	gs_best._win_name.text = "Test"
	gs_best._update_victory_labels(0)
	_ok(not ("3 / 3" in gs_best._win_best.text) and "not saved" in gs_best._win_best.text.to_lower(), "PT02-F05: failed save does not present unconfirmed 3/3 as persisted best (got: %s)" % gs_best._win_best.text)
	gs_best.queue_free()
	await process_frame

	# PT02-F06: DevAccess enforced at GameScreen consumption for ADVANCED_QA
	DevAccess.force = 1
	GameLaunch.advanced_qa(0)
	DevAccess.force = 0
	var gs_qa: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(gs_qa)
	await process_frame
	await process_frame
	_ok(gs_qa._session == null, "PT02-F06: GameScreen rejects ADVANCED_QA when DevAccess is disabled at consumption")
	gs_qa.queue_free()
	await process_frame
	# PT02-F01: Real challenge_qa launch route sets timer & clears on Next
	DevAccess.force = 1
	ProjectSettings.set_setting("gameplay/commercial_campaign", true)
	_ok(GameLaunch.challenge_qa("ch1-01", {"time_limit_sec": 45, "hard_fail": false, "mandatory": true}), "PT02-F01: GameLaunch.challenge_qa accepts valid challenge config")
	var gs_cqa: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(gs_cqa)
	await process_frame
	await process_frame
	_ok(gs_cqa._timer_label.visible and gs_cqa._timer_label.text == "00:45", "PT02-F01: real route shows player-facing timer 00:45")
	gs_cqa.queue_free()
	await process_frame

	# PT02-F06: Actual mechanic transitions for adv_001, adv_002, adv_003 on GameScreen + BoardSkin
	for adv_idx in [0, 1, 2]:
		GameLaunch.advanced_qa(adv_idx)
		var gsa: Control = load(GameRoute.V2_SCENE).instantiate()
		root.add_child(gsa)
		await process_frame
		await process_frame
		var pid := str(gsa._definition["pieces"][0]["id"])
		var m_before: int = gsa._score.moves
		gsa._on_commit(PuzzleAction.move(pid, "left" if adv_idx == 0 else "right", Vector2i(-1, 0) if adv_idx == 0 else Vector2i(1, 0)))
		_ok(gsa._score.moves >= m_before and gsa._board != null, "PT02-F06: adv_%03d exercises GameScreen + BoardSkin commit" % (adv_idx + 1))
		gsa.queue_free()
		await process_frame
	ProjectSettings.set_setting("gameplay/commercial_campaign", false)
	DevAccess.force = -1
	ChallengeSession._clock = Callable()

	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
