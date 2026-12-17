extends Control
## Player-facing commercial campaign map (R3-03).
## Displays validated chapters & stable-ID level nodes using the Carved Pearl visual system,
## backed by Progress.store_for(CampaignCatalog.COMMERCIAL) and CampaignProgress.

var _catalog_override: Variant = null
var _store: ProgressStore = null
var _chapters: Array = []
var _resume_id := ""
var _level_buttons: Dictionary = {}   # level_id -> Button
var _resume_btn: Button
var _coin_lbl: Label
var _shop_btn: Button
var _status_card: PanelContainer
var _status_label: Label
var _reload_btn: Button
var _scroll: ScrollContainer
var _content_box: VBoxContainer

func _ready() -> void:
	_build_shell()
	refresh()

func refresh() -> void:
	_level_buttons.clear()
	for child in _content_box.get_children():
		_content_box.remove_child(child)
		child.queue_free()
	if not GameRoute.is_commercial_enabled():
		_show_blocked("Campaign is currently unavailable.")
		return
	var comm := CampaignCatalog.build_commercial(_catalog_override)
	if not bool(comm.get("ok", false)):
		_show_blocked("Campaign catalog unavailable.")
		return
	_chapters = comm["chapters"]
	var prog := get_tree().get_root().get_node_or_null("Progress")
	if prog == null:
		_show_blocked("Campaign storage unavailable.")
		return
	_store = prog.store_for(CampaignCatalog.COMMERCIAL)
	if _store == null:
		_show_blocked("Campaign storage unavailable.")
		return
	_update_storage_banner()
	var econ: EconomyStore = prog.economy()
	if _coin_lbl != null:
		_coin_lbl.text = "%dc" % econ.balance if econ != null else "--"
	_resume_id = CampaignProgress.resume_level_id(_store, CampaignCatalog.COMMERCIAL, _chapters)
	var mand_done := CampaignProgress.all_mandatory_completed(_store, CampaignCatalog.COMMERCIAL, _chapters)
	var all_levels_done := CampaignProgress.all_levels_completed(_store, CampaignCatalog.COMMERCIAL, _chapters)
	if _resume_btn != null:
		_resume_btn.disabled = _resume_id == ""
		_resume_btn.text = "Replay" if all_levels_done else "Resume"
	if mand_done:
		_add_completion_banner(all_levels_done)
	for ch_idx in _chapters.size():
		_add_chapter_card(_chapters[ch_idx], ch_idx)

func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	TD35Theme.make_workshop_bg(self)
	var safe := SafeArea.new()
	add_child(safe)
	var root_col := UIKit.column(safe)
	root_col.add_theme_constant_override("separation", 12)

	# Header bar: Back | Campaign | Coins | Shop | Resume
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	var back_btn := UIKit.button("Back", _on_back)
	TD35Theme.style_warm_button(back_btn, "secondary")
	back_btn.custom_minimum_size = Vector2(76, 46)
	back_btn.add_theme_font_size_override("font_size", 15)
	bar.add_child(back_btn)
	var title := UIKit.wrapping_label("Campaign", 20, TD35Theme.PARCHMENT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	var coin_row := HBoxContainer.new()
	coin_row.add_theme_constant_override("separation", 4)
	coin_row.add_child(TD35Theme.make_art_rect("res://assets/art08/ui/currency/coin_single.png", Vector2(20, 20)))
	_coin_lbl = UIKit.wrapping_label("", 15, TD35Theme.GOLD)
	_coin_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	coin_row.add_child(_coin_lbl)
	bar.add_child(coin_row)
	_shop_btn = UIKit.button("Shop", func() -> void:
		LocalShopModal.open(self, func() -> void:
			var prog := get_tree().get_root().get_node_or_null("Progress")
			var econ: EconomyStore = prog.economy() if prog != null else null
			if _coin_lbl != null and econ != null:
				_coin_lbl.text = "%dc" % econ.balance))
	TD35Theme.style_warm_button(_shop_btn, "gold")
	_shop_btn.custom_minimum_size = Vector2(68, 46)
	_shop_btn.add_theme_font_size_override("font_size", 15)
	bar.add_child(_shop_btn)
	_resume_btn = UIKit.button("Resume", _on_resume)
	TD35Theme.style_warm_button(_resume_btn, "primary")
	_resume_btn.custom_minimum_size = Vector2(88, 46)
	_resume_btn.add_theme_font_size_override("font_size", 15)
	bar.add_child(_resume_btn)
	root_col.add_child(bar)

	# Storage status / recovery banner (shown on read_only, warnings, or blocked store)
	_status_card = PanelContainer.new()
	_status_card.add_theme_stylebox_override("panel", TD35Theme.card_box())
	_status_card.visible = false
	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 8)
	_status_label = UIKit.wrapping_label("", 14, TD35Theme.NAVY)
	_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(_status_label)
	_reload_btn = UIKit.button("Reload", _on_reload_storage)
	TD35Theme.style_compact(_reload_btn)
	status_row.add_child(_reload_btn)
	_status_card.add_child(status_row)
	root_col.add_child(_status_card)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 14)
	_scroll.add_child(_content_box)
	root_col.add_child(_scroll)

