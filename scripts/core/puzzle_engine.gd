class_name PuzzleEngine
extends RefCounted
## Authoritative simple-gate movement. Advanced mechanics stay fail-closed.
## A call never mutates the given state.
##
## An EXIT is one committed move: the piece slides in a straight line to the
## unique open gate and leaves. Intermediate stops are separate MOVE actions.

const SOLVED := "SOLVED"
const UNSOLVABLE := "UNSOLVABLE"
const UNKNOWN_CAP_REACHED := "UNKNOWN_CAP_REACHED"
const INVALID_LEVEL := "INVALID_LEVEL"
const DIRECTIONS := ["left", "right", "up", "down"]

static func transition(state: PuzzleState, action: PuzzleAction, definition: Dictionary, context: PuzzleSearchContext = null) -> Dictionary:
	if action == null or (action.kind != PuzzleAction.MOVE and action.kind != PuzzleAction.EXIT):
		return _reject("INVALID_ACTION", "Action kind is missing or unknown.")
	if not state.pieces.has(action.piece_id):
		return _reject("UNKNOWN_PIECE", "Piece '%s' is not in the puzzle state." % action.piece_id)
	var unsupported := _unsupported_reason(definition)
	if unsupported != "":
		return _reject("UNSUPPORTED_FEATURE", unsupported)
	if context == null or not context.schema_checked:
		var diags := LevelValidator.validate_v2(definition)
		if not diags.is_empty():
			return _reject("INVALID_LEVEL", "Definition failed schema validation.")
	var state_key := state.search_key()
	if context == null or context.checked_key != state_key:
		var problem := _state_problem(definition, state, context)
		if problem != "":
			return _reject("STATE_MISMATCH", "Puzzle state does not match the level definition (%s)." % problem)
	var piece: Dictionary = state.pieces[action.piece_id]
	if typeof(piece.get("active", null)) != TYPE_BOOL or not piece["active"]:
		return _reject("ILLEGAL_ACTION", "Piece '%s' is inactive." % action.piece_id)
	if not bool(piece.get("revealed", true)):
		var reveal_kind := _piece_reveal(definition, action.piece_id)
		if reveal_kind != "hidden_color" or action.kind == PuzzleAction.EXIT:
			return _reject("ILLEGAL_ACTION", "Piece '%s' is hidden and cannot %s." % [action.piece_id, "exit" if reveal_kind == "hidden_color" else "move"])
	var axis := _piece_axis(definition, action.piece_id)
	if axis == "h" and action.direction in ["up", "down"]:
		return _reject("ILLEGAL_ACTION", "Piece '%s' is horizontal-only." % action.piece_id)
	if axis == "v" and action.direction in ["left", "right"]:
		return _reject("ILLEGAL_ACTION", "Piece '%s' is vertical-only." % action.piece_id)
	var matched: PuzzleAction = action if context != null and context.owns(action, state_key) else null
	if matched == null:
		var legal := legal_actions(definition, state, action.piece_id, context)
		for candidate in legal:
			if candidate.canonical_text() == action.canonical_text():
				matched = candidate
				break
	if matched == null:
		return _reject("ILLEGAL_ACTION", "That landing or exit is not legal.")
	return _commit(state, matched, definition, context)

static func legal_actions(definition: Dictionary, state: PuzzleState, piece_id: String = "", context: PuzzleSearchContext = null) -> Array:
	if _unsupported_reason(definition) != "":
		return []
	if (context == null or not context.schema_checked) and not LevelValidator.validate_v2(definition).is_empty():
		return []
	if _state_problem(definition, state, context) != "":
		return []
	var geometry: Dictionary = context.geometry if context != null and not context.geometry.is_empty() else _geometry(definition)
	var actions: Array = []
	var ids: Array = geometry.keys()
	ids.sort()
	for id in ids:
		if piece_id != "" and id != piece_id:
			continue
		if typeof(state.pieces[id].get("active", null)) != TYPE_BOOL or not state.pieces[id]["active"]:
			continue
		if not bool(state.pieces[id].get("revealed", true)) and str(geometry[id].get("reveal", "visible")) != "hidden_color":
			continue
		_actions_for_piece(definition, state, geometry, id, actions, context)
	actions.sort_custom(func(left, right):
		return _action_sort_key(left, state, definition) < _action_sort_key(right, state, definition)
	)
	if context != null:
		var key := state.search_key()
		context.checked_key = key
		for issued in actions:
			context.trust(issued, key)
	return actions

