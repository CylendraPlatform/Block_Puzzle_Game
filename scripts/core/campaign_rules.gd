class_name CampaignRules
extends RefCounted
## Content rules for newly authored commercial-campaign levels (QG-LEVEL), checked on top of a
## clean LevelValidator result. LevelValidator keeps accepting every historical file unchanged;
## these rules only refuse what new campaign content must not use. Run in CI by
## test/proto_gates_check.gd for the campaign design folders.
##
## Diagnostics use the validator's shape {code, path, message}:
##   HIDDEN_WITHOUT_REVEAL   (R2 M-05) a hidden piece no usable reveal_piece trigger can reveal
##   DEPRECATED_FIELD        (R2 M-06, OI-5) blocker counter_remaining: validated and stored by
##                           the engine but never decremented, so it is deprecated and
##                           unsupported for new campaign content

static func check(definition: Dictionary) -> Array:
	var diags: Array = []
	_hidden_pieces(definition, diags)
	_deprecated_blocker_counter(definition, diags)
	return diags

## True when some reveal_piece trigger for `piece_id` has a condition that can hold in play:
## a hidden piece cannot move until revealed (PuzzleEngine), so its own exit can never be the
## reason it appears, and a colour count cannot need more pieces of that colour than the level
## has besides it. Deeper chains (a reveal that waits on another unrevealable piece) are caught
## by the solver confirmation below.
## `chain` holds hidden pieces already waiting on this reveal, so a cycle (A revealed when B
## leaves, B revealed when A leaves) counts as impossible.
static func usable_reveal(definition: Dictionary, piece_id: String, chain: Array = []) -> bool:
	var waiting := chain + [piece_id]
	for trigger in definition.get("triggers", []):
		if typeof(trigger) != TYPE_DICTIONARY or typeof(trigger.get("effect", null)) != TYPE_DICTIONARY:
			continue
		var effect: Dictionary = trigger["effect"]
		if str(effect.get("type", "")) == "reveal_piece" and str(effect.get("piece_id", "")) == piece_id:
			if _possible(definition, trigger.get("when", {}), waiting):
				return true
	return false

## Solver compatibility: solve the level and replay the witness. Returns the solver status and
## which hidden pieces the shortest solution reveals. A required hidden piece is always revealed
## by a winning line (it has to leave), so an unrevealed required piece means no solution.
static func solver_reveals(definition: Dictionary, max_states: int = 500000) -> Dictionary:
	var start := PuzzleState.from_definition(definition)
	var solved := SolverV2.solve(definition, start, max_states)
	var out := {"status": str(solved["status"]), "revealed": [], "unrevealed": []}
	var state := start
	if str(solved["status"]) == PuzzleEngine.SOLVED:
		for action in solved["witness"]:
			var applied := PuzzleEngine.transition(state, action, definition)
			if not bool(applied["ok"]):
				out["status"] = "REPLAY_FAILED"
				return out
			state = applied["next_state"]
	for piece in definition.get("pieces", []):
		if typeof(piece) != TYPE_DICTIONARY or not (str(piece.get("reveal", "visible")) in ["hidden", "hidden_color"]):
			continue
		var pid := str(piece.get("id", ""))
		var shown := state.pieces.has(pid) and bool(state.pieces[pid]["revealed"])
		out["revealed" if shown else "unrevealed"].append(pid)
	return out

static func _hidden_pieces(definition: Dictionary, diags: Array) -> void:
	var pieces: Array = []
	for p in definition.get("pieces", []):
		pieces.append(p)
	for sp in definition.get("spawners", []):
		if typeof(sp) == TYPE_DICTIONARY:
			for qp in sp.get("queue", []):
				pieces.append(qp)
	if pieces.is_empty():
		return
	for i in pieces.size():
		var piece = pieces[i]
		if typeof(piece) != TYPE_DICTIONARY or not (str(piece.get("reveal", "visible")) in ["hidden", "hidden_color"]):
			continue
		var pid := str(piece.get("id", ""))
		if not usable_reveal(definition, pid):
			diags.append({"code": "HIDDEN_WITHOUT_REVEAL", "path": "pieces[%d]" % i,
				"message": "Hidden piece '%s' has no reveal_piece trigger whose condition can hold." % pid})

static func _deprecated_blocker_counter(definition: Dictionary, diags: Array) -> void:
	var blockers = definition.get("blockers", [])
	if typeof(blockers) != TYPE_ARRAY:
		return
	for i in blockers.size():
		if typeof(blockers[i]) == TYPE_DICTIONARY and blockers[i].has("counter_remaining"):
			diags.append({"code": "DEPRECATED_FIELD", "path": "blockers[%d].counter_remaining" % i,
				"message": "Blocker counter_remaining is deprecated and unsupported for new campaign content (it is never decremented)."})

## Whether `node` can be satisfied while the pieces in `waiting` have not exited. A piece can only
## exit if it is visible or itself has a usable reveal.
static func _possible(definition: Dictionary, node: Variant, waiting: Array) -> bool:
	if typeof(node) != TYPE_DICTIONARY:
		return false
	if node.has("all"):
		for sub in node["all"]:
			if not _possible(definition, sub, waiting):
				return false
		return not (node["all"] as Array).is_empty()
	if node.has("any"):
		for sub in node["any"]:
			if _possible(definition, sub, waiting):
				return true
		return false
	var event := str(node.get("event", node.get("type", "")))
	if event == "piece_exited":
		var pid := str(node.get("piece_id", ""))
		return _can_exit(definition, _piece(definition, pid), waiting)
	if event == "color_exits_at_least":
		var colour := str(node.get("color", ""))
		var others := 0
		for piece in definition.get("pieces", []):
			if typeof(piece) == TYPE_DICTIONARY and str(piece.get("color", "")) == colour and _can_exit(definition, piece, waiting):
				others += 1
		for sp in definition.get("spawners", []):
			if typeof(sp) == TYPE_DICTIONARY:
				for qp in sp.get("queue", []):
					if typeof(qp) == TYPE_DICTIONARY and str(qp.get("color", "")) == colour and _can_exit(definition, qp, waiting):
						others += 1
		return others >= int(node.get("count", 1))
	return false

static func _can_exit(definition: Dictionary, piece: Dictionary, waiting: Array) -> bool:
	if piece.is_empty() or str(piece.get("id", "")) in waiting:
		return false
	return not (str(piece.get("reveal", "visible")) in ["hidden", "hidden_color"]) or usable_reveal(definition, str(piece["id"]), waiting)

static func _piece(definition: Dictionary, pid: String) -> Dictionary:
	for piece in definition.get("pieces", []):
		if typeof(piece) == TYPE_DICTIONARY and str(piece.get("id", "")) == pid:
			return piece
	for sp in definition.get("spawners", []):
		if typeof(sp) == TYPE_DICTIONARY:
			for qp in sp.get("queue", []):
				if typeof(qp) == TYPE_DICTIONARY and str(qp.get("id", "")) == pid:
					return qp
	return {}
