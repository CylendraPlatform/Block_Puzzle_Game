class_name GateLook
extends RefCounted
## What each gate and hidden piece shows the player (R2, decision D8). Every value is derived
## from the level definition and one PuzzleState with the engine's own rules (GateRules,
## Conditions); nothing here keeps state of its own, so the picture can only be as true as the
## state it is given. BoardSkin and BoardViewV2 draw from it; tests compare it with the engine.

## One gate as the player should see it in `state`:
##   colours      - colours the gate accepts now (the current phase of a colour-switching gate)
##   glyphs       - the colour-blind symbol for each of those colours, same order
##   switching    - true for a colour-switching gate
##   next_colour  - colour after the next committed move (switching only, else "")
##   next_glyph   - its symbol
##   locked       - true while the engine has the gate LOCKED
##   remaining    - live counter value, -1 when the gate has no counter
##   mechanism    - how a locked gate opens: "counter", "unlock_when", "trigger" or ""
##   join         - "all" or "any" for the requirement list
##   requirements - flat list of condition leaves (see `_leaf`), each with `met`
##   sequence     - the condition as the cue row reads it, left to right: {t "leaf", index} (into
##                  requirements), {t "join", join "all"/"any"} between siblings, and {t "open"} /
##                  {t "close"} around each nested group, so a nested condition is never flattened
##   text         - one English sentence for the player ("" when nothing needs explaining)
static func describe(definition: Dictionary, gate: Dictionary, state: PuzzleState) -> Dictionary:
	var gid := str(gate.get("id", ""))
	var gstate: Dictionary = state.gates.get(gid, {})
	var switching := GateRules.is_color_switching(gate)
	var colours: Array[String] = []
	if switching:
		colours.append(GateRules.scheduled_color(gate, int(gstate.get("phase", 0))))
	else:
		for c in gate.get("accept", []):
			colours.append(str(c))
	var glyphs: Array[String] = []
	for c in colours:
		glyphs.append(ThemeTokens.glyph_for(c))
	var mode := str(gstate.get("mode", "OPEN"))
	var look := {
		"id": gid, "colours": colours, "glyphs": glyphs, "switching": switching,
		"next_colour": "", "next_glyph": "",
		"mode": mode,
		"locked": mode == "LOCKED",
		"remaining": int(gstate.get("counter_remaining", -1)),
		"mechanism": "", "join": "", "requirements": [], "sequence": [], "text": "",
	}
	if switching:
		# phase == move_number % period (engine integrity check), so the next move's colour is
		# one phase on.
		look["next_colour"] = GateRules.scheduled_color(gate, int(gstate.get("phase", 0)) + 1)
		look["next_glyph"] = ThemeTokens.glyph_for(look["next_colour"])
	var markers := piece_markers(definition)
	var kind := GateRules.classify(gate)
	var sources: Array = []   # condition nodes whose firing affects this gate
	if kind == GateRules.UNLOCK_WHEN:
		look["mechanism"] = "unlock_when"
		sources.append(gate["unlock_when"])
		var node: Dictionary = gate["unlock_when"]
		look["join"] = "all" if node.has("all") else ("any" if node.has("any") else "")
	elif kind == GateRules.COUNTER:
		look["mechanism"] = "counter"
		look["join"] = "all"   # each firing trigger counts once
		sources = _trigger_conditions(definition, gid, "decrement_counter")
	elif str(gate.get("initial_state", "open")) == "locked":
		look["mechanism"] = "trigger"
		look["join"] = "any"   # any one unlock_gate trigger opens it
		sources = _trigger_conditions(definition, gid, "unlock_gate")
	var reqs: Array = []
	for node in sources:
		_leaves(definition, node, state, markers, reqs)
	look["requirements"] = reqs
	var root: Variant = null
	if sources.size() == 1:
		root = sources[0]
	elif sources.size() > 1:
		root = {str(look["join"]): sources}
	var seq: Array = []
	# A counter's sources each count once: they are listed side by side with no join between.
	_sequence(root, true, str(look["mechanism"]) == "counter", seq, [0])
	look["sequence"] = seq
	look["text"] = _gate_text(definition, gate, look, sources, state, markers)
	return look

