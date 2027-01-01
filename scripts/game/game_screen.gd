extends Control
## Unified v2 gameplay screen (M1.3-C; plan §6). Opened by GameRoute when
## gameplay/engine = v2. Plays Classic (stable ids from CampaignCatalog, progress in
## ProgressStore via the Progress autoload) or the editor's custom v1 level (via LevelLoader /
## V1Adapter, never recorded). PuzzleSessionV2 owns state; BoardViewV2 only presents it;
## ClassicScore counts accepted actions and is never refunded by Undo.

## Launch context (GameLaunch): Classic, or a dev-only isolated campaign (the GP-1 prototype,
## Chapter 1), which uses its own store (user://gate_proto/, user://chapter1/), the themed board
## and no analytics or ads.
var _campaign := CampaignCatalog.CLASSIC
var _proto_store: ProgressStore = null
var _chapters: Array = []
var _entries: Array = []
var _index := -1
var _entry: Dictionary = {}
var _custom := false
var _definition: Dictionary = {}
var _session: PuzzleSessionV2
var _score := ClassicScore.new()
var _undos := 0
## The completion of this attempt was taken (stars fixed, analytics sent). Saving is tracked
## separately in _save_status, so a failed write is never shown as saved.
var _recorded := false
var _was_completed_before := false
var _abandoned_unsaved := false
var _earned := 0
## "" (nothing to save) | saved | partial (one of the two save files written; the other is
## retried) | failed (neither written: not durable) | read_only (newer save found).
var _save_status := ""
var _board: BoardViewV2
var _gate_rows: VBoxContainer
var _last_gate_notes_sig := ""
var _title: Label
var _title_sub: Label
var _moves: Label
var _timer_panel: PanelContainer
var _timer_label: Label
var _timer_icon: TextureRect
var _timer_warning_state := false
var _last_timer_text := ""
var _gate_card: PanelContainer
var _challenge := ChallengeSession.new()
var _challenge_cfg: Dictionary = {}
var _gate_note: Label
var _gate_note_box: ScrollContainer
## Largest share of the screen height the gate note may take before it scrolls.
const NOTE_MAX_SHARE := 0.22
var _win_layer: Control
var _win_card: Control
var _win_name: Label
var _win_star_row: StarRow
var _win_stars: Label
var _win_best: Label
var _win_wallet_lbl: Label
var _win_reward_card: PanelContainer
var _win_reward_sub: Label
var _win_reward_badge: TextureRect
var _save_note: Label
var _retry: Button
var _next: Button
var _pause_layer: Control
var _challenge_fail_layer: Control
var _challenge_fail_note: Label
var _perf_samples_ms: PackedFloat32Array = PackedFloat32Array()
var _perf_enabled := false
var _hint_table: Dictionary = {}
var _hint_used_in_attempt := false
var _active_hint: Dictionary = {}
var _reserved_boosters: Array[String] = []
var _earned_coins := 0
var _reward_status := ""
var _attempt_id := ""
var _assist_bar: HBoxContainer
var _coin_lbl: Label
var _hint_btn: Button
var _extra_time_btn: Button
var _freeze_btn: Button
var _assist_note: Label
var _win_coins: Label
## Asks before leaving a won attempt whose save failed (Menu, Levels, Restart).
var _confirm_layer: Control
var _confirm_note: Label
var _confirm_retry: Button
var _confirm_action := Callable()

const UNSAVED_LEAVE_NOTE := "This win could not be saved. If you leave now it will be lost when the game closes, unless a later save succeeds."
const UNSAVED_RETRY_FAILED := "Saving failed again. If you leave now this win will be lost when the game closes, unless a later save succeeds."

func _ready() -> void:
	var request := GameLaunch.take_request()
	_campaign = request["campaign"]
	_perf_enabled = OS.has_feature("perf_probe") or bool(ProjectSettings.get_setting("debug/perf_probe", false))
	_build()
	if (_campaign == CampaignCatalog.ADVANCED_QA or _campaign == CampaignCatalog.CHALLENGE_QA) and not DevAccess.enabled():
		_session = null
		_title.text = "QA route unavailable"
		return
	if _campaign == CampaignCatalog.DEPTH_PILOT and not (DevAccess.enabled() or bool(ProjectSettings.get_setting("gameplay/depth_pilot_enabled", false))):
		_session = null
		_title.text = "Depth Pilot unavailable"
		return
	if _campaign == CampaignCatalog.ALPHA30_PREVIEW and not (DevAccess.enabled() or bool(ProjectSettings.get_setting("gameplay/alpha30_preview_enabled", false))):
		_session = null
		_title.text = "Alpha Preview unavailable"
		return
	if request.get("challenge_override", {}) is Dictionary and not (request["challenge_override"] as Dictionary).is_empty() and DevAccess.enabled():
		_challenge_cfg = (request["challenge_override"] as Dictionary).duplicate()
	if _campaign != CampaignCatalog.CLASSIC:
		if _campaign == CampaignCatalog.COMMERCIAL and not GameRoute.is_commercial_enabled():
			_session = null
			_title.text = "Campaign unavailable"
			return
		_open_isolated()
		if _proto_store == null:
			_session = null
			_title.text = "Campaign storage unavailable"
			return
	elif Settings and Settings.custom_level != null:
		_custom = true
		_next.text = "Back to Editor"
		_open_custom()
		return
	if _campaign == CampaignCatalog.COMMERCIAL:
		_open_commercial(str(request.get("level_id", "")))
		return
	_entries = CampaignCatalog.levels(_campaign)
	if _entries.is_empty():
		_title.text = "No levels found"
		return
	var store := _store()
	if store == null:
		_session = null
		_title.text = "Campaign storage unavailable"
		return
	var unlocked := store.unlocked(_campaign)
	var start := unlocked
	if _campaign == CampaignCatalog.CLASSIC and Settings and Settings.selected_level >= 0:
		start = Settings.selected_level
	elif _campaign == CampaignCatalog.CHAPTER1 and int(request["level"]) >= 0:
		start = int(request["level"])   # replay from the Chapter 1 list
	elif _campaign == CampaignCatalog.ADVANCED_QA and DevAccess.enabled():
		unlocked = _entries.size() - 1
		start = clampi(int(request["level"]), 0, unlocked)
	elif _campaign == CampaignCatalog.DEPTH_PILOT and (DevAccess.enabled() or bool(ProjectSettings.get_setting("gameplay/depth_pilot_enabled", false))):
		unlocked = _entries.size() - 1
		start = clampi(int(request["level"]), 0, unlocked)
	elif _campaign == CampaignCatalog.ALPHA30_PREVIEW and (DevAccess.enabled() or bool(ProjectSettings.get_setting("gameplay/alpha30_preview_enabled", false))):
		unlocked = _entries.size() - 1
		start = clampi(int(request["level"]), 0, unlocked)
	elif _campaign == CampaignCatalog.CHALLENGE_QA and DevAccess.enabled():
		unlocked = _entries.size() - 1
		start = 0
		var req_id := str(request.get("level_id", ""))
		if req_id != "":
			for i in range(_entries.size()):
				if str(_entries[i].get("id", "")) == req_id:
					start = i
					break
	# Gating: never open a level past the player's progress, whatever the caller asked for.
	_load_index(clampi(mini(start, unlocked), 0, _entries.size() - 1))

func _open_commercial(req_id: String) -> void:
	var comm := CampaignCatalog.build_commercial()
	if not bool(comm.get("ok", false)):
		push_error("GameScreen: commercial catalog invalid: %s" % str(comm.get("diagnostics", [])))
		_session = null
		_title.text = "Campaign catalog unavailable"
		return
	_chapters = comm["chapters"]
	_entries = comm["levels"]
	if req_id == "":
		_session = null
		_title.text = "Level unavailable"
		return
	var target_idx := -1
	for i in _entries.size():
		if str((_entries[i] as Dictionary).get("id", "")) == req_id:
			target_idx = i
			break
	if target_idx < 0:
		_session = null
		_title.text = "Level unavailable"
		return
	var store := _store()
	var pt07_open := (bool(ProjectSettings.get_setting("gameplay/pt07_proto_enabled", false)) and req_id in ["a31", "a32", "a33"]) or (bool(ProjectSettings.get_setting("gameplay/pt08_campaign_enabled", false)) and (OS.has_feature("player_diag") or bool(ProjectSettings.get_setting("gameplay/pt08_diag_open", false))) and req_id.begins_with("a") and req_id.substr(1).to_int() >= 31 and req_id.substr(1).to_int() <= 60) or (OS.has_feature("pt15d_review") and req_id in ["a71", "a72", "a73", "a74", "a75"]) or (OS.has_feature("pt15e_review") and req_id in ["a76", "a77", "a78", "a79", "a80"]) or (OS.has_feature("pt15f_review") and req_id in ["a81", "a82", "a83", "a84", "a85"]) or (OS.has_feature("pt15g_review") and req_id in ["a86", "a87", "a88", "a89", "a90"]) or (OS.has_feature("pt15h_review") and req_id in ["a91", "a92", "a93", "a94", "a95"]) or (OS.has_feature("pt15i_review") and req_id in ["a96", "a97", "a98", "a99", "a100"]) or (OS.has_feature("pt15j_review") and req_id in ["a101", "a102", "a103", "a104", "a105"]) or (OS.has_feature("pt15k_review") and req_id in ["a106", "a107", "a108", "a109", "a110"])
	if store == null or (not pt07_open and not CampaignProgress.is_level_playable(store, _campaign, _chapters, req_id)):
		_session = null
		_title.text = "Level is locked"
		return
	_load_index(target_idx)