func _show_blocked(msg: String) -> void:
	_chapters = []
	_resume_id = ""
	if _resume_btn != null:
		_resume_btn.disabled = true
	_status_label.text = msg
	_reload_btn.visible = true
	_status_card.visible = true

func _update_storage_banner() -> void:
	if _store == null:
		return
	if _store.read_only:
		_status_label.text = "Progress is read-only (newer save version or storage lock). Reload to check storage."
		_reload_btn.visible = true
		_status_card.visible = true
	elif not _store.warnings.is_empty():
		_status_label.text = str(_store.warnings[_store.warnings.size() - 1])
		_reload_btn.visible = true
		_status_card.visible = true
	else:
		_status_card.visible = false

func _add_completion_banner(all_levels_done: bool) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", TD35Theme.card_box())
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	if all_levels_done:
		box.add_child(UIKit.wrapping_label("All Available Levels Complete!", 18, TD35Theme.NAVY))
		box.add_child(UIKit.wrapping_label("Replay any level below to improve your stars.", 14, TD35Theme.FRAME))
	else:
		box.add_child(UIKit.wrapping_label("Mandatory Campaign Complete!", 18, TD35Theme.NAVY))
		box.add_child(UIKit.wrapping_label("Optional levels remain available below.", 14, TD35Theme.FRAME))
	card.add_child(box)
	_content_box.add_child(card)

