extends SceneTree
## R2 state-true rendering (03 M-01..M-05, M-06 restriction, M-08; decision D8).
## The Carved Pearl board (BoardViewV2 + BoardSkin) is driven through PuzzleSessionV2 the way
## GameScreen drives it (commit -> show_state -> begin_transition; Undo and Restart ->
## reconcile -> show_state). After every step the drawn plan (skin.door_plan: the door look the
## doors layer replays; view.cue_plan: the cues layer; view.gate_notes: the text under the
## board) is compared with the engine's own state and rules, never with the view's own copy.
##   godot --headless --path . --script res://test/test_r2_state_rendering.gd
## Exit code = failures. Every section ends with a sentinel and the total check count is
## fixed, so a section that stops early (error, early return) fails the run.

const SECTIONS := ["_colour_switch", "_colour_switch_presentation_order", "_locked_counter", "_unlock_when",
	"_trigger_unlock", "_hidden_and_reveal_rules", "_blocker_counter_deprecation", "_accessibility",
	"_counter_chip_visibility", "_transition_coherence", "_cue_layout", "_unskinned_and_classic_untouched",
	"_door_looks_cover_all_levels"]
const EXPECTED_CHECKS := 501   # fixed from the first complete run; never lowered to pass (421 before R2-V01)
const VIEW := Vector2(392, 700)

var _checks := 0
var _fails := 0
var _ended := ""

func _ok(c: bool, m: String) -> void:
	_checks += 1
	if not c:
		_fails += 1
		print("  FAIL  ", m)
	else:
		print("  PASS  ", m)

func _end(name: String) -> void:
	_ended = name

func _initialize() -> void:
	print("== test_r2_state_rendering ==")
	for name in SECTIONS:
		_ended = ""
		print("-- ", name)
		call(name)
		_ok(_ended == name, "section %s ran to its end" % name)
	_ok(_checks == EXPECTED_CHECKS, "every expected check ran (%d of %d, plus this one)" % [_checks, EXPECTED_CHECKS])
	print("== done: %d check(s), %d failure(s) ==" % [_checks, _fails])
	quit(_fails)

# ------------------------------------------------------------------------------ helpers

func _read(path: String) -> Dictionary:
	var loaded := LevelLoader.load_definition(JSON.parse_string(FileAccess.get_file_as_string(path)))
	assert(bool(loaded["ok"]), "level loads: " + path)
	return loaded["definition"]

## A Carved Pearl board in the tree, laid out like the GameScreen board.
func _board(defn: Dictionary, size := VIEW) -> BoardViewV2:
	var view := BoardViewV2.new()
	view.set_skin(BoardSkin.new(ThemeRegistry.resolve(ThemeRegistry.DEFAULT)))
	root.add_child(view)
	view.size = size
	view.show_state(defn, PuzzleState.from_definition(defn))
	view._layout()
	return view

## GameScreen._on_commit, then the presentation queue drained (fast_forward).
func _commit(view: BoardViewV2, session: PuzzleSessionV2, action: PuzzleAction, drain := true) -> Dictionary:
	var previous := session.state
	var applied := session.commit(action)
	assert(bool(applied["ok"]), "commit ok")
	var leaving := action.kind == PuzzleAction.EXIT
	view.show_state(session.definition, session.state, leaving)
	view.begin_transition(previous, applied.get("events", []), leaving)
	if drain:
		view.fast_forward()
	return applied

## GameScreen._on_undo.
func _undo(view: BoardViewV2, session: PuzzleSessionV2) -> void:
	view.reconcile()
	assert(session.undo(), "undo ok")
	view.show_state(session.definition, session.state)

## GameScreen._start (Restart rebuilds the session from the definition).
func _restart(view: BoardViewV2, session: PuzzleSessionV2) -> void:
	session.restart()
	view.reconcile()
	view.show_state(session.definition, session.state)

func _exit_action(defn: Dictionary, state: PuzzleState, piece_id: String) -> PuzzleAction:
	for a in PuzzleEngine.legal_actions(defn, state, piece_id):
		if (a as PuzzleAction).kind == PuzzleAction.EXIT:
			return a
	return null

func _move_action(defn: Dictionary, state: PuzzleState, piece_id: String, landing: Vector2i) -> PuzzleAction:
	for a in PuzzleEngine.legal_actions(defn, state, piece_id):
		if (a as PuzzleAction).kind == PuzzleAction.MOVE and (a as PuzzleAction).landing == landing:
			return a
	return null

func _items(view: BoardViewV2, kind: String, gate := "") -> Array:
	var out: Array = []
	for item in view.cue_plan():
		if str(item["kind"]) == kind and (gate == "" or str(item.get("gate", "")) == gate):
			out.append(item)
	return out

## A door's chip row as text, in draw order: requirement chips as "<colour> <label>", joins and
## brackets as their text.
func _row(view: BoardViewV2, gate: String) -> Array:
	var out: Array = []
	for item in view.cue_plan():
		if str(item.get("gate", "")) != gate:
			continue
		match str(item["kind"]):
			"req":
				out.append("%s %s" % [item["colour"], item["label"]])
			"join", "group":
				out.append(str(item["text"]))
	return out

## The chips of a door's row sit in sequence order along the row (x for a top or bottom door,
## y for a side door), whichever side of the opening the row is on.
func _reads_in_order(view: BoardViewV2, gate: String, horizontal: bool) -> bool:
	var last := -INF
	var count := 0
	for item in view.cue_plan():
		if str(item.get("gate", "")) != gate or str(item["kind"]) in ["lock", "marker"]:
			continue
		var at: float = item["pos"].x if horizontal else item["pos"].y
		if at <= last:
			return false
		last = at
		count += 1
	return count > 1

func _gate(defn: Dictionary, gid: String) -> Dictionary:
	for g in defn["gates"]:
		if str(g["id"]) == gid:
			return g
	return {}

## The ops of the door look planned for `gid` contain a polygon filled with the door tint (the
## threshold strip) and, per accepted colour, a polygon with that colour's symbol outline.
func _door_ops_show(view: BoardViewV2, gid: String, colours: Array, locked: bool) -> bool:
	var skin := view.skin
	var ops := skin.door_ops(skin.gate_index(gid), colours, locked)
	var tint := skin.door_colour(colours, locked)
	var has_tint := false
	for op in ops:
		if int(op["t"]) == 0 and (op["c"] as PackedColorArray).size() == 1 and (op["c"][0] as Color).is_equal_approx(tint):
			has_tint = true
	var glyphs_ok := true
	for colour in colours:
		var want := BoardSkin.glyph(ThemeTokens.glyph_for(str(colour)), Vector2.ZERO, 10.0).size()
		var found := false
		for op in ops:
			var cols: PackedColorArray = op.get("c", PackedColorArray())
			if int(op["t"]) == 0 and (op["p"] as PackedVector2Array).size() == want and cols.size() == 1 and is_equal_approx(cols[0].a, 0.85):
				found = true
		glyphs_ok = glyphs_ok and found
	return has_tint and glyphs_ok

## Locked looks draw the bar (wall colour) and no chevron; open looks the chevron and no bar.
func _door_has_bar(view: BoardViewV2, gid: String, colours: Array, locked: bool) -> bool:
	for op in view.skin.door_ops(view.skin.gate_index(gid), colours, locked):
		if int(op["t"]) == 0 and (op["c"] as PackedColorArray).size() == 1 and (op["c"][0] as Color).is_equal_approx(view.skin.tokens.wall):
			return true
	return false

func _door_has_chevron(view: BoardViewV2, gid: String, colours: Array, locked: bool) -> bool:
	var chevron := Color(view.skin.door_colour(colours, locked).lerp(Color.WHITE, 0.65), 0.95)
	for op in view.skin.door_ops(view.skin.gate_index(gid), colours, locked):
		if int(op["t"]) == 0 and (op["p"] as PackedVector2Array).size() == 3 and (op["c"][0] as Color).is_equal_approx(chevron):
			return true
	return false

# ------------------------------------------------------------------------------ M-01

