class_name BoardViewV2
extends Control
## Presentation and touch intent for v2. Gameplay commits only through PuzzleEngine.
## Pixel positions are never read back as rules.

signal commit_requested(action: PuzzleAction)
signal grabbed
signal bumped
## A door pulse started (skinned path): the controller may add a light haptic tick.
signal door_pulsed(gate_id: String)
## The mechanic state on screen changed (a step played, undo, restart): gate_notes() may differ.
signal shown_changed

const EASE_SPEED := 16.0
const TEX_CRATE := preload("res://assets/art08/board/blockers/crate.png")
const TEX_HIDDEN := preload("res://assets/art08/board/blockers/metal_locked.png")
## GP-1 step 2c feedback, skinned path only (ART_SPEC motion table). The unskinned drawing and
## the move / exit step times below are unchanged.
const BUMP_TIME := 0.08
const ALIGN_FADE := 0.12
const PULSE_TIME := 0.25
const WIN_STAGGER := 0.08
const WIN_GLOW_TIME := 0.45
## A drag pushed past its last legal position gives at most this many cells (rubber band),
## and counts as a press into the obstacle once it is this far past.
const RUBBER := 0.08
const PRESS_PAST := 0.15
## A clear exit commits once the finger travels this far past the last in-board
## landing, measured in cells. Releasing on that landing stays a normal move.
const EXIT_PAST := 0.34
## System gesture bands eat the last part of a swipe. Inside the screen-edge
## zone the same exit needs only this shorter push past the last landing.
const EXIT_PAST_AT_EDGE := 0.12
const EDGE_ZONE := 48.0
## Project settings that tune the two thresholds above (M1.3 D4); the constants are the
## defaults and the fallback for a missing or non-positive value.
const EXIT_PAST_SETTING := "gameplay/exit_past"
const EXIT_PAST_EDGE_SETTING := "gameplay/exit_past_edge"
## Layout constants live in BoardGeometry (shared with theme skins); kept here as aliases for
## existing callers. Frame band width in cells; space above / below the frame; part of the
## frame band a gate slot occupies (the rest stays an unbroken outer rim).
const FRAME_RATIO := BoardGeometry.FRAME_RATIO
const FRAME_GAP_Y := BoardGeometry.FRAME_GAP_Y
const GATE_DEPTH := BoardGeometry.GATE_DEPTH

var definition: Dictionary = {}
var state: PuzzleState
var input_locked := false
## Centre the board vertically in this view (GameScreen). Off keeps the top-aligned layout the
## pilot / QA screens use. Presentation only: touch mapping follows the same _origin.
var center_vertically := false

## Optional theme skin (GP-1). Null keeps the original drawing code unchanged (Classic, Pilot,
## QA routes). With a skin, the static board (frame, well, cells, openings) comes from it: a
## base layer behind the pieces and a lip layer over them. Input and animation are the same.
var skin: BoardSkin = null
var _skin_base: BoardSkin.Layer = null
var _skin_lip: BoardSkin.Layer = null
var _skin_pieces := {}   # piece id -> BoardSkin.PieceSprite
var _skin_def: Dictionary = {}
var _skin_cell := -1.0
var _skin_origin := Vector2.INF
## Skinned feedback state. Piece sprites live in a clip box the size of the frame, so an exit
## is cropped at the frame's outer edge; the fx layer (door pulses, win glow) is over the lip.
var _piece_clip: Control = null
var _fx: Node2D = null
var _fx_live := false
## R2 state-true layers (skinned): the doors layer replays each door's look for the shown state
## (behind the view's own drawing, after the base); the cues layer, over the lip, draws the
## padlocks, counts, next-colour chips, unlock requirements and piece markers (cue_plan()).
var _skin_doors: Node2D = null
var _cues: Node2D = null
var _door_sig := ""
var _notes_sig := ""
var _drop := {}                    # {id, px}: where the last drag was released
var _bump := {}                    # {id, dir, t}
var _align := {}                   # gate id -> 0..1 threshold highlight
var _drag_doors := {}              # gate id -> direction, legal exits of the dragged piece
var _limit_cache := {}             # direction -> _limits() result for the current drag
var _pulses: Array[Dictionary] = []   # {gate, t}; t < 0 waits (win stagger)
var _win_pending := false
var _win_t := -1.0

## Current layout (BoardGeometry.fit); _cell and _origin mirror it for the drawing code.
var geometry := BoardGeometry.new()
var _cell := 48.0
var _origin := Vector2.ZERO
var _visual := {}
var _drag_id := ""
var _drag_origin := Vector2i.ZERO
var _grab := Vector2.ZERO
var _axis := ""
var _drag_px := 0.0
var _pointer := Vector2.ZERO
var _dragging := false
var _exits: Array[Dictionary] = []
## Presentation queue (M1.2 plan R1). `state` stays the authoritative PuzzleState and
## drives geometry; `_shown` holds the mechanic flags the player has seen so far (gate
## mode / counter / phase, blocker, reveal). Each queued step copies one event's
## end-visual from `state` into `_shown`, so the picture never runs ahead of the animation
## and nothing here ever writes PuzzleState. Draining every step lands exactly on `state`.
var _shown: PuzzleState = null
var _steps: Array[Dictionary] = []
var _step_t := 0.0
var _step_begun := false
var perf_board_draws := 0
var perf_cues_draws := 0
var perf_doors_draws := 0
var perf_process_usec := 0
var perf_layout_usec := 0
var perf_last_input_usec := 0
var _cached_geo: Dictionary = {}
var _cached_geo_def: Dictionary = {}
var _layout_def: Dictionary = {}
var _layout_size := Vector2(-1, -1)
var _layout_center := false
var _board_dirty := true
var _cues_dirty := true
var _cues_follow_pieces := false
var _last_preview_key := ""
var _sprites_dirty := true
var _state_dirty := true

func reset_perf_counters() -> void:
	perf_board_draws = 0
	perf_cues_draws = 0
	perf_doors_draws = 0
	perf_process_usec = 0
	perf_layout_usec = 0
	perf_last_input_usec = 0
var _flashes: Array[Dictionary] = []
const STEP_MOVE := 0.18
const STEP_EXIT := 0.34
const STEP_EVENT := 0.30
const FLASH_TIME := 0.30
const SHOWN_EVENTS := [PuzzleEvent.GATE_COUNTER_CHANGED, PuzzleEvent.GATE_UNLOCKED, PuzzleEvent.BLOCKER_REMOVED, PuzzleEvent.PIECE_REVEALED]

func note_exit(piece_id: String, direction: String) -> void:
	if state == null or not state.pieces.has(piece_id):
		return
	var origin: Vector2i = state.pieces[piece_id]["pos"]
	var from: Vector2 = _visual.get(piece_id, _px(origin))
	var item := {"id": piece_id, "dir": direction, "from": from, "t": 0.0}
	if skin != null:
		# Skinned: start where the finger let go, and slide until the sprite has fully left the
		# frame (it is cropped there), so the piece vanishes under the lip instead of fading.
		var gate := ""
		if str(_drop.get("id", "")) == piece_id:
			from = _drop["px"]
			item["from"] = from
			gate = str(_drop.get("gate", ""))
		_drop = {}
		item["dist"] = exit_distance(piece_id, from, direction)
		# The committed action names its gate; the span match is the fallback for callers
		# that note an exit without a drag.
		item["gate"] = gate if gate != "" else _exit_gate(piece_id, origin, direction)
	_exits.append(item)

## Pixels an exiting sprite at `from` travels along `direction` until its body and shadows are
## all past the frame's outer edge.
func exit_distance(piece_id: String, from: Vector2, direction: String) -> float:
	var body := skin.piece_body(piece_id) if skin != null else PackedVector2Array()
	if body.is_empty():
		return _cell * 1.55
	var box := Rect2(body[0], Vector2.ZERO)
	for p in body:
		box = box.expand(p)
	box = Rect2(from + box.position, box.size).grow(_cell * 0.3)
	var frame := frame_rect()
	var d := 0.0
	match direction:
		"right": d = frame.end.x - box.position.x
		"left": d = box.end.x - frame.position.x
		"down": d = frame.end.y - box.position.y
		"up": d = box.end.y - frame.position.y
	return maxf(0.0, d)

## The gate a piece at `origin` leaves through along `direction`, or "".
func _exit_gate(piece_id: String, origin: Vector2i, direction: String) -> String:
	var side: String = {"left": "left", "right": "right", "up": "top", "down": "bottom"}.get(direction, "")
	var geo := PuzzleEngine._geometry(definition)
	if side == "" or not geo.has(piece_id):
		return ""
	for gate in definition.get("gates", []):
		if typeof(gate) != TYPE_DICTIONARY or str(gate.get("side", "")) != side:
			continue
		var lo := int(gate.get("lo", 0))
		var hi := int(gate.get("hi", lo))
		var inside := true
		for offset in geo[piece_id]["offsets"]:
			var cell: Vector2i = origin + offset
			var along := cell.y if side == "left" or side == "right" else cell.x
			if along < lo or along > hi:
				inside = false
		if inside:
			return str(gate.get("id", ""))
	return ""

func show_state(next_definition: Dictionary, next_state: PuzzleState, keep_exits: bool = false) -> void:
	definition = next_definition
	state = next_state
	if not is_same(_cached_geo_def, next_definition):
		_cached_geo = PuzzleEngine._geometry(next_definition)
		_cached_geo_def = next_definition
	_dragging = false
	_drag_id = ""
	_axis = ""
	_visual.clear()
	_limit_cache.clear()
	_drag_doors.clear()
	if not keep_exits:
		# A fresh board (load, restart): no feedback carries over from the previous one.
		_exits.clear()
		_pulses.clear()
		_bump = {}
	# Skinned win presentation: plays once the winning move's steps and exit have finished.
	_win_pending = skin != null and PuzzleEngine.is_won(next_definition, next_state)
	_win_t = -1.0
	_state_dirty = true
	_board_dirty = true
	_cues_dirty = true
	_sprites_dirty = true
	_refresh_state_layers()
	queue_redraw()

func set_locked(locked: bool) -> void:
	input_locked = locked
	if locked:
		_dragging = false
		_drag_id = ""
		_limit_cache.clear()
		_drag_doors.clear()