static func is_won(definition: Dictionary, state: PuzzleState, context: PuzzleSearchContext = null) -> bool:
	if _state_problem(definition, state, context) != "":
		return false
	var required := 0
	for piece in definition.get("pieces", []):
		if typeof(piece) != TYPE_DICTIONARY:
			return false
		var needed := true
		if piece.has("required"):
			needed = bool(piece["required"])
		if not needed:
			continue
		required += 1
		var id := str(piece.get("id", ""))
		if not state.pieces.has(id) or bool(state.pieces[id]["active"]):
			return false
	for sp in definition.get("spawners", []):
		if typeof(sp) != TYPE_DICTIONARY:
			continue
		var sp_id := str(sp.get("id", ""))
		var q: Array = sp.get("queue", [])
		var next_idx := int(state.spawners.get(sp_id, 0))
		for qi in q.size():
			var qp = q[qi]
			if typeof(qp) != TYPE_DICTIONARY:
				continue
			var qneeded := bool(qp.get("required", true))
			if qneeded:
				if qi >= next_idx:
					return false
				var qid := str(qp.get("id", ""))
				if not state.pieces.has(qid) or bool(state.pieces[qid]["active"]):
					return false
	for ch in definition.get("chambers", []):
		if typeof(ch) != TYPE_DICTIONARY:
			continue
		var ch_id := str(ch.get("id", ""))
		if not bool(state.chambers.get(ch_id, false)):
			return false
		for cp in ch.get("pieces", []):
			if typeof(cp) != TYPE_DICTIONARY or not bool(cp.get("required", true)):
				continue
			var cpid := str(cp.get("id", ""))
			if not state.pieces.has(cpid) or bool(state.pieces[cpid]["active"]):
				return false
	return true

static func search_status(solved: bool, search_complete: bool, cap_hit: bool) -> String:
	if solved:
		return SOLVED
	if cap_hit or not search_complete:
		return UNKNOWN_CAP_REACHED
	return UNSOLVABLE

static func _commit(state: PuzzleState, matched: PuzzleAction, definition: Dictionary, context: PuzzleSearchContext) -> Dictionary:
	var next := state.duplicate()
	var events: Array = []
	var piece: Dictionary = state.pieces[matched.piece_id]
	if matched.kind == PuzzleAction.MOVE:
		next.pieces[matched.piece_id]["pos"] = matched.landing
		events.append(PuzzleEvent.make(PuzzleEvent.PIECE_MOVED, matched.piece_id, 0))
	else:
		var slide: Dictionary = _exit_slide(definition, state, matched.piece_id, matched.gate_id, context)
		var origin: Vector2i = piece["pos"]
		var alignment: Vector2i = slide["pos"]
		next.pieces[matched.piece_id]["pos"] = alignment
		next.pieces[matched.piece_id]["active"] = false
		if alignment != origin:
			events.append(PuzzleEvent.make(PuzzleEvent.PIECE_MOVED, matched.piece_id, 0))
		events.append(PuzzleEvent.make(PuzzleEvent.PIECE_EXITED, matched.piece_id, 1))
		var counter_col := _piece_counter_color(definition, next, matched.piece_id)
		next.event_counters[counter_col] = int(next.event_counters.get(counter_col, 0)) + 1
	next.move_number += 1
	# Mechanic-free levels have no world reaction, so the solver (which sets context.simple)
	# skips the resolution loop and phase update. Untrusted play always runs them.
	if context == null or not context.simple:
		var resolved := _resolve(next, definition, events)
		if not bool(resolved["ok"]):
			return _reject("CASCADE_LIMIT", str(resolved["message"]))
	return {"ok": true, "next_state": next, "events": events, "error": {}}

