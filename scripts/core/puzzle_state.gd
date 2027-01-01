class_name PuzzleState
extends RefCounted
## Canonical mutable puzzle facts. Geometry stays on the level definition.
## Timer, wallet, and animation progress are not part of this state.

var schema_version := 2
var level_id := ""
var pieces := {}
var gates := {}
var blockers := {}
var event_counters := {}
var trigger_fired := {}
var spawners := {}
var chambers := {}
var move_number := 0

static func from_definition(definition: Dictionary) -> PuzzleState:
	var state := PuzzleState.new()
	state.schema_version = int(definition.get("schema_version", 2))
	state.level_id = str(definition.get("id", ""))
	for piece in definition.get("pieces", []):
		if typeof(piece) != TYPE_DICTIONARY:
			continue
		var id := str(piece.get("id", ""))
		var pos = piece.get("pos", null)
		if typeof(pos) != TYPE_ARRAY or pos.size() != 2:
			continue
		var px: Variant = LevelValidator.as_whole_int(pos[0])
		var py: Variant = LevelValidator.as_whole_int(pos[1])
		if px == null or py == null:
			continue
		var col := str(piece.get("color", ""))
		state.pieces[id] = {
			"pos": Vector2i(int(px), int(py)),
			"active": true,
			"revealed": str(piece.get("reveal", "visible")) == "visible",
			"color": col,
			"counter_color": str(piece.get("counter_color", col)),
		}
	for gate in definition.get("gates", []):
		if typeof(gate) != TYPE_DICTIONARY:
			continue
		var remaining := -1
		if gate.get("counter", null) is Dictionary:
			var rem: Variant = LevelValidator.as_whole_int(gate["counter"].get("remaining", null))
			if rem != null and int(rem) >= 0:
				remaining = int(rem)
		# A locked gate is open at t=0 only when its counter is already satisfied
		# (remaining == 0). No unlock_when / color_exits condition can hold before any
		# piece has exited, so a counter of zero is the only start-satisfiable case.
		var mode := "OPEN"
		if str(gate.get("initial_state", "open")) == "locked":
			mode = "OPEN" if (gate.has("counter") and remaining == 0) else "LOCKED"
		var gate_entry := {
			"mode": mode,
			"counter_remaining": remaining,
		}
		if gate.has("color_schedule"):
			gate_entry["phase"] = 0
		state.gates[str(gate.get("id", ""))] = gate_entry
	for blocker in definition.get("blockers", []):
		if typeof(blocker) != TYPE_DICTIONARY:
			continue
		var blocker_remaining := -1
		if blocker.has("counter_remaining"):
			var rem: Variant = LevelValidator.as_whole_int(blocker["counter_remaining"])
			if rem != null and int(rem) >= 0:
				blocker_remaining = int(rem)
		state.blockers[str(blocker.get("id", ""))] = {
			"active": true,
			"counter_remaining": blocker_remaining,
		}
	for trigger in definition.get("triggers", []):
		if typeof(trigger) == TYPE_DICTIONARY:
			state.trigger_fired[str(trigger.get("id", ""))] = false
	var occupied := {}
	var board: Dictionary = definition.get("board", {})
	for w in board.get("walls", []) + board.get("voids", []):
		if typeof(w) == TYPE_ARRAY and (w as Array).size() == 2:
			occupied[Vector2i(int(w[0]), int(w[1]))] = true
	for pid in state.pieces.keys():
		if bool(state.pieces[pid]["active"]):
			var pdef := _find_piece(definition, pid)
			var porig: Vector2i = state.pieces[pid]["pos"]
			for c in pdef.get("cells", []):
				occupied[porig + Vector2i(int(c[0]), int(c[1]))] = true
	for blocker in definition.get("blockers", []):
		if typeof(blocker) == TYPE_DICTIONARY:
			var bc = blocker.get("cell", null)
			if typeof(bc) == TYPE_ARRAY and (bc as Array).size() == 2:
				occupied[Vector2i(int(bc[0]), int(bc[1]))] = true
	for ch in definition.get("chambers", []):
		if typeof(ch) != TYPE_DICTIONARY:
			continue
		var ch_id := str(ch.get("id", ""))
		state.chambers[ch_id] = false
		for cc in ch.get("cells", []):
			if typeof(cc) == TYPE_ARRAY and (cc as Array).size() == 2:
				occupied[Vector2i(int(cc[0]), int(cc[1]))] = true
		for cp in ch.get("pieces", []):
			if typeof(cp) != TYPE_DICTIONARY:
				continue
			var cpos = cp.get("pos", null)
			if typeof(cpos) != TYPE_ARRAY or (cpos as Array).size() != 2:
				continue
			var ccol := str(cp.get("color", ""))
			state.pieces[str(cp.get("id", ""))] = {
				"pos": Vector2i(int(cpos[0]), int(cpos[1])),
				"active": false,
				"revealed": false,
				"color": ccol,
				"counter_color": str(cp.get("counter_color", ccol)),
			}
	for sp in definition.get("spawners", []):
		if typeof(sp) != TYPE_DICTIONARY:
			continue
		var sp_id := str(sp.get("id", ""))
		var sp_pos_arr = sp.get("pos", [0, 0])
		var sp_pos := Vector2i(int(sp_pos_arr[0]), int(sp_pos_arr[1]))
		var q: Array = sp.get("queue", [])
		for qp in q:
			if typeof(qp) != TYPE_DICTIONARY:
				continue
			var qcol := str(qp.get("color", ""))
			state.pieces[str(qp.get("id", ""))] = {
				"pos": sp_pos,
				"active": false,
				"revealed": str(qp.get("reveal", "visible")) == "visible",
				"color": qcol,
				"counter_color": str(qp.get("counter_color", qcol)),
			}
		var next_idx := 0
		if not q.is_empty():
			var first_q: Dictionary = q[0]
			var clear := true
			for c in first_q.get("cells", []):
				if occupied.has(sp_pos + Vector2i(int(c[0]), int(c[1]))):
					clear = false
					break
			if clear:
				var fid := str(first_q.get("id", ""))
				state.pieces[fid]["active"] = true
				for c in first_q.get("cells", []):
					occupied[sp_pos + Vector2i(int(c[0]), int(c[1]))] = true
				next_idx = 1
		state.spawners[sp_id] = next_idx
	return state