## Colour-switching gate (adv-003): the door look, the engine's acceptance, the next-colour chip
## and the text agree with PuzzleState at every phase, after each move, Undo and Restart.
func _colour_switch() -> void:
	var defn := _read("res://levels_v2/benchmark_advanced/adv_003.json")
	var schedule: Array = _gate(defn, "g")["color_schedule"]
	var view := _board(defn)
	var session := PuzzleSessionV2.open(defn)
	view.show_state(defn, session.state)
	var seen := {}
	var check := func(tag: String) -> void:
		var s: PuzzleState = session.state
		var phase := int(s.gates["g"]["phase"])
		var want := str(schedule[s.move_number % schedule.size()])
		var want_next := str(schedule[(s.move_number + 1) % schedule.size()])
		var plan: Dictionary = view.door_plan()["g"]
		seen[want] = true
		_ok(phase == s.move_number % schedule.size(), "%s: engine phase %d follows move %d" % [tag, phase, s.move_number])
		_ok(plan["colours"] == [want] and not bool(plan["locked"]), "%s: door look is %s (plan %s)" % [tag, want, plan["colours"]])
		# The engine's own acceptance at the gate cell: only the drawn colour may leave.
		for colour in ["red", "blue", "green"]:
			var accepts := not PuzzleEngine._matching_gates(defn, s, colour, "right", Vector2i(3, 0), [Vector2i.ZERO]).is_empty()
			_ok(accepts == (colour == want), "%s: engine %s %s, door drawn %s" % [tag, "accepts" if accepts else "refuses", colour, want])
		_ok(_door_ops_show(view, "g", [want], false), "%s: the replayed door ops carry the %s tint and the %s symbol" % [tag, want, ThemeTokens.glyph_for(want)])
		var nexts := _items(view, "next", "g")
		_ok(nexts.size() == 1 and str(nexts[0]["colour"]) == want_next and str(nexts[0]["glyph"]) == ThemeTokens.glyph_for(want_next), "%s: next chip shows %s %s" % [tag, want_next, ThemeTokens.glyph_for(want_next)])
		var note := "\n".join(view.gate_notes())
		_ok(note.contains("now %s (%s)" % [want, ThemeTokens.glyph_for(want)]) and note.contains("next %s (%s)" % [want_next, ThemeTokens.glyph_for(want_next)]), "%s: text says now %s, next %s (%s)" % [tag, want, want_next, note])
	check.call("start")
	# Every phase twice over by moving red back and forth (no exits), then Undo each move.
	var moves := 0
	for k in 6:
		var action := _move_action(defn, session.state, "red", Vector2i(3, 0) if k % 2 == 0 else Vector2i(2, 0))
		_ok(action != null, "move %d of red is legal" % (k + 1))
		if action == null:
			break
		_commit(view, session, action)
		moves += 1
		check.call("after move %d" % moves)
	_ok(seen.size() == 3, "all three scheduled colours were drawn (%s)" % [seen.keys()])
	for k in moves:
		_undo(view, session)
		check.call("after undo %d" % (k + 1))
	_commit(view, session, _move_action(defn, session.state, "red", Vector2i(3, 0)))
	_commit(view, session, _move_action(defn, session.state, "red", Vector2i(2, 0)))
	_restart(view, session)
	check.call("after restart")
	# The forced order (red, blue, green leave on phases 0, 1, 2): each exit is offered only in
	# its own phase, and the board follows it to the win.
	for pid in ["red", "blue", "green"]:
		var exit := _exit_action(defn, session.state, pid)
		_ok(exit != null, "%s can leave in phase %d" % [pid, int(session.state.gates["g"]["phase"])])
		if exit == null:
			break
		_commit(view, session, exit)
		if not session.is_won():
			check.call("after %s left" % pid)
	_ok(session.is_won(), "the schedule's forced order wins")
	view.queue_free()
	_end("_colour_switch")

## The picture never runs ahead: mid-transition the door still shows the previous phase, and it
## changes once the move step has played (presentation queue, M1.2 R1).
func _colour_switch_presentation_order() -> void:
	var defn := _read("res://levels_v2/benchmark_advanced/adv_003.json")
	var view := _board(defn)
	var session := PuzzleSessionV2.open(defn)
	view.show_state(defn, session.state)
	_commit(view, session, _move_action(defn, session.state, "red", Vector2i(3, 0)), false)
	_ok(view.door_plan()["g"]["colours"] == ["red"], "mid-transition the door still shows red (phase 0)")
	_ok("\n".join(view.gate_notes()).contains("now red"), "mid-transition the text still says red")
	view.advance_transition(BoardViewV2.STEP_MOVE + 0.01)
	_ok(view.door_plan()["g"]["colours"] == ["blue"], "after the move step the door shows blue (phase 1)")
	_ok(view.shown_state() == session.state, "drained: the shown state is the authoritative state")
	view.queue_free()
	_end("_colour_switch_presentation_order")

# ------------------------------------------------------------------------------ M-02, M-03

## Locked counter gate (adv-001): lock look (dimmed, bar, padlock), live count, numbered
## requirement chips and markers, the unlock transition, Undo and Restart.
func _locked_counter() -> void:
	var defn := _read("res://levels_v2/benchmark_advanced/adv_001.json")
	var view := _board(defn)
	var session := PuzzleSessionV2.open(defn)
	view.show_state(defn, session.state)
	var check := func(tag: String) -> void:
		var gs: Dictionary = session.state.gates["blue_bottom"]
		var locked := str(gs["mode"]) == "LOCKED"
		var remaining := int(gs["counter_remaining"])
		var plan: Dictionary = view.door_plan()["blue_bottom"]
		_ok(bool(plan["locked"]) == locked, "%s: door look locked=%s matches engine mode %s" % [tag, plan["locked"], gs["mode"]])
		_ok(_items(view, "lock", "blue_bottom").size() == (1 if locked else 0), "%s: padlock %s" % [tag, "shown" if locked else "gone"])
		var counts := _items(view, "count", "blue_bottom")
		_ok((counts.size() == 1 and int(counts[0]["value"]) == remaining) if remaining > 0 else counts.is_empty(), "%s: count chip shows %d" % [tag, remaining])
		var reqs := _items(view, "req", "blue_bottom")
		if locked:
			var met := 0
			for r in reqs:
				met += int(bool(r["met"]))
			_ok(reqs.size() == 2 and met == 2 - remaining, "%s: two red requirement chips, %d ticked" % [tag, 2 - remaining])
		else:
			_ok(reqs.is_empty(), "%s: no requirement chips once open" % tag)
		var markers := {}
		for m in _items(view, "marker"):
			markers[str(m["piece"])] = int(m["number"])
		var want := {}
		if locked:
			for pid in ["r1", "r2"]:
				if bool(session.state.pieces[pid]["active"]):
					want[pid] = 1 if pid == "r1" else 2
		_ok(markers == want, "%s: markers on the red pieces still to leave %s (drawn %s)" % [tag, want, markers])
		var note := "\n".join(view.gate_notes())
		_ok(note.contains("(%d left)" % remaining) if locked else not note.contains("Bottom door"), "%s: text matches the count (%s)" % [tag, note])
	check.call("start")
	_ok(_reads_in_order(view, "blue_bottom", true), "counter row reads left to right (count, then requirements)")
	_ok(_door_ops_show(view, "blue_bottom", ["blue"], true) and _door_has_bar(view, "blue_bottom", ["blue"], true) and not _door_has_chevron(view, "blue_bottom", ["blue"], true), "locked look: dimmed blue strip, blue square symbol, bar, no chevron")
	_ok(_door_ops_show(view, "blue_bottom", ["blue"], false) and not _door_has_bar(view, "blue_bottom", ["blue"], false) and _door_has_chevron(view, "blue_bottom", ["blue"], false), "open look: full blue strip, symbol, chevron, no bar")
	_ok(not view.skin.door_colour(["blue"], true).is_equal_approx(view.skin.door_colour(["blue"], false)), "locked tint differs from the open tint (the shape differs too)")
	_ok(view.gate_notes()[0] == "Bottom door locked until its count reaches 0 (2 left); it counts down once when red block 1 leaves; once when red block 2 leaves.", "counter text, exact (%s)" % view.gate_notes()[0])
	_commit(view, session, _exit_action(defn, session.state, "r1"))
	check.call("after r1 left")
	_undo(view, session)
	check.call("after undo")
	_commit(view, session, _exit_action(defn, session.state, "r1"))
	# r2 leaving takes the count to 0 and unlocks: step through to see the unlock transition.
	var previous := session.state
	var applied := session.commit(_exit_action(defn, session.state, "r2"))
	view.show_state(defn, session.state, true)
	view.begin_transition(previous, applied["events"], true)
	_ok(view.pending_steps() == ["move", PuzzleEvent.GATE_COUNTER_CHANGED, PuzzleEvent.GATE_UNLOCKED], "steps: move, count, unlock (%s)" % [view.pending_steps()])
	view.advance_transition(BoardViewV2.STEP_EXIT + 0.01)   # move done, count step begins
	_ok(_items(view, "count", "blue_bottom").is_empty() and view.door_plan()["blue_bottom"]["locked"], "count step: count gone, door still locked until its own step")
	var ticked := 0
	for chip in _items(view, "req", "blue_bottom"):
		ticked += int(bool(chip["met"]))
	_ok(ticked == 2 and _items(view, "marker").is_empty(), "count step: both requirement chips ticked and no markers left (the move step played the exit)")
	view.advance_transition(BoardViewV2.STEP_EVENT)          # unlock step begins
	var unlock_flash := false
	for f in view._flashes:
		unlock_flash = unlock_flash or str(f.get("kind", "")) == PuzzleEvent.GATE_UNLOCKED
	_ok(unlock_flash and not view.door_plan()["blue_bottom"]["locked"] and _items(view, "lock", "blue_bottom").is_empty(), "unlock step: open look, padlock gone, open-padlock flash plays")
	view.fast_forward()
	check.call("after unlock")
	_undo(view, session)
	check.call("after undo of the unlock")
	_restart(view, session)
	check.call("after restart")
	view.queue_free()
	_end("_locked_counter")