## Deterministic post-action world reaction: open gates whose condition now holds
## and fire one-shot triggers, cascading until the state settles. Sorted-id order
## keeps it reproducible; MAX_CASCADE bounds it; a failed effect rolls the action back.
static func _resolve(next: PuzzleState, definition: Dictionary, events: Array) -> Dictionary:
	# One scan over the gates: cache id -> def, and keep each color-switching gate's
	# phase in sync with move_number (period = schedule length). This replaces the
	# separate phase-update pass and the per-pass _gate_by_id lookups.
	var gate_defs := {}
	var gate_ids: Array = []
	for gate in definition.get("gates", []):
		if typeof(gate) != TYPE_DICTIONARY:
			continue
		var scan_id := str(gate.get("id", ""))
		gate_defs[scan_id] = gate
		gate_ids.append(scan_id)
		if gate.has("color_schedule") and next.gates.has(scan_id):
			next.gates[scan_id]["phase"] = next.move_number % gate["color_schedule"].size()
	gate_ids.sort()
	var triggers: Array = []
	for trigger in definition.get("triggers", []):
		if typeof(trigger) == TYPE_DICTIONARY:
			triggers.append(trigger)
	triggers.sort_custom(func(left, right): return str(left.get("id", "")) < str(right.get("id", "")))
	# Effects and gate-opens are monotonic and triggers are one-shot, so the cascade
	# makes at most (triggers + gates) units of progress; the +1 is the final no-change
	# settling pass. Scaling the bound to the level means a long-but-finite chain is never
	# falsely rejected, while a non-monotonic (buggy) cascade still terminates and reports.
	var max_passes := triggers.size() + gate_ids.size() + (definition.get("spawners", []) as Array).size() + (definition.get("chambers", []) as Array).size() + 1
	for _pass in max_passes:
		var changed := false
		for gid in gate_ids:
			var gate_state: Dictionary = next.gates[gid]
			if str(gate_state["mode"]) != "LOCKED":
				continue
			var kind := GateRules.classify(gate_defs[gid])
			var opened := false
			if kind == GateRules.UNLOCK_WHEN and Conditions.satisfied(gate_defs[gid]["unlock_when"], next):
				opened = true
			elif kind == GateRules.COUNTER and int(gate_state["counter_remaining"]) == 0:
				opened = true
			if opened:
				gate_state["mode"] = "OPEN"
				events.append(PuzzleEvent.make(PuzzleEvent.GATE_UNLOCKED, gid, 2))
				changed = true
		for trigger in triggers:
			var tid := str(trigger.get("id", ""))
			if bool(next.trigger_fired.get(tid, false)):
				continue
			if Conditions.satisfied(trigger.get("when", {}), next):
				if not Effects.apply(trigger.get("effect", {}), next, events):
					return {"ok": false, "message": "Effect of trigger '%s' failed." % tid}
				next.trigger_fired[tid] = true
				changed = true
		if _open_chambers(next, definition, events):
			changed = true
		if _spawn_ready(next, definition, events):
			changed = true
		if not changed:
			return {"ok": true, "message": ""}
	return {"ok": false, "message": "Cascade exceeded %d steps." % max_passes}

## A level is simple when nothing reacts after a move: no triggers, blockers, hidden
## pieces, or lockable / counter / color-switching gates. The resolution loop and phase
## update are then no-ops. Used only to let the solver skip that work safely.
static func is_simple(definition: Dictionary) -> bool:
	if not (definition.get("triggers", []) as Array).is_empty():
		return false
	if not (definition.get("spawners", []) as Array).is_empty():
		return false
	if not (definition.get("chambers", []) as Array).is_empty():
		return false
	if not (definition.get("blockers", []) as Array).is_empty():
		return false
	for piece in definition.get("pieces", []):
		if typeof(piece) == TYPE_DICTIONARY and str(piece.get("reveal", "visible")) == "hidden":
			return false
	for gate in definition.get("gates", []):
		if typeof(gate) == TYPE_DICTIONARY and (gate.has("unlock_when") or gate.has("counter") or gate.has("color_schedule")):
			return false
	return true

static func _spawn_ready(next: PuzzleState, definition: Dictionary, events: Array) -> bool:
	var spawners: Array = definition.get("spawners", [])
	if spawners.is_empty():
		return false
	var by_id := {}
	var sp_ids: Array = []
	for sp in spawners:
		if typeof(sp) == TYPE_DICTIONARY:
			var sid := str(sp.get("id", ""))
			by_id[sid] = sp
			sp_ids.append(sid)
	sp_ids.sort()
	var geometry := _geometry(definition)
	var bounds := _bounds(definition)
	var occupied := _occupied(definition, next, "", geometry, null)
	var any_spawned := false
	for sid in sp_ids:
		var sp: Dictionary = by_id[sid]
		var q: Array = sp.get("queue", [])
		var idx := int(next.spawners.get(sid, 0))
		if idx < 0 or idx >= q.size():
			continue
		var qp: Dictionary = q[idx]
		var qid := str(qp.get("id", ""))
		var sp_pos: Variant = _pair(sp.get("pos", null))
		if sp_pos == null or not geometry.has(qid) or not next.pieces.has(qid):
			continue
		var clear := true
		for offset in geometry[qid]["offsets"]:
			var cell: Vector2i = sp_pos + offset
			if cell.x < 0 or cell.y < 0 or cell.x >= bounds.x or cell.y >= bounds.y or occupied.has(cell):
				clear = false
				break
		if clear:
			next.pieces[qid]["pos"] = sp_pos
			next.pieces[qid]["active"] = true
			next.spawners[sid] = idx + 1
			for offset in geometry[qid]["offsets"]:
				occupied[sp_pos + offset] = true
			events.append(PuzzleEvent.make(PuzzleEvent.PIECE_SPAWNED, qid, 2))
			any_spawned = true
	return any_spawned