## Present one committed action as an ordered sequence. Call after show_state() has
## installed the new authoritative state. `previous` is the state before the commit; it is
## duplicated, never mutated (the session keeps it as its undo snapshot). Steps: the move
## itself, then each mechanic event in PuzzleEvent.sort_stable order (plan R1).
func begin_transition(previous: PuzzleState, events: Array, leaving: bool) -> void:
	fast_forward()
	_shown = previous.duplicate()
	_steps.append({"kind": "move", "subject": "", "time": STEP_EXIT if leaving else STEP_MOVE})
	for event in PuzzleEvent.sort_stable(events):
		var kind := str(event.type)
		if kind in SHOWN_EVENTS:
			_steps.append({"kind": kind, "subject": str(event.subject_id), "time": STEP_EVENT})
	_step_t = 0.0
	_step_begun = false
	_state_dirty = true
	_board_dirty = true
	_cues_dirty = true
	_sprites_dirty = true
	queue_redraw()

## True while queued steps remain; the controller keeps input locked until this is false.
## Skinned: also true until the win presentation has played, so a win card waits for it.
func transition_active() -> bool:
	return not _steps.is_empty() or _win_pending

## Pending step kinds in play order (tests and diagnostics).
func pending_steps() -> Array:
	var out: Array = []
	for step in _steps:
		out.append(str(step["kind"]))
	return out

## Mechanic flags currently on screen: the presentation copy mid-transition, otherwise the
## authoritative state.
func shown_state() -> PuzzleState:
	return _shown if _shown != null else state

## Apply every pending step's end-visual at once. Steps copy from `state`, so this lands
## exactly on the authoritative picture; it only skips tweens and never writes PuzzleState.
func fast_forward() -> void:
	if _shown != null:
		for step in _steps:
			_apply_step(step)
	_steps.clear()
	_step_t = 0.0
	_step_begun = false
	_shown = null
	_flashes.clear()
	_state_dirty = true
	_board_dirty = true
	_cues_dirty = true
	_sprites_dirty = true
	queue_redraw()

## Settle any transition and drop exit slides so the next redraw is the authoritative state.
## Used by Undo / Restart / level load and any interruption (plan R2).
func reconcile() -> void:
	fast_forward()
	_exits.clear()
	_clear_feedback()

func _clear_feedback() -> void:
	_pulses.clear()
	_bump = {}
	_drop = {}
	_align.clear()
	_win_pending = false
	_win_t = -1.0

## Advance the queue by `delta` seconds. A move step applies its visual (gate phase) once the
## piece has landed; an event step applies its visual, with a ring, as it begins. A long
## frame drains several steps at once instead of stalling.
func advance_transition(delta: float) -> void:
	if _steps.is_empty():
		return
	if not _step_begun:
		_begin_step(_steps[0])
	_step_t += delta
	while not _steps.is_empty() and _step_t >= float(_steps[0]["time"]):
		_step_t -= float(_steps[0]["time"])
		var done: Dictionary = _steps.pop_front()
		_step_begun = false
		if str(done["kind"]) == "move":
			_apply_step(done)
		if not _steps.is_empty():
			_begin_step(_steps[0])
	if _steps.is_empty():
		_step_t = 0.0
		_shown = null
		_state_dirty = true
		_board_dirty = true
		_cues_dirty = true
		_sprites_dirty = true
	queue_redraw()

func _begin_step(step: Dictionary) -> void:
	_step_begun = true
	var kind := str(step["kind"])
	if kind == "move":
		return
	_apply_step(step)
	var pos = _event_center(kind, str(step["subject"]))
	if pos != null:
		_flashes.append({"pos": pos, "t": 0.0, "kind": kind, "subject": str(step["subject"])})

## Copy one event's end-visual from the authoritative state into the presentation copy.
## shortcut: a counter is shown at its committed value, so two decrements of one gate in a
## single commit read as one change; step counters through if a level ever does that.
func _apply_step(step: Dictionary) -> void:
	if _shown == null or state == null:
		return
	var subject := str(step["subject"])
	match str(step["kind"]):
		"move":
			for gid in state.gates.keys():
				if state.gates[gid].has("phase") and _shown.gates.has(gid):
					_shown.gates[gid]["phase"] = int(state.gates[gid]["phase"])
			# The pieces that left on this move are gone once it has played; exit-based
			# conditions (unlock_when, triggers) read these two fields.
			for pid in state.pieces.keys():
				if _shown.pieces.has(pid):
					_shown.pieces[pid]["active"] = bool(state.pieces[pid]["active"])
			_shown.event_counters = state.event_counters.duplicate()
		PuzzleEvent.GATE_COUNTER_CHANGED:
			if state.gates.has(subject) and _shown.gates.has(subject):
				_shown.gates[subject]["counter_remaining"] = int(state.gates[subject]["counter_remaining"])
		PuzzleEvent.GATE_UNLOCKED:
			if state.gates.has(subject) and _shown.gates.has(subject):
				_shown.gates[subject]["mode"] = str(state.gates[subject]["mode"])
		PuzzleEvent.BLOCKER_REMOVED:
			if state.blockers.has(subject) and _shown.blockers.has(subject):
				_shown.blockers[subject]["active"] = bool(state.blockers[subject]["active"])
		PuzzleEvent.PIECE_REVEALED:
			if state.pieces.has(subject) and _shown.pieces.has(subject):
				_shown.pieces[subject]["revealed"] = bool(state.pieces[subject]["revealed"])
		PuzzleEvent.PIECE_SPAWNED:
			if state.pieces.has(subject) and _shown.pieces.has(subject):
				_shown.pieces[subject] = state.pieces[subject].duplicate()
				_shown.spawners = state.spawners.duplicate()
				_visual[subject] = _px(state.pieces[subject]["pos"])

func _event_center(kind: String, subject: String):
	var board: Dictionary = definition.get("board", {})
	var cols := int(board.get("cols", 1))
	var rows := int(board.get("rows", 1))
	if kind == PuzzleEvent.GATE_UNLOCKED or kind == PuzzleEvent.GATE_COUNTER_CHANGED:
		for gate in definition.get("gates", []):
			if typeof(gate) == TYPE_DICTIONARY and str(gate.get("id", "")) == subject:
				var lo := int(gate.get("lo", 0))
				var hi := int(gate.get("hi", lo))
				var mid := (float(lo + hi) + 1.0) * 0.5 * _cell
				match str(gate.get("side", "")):
					"left": return _origin + Vector2(0.0, mid)
					"right": return _origin + Vector2(cols * _cell, mid)
					"top": return _origin + Vector2(mid, 0.0)
					"bottom": return _origin + Vector2(mid, rows * _cell)
				return null
		return null
	if kind == PuzzleEvent.PIECE_REVEALED and state != null and state.pieces.has(subject):
		return _px(state.pieces[subject]["pos"]) + Vector2(_cell, _cell) * 0.5
	if kind == PuzzleEvent.BLOCKER_REMOVED:
		for blocker in definition.get("blockers", []):
			if typeof(blocker) == TYPE_DICTIONARY and str(blocker.get("id", "")) == subject:
				var c = blocker.get("cell", null)
				if typeof(c) == TYPE_ARRAY and c.size() == 2:
					return _px(Vector2i(int(c[0]), int(c[1]))) + Vector2(_cell, _cell) * 0.5
		return null
	return null

static func choose_action(actions: Array, origin: Vector2i, direction: String, steps: int) -> PuzzleAction:
	if steps <= 0 or direction == "":
		return null
	var exit_action: PuzzleAction = null
	var max_dist := 0
	var by_dist := {}
	for item in actions:
		var action := item as PuzzleAction
		if action == null or action.direction != direction:
			continue
		if action.kind == PuzzleAction.EXIT:
			exit_action = action
			continue
		var dist := absi(action.landing.x - origin.x) + absi(action.landing.y - origin.y)
		by_dist[dist] = action
		if dist > max_dist:
			max_dist = dist
	if exit_action != null and steps > max_dist:
		return exit_action
	var want := mini(steps, max_dist)
	if by_dist.has(want):
		return by_dist[want]
	return null

## Cells of push past the last landing that turn a drag into an exit.
static func exit_past(near_edge: bool) -> float:
	var key := EXIT_PAST_EDGE_SETTING if near_edge else EXIT_PAST_SETTING
	var fallback := EXIT_PAST_AT_EDGE if near_edge else EXIT_PAST
	var value: Variant = ProjectSettings.get_setting(key, fallback)
	if not (value is float or value is int) or float(value) <= 0.0:
		return fallback
	return float(value)

static func steps_for_drag(travel_cells: float, max_dist: int, exit_ready: bool, near_edge: bool) -> int:
	if travel_cells < 0.5:
		return 0
	var past := exit_past(near_edge)
	if exit_ready and travel_cells >= float(max_dist) + past:
		return max_dist + 1
	var landed := int(round(travel_cells))
	if landed < 1:
		return 0
	return mini(landed, max_dist)

func _process(delta: float) -> void:
	var _perf_t0 := Time.get_ticks_usec()
	var had_exits := not _exits.is_empty()
	var still: Array[Dictionary] = []
	for item in _exits:
		item["t"] = float(item["t"]) + delta
		if float(item["t"]) < 0.34:
			still.append(item)
		elif str(item.get("gate", "")) != "":
			_start_pulse(str(item["gate"]), 0.0)
	_exits = still
	if had_exits and _exits.is_empty():
		_sprites_dirty = true
		_board_dirty = true
		_cues_dirty = true
	if skin != null:
		_advance_feedback(delta)
	if not _flashes.is_empty():
		var live: Array[Dictionary] = []
		for flash in _flashes:
			flash["t"] = float(flash["t"]) + delta
			if float(flash["t"]) < FLASH_TIME:
				live.append(flash)
		_flashes = live
		queue_redraw()
		if flash_layer() != self:
			flash_layer().queue_redraw()
	advance_transition(delta)
	if state == null:
		return
	if _state_dirty:
		var notes_sig := shown_state().canonical_text()
		if notes_sig != _notes_sig:
			_notes_sig = notes_sig
			shown_changed.emit()
		_state_dirty = false
	_layout()
	var visual_moving := false
	for id in state.pieces.keys():
		var piece: Dictionary = state.pieces[id]
		if not bool(piece["active"]):
			continue
		if _dragging and id == _drag_id:
			continue
		var target := _px(piece["pos"])
		if not _visual.has(id):
			# Skinned: a released piece eases on from where the finger let go.
			_visual[id] = _drop["px"] if skin != null and str(_drop.get("id", "")) == str(id) else target
			visual_moving = true
		else:
			var current: Vector2 = _visual[id]
			if current.distance_to(target) > 0.5:
				_visual[id] = current.lerp(target, minf(1.0, delta * EASE_SPEED))
				visual_moving = true
			elif current != target:
				_visual[id] = target
				visual_moving = true
	_drop = {}
	var animating := _dragging or visual_moving or not _exits.is_empty() or not _flashes.is_empty() or not _steps.is_empty() or not _align.is_empty() or not _bump.is_empty()
	var drag_visual_dirty := false
	if _dragging:
		var pkey := "%s:%s:%d" % [_drag_id, _axis, _drag_preview_steps()]
		if pkey != _last_preview_key:
			_last_preview_key = pkey
			drag_visual_dirty = true
	elif _last_preview_key != "":
		_last_preview_key = ""
		drag_visual_dirty = true
	if _sprites_dirty or animating:
		_sync_piece_sprites()
		_sprites_dirty = false
	_refresh_state_layers(visual_moving or _dragging or not _exits.is_empty())
	var board_anim := not _exits.is_empty() or not _flashes.is_empty() or not _steps.is_empty() or not _align.is_empty() or not _bump.is_empty()
	if _board_dirty or board_anim or drag_visual_dirty:
		queue_redraw()
		_board_dirty = false
	perf_process_usec += Time.get_ticks_usec() - _perf_t0

