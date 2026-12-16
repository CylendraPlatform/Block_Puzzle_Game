class_name ChallengeSession
extends RefCounted
## Deterministic challenge state machine (PT-02D, R4, FD-02).
## Supports standard, optional timed, move-budget, combined, and explicitly tagged
## optional hard-fail challenges. Uses controllable _clock (ms) for deterministic tests.

enum State { IDLE, RUNNING, PAUSED, WON, FAILED_TIME, FAILED_MOVES }

static var _clock := Callable()

var state: int = State.IDLE
var mode := "standard"
var time_limit_ms := 0
var move_budget := 0
var hard_fail_enabled := false
var bonus_time_missed := false
var bonus_moves_missed := false

var _elapsed_ms := 0
var _run_started_ms := 0
var _freeze_remaining_ms := 0

static func now_ms() -> int:
	return int(_clock.call()) if _clock.is_valid() else Time.get_ticks_msec()

func start(cfg: Dictionary = {}) -> void:
	var sec := maxi(0, int(cfg.get("time_limit_sec", 0)))
	time_limit_ms = sec * 1000
	move_budget = maxi(0, int(cfg.get("move_budget", 0)))
	var mandatory := bool(cfg.get("mandatory", true))
	# FD-02: Never allow universal/mandatory hard failure; only explicitly tagged optional content.
	hard_fail_enabled = bool(cfg.get("hard_fail", false)) and not mandatory
	if time_limit_ms > 0 and move_budget > 0:
		mode = "combined"
	elif time_limit_ms > 0:
		mode = "timed"
	elif move_budget > 0:
		mode = "move_budget"
	else:
		mode = "standard"
	state = State.IDLE
	bonus_time_missed = false
	bonus_moves_missed = false
	_elapsed_ms = 0
	_run_started_ms = 0
	_freeze_remaining_ms = 0

func _consume_run_span() -> void:
	if state != State.RUNNING:
		return
	var now := now_ms()
	var span := maxi(0, now - _run_started_ms)
	if _freeze_remaining_ms > 0:
		var used := mini(span, _freeze_remaining_ms)
		_freeze_remaining_ms -= used
		span -= used
	_elapsed_ms += span
	_run_started_ms = now

func add_extra_time(sec: int) -> bool:
	if sec <= 0 or time_limit_ms <= 0 or is_failed() or state == State.WON:
		return false
	_consume_run_span()
	time_limit_ms += sec * 1000
	if _elapsed_ms <= time_limit_ms:
		bonus_time_missed = false
	return true

func freeze_timer(sec: int) -> bool:
	if sec <= 0 or time_limit_ms <= 0 or is_failed() or state == State.WON:
		return false
	_consume_run_span()
	_freeze_remaining_ms += sec * 1000
	return true

func freeze_remaining_ms() -> int:
	if state == State.RUNNING:
		return maxi(0, _freeze_remaining_ms - maxi(0, now_ms() - _run_started_ms))
	return _freeze_remaining_ms

func is_frozen() -> bool:
	return freeze_remaining_ms() > 0

func on_first_input() -> void:
	if state == State.IDLE:
		state = State.RUNNING
		_run_started_ms = now_ms()

func pause() -> void:
	if state == State.RUNNING:
		_consume_run_span()
		state = State.PAUSED

func resume() -> void:
	if state == State.PAUSED:
		state = State.RUNNING
		_run_started_ms = now_ms()

func on_undo() -> void:
	tick()

func tick() -> void:
	if state != State.RUNNING or time_limit_ms <= 0:
		return
	var el := elapsed_ms()
	if el > time_limit_ms:
		if hard_fail_enabled:
			_elapsed_ms = el
			state = State.FAILED_TIME
		else:
			bonus_time_missed = true

func on_commit(moves: int, won_now: bool = false) -> void:
	if state == State.IDLE:
		on_first_input()
	if won_now:
		# PT02-F04 exact-boundary policy:
		# elapsed_ms() <= time_limit_ms on the winning move -> WIN;
		# elapsed_ms() > time_limit_ms with hard_fail_enabled -> FAILED_TIME.
		if time_limit_ms > 0 and hard_fail_enabled and elapsed_ms() > time_limit_ms:
			_elapsed_ms = elapsed_ms()
			state = State.FAILED_TIME
			return
		on_win(moves)
		return
	tick()
	if is_failed():
		return
	if move_budget > 0 and moves > move_budget:
		if hard_fail_enabled:
			state = State.FAILED_MOVES
		else:
			bonus_moves_missed = true

func apply_star_rule(base_stars: int, hint_used: bool = false) -> int:
	var out := base_stars
	if (time_limit_ms > 0 or move_budget > 0) and not hard_fail_enabled and (bonus_time_missed or bonus_moves_missed):
		out = maxi(1, mini(out, 2))
	if hint_used:
		out = maxi(1, mini(out, 2))
	return out

func challenge_outcome_text() -> String:
	if time_limit_ms <= 0 and move_budget <= 0:
		return ""
	if bonus_time_missed or bonus_moves_missed:
		return "Optional challenge target missed"
	return "Challenge goal met!"

func on_win(moves: int) -> void:
	if is_failed():
		return
	if state == State.RUNNING:
		_consume_run_span()
	if time_limit_ms > 0 and _elapsed_ms > time_limit_ms:
		bonus_time_missed = true
	if move_budget > 0 and moves > move_budget:
		bonus_moves_missed = true
	state = State.WON

func is_failed() -> bool:
	return state == State.FAILED_TIME or state == State.FAILED_MOVES

func elapsed_ms() -> int:
	if state == State.RUNNING:
		var span := maxi(0, now_ms() - _run_started_ms)
		return _elapsed_ms + maxi(0, span - _freeze_remaining_ms)
	return _elapsed_ms

func remaining_ms() -> int:
	if time_limit_ms <= 0:
		return 0
	return maxi(0, time_limit_ms - elapsed_ms())

func format_time() -> String:
	if time_limit_ms <= 0:
		return ""
	var total_sec := ceili(float(remaining_ms()) / 1000.0)
	var mins := total_sec / 60
	var secs := total_sec % 60
	return "%02d:%02d" % [mins, secs]

func objective_text(moves: int) -> String:
	if move_budget > 0:
		return "Moves %d / %d" % [moves, move_budget]
	return "Moves %d" % moves