static func _piece_reveal(definition: Dictionary, piece_id: String) -> String:
	for piece in definition.get("pieces", []):
		if typeof(piece) == TYPE_DICTIONARY and str(piece.get("id", "")) == piece_id:
			return str(piece.get("reveal", "visible"))
	for sp in definition.get("spawners", []):
		if typeof(sp) == TYPE_DICTIONARY:
			for qp in sp.get("queue", []):
				if typeof(qp) == TYPE_DICTIONARY and str(qp.get("id", "")) == piece_id:
					return str(qp.get("reveal", "visible"))
	return "visible"

static func _piece_axis(definition: Dictionary, piece_id: String) -> String:
	for piece in definition.get("pieces", []):
		if typeof(piece) == TYPE_DICTIONARY and str(piece.get("id", "")) == piece_id:
			return str(piece.get("axis", "both"))
	for sp in definition.get("spawners", []):
		if typeof(sp) == TYPE_DICTIONARY:
			for qp in sp.get("queue", []):
				if typeof(qp) == TYPE_DICTIONARY and str(qp.get("id", "")) == piece_id:
					return str(qp.get("axis", "both"))
	return "both"

static func _open_chambers(next: PuzzleState, definition: Dictionary, events: Array) -> bool:
	var chambers: Array = definition.get("chambers", [])
	if chambers.is_empty():
		return false
	var by_id := {}
	var ch_ids: Array = []
	for ch in chambers:
		if typeof(ch) == TYPE_DICTIONARY:
			var cid := str(ch.get("id", ""))
			by_id[cid] = ch
			ch_ids.append(cid)
	ch_ids.sort()
	var any_opened := false
	for cid in ch_ids:
		if bool(next.chambers.get(cid, false)):
			continue
		var ch: Dictionary = by_id[cid]
		if Conditions.satisfied(ch.get("when", {}), next):
			next.chambers[cid] = true
			for cp in ch.get("pieces", []):
				if typeof(cp) != TYPE_DICTIONARY:
					continue
				var cpid := str(cp.get("id", ""))
				if next.pieces.has(cpid):
					next.pieces[cpid]["active"] = true
					next.pieces[cpid]["revealed"] = true
					events.append(PuzzleEvent.make(PuzzleEvent.PIECE_REVEALED, cpid, 2))
			any_opened = true
	return any_opened

static func _piece_counter_color(definition: Dictionary, state: PuzzleState, piece_id: String) -> String:
	if state != null and state.pieces.has(piece_id) and state.pieces[piece_id].has("counter_color"):
		return str(state.pieces[piece_id]["counter_color"])
	for piece in definition.get("pieces", []):
		if typeof(piece) == TYPE_DICTIONARY and str(piece.get("id", "")) == piece_id:
			return str(piece.get("counter_color", piece.get("color", "")))
	for sp in definition.get("spawners", []):
		if typeof(sp) == TYPE_DICTIONARY:
			for qp in sp.get("queue", []):
				if typeof(qp) == TYPE_DICTIONARY and str(qp.get("id", "")) == piece_id:
					return str(qp.get("counter_color", qp.get("color", "")))
	for ch in definition.get("chambers", []):
		if typeof(ch) == TYPE_DICTIONARY:
			for cp in ch.get("pieces", []):
				if typeof(cp) == TYPE_DICTIONARY and str(cp.get("id", "")) == piece_id:
					return str(cp.get("counter_color", cp.get("color", "")))
	return _piece_color(definition, piece_id)

static func _piece_color(definition: Dictionary, piece_id: String) -> String:
	for piece in definition.get("pieces", []):
		if typeof(piece) == TYPE_DICTIONARY and str(piece.get("id", "")) == piece_id:
			return str(piece.get("color", ""))
	for sp in definition.get("spawners", []):
		if typeof(sp) == TYPE_DICTIONARY:
			for qp in sp.get("queue", []):
				if typeof(qp) == TYPE_DICTIONARY and str(qp.get("id", "")) == piece_id:
					return str(qp.get("color", ""))
	for ch in definition.get("chambers", []):
		if typeof(ch) == TYPE_DICTIONARY:
			for cp in ch.get("pieces", []):
				if typeof(cp) == TYPE_DICTIONARY and str(cp.get("id", "")) == piece_id:
					return str(cp.get("color", ""))
	return ""