func _add_chapter_card(ch: Dictionary, ch_idx: int) -> void:
	var ch_id := str(ch.get("id", ""))
	var ch_unlocked := CampaignProgress.is_chapter_unlocked(_store, CampaignCatalog.COMMERCIAL, _chapters, ch_id)
	var levels: Array = ch.get("levels", [])
	var mand_total := 0
	var mand_done := 0
	var stars_earned := 0
	var stars_total := levels.size() * 3
	for lv in levels:
		var d: Dictionary = lv
		var lid := str(d.get("id", ""))
		var st := _store.stars(CampaignCatalog.COMMERCIAL, lid)
		stars_earned += st
		if bool(d.get("mandatory", true)):
			mand_total += 1
			if st >= 1:
				mand_done += 1

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", TD35Theme.parchment_card(22))
	var world_arts := [
		"res://assets/art08/worlds/world1_workshop.png",
		"res://assets/art08/worlds/world2_harbor.png",
		"res://assets/art08/worlds/world3_observatory.png",
	]
	var bg_tex := TD35Theme.make_art_rect(world_arts[mini(ch_idx, world_arts.size() - 1)])
	bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_tex.modulate = Color(1, 1, 1, 0.92 if ch_unlocked else 0.55)
	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.14, 0.08, 0.04, 0.36 if ch_unlocked else 0.58)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)

	# Chapter header
	var hdr_panel := PanelContainer.new()
	hdr_panel.add_theme_stylebox_override("panel", TD35Theme.round_box(Color(0.18, 0.10, 0.05, 0.84), 14))
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	var world_titles := ["World 1 — Sunlit Workshop", "World 2 — Coastal Harbor", "World 3 — Twilight Observatory"]
	var ch_title := UIKit.wrapping_label(world_titles[ch_idx] if ch_idx < world_titles.size() else str(ch.get("title", ch_id)), 18, TD35Theme.PARCHMENT)
	ch_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ch_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(ch_title)
	var badge_text := "%d/%d  ★ %d/%d" % [mand_done, mand_total, stars_earned, stars_total] if ch_unlocked else "Locked"
	var badge := Label.new()
	badge.text = badge_text
	badge.add_theme_font_size_override("font_size", 14)
	badge.add_theme_color_override("font_color", TD35Theme.GOLD if ch_unlocked else Color(0.85, 0.80, 0.75))
	hdr.add_child(badge)
	hdr_panel.add_child(hdr)
	vbox.add_child(hdr_panel)

	# Winding 2-column compact level node grid over the world diorama
	var node_grid := VBoxContainer.new()
	node_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node_grid.add_theme_constant_override("separation", 10)
	var global_offset := 0
	for prev_i in ch_idx:
		global_offset += (_chapters[prev_i].get("levels", []) as Array).size()

	var row_idx := 0
	var idx := 0
	while idx < levels.size():
		if row_idx > 0:
			var vconn_row := HBoxContainer.new()
			vconn_row.alignment = BoxContainer.ALIGNMENT_CENTER
			var vconn := ColorRect.new()
			vconn.custom_minimum_size = Vector2(4, 10)
			vconn.color = TD35Theme.GOLD if ch_unlocked else Color(0.65, 0.62, 0.56, 0.55)
			vconn_row.add_child(vconn)
			node_grid.add_child(vconn_row)

		var pair_row := HBoxContainer.new()
		pair_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pair_row.alignment = BoxContainer.ALIGNMENT_CENTER
		pair_row.add_theme_constant_override("separation", 14)

		var pair_indices: Array[int] = [idx]
		if idx + 1 < levels.size():
			pair_indices.append(idx + 1)
		if row_idx % 2 == 1 and pair_indices.size() == 2:
			pair_indices = [idx + 1, idx]

		for p_pos in pair_indices.size():
			if p_pos > 0:
				var hconn := ColorRect.new()
				hconn.custom_minimum_size = Vector2(22, 4)
				hconn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				hconn.color = TD35Theme.GOLD if ch_unlocked else Color(0.65, 0.62, 0.56, 0.55)
				pair_row.add_child(hconn)

			var i: int = pair_indices[p_pos]
			var lv: Dictionary = levels[i]
			var lid := str(lv.get("id", ""))
			var playable := CampaignProgress.is_level_playable(_store, CampaignCatalog.COMMERCIAL, _chapters, lid)
			var completed := CampaignProgress.is_level_completed(_store, CampaignCatalog.COMMERCIAL, lid)
			var stars := _store.stars(CampaignCatalog.COMMERCIAL, lid)
			var is_resume := (lid == _resume_id and not completed)
			var disp_num := global_offset + i + 1

			var node_col := VBoxContainer.new()
			node_col.alignment = BoxContainer.ALIGNMENT_CENTER
			node_col.add_theme_constant_override("separation", 3)

			var btn := UIKit.button("%d" % disp_num, _on_level_pressed.bind(lid))
			btn.custom_minimum_size = Vector2(66, 56)
			btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			TD35Theme.style_warm_button(btn, "primary" if is_resume else ("gold" if completed else "secondary"))
			btn.add_theme_font_size_override("font_size", 20)
			if not playable:
				var lock_tex: Texture2D = load("res://assets/art08/ui/icons/lock.png") if ResourceLoader.exists("res://assets/art08/ui/icons/lock.png") else null
				if lock_tex != null:
					btn.icon = lock_tex
					btn.expand_icon = true
			btn.disabled = not playable
			_level_buttons[lid] = btn
			node_col.add_child(btn)

			var sub_row := HBoxContainer.new()
			sub_row.alignment = BoxContainer.ALIGNMENT_CENTER
			sub_row.add_theme_constant_override("separation", 2)
			if completed:
				for s_i in 3:
					var spath := "res://assets/art08/ui/stars/star_earned.png" if s_i < stars else "res://assets/art08/ui/stars/star_unearned.png"
					sub_row.add_child(TD35Theme.make_art_rect(spath, Vector2(14, 14)))
			else:
				var st_lbl := Label.new()
				st_lbl.text = "Next" if is_resume else ("Ready" if playable else "Locked")
				st_lbl.add_theme_font_size_override("font_size", 11)
				st_lbl.add_theme_color_override("font_color", TD35Theme.PARCHMENT)
				sub_row.add_child(st_lbl)
			node_col.add_child(sub_row)
			pair_row.add_child(node_col)

		node_grid.add_child(pair_row)
		idx += 2
		row_idx += 1

	vbox.add_child(node_grid)

	var inner_margin := MarginContainer.new()
	inner_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner_margin.add_theme_constant_override("margin_left", 6)
	inner_margin.add_theme_constant_override("margin_right", 6)
	inner_margin.add_theme_constant_override("margin_top", 6)
	inner_margin.add_theme_constant_override("margin_bottom", 6)
	inner_margin.add_child(vbox)

	var bg_wrap := MarginContainer.new()
	bg_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bg_wrap.add_child(bg_tex)
	bg_wrap.add_child(scrim)
	bg_wrap.add_child(inner_margin)
	card.add_child(bg_wrap)
	_content_box.add_child(card)