# ------------------------------------------------------------------------------ M-04

const UNLOCK_WHEN_LEVEL := {
	"schema_version": 2, "id": "r2-uw", "name": "unlock_when",
	"board": {"cols": 5, "rows": 5, "walls": []},
	"pieces": [
		{"id": "a", "color": "red", "cells": [[0, 0]], "pos": [0, 0], "required": true, "reveal": "visible"},
		{"id": "b", "color": "blue", "cells": [[0, 0]], "pos": [0, 2], "required": true, "reveal": "visible"},
		{"id": "c", "color": "blue", "cells": [[0, 0]], "pos": [0, 4], "required": true, "reveal": "visible"},
		{"id": "g", "color": "green", "cells": [[0, 0]], "pos": [2, 4], "required": true, "reveal": "visible"},
		{"id": "y", "color": "yellow", "cells": [[0, 0]], "pos": [4, 2], "required": true, "reveal": "visible"},
	],
	"gates": [
		{"id": "red_left", "side": "left", "lo": 0, "hi": 0, "accept": ["red"], "initial_state": "open"},
		{"id": "blue_left", "side": "left", "lo": 2, "hi": 4, "accept": ["blue"], "initial_state": "open"},
		{"id": "green_bottom", "side": "bottom", "lo": 2, "hi": 2, "accept": ["green"], "initial_state": "locked",
			"unlock_when": {"all": [{"event": "piece_exited", "piece_id": "a"}, {"event": "color_exits_at_least", "color": "blue", "count": 2}]}},
		{"id": "yellow_right", "side": "right", "lo": 2, "hi": 2, "accept": ["yellow"], "initial_state": "locked",
			"unlock_when": {"any": [{"event": "piece_exited", "piece_id": "g"}, {"all": [{"event": "piece_exited", "piece_id": "a"}, {"event": "piece_exited", "piece_id": "b"}]}]}},
	],
	"goals": {"all_required_pieces_exited": true},
}

## unlock_when gates: the cue lists exactly the authored condition (all / any, nested), each
## requirement's met flag equals Conditions.satisfied on that leaf, and the gate is drawn open
## exactly when the engine opened it.
func _unlock_when() -> void:
	var defn: Dictionary = UNLOCK_WHEN_LEVEL.duplicate(true)
	_ok(LevelValidator.validate_v2(defn).is_empty(), "unlock_when fixture is schema-valid (%s)" % [LevelValidator.validate_v2(defn)])
	var view := _board(defn)
	var session := PuzzleSessionV2.open(defn)
	view.show_state(defn, session.state)
	var check := func(tag: String) -> void:
		for gid in ["green_bottom", "yellow_right"]:
			var gate := _gate(defn, gid)
			var s: PuzzleState = session.state
			var holds := Conditions.satisfied(gate["unlock_when"], s)
			var locked := str(s.gates[gid]["mode"]) == "LOCKED"
			_ok(locked == not holds, "%s: %s engine lock %s agrees with its condition (%s)" % [tag, gid, locked, holds])
			_ok(bool(view.door_plan()[gid]["locked"]) == locked, "%s: %s drawn %s" % [tag, gid, "locked" if locked else "open"])
			var look := GateLook.describe(defn, gate, s)
			var flat: Array = []
			_flatten(gate["unlock_when"], flat)
			var reqs: Array = look["requirements"]
			var agree := flat.size() == reqs.size()
			for k in mini(flat.size(), reqs.size()):
				agree = agree and bool(reqs[k]["met"]) == Conditions.satisfied(flat[k], s)
			_ok(agree, "%s: %s requirement ticks equal Conditions.satisfied per leaf" % [tag, gid])
			# Locked: the whole row, or (no room beside the door) the compact form and the note.
			var shown_reqs := _items(view, "req", gid).size()
			var compact := _items(view, "more", gid).size()
			var right := (shown_reqs == flat.size() and compact == 0) or (shown_reqs == 0 and compact == 1) if locked else shown_reqs + compact == 0
			_ok(right, "%s: %s shows %d requirement chips, %d compact chip(s)" % [tag, gid, shown_reqs, compact])
	check.call("start")
	var joins_all := _items(view, "join", "green_bottom")
	_ok(joins_all.size() == 1 and str(joins_all[0]["text"]) == "+", "all: requirements joined by +")
	# The nested any row (7 chips) is longer than the band beside its door at this size: compact.
	_ok(_items(view, "more", "yellow_right").size() == 1 and _row(view, "yellow_right").is_empty(), "nested any row too long for the band beside its door: one compact chip, no partial row")
	_ok(_row(view, "green_bottom") == ["red 1", "+", "blue 0/2"], "all row reads red 1 + blue 0/2 (%s)" % [_row(view, "green_bottom")])
	_ok(_reads_in_order(view, "green_bottom", true), "the all row reads left to right in sequence order")
	var inverse := {"all": [{"any": [{"event": "piece_exited", "piece_id": "a"}, {"event": "piece_exited", "piece_id": "b"}]}, {"event": "piece_exited", "piece_id": "g"}]}
	var tokens: Array = []
	for t in GateLook.describe(defn, {"id": "x", "side": "top", "lo": 0, "hi": 0, "accept": ["red"], "initial_state": "locked", "unlock_when": inverse}, session.state)["sequence"]:
		tokens.append(str(t.get("join", t.get("index", t["t"]))))
	_ok(tokens == ["open", "0", "any", "1", "close", "all", "2"], "all[any[a, b], g] keeps its brackets, so it cannot read as a or (b and g) (%s)" % [tokens])
	var notes := view.gate_notes()
	_ok(notes.size() == 2 and notes[0] == "Bottom door locked until red block 1 leaves and 2 blue blocks have left (0 so far).", "all-text exact (%s)" % [notes])
	_ok(notes.size() == 2 and notes[1] == "Right door locked until green block 3 leaves or (red block 1 leaves and blue block 2 leaves).", "nested any-text exact (%s)" % [notes])
	_ok(GateLook.piece_markers(defn) == {"a": 1, "b": 2, "g": 3}, "marker numbers follow sorted piece ids")
	var label_for := func(want: String) -> String:
		for chip in _items(view, "req", "green_bottom"):
			if str(chip["colour"]) == want:
				return str(chip["label"])
		return ""
	_ok(label_for.call("blue") == "0/2", "colour count chip shows 0/2")
	_commit(view, session, _exit_action(defn, session.state, "a"))
	check.call("after a left")
	_ok(view.gate_notes()[0].contains("red block 1 leaves (done)"), "met leaf reads (done) in the text")
	_commit(view, session, _exit_action(defn, session.state, "b"))
	check.call("after b left")
	_ok(not view.door_plan()["yellow_right"]["locked"], "yellow drawn open once the nested all (a and b) holds")
	_ok(label_for.call("blue") == "1/2", "colour count chip shows 1/2 after one blue left")
	_commit(view, session, _exit_action(defn, session.state, "c"))
	check.call("after c left")
	_undo(view, session)
	check.call("after undo")
	_restart(view, session)
	check.call("after restart")
	view.queue_free()
	_end("_unlock_when")