static func _actions_for_piece(definition: Dictionary, state: PuzzleState, geometry: Dictionary, id: String, actions: Array, context: PuzzleSearchContext) -> void:
	var origin: Vector2i = state.pieces[id]["pos"]
	var offsets: Array = geometry[id]["offsets"]
	var occupied := _occupied(definition, state, id, geometry, context)
	var bounds: Vector2i = context.bounds if context != null and context.bounds != Vector2i.ZERO else _bounds(definition)
	var axis := str(geometry[id].get("axis", "both"))
	var allowed_dirs: Array = ["left", "right"] if axis == "h" else (["up", "down"] if axis == "v" else DIRECTIONS)
	for dir in allowed_dirs:
		var slide := _walk(origin, offsets, dir, occupied, bounds)
		for landing in slide["landings"]:
			actions.append(PuzzleAction.move(id, dir, landing))
		if not bool(slide["boundary"]):
			continue
		if not bool(state.pieces[id].get("revealed", true)):
			continue
		var gates: Array = _matching_gates(definition, state, geometry[id]["color"], dir, slide["pos"], offsets)
		if gates.size() != 1:
			continue
		var exit_action := PuzzleAction.exit_through(id, gates[0])
		exit_action.direction = dir
		exit_action.landing = slide["pos"]
		actions.append(exit_action)

static func _exit_slide(definition: Dictionary, state: PuzzleState, piece_id: String, gate_id: String, context: PuzzleSearchContext) -> Dictionary:
	var geometry: Dictionary = context.geometry if context != null and not context.geometry.is_empty() else _geometry(definition)
	var origin: Vector2i = state.pieces[piece_id]["pos"]
	var offsets: Array = geometry[piece_id]["offsets"]
	var gate := _gate_by_id(definition, gate_id)
	var dir := _dir_for_side(str(gate.get("side", "")))
	var bounds: Vector2i = context.bounds if context != null and context.bounds != Vector2i.ZERO else _bounds(definition)
	var slide := _walk(origin, offsets, dir, _occupied(definition, state, piece_id, geometry, context), bounds)
	return {"pos": slide["pos"], "dir": dir}

static func _walk(origin: Vector2i, offsets: Array, dir: String, occupied: Dictionary, bounds: Vector2i) -> Dictionary:
	var step := _dir_vec(dir)
	var pos := origin
	var landings: Array = []
	while true:
		var nxt: Vector2i = pos + step
		var kind := _step_kind(nxt, offsets, occupied, bounds)
		if kind == "free":
			pos = nxt
			landings.append(pos)
			continue
		return {"landings": landings, "boundary": kind == "boundary", "pos": pos}
	return {"landings": landings, "boundary": false, "pos": pos}

static func _step_kind(pos: Vector2i, offsets: Array, occupied: Dictionary, bounds: Vector2i) -> String:
	var hit := false
	var outside := false
	for offset in offsets:
		var cell: Vector2i = pos + offset
		if cell.x < 0 or cell.y < 0 or cell.x >= bounds.x or cell.y >= bounds.y:
			outside = true
		elif occupied.has(cell):
			hit = true
	if hit:
		return "collision"
	if outside:
		return "boundary"
	return "free"

static func _matching_gates(definition: Dictionary, state: PuzzleState, color: String, dir: String, pos: Vector2i, offsets: Array) -> Array:
	var side := _side_for_dir(dir)
	var bounds := _bounds(definition)
	var perp_min := 999999
	var perp_max := -999999
	var on_edge := false
	var horizontal := side == "left" or side == "right"
	var edge := 0
	if side == "right":
		edge = bounds.x - 1
	elif side == "bottom":
		edge = bounds.y - 1
	for offset in offsets:
		var cell: Vector2i = pos + offset
		var along := cell.x if horizontal else cell.y
		var perp := cell.y if horizontal else cell.x
		if along == edge:
			on_edge = true
		perp_min = mini(perp_min, perp)
		perp_max = maxi(perp_max, perp)
	if not on_edge:
		return []
	var found: Array = []
	for gate in definition.get("gates", []):
		if typeof(gate) != TYPE_DICTIONARY or str(gate.get("side", "")) != side:
			continue
		var gate_id := str(gate.get("id", ""))
		if not state.gates.has(gate_id) or str(state.gates[gate_id]["mode"]) != "OPEN":
			continue
		if GateRules.is_color_switching(gate):
			if GateRules.scheduled_color(gate, int(state.gates[gate_id].get("phase", 0))) != color:
				continue
		else:
			var accepts: Array = gate.get("accept", [])
			if not accepts.has(color):
				continue
		var lo := int(gate.get("lo", 0))
		var hi := int(gate.get("hi", -1))
		if perp_min < lo or perp_max > hi:
			continue
		found.append(gate_id)
	found.sort()
	return found