## Skinned: redraw the doors layer when the shown gate state changes (a replay of prebuilt
## looks), and the cues layer every frame (markers follow moving pieces; a few small shapes).
func _refresh_state_layers(pieces_moving: bool = true) -> void:
	if skin == null or _skin_doors == null:
		return
	if _state_dirty or _door_sig == "":
		var shown := shown_state()
		var sig := str(shown.gates) if shown != null else ""
		if sig != _door_sig:
			_door_sig = sig
			_skin_doors.queue_redraw()
			_cues_dirty = true
		_cues_follow_pieces = shown != null and not _reveal_sources(shown).is_empty()
	if _cues_dirty or (pieces_moving and _cues_follow_pieces):
		_cues.queue_redraw()
		_cues_dirty = false

## Skinned feedback clocks: bump, threshold highlight, door pulses and the win presentation.
func _advance_feedback(delta: float) -> void:
	if not _bump.is_empty():
		_bump["t"] = float(_bump["t"]) + delta
		if float(_bump["t"]) >= BUMP_TIME:
			_bump = {}
	if not _drag_doors.is_empty() or not _align.is_empty():
		for gid in skin.gate_ids:
			var on := _dragging and _drag_doors.has(gid) and (_axis == "" or _axis == str(_drag_doors[gid]))
			var lit := move_toward(float(_align.get(gid, 0.0)), 1.0 if on else 0.0, delta / ALIGN_FADE)
			if lit > 0.0:
				_align[gid] = lit
			else:
				_align.erase(gid)
	for i in range(_pulses.size() - 1, -1, -1):
		var pulse: Dictionary = _pulses[i]
		var was := float(pulse["t"])
		pulse["t"] = was + delta
		if was < 0.0 and float(pulse["t"]) >= 0.0:
			door_pulsed.emit(str(pulse["gate"]))
		if float(pulse["t"]) >= PULSE_TIME:
			_pulses.remove_at(i)
	if _win_pending:
		if _win_t < 0.0 and _steps.is_empty() and _exits.is_empty():
			_win_t = 0.0
			# One pulse per door per event: a door still pulsing for the winning exit is not
			# pulsed (and its haptic tick not fired) a second time by the win.
			var pulsing := {}
			for pulse in _pulses:
				pulsing[str(pulse["gate"])] = true
			for i in skin.gate_ids.size():
				if not pulsing.has(skin.gate_ids[i]):
					_start_pulse(skin.gate_ids[i], -WIN_STAGGER * float(i + 1))
		elif _win_t >= 0.0:
			_win_t += delta
			if _win_t >= win_duration():
				_win_pending = false
	var live_fx := not _pulses.is_empty() or (_win_t >= 0.0 and _win_t < win_duration())
	if _fx != null and (live_fx or _fx_live):
		_fx.queue_redraw()
	_fx_live = live_fx

## Length of the skinned win presentation: the rim glow and one staggered pulse per door.
func win_duration() -> float:
	var doors := skin.gate_ids.size() if skin != null else 0
	return maxf(WIN_GLOW_TIME, WIN_STAGGER * float(doors) + PULSE_TIME)

func _start_pulse(gate_id: String, t: float) -> void:
	if skin == null or skin.gate_index(gate_id) < 0:
		return
	_pulses.append({"gate": gate_id, "t": t})
	if t >= 0.0:
		door_pulsed.emit(gate_id)

## Where transition flashes are drawn. Skinned: the fx layer, the board's last child, so a flash
## shows over the piece sprites and the frame lip but stays under anything GameScreen layers over
## the board (win and pause cards). Unskinned: the view itself, over its own piece drawing.
func flash_layer() -> CanvasItem:
	return _fx if skin != null and _fx != null else self

## An expanding, fading ring at each committed event's location.
func _draw_flashes(canvas: CanvasItem) -> void:
	for flash in _flashes:
		var ft := clampf(float(flash["t"]) / FLASH_TIME, 0.0, 1.0)
		var radius := _cell * (0.2 + ft * 0.5)
		canvas.draw_arc(flash["pos"], radius, 0.0, TAU, 24, Color(1, 1, 1, (1.0 - ft) * 0.9), maxf(2.0, _cell * 0.07))
		# Unlock (skinned): an opened padlock fades where the closed one was, so the change is
		# shown by shape, not only by the door's colour returning.
		if skin != null and str(flash.get("kind", "")) == PuzzleEvent.GATE_UNLOCKED:
			var i := skin.gate_index(str(flash.get("subject", "")))
			if i >= 0:
				_glyph_lock_on(canvas, skin.lock_points[i], true, 1.0 - ft)

## Door pulses (a halo in the door colour), the win rim glow and transition flashes, drawn over
## the pieces and the frame lip.
func _draw_fx() -> void:
	if skin == null:
		return
	_draw_flashes(_fx)
	for pulse in _pulses:
		var t := float(pulse["t"])
		var i := skin.gate_index(str(pulse["gate"]))
		if t < 0.0 or i < 0:
			continue
		var k := 1.0 - clampf(t / PULSE_TIME, 0.0, 1.0)
		var colour: Color = skin.live_door_colour(i, definition, shown_state())
		colour.a = skin.tokens.pulse_alpha * k * k
		for layer in skin.halos[i]:
			_fx.draw_colored_polygon(layer, colour)
	if _win_t >= 0.0 and _win_t < WIN_GLOW_TIME and skin.well_rim.size() > 2:
		var a := sin(PI * _win_t / WIN_GLOW_TIME)
		var glow := skin.tokens.glow
		if skin.well_shape.size() > 2:
			_fx.draw_colored_polygon(skin.well_shape, Color(1, 1, 1, 0.12 * a))
		for band in [[0.34, 0.22], [0.18, 0.34], [0.07, 0.8]]:
			glow.a = float(band[1]) * a
			_fx.draw_polyline(skin.well_rim, glow, _cell * float(band[0]), true)

## The frame is fitted together with the board: its outer edge spans the view's width (the
## same content edges as the HUD buttons) unless the height is the limit, and it never
## leaves the view. Gates are drawn inside the frame band.
func _layout() -> void:
	var _lt0 := Time.get_ticks_usec()
	if not is_same(_layout_def, definition) or _layout_size != size or _layout_center != center_vertically:
		geometry.refit(definition.get("board", {}), size, center_vertically)
		_layout_def = definition
		_layout_size = size
		_layout_center = center_vertically
		_cell = geometry.cell
		_origin = geometry.origin
		_board_dirty = true
		_cues_dirty = true
		_sprites_dirty = true
	if skin != null and not definition.is_empty() and _cell >= 4.0:
		if not is_same(_skin_def, definition) or _skin_cell != _cell or _skin_origin != _origin:
			skin.rebuild(definition, geometry)
			_skin_def = definition
			_skin_cell = _cell
			_skin_origin = _origin
			var frame := frame_rect()
			_piece_clip.position = frame.position
			_piece_clip.size = frame.size
			_skin_base.queue_redraw()
			_skin_lip.queue_redraw()
			_fx.queue_redraw()
			_skin_doors.queue_redraw()
			_cues.queue_redraw()
			_door_sig = ""
			_rebuild_piece_sprites()
	perf_layout_usec += Time.get_ticks_usec() - _lt0

## One sprite per piece, inside the frame-sized clip box between the base and the lip layer;
## the lip stays on top so a piece leaving through an opening passes under the frame, and the
## clip crops it at the frame's outer edge.
func _rebuild_piece_sprites() -> void:
	_clear_piece_sprites()
	if skin == null:
		return
	for id in skin.piece_ids():
		var sprite := BoardSkin.PieceSprite.new()
		sprite.skin = skin
		sprite.piece_id = str(id)
		sprite.visible = false
		_piece_clip.add_child(sprite)
		_skin_pieces[str(id)] = sprite
	_sync_piece_sprites()

func _clear_piece_sprites() -> void:
	for sprite in _skin_pieces.values():
		sprite.get_parent().remove_child(sprite)
		sprite.queue_free()
	_skin_pieces.clear()