func _flatten(node: Dictionary, out: Array) -> void:
	for join in ["all", "any"]:
		if node.has(join):
			for sub in node[join]:
				_flatten(sub, out)
			return
	out.append(node)

const TRIGGER_LEVEL := {
	"schema_version": 2, "id": "r2-tr", "name": "trigger unlock",
	"board": {"cols": 4, "rows": 4, "walls": []},
	"pieces": [
		{"id": "r", "color": "red", "cells": [[0, 0]], "pos": [0, 0], "required": true, "reveal": "visible"},
		{"id": "p", "color": "purple", "cells": [[0, 0]], "pos": [3, 3], "required": true, "reveal": "visible"},
	],
	"gates": [
		{"id": "red_left", "side": "left", "lo": 0, "hi": 0, "accept": ["red"], "initial_state": "open"},
		{"id": "purple_bottom", "side": "bottom", "lo": 3, "hi": 3, "accept": ["purple"], "initial_state": "locked"},
	],
	"triggers": [{"id": "t", "when": {"event": "piece_exited", "piece_id": "r"}, "effect": {"type": "unlock_gate", "gate_id": "purple_bottom"}}],
	"goals": {"all_required_pieces_exited": true},
}

## A locked gate opened by an external unlock_gate trigger (GateLook mechanism "trigger").
func _trigger_unlock() -> void:
	var defn: Dictionary = TRIGGER_LEVEL.duplicate(true)
	_ok(LevelValidator.validate_v2(defn).is_empty(), "trigger-unlock fixture is schema-valid (%s)" % [LevelValidator.validate_v2(defn)])
	var view := _board(defn)
	var session := PuzzleSessionV2.open(defn)
	view.show_state(defn, session.state)
	_ok(view.door_plan()["purple_bottom"]["locked"] and view.gate_notes() == PackedStringArray(["Bottom door locked until red block 1 leaves."]), "trigger gate: locked with readable source (%s)" % [view.gate_notes()])
	_ok(_items(view, "req", "purple_bottom").size() == 1 and _items(view, "marker").size() == 1, "one requirement chip, one marker on the red piece")
	_ok(_door_ops_show(view, "purple_bottom", ["purple"], true), "locked purple look carries the purple hexagon symbol")
	_commit(view, session, _exit_action(defn, session.state, "r"))
	_ok(str(session.state.gates["purple_bottom"]["mode"]) == "OPEN" and not view.door_plan()["purple_bottom"]["locked"] and view.gate_notes().is_empty(), "opened by the trigger: drawn open, nothing left to explain")
	_undo(view, session)
	_ok(view.door_plan()["purple_bottom"]["locked"] and _items(view, "lock", "purple_bottom").size() == 1, "undo: locked again with its padlock")
	view.queue_free()
	_end("_trigger_unlock")

## The count chip shows only while its gate is locked. Valid content cannot open a counter gate
## while its count is above 0: LevelValidator allows one unlock source per locked gate, and a
## counter gate opens only at 0. The engine's state check does not refuse such a state, though,
## so this is a presentation fixture: a hand-built PuzzleState snapshot shown to the view (never
## committed through the engine), plus the pure GateLook mapping. Undo is the GameScreen path:
## reconcile, then show the restored snapshot.
func _counter_chip_visibility() -> void:
	var defn := _read("res://levels_v2/benchmark_advanced/adv_001.json")
	var gate := _gate(defn, "blue_bottom")
	var view := _board(defn)
	var locked := PuzzleState.from_definition(defn)
	view.show_state(defn, locked)
	var counts := _items(view, "count", "blue_bottom")
	_ok(counts.size() == 1 and int(counts[0]["value"]) == 2 and _items(view, "lock", "blue_bottom").size() == 1, "locked counter gate: count chip shows 2, padlock shown")
	var forged := locked.duplicate()
	forged.gates["blue_bottom"]["mode"] = "OPEN"   # counter_remaining stays 2
	_ok(int(forged.gates["blue_bottom"]["counter_remaining"]) == 2 and str(locked.gates["blue_bottom"]["mode"]) == "LOCKED", "fixture: open snapshot keeps count 2; the locked snapshot is untouched")
	var look := GateLook.describe(defn, gate, forged)
	_ok(not bool(look["locked"]) and int(look["remaining"]) == 2 and str(look["text"]) == "", "mapping: open gate keeps the raw count but has no text to show (%s)" % [look["text"]])
	view.reconcile()
	view.show_state(defn, forged)
	_ok(_items(view, "count", "blue_bottom").is_empty() and _items(view, "lock", "blue_bottom").is_empty() and _items(view, "req", "blue_bottom").is_empty(), "open gate with count 2: no count chip, no padlock, no requirement chips")
	_ok(not bool(view.door_plan()["blue_bottom"]["locked"]) and view.gate_notes().is_empty(), "open gate with count 2: drawn open, no note")
	view.reconcile()
	view.show_state(defn, locked)
	counts = _items(view, "count", "blue_bottom")
	_ok(counts.size() == 1 and int(counts[0]["value"]) == 2 and _items(view, "lock", "blue_bottom").size() == 1, "undo to the locked snapshot: count chip 2 and padlock back")
	# The reachable path through a real session: count 1, open at 0, Undo back to 1.
	var session := PuzzleSessionV2.open(defn)
	view.show_state(defn, session.state)
	_commit(view, session, _exit_action(defn, session.state, "r1"))
	counts = _items(view, "count", "blue_bottom")
	_ok(counts.size() == 1 and int(counts[0]["value"]) == 1, "session: count chip 1 after r1 left")
	_commit(view, session, _exit_action(defn, session.state, "r2"))
	_ok(str(session.state.gates["blue_bottom"]["mode"]) == "OPEN" and _items(view, "count", "blue_bottom").is_empty(), "session: open at 0, no count chip")
	_undo(view, session)
	counts = _items(view, "count", "blue_bottom")
	_ok(counts.size() == 1 and int(counts[0]["value"]) == 1 and _items(view, "lock", "blue_bottom").size() == 1, "session undo: locked again, count chip 1")
	view.queue_free()
	_end("_counter_chip_visibility")

## Every frame of every transition, through whole solved levels plus Undo and Restart, the cues
## agree with each other and with the shown snapshot, and the picture ends on PuzzleState.
func _transition_coherence() -> void:
	var levels := {
		"adv-001": _read("res://levels_v2/benchmark_advanced/adv_001.json"),
		"adv-002": _read("res://levels_v2/benchmark_advanced/adv_002.json"),
		"adv-003": _read("res://levels_v2/benchmark_advanced/adv_003.json"),
		"unlock_when": UNLOCK_WHEN_LEVEL.duplicate(true),
		"trigger": TRIGGER_LEVEL.duplicate(true),
	}
	for name in levels:
		var defn: Dictionary = levels[name]
		var view := _board(defn)
		var session := PuzzleSessionV2.open(defn)
		view.show_state(defn, session.state)
		var solved := SolverV2.solve(defn, session.state, 200000)
		_ok(str(solved["status"]) == PuzzleEngine.SOLVED, "%s: solver finds a solution to play" % name)
		var frames := 0
		var bad: Array = []
		for action in solved.get("witness", []):
			var previous := session.state
			var applied := session.commit(action)
			var leaving := (action as PuzzleAction).kind == PuzzleAction.EXIT
			view.show_state(defn, session.state, leaving)
			view.begin_transition(previous, applied.get("events", []), leaving)
			var guard := 0
			while true:
				var why := _incoherence(view, defn)
				frames += 1
				if why != "":
					bad.append("move %d frame %d: %s" % [session.state.move_number, guard, why])
				if view.pending_steps().is_empty() or guard > 600:
					break
				view.advance_transition(1.0 / 60.0)
				guard += 1
			if view.shown_state().canonical_text() != session.state.canonical_text():
				bad.append("move %d: final picture differs from PuzzleState" % session.state.move_number)
			if not session.is_won():
				_undo(view, session)
				var why := _incoherence(view, defn)
				if why != "" or view.shown_state().canonical_text() != session.state.canonical_text():
					bad.append("undo before move %d: %s" % [session.state.move_number + 1, why])
				_commit(view, session, action)
		_ok(session.is_won(), "%s: the played solution wins" % name)
		_ok(bad.is_empty() and frames > 0, "%s: %d frames checked, no contradictory cues and every move ends on PuzzleState %s" % [name, frames, bad])
		_restart(view, session)
		_ok(_incoherence(view, defn) == "" and view.shown_state().canonical_text() == session.state.canonical_text(), "%s: restart shows the initial state coherently" % name)
		view.queue_free()
	_end("_transition_coherence")