static func _occupied(definition: Dictionary, state: PuzzleState, exclude_id: String, geometry: Dictionary, context: PuzzleSearchContext) -> Dictionary:
	var occupied := {}
	var walls: Dictionary = context.walls if context != null and not context.walls.is_empty() else _wall_cells(definition)
	for cell in walls.keys():
		occupied[cell] = true
	for id in geometry.keys():
		if id == exclude_id or not bool(state.pieces[id]["active"]):
			continue
		var origin: Vector2i = state.pieces[id]["pos"]
		for offset in geometry[id]["offsets"]:
			occupied[origin + offset] = true
	# Active blockers occupy their single cell until removed.
	for blocker in definition.get("blockers", []):
		if typeof(blocker) != TYPE_DICTIONARY:
			continue
		var bid := str(blocker.get("id", ""))
		if not state.blockers.has(bid) or not bool(state.blockers[bid]["active"]):
			continue
		var cell = _pair(blocker.get("cell", null))
		if cell != null:
			occupied[cell] = true
	# Unopened chambers reserve their covered footprint cells.
	for ch in definition.get("chambers", []):
		if typeof(ch) != TYPE_DICTIONARY:
			continue
		var cid := str(ch.get("id", ""))
		if bool(state.chambers.get(cid, false)):
			continue
		for cc in ch.get("cells", []):
			var cell = _pair(cc)
			if cell != null:
				occupied[cell] = true
	return occupied

static func _geometry(definition: Dictionary) -> Dictionary:
	var geometry := {}
	var all_pieces: Array = []
	for piece in definition.get("pieces", []):
		all_pieces.append(piece)
	for sp in definition.get("spawners", []):
		if typeof(sp) == TYPE_DICTIONARY:
			for qp in sp.get("queue", []):
				all_pieces.append(qp)
	for ch in definition.get("chambers", []):
		if typeof(ch) == TYPE_DICTIONARY:
			for cp in ch.get("pieces", []):
				all_pieces.append(cp)
	for piece in all_pieces:
		if typeof(piece) != TYPE_DICTIONARY:
			continue
		var offsets: Array = []
		for cell in piece.get("cells", []):
			var parsed = _pair(cell)
			if parsed != null:
				offsets.append(parsed)
		var needed := true
		if piece.has("required"):
			needed = bool(piece["required"])
		var pcol := str(piece.get("color", ""))
		geometry[str(piece.get("id", ""))] = {
			"offsets": offsets,
			"color": pcol,
			"counter_color": str(piece.get("counter_color", pcol)),
			"required": needed,
			"reveal": str(piece.get("reveal", "visible")),
			"axis": str(piece.get("axis", "both")),
		}
	return geometry

static func _wall_cells(definition: Dictionary) -> Dictionary:
	var walls := {}
	var board: Dictionary = definition.get("board", {})
	for wall in board.get("walls", []):
		var cell = _pair(wall)
		if cell != null:
			walls[cell] = true
	for vcell in board.get("voids", []):
		var cell = _pair(vcell)
		if cell != null:
			walls[cell] = true
	return walls

static func _state_matches(definition: Dictionary, state: PuzzleState) -> bool:
	return _state_problem(definition, state, null) == ""

