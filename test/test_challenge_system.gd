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

	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