## "" when the cues drawn for the shown snapshot agree with it and with each other; otherwise the
## first disagreement. Each check reads the snapshot directly, not GateLook.
func _incoherence(view: BoardViewV2, defn: Dictionary) -> String:
	var shown := view.shown_state()
	var initial := PuzzleState.from_definition(defn)
	var plan := view.door_plan()
	var cues := view.cue_plan()
	for gate in defn["gates"]:
		var gid := str(gate["id"])
		var gs: Dictionary = shown.gates[gid]
		var locked := str(gs["mode"]) == "LOCKED"
		var remaining := int(gs["counter_remaining"])
		if bool(plan[gid]["locked"]) != locked:
			return "%s drawn %s but mode %s" % [gid, "locked" if plan[gid]["locked"] else "open", gs["mode"]]
		if GateRules.is_color_switching(gate) and plan[gid]["colours"] != [GateRules.scheduled_color(gate, int(gs["phase"]))]:
			return "%s drawn %s at phase %d" % [gid, plan[gid]["colours"], int(gs["phase"])]
		var locks := 0
		var counts: Array = []
		var ticks := 0
		var reqs := 0
		for item in cues:
			if str(item.get("gate", "")) != gid:
				continue
			match str(item["kind"]):
				"lock":
					locks += 1
				"count":
					counts.append(int(item["value"]))
				"req":
					reqs += 1
					ticks += int(bool(item["met"]))
		if locks != int(locked):
			return "%s padlock %d while %s" % [gid, locks, gs["mode"]]
		if counts != ([remaining] if locked and remaining > 0 else []):
			return "%s count chips %s, remaining %d, %s" % [gid, counts, remaining, gs["mode"]]
		if not locked and reqs > 0:
			return "%s open but shows %d requirement chips" % [gid, reqs]
		var start := int(initial.gates[gid]["counter_remaining"])
		if locked and start > 0 and reqs > 0 and ticks != start - remaining:
			return "%s %d requirements ticked but count went %d -> %d" % [gid, ticks, start, remaining]
		if gate.has("unlock_when"):
			var holds := Conditions.satisfied(gate["unlock_when"], shown)
			if not locked and not holds:
				return "%s open before its condition holds" % gid
			if locked and holds and not view.pending_steps().has(PuzzleEvent.GATE_UNLOCKED):
				return "%s condition holds, still locked, no unlock step pending" % gid
	for item in cues:
		if str(item["kind"]) == "marker":
			var pid := str(item["piece"])
			if not bool(shown.pieces[pid]["active"]) or not bool(shown.pieces[pid]["revealed"]):
				return "marker on %s, which is not on the board" % pid
	return _layout_problem(view, defn)

# ------------------------------------------------------------------------------ R2-V01 layout

## "" when every chip of the cue plan sits wholly on the frame band beside the board (not on a
## rounded corner, the board, any door opening, another chip or outside the view), and each
## door's chips stay next to that door; otherwise the first problem found.
static func _layout_problem(view: BoardViewV2, defn: Dictionary) -> String:
	var frame := view.frame_rect()
	var board := view.board_rect()
	var reach := view.geometry.frame_band() + view.cue_clearance() + 1.0
	var openings := {}
	for gate in defn["gates"]:
		openings[str(gate["id"])] = view.geometry.opening_rect(gate, 0.0)
	var chips: Array = []
	for item in view.cue_plan():
		if not str(item["kind"]) in ["lock", "marker"]:
			chips.append(item)
	var nearest := {}
	# Containment allows float rounding (a row's end lands on the lane's end to within 0.05 px).
	frame = frame.grow(LAYOUT_EPS)
	var lane_board := board.grow(LAYOUT_EPS)
	board = board.grow(-LAYOUT_EPS)
	for k in chips.size():
		var chip: Dictionary = chips[k]
		var rect: Rect2 = chip["rect"]
		var tag := "%s %s at %s" % [chip["gate"], chip["kind"], rect]
		if not Rect2(Vector2.ZERO, view.size).grow(LAYOUT_EPS).encloses(rect) or not frame.encloses(rect):
			return tag + " leaves the frame or the view"
		if rect.intersects(board):
			return tag + " covers the board"
		var on_side_band := rect.get_center().x < board.position.x or rect.get_center().x > board.end.x
		var along_ok := rect.position.y >= lane_board.position.y and rect.end.y <= lane_board.end.y if on_side_band else rect.position.x >= lane_board.position.x and rect.end.x <= lane_board.end.x
		if not along_ok:
			return tag + " sits on a frame corner"
		# A requirement label sits inside its chip, with its padding, never past the outline.
		if str(chip["kind"]) == "req" and view.req_label_width(str(chip["label"])) + view.cue_radius() * BoardViewV2.LABEL_PAD * 2.0 > rect.size.x + LAYOUT_EPS:
			return "%s label %s wider than its chip" % [tag, chip["label"]]
		for gid in openings:
			if rect.intersects(openings[gid]):
				return tag + " covers door " + gid
		for j in range(k + 1, chips.size()):
			if rect.intersects(chips[j]["rect"]):
				return tag + " overlaps " + str(chips[j]["gate"]) + " " + str(chips[j]["kind"])
			# Rows of different doors keep their separation, so they read as separate rows.
			if chips[j]["gate"] != chip["gate"] and _rect_gap(rect, chips[j]["rect"]) < view.cue_radius() * BoardViewV2.ROW_SEPARATION - LAYOUT_EPS:
				return "%s too close to %s %s (%.1f px)" % [tag, chips[j]["gate"], chips[j]["kind"], _rect_gap(rect, chips[j]["rect"])]
		var gap := _rect_gap(rect, openings[str(chip["gate"])])
		nearest[chip["gate"]] = minf(float(nearest.get(chip["gate"], INF)), gap)
	for gid in nearest:
		if float(nearest[gid]) > reach:
			return "%s chips start %.1f px from their door (more than %.1f)" % [gid, nearest[gid], reach]
	return ""

const LAYOUT_EPS := 0.05

## Shortest distance between two rects (0 when they touch or overlap).
static func _rect_gap(a: Rect2, b: Rect2) -> float:
	var dx := maxf(0.0, maxf(b.position.x - a.end.x, a.position.x - b.end.x))
	var dy := maxf(0.0, maxf(b.position.y - a.end.y, a.position.y - b.end.y))
	return Vector2(dx, dy).length()