## Places every piece sprite from the same values the unskinned drawing uses: the eased
## position, the drag offset, the exit slide and fade, and the shown reveal state.
func _sync_piece_sprites() -> void:
	if skin == null or state == null or _skin_pieces.is_empty():
		return
	var flags := shown_state()
	var exiting := {}
	for item in _exits:
		exiting[str(item["id"])] = item
	var clip := _piece_clip.position
	for id in _skin_pieces.keys():
		var sprite: BoardSkin.PieceSprite = _skin_pieces[id]
		if exiting.has(id):
			# Ease-in slide through the opening until cropped at the frame's outer edge; no fade.
			var item: Dictionary = exiting[id]
			var travel := clampf(float(item["t"]) / 0.34, 0.0, 1.0)
			var from: Vector2 = item["from"]
			sprite.position = from + Vector2(_dir(str(item["dir"]))) * float(item.get("dist", 0.0)) * travel * travel - clip
			sprite.modulate.a = 1.0
			sprite.lifted = false
			sprite.visible = true
			continue
		if not state.pieces.has(id) or not bool(state.pieces[id]["active"]):
			sprite.visible = false
			continue
		var is_obscured := flags.pieces.has(id) and not bool(flags.pieces[id].get("revealed", true))
		if is_obscured and str(_cached_geo.get(id, {}).get("reveal", "visible")) != "hidden_color":
			sprite.visible = false
			continue
		sprite.obscured = is_obscured
		var dragged: bool = _dragging and id == _drag_id
		var base: Vector2 = _visual.get(id, _px(state.pieces[id]["pos"]))
		if dragged:
			base = _px(state.pieces[id]["pos"]) + _drag_offset() + _rubber_offset()
		elif str(_bump.get("id", "")) == id:
			var amp := maxf(3.0, _cell * 0.06)
			base += Vector2(_dir(str(_bump["dir"]))) * amp * sin(PI * float(_bump["t"]) / BUMP_TIME)
		sprite.position = base - clip
		sprite.modulate.a = 1.0
		sprite.lifted = dragged
		# The held piece draws over the others by child order (last), not z_index: z_index ranks
		# across the whole canvas and would put the piece over modal cards too.
		if dragged and sprite.get_index() != _piece_clip.get_child_count() - 1:
			_piece_clip.move_child(sprite, -1)
		sprite.visible = true

func piece_sprites() -> Dictionary:
	return _skin_pieces

## A piece sprite's origin in this view's local coordinates (tests and diagnostics).
func sprite_origin(piece_id: String) -> Vector2:
	var sprite: Node2D = _skin_pieces.get(piece_id, null)
	return _piece_clip.position + sprite.position if sprite != null else Vector2.INF

## The clip box piece sprites are cropped to (the frame), in local coordinates.
func piece_clip_rect() -> Rect2:
	return Rect2(_piece_clip.position, _piece_clip.size) if _piece_clip != null else Rect2()

## Threshold highlight per gate id, 0..1 (tests and diagnostics).
func alignment() -> Dictionary:
	return _align

func active_pulses() -> Array[Dictionary]:
	return _pulses

## A blocked drag gives a little past its last legal position, saturating at RUBBER cells.
func _rubber_offset() -> Vector2:
	if not _dragging or _axis == "":
		return Vector2.ZERO
	var excess := _drag_px - float(_travel_cells()) * _cell
	if excess <= 0.0:
		return Vector2.ZERO
	var give := RUBBER * _cell
	return Vector2(_dir(_axis)) * give * (1.0 - exp(-excess / (give * 3.0)))