## One readable line per gate or hidden piece that needs explaining in `state`: locked gates,
## colour-switching gates and unrevealed hidden pieces. Open static gates say nothing.
static func notes(definition: Dictionary, state: PuzzleState) -> PackedStringArray:
	var out := PackedStringArray()
	for gate in definition.get("gates", []):
		if typeof(gate) != TYPE_DICTIONARY:
			continue
		var text := str(describe(definition, gate, state)["text"])
		if text != "":
			out.append(text)
	var markers := piece_markers(definition)
	var hidden_color_groups := {}
	var hidden_color_order: Array = []
	for piece in definition.get("pieces", []):
		if typeof(piece) != TYPE_DICTIONARY:
			continue
		var rev := str(piece.get("reveal", "visible"))
		if rev != "hidden" and rev != "hidden_color":
			continue
		var pid := str(piece.get("id", ""))
		if not state.pieces.has(pid) or bool(state.pieces[pid]["revealed"]) or not bool(state.pieces[pid]["active"]):
			continue
		var conds := PackedStringArray()
		for trigger in definition.get("triggers", []):
			if typeof(trigger) != TYPE_DICTIONARY or typeof(trigger.get("effect", null)) != TYPE_DICTIONARY:
				continue
			if str(trigger["effect"].get("type", "")) == "reveal_piece" and str(trigger["effect"].get("piece_id", "")) == pid:
				conds.append(_cond_text(definition, trigger.get("when", {}), state, markers))
		var cond_key := " or ".join(conds)
		if rev == "hidden_color":
			if not hidden_color_groups.has(cond_key):
				hidden_color_groups[cond_key] = 0
				hidden_color_order.append(cond_key)
			hidden_color_groups[cond_key] = int(hidden_color_groups[cond_key]) + 1
		else:
			if conds.is_empty():
				out.append("Hidden block: nothing in this level reveals it.")
			else:
				out.append("Hidden block appears when %s." % cond_key)
	for cond_key in hidden_color_order:
		var count := int(hidden_color_groups[cond_key])
		var subj := "1 hidden-color block reveals" if count == 1 else "%d hidden-color blocks reveal" % count
		if str(cond_key) == "":
			out.append("%s: nothing in this level reveals it." % subj)
		else:
			out.append("%s when %s." % [subj, cond_key])
	for ch in definition.get("chambers", []):
		if typeof(ch) != TYPE_DICTIONARY:
			continue
		var cid := str(ch.get("id", ""))
		if not bool(state.chambers.get(cid, false)):
			var ctext := _cond_text(definition, ch.get("when", {}), state, markers)
			if ctext != "":
				out.append("Sealed chamber opens when %s." % ctext)
	for sp in definition.get("spawners", []):
		if typeof(sp) != TYPE_DICTIONARY:
			continue
		var sid := str(sp.get("id", ""))
		var pos_arr = sp.get("pos", [0, 0])
		var q: Array = sp.get("queue", [])
		var idx := int(state.spawners.get(sid, 0))
		if idx < q.size():
			var nxt: Dictionary = q[idx]
			var rem := q.size() - idx
			out.append("Portal (%d,%d): %s block waiting (%d in queue)." % [int(pos_arr[0]) + 1, int(pos_arr[1]) + 1, str(nxt.get("color", "")), rem])
	return out

## Number shown on each piece a condition names (piece_exited), 1..n in sorted id order, so the
## text can say "red block 2" even when several pieces share a colour.
static func piece_markers(definition: Dictionary) -> Dictionary:
	var named := {}
	for gate in definition.get("gates", []):
		if typeof(gate) == TYPE_DICTIONARY and gate.has("unlock_when"):
			_named_pieces(gate["unlock_when"], named)
	for trigger in definition.get("triggers", []):
		if typeof(trigger) == TYPE_DICTIONARY:
			_named_pieces(trigger.get("when", {}), named)
	var ids: Array = named.keys()
	ids.sort()
	var out := {}
	for i in ids.size():
		out[ids[i]] = i + 1
	return out

## Plain-English gate name: its side, plus the cells it spans when that side has several gates.
static func gate_name(definition: Dictionary, gate: Dictionary) -> String:
	var side := str(gate.get("side", ""))
	var same := 0
	for other in definition.get("gates", []):
		if typeof(other) == TYPE_DICTIONARY and str(other.get("side", "")) == side:
			same += 1
	var name := "%s door" % side.capitalize()
	if same < 2:
		return name
	var axis := "row" if side in ["left", "right"] else "column"
	var lo := int(gate.get("lo", 0)) + 1
	var hi := int(gate.get("hi", lo - 1)) + 1
	return "%s (%s %d)" % [name, axis, lo] if lo == hi else "%s (%ss %d-%d)" % [name, axis, lo, hi]

static func _gate_text(definition: Dictionary, gate: Dictionary, look: Dictionary, sources: Array, state: PuzzleState, markers: Dictionary) -> String:
	var parts := PackedStringArray()
	if bool(look["switching"]):
		parts.append("switches colour every move: now %s (%s), next %s (%s)" % [
			" or ".join(PackedStringArray(look["colours"])), " ".join(PackedStringArray(look["glyphs"])),
			look["next_colour"], look["next_glyph"]])
	if bool(look["locked"]):
		var conds := PackedStringArray()
		for node in sources:
			conds.append(_cond_text(definition, node, state, markers))
		match str(look["mechanism"]):
			"counter":
				var line := "locked until its count reaches 0 (%d left)" % int(look["remaining"])
				if not conds.is_empty():
					line += "; it counts down once when " + "; once when ".join(conds)
				parts.append(line)
			"unlock_when", "trigger":
				parts.append("locked until " + (" or ".join(conds) if not conds.is_empty() else "nothing in this level opens it"))
			_:
				parts.append("locked")
	if parts.is_empty():
		return ""
	return "%s %s." % [gate_name(definition, gate), ", ".join(parts)]