## Layout fixture: a nested condition that fits beside its door (top, first column), a long nested
## one that cannot fit anywhere (right) and must collapse to the compact chip, and a short one.
const CUE_LAYOUT_LEVEL := {
	"schema_version": 2, "id": "r2-cl", "name": "cue layout",
	"board": {"cols": 5, "rows": 5, "walls": []},
	"pieces": [
		{"id": "a", "color": "red", "cells": [[0, 0]], "pos": [1, 1], "required": true, "reveal": "visible"},
		{"id": "b", "color": "blue", "cells": [[0, 0]], "pos": [2, 1], "required": true, "reveal": "visible"},
		{"id": "c", "color": "blue", "cells": [[0, 0]], "pos": [3, 1], "required": true, "reveal": "visible"},
		{"id": "d", "color": "purple", "cells": [[0, 0]], "pos": [1, 3], "required": true, "reveal": "visible"},
		{"id": "g", "color": "green", "cells": [[0, 0]], "pos": [2, 3], "required": true, "reveal": "visible"},
		{"id": "o", "color": "orange", "cells": [[0, 0]], "pos": [4, 2], "required": true, "reveal": "visible"},
		{"id": "y", "color": "yellow", "cells": [[0, 0]], "pos": [0, 4], "required": true, "reveal": "visible"},
	],
	"gates": [
		{"id": "open_left", "side": "left", "lo": 1, "hi": 3, "accept": ["red", "blue", "green", "purple"], "initial_state": "open"},
		{"id": "nested_top", "side": "top", "lo": 0, "hi": 0, "accept": ["yellow"], "initial_state": "locked",
			"unlock_when": {"any": [{"event": "piece_exited", "piece_id": "g"}, {"all": [{"event": "piece_exited", "piece_id": "a"}, {"event": "piece_exited", "piece_id": "b"}]}]}},
		{"id": "long_right", "side": "right", "lo": 2, "hi": 2, "accept": ["orange"], "initial_state": "locked",
			"unlock_when": {"any": [
				{"all": [{"event": "piece_exited", "piece_id": "a"}, {"event": "piece_exited", "piece_id": "b"}, {"event": "piece_exited", "piece_id": "c"}]},
				{"all": [{"event": "piece_exited", "piece_id": "d"}, {"any": [{"event": "piece_exited", "piece_id": "g"}, {"event": "color_exits_at_least", "color": "blue", "count": 2}]}]},
				{"all": [{"event": "piece_exited", "piece_id": "y"}, {"event": "color_exits_at_least", "color": "red", "count": 1}]}]}},
		{"id": "short_bottom", "side": "bottom", "lo": 4, "hi": 4, "accept": ["purple"], "initial_state": "locked",
			"unlock_when": {"all": [{"event": "piece_exited", "piece_id": "a"}, {"event": "color_exits_at_least", "color": "blue", "count": 2}]}},
		# A counter with five steps: its row (count + 5 chips) cannot fit, so the compact form keeps
		# the count chip and adds the "more" chip.
		{"id": "count_right", "side": "right", "lo": 0, "hi": 0, "accept": ["red"], "initial_state": "locked", "counter": {"remaining": 5}},
	],
	"triggers": [
		{"id": "t_a", "when": {"event": "piece_exited", "piece_id": "a"}, "effect": {"type": "decrement_counter", "gate_id": "count_right"}},
		{"id": "t_b", "when": {"event": "piece_exited", "piece_id": "b"}, "effect": {"type": "decrement_counter", "gate_id": "count_right"}},
		{"id": "t_c", "when": {"event": "piece_exited", "piece_id": "c"}, "effect": {"type": "decrement_counter", "gate_id": "count_right"}},
		{"id": "t_d", "when": {"event": "piece_exited", "piece_id": "d"}, "effect": {"type": "decrement_counter", "gate_id": "count_right"}},
		{"id": "t_g", "when": {"event": "piece_exited", "piece_id": "g"}, "effect": {"type": "decrement_counter", "gate_id": "count_right"}},
	],
	"goals": {"all_required_pieces_exited": true},
}

## Phone-sized board views: about the board area GameScreen gives at 360x800, 393x852 and
## 720x1560 (shot_r2_mechanics checks the real screens), plus the sizes used elsewhere here.
const LAYOUT_SIZES := [Vector2(331, 504), Vector2(360, 500), Vector2(392, 700), Vector2(393, 560), Vector2(662, 983), Vector2(720, 1250)]

func _cue_layout() -> void:
	var defn: Dictionary = CUE_LAYOUT_LEVEL.duplicate(true)
	_ok(LevelValidator.validate_v2(defn).is_empty(), "layout fixture is schema-valid (%s)" % [LevelValidator.validate_v2(defn)])
	var levels := {"cue layout": defn, "unlock_when": UNLOCK_WHEN_LEVEL.duplicate(true), "trigger": TRIGGER_LEVEL.duplicate(true)}
	for path in AdvancedCatalog.list_paths():
		levels[path.get_file()] = AdvancedCatalog.read_definition(path)
	for size in LAYOUT_SIZES:
		for name in levels:
			var view := _board(levels[name], size)
			var why := _layout_problem(view, levels[name])
			_ok(why == "" and view.cue_radius() >= BoardViewV2.CUE_MIN_RADIUS, "%s at %s: every chip on the band, clear of corners, doors, board and other chips, beside its door %s" % [name, size, why])
			view.queue_free()
		var view := _board(defn, size)
		var nested := _row(view, "nested_top")
		_ok(nested == ["green 5", "or", "(", "red 1", "+", "blue 2", ")"], "%s: nested row fits beside its door and keeps its grouping (%s)" % [size, nested])
		_ok(_reads_in_order(view, "nested_top", true), "%s: nested row reads left to right" % size)
		_ok(_items(view, "more", "long_right").size() == 1 and _row(view, "long_right").is_empty(), "%s: long nested condition collapses to one compact chip, never a partial row" % size)
		_ok(_row(view, "short_bottom") == ["red 1", "+", "blue 0/2"] or _items(view, "more", "short_bottom").size() == 1, "%s: short row whole or compact (%s)" % [size, _row(view, "short_bottom")])
		var counts := _items(view, "count", "count_right")
		_ok(counts.size() == 1 and int(counts[0]["value"]) == 5 and _items(view, "more", "count_right").size() <= 1 and _items(view, "req", "count_right").is_empty(), "%s: five-step counter: compact form keeps its count chip (5), adds the more chip where it fits (%d)" % [size, _items(view, "more", "count_right").size()])
		var notes := view.gate_notes()
		_ok(notes.size() == 4 and notes.has(LONG_NOTE), "%s: the note spells out every locked door, the long one with its brackets (%s)" % [size, notes])
		view.queue_free()
	# A wide label ("0/12") widens its chip into a pill along a horizontal row, so the text stays
	# inside the outline; across a vertical row it cannot widen, so such a row would go compact.
	var wide: Dictionary = defn.duplicate(true)
	for gate in wide["gates"]:
		if str(gate["id"]) == "short_bottom":
			gate["unlock_when"]["all"][1]["count"] = 12
	for size in [Vector2(360, 500), Vector2(393, 560), Vector2(720, 1250)]:
		var wv := _board(wide, size)
		var pill: Array = []
		for chip in _items(wv, "req", "short_bottom"):
			if str(chip["label"]) == "0/12":
				pill.append(chip)
		var why := _layout_problem(wv, wide)
		_ok(pill.size() == 1 and (pill[0]["rect"] as Rect2).size.x > wv.cue_radius() * 2.0 and why == "", "%s: label 0/12 gets a pill chip wider than the circle, layout clean %s" % [size, why])
		wv.queue_free()
	# A board drawn so small that its band cannot hold a readable chip: no chips at all (never an
	# overflowing one), padlocks kept, every condition in the note.
	var tiny := _board(defn, Vector2(240, 300))
	var tiny_chips := 0
	for item in tiny.cue_plan():
		tiny_chips += int(item.has("rect"))
	_ok(not tiny.cues_fit_band() and tiny_chips == 0 and _items(tiny, "lock").size() == 4 and tiny.gate_notes().size() == 4, "band %.1f px too thin for an 11 px chip: no chips, 4 padlocks, 4 note lines" % tiny.geometry.frame_band())
	tiny.queue_free()
	# A met leaf ticks inside the nested row, the layout holds, and Undo brings the row back.
	var view := _board(defn, Vector2(360, 500))
	var session := PuzzleSessionV2.open(defn)
	view.show_state(defn, session.state)
	var exit_a := _exit_action(defn, session.state, "a")
	_ok(exit_a != null, "red block a can leave by the open left door")
	if exit_a != null:
		_commit(view, session, exit_a)
		var ticked := 0
		for chip in _items(view, "req", "nested_top"):
			ticked += int(bool(chip["met"]))
		_ok(ticked == 1 and _layout_problem(view, defn) == "", "after a left: one tick in the nested row, layout still clean (%s)" % _layout_problem(view, defn))
		_undo(view, session)
		_ok(_row(view, "nested_top") == ["green 5", "or", "(", "red 1", "+", "blue 2", ")"] and _layout_problem(view, defn) == "", "undo: nested row back, unticked, layout clean")
	view.queue_free()
	_end("_cue_layout")

const LONG_NOTE := "Right door (row 3) locked until (red block 1 leaves and blue block 2 leaves and blue block 3 leaves) or (purple block 4 leaves and (green block 5 leaves or 2 blue blocks have left (0 so far))) or (yellow block 6 leaves and 1 red block has left (0 so far))."

# ------------------------------------------------------------------------------ M-05