## Installs a theme skin, or removes it with null (the original drawing returns). The frame
## band follows the skin's tokens; cell_at and every drawing call read the same geometry.
func set_skin(next: BoardSkin) -> void:
	skin = next
	geometry.frame_ratio = next.tokens.frame_ratio if next != null else BoardGeometry.FRAME_RATIO
	if next != null and _skin_base == null:
		_skin_base = BoardSkin.Layer.new()
		_skin_base.show_behind_parent = true
		_piece_clip = Control.new()
		_piece_clip.clip_contents = true
		_piece_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Layering is child order only (base behind the view's own drawing, then the piece clip,
		# the lip, the fx). No z_index: it ranks across the whole canvas, so a lip at z 2 drew
		# over GameScreen's win and pause cards.
		_skin_lip = BoardSkin.Layer.new()
		_skin_lip.is_lip = true
		_fx = Node2D.new()
		_fx.draw.connect(_draw_fx)
		_skin_doors = Node2D.new()
		_skin_doors.show_behind_parent = true
		_skin_doors.draw.connect(func() -> void:
			perf_doors_draws += 1
			if skin != null:
				skin.draw_doors(_skin_doors, definition, shown_state()))
		_cues = Node2D.new()
		_cues.draw.connect(func() -> void: _draw_cues(_cues))
		add_child(_skin_base)
		add_child(_skin_doors)
		add_child(_piece_clip)
		add_child(_skin_lip)
		add_child(_cues)   # gate cues over the lip; the fx layer (flashes) stays the last child
		add_child(_fx)
	if next == null:
		_clear_piece_sprites()
		_clear_feedback()
	if _skin_base != null:
		_skin_base.skin = next
		_skin_lip.skin = next
		for node in [_skin_base, _skin_doors, _piece_clip, _skin_lip, _fx, _cues]:
			node.visible = next != null
	_door_sig = ""
	_skin_def = {}
	_skin_cell = -1.0
	queue_redraw()

func skin_layers() -> Array:
	return [_skin_base, _skin_lip]

func _piece_color(color_name: String) -> Color:
	return skin.tokens.piece_color(color_name) if skin != null else TD35Theme.piece_color(color_name)

## Board and frame geometry in this view's local coordinates (tests and diagnostics).
func board_rect() -> Rect2:
	return geometry.board_rect()

func frame_rect() -> Rect2:
	return geometry.frame_rect()

## The cell under a local point; points on the frame or outside map off the board.
func cell_at(local: Vector2) -> Vector2i:
	return geometry.cell_at(local)

func cell_center(cell: Vector2i) -> Vector2:
	return geometry.cell_center(cell)

func _px(cell: Vector2i) -> Vector2:
	return geometry.cell_px(cell)

func _cell_at(px: Vector2) -> Vector2i:
	return geometry.cell_at(px)

func _draw() -> void:
	perf_board_draws += 1
	if state == null or definition.is_empty():
		return
	_layout()
	# Before the container lays the board out, cells are a pixel or less: nothing to draw,
	# and text glyphs would be asked for a zero font size.
	if _cell < 4.0:
		return
	var board: Dictionary = definition.get("board", {})
	var cols := int(board.get("cols", 1))
	var rows := int(board.get("rows", 1))
	if skin != null:
		# Aligned hint: the threshold strip of each door the dragged piece can leave through now.
		for i in skin.gate_ids.size():
			var lit := float(_align.get(skin.gate_ids[i], 0.0))
			if lit > 0.0:
				draw_colored_polygon(skin.thresholds[i], Color(1, 1, 1, skin.tokens.align_boost * lit))
		# Doors and gate cues are their own layers (_skin_doors, _cues), refreshed by
		# _refresh_state_layers() from _process and show_state().
	else:
		_draw_board(board, cols, rows)
	_draw_dynamic()

## The original (unskinned) static board: frame, bed, cells, walls and gate slots.
func _draw_board(board: Dictionary, cols: int, rows: int) -> void:
	_round(frame_rect(), TD35Theme.FRAME, int(clampf(_cell * 0.22, 12.0, 28.0)))
	var inner := Rect2(_origin, Vector2(cols, rows) * _cell)
	_round(inner, TD35Theme.BASE, int(clampf(_cell * 0.12, 8.0, 18.0)))
	var voids := {}
	for vcell in board.get("voids", []):
		if typeof(vcell) == TYPE_ARRAY and vcell.size() == 2:
			voids[Vector2i(int(vcell[0]), int(vcell[1]))] = true
	var gap := clampf(_cell * 0.08, 2.0, 4.0)
	for y in rows:
		for x in cols:
			if voids.has(Vector2i(x, y)):
				var vrect := Rect2(_px(Vector2i(x, y)), Vector2(_cell, _cell))
				_round(vrect, TD35Theme.FRAME, 0.0)
				continue
			var rect := Rect2(_px(Vector2i(x, y)) + Vector2(gap, gap), Vector2(_cell - gap * 2.0, _cell - gap * 2.0))
			_round(rect, TD35Theme.CELL, int(clampf(_cell * 0.16, 6.0, 14.0)))
	for wall in board.get("walls", []):
		if typeof(wall) != TYPE_ARRAY or wall.size() != 2:
			continue
		var rect := Rect2(_px(Vector2i(int(wall[0]), int(wall[1]))) + Vector2(gap * 0.4, gap * 0.4), Vector2(_cell - gap * 0.8, _cell - gap * 0.8))
		_round(rect, TD35Theme.WALL, int(clampf(_cell * 0.14, 6.0, 12.0)))
	for gate in definition.get("gates", []):
		if typeof(gate) == TYPE_DICTIONARY:
			_draw_gate(gate, cols, rows)

## Blockers, hidden pieces, the drag preview, pieces, exits and event flashes.
func _draw_dynamic() -> void:
	# Mechanic flags come from what the player has seen so far; geometry stays authoritative.
	var flags := shown_state()
	_draw_spawners(flags)
	for ch in definition.get("chambers", []):
		if typeof(ch) != TYPE_DICTIONARY:
			continue
		var ch_id := str(ch.get("id", ""))
		if bool(flags.chambers.get(ch_id, false)):
			continue
		for cc in ch.get("cells", []):
			if typeof(cc) == TYPE_ARRAY and (cc as Array).size() == 2:
				var cpos := _px(Vector2i(int(cc[0]), int(cc[1])))
				var crect := Rect2(cpos + Vector2(_cell * 0.05, _cell * 0.05), Vector2(_cell * 0.90, _cell * 0.90))
				_round(crect, Color(0.18, 0.22, 0.30, 0.96), int(clampf(_cell * 0.14, 4.0, 10.0)))
				var inner := crect.grow(-_cell * 0.14)
				_round(inner, Color(0.28, 0.33, 0.44, 0.95), int(clampf(_cell * 0.08, 3.0, 8.0)))
	for blocker in definition.get("blockers", []):
		if typeof(blocker) != TYPE_DICTIONARY:
			continue
		var bid := str(blocker.get("id", ""))
		if flags.blockers.has(bid) and bool(flags.blockers[bid]["active"]):
			var bcell = blocker.get("cell", null)
			if typeof(bcell) == TYPE_ARRAY and bcell.size() == 2:
				_draw_blocker(Vector2i(int(bcell[0]), int(bcell[1])))
	if not is_same(_cached_geo_def, definition):
		_cached_geo = PuzzleEngine._geometry(definition)
		_cached_geo_def = definition
	var geometry := _cached_geo
	_draw_preview(geometry)
	var ids: Array = geometry.keys()
	ids.sort()
	for id in ids:
		if not state.pieces.has(id) or not bool(state.pieces[id]["active"]):
			continue
		var origin: Vector2i = state.pieces[id]["pos"]
		# A hidden piece occupies its cells without a shape; a hidden_color piece shows its shape in neutral slate until revealed.
		if flags.pieces.has(id) and not bool(flags.pieces[id].get("revealed", true)):
			if str(geometry[id].get("reveal", "visible")) != "hidden_color":
				for offset in geometry[id]["offsets"]:
					_draw_hidden(origin + offset)
				continue
		if skin != null:
			continue   # skinned: piece sprites draw the pieces (_sync_piece_sprites)
		var base := _px(origin)
		if _visual.has(id):
			base = _visual[id]
		_draw_piece(str(id), geometry[id], base, 1.0)
	for item in _exits:
		if skin != null:
			break
		var exit_id := str(item["id"])
		if not geometry.has(exit_id):
			continue
		var travel := clampf(float(item["t"]) / 0.34, 0.0, 1.0)
		var from: Vector2 = item["from"]
		var slide := from + Vector2(_dir(str(item["dir"]))) * _cell * (0.35 + travel * 1.2)
		_draw_piece(exit_id, geometry[exit_id], slide, 1.0 - travel)
	# Transition flashes: on a skinned board the fx layer draws them over the piece sprites.
	if flash_layer() == self:
		_draw_flashes(self)

func _drag_preview_steps() -> int:
	if not _dragging or _axis == "" or _drag_id == "" or not _cached_geo.has(_drag_id):
		return 0
	var limits := _limits(_axis)
	var max_dist := int(limits["max"])
	var travel := _drag_px / maxf(_cell, 0.001)
	return steps_for_drag(travel, max_dist, bool(limits["exit"]), _near_screen_edge(_axis, _pointer))

func _draw_preview(geometry: Dictionary) -> void:
	if not _dragging or _axis == "" or _drag_id == "" or not geometry.has(_drag_id):
		return
	var limits := _limits(_axis)
	var max_dist := int(limits["max"])
	var travel := _drag_px / maxf(_cell, 0.001)
	var steps := steps_for_drag(travel, max_dist, bool(limits["exit"]), _near_screen_edge(_axis, _pointer))
	if steps <= 0:
		return
	var landing := mini(steps, max_dist)
	var extra := 0.45 if steps > max_dist else 0.0
	var base := _px(_drag_origin + _dir(_axis) * landing) + Vector2(_dir(_axis)) * _cell * extra
	_draw_piece(_drag_id, geometry[_drag_id], base, 0.15)

func _draw_gate(gate: Dictionary, cols: int, rows: int) -> void:
	# Visual derived from the gate state the player has seen (shown_state): scheduled colour
	# for a color-switching gate, a locked style + lock glyph while LOCKED, a counter badge.
	var gid := str(gate.get("id", ""))
	var gstate: Dictionary = shown_state().gates.get(gid, {})
	var mode := str(gstate.get("mode", "OPEN"))
	var locked := mode == "LOCKED"
	var closed_unlocked := mode == "CLOSED"
	var color_name := "red"
	if GateRules.is_color_switching(gate):
		color_name = GateRules.scheduled_color(gate, int(gstate.get("phase", 0)))
	else:
		var accepts: Array = gate.get("accept", [])
		if not accepts.is_empty():
			color_name = str(accepts[0])
	var color := TD35Theme.piece_color(color_name)
	if locked:
		color = color.darkened(0.55)
		color.s *= 0.38
	elif closed_unlocked:
		color = color.darkened(0.22)
		color.s *= 0.72
	var slot := gate_slot(gate, cols, rows)
	if slot.size == Vector2.ZERO:
		return
	# The slot is a recess in the frame band, the same colour as the board bed, so the gate
	# reads as an opening in an unbroken frame; the coloured lip sits inside it.
	var lip := slot.grow(-maxf(1.5, _cell * FRAME_RATIO * 0.1))
	_round(slot, TD35Theme.BASE, int(clampf(_cell * 0.08, 3.0, 8.0)))
	_round(lip, color, int(clampf(_cell * 0.06, 2.0, 6.0)))
	if locked:
		_glyph_lock(lip.get_center())
	var remaining := int(gstate.get("counter_remaining", -1))
	if remaining > 0:
		_badge(lip.get_center(), str(remaining))

## Readable lines for the shown state (GameScreen shows them under the board): locked gates and
## what opens them, colour-switching gates now / next, hidden pieces and what reveals them.
func gate_notes() -> PackedStringArray:
	var shown := shown_state()
	if shown == null or definition.is_empty():
		return PackedStringArray()
	return GateLook.notes(definition, shown)

## Each door's look in the shown state (skinned): {gate id: {key, colours, locked}}.
func door_plan() -> Dictionary:
	return skin.door_plan(definition, shown_state()) if skin != null and shown_state() != null else {}

## Everything the cues layer draws for the shown state, in draw order (skinned path). Every item
## comes from GateLook, so it is exactly the engine's state, never a guess:
##   {kind "lock", gate, pos}                         padlock on a locked door's bar
##   {kind "count", gate, value, pos}                 live counter, beside the door
##   {kind "next", gate, colour, glyph, pos}          colour after the next move (switching door)
##   {kind "join", gate, text, pos}                   "+" (all) or "or" (any) between requirements
##   {kind "group", gate, text, pos}                  "(" or ")" around a nested group of them
##   {kind "req", gate, colour, glyph, label, met, pos}  one unlock requirement (marker number
##                                                    or count), ticked once met
##   {kind "more", gate, pos}                         compact form: the row did not fit beside the
##                                                    door, the note under the board spells it out
##   {kind "marker", piece, number, pos}              number on a piece a requirement names
## Every chip (not lock or marker) also carries `rect`, its drawn bounds, and `axis`, the
## direction its row reads in.
func cue_plan() -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	var shown := shown_state()
	if skin == null or shown == null or definition.is_empty() or _cell < 4.0:
		return plan
	var named := {}
	var rows: Array = []
	for i in skin.gate_ids.size():
		var gate := _gate_def(skin.gate_ids[i])
		if gate.is_empty():
			continue
		var look := GateLook.describe(definition, gate, shown)
		if bool(look["locked"]):
			plan.append({"kind": "lock", "gate": look["id"], "pos": skin.lock_points[i]})
		var chips: Array[Dictionary] = []
		if bool(look["switching"]):
			chips.append({"kind": "next", "gate": look["id"], "colour": look["next_colour"], "glyph": look["next_glyph"]})
		if int(look["remaining"]) > 0 and bool(look["locked"]):
			chips.append({"kind": "count", "gate": look["id"], "value": int(look["remaining"])})
		if bool(look["locked"]):
			var reqs: Array = look["requirements"]
			for token in look["sequence"]:
				match str(token["t"]):
					"join":
						chips.append({"kind": "join", "gate": look["id"], "text": "+" if str(token["join"]) == "all" else "or"})
						continue
					"open", "close":
						chips.append({"kind": "group", "gate": look["id"], "text": "(" if str(token["t"]) == "open" else ")"})
						continue
				var req: Dictionary = reqs[int(token["index"])]
				var label := str(req["marker"]) if str(req["kind"]) == "piece" else "%d/%d" % [mini(int(req["have"]), int(req["count"])), int(req["count"])]
				chips.append({"kind": "req", "gate": look["id"], "colour": req["colour"], "glyph": req["glyph"], "label": label, "met": bool(req["met"])})
				# The number stays on the piece in the compact form too: the note names it.
				if str(req["kind"]) == "piece" and not bool(req["met"]):
					named[str(req["piece_id"])] = int(req["marker"])
		if not chips.is_empty():
			rows.append({"gate": gate, "chips": chips, "room": _corner_room(gate)})
	# Doors nearest a corner have the least room beside them, so their rows are placed first.
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["room"]) < float(b["room"]))
	var lanes := _cue_lanes()
	for row in rows:
		plan.append_array(_place_chips(row["gate"], row["chips"], lanes))
	# Pieces a hidden piece's reveal depends on are numbered too.
	var markers := GateLook.piece_markers(definition)
	for note_piece in _reveal_sources(shown):
		named[note_piece] = int(markers.get(note_piece, 0))
	var ids: Array = named.keys()
	ids.sort()
	for pid in ids:
		if not shown.pieces.has(pid) or not bool(shown.pieces[pid]["active"]) or not state.pieces.has(pid):
			continue
		var origin := sprite_origin(pid) if _skin_pieces.has(pid) else _px(state.pieces[pid]["pos"])
		plan.append({"kind": "marker", "piece": pid, "number": int(named[pid]), "pos": origin + Vector2(_cell, _cell) * 0.26})
	return plan

## Chip radius on the cues layer: as large as the frame band holds (a chip sits inside the band,
## CUE_BAND_MARGIN clear of both its edges), at least 11 px so it stays readable, at most 20 px.
func cue_radius() -> float:
	return clampf(geometry.frame_band() * 0.5 - CUE_BAND_MARGIN, CUE_MIN_RADIUS, CUE_MAX_RADIUS)

const CUE_MIN_RADIUS := 11.0
const CUE_MAX_RADIUS := 24.0
const CUE_BAND_MARGIN := 1.0
## Half a chip's length along its row, in cue radii, before and after its centre. Joins and
## brackets are smaller; the "next" chip's arrow sticks out before it.
const CHIP_REACH := {"join": [0.75, 0.75], "group": [0.75, 0.75], "next": [1.45, 1.0]}
const CUE_MIN_FONT := 11
## Dark ink of the cue chips (navy), shared with the counter badge.
const CUE_INK := Color(0.1, 0.12, 0.2)

## White or navy, whichever contrasts more with `fill` (WCAG relative luminance), so a symbol or
## number on a yellow chip is navy and on a blue chip white.
static func ink_for(fill: Color) -> Color:
	return Color.WHITE if contrast_ratio(Color.WHITE, fill) >= contrast_ratio(CUE_INK, fill) else CUE_INK

## WCAG 2 contrast ratio between two opaque colours.
static func contrast_ratio(a: Color, b: Color) -> float:
	var la := _luminance(a)
	var lb := _luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)

static func _luminance(c: Color) -> float:
	var ch := func(v: float) -> float: return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * ch.call(c.r) + 0.7152 * ch.call(c.g) + 0.0722 * ch.call(c.b)

## False when the frame band is too thin for a readable chip (a board drawn very small): then no
## chips are drawn at all, the padlocks stay and the note under the board carries the conditions.
func cues_fit_band() -> bool:
	return geometry.frame_band() * 0.5 - CUE_BAND_MARGIN >= CUE_MIN_RADIUS