func _add_world_preview_card(title_text: String, art_path: String, subtitle_text: String) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", TD35Theme.card_box())
	var wrap := MarginContainer.new()
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bg := TD35Theme.make_svg(art_path, Vector2(0, 110))
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(1, 1, 1, 0.55)
	wrap.add_child(bg)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var hdr := HBoxContainer.new()
	hdr.add_child(TD35Theme.make_svg("res://assets/design/pt02/lock_badge.svg", Vector2(24, 24)))
	var t := UIKit.wrapping_label(title_text, 16, TD35Theme.NAVY)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(t)
	box.add_child(hdr)
	box.add_child(UIKit.wrapping_label(subtitle_text, 13, TD35Theme.FRAME))
	wrap.add_child(box)
	card.add_child(wrap)
	_content_box.add_child(card)

static func _star_glyphs(n: int) -> String:
	var s := ""
	for i in 3:
		s += "★" if i < n else "☆"
	return s

func _on_level_pressed(lid: String) -> void:
	if not GameRoute.is_commercial_enabled() or _store == null:
		return
	if not CampaignProgress.is_level_playable(_store, CampaignCatalog.COMMERCIAL, _chapters, lid):
		return
	if Settings:
		Settings.custom_level = null
	if not GameLaunch.commercial(lid):
		return
	var err := GameRoute.go(get_tree(), GameRoute.V2_SCENE)
	if err != OK:
		GameLaunch.clear()

func _on_resume() -> void:
	if _resume_id != "":
		_on_level_pressed(_resume_id)

func _on_reload_storage() -> void:
	var prog := get_tree().get_root().get_node_or_null("Progress")
	if prog != null:
		prog.reload_commercial_store()
	refresh()

func _on_back() -> void:
	GameLaunch.clear()
	GameRoute.go(get_tree(), GameRoute.MENU_SCENE)