static func _find_piece(definition: Dictionary, pid: String) -> Dictionary:
	for p in definition.get("pieces", []):
		if typeof(p) == TYPE_DICTIONARY and str(p.get("id", "")) == pid:
			return p
	return {}

func duplicate() -> PuzzleState:
	var copy := PuzzleState.new()
	copy.schema_version = schema_version
	copy.level_id = level_id
	copy.move_number = move_number
	for id in pieces.keys():
		var piece: Dictionary = pieces[id]
		var copy_piece := {
			"pos": piece["pos"],
			"active": bool(piece["active"]),
			"revealed": bool(piece["revealed"]),
		}
		if piece.has("color"):
			copy_piece["color"] = str(piece["color"])
		if piece.has("counter_color"):
			copy_piece["counter_color"] = str(piece["counter_color"])
		copy.pieces[id] = copy_piece
	for id in gates.keys():
		var gate: Dictionary = gates[id]
		copy.gates[id] = {
			"mode": str(gate["mode"]),
			"counter_remaining": int(gate["counter_remaining"]),
		}
		if gate.has("phase"):
			copy.gates[id]["phase"] = int(gate["phase"])
	for id in blockers.keys():
		var blocker: Dictionary = blockers[id]
		copy.blockers[id] = {
			"active": bool(blocker["active"]),
			"counter_remaining": int(blocker["counter_remaining"]),
		}
	for id in event_counters.keys():
		copy.event_counters[id] = int(event_counters[id])
	for id in trigger_fired.keys():
		copy.trigger_fired[id] = bool(trigger_fired[id])
	for id in spawners.keys():
		copy.spawners[id] = int(spawners[id])
	for id in chambers.keys():
		copy.chambers[id] = bool(chambers[id])
	return copy

func canonical_text() -> String:
	return "\n".join(_lines(true))

## Same gameplay facts as the snapshot hash, without the cumulative move count.
## BFS uses this so a reversible board cannot be searched forever.
func search_key() -> String:
	return "\n".join(_lines(false))

func _lines(include_move: bool) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("schema=%d" % schema_version)
	lines.append("level=%s" % level_id)
	if include_move:
		lines.append("move=%d" % move_number)
	for id in _sorted(pieces):
		var piece: Dictionary = pieces[id]
		var pos: Vector2i = piece["pos"]
		lines.append("piece %s active=%d pos=%d,%d revealed=%d" % [id, int(bool(piece["active"])), pos.x, pos.y, int(bool(piece["revealed"]))])
	for id in _sorted(gates):
		var gate: Dictionary = gates[id]
		var counter := int(gate["counter_remaining"])
		var counter_text := "none" if counter < 0 else str(counter)
		var phase_text := " phase=%d" % int(gate["phase"]) if gate.has("phase") else ""
		lines.append("gate %s mode=%s counter=%s%s" % [id, str(gate["mode"]), counter_text, phase_text])
	for id in _sorted(blockers):
		var blocker: Dictionary = blockers[id]
		lines.append("blocker %s active=%d counter=%d" % [id, int(bool(blocker["active"])), int(blocker["counter_remaining"])])
	for id in _sorted(event_counters):
		lines.append("counter %s %d" % [id, int(event_counters[id])])
	for id in _sorted(trigger_fired):
		lines.append("trigger %s %d" % [id, int(bool(trigger_fired[id]))])
	for id in _sorted(spawners):
		lines.append("spawner %s next=%d" % [id, int(spawners[id])])
	for id in _sorted(chambers):
		lines.append("chamber %s open=%d" % [id, int(bool(chambers[id]))])
	return lines

func canonical_hash() -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(canonical_text().to_utf8_buffer())
	return ctx.finish().hex_encode()

static func _sorted(source: Dictionary) -> Array:
	var keys: Array = source.keys()
	keys.sort()
	return keys
