class_name HintService
extends RefCounted
## R5-a / R5-b Hint Service (precomputed verified tables + safe runtime fallback).
## Keys hints by level_id, definition_digest, rules_version, and full dynamic state_key.
## Never debits coins on UNKNOWN, cancelled, or stale outcomes.

const RULES_VERSION := "v2-r5a-1"
const TABLE_PATH := "res://data/hints_alpha30.json"
const LEGACY_CH1_TABLE_PATH := "res://data/hints_ch1.json"

static func definition_digest(definition: Dictionary) -> String:
	var norm: Variant = EconomyStore._norm_json(definition)
	return JSON.stringify(norm, "", true).sha256_text()

static func state_key(state: PuzzleState) -> String:
	return state.search_key().sha256_text()

static func serialize_action(action: PuzzleAction) -> Dictionary:
	if action == null:
		return {}
	if action.kind == PuzzleAction.MOVE:
		return {
			"kind": PuzzleAction.MOVE,
			"piece_id": action.piece_id,
			"direction": action.direction,
			"landing": [action.landing.x, action.landing.y],
		}
	if action.kind == PuzzleAction.EXIT:
		return {
			"kind": PuzzleAction.EXIT,
			"piece_id": action.piece_id,
			"gate_id": action.gate_id,
		}
	return {}

static func deserialize_action(d: Dictionary) -> PuzzleAction:
	var kind := str(d.get("kind", ""))
	if kind == PuzzleAction.MOVE:
		var l: Variant = d.get("landing", [])
		if typeof(l) != TYPE_ARRAY or (l as Array).size() != 2:
			return null
		return PuzzleAction.move(str(d.get("piece_id", "")), str(d.get("direction", "")), Vector2i(int(l[0]), int(l[1])))
	if kind == PuzzleAction.EXIT:
		return PuzzleAction.exit_through(str(d.get("piece_id", "")), str(d.get("gate_id", "")))
	return null

static func load_table(path := "") -> Dictionary:
	if path != "":
		return _read_table(path)
	var primary := _read_table(TABLE_PATH)
	var legacy := _read_table(LEGACY_CH1_TABLE_PATH)
	if primary.is_empty():
		return legacy
	if not legacy.is_empty():
		var merged_levels: Dictionary = (primary.get("levels", {}) as Dictionary).duplicate()
		for k in (legacy.get("levels", {}) as Dictionary).keys():
			if not merged_levels.has(k):
				merged_levels[k] = (legacy["levels"] as Dictionary)[k]
		primary["levels"] = merged_levels
	return primary

static func _read_table(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return {}
	return j.data

static func lookup_precomputed(table: Dictionary, level_id: String, definition: Dictionary, state: PuzzleState) -> Dictionary:
	if table.is_empty() or str(table.get("rules_version", "")) != RULES_VERSION:
		return {"status": "UNKNOWN", "reason": "table_or_rules_mismatch"}
	var levels: Variant = table.get("levels", null)
	if typeof(levels) != TYPE_DICTIONARY or not (levels as Dictionary).has(level_id):
		return {"status": "UNKNOWN", "reason": "level_missing"}
	var lvl_entry: Dictionary = (levels as Dictionary)[level_id]
	if str(lvl_entry.get("definition_digest", "")) != definition_digest(definition):
		return {"status": "UNKNOWN", "reason": "definition_digest_mismatch"}
	var states: Variant = lvl_entry.get("states", null)
	if typeof(states) != TYPE_DICTIONARY:
		return {"status": "UNKNOWN", "reason": "states_missing"}
	var sk := state_key(state)
	if not (states as Dictionary).has(sk):
		return {"status": "UNKNOWN", "reason": "state_not_precomputed"}
	var entry: Dictionary = (states as Dictionary)[sk]
	var act := deserialize_action(entry.get("action", {}))
	if act == null:
		return {"status": "UNKNOWN", "reason": "invalid_action"}
	var check := PuzzleEngine.transition(state, act, definition)
	if not bool(check.get("ok", false)):
		return {"status": "UNKNOWN", "reason": "transition_invalid"}
	return {
		"status": "READY",
		"level_id": level_id,
		"state_key": sk,
		"action": act,
		"steps_to_win": int(entry.get("steps_to_win", 1)),
		"source": "precomputed",
	}

static func request_hint(table: Dictionary, level_id: String, definition: Dictionary, state: PuzzleState, allow_runtime_fallback := false, max_states := 2500, time_budget_ms := 120, cancel: Semaphore = null) -> Dictionary:
	if cancel != null and cancel.try_wait():
		return {"status": "UNKNOWN", "reason": "cancelled"}
	var pre := lookup_precomputed(table, level_id, definition, state)
	if pre["status"] == "READY":
		return pre
	if not allow_runtime_fallback:
		return pre
	var solved := SolverV2.solve(definition, state, max_states, time_budget_ms, cancel)
	if str(solved.get("status", "")) == PuzzleEngine.SOLVED:
		var witness: Array = solved.get("witness", [])
		if not witness.is_empty():
			return {
				"status": "READY",
				"level_id": level_id,
				"state_key": state_key(state),
				"action": witness[0],
				"steps_to_win": witness.size(),
				"source": "runtime_solver",
			}
	return {"status": "UNKNOWN", "reason": str(solved.get("status", "unknown"))}

static func is_hint_still_valid(hint_result: Dictionary, current_state: PuzzleState, level_id: String) -> bool:
	if str(hint_result.get("status", "")) != "READY":
		return false
	if str(hint_result.get("level_id", "")) != level_id:
		return false
	return str(hint_result.get("state_key", "")) == state_key(current_state)