## Gap between a chip row and its door's opening (clear of the posts and the door art).
func cue_clearance() -> float:
	return maxf(6.0, cue_radius() * 0.5)

func _cue_gap() -> float:
	return maxf(3.0, cue_radius() * 0.25)

## Where chip rows may go on each frame side: the band's middle line, the stretch beside the
## board (the rounded corners are left alone), and the stretches already taken: every door's
## opening with its clearance, then each row as it is placed.
func _cue_lanes() -> Dictionary:
	var frame := frame_rect()
	var board := board_rect()
	var lanes := {
		"left": {"horizontal": false, "band": (frame.position.x + board.position.x) * 0.5},
		"right": {"horizontal": false, "band": (frame.end.x + board.end.x) * 0.5},
		"top": {"horizontal": true, "band": (frame.position.y + board.position.y) * 0.5},
		"bottom": {"horizontal": true, "band": (frame.end.y + board.end.y) * 0.5},
	}
	for side in lanes:
		var lane: Dictionary = lanes[side]
		lane["lo"] = board.position.x if lane["horizontal"] else board.position.y
		lane["hi"] = board.end.x if lane["horizontal"] else board.end.y
		lane["taken"] = []
	for gate in definition.get("gates", []):
		if typeof(gate) == TYPE_DICTIONARY and lanes.has(str(gate.get("side", ""))):
			var lane: Dictionary = lanes[str(gate["side"])]
			lane["taken"].append(_span_of(geometry.opening_rect(gate, 0.0), lane["horizontal"]).grow(cue_clearance()))
	return lanes

## A rect's extent along a row as a 1D interval (x = start, y = end, via Rect2 for grow()).
static func _span_of(rect: Rect2, horizontal: bool) -> Rect2:
	return Rect2(rect.position.x if horizontal else rect.position.y, 0.0, rect.size.x if horizontal else rect.size.y, 0.0)

## Lays out a gate's chips in one row on the frame band right beside its opening, within its
## side's free stretch, and returns what is drawn. A row too long for the room beside the door
## becomes the compact form (next / count chips, then one "more" chip); the full condition,
## grouping included, is always in the note under the board (gate_notes). Never overflows.
func _place_chips(gate: Dictionary, chips: Array[Dictionary], lanes: Dictionary) -> Array[Dictionary]:
	var lane: Dictionary = lanes.get(str(gate.get("side", "")), {})
	if chips.is_empty() or lane.is_empty() or not cues_fit_band():
		return [] as Array[Dictionary]
	var opening := _span_of(geometry.opening_rect(gate, 0.0), lane["horizontal"]).grow(cue_clearance())
	var tries: Array = [chips]
	var compact: Array[Dictionary] = []
	for chip in chips:
		if str(chip["kind"]) in ["next", "count"]:
			compact.append(chip)
	if compact.size() < chips.size():
		# Next / count chips are the live state, so they outlast the "more" chip when room runs out.
		if not compact.is_empty():
			tries.append(compact + [{"kind": "more", "gate": chips[0]["gate"]}])
			tries.append(compact)
		tries.append([{"kind": "more", "gate": chips[0]["gate"]}] as Array[Dictionary])
	# Beside the opening first. A row with no requirement chips (next / count / more) may go on
	# the neighbouring band from the corner nearest the door when its own side has no room; a
	# requirement row never leaves its door's side, it goes compact instead.
	var spots := [[lane, opening], _corner_spot(gate, lanes)]
	for row in tries:
		for k in spots.size():
			if k > 0 and row.any(func(chip: Dictionary) -> bool: return str(chip["kind"]) == "req"):
				continue
			var start := _row_start(spots[k][0], row, spots[k][1])
			if not is_nan(start):
				return _lay_row(spots[k][0], row, start)
	return [] as Array[Dictionary]

## Distance along its side from a gate's opening to the nearer end of that side (the board corner).
func _corner_room(gate: Dictionary) -> float:
	var horizontal := str(gate.get("side", "")) in ["top", "bottom"]
	var span := _span_of(geometry.opening_rect(gate, 0.0), horizontal)
	var side := _span_of(board_rect(), horizontal)
	return minf(span.position.x - side.position.x, side.end.x - span.end.x)

## The neighbouring lane at the corner nearest a gate's opening, with that corner as a zero-length
## "opening" for _row_start, so a row placed there starts (or ends) at the corner.
func _corner_spot(gate: Dictionary, lanes: Dictionary) -> Array:
	var side := str(gate.get("side", ""))
	var centre := geometry.opening_rect(gate, 0.0).get_center()
	var mid := board_rect().get_center()
	var lane: Dictionary = {}
	var at_low := true
	if side in ["left", "right"]:
		lane = lanes["top" if centre.y < mid.y else "bottom"]
		at_low = side == "left"
	else:
		lane = lanes["left" if centre.x < mid.x else "right"]
		at_low = side == "top"
	return [lane, Rect2(float(lane["lo"] if at_low else lane["hi"]), 0.0, 0.0, 0.0)]

## Length of a row of chips along its lane.
func _row_length(row: Array, horizontal: bool) -> float:
	var total := _cue_gap() * float(row.size() - 1)
	for chip in row:
		var reach := _reach(chip, horizontal)
		total += reach.x + reach.y
	return total

## A chip's length before and after its centre along a row, in px. A requirement chip widens into
## a pill along a horizontal row when its label ("0/2", "10/12") is wider than the circle holds;
## across a vertical row it cannot widen, so it does not fit there (INF) and the row goes compact.
func _reach(chip: Dictionary, horizontal: bool) -> Vector2:
	var r := cue_radius()
	var reach: Array = CHIP_REACH.get(str(chip["kind"]), [1.0, 1.0])
	if str(chip["kind"]) != "req":
		return Vector2(float(reach[0]), float(reach[1])) * r
	var half := maxf(r, (req_label_width(str(chip["label"])) + r * LABEL_PAD * 2.0) * 0.5)
	if half > r and not horizontal:
		return Vector2(INF, INF)
	return Vector2(half, half)

## Width of a requirement chip's label at the size it is drawn.
func req_label_width(label: String) -> float:
	return BSDesign.font(900).get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, req_font_size()).x

func req_font_size() -> int:
	return maxi(CUE_MIN_FONT, int(cue_radius() * 0.8))

## Clear space each side of a requirement label inside its chip, in cue radii.
const LABEL_PAD := 0.2

## Where a row starts so it ends or begins right at the opening, on the side with more room
## first; NAN when it fits on neither side without leaving the lane or touching a taken stretch.
func _row_start(lane: Dictionary, row: Array, opening: Rect2) -> float:
	var length := _row_length(row, lane["horizontal"])
	var after := opening.end.x
	var before := opening.position.x - length
	var order := [after, before] if lane["hi"] - opening.end.x >= opening.position.x - lane["lo"] else [before, after]
	for start in order:
		if start < lane["lo"] or start + length > lane["hi"]:
			continue
		var free := true
		for taken in lane["taken"]:
			free = free and (start + length <= taken.position.x or start >= taken.end.x)
		if free:
			return start
	return NAN

## Gives each chip of a row its position and drawn bounds, and marks the stretch taken.
func _lay_row(lane: Dictionary, row: Array, start: float) -> Array[Dictionary]:
	var r := cue_radius()
	var horizontal: bool = lane["horizontal"]
	var axis := Vector2.RIGHT if horizontal else Vector2.DOWN
	var cross := Vector2.DOWN if horizontal else Vector2.RIGHT
	var band: float = lane["band"]
	var out: Array[Dictionary] = []
	var cursor := start
	for chip in row:
		var reach := _reach(chip, horizontal)
		var before := reach.x
		var after := reach.y
		var half := minf(minf(before, after), r)
		var along := cursor + before
		var pos := axis * along + cross * band
		var placed: Dictionary = chip.duplicate()
		placed["pos"] = pos
		placed["axis"] = axis
		placed["rect"] = Rect2(pos - axis * before - cross * half, axis * (before + after) + cross * half * 2.0).abs()
		out.append(placed)
		cursor += before + after + _cue_gap()
	# Rows of different doors stay ROW_SEPARATION radii apart, so one never reads as part of another.
	var keep := r * ROW_SEPARATION
	lane["taken"].append(Rect2(start - keep, 0.0, cursor - _cue_gap() - start + keep * 2.0, 0.0))
	return out

const ROW_SEPARATION := 1.5

func _gate_def(gate_id: String) -> Dictionary:
	for gate in definition.get("gates", []):
		if typeof(gate) == TYPE_DICTIONARY and str(gate.get("id", "")) == gate_id:
			return gate
	return {}

## Piece ids named by the reveal trigger of a hidden piece still unrevealed in `shown`.
func _reveal_sources(shown: PuzzleState) -> Array:
	var out: Array = []
	for trigger in definition.get("triggers", []):
		if typeof(trigger) != TYPE_DICTIONARY or typeof(trigger.get("effect", null)) != TYPE_DICTIONARY:
			continue
		var effect: Dictionary = trigger["effect"]
		var pid := str(effect.get("piece_id", ""))
		if str(effect.get("type", "")) != "reveal_piece" or not shown.pieces.has(pid) or bool(shown.pieces[pid]["revealed"]):
			continue
		var leaves: Array = []
		GateLook._leaves(definition, trigger.get("when", {}), shown, {}, leaves)
		for leaf in leaves:
			if str(leaf["kind"]) == "piece" and not bool(leaf["met"]):
				out.append(str(leaf["piece_id"]))
	return out