static func _state_problem(definition: Dictionary, state: PuzzleState, context: PuzzleSearchContext) -> String:
	if state.schema_version != 2:
		return "schema"
	if state.level_id != str(definition.get("id", "")):
		return "level"
	if state.move_number < 0:
		return "move"
	var geometry: Dictionary = context.geometry if context != null and not context.geometry.is_empty() else _geometry(definition)
	if state.pieces.size() != geometry.size():
		return "pieces"
	var bounds: Vector2i = context.bounds if context != null and context.bounds != Vector2i.ZERO else _bounds(definition)
	var walls: Dictionary = context.walls if context != null and not context.walls.is_empty() else _wall_cells(definition)
	var occupied := {}
	for id in geometry.keys():
		if not state.pieces.has(id) or typeof(state.pieces[id]) != TYPE_DICTIONARY:
			return "piece"
		var piece: Dictionary = state.pieces[id]
		if typeof(piece.get("pos", null)) != TYPE_VECTOR2I:
			return "position"
		if typeof(piece.get("active", null)) != TYPE_BOOL or typeof(piece.get("revealed", null)) != TYPE_BOOL:
			return "piece-flags"
		# A visible piece must stay revealed; a hidden or hidden_color piece may be revealed or not.
		if bool(piece["active"]) and str(geometry[id]["reveal"]) == "visible" and not bool(piece["revealed"]):
			return "reveal"
		var origin: Vector2i = piece["pos"]
		for offset in geometry[id]["offsets"]:
			var cell: Vector2i = origin + offset
			if cell.x < 0 or cell.y < 0 or cell.x >= bounds.x or cell.y >= bounds.y:
				return "bounds"
			if walls.has(cell):
				return "wall"
			if bool(piece["active"]):
				if occupied.has(cell):
					return "overlap"
				occupied[cell] = true
	# Gates: accept any reachable mutation; reject structurally impossible state.
	# A static-open gate must stay OPEN; a counter never leaves [0, initial]; a
	# gate with no counter keeps the -1 sentinel.
	var expected_gates := _expected_gates(definition)
	if state.gates.size() != expected_gates.size():
		return "gates"
	for gate_id in expected_gates.keys():
		if not state.gates.has(gate_id) or typeof(state.gates[gate_id]) != TYPE_DICTIONARY:
			return "gate"
		var gate_state: Dictionary = state.gates[gate_id]
		var mode := str(gate_state.get("mode", ""))
		if mode != "OPEN" and mode != "LOCKED":
			return "gate-mode"
		var gate_def := _gate_by_id(definition, gate_id)
		if GateRules.classify(gate_def) == GateRules.STATIC_OPEN and mode != "OPEN":
			return "gate-mode"
		if typeof(gate_state.get("counter_remaining", null)) != TYPE_INT:
			return "gate-counter"
		var gate_counter := int(gate_state["counter_remaining"])
		var init_gate_counter := int(expected_gates[gate_id]["counter_remaining"])
		if init_gate_counter < 0:
			if gate_counter != -1:
				return "gate-counter"
		elif gate_counter < 0 or gate_counter > init_gate_counter:
			return "gate-counter"
		if GateRules.is_color_switching(gate_def):
			if int(gate_state.get("phase", -1)) != state.move_number % gate_def["color_schedule"].size():
				return "gate-phase"
	# Blockers: active may be true or false; counter stays within [0, initial];
	# an active blocker may not share a cell with an active piece.
	var expected_blockers := _expected_blockers(definition)
	if state.blockers.size() != expected_blockers.size():
		return "blockers"
	var blocker_cells := _blocker_cells(definition)
	for blocker_id in expected_blockers.keys():
		if not state.blockers.has(blocker_id) or typeof(state.blockers[blocker_id]) != TYPE_DICTIONARY:
			return "blocker"
		var blocker_state: Dictionary = state.blockers[blocker_id]
		if typeof(blocker_state.get("active", null)) != TYPE_BOOL or typeof(blocker_state.get("counter_remaining", null)) != TYPE_INT:
			return "blocker"
		var blocker_counter := int(blocker_state["counter_remaining"])
		var init_blocker_counter := int(expected_blockers[blocker_id])
		if init_blocker_counter < 0:
			if blocker_counter != -1:
				return "blocker"
		elif blocker_counter < 0 or blocker_counter > init_blocker_counter:
			return "blocker"
		if bool(blocker_state["active"]) and blocker_cells.has(blocker_id) and occupied.has(blocker_cells[blocker_id]):
			return "blocker-overlap"
	# Triggers: the fired flags cover exactly the defined triggers, each a boolean.
	var expected_triggers := _expected_triggers(definition)
	if state.trigger_fired.size() != expected_triggers.size():
		return "triggers"
	for trigger_id in expected_triggers.keys():
		if not state.trigger_fired.has(trigger_id) or typeof(state.trigger_fired[trigger_id]) != TYPE_BOOL:
			return "trigger"
	# Cumulative exit counters: color keys only, each within [0, pieces of that
	# color] (required and optional pieces both can exit).
	var color_caps := _color_exit_caps(definition)
	for key in state.event_counters.keys():
		var counter_key := str(key)
		if typeof(state.event_counters[key]) != TYPE_INT:
			return "counters"
		var counter_value := int(state.event_counters[key])
		if not color_caps.has(counter_key):
			return "counters"
		if counter_value < 0 or counter_value > int(color_caps[counter_key]):
			return "counters"
	return ""

static func _expected_gates(definition: Dictionary) -> Dictionary:
	var expected := {}
	for gate in definition.get("gates", []):
		if typeof(gate) != TYPE_DICTIONARY:
			continue
		var remaining := -1
		if gate.get("counter", null) is Dictionary:
			var rem: Variant = LevelValidator.as_whole_int(gate["counter"].get("remaining", null))
			if rem != null and int(rem) >= 0:
				remaining = int(rem)
		expected[str(gate.get("id", ""))] = {
			"mode": "LOCKED" if str(gate.get("initial_state", "open")) == "locked" else "OPEN",
			"counter_remaining": remaining,
		}
	return expected

static func _expected_blockers(definition: Dictionary) -> Dictionary:
	var expected := {}
	for blocker in definition.get("blockers", []):
		if typeof(blocker) != TYPE_DICTIONARY:
			continue
		var remaining := -1
		if blocker.has("counter_remaining"):
			var rem: Variant = LevelValidator.as_whole_int(blocker["counter_remaining"])
			if rem != null and int(rem) >= 0:
				remaining = int(rem)
		expected[str(blocker.get("id", ""))] = remaining
	return expected