func _store() -> ProgressStore:
	if _campaign != CampaignCatalog.CLASSIC:
		return _proto_store
	return Progress.get_store()

## Isolated route (GP-1 prototype, Chapter 1): its own store, Carved Pearl board (the appearance
## setting), and a light haptic tick on each door pulse.
func _open_isolated() -> void:
	_proto_store = Progress.store_for(_campaign)
	_apply_appearance()
	if Settings:
		Settings.changed.connect(_apply_appearance)
	_board.door_pulsed.connect(func(_gate_id: String) -> void:
		if Audio:
			Audio.haptic(6))

## Hands the board the tokens for the current appearance. The session, undo history, move count
## and level stay as they are; only the board's drawing is rebuilt.
func _apply_appearance() -> void:
	var id := ThemeRegistry.resolve_id(Settings.appearance if Settings else ThemeRegistry.DEFAULT)
	if _board.skin != null and _board.skin.tokens.id == id:
		return
	_board.set_skin(BoardSkin.new(ThemeRegistry.resolve(id)))

func _analytics(event: String, params: Dictionary) -> void:
	if Analytics and _campaign == CampaignCatalog.CLASSIC:
		Analytics.log_event(event, params)

# --- UI ------------------------------------------------------------------------------------

func _build() -> void:
	var s := BSDesign.ui_scale(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	TD35Theme.make_workshop_bg(self)
	var safe := SafeArea.new()
	add_child(safe)
	var column := UIKit.column(safe)
	column.add_theme_constant_override("separation", BSDesign.px(6.0, s))

	# Top HUD: circular Pause + Reset (left), Wallet pill (right)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", BSDesign.px(8.0, s))
	var pause := BSDesign.make_circular_icon_btn("res://assets/art08/ui/icons/pause.png", "Pause", _on_pause, "Pause", s)
	var restart_top := BSDesign.make_circular_icon_btn("res://assets/art08/ui/icons/reset.png", "Reset", _on_restart, "Reset", s)
	bar.add_child(pause)
	bar.add_child(restart_top)
	var top_sp := Control.new()
	top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(top_sp)
	var wallet := BSDesign.make_wallet_pill(Callable(), s)
	wallet["panel"].visible = _campaign == CampaignCatalog.COMMERCIAL and not _custom
	_coin_lbl = wallet["label"]
	bar.add_child(wallet["panel"])
	column.add_child(bar)

	# Title panel + Stats row (Moves + optional Timer)
	var title_info := BSDesign.make_title_panel("Level", "", false, s)
	_title = title_info["title"]
	_title_sub = title_info["subtitle"]
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var title_panel: PanelContainer = title_info["panel"]
	title_panel.custom_minimum_size = Vector2(220.0 * s, 52.0 * s)
	column.add_child(title_panel)

	var stats_row := HBoxContainer.new()
	stats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_row.add_theme_constant_override("separation", BSDesign.px(10.0, s))
	var moves_pill := BSDesign.make_hud_pill("Moves 0", "", false, s)
	_moves = moves_pill["label"]
	stats_row.add_child(moves_pill["panel"])
	var timer_pill := BSDesign.make_hud_pill("00:00", "res://assets/art08/timer/timer_normal.png", false, s)
	_timer_panel = timer_pill["panel"]
	_timer_label = timer_pill["label"]
	_timer_icon = timer_pill["icon"]
	_timer_panel.visible = false
	stats_row.add_child(_timer_panel)
	column.add_child(stats_row)

	_board = BoardViewV2.new()
	_board.center_vertically = true
	_board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board.mouse_filter = Control.MOUSE_FILTER_STOP
	_board.commit_requested.connect(_on_commit)
	_board.bumped.connect(func() -> void:
		if Audio:
			Audio.sfx("bump")
			Audio.haptic(12))
	column.add_child(_board)

	# Instructions / Gate conditions parchment card
	_gate_card = PanelContainer.new()
	_gate_card.add_theme_stylebox_override("panel", BSDesign.box(BSDesign.PARCHMENT, BSDesign.px(14.0, s), BSDesign.GOLD_500, BSDesign.px(2.0, s), BSDesign.px(2.0, s), BSDesign.px(16.0, s), BSDesign.px(10.0, s)))
	_gate_card.visible = false
	_gate_note = UIKit.wrapping_label("", BSDesign.px(16.0, s), BSDesign.TEXT_ON_LIGHT)
	_gate_note.visible = false
	add_child(_gate_note)
	_gate_rows = VBoxContainer.new()
	_gate_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gate_rows.add_theme_constant_override("separation", BSDesign.px(6.0, s))
	_gate_note_box = ScrollContainer.new()
	_gate_note_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_gate_note_box.visible = false
	_gate_note_box.add_child(_gate_rows)
	_gate_card.add_child(_gate_note_box)
	column.add_child(_gate_card)
	_gate_rows.minimum_size_changed.connect(_fit_gate_note)
	get_viewport().size_changed.connect(_fit_gate_note)
	_board.shown_changed.connect(_refresh_gate_note)

	_assist_note = UIKit.wrapping_label("", BSDesign.px(14.0, s), BSDesign.GOLD_300)
	BSDesign.apply_label(_assist_note, BSDesign.px(14.0, s), 700, BSDesign.GOLD_300, true)
	_assist_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_assist_note.visible = false
	column.add_child(_assist_note)

	# Bottom Booster Bar (Undo + Commercial Assist)
	var dock_row := HBoxContainer.new()
	dock_row.add_theme_constant_override("separation", 6)
	dock_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var undo := _make_booster_btn("Undo", "res://assets/art08/boosters/undo_normal.png", "res://assets/art08/boosters/undo_disabled.png", _on_undo)
	dock_row.add_child(undo)
	_assist_bar = HBoxContainer.new()
	_assist_bar.add_theme_constant_override("separation", 6)
	_assist_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_assist_bar.visible = _campaign == CampaignCatalog.COMMERCIAL and not _custom
	_hint_btn = _make_booster_btn("Hint 30c", "res://assets/art08/boosters/hint_normal.png", "res://assets/art08/boosters/hint_disabled.png", _on_hint)
	_assist_bar.add_child(_hint_btn)
	_extra_time_btn = _make_booster_btn("+15s", "res://assets/art08/boosters/extra_time_normal.png", "res://assets/art08/boosters/extra_time_disabled.png", func() -> void: _on_use_booster(EconomyConfig.BOOSTER_EXTRA_TIME))
	_extra_time_btn.visible = false
	_assist_bar.add_child(_extra_time_btn)
	_freeze_btn = _make_booster_btn("Freeze", "res://assets/art08/boosters/freeze_normal.png", "res://assets/art08/boosters/freeze_disabled.png", func() -> void: _on_use_booster(EconomyConfig.BOOSTER_FREEZE_TIMER))
	_freeze_btn.visible = false
	_assist_bar.add_child(_freeze_btn)
	dock_row.add_child(_assist_bar)
	column.add_child(dock_row)
	_build_victory_overlay(self)
	var cfail := _modal(safe, "Challenge Failed")
	_challenge_fail_layer = cfail["layer"]
	var cfv: VBoxContainer = cfail["box"]
	_challenge_fail_note = UIKit.wrapping_label("Time or move budget ran out on this optional challenge.", 16, TD35Theme.NAVY)
	cfv.add_child(_challenge_fail_note)
	cfv.move_child(_challenge_fail_note, 1)
	_modal_button(cfv, "Retry Level", _restart_now, true)
	_modal_button(cfv, "Map" if _campaign == CampaignCatalog.COMMERCIAL else "Menu", _on_levels if _campaign == CampaignCatalog.COMMERCIAL else _on_menu, false)
	var paused := _modal(safe, "Paused")
	_pause_layer = paused["layer"]
	var pv: VBoxContainer = paused["box"]
	_modal_button(pv, "Resume", _on_resume, true)
	_modal_button(pv, "Restart", func() -> void:
		_set_pause(false)
		_on_restart(), false)
	_modal_button(pv, "Campaign" if _campaign == CampaignCatalog.COMMERCIAL else "Levels", _on_levels, false)
	_modal_button(pv, "Main Menu", _on_menu, false)
	var confirm := _modal(safe, "Progress Not Saved")
	_confirm_layer = confirm["layer"]
	var cv: VBoxContainer = confirm["box"]
	_confirm_note = UIKit.wrapping_label(UNSAVED_LEAVE_NOTE, 16, TD35Theme.NAVY)
	cv.add_child(_confirm_note)
	cv.move_child(_confirm_note, 1)
	_confirm_retry = _modal_button(cv, "Retry Save", _on_confirm_retry, true)
	_modal_button(cv, "Leave Anyway", _on_confirm_leave, false)
	_modal_button(cv, "Stay", _on_confirm_stay, false)

func _modal(safe: Node, heading: String) -> Dictionary:
	var m := BSDesign.make_modal_shell(safe, heading)
	return {"layer": m["layer"], "card": m["card"], "box": m["body"]}

func _modal_button(box: BoxContainer, text: String, callback: Callable, primary: bool) -> Button:
	var s := BSDesign.ui_scale(self)
	var b := UIKit.button(text, callback)
	if primary:
		BSDesign.style_primary_btn(b, 18, s)
	else:
		BSDesign.style_secondary_btn(b, 15, s)
	b.custom_minimum_size = Vector2(0, UIKit.touch_size(BSDesign.px(48.0, s)))
	box.add_child(b)
	return b

func _make_booster_btn(label_txt: String, normal_tex: String, disabled_tex: String, cb: Callable) -> Button:
	var s := BSDesign.ui_scale(self)
	var b := UIKit.button(label_txt, cb)
	BSDesign.style_secondary_btn(b, 12, s)
	b.custom_minimum_size = Vector2(60.0 * s, 56.0 * s)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.tooltip_text = label_txt
	if ResourceLoader.exists(normal_tex):
		b.icon = load(normal_tex)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.expand_icon = true
	b.set_meta("normal_tex", normal_tex)
	b.set_meta("disabled_tex", disabled_tex)
	return b

func _set_pause(on: bool) -> void:
	_pause_layer.visible = on
	if on:
		_challenge.pause()
	else:
		_challenge.resume()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if _session != null and _challenge.state == ChallengeSession.State.RUNNING and not _win_layer.visible and not _challenge_fail_layer.visible:
			_set_pause(true)

## The board's readable notes for the state on screen (follows the presentation, never ahead).
func _refresh_gate_note() -> void:
	var notes := _board.gate_notes()
	var joined := "\n".join(notes)
	if joined == _last_gate_notes_sig and _gate_rows != null and _gate_rows.get_child_count() == notes.size():
		return
	_last_gate_notes_sig = joined
	_gate_note.text = joined
	if _gate_rows != null:
		for c in _gate_rows.get_children():
			c.queue_free()
		var s := BSDesign.ui_scale(self)
		for line in notes:
			_gate_rows.add_child(_make_instruction_row(str(line), s))
	_gate_note_box.visible = not notes.is_empty()
	if _gate_card != null:
		_gate_card.visible = not notes.is_empty()
	_fit_gate_note()

static func _format_instruction_line(line: String) -> String:
	var out := line
	out = out.replace(" locked until its count reaches 0 (", ": ")
	out = out.replace("); it counts down once when ", " — -1 when ")
	out = out.replace("; once when ", ", ")
	out = out.replace(" locked until ", ": ")
	return out

func _make_instruction_row(line: String, s: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", BSDesign.px(8.0, s))
	var lower := line.to_lower()
	if "locked" in lower and ResourceLoader.exists("res://assets/art08/ui/icons/lock.png"):
		var lock_ic := TD35Theme.make_art_rect("res://assets/art08/ui/icons/lock.png", Vector2(20.0 * s, 20.0 * s))
		lock_ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(lock_ic)
	var swatch_col := ""
	for cname in ["red", "blue", "yellow", "green", "purple"]:
		if cname in lower:
			swatch_col = cname
			break
	if swatch_col != "":
		var pill := PanelContainer.new()
		pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pill.add_theme_stylebox_override("panel", BSDesign.box(TD35Theme.piece_color(swatch_col), BSDesign.px(6.0, s), Color(0, 0, 0, 0.35), 1, 0, BSDesign.px(6.0, s), BSDesign.px(2.0, s)))
		var g_lbl := Label.new()
		g_lbl.text = ThemeTokens.glyph_for(swatch_col)
		BSDesign.apply_label(g_lbl, BSDesign.px(12.0, s), 800, BSDesign.TEXT_ON_DARK, true)
		pill.add_child(g_lbl)
		row.add_child(pill)
	var display_line := _format_instruction_line(line)
	var lbl := UIKit.wrapping_label(display_line, BSDesign.px(16.0, s), BSDesign.TEXT_ON_LIGHT)
	BSDesign.apply_label(lbl, BSDesign.px(16.0, s), 600, BSDesign.TEXT_ON_LIGHT, false)
	lbl.add_theme_constant_override("line_spacing", BSDesign.px(3.0, s))
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lbl)
	return row

## Note area height: the text's own height, at most NOTE_MAX_SHARE of the screen.
func _fit_gate_note() -> void:
	var cap := get_viewport_rect().size.y * NOTE_MAX_SHARE
	var content_h := _gate_rows.get_combined_minimum_size().y if _gate_rows != null else _gate_note.get_combined_minimum_size().y
	_gate_note_box.custom_minimum_size.y = minf(content_h, cap)

func _refresh() -> void:
	_moves.text = _challenge.objective_text(_score.moves)
	if _challenge.time_limit_ms > 0:
		if _timer_panel != null:
			_timer_panel.visible = true
		_timer_label.visible = true
		_timer_label.text = (_challenge.format_time() + " (FROZEN)") if _challenge.is_frozen() else _challenge.format_time()
		_update_timer_style()
	else:
		if _timer_panel != null:
			_timer_panel.visible = false
		_timer_label.visible = false
	_refresh_assist_bar()
	_refresh_gate_note()

func _update_timer_style() -> void:
	if _timer_panel == null or _timer_label == null:
		return
	var frozen := _challenge.is_frozen()
	var warn := (not frozen) and _challenge.remaining_ms() <= 15000
	if warn != _timer_warning_state:
		_timer_warning_state = warn
		_timer_panel.add_theme_stylebox_override("panel", BSDesign.box(Color("#A8241B") if warn else Color("#1A3170"), 16, BSDesign.GOLD_500, 2, 2, 14, 6))
		if _timer_icon != null:
			var tp := "res://assets/art08/timer/timer_warning.png" if warn else "res://assets/art08/timer/timer_normal.png"
			if ResourceLoader.exists(tp):
				_timer_icon.texture = load(tp)
	_timer_label.add_theme_color_override("font_color", BSDesign.STATE_INFO_CYAN if frozen else (BSDesign.GOLD_300 if warn else BSDesign.TEXT_ON_DARK))

func _economy() -> EconomyStore:
	if _campaign != CampaignCatalog.COMMERCIAL or _custom:
		return null
	var prog := get_tree().get_root().get_node_or_null("Progress")
	return prog.economy() if prog != null else null

func _refresh_assist_bar() -> void:
	if _assist_bar == null:
		return
	var show_assist := _campaign == CampaignCatalog.COMMERCIAL and not _custom
	_assist_bar.visible = show_assist
	if not show_assist:
		return
	var has_timer := _challenge.time_limit_ms > 0
	_extra_time_btn.visible = has_timer
	_freeze_btn.visible = has_timer
	var econ := _economy()
	var timed := _challenge.time_limit_ms > 0 and not _challenge.is_failed() and (_session == null or not _session.is_won())
	if econ == null:
		_coin_lbl.text = "--"
		_hint_btn.disabled = true
		_extra_time_btn.disabled = true
		_freeze_btn.disabled = true
		return
	_coin_lbl.text = "%d" % econ.balance
	var valid_active := _session != null and HintService.is_hint_still_valid(_active_hint, _session.state, str(_entry.get("id", "")))
	_hint_btn.disabled = econ.read_only or ((not valid_active) and econ.balance < EconomyConfig.HINT_COST) or (_session != null and _session.is_won())
	var et_cnt := econ.booster_count(EconomyConfig.BOOSTER_EXTRA_TIME)
	var fr_cnt := econ.booster_count(EconomyConfig.BOOSTER_FREEZE_TIMER)
	_extra_time_btn.text = "+15s (%d)" % et_cnt
	_freeze_btn.text = "Freeze (%d)" % fr_cnt
	_extra_time_btn.disabled = econ.read_only or (not timed) or et_cnt <= 0
	_freeze_btn.disabled = econ.read_only or (not timed) or fr_cnt <= 0

func _release_reserved_boosters() -> void:
	if _reserved_boosters.is_empty():
		return
	var econ := _economy()
	if econ == null:
		return
	var remaining: Array[String] = []
	for tx_id in _reserved_boosters:
		var r := econ.release_booster(tx_id)
		if r["status"] != "ok" and r["status"] != "noop":
			remaining.append(tx_id)
	_reserved_boosters = remaining

func _settle_reserved_boosters() -> void:
	if _reserved_boosters.is_empty():
		return
	var econ := _economy()
	if econ == null:
		return
	var remaining: Array[String] = []
	for tx_id in _reserved_boosters:
		var r := econ.settle_booster(tx_id)
		if r["status"] != "ok" and r["status"] != "noop":
			remaining.append(tx_id)
	_reserved_boosters = remaining

func _format_hint_action(act: PuzzleAction) -> String:
	if act.kind == PuzzleAction.EXIT:
		return "Hint: Exit '%s' via gate '%s' (2-star cap)" % [act.piece_id, act.gate_id]
	return "Hint: Move '%s' %s (2-star cap)" % [act.piece_id, act.direction]

func _on_hint() -> void:
	if _session == null or _session.is_won() or _pause_layer.visible or _challenge.is_failed():
		return
	var econ := _economy()
	if econ == null:
		return
	var lid := str(_entry.get("id", ""))
	if lid == "" and _custom:
		lid = str(_definition.get("id", ""))
	if HintService.is_hint_still_valid(_active_hint, _session.state, lid):
		_assist_note.text = _format_hint_action(_active_hint["action"])
		_assist_note.visible = true
		return
	if _hint_table.is_empty():
		_hint_table = HintService.load_table()
		var pt08_on := bool(ProjectSettings.get_setting("gameplay/pt08_campaign_enabled", false)) or OS.has_feature("pt14a_review") or OS.has_feature("pt15a_pilot") or OS.has_feature("pt15c_review") or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")
		var pt15a_on := bool(ProjectSettings.get_setting("gameplay/pt15a_pilot_enabled", false)) or OS.has_feature("pt15a_pilot") or OS.has_feature("pt15c_review") or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")
		var pt15c_on := bool(ProjectSettings.get_setting("gameplay/pt15c_review_enabled", false)) or OS.has_feature("pt15c_review") or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")
		var pt15d_on := bool(ProjectSettings.get_setting("gameplay/pt15d_review_enabled", false)) or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")
		var pt15e_on := bool(ProjectSettings.get_setting("gameplay/pt15e_review_enabled", false)) or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")
		var pt15f_on := bool(ProjectSettings.get_setting("gameplay/pt15f_review_enabled", false)) or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")
		var pt15g_on := bool(ProjectSettings.get_setting("gameplay/pt15g_review_enabled", false)) or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")
		var pt15h_on := bool(ProjectSettings.get_setting("gameplay/pt15h_review_enabled", false)) or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")
		var pt15i_on := bool(ProjectSettings.get_setting("gameplay/pt15i_review_enabled", false)) or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")
		var pt15j_on := bool(ProjectSettings.get_setting("gameplay/pt15j_review_enabled", false)) or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")
		var pt15k_on := bool(ProjectSettings.get_setting("gameplay/pt15k_review_enabled", false)) or OS.has_feature("pt15k_review")
		if (bool(ProjectSettings.get_setting("gameplay/pt07_proto_enabled", false)) or pt08_on) and FileAccess.file_exists("res://data/hints_pt07.json"):
			var pt07_tbl := HintService.load_table("res://data/hints_pt07.json")
			var lv_map: Dictionary = _hint_table.get("levels", {})
			for k in (pt07_tbl.get("levels", {}) as Dictionary).keys():
				lv_map[k] = pt07_tbl["levels"][k]
			_hint_table["levels"] = lv_map
		if pt08_on and FileAccess.file_exists("res://data/hints_pt08.json"):
			var pt08_tbl := HintService.load_table("res://data/hints_pt08.json")
			var lv_map2: Dictionary = _hint_table.get("levels", {})
			for k in (pt08_tbl.get("levels", {}) as Dictionary).keys():
				lv_map2[k] = pt08_tbl["levels"][k]
			_hint_table["levels"] = lv_map2
		if pt15a_on and FileAccess.file_exists("res://data/hints_pt15a.json"):
			var pt15a_tbl := HintService.load_table("res://data/hints_pt15a.json")
			var lv_map3: Dictionary = _hint_table.get("levels", {})
			for k in (pt15a_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3[k] = pt15a_tbl["levels"][k]
			_hint_table["levels"] = lv_map3
		if pt15c_on and FileAccess.file_exists("res://data/hints_pt15c.json"):
			var pt15c_tbl := HintService.load_table("res://data/hints_pt15c.json")
			var lv_map3c: Dictionary = _hint_table.get("levels", {})
			for k in (pt15c_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3c[k] = pt15c_tbl["levels"][k]
			_hint_table["levels"] = lv_map3c
		if pt15d_on and FileAccess.file_exists("res://data/hints_pt15d.json"):
			var pt15d_tbl := HintService.load_table("res://data/hints_pt15d.json")
			var lv_map3d: Dictionary = _hint_table.get("levels", {})
			for k in (pt15d_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3d[k] = pt15d_tbl["levels"][k]
			_hint_table["levels"] = lv_map3d
		if pt15e_on and FileAccess.file_exists("res://data/hints_pt15e.json"):
			var pt15e_tbl := HintService.load_table("res://data/hints_pt15e.json")
			var lv_map3e: Dictionary = _hint_table.get("levels", {})
			for k in (pt15e_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3e[k] = pt15e_tbl["levels"][k]
			_hint_table["levels"] = lv_map3e
		if pt15f_on and FileAccess.file_exists("res://data/hints_pt15f.json"):
			var pt15f_tbl := HintService.load_table("res://data/hints_pt15f.json")
			var lv_map3f: Dictionary = _hint_table.get("levels", {})
			for k in (pt15f_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3f[k] = pt15f_tbl["levels"][k]
			_hint_table["levels"] = lv_map3f
		if pt15g_on and FileAccess.file_exists("res://data/hints_pt15g.json"):
			var pt15g_tbl := HintService.load_table("res://data/hints_pt15g.json")
			var lv_map3g: Dictionary = _hint_table.get("levels", {})
			for k in (pt15g_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3g[k] = pt15g_tbl["levels"][k]
			_hint_table["levels"] = lv_map3g
		if pt15h_on and FileAccess.file_exists("res://data/hints_pt15h.json"):
			var pt15h_tbl := HintService.load_table("res://data/hints_pt15h.json")
			var lv_map3h: Dictionary = _hint_table.get("levels", {})
			for k in (pt15h_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3h[k] = pt15h_tbl["levels"][k]
			_hint_table["levels"] = lv_map3h
		if pt15i_on and FileAccess.file_exists("res://data/hints_pt15i.json"):
			var pt15i_tbl := HintService.load_table("res://data/hints_pt15i.json")
			var lv_map3i: Dictionary = _hint_table.get("levels", {})
			for k in (pt15i_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3i[k] = pt15i_tbl["levels"][k]
			_hint_table["levels"] = lv_map3i
		if pt15j_on and FileAccess.file_exists("res://data/hints_pt15j.json"):
			var pt15j_tbl := HintService.load_table("res://data/hints_pt15j.json")
			var lv_map3j: Dictionary = _hint_table.get("levels", {})
			for k in (pt15j_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3j[k] = pt15j_tbl["levels"][k]
			_hint_table["levels"] = lv_map3j
		if pt15k_on and FileAccess.file_exists("res://data/hints_pt15k.json"):
			var pt15k_tbl := HintService.load_table("res://data/hints_pt15k.json")
			var lv_map3k: Dictionary = _hint_table.get("levels", {})
			for k in (pt15k_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3k[k] = pt15k_tbl["levels"][k]
			_hint_table["levels"] = lv_map3k
		if (bool(ProjectSettings.get_setting("gameplay/pt15b_lab_enabled", false)) or OS.has_feature("pt15b_lab")) and FileAccess.file_exists("res://data/hints_pt15b.json"):
			var pt15b_tbl := HintService.load_table("res://data/hints_pt15b.json")
			var lv_map4: Dictionary = _hint_table.get("levels", {})
			for k in (pt15b_tbl.get("levels", {}) as Dictionary).keys():
				lv_map4[k] = pt15b_tbl["levels"][k]
			_hint_table["levels"] = lv_map4
		if lid.begins_with("p09_") and FileAccess.file_exists("res://data/hints_pt09.json"):
			var pt09_tbl := HintService.load_table("res://data/hints_pt09.json")
			var lv_map3: Dictionary = _hint_table.get("levels", {})
			for k in (pt09_tbl.get("levels", {}) as Dictionary).keys():
				lv_map3[k] = pt09_tbl["levels"][k]
			_hint_table["levels"] = lv_map3
		if lid.begins_with("p10_") and FileAccess.file_exists("res://data/hints_pt10.json"):
			var pt10_tbl := HintService.load_table("res://data/hints_pt10.json")
			var lv_map4: Dictionary = _hint_table.get("levels", {})
			for k in (pt10_tbl.get("levels", {}) as Dictionary).keys():
				lv_map4[k] = pt10_tbl["levels"][k]
			_hint_table["levels"] = lv_map4
		if lid.begins_with("p11_") and FileAccess.file_exists("res://data/hints_pt11.json"):
			var pt11_tbl := HintService.load_table("res://data/hints_pt11.json")
			var lv_map5: Dictionary = _hint_table.get("levels", {})
			for k in (pt11_tbl.get("levels", {}) as Dictionary).keys():
				lv_map5[k] = pt11_tbl["levels"][k]
			_hint_table["levels"] = lv_map5
	var res := HintService.request_hint(_hint_table, lid, _definition, _session.state, false)
	if str(res.get("status", "")) != "READY":
		_assist_note.text = "No verified hint available for this board state (0 coins charged)."
		_assist_note.visible = true
		return
	if _custom and (lid.begins_with("p09_") or lid.begins_with("p10_") or lid.begins_with("p11_")):
		_hint_used_in_attempt = true
		_active_hint = res
		_assist_note.text = _format_hint_action(res["action"])
		_assist_note.visible = true
		if Audio:
			Audio.sfx("hint")
		return
	var sk := str(res.get("state_key", ""))
	var req_id := EconomyStore.hint_request_id(lid, sk)
	var spend := econ.spend_hint_for_request(req_id, lid, sk, HintService.serialize_action(res["action"]), int(res.get("steps_to_win", 0)))
	if spend["status"] != "ok" and spend["status"] != "already_paid":
		_assist_note.text = "Need %d coins for a hint." % EconomyConfig.HINT_COST if spend["status"] == "insufficient_funds" else "Hint unavailable (%s)." % str(spend["status"])
		_assist_note.visible = true
		_refresh_assist_bar()
		return
	_hint_used_in_attempt = true
	_active_hint = res
	_assist_note.text = _format_hint_action(res["action"])
	_assist_note.visible = true
	econ.mark_hint_delivered(req_id)
	if Audio:
		Audio.sfx("hint")
	_spawn_vfx("res://assets/art08/vfx/hint_ring.png", _board.size * 0.5)
	_refresh_assist_bar()

func _on_use_booster(item: String) -> void:
	if _session == null or _session.is_won() or _pause_layer.visible or _challenge.is_failed():
		return
	if _challenge.time_limit_ms <= 0:
		_assist_note.text = "Boosters apply to timed levels only."
		_assist_note.visible = true
		return
	var econ := _economy()
	if econ == null:
		return
	var lid := str(_entry.get("id", ""))
	if lid == "" and _custom:
		lid = str(_definition.get("id", ""))
	var tx_id := "b_%s_%d_%d" % [item, Time.get_ticks_msec(), _reserved_boosters.size()]
	var r := econ.reserve_booster(item, lid, tx_id)
	if r["status"] != "ok":
		_assist_note.text = "Booster unavailable (%s)." % str(r["status"])
		_assist_note.visible = true
		_refresh_assist_bar()
		return
	var del_res := econ.mark_booster_delivered(tx_id)
	if del_res["status"] != "ok":
		var rel := econ.release_booster(tx_id)
		if rel["status"] != "ok" and rel["status"] != "noop":
			_reserved_boosters.append(tx_id)
		_assist_note.text = "Booster unavailable (%s)." % str(del_res["status"])
		_assist_note.visible = true
		_refresh_assist_bar()
		return
	var applied := false
	if item == EconomyConfig.BOOSTER_EXTRA_TIME:
		applied = _challenge.add_extra_time(EconomyConfig.EXTRA_TIME_SECONDS)
	elif item == EconomyConfig.BOOSTER_FREEZE_TIMER:
		applied = _challenge.freeze_timer(EconomyConfig.FREEZE_TIMER_SECONDS)
	if not applied:
		var rel := econ.release_booster(tx_id)
		if rel["status"] != "ok" and rel["status"] != "noop":
			_reserved_boosters.append(tx_id)
		_refresh_assist_bar()
		return
	_reserved_boosters.append(tx_id)
	_assist_note.text = "Activated %s!" % EconomyConfig.booster_label(item)
	_assist_note.visible = true
	if Audio:
		Audio.sfx("extra_time" if item == EconomyConfig.BOOSTER_EXTRA_TIME else "freeze")
	_spawn_vfx("res://assets/art08/vfx/sparkle.png" if item == EconomyConfig.BOOSTER_EXTRA_TIME else "res://assets/art08/vfx/freeze_flake.png", _board.size * 0.5)
	_refresh()

# --- Level flow ----------------------------------------------------------------------------

func _load_index(index: int) -> void:
	if index < 0 or index >= _entries.size():
		return
	_index = index
	_entry = _entries[index]
	if _entry.has("challenge"):
		var val := CampaignCatalog.validate_challenge_cfg(_entry["challenge"])
		if bool(val.get("ok", false)):
			_challenge_cfg = val["config"]
		else:
			push_error("GameScreen: invalid challenge metadata on %s" % str(_entry.get("id", "")))
			_challenge_cfg = {}
	elif _challenge_cfg.is_empty():
		_challenge_cfg = {}
	else:
		# One-shot diagnostic override only applies to the initially launched level.
		if _index != 0 and _campaign != CampaignCatalog.COMMERCIAL:
			_challenge_cfg = {}
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(str(_entry["path"])))
	var loaded := LevelLoader.load_definition(raw if raw is Dictionary else {})
	if not bool(loaded["ok"]):
		push_error("failed to load level " + str(_entry["path"]))
		_session = null
		_title.text = "Level could not be loaded"
		return
	_start(loaded["definition"])
	if _campaign == CampaignCatalog.COMMERCIAL:
		_title.text = "Level %d" % (_index + 1)
		if _title_sub != null:
			var w_parts := str(_entry.get("title", "")).split(" — ")
			var w_name := w_parts[1] if w_parts.size() >= 2 else ""
			_title_sub.text = "Timed Challenge" if _challenge.time_limit_ms > 0 else w_name
			_title_sub.visible = _title_sub.text != ""
	elif _entry.has("title"):
		_title.text = str(_entry["title"])
	else:
		_title.text = "Level %d — %s" % [int(_entry["legacy_id"]), str((raw as Dictionary).get("name", ""))]
	_analytics("level_start", {"level": _level_number()})

func _open_custom() -> void:
	var raw: Variant = Settings.custom_level
	var loaded := LevelLoader.load_definition(raw if raw is Dictionary else {})
	if not bool(loaded["ok"]):
		_session = null
		_title.text = "Custom level is not valid"
		return
	var defn: Dictionary = loaded["definition"]
	var lid := str(defn.get("id", ""))
	var pt09_tok := ThemeTokens.pt09_theme(lid)
	if pt09_tok != null and _board != null:
		_board.set_skin(BoardSkin.new(pt09_tok))
	_start(defn)
	if pt09_tok != null:
		_title.text = "%s • %s" % [str(defn.get("name", "PT-09 Prototype")), pt09_tok.display_name]
	elif Settings and Settings.has_meta("pt15b_lab_return") and bool(Settings.get_meta("pt15b_lab_return")):
		_board.set_skin(BoardSkin.new(ThemeRegistry.resolve("a61")))
		_title.text = str(defn.get("name", "PT-15B Gate Proto"))
		if _title_sub != null:
			_title_sub.text = "Sequential Color Gates"
	else:
		_title.text = "Custom Level"
	if Settings and ((Settings.has_meta("pt09_lab_return") and bool(Settings.get_meta("pt09_lab_return"))) or (Settings.has_meta("pt10_lab_return") and bool(Settings.get_meta("pt10_lab_return"))) or (Settings.has_meta("pt11_lab_return") and bool(Settings.get_meta("pt11_lab_return"))) or (Settings.has_meta("pt15b_lab_return") and bool(Settings.get_meta("pt15b_lab_return")))):
		_next.text = "Back to Menu" if Settings.has_meta("pt15b_lab_return") and bool(Settings.get_meta("pt15b_lab_return")) else "Back to Lab"

func _start(definition: Dictionary) -> void:
	_release_reserved_boosters()
	_hint_used_in_attempt = false
	_active_hint = {}
	_earned_coins = 0
	_reward_status = ""
	_attempt_id = "att_%d_%d" % [Time.get_ticks_usec(), randi() % 100000]
	if _assist_note != null:
		_assist_note.visible = false
	if _win_coins != null:
		_win_coins.visible = false
	_definition = definition
	_session = PuzzleSessionV2.open(definition)
	_score.on_restart()
	_undos = 0
	var cfg: Dictionary = _challenge_cfg if not _challenge_cfg.is_empty() else {}
	if _entry.has("mandatory"):
		cfg = cfg.duplicate()
		cfg["mandatory"] = bool(_entry["mandatory"])
	_challenge.start(cfg)
	_recorded = false
	_was_completed_before = false
	_abandoned_unsaved = false
	_save_status = ""
	_show_save_status()
	_board.reconcile()
	_board.set_locked(false)
	_board.show_state(_definition, _session.state)
	_win_layer.visible = false
	_challenge_fail_layer.visible = false
	_confirm_layer.visible = false
	_confirm_action = Callable()
	_set_pause(false)
	_refresh()
	if _campaign == CampaignCatalog.COMMERCIAL and not _custom:
		var econ := _economy()
		var lid := str(_entry.get("id", ""))
		if econ != null and _session != null and lid != "":
			var undeliv := econ.find_undelivered_hint(lid, HintService.state_key(_session.state))
			if not undeliv.is_empty():
				var act := HintService.deserialize_action(undeliv.get("action", {}))
				if act != null:
					_hint_used_in_attempt = true
					_active_hint = {
						"status": "READY",
						"level_id": lid,
						"state_key": str(undeliv.get("state_key", "")),
						"action": act,
						"steps_to_win": int(undeliv.get("steps_to_win", 1)),
					}
					if _assist_note != null:
						_assist_note.text = _format_hint_action(act)
						_assist_note.visible = true
					econ.mark_hint_delivered(str(undeliv.get("request_id", "")))
					_refresh_assist_bar()

func _level_number() -> int:
	return 0 if _custom else int(_entry.get("legacy_id", 0))

# --- Input ---------------------------------------------------------------------------------

func _on_commit(action: PuzzleAction) -> void:
	if _session == null or _session.input_locked or _pause_layer.visible or _session.is_won() or _challenge.is_failed():
		return
	_challenge.tick()
	if _challenge.is_failed():
		_show_challenge_failed()
		return
	var previous := _session.state
	var applied := _session.commit(action)
	if not bool(applied["ok"]):
		if Audio:
			Audio.sfx("bump")
		return
	_score.on_commit()
	_active_hint = {}
	if _assist_note != null:
		_assist_note.visible = false
	_settle_reserved_boosters()
	_challenge.on_commit(_score.moves, _session.is_won())
	# Lock at once; it lifts only when the board's presentation queue drains (M1.2 R2).
	_session.input_locked = true
	_board.set_locked(true)
	var leaving := action.kind == PuzzleAction.EXIT
	if leaving:
		_board.note_exit(action.piece_id, action.direction)
	_board.show_state(_definition, _session.state, leaving)
	_board.begin_transition(previous, applied.get("events", []), leaving)
	if Audio:
		Audio.sfx("exit" if leaving else "slide")
		Audio.haptic(18 if leaving else 8)
		for ev in applied.get("events", []):
			if ev is PuzzleEvent:
				match ev.type:
					PuzzleEvent.GATE_UNLOCKED: Audio.sfx("lock_open")
					PuzzleEvent.BLOCKER_REMOVED: Audio.sfx("blocker_remove")
					PuzzleEvent.PIECE_REVEALED: Audio.sfx("hidden_reveal")
					PuzzleEvent.GATE_COUNTER_CHANGED: Audio.sfx("counter_tick")
	if leaving:
		_spawn_vfx("res://assets/art08/vfx/burst.png", _board.size * 0.5)
	_refresh()
	if _session.is_won() and not _challenge.is_failed():
		_record_win()
	elif _challenge.is_failed():
		_show_challenge_failed()

## Saves the result as soon as the winning move is accepted, so leaving during the final
## animation cannot lose it. Custom (editor) levels are never recorded (par 0 = 3 stars,
## as on the legacy route).
## The completion (stars, analytics) is taken once per attempt; saving may be retried.
func _record_win() -> void:
	if _recorded:
		return
	_recorded = true
	var base_stars := _score.stars(int(_entry.get("par", 0)))
	_earned = _challenge.apply_star_rule(base_stars, _hint_used_in_attempt)
	if not _custom:
		_persist_win()
	_analytics("level_complete", {"level": _level_number(), "moves": _score.moves, "stars": _earned, "undos": _undos})

## Writes this attempt's completion. Idempotent: the store keeps the best stars and the highest
## unlock, so retrying the same completion never adds stars. progress_v2.save and the legacy
## progress.save are independent copies (the next launch merges either into the other), so one
## written copy is durable; neither written is not.
func _persist_win() -> void:
	var store := _store()
	if store == null:
		_save_status = "failed"
		_show_save_status()
		return
	if _campaign == CampaignCatalog.COMMERCIAL:
		if not _was_completed_before:
			_was_completed_before = store.stars(_campaign, str(_entry["id"])) >= 1
		var result := store.record_confirmed_completion(_campaign, str(_entry["id"]), _index, _earned)
		_save_status = str(result.get("status", "failed"))
		if _save_status == "saved":
			var econ := _economy()
			if econ == null or econ.read_only:
				_reward_status = EconomyConfig.REWARD_UNAVAILABLE
			else:
				var cr := econ.credit_level_reward(str(_entry["id"]), _earned)
				var ch_ok := true
				if cr["status"] == "ok" or cr["status"] == "noop":
					_earned_coins += int(cr.get("delta", 0))
					var cstate := CampaignProgress.completion_state(store, _campaign, _chapters, str(_entry["id"]))
					if bool(cstate.get("chapter_complete", false)):
						var chr := econ.credit_chapter_reward(str(_entry.get("chapter_id", "")))
						if chr["status"] == "ok" or chr["status"] == "noop":
							_earned_coins += int(chr.get("delta", 0))
						else:
							ch_ok = false
					if not ch_ok:
						_reward_status = EconomyConfig.REWARD_PENDING_SETTLEMENT
					elif _earned_coins > 0:
						_reward_status = EconomyConfig.REWARD_NEWLY_CREDITED
					else:
						_reward_status = EconomyConfig.REWARD_ALREADY_COLLECTED
				else:
					_reward_status = EconomyConfig.REWARD_PENDING_SETTLEMENT
		if _save_status != "saved":
			push_warning("commercial progress save %s: %s" % [_save_status, str(result)])
		_show_save_status()
		return
	var result := store.record_completion(_campaign, str(_entry["id"]), _index, _earned)
	var v2_ok := int(result.get("v2", FAILED)) == OK
	var v1 := int(result.get("v1", -1))
	var v1_ok := v1 == OK
	if store.read_only:
		_save_status = "read_only"
	elif v2_ok and (v1_ok or v1 == -1):
		_save_status = "saved"
	elif v2_ok or v1_ok:
		_save_status = "partial"
	else:
		_save_status = "failed"
	if _save_status != "saved":
		push_warning("progress save %s: %s" % [_save_status, str(result)])
	_show_save_status()

func _save_pending() -> bool:
	return _recorded and not _custom and (_save_status == "failed" or _save_status == "partial")

func _show_save_status() -> void:
	var failed_msg := "This replay's result could not be saved. Your previous progress is preserved. Tap Retry Save." if (_campaign == CampaignCatalog.COMMERCIAL and _was_completed_before) else "Progress could not be saved. The next level stays locked until this win is saved. Tap Retry Save."
	var notes := {
		"partial": "Progress saved. A backup copy could not be written and will be retried.",
		"failed": failed_msg,
		"unresolved": "Save state could not be confirmed. Progression is paused until storage is verified.",
		"stale_conflict": "Newer progress was found on this device. Reload the campaign to continue.",
		"read_only": "Progress is not being saved: this device has a save from a newer version of the game.",
	}
	_save_note.text = str(notes.get(_save_status, ""))
	_save_note.visible = notes.has(_save_status)
	_retry.visible = _save_pending()
	# Advancing on an unconfirmed/blocked win is forbidden.
	var blocked := _save_status in ["failed", "unresolved", "stale_conflict"] or (_campaign == CampaignCatalog.COMMERCIAL and _save_status == "read_only")
	_next.disabled = blocked

func _on_retry_save() -> void:
	if _save_pending():
		_persist_win()

## Leaving a won attempt (Next, Restart, Menu, Levels) retries a pending save once. The
## completion stays in the store's memory either way and is written again by the next save.
func _retry_pending_save() -> void:
	if _save_pending():
		_persist_win()

## Menu, Levels and Restart on a win whose save still fails after one more try: ask first.
## Returns true when the confirmation took over (the caller must not continue).
func _confirm_if_unsaved(action: Callable) -> bool:
	if _save_pending():
		_retry_pending_save()
	var unsaved := _save_status == "failed" or _save_status == "unresolved" or (_campaign == CampaignCatalog.COMMERCIAL and (_save_status == "read_only" or _save_status == "stale_conflict"))
	if not unsaved:
		return false
	_confirm_action = action
	var leave_notes := {
		"unresolved": "Save state could not be confirmed. Leaving will keep only previously confirmed progress.",
		"stale_conflict": "Newer progress was found on this device. Leaving will preserve the newer data.",
		"read_only": "Progress is not being saved because this device has a save from a newer version.",
	}
	_confirm_note.text = str(leave_notes.get(_save_status, UNSAVED_LEAVE_NOTE))
	_confirm_retry.visible = _save_pending()
	_confirm_layer.visible = true
	return true

func _on_confirm_retry() -> void:
	if not _save_pending():
		return
	_persist_win()
	if _save_status != "saved" and not (_campaign == CampaignCatalog.CLASSIC and _save_status == "partial"):
		_confirm_note.text = UNSAVED_RETRY_FAILED
		_confirm_retry.visible = _save_pending()
		return
	_run_confirmed()

func _on_confirm_leave() -> void:
	push_warning("leaving with an unsaved win (level %d)" % _level_number())
	_abandoned_unsaved = true
	_run_confirmed()

func _on_confirm_stay() -> void:
	_confirm_layer.visible = false
	_confirm_action = Callable()

func _run_confirmed() -> void:
	_confirm_layer.visible = false
	var action := _confirm_action
	_confirm_action = Callable()
	if action.is_valid():
		action.call()

func _exit_tree() -> void:
	_release_reserved_boosters()
	if _perf_enabled and _perf_samples_ms.size() > 0:
		var arr: Array[float] = []
		var total_ms := 0.0
		for v in _perf_samples_ms:
			arr.append(v)
			total_ms += v
		arr.sort()
		var n := arr.size()
		var p50 := arr[mini(n - 1, int(floor(n * 0.50)))]
		var p95 := arr[mini(n - 1, int(floor(n * 0.95)))]
		var p99 := arr[mini(n - 1, int(floor(n * 0.99)))]
		var avg_fps := (float(n) * 1000.0) / maxf(1.0, total_ms)
		print("PERF_PROBE_SUMMARY | samples=%d | p50=%.2fms | p95=%.2fms | p99=%.2fms | avg_fps=%.1f" % [n, p50, p95, p99, avg_fps])

func _build_victory_overlay(parent: Control) -> void:
	var s := BSDesign.ui_scale(self)
	_win_layer = ColorRect.new()
	_win_layer.color = Color(0.06, 0.09, 0.16, 0.94)
	_win_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_win_layer.visible = false
	parent.add_child(_win_layer)

	var vsafe := SafeArea.new()
	_win_layer.add_child(vsafe)

	var root_vb := UIKit.column(vsafe)
	root_vb.add_theme_constant_override("separation", BSDesign.px(8.0, s))

	# Top bar: right-aligned wallet pill
	var top_bar := HBoxContainer.new()
	var top_sp := Control.new()
	top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(top_sp)
	var wallet_pill := BSDesign.make_wallet_pill(Callable(), s)
	_win_wallet_lbl = wallet_pill["label"]
	var wallet_panel: PanelContainer = wallet_pill["panel"]
	wallet_panel.visible = (_campaign == CampaignCatalog.COMMERCIAL and not _custom)
	top_bar.add_child(wallet_panel)
	root_vb.add_child(top_bar)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_child(center)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", BSDesign.px(6.0, s))
	col.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	center.add_child(col)
	_win_card = col
	center.resized.connect(func() -> void:
		col.custom_minimum_size.x = minf(320.0 * s, maxf(180.0, center.size.x))
		var compact := center.size.y < 630.0 * s
		var hero := col.get_node_or_null("VictoryHero") as Control
		if hero != null:
			hero.custom_minimum_size.y = (108.0 if compact else 148.0) * s)

	# Header Banner: Level Complete! + Level X · World Name
	var hdr := PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", BSDesign.box(BSDesign.NAVY_900, BSDesign.px(14.0, s), BSDesign.GOLD_500, BSDesign.px(3.0, s), BSDesign.px(2.0, s), BSDesign.px(14.0, s), BSDesign.px(7.0, s)))
	var hdr_vb := VBoxContainer.new()
	hdr_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr_vb.add_theme_constant_override("separation", 1)
	var hdr_title := Label.new()
	hdr_title.text = "Level Complete!"
	hdr_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BSDesign.apply_label(hdr_title, BSDesign.px(22.0, s), 900, BSDesign.TEXT_ON_DARK, true)
	hdr_vb.add_child(hdr_title)
	_win_name = Label.new()
	_win_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BSDesign.apply_label(_win_name, BSDesign.px(13.0, s), 700, Color(0.84, 0.88, 0.96), false)
	hdr_vb.add_child(_win_name)
	hdr.add_child(hdr_vb)
	col.add_child(hdr)

	# Elevated 3-Star Row
	_win_star_row = StarRow.new()
	_win_star_row.elevate_center = true
	_win_star_row.custom_minimum_size = Vector2(210.0 * s, 54.0 * s)
	_win_star_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_win_star_row)

	# Compact score/best line (kept for clarity + test compatibility)
	_win_stars = Label.new()
	_win_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BSDesign.apply_label(_win_stars, BSDesign.px(15.0, s), 800, BSDesign.GOLD_300, true)
	col.add_child(_win_stars)

	_win_best = UIKit.wrapping_label("", BSDesign.px(13.0, s), Color(0.76, 0.82, 0.92))
	col.add_child(_win_best)

	# Prominent BLOKI Celebration Hero
	var hero_wrap := Control.new()
	hero_wrap.name = "VictoryHero"
	hero_wrap.custom_minimum_size = Vector2(0, 148.0 * s)
	hero_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var glow_sz := 188.0 * s
	var glow := TD35Theme.make_art_rect("res://assets/art08/vfx/soft_glow.png", Vector2(glow_sz, glow_sz))
	glow.set_anchors_preset(Control.PRESET_CENTER)
	glow.offset_left = -glow_sz * 0.5
	glow.offset_right = glow_sz * 0.5
	glow.offset_top = -glow_sz * 0.5
	glow.offset_bottom = glow_sz * 0.5
	glow.modulate = Color(1.0, 0.88, 0.55, 0.55)
	hero_wrap.add_child(glow)
	var bloki_sz := 140.0 * s
	var bloki := TD35Theme.make_art_rect("res://assets/art08/brand/bloki_victory.png", Vector2(bloki_sz, bloki_sz))
	bloki.set_anchors_preset(Control.PRESET_CENTER)
	bloki.offset_left = -bloki_sz * 0.5
	bloki.offset_right = bloki_sz * 0.5
	bloki.offset_top = -bloki_sz * 0.5
	bloki.offset_bottom = bloki_sz * 0.5
	hero_wrap.add_child(bloki)
	col.add_child(hero_wrap)

	# Coin Reward Panel (4 distinct visual states)
	_win_reward_card = PanelContainer.new()
	_win_reward_card.visible = false
	var rew_hb := HBoxContainer.new()
	rew_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	rew_hb.add_theme_constant_override("separation", BSDesign.px(10.0, s))
	rew_hb.add_child(TD35Theme.make_art_rect("res://assets/art08/ui/currency/coin_stack.png", Vector2(36.0 * s, 36.0 * s)))
	var rew_text_vb := VBoxContainer.new()
	rew_text_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rew_text_vb.add_theme_constant_override("separation", 1)
	_win_coins = Label.new()
	_win_coins.visible = false
	BSDesign.apply_label(_win_coins, BSDesign.px(18.0, s), 800, BSDesign.TEXT_ON_LIGHT, false)
	rew_text_vb.add_child(_win_coins)
	_win_reward_sub = Label.new()
	BSDesign.apply_label(_win_reward_sub, BSDesign.px(13.0, s), 600, Color(0.28, 0.22, 0.12), false)
	rew_text_vb.add_child(_win_reward_sub)
	rew_hb.add_child(rew_text_vb)
	_win_reward_badge = TD35Theme.make_art_rect("res://assets/art08/ui/icons/check.png", Vector2(24.0 * s, 24.0 * s))
	rew_hb.add_child(_win_reward_badge)
	_win_reward_card.add_child(rew_hb)
	col.add_child(_win_reward_card)

	_save_note = UIKit.wrapping_label("", BSDesign.px(13.0, s), Color(1.0, 0.85, 0.55))
	_save_note.visible = false
	col.add_child(_save_note)

	_retry = _modal_button(col, "Retry Save", _on_retry_save, false)
	_retry.visible = false
	_retry.custom_minimum_size.y = 48.0 * s

	# Primary Next button
	_next = _modal_button(col, "Next", _on_next, true)
	_next.custom_minimum_size.y = 50.0 * s

	# Secondary Row: Retry + Campaign / Map
	var sec_row := HBoxContainer.new()
	sec_row.add_theme_constant_override("separation", BSDesign.px(8.0, s))
	var replay_btn := _modal_button(sec_row, "Retry", _on_restart, false)
	replay_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	replay_btn.custom_minimum_size.y = 46.0 * s
	var map_btn := _modal_button(sec_row, "Campaign" if _campaign == CampaignCatalog.COMMERCIAL else "Menu", _on_levels if _campaign == CampaignCatalog.COMMERCIAL else _on_menu, false)
	map_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_btn.custom_minimum_size.y = 46.0 * s
	col.add_child(sec_row)

func _show_challenge_failed() -> void:
	_board.set_locked(true)
	if Audio:
		Audio.sfx("challenge_failed")
	_challenge_fail_note.text = "Time ran out on this optional challenge." if _challenge.state == ChallengeSession.State.FAILED_TIME else "Move budget exceeded on this optional challenge."
	_challenge_fail_layer.visible = true

func _update_victory_labels(stored_best: int) -> void:
	_win_star_row.earned = _earned
	_win_stars.text = "%d / 3 Stars" % _earned
	if _win_wallet_lbl != null and Progress != null and Progress.economy() != null:
		_win_wallet_lbl.text = "%d" % Progress.economy().balance
	var outcome_note := _challenge.challenge_outcome_text()
	var show_comm := _campaign == CampaignCatalog.COMMERCIAL and not _custom
	if _win_reward_card != null:
		_win_reward_card.visible = show_comm
	if _custom or _save_status == "saved":
		var best_stars := maxi(stored_best, _earned)
		_win_best.text = ("Best Performance: %d / 3 Stars — %s" % [best_stars, outcome_note]) if outcome_note != "" else ("Best Performance: %d / 3 Stars" % best_stars)
		if _win_coins != null and show_comm:
			if _reward_status == EconomyConfig.REWARD_NEWLY_CREDITED:
				_win_coins.text = "+%d Coins" % _earned_coins
				_win_reward_sub.text = "Added to your wallet"
				_apply_reward_card_style(Color("#F6CE58"), BSDesign.GOLD_500, BSDesign.TEXT_ON_LIGHT, Color(0.28, 0.20, 0.08), "res://assets/art08/ui/icons/check.png")
			elif _reward_status == EconomyConfig.REWARD_ALREADY_COLLECTED:
				_win_coins.text = "0 Coins (Already Collected)"
				_win_reward_sub.text = "No new coins for replaying"
				_apply_reward_card_style(Color("#D8DCE6"), BSDesign.GOLD_500, BSDesign.TEXT_ON_LIGHT, Color(0.32, 0.34, 0.42), "res://assets/art08/ui/icons/info.png")
			elif _reward_status == EconomyConfig.REWARD_PENDING_SETTLEMENT:
				_win_coins.text = "Coins Pending Settlement"
				_win_reward_sub.text = "Waiting for save confirmation"
				_apply_reward_card_style(BSDesign.NAVY_700, BSDesign.GOLD_500, BSDesign.TEXT_ON_DARK, Color(0.80, 0.86, 0.96), "res://assets/art08/ui/icons/help.png")
			else:
				_win_coins.text = "Coins Unavailable"
				_win_reward_sub.text = "This attempt has no reward"
				_apply_reward_card_style(Color("#3C4456"), Color("#6C7488"), BSDesign.TEXT_ON_DARK, Color(0.76, 0.80, 0.88), "res://assets/art08/ui/icons/close.png")
			_win_coins.visible = true
	else:
		_win_best.text = "Confirmed Best: %d / 3 Stars (Current attempt not saved)" % stored_best
		if _win_coins != null and show_comm:
			_win_coins.text = "Coins pending confirmed save"
			_win_reward_sub.text = "Waiting for save confirmation"
			_apply_reward_card_style(BSDesign.NAVY_700, BSDesign.GOLD_500, BSDesign.TEXT_ON_DARK, Color(0.80, 0.86, 0.96), "res://assets/art08/ui/icons/help.png")
			_win_coins.visible = true

func _apply_reward_card_style(bg: Color, border: Color, title_col: Color, sub_col: Color, icon_path: String) -> void:
	var s := BSDesign.ui_scale(self)
	if _win_reward_card != null:
		_win_reward_card.add_theme_stylebox_override("panel", BSDesign.box(bg, BSDesign.px(16.0, s), border, BSDesign.px(2.0, s), BSDesign.px(2.0, s), BSDesign.px(14.0, s), BSDesign.px(10.0, s)))
	if _win_coins != null:
		_win_coins.add_theme_color_override("font_color", title_col)
	if _win_reward_sub != null:
		_win_reward_sub.add_theme_color_override("font_color", sub_col)
	if _win_reward_badge != null and ResourceLoader.exists(icon_path):
		_win_reward_badge.texture = load(icon_path)

func _process(delta: float) -> void:
	if _perf_enabled and delta > 0.0:
		_perf_samples_ms.append(delta * 1000.0)
	if _session == null:
		return
	if _challenge.state == ChallengeSession.State.RUNNING and _challenge.time_limit_ms > 0 and not _session.is_won():
		_challenge.tick()
		if _timer_label.visible:
			var next_timer := (_challenge.format_time() + " (FROZEN)") if _challenge.is_frozen() else _challenge.format_time()
			if next_timer != _last_timer_text:
				_last_timer_text = next_timer
				_timer_label.text = next_timer
				_update_timer_style()
		if _challenge.is_failed() and not _challenge_fail_layer.visible:
			_show_challenge_failed()
			return
	if not _session.input_locked or _board.transition_active():
		return
	_session.input_locked = false
	_board.set_locked(false)
	# The win card waits for the winning move's transitions so they stay visible.
	if _session.is_won() and not _challenge.is_failed() and not _win_layer.visible:
		_win_name.text = ("%s · %s" % [_title.text, _title_sub.text]) if (_title_sub != null and _title_sub.text != "") else _title.text
		var stored_best := 0
		var st := _store()
		if st != null and _entry.has("id"):
			stored_best = st.stars(_campaign, str(_entry["id"]))
		_update_victory_labels(stored_best)
		_win_layer.visible = true
		if not OS.has_feature("headless") and not DisplayServer.get_name().to_lower().contains("headless") and _win_card != null:
			_win_card.scale = Vector2(0.92, 0.92)
			var tw := create_tween()
			tw.tween_property(_win_card, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_spawn_confetti()
		if Audio:
			Audio.sfx("win")

## A win is final for the attempt, as on the legacy route (its win card blocks Undo): Undo is
## ignored from the winning move on, including during the final animation, so the recorded
## completion, the shown stars and the board never disagree. Restart or Next start a new attempt.
func _on_undo() -> void:
	if _session == null or _pause_layer.visible or _session.is_won():
		return
	# Undo interrupts a playing transition: settle it, then restore the previous snapshot.
	_board.reconcile()
	_session.input_locked = false
	_board.set_locked(false)
	if not _session.undo():
		return
	if Audio:
		Audio.sfx("undo")
	_score.on_undo()
	_active_hint = {}
	if _assist_note != null:
		_assist_note.visible = false
	_undos += 1
	_win_layer.visible = false
	_board.show_state(_definition, _session.state)
	_refresh()
	_analytics("undo_used", {"level": _level_number()})

func _on_restart() -> void:
	if _session == null or _confirm_if_unsaved(_restart_now):
		return
	_restart_now()

func _restart_now() -> void:
	_analytics("level_restart", {"level": _level_number()})
	if _custom:
		_start(_definition)
	else:
		_load_index(_index)

func _on_pause() -> void:
	if _session != null and not _win_layer.visible and not _confirm_layer.visible:
		_set_pause(true)

func _on_resume() -> void:
	_set_pause(false)

# --- Navigation ----------------------------------------------------------------------------

func _on_next() -> void:
	if _custom:
		var back_scene := GameRoute.EDITOR_SCENE
		if Settings and Settings.has_meta("pt11_lab_return") and bool(Settings.get_meta("pt11_lab_return")):
			back_scene = GameRoute.PT11_LAB_SCENE
			Settings.set_meta("pt11_lab_return", false)
		elif Settings and Settings.has_meta("pt10_lab_return") and bool(Settings.get_meta("pt10_lab_return")):
			back_scene = GameRoute.PT10_LAB_SCENE
			Settings.set_meta("pt10_lab_return", false)
		elif Settings and Settings.has_meta("pt09_lab_return") and bool(Settings.get_meta("pt09_lab_return")):
			back_scene = GameRoute.PT09_LAB_SCENE
			Settings.set_meta("pt09_lab_return", false)
		elif Settings and Settings.has_meta("pt15b_lab_return") and bool(Settings.get_meta("pt15b_lab_return")):
			back_scene = GameRoute.MENU_SCENE
			Settings.set_meta("pt15b_lab_return", false)
		Settings.custom_level = null
		GameRoute.go(get_tree(), back_scene)
		return
	_retry_pending_save()
	if _save_status in ["failed", "unresolved", "stale_conflict"] or (_campaign == CampaignCatalog.COMMERCIAL and _save_status != "saved"):
		_show_save_status()
		return
	if _campaign == CampaignCatalog.COMMERCIAL:
		var cstate := CampaignProgress.completion_state(_store(), _campaign, _chapters, str(_entry.get("id", "")))
		var next_id := str(cstate.get("next_level_id", ""))
		if next_id == "":
			_win_layer.visible = false
			if bool(cstate.get("campaign_complete", false)):
				_title.text = "All available levels complete!" if bool(cstate.get("all_levels_complete", false)) else "Mandatory campaign complete!"
			elif bool(cstate.get("chapter_complete", false)):
				_title.text = "Chapter complete!"
			else:
				_title.text = "Level complete!"
			GameRoute.go(get_tree(), GameRoute.CAMPAIGN_MAP_SCENE)
			return
		_challenge_cfg = {}
		_open_commercial(next_id)
		return
	if _index + 1 < _entries.size():
		# Interstitial opportunity between levels (no-op unless a provider is set).
		if Ads and _campaign == CampaignCatalog.CLASSIC and (_index + 1) % 3 == 0:
			Ads.show_interstitial("level_complete")
		_load_index(_index + 1)
	else:
		_win_layer.visible = false
		_title.text = "All levels complete!"

func _on_menu() -> void:
	if not _confirm_if_unsaved(_leave.bind(GameRoute.MENU_SCENE)):
		_leave(GameRoute.MENU_SCENE)

## Classic: the level select. Chapter 1: its own level list. The prototype has no list (it is not
## in the Classic list): Levels goes to the menu.
func _on_levels() -> void:
	if _custom and Settings and Settings.has_meta("pt11_lab_return") and bool(Settings.get_meta("pt11_lab_return")):
		_leave(GameRoute.PT11_LAB_SCENE)
		return
	if _custom and Settings and Settings.has_meta("pt10_lab_return") and bool(Settings.get_meta("pt10_lab_return")):
		_leave(GameRoute.PT10_LAB_SCENE)
		return
	if _custom and Settings and Settings.has_meta("pt09_lab_return") and bool(Settings.get_meta("pt09_lab_return")):
		_leave(GameRoute.PT09_LAB_SCENE)
		return
	if _custom and Settings and Settings.has_meta("pt15b_lab_return") and bool(Settings.get_meta("pt15b_lab_return")):
		_leave(GameRoute.MENU_SCENE)
		return
	var targets := {
		CampaignCatalog.CLASSIC: GameRoute.LEVELS_SCENE,
		CampaignCatalog.CHAPTER1: GameRoute.CHAPTER1_SCENE,
		CampaignCatalog.COMMERCIAL: GameRoute.CAMPAIGN_MAP_SCENE,
	}
	var target: String = targets.get(_campaign, GameRoute.MENU_SCENE)
	if not _confirm_if_unsaved(_leave.bind(target)):
		_leave(target)

func _leave(path: String) -> void:
	_board.reconcile()
	if not _abandoned_unsaved:
		_retry_pending_save()
	if Settings:
		if Settings.has_meta("pt15b_lab_return") and bool(Settings.get_meta("pt15b_lab_return")):
			Settings.set_meta("pt15b_lab_return", false)
		Settings.custom_level = null
	GameRoute.go(get_tree(), path)

func _spawn_vfx(res_path: String, center_px: Vector2) -> void:
	if _board == null or OS.has_feature("headless") or DisplayServer.get_name().to_lower().contains("headless"):
		return
	if not ResourceLoader.exists(res_path):
		return
	var tex: Texture2D = load(res_path)
	if tex == null:
		return
	var fx := TextureRect.new()
	fx.texture = tex
	fx.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.size = Vector2(96, 96)
	fx.position = center_px - Vector2(48, 48)
	fx.pivot_offset = Vector2(48, 48)
	fx.scale = Vector2(0.55, 0.55)
	fx.modulate = Color(1, 1, 1, 0.92)
	_board.add_child(fx)
	var tw := fx.create_tween()
	tw.set_parallel(true)
	tw.tween_property(fx, "scale", Vector2(1.25, 1.25), 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(fx, "modulate:a", 0.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(fx.queue_free)

func _spawn_confetti() -> void:
	if _win_layer == null or OS.has_feature("headless") or DisplayServer.get_name().to_lower().contains("headless"):
		return
	if not ResourceLoader.exists("res://assets/art08/vfx/confetti.png"):
		return
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/art08/vfx/confetti.png")
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = 36
	p.lifetime = 1.2
	p.position = Vector2(size.x * 0.5, size.y * 0.25)
	p.direction = Vector2(0, -1)
	p.spread = 65.0
	p.initial_velocity_min = 160.0
	p.initial_velocity_max = 320.0
	p.gravity = Vector2(0, 420.0)
	p.scale_amount_min = 0.08
	p.scale_amount_max = 0.16
	p.angular_velocity_min = -180.0
	p.angular_velocity_max = 180.0
	_win_layer.add_child(p)
	p.emitting = true
	get_tree().create_timer(1.5).timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())