## Draws cue_plan() on `canvas` (the cues layer, over the lip and the pieces).
func _draw_cues(canvas: CanvasItem) -> void:
	perf_cues_draws += 1
	var r := cue_radius()
	var font := BSDesign.font(900)
	for item in cue_plan():
		var pos: Vector2 = item["pos"]
		match str(item["kind"]):
			"lock":
				_glyph_lock_on(canvas, pos)
			"count":
				_badge_on(canvas, pos, str(item["value"]), r)
			"next":
				# Colour after the next move: a ring in that colour around its symbol, with a small
				# arrow pointing into it from the door side so it reads as "next", not "now".
				var colour := skin.tokens.piece_color(str(item["colour"]))
				canvas.draw_circle(pos, r, CUE_INK)
				canvas.draw_arc(pos, r * 0.8, 0.0, TAU, 24, colour, maxf(2.0, r * 0.24))
				canvas.draw_colored_polygon(BoardSkin.glyph(str(item["glyph"]), pos, r * 0.42), Color.WHITE)
				# A small arrow on the chip's rim pointing into it along the row: "this one comes
				# next". It sits in the room CHIP_REACH keeps before the chip.
				var axis: Vector2 = item["axis"]
				var side := Vector2(-axis.y, axis.x) * r * 0.34
				var tip := pos - axis * r * 0.98
				canvas.draw_colored_polygon(PackedVector2Array([tip, tip - axis * r * 0.45 - side, tip - axis * r * 0.45 + side]), Color.WHITE)
			"join", "group":
				var fs := maxi(CUE_MIN_FONT, int(r * 0.95))
				var text := str(item["text"])
				var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
				canvas.draw_circle(pos, r * 0.75, Color(CUE_INK, 0.9))
				canvas.draw_string(font, pos + Vector2(-w * 0.5, fs * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
			"more":
				# Compact form: three dots on a navy chip ("more, see the note"), drawn as shapes so
				# no font glyph is needed.
				canvas.draw_circle(pos, r, CUE_INK)
				canvas.draw_arc(pos, r, 0.0, TAU, 24, Color.WHITE, maxf(1.5, r * 0.12))
				for k in [-1, 0, 1]:
					canvas.draw_circle(pos + Vector2(float(k) * r * 0.42, 0.0), maxf(1.5, r * 0.13), Color.WHITE)
			"req":
				# A requirement chip: its colour, that colour's symbol, and the marker number (or
				# "have/need" for a colour count). Ink is white or navy, whichever reads on the fill.
				var fill := skin.tokens.piece_color(str(item["colour"]))
				var met := bool(item["met"])
				if met:
					fill = fill.lerp(Color.WHITE, 0.55)
				var ink := ink_for(fill)
				# A circle, or a pill as wide as the layout made it when the label needs the room;
				# the symbol on top, the label centred under it, both inside the outline.
				var body: Rect2 = item["rect"]
				_pill_on(canvas, body, fill)
				_pill_outline_on(canvas, body, CUE_INK, maxf(1.5, r * 0.12))
				canvas.draw_colored_polygon(BoardSkin.glyph(str(item["glyph"]), pos + Vector2(0.0, -r * 0.42), r * 0.28), ink)
				var fs := req_font_size()
				var label := str(item["label"])
				var lw := req_label_width(label)
				canvas.draw_string(font, pos + Vector2(-lw * 0.5, r * 0.62), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)
				if met:
					# A tick, so "done" is shown by shape as well as by the paler fill.
					canvas.draw_polyline(PackedVector2Array([pos + Vector2(-r * 0.55, 0), pos + Vector2(-r * 0.1, r * 0.45), pos + Vector2(r * 0.6, -r * 0.5)]), CUE_INK, maxf(2.0, r * 0.22))
			"marker":
				var mr := clampf(_cell * 0.20, 11.0, 18.0)
				canvas.draw_circle(pos, mr, Color.WHITE)
				canvas.draw_arc(pos, mr, 0.0, TAU, 20, CUE_INK, maxf(1.8, mr * 0.18))
				var fs := maxi(CUE_MIN_FONT, int(mr * 1.35))
				var num := str(item["number"])
				var w := font.get_string_size(num, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
				canvas.draw_string(font, pos + Vector2(-w * 0.5, fs * 0.36), num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, CUE_INK)

## A filled capsule over `rect` (a circle when it is square).
func _pill_on(canvas: CanvasItem, rect: Rect2, colour: Color) -> void:
	var rad := minf(rect.size.x, rect.size.y) * 0.5
	var a := rect.get_center() - Vector2(rect.size.x * 0.5 - rad, 0.0)
	var b := rect.get_center() + Vector2(rect.size.x * 0.5 - rad, 0.0)
	canvas.draw_circle(a, rad, colour)
	canvas.draw_circle(b, rad, colour)
	if b.x > a.x:
		canvas.draw_rect(Rect2(a.x, a.y - rad, b.x - a.x, rad * 2.0), colour)

## The outline of _pill_on.
func _pill_outline_on(canvas: CanvasItem, rect: Rect2, colour: Color, width: float) -> void:
	var rad := minf(rect.size.x, rect.size.y) * 0.5
	var a := rect.get_center() - Vector2(rect.size.x * 0.5 - rad, 0.0)
	var b := rect.get_center() + Vector2(rect.size.x * 0.5 - rad, 0.0)
	canvas.draw_arc(a, rad, PI * 0.5, PI * 1.5, 16, colour, width)
	canvas.draw_arc(b, rad, -PI * 0.5, PI * 0.5, 16, colour, width)
	if b.x > a.x:
		canvas.draw_line(Vector2(a.x, a.y - rad), Vector2(b.x, b.y - rad), colour, width)
		canvas.draw_line(Vector2(a.x, a.y + rad), Vector2(b.x, b.y + rad), colour, width)

## A gate's slot in local coordinates (BoardGeometry.gate_slot).
func gate_slot(gate: Dictionary, cols: int, rows: int) -> Rect2:
	return geometry.gate_slot(gate, cols, rows)

## A small padlock glyph (shackle arc + body) so a locked gate reads without colour.
func _glyph_lock(center: Vector2) -> void:
	_glyph_lock_on(self, center)

const TEX_GATE_LOCK := preload("res://assets/art08/ui/icons/lock.png")

## Padlock on any canvas. `open` lifts the shackle off to one side (the unlock flash), so the
## change reads by shape as well as by the bar disappearing.
func _glyph_lock_on(canvas: CanvasItem, center: Vector2, open := false, alpha := 1.0) -> void:
	var s := clampf(_cell * 0.36, 14.0, 38.0)
	var badge_r := s * 0.62
	canvas.draw_circle(center, badge_r, Color(0.06, 0.08, 0.16, 0.92 * alpha))
	canvas.draw_arc(center, badge_r, 0.0, TAU, 24, Color(0.96, 0.72, 0.18, alpha), maxf(1.8, s * 0.10))
	if not open and TEX_GATE_LOCK != null:
		var icon_sz := s * 0.88
		canvas.draw_texture_rect(TEX_GATE_LOCK, Rect2(center - Vector2(icon_sz * 0.5, icon_sz * 0.5), Vector2(icon_sz, icon_sz)), false, Color(1, 1, 1, alpha))
		return
	var ink := Color(0, 0, 0, 0.85 * alpha)
	var white := Color(1, 1, 1, alpha)
	var body := Rect2(center - Vector2(s * 0.34, s * 0.05), Vector2(s * 0.68, s * 0.46))
	canvas.draw_rect(body, white)
	canvas.draw_rect(body, ink, false, maxf(1.5, s * 0.07))
	var r := s * 0.22
	var hinge := center - Vector2(0, s * 0.05)
	if open:
		hinge += Vector2(s * 0.22, -s * 0.18)
	canvas.draw_arc(hinge, r, PI, TAU, 10, white, maxf(2.0, s * 0.10))
	canvas.draw_circle(center + Vector2(0, s * 0.16), maxf(1.5, s * 0.07), ink)

## A high-contrast numeric badge (counter remaining), legible on a dense small screen.
func _badge(center: Vector2, text: String) -> void:
	_badge_on(self, center, text, clampf(_cell * 0.2, 9.0, 18.0))

func _badge_on(canvas: CanvasItem, center: Vector2, text: String, r: float) -> void:
	canvas.draw_circle(center, r, Color(0.06, 0.08, 0.16, 0.96))
	canvas.draw_arc(center, r, 0.0, TAU, 24, Color(0.96, 0.72, 0.18, 1.0), maxf(2.0, r * 0.16))
	var font := BSDesign.font(900)
	var fs := maxi(CUE_MIN_FONT, int(r * 1.35))
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
	canvas.draw_string(font, center + Vector2(-w * 0.5, fs * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)

## An active blocker: a distinct hatched obstacle tile (shape + cross-hatch, not colour).
func _draw_blocker(cell: Vector2i) -> void:
	var gap := clampf(_cell * 0.08, 2.0, 4.0)
	var rect := Rect2(_px(cell) + Vector2(gap, gap), Vector2(_cell - gap * 2.0, _cell - gap * 2.0))
	if TEX_CRATE != null:
		draw_texture_rect(TEX_CRATE, rect, false)
		return
	_round(rect, TD35Theme.WALL, int(clampf(_cell * 0.14, 6.0, 12.0)))
	var inset := _cell * 0.22
	var a := _px(cell) + Vector2(inset, inset)
	var b := _px(cell) + Vector2(_cell - inset, _cell - inset)
	var line := Color(1, 1, 1, 0.8)
	draw_line(a, b, line, maxf(2.0, _cell * 0.05))
	draw_line(Vector2(b.x, a.y), Vector2(a.x, b.y), line, maxf(2.0, _cell * 0.05))

## An unrevealed hidden piece: an obscured neutral tile with a "?" (no colour cue).
func _draw_hidden(cell: Vector2i) -> void:
	var gap := clampf(_cell * 0.08, 2.0, 4.0)
	var rect := Rect2(_px(cell) + Vector2(gap, gap), Vector2(_cell - gap * 2.0, _cell - gap * 2.0))
	if TEX_HIDDEN != null:
		draw_texture_rect(TEX_HIDDEN, rect, false, Color(0.75, 0.80, 0.92, 0.95))
	else:
		_round(rect, TD35Theme.FRAME, int(clampf(_cell * 0.16, 6.0, 14.0)))
	var font := ThemeDB.fallback_font
	var fs := int(_cell * 0.5)
	var w := font.get_string_size("?", HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
	draw_string(font, _px(cell) + Vector2(_cell * 0.5 - w * 0.5, _cell * 0.68), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, 0.95))

func _draw_piece(id: String, geometry: Dictionary, base: Vector2, alpha: float) -> void:
	if _dragging and id == _drag_id and alpha > 0.99:
		base = _px(state.pieces[id]["pos"]) + _drag_offset()
	var corners := _silhouette(geometry["offsets"])
	if corners.is_empty():
		return
	var center := Vector2.ZERO
	for corner in corners:
		center += corner
	center /= float(corners.size())
	var color := _piece_color(str(geometry["color"]))
	if id == _drag_id and alpha > 0.99:
		color = color.lightened(0.05)
	color.a = alpha
	var shadow := PackedVector2Array()
	var body := PackedVector2Array()
	var lifted := 1.0
	if id == _drag_id and alpha > 0.99:
		lifted = 1.025
	for corner in corners:
		var pixel := base + Vector2(corner) * _cell
		var from_center := pixel - (base + center * _cell)
		var placed := base + center * _cell + from_center * 0.94 * lifted
		# Within the 3 % inset the 0.94 scale leaves, so a resting piece's shadow stays on its
		# own cells and never spills onto the frame or a gate.
		shadow.append(placed + Vector2(0, _cell * 0.03))
		body.append(placed)
	var shadow_color := Color(TD35Theme.SHADOW, 0.28 * alpha)
	draw_colored_polygon(shadow, shadow_color)
	var edge := color.darkened(0.28)
	edge.a = alpha
	draw_colored_polygon(body, color)
	var shine := color.lightened(0.28)
	shine.a = 0.42 * alpha
	# Gloss: the body shrunk inwards, nudged up by less than the shrink, so it always stays
	# inside the piece outline (also for L-shapes).
	var inset := _cell * 0.07
	for gloss in Geometry2D.offset_polygon(body, -inset, Geometry2D.JOIN_MITER):
		var moved := PackedVector2Array()
		for point in gloss:
			moved.append(point + Vector2(0, -inset * 0.5))
		if moved.size() >= 3:
			draw_colored_polygon(moved, shine)
	var outline := body.duplicate()
	if outline.size() > 0:
		outline.append(outline[0])
	draw_polyline(outline, edge, maxf(2.0, _cell * 0.045), true)

func _silhouette(offsets: Array) -> PackedVector2Array:
	var occupied := {}
	for offset in offsets:
		occupied[offset] = true
	var edges := {}
	for offset in offsets:
		var cell: Vector2i = offset
		if not occupied.has(cell + Vector2i(0, -1)):
			edges[cell] = cell + Vector2i(1, 0)
		if not occupied.has(cell + Vector2i(1, 0)):
			edges[cell + Vector2i(1, 0)] = cell + Vector2i(1, 1)
		if not occupied.has(cell + Vector2i(0, 1)):
			edges[cell + Vector2i(1, 1)] = cell + Vector2i(0, 1)
		if not occupied.has(cell + Vector2i(-1, 0)):
			edges[cell + Vector2i(0, 1)] = cell
	if edges.is_empty():
		return PackedVector2Array()
	var start: Vector2i = edges.keys()[0]
	var cursor := start
	var poly := PackedVector2Array()
	for _i in edges.size() + 1:
		poly.append(Vector2(cursor))
		if not edges.has(cursor):
			break
		cursor = edges[cursor]
		if cursor == start:
			break
	return poly

func _drag_offset() -> Vector2:
	var step := _dir(_axis)
	var limit := float(_travel_cells()) * _cell
	return Vector2(step) * clampf(_drag_px, 0.0, limit)

func _travel_cells() -> int:
	var limits := _limits(_axis)
	return int(limits["max"]) + (1 if limits["exit"] else 0)

func _limits(direction: String) -> Dictionary:
	var max_dist := 0
	var has_exit := false
	if _drag_id == "" or state == null:
		return {"max": 0, "exit": false}
	if _limit_cache.has(direction):
		return _limit_cache[direction]
	for item in PuzzleEngine.legal_actions(definition, state, _drag_id):
		var action := item as PuzzleAction
		if action == null or action.direction != direction:
			continue
		if action.kind == PuzzleAction.EXIT:
			has_exit = true
		else:
			var dist := absi(action.landing.x - _drag_origin.x) + absi(action.landing.y - _drag_origin.y)
			max_dist = maxi(max_dist, dist)
	var result := {"max": max_dist, "exit": has_exit}
	_limit_cache[direction] = result
	return result

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventMouseButton or event is InputEventMouseMotion:
		perf_last_input_usec = Time.get_ticks_usec()
	if state == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin(event.position)
		else:
			_end()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_begin(event.position)
		else:
			_end()
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_move(event.position)
	elif event is InputEventScreenDrag:
		_move(event.position)

func _begin(px: Vector2) -> void:
	if input_locked:
		return
	var cell := _cell_at(px)
	var id := _piece_at(cell)
	if id == "":
		return
	_drag_id = id
	_drag_origin = state.pieces[id]["pos"]
	_grab = px
	_pointer = px
	_axis = ""
	_drag_px = 0.0
	_dragging = true
	_limit_cache.clear()
	_drag_doors.clear()
	if skin != null:
		for item in PuzzleEngine.legal_actions(definition, state, id):
			var action := item as PuzzleAction
			if action != null and action.kind == PuzzleAction.EXIT and action.gate_id != "":
				_drag_doors[action.gate_id] = action.direction
	grabbed.emit()

func _move(px: Vector2) -> void:
	if not _dragging or _cell <= 0.0:
		return
	_pointer = px
	var delta := px - _grab
	if _axis == "" and delta.length() < _cell * 0.18:
		return
	if _axis == "":
		var piece_axis := str(_cached_geo.get(_drag_id, {}).get("axis", "both"))
		if piece_axis == "h":
			if absf(delta.x) < _cell * 0.12:
				return
			_axis = "right" if delta.x > 0.0 else "left"
		elif piece_axis == "v":
			if absf(delta.y) < _cell * 0.12:
				return
			_axis = "down" if delta.y > 0.0 else "up"
		elif absf(delta.x) >= absf(delta.y):
			_axis = "right" if delta.x > 0.0 else "left"
		else:
			_axis = "down" if delta.y > 0.0 else "up"
	if _axis == "right":
		_drag_px = delta.x
	elif _axis == "left":
		_drag_px = -delta.x
	elif _axis == "down":
		_drag_px = delta.y
	else:
		_drag_px = -delta.y
	_drag_px = maxf(0.0, _drag_px)

func _end() -> void:
	if not _dragging:
		return
	var limits := _limits(_axis)
	var travel := _drag_px / _cell if _cell > 0.0 else 0.0
	var steps := steps_for_drag(travel, int(limits["max"]), bool(limits["exit"]), _near_screen_edge(_axis, _pointer))
	var actions := PuzzleEngine.legal_actions(definition, state, _drag_id)
	var action := choose_action(actions, _drag_origin, _axis, steps)
	var overshot := travel > float(limits["max"]) + 0.5 and not bool(limits["exit"])
	var id := _drag_id
	var axis := _axis
	var drop := _px(_drag_origin) + (_drag_offset() + _rubber_offset() if axis != "" else Vector2.ZERO)
	var pressed := axis != "" and travel > float(_travel_cells()) + PRESS_PAST
	_dragging = false
	_drag_id = ""
	_axis = ""
	_drag_doors.clear()
	_limit_cache.clear()
	if skin != null:
		# Release eases on from the finger's point; a press into a wall or the frame bumps.
		_visual[id] = drop
		_drop = {"id": id, "px": drop, "gate": action.gate_id if action != null else ""}
		if pressed and (action == null or action.kind != PuzzleAction.EXIT):
			_bump = {"id": id, "dir": axis, "t": 0.0}
	if action == null:
		if steps > 0:
			bumped.emit()
		return
	if overshot:
		bumped.emit()
	commit_requested.emit(action)

func _near_screen_edge(direction: String, px: Vector2) -> bool:
	var zone := maxf(EDGE_ZONE, _cell * 0.45)
	match direction:
		"left":
			return px.x <= zone
		"right":
			return px.x >= size.x - zone
		"up":
			return px.y <= zone
		"down":
			return px.y >= size.y - zone
	return false

func _piece_at(cell: Vector2i) -> String:
	if not is_same(_cached_geo_def, definition):
		_cached_geo = PuzzleEngine._geometry(definition)
		_cached_geo_def = definition
	var geometry := _cached_geo
	for id in geometry.keys():
		if not bool(state.pieces[id]["active"]):
			continue
		# A hidden piece cannot be grabbed until revealed; a hidden_color piece can slide on the board while its color is hidden.
		if not bool(state.pieces[id].get("revealed", true)) and str(geometry[id].get("reveal", "visible")) != "hidden_color":
			continue
		var origin: Vector2i = state.pieces[id]["pos"]
		for offset in geometry[id]["offsets"]:
			if origin + offset == cell:
				return str(id)
	return ""

func _dir(direction: String) -> Vector2i:
	match direction:
		"left":
			return Vector2i(-1, 0)
		"right":
			return Vector2i(1, 0)
		"up":
			return Vector2i(0, -1)
		"down":
			return Vector2i(0, 1)
	return Vector2i.ZERO

func _draw_spawners(flags: PuzzleState) -> void:
	for sp in definition.get("spawners", []):
		if typeof(sp) != TYPE_DICTIONARY:
			continue
		var sid := str(sp.get("id", ""))
		var pos_arr = sp.get("pos", null)
		if typeof(pos_arr) != TYPE_ARRAY or (pos_arr as Array).size() != 2:
			continue
		var cell := Vector2i(int(pos_arr[0]), int(pos_arr[1]))
		var q: Array = sp.get("queue", [])
		var idx := int(flags.spawners.get(sid, 0))
		var remaining := maxi(0, q.size() - idx)
		var rect := Rect2(_px(cell) + Vector2(_cell * 0.08, _cell * 0.08), Vector2(_cell * 0.84, _cell * 0.84))
		var bg := Color(0.11, 0.34, 0.44, 0.92) if remaining > 0 else Color(0.18, 0.22, 0.30, 0.65)
		var rim := Color(0.28, 0.86, 0.96, 0.95) if remaining > 0 else Color(0.42, 0.48, 0.58, 0.65)
		_round(rect, rim, int(clampf(_cell * 0.18, 6.0, 14.0)))
		_round(rect.grow(-maxf(2.0, _cell * 0.06)), bg, int(clampf(_cell * 0.14, 4.0, 10.0)))
		if remaining > 0:
			var font := ThemeDB.fallback_font
			var fs := maxi(10, int(_cell * 0.34))
			var txt := "+%d" % remaining
			var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fs)
			var asc := font.get_ascent(fs)
			var tpos := rect.get_center() + Vector2(-sz.x * 0.5, asc * 0.36)
			draw_string(font, tpos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.90, 0.98, 1.0, 0.95))

func _round(rect: Rect2, color: Color, radius: float) -> void:
	draw_style_box(TD35Theme.round_box(color, int(radius)), rect)