static func _expected_triggers(definition: Dictionary) -> Dictionary:
	var expected := {}
	for trigger in definition.get("triggers", []):
		if typeof(trigger) == TYPE_DICTIONARY:
			expected[str(trigger.get("id", ""))] = true
	return expected

## Blocker id -> its single occupied cell, for integrity overlap checks.
static func _blocker_cells(definition: Dictionary) -> Dictionary:
	var cells := {}
	for blocker in definition.get("blockers", []):
		if typeof(blocker) != TYPE_DICTIONARY:
			continue
		var cell = _pair(blocker.get("cell", null))
		if cell != null:
			cells[str(blocker.get("id", ""))] = cell
	return cells

## Color -> number of pieces of that color (required and optional). This is the
## upper bound for a cumulative exit counter of that color.
static func _color_exit_caps(definition: Dictionary) -> Dictionary:
	var caps := {}
	for piece in definition.get("pieces", []):
		if typeof(piece) != TYPE_DICTIONARY:
			continue
		var color := str(piece.get("counter_color", piece.get("color", "")))
		caps[color] = int(caps.get(color, 0)) + 1
	for sp in definition.get("spawners", []):
		if typeof(sp) == TYPE_DICTIONARY:
			for qp in sp.get("queue", []):
				if typeof(qp) == TYPE_DICTIONARY:
					var color := str(qp.get("counter_color", qp.get("color", "")))
					caps[color] = int(caps.get(color, 0)) + 1
	for ch in definition.get("chambers", []):
		if typeof(ch) == TYPE_DICTIONARY:
			for cp in ch.get("pieces", []):
				if typeof(cp) == TYPE_DICTIONARY:
					var color := str(cp.get("counter_color", cp.get("color", "")))
					caps[color] = int(caps.get(color, 0)) + 1
	return caps

static func _unsupported_reason(definition: Dictionary) -> String:
	if _uses_unimplemented_mechanics(definition):
		return "Triggers, locked gates, counters, blockers, or hidden pieces are parsed only. Runtime execution is not available."
	return ""

## M1.1 implements locked/conditional gates, counters, triggers, blockers and hidden
## pieces. Only rotation and a real-time timer stay out of scope and fail-closed.
static func _uses_unimplemented_mechanics(definition: Dictionary) -> bool:
	var rules = definition.get("rules", {})
	if rules is Dictionary and (bool(rules.get("rotation", false)) or rules.get("timer_seconds", null) != null):
		return true
	return false

static func _action_sort_key(action: PuzzleAction, state: PuzzleState, definition: Dictionary) -> String:
	var origin: Vector2i = state.pieces[action.piece_id]["pos"]
	var direction := action.direction
	var distance := absi(action.landing.x - origin.x) + absi(action.landing.y - origin.y)
	if action.kind == PuzzleAction.EXIT and direction == "":
		var gate := _gate_by_id(definition, action.gate_id)
		direction = _dir_for_side(str(gate.get("side", "")))
	var rank := "0" if action.kind == PuzzleAction.MOVE else "1"
	return "%s|%s|%04d|%s|%s" % [action.piece_id, direction, distance, rank, action.gate_id]

static func _gate_by_id(definition: Dictionary, gate_id: String) -> Dictionary:
	for gate in definition.get("gates", []):
		if typeof(gate) == TYPE_DICTIONARY and str(gate.get("id", "")) == gate_id:
			return gate
	return {}

static func _bounds(definition: Dictionary) -> Vector2i:
	var board: Dictionary = definition.get("board", {})
	return Vector2i(int(board.get("cols", 0)), int(board.get("rows", 0)))

static func _pair(value) -> Variant:
	if typeof(value) != TYPE_ARRAY or value.size() != 2:
		return null
	var x: Variant = LevelValidator.as_whole_int(value[0])
	var y: Variant = LevelValidator.as_whole_int(value[1])
	if x == null or y == null:
		return null
	return Vector2i(int(x), int(y))

static func _dir_vec(dir: String) -> Vector2i:
	match dir:
		"left":
			return Vector2i(-1, 0)
		"right":
			return Vector2i(1, 0)
		"up":
			return Vector2i(0, -1)
		"down":
			return Vector2i(0, 1)
	return Vector2i.ZERO

static func _dir_for_side(side: String) -> String:
	match side:
		"left":
			return "left"
		"right":
			return "right"
		"top":
			return "up"
		"bottom":
			return "down"
	return ""

static func _side_for_dir(dir: String) -> String:
	match dir:
		"left":
			return "left"
		"right":
			return "right"
		"up":
			return "top"
		"down":
			return "bottom"
	return ""

static func _reject(code: String, message: String) -> Dictionary:
	return {
		"ok": false,
		"next_state": null,
		"events": [],
		"error": {"code": code, "message": message},
	}