func _hidden_level(trigger_when: Variant, required := true) -> Dictionary:
	var defn := {
		"schema_version": 2, "id": "r2-h", "name": "hidden",
		"board": {"cols": 5, "rows": 5, "walls": []},
		"pieces": [
			{"id": "blue", "color": "blue", "cells": [[0, 0]], "pos": [0, 0], "required": true, "reveal": "visible"},
			{"id": "green", "color": "green", "cells": [[0, 0]], "pos": [2, 2], "required": required, "reveal": "hidden"},
		],
		"gates": [
			{"id": "blue_left", "side": "left", "lo": 0, "hi": 0, "accept": ["blue"], "initial_state": "open"},
			{"id": "green_bottom", "side": "bottom", "lo": 2, "hi": 2, "accept": ["green"], "initial_state": "open"},
		],
		"goals": {"all_required_pieces_exited": true},
	}
	if trigger_when != null:
		defn["triggers"] = [{"id": "t", "when": trigger_when, "effect": {"type": "reveal_piece", "piece_id": "green"}}]
	return defn

## Adds an optional hidden orange piece with its own door, revealed when `when` holds.
func _with_orange(defn: Dictionary, when: Dictionary) -> Dictionary:
	defn["pieces"].append({"id": "orange", "color": "orange", "cells": [[0, 0]], "pos": [4, 4], "required": false, "reveal": "hidden"})
	defn["gates"].append({"id": "orange_right", "side": "right", "lo": 4, "hi": 4, "accept": ["orange"], "initial_state": "open"})
	var triggers: Array = defn.get("triggers", [])
	triggers.append({"id": "t_orange", "when": when, "effect": {"type": "reveal_piece", "piece_id": "orange"}})
	defn["triggers"] = triggers
	return defn

func _codes(defn: Dictionary) -> Array:
	var out: Array = []
	for d in CampaignRules.check(defn):
		out.append(str(d["code"]))
	return out

func _hidden_and_reveal_rules() -> void:
	# Positive fixtures.
	var adv2 := _read("res://levels_v2/benchmark_advanced/adv_002.json")
	_ok(not _codes(adv2).has("HIDDEN_WITHOUT_REVEAL"), "adv-002: hidden green has a usable reveal (blue leaves)")
	var adv2_solve := CampaignRules.solver_reveals(adv2)
	_ok(adv2_solve["status"] == PuzzleEngine.SOLVED and adv2_solve["revealed"] == ["green"], "adv-002 solver: SOLVED, the shortest solution reveals green (%s)" % [adv2_solve])
	var good := _hidden_level({"event": "piece_exited", "piece_id": "blue"})
	_ok(LevelValidator.validate_v2(good).is_empty() and _codes(good).is_empty(), "reveal on another piece's exit: accepted")
	var good_solve := CampaignRules.solver_reveals(good)
	_ok(good_solve["status"] == PuzzleEngine.SOLVED and good_solve["revealed"] == ["green"], "solver solves it and reveals green (%s)" % [good_solve])
	var any_ok := _hidden_level({"any": [{"event": "piece_exited", "piece_id": "green"}, {"event": "color_exits_at_least", "color": "blue", "count": 1}]})
	_ok(_codes(any_ok).is_empty(), "any with one possible branch: accepted")
	_ok(CampaignRules.solver_reveals(any_ok)["revealed"] == ["green"], "solver reveals green through the possible branch")
	# Negative fixtures: each is still parsed by LevelValidator (historical parsing unchanged).
	var negatives := {
		"no reveal trigger": _hidden_level(null),
		"reveal needs the hidden piece itself to leave": _hidden_level({"event": "piece_exited", "piece_id": "green"}),
		"colour count needs more blue pieces than exist": _hidden_level({"event": "color_exits_at_least", "color": "blue", "count": 2}),
		"colour count of its own colour only": _hidden_level({"event": "color_exits_at_least", "color": "green", "count": 1}),
		"all with an impossible branch": _hidden_level({"all": [{"event": "piece_exited", "piece_id": "blue"}, {"event": "piece_exited", "piece_id": "green"}]}),
		"optional hidden piece, no trigger": _hidden_level(null, false),
	}
	for name in negatives:
		var defn: Dictionary = negatives[name]
		_ok(LevelValidator.validate_v2(defn).is_empty(), "validator still accepts: %s" % name)
		_ok(_codes(defn) == ["HIDDEN_WITHOUT_REVEAL"], "campaign rules reject: %s (%s)" % [name, _codes(defn)])
	var cycle := _with_orange(_hidden_level({"event": "piece_exited", "piece_id": "orange"}), {"event": "piece_exited", "piece_id": "green"})
	var flagged: Array = []
	for d in CampaignRules.check(cycle):
		flagged.append([str(d["code"]), str(d["path"])])
	_ok(LevelValidator.validate_v2(cycle).is_empty() and flagged == [["HIDDEN_WITHOUT_REVEAL", "pieces[1]"], ["HIDDEN_WITHOUT_REVEAL", "pieces[2]"]], "reveal cycle (green waits on orange, orange on green): both hidden pieces rejected (%s)" % [flagged])
	var chain := _with_orange(_hidden_level({"event": "piece_exited", "piece_id": "orange"}), {"event": "piece_exited", "piece_id": "blue"})
	_ok(LevelValidator.validate_v2(chain).is_empty() and _codes(chain).is_empty(), "reveal chain (blue reveals orange, orange reveals green): accepted (%s)" % [_codes(chain)])
	_ok(CampaignRules.solver_reveals(chain)["revealed"] == ["green", "orange"], "solver reveals the whole chain (%s)" % [CampaignRules.solver_reveals(chain)])
	var unsolvable := CampaignRules.solver_reveals(negatives["no reveal trigger"])
	_ok(unsolvable["status"] != PuzzleEngine.SOLVED and unsolvable["unrevealed"] == ["green"], "solver confirms: a required hidden piece with no reveal is unsolvable (%s)" % [unsolvable])
	var optional := CampaignRules.solver_reveals(negatives["optional hidden piece, no trigger"])
	_ok(optional["status"] == PuzzleEngine.SOLVED and optional["unrevealed"] == ["green"], "solver: an optional unrevealable piece still solves and is never revealed, so only the static rule catches it (%s)" % [optional])
	# Rendering of the hidden piece and its reveal source.
	var view := _board(adv2)
	var session := PuzzleSessionV2.open(adv2)
	view.show_state(adv2, session.state)
	_ok(view.gate_notes() == PackedStringArray(["Hidden block appears when blue block 1 leaves."]), "hidden text names its reveal source (%s)" % [view.gate_notes()])
	var marked := {}
	for m in _items(view, "marker"):
		marked[str(m["piece"])] = int(m["number"])
	_ok(marked == {"blue": 1}, "the reveal source carries marker 1 (%s)" % [marked])
	view._process(0.0)
	var green_sprite: Node2D = view.piece_sprites().get("green", null)
	_ok(green_sprite != null and not green_sprite.visible, "the hidden piece's sprite is not shown before the reveal")
	_commit(view, session, _exit_action(adv2, session.state, "blue"))
	view._process(0.0)
	_ok(bool(session.state.pieces["green"]["revealed"]) and view.gate_notes().is_empty() and _items(view, "marker").is_empty(), "after blue leaves: revealed, text and marker gone")
	_ok(green_sprite.visible, "the revealed piece's sprite is shown")
	_undo(view, session)
	view._process(0.0)
	_ok(view.gate_notes().size() == 1 and _items(view, "marker").size() == 1 and not green_sprite.visible, "undo: hidden again with its text and marker")
	view.queue_free()
	# The campaign folders meet the rules (no shipped level file is changed by this branch).
	for dir in ["res://levels_v2/gate_proto/", "res://levels_v2/chapter1/"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".json"):
				_ok(CampaignRules.check(_read(dir + f)).is_empty(), "%s%s meets the campaign rules" % [dir.trim_prefix("res://"), f])
	_end("_hidden_and_reveal_rules")

# ------------------------------------------------------------------------------ M-06