## English for one condition node, using the engine's semantics (Conditions.satisfied).
static func _cond_text(definition: Dictionary, node: Variant, state: PuzzleState, markers: Dictionary) -> String:
	if typeof(node) != TYPE_DICTIONARY:
		return "an unsupported condition holds"
	for join in ["all", "any"]:
		if node.has(join):
			var subs := PackedStringArray()
			for sub in node[join]:
				var text := _cond_text(definition, sub, state, markers)
				var nested: bool = typeof(sub) == TYPE_DICTIONARY and (sub.has("all") or sub.has("any"))
				subs.append("(%s)" % text if nested else text)
			return (" and " if join == "all" else " or ").join(subs)
	var leaf := _leaf(definition, node, state, markers)
	match str(leaf["kind"]):
		"piece":
			return "%s block %d leaves%s" % [leaf["colour"], int(leaf["marker"]), " (done)" if bool(leaf["met"]) else ""]
		"colour":
			var n := int(leaf["count"])
			return "%d %s %s left (%d so far)" % [n, leaf["colour"], "block has" if n == 1 else "blocks have", int(leaf["have"])]
	return "an unsupported condition holds"

## A condition leaf as the player sees it.
static func _leaf(definition: Dictionary, node: Dictionary, state: PuzzleState, markers: Dictionary) -> Dictionary:
	var event := str(node.get("event", node.get("type", "")))
	var met := Conditions.satisfied(node, state)
	if event == "piece_exited":
		var pid := str(node.get("piece_id", ""))
		var colour := _piece_colour(definition, pid)
		return {"kind": "piece", "piece_id": pid, "colour": colour, "glyph": ThemeTokens.glyph_for(colour),
			"marker": int(markers.get(pid, 0)), "count": 1, "have": 1 if met else 0, "met": met}
	if event == "color_exits_at_least":
		var colour := str(node.get("color", ""))
		return {"kind": "colour", "piece_id": "", "colour": colour, "glyph": ThemeTokens.glyph_for(colour),
			"marker": 0, "count": int(node.get("count", 1)), "have": int(state.event_counters.get(colour, 0)), "met": met}
	return {"kind": "unknown", "piece_id": "", "colour": "", "glyph": "", "marker": 0, "count": 0, "have": 0, "met": met}

static func _leaves(definition: Dictionary, node: Variant, state: PuzzleState, markers: Dictionary, out: Array) -> void:
	if typeof(node) != TYPE_DICTIONARY:
		return
	for join in ["all", "any"]:
		if node.has(join):
			for sub in node[join]:
				_leaves(definition, sub, state, markers, out)
			return
	out.append(_leaf(definition, node, state, markers))

## Same traversal order as `_leaves`, so each leaf token's index matches `requirements`.
static func _sequence(node: Variant, top: bool, quiet_top: bool, out: Array, next_leaf: Array) -> void:
	if typeof(node) != TYPE_DICTIONARY:
		return
	for join in ["all", "any"]:
		if node.has(join):
			if not top:
				out.append({"t": "open"})
			var subs: Array = node[join]
			for k in subs.size():
				if k > 0 and not (top and quiet_top):
					out.append({"t": "join", "join": join})
				_sequence(subs[k], false, quiet_top, out, next_leaf)
			if not top:
				out.append({"t": "close"})
			return
	out.append({"t": "leaf", "index": next_leaf[0]})
	next_leaf[0] += 1

static func _trigger_conditions(definition: Dictionary, gate_id: String, effect_type: String) -> Array:
	var triggers: Array = []
	for trigger in definition.get("triggers", []):
		if typeof(trigger) == TYPE_DICTIONARY and typeof(trigger.get("effect", null)) == TYPE_DICTIONARY:
			triggers.append(trigger)
	triggers.sort_custom(func(a, b): return str(a.get("id", "")) < str(b.get("id", "")))
	var out: Array = []
	for trigger in triggers:
		var effect: Dictionary = trigger["effect"]
		if str(effect.get("type", "")) == effect_type and str(effect.get("gate_id", "")) == gate_id:
			out.append(trigger.get("when", {}))
	return out

static func _named_pieces(node: Variant, out: Dictionary) -> void:
	if typeof(node) != TYPE_DICTIONARY:
		return
	for join in ["all", "any"]:
		if node.has(join):
			for sub in node[join]:
				_named_pieces(sub, out)
			return
	if str(node.get("event", node.get("type", ""))) == "piece_exited":
		out[str(node.get("piece_id", ""))] = true

static func _piece_colour(definition: Dictionary, pid: String) -> String:
	for piece in definition.get("pieces", []):
		if typeof(piece) == TYPE_DICTIONARY and str(piece.get("id", "")) == pid:
			return str(piece.get("color", ""))
	return ""