func _blocker_counter_deprecation() -> void:
	var defn := _read("res://levels_v2/benchmark_advanced/adv_002.json")
	var with_counter: Dictionary = defn.duplicate(true)
	with_counter["blockers"][0]["counter_remaining"] = 2
	_ok(LevelValidator.validate_v2(with_counter).is_empty(), "validator still parses blocker counter_remaining (historical files unaffected)")
	_ok(int(PuzzleState.from_definition(with_counter).blockers["b1"]["counter_remaining"]) == 2, "engine still stores it in state")
	var found: Array = []
	for d in CampaignRules.check(with_counter):
		found.append([str(d["code"]), str(d["path"])])
	_ok(found == [["DEPRECATED_FIELD", "blockers[0].counter_remaining"]], "campaign rules refuse it for new content (%s)" % [found])
	_ok(CampaignRules.check(defn).is_empty(), "the same level without the field passes")
	# It is never decremented: playing the solver's solution leaves it untouched.
	var session := PuzzleSessionV2.open(with_counter)
	var solved := SolverV2.solve(with_counter, session.state, 200000)
	for a in solved["witness"]:
		session.commit(a)
	_ok(session.is_won() and int(session.state.blockers["b1"]["counter_remaining"]) == 2, "no effect or rule decrements it (still 2 after a win)")
	# Inventory: no level file sets it.
	var users: Array = []
	for dir in ["res://levels_v2/benchmark/", "res://levels_v2/benchmark_advanced/", "res://levels_v2/chapter1/", "res://levels_v2/gate_proto/", "res://levels_v2/pilot/", "res://levels_v2/td36/"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".json") and FileAccess.get_file_as_string(dir + f).contains("counter_remaining"):
				users.append(dir + f)
	_ok(users.is_empty(), "no level file under levels_v2 sets blocker counter_remaining (%s)" % [users])
	_end("_blocker_counter_deprecation")

# ------------------------------------------------------------------------------ M-08

## Colour-blind simulation (Machado, Oliveira and Fernandes 2009, severity 1.0, linear RGB) of
## the six piece colours: which pairs could be confused, so colour alone is not enough.
const CVD := {
	"protanopia": [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]],
	"deuteranopia": [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]],
	"tritanopia": [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.303900]],
}

static func simulate(c: Color, m: Array) -> Color:
	var lin := func(v: float) -> float: return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)
	var enc := func(v: float) -> float: return clampf(v * 12.92 if v <= 0.0031308 else 1.055 * pow(maxf(v, 0.0), 1.0 / 2.4) - 0.055, 0.0, 1.0)
	var rgb := [lin.call(c.r), lin.call(c.g), lin.call(c.b)]
	var out := []
	for row in m:
		out.append(enc.call(row[0] * rgb[0] + row[1] * rgb[1] + row[2] * rgb[2]))
	return Color(out[0], out[1], out[2])

func _accessibility() -> void:
	var tokens := ThemeTokens.carved_pearl()
	var colours: Array = tokens.pieces.keys()
	var glyphs := {}
	for c in colours:
		glyphs[ThemeTokens.glyph_for(c)] = c
	_ok(glyphs.size() == colours.size(), "every piece colour has its own symbol (%s)" % [glyphs])
	var sizes := {}
	for g in glyphs.keys():
		sizes[BoardSkin.glyph(g, Vector2.ZERO, 10.0).size()] = g
	_ok(sizes.size() == glyphs.size(), "symbol outlines are distinct shapes (point counts %s)" % [sizes.keys()])
	var confusable := 0
	for kind in CVD:
		for i in colours.size():
			for j in range(i + 1, colours.size()):
				var a := simulate(tokens.piece_color(colours[i]), CVD[kind])
				var b := simulate(tokens.piece_color(colours[j]), CVD[kind])
				if Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length() < 0.15:
					confusable += 1
					print("     %s: %s and %s look alike; symbols %s and %s tell them apart" % [kind, colours[i], colours[j], ThemeTokens.glyph_for(colours[i]), ThemeTokens.glyph_for(colours[j])])
	_ok(confusable > 0, "simulation finds colour pairs a colour-blind player could confuse (%d), so every cue carries a symbol" % confusable)
	# Contrast of cue ink on its fill (WCAG 2: 3:1 for graphics, 4.5:1 for small text).
	for c in colours:
		var fill := tokens.piece_color(c)
		var ink := BoardViewV2.ink_for(fill)
		_ok(BoardViewV2.contrast_ratio(ink, fill) >= 3.0, "requirement chip %s: ink contrast %.2f >= 3" % [c, BoardViewV2.contrast_ratio(ink, fill)])
		var pale := fill.lerp(Color.WHITE, 0.55)
		_ok(BoardViewV2.contrast_ratio(BoardViewV2.ink_for(pale), pale) >= 4.5, "met chip %s: ink contrast %.2f >= 4.5" % [c, BoardViewV2.contrast_ratio(BoardViewV2.ink_for(pale), pale)])
	_ok(BoardViewV2.contrast_ratio(Color.WHITE, BoardViewV2.CUE_INK) >= 4.5, "count and next chips: white on navy %.2f >= 4.5" % BoardViewV2.contrast_ratio(Color.WHITE, BoardViewV2.CUE_INK))
	# Every coloured cue on every advanced level carries its symbol at three view sizes, and no
	# cue is drawn smaller than the minimum.
	for size in [Vector2(331, 504), Vector2(392, 700), Vector2(662, 983)]:
		for path in AdvancedCatalog.list_paths():
			var defn := AdvancedCatalog.read_definition(path)
			var view := _board(defn, size)
			var all_ok := true
			for item in view.cue_plan():
				if item.has("colour"):
					all_ok = all_ok and str(item.get("glyph", "")) == ThemeTokens.glyph_for(str(item["colour"]))
			_ok(all_ok and not view.cue_plan().is_empty(), "%s at %s: every coloured cue has its symbol" % [defn["id"], size])
			_ok(view.cue_radius() >= BoardViewV2.CUE_MIN_RADIUS, "%s at %s: cue radius %.1f px >= %.0f" % [defn["id"], size, view.cue_radius(), BoardViewV2.CUE_MIN_RADIUS])
			view.queue_free()
	_end("_accessibility")

# ------------------------------------------------------------------------------ non-regression

## The unskinned board (Classic, Pilot, QA routes) has no cue or door layers; a Classic level has
## nothing to explain, so GameScreen shows no note.
func _unskinned_and_classic_untouched() -> void:
	var defn := _read("res://levels_v2/benchmark_advanced/adv_001.json")
	var plain := BoardViewV2.new()
	root.add_child(plain)
	plain.size = VIEW
	plain.show_state(defn, PuzzleState.from_definition(defn))
	_ok(plain.cue_plan().is_empty() and plain.door_plan().is_empty() and plain._cues == null and plain._skin_doors == null, "unskinned: no cue or door layers")
	plain.queue_free()
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://levels/level_001.json"))
	var loaded := LevelLoader.load_definition(raw if raw is Dictionary else {})
	_ok(bool(loaded["ok"]) and GateLook.notes(loaded["definition"], PuzzleState.from_definition(loaded["definition"])).is_empty(), "Classic level 1 loads and has nothing to explain")
	_end("_unskinned_and_classic_untouched")

## Every door of every v2 level is drawn from its live look on the Pearl skin; Chapter 1 and the
## prototypes keep single-colour open doors with no cues.
func _door_looks_cover_all_levels() -> void:
	for dir in ["res://levels_v2/benchmark/", "res://levels_v2/benchmark_advanced/", "res://levels_v2/chapter1/", "res://levels_v2/gate_proto/", "res://levels_v2/pilot/", "res://levels_v2/td36/"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".json"):
				continue
			var defn := _read(dir + f)
			var view := _board(defn)
			var plan := view.door_plan()
			var ok := plan.size() == view.skin.gate_ids.size() and view.skin.bad_polygons == 0
			for gate in defn["gates"]:
				var look := GateLook.describe(defn, gate, PuzzleState.from_definition(defn))
				ok = ok and plan.has(gate["id"]) and plan[gate["id"]]["colours"] == look["colours"]
				ok = ok and _door_ops_show(view, str(gate["id"]), look["colours"], bool(look["locked"]))
			if dir.contains("chapter1") or dir.contains("gate_proto"):
				for gid in plan:
					ok = ok and (plan[gid]["colours"] as Array).size() == 1 and not bool(plan[gid]["locked"])
				ok = ok and view.cue_plan().is_empty() and view.gate_notes().is_empty()
			_ok(ok, "%s%s: every door drawn from its live look, symbols present, no dropped shapes" % [dir.trim_prefix("res://levels_v2/"), f])
			view.queue_free()
	_end("_door_looks_cover_all_levels")
