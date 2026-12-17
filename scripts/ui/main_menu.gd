extends Control
## Main menu: Play (resume at saved progress), Levels, Settings.
## The level editor is a development tool and is not shown on player builds.

func _ready() -> void:
	if Audio:
		Audio._apply_music()
	_build()

func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	TD35Theme.make_workshop_bg(self)
	var frame_path := TD35Theme.ART08_BG + "workshop_frame_rgba.png"
	if ResourceLoader.exists(frame_path):
		var frame_rect := TextureRect.new()
		frame_rect.texture = load(frame_path)
		frame_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		frame_rect.modulate = Color(1, 1, 1, 0.50)
		frame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(frame_rect)
	var safe := SafeArea.new()
	add_child(safe)
	var dev_on := DevAccess.enabled()
	var commercial_on := GameRoute.is_commercial_enabled()
	var coin_badge: Label = null

	if commercial_on and not dev_on:
		var root_col := UIKit.column(safe)
		root_col.add_theme_constant_override("separation", 10)

		# Compact top bar: Wallet pill (left) + Settings icon button (right)
		var top_bar := HBoxContainer.new()
		top_bar.add_theme_constant_override("separation", 8)
		var econ := Progress.economy() if Progress != null else null
		var coin_pill := PanelContainer.new()
		coin_pill.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		coin_pill.add_theme_stylebox_override("panel", TD35Theme.round_box(Color(0.24, 0.14, 0.08, 0.90), 18))
		var coin_row := HBoxContainer.new()
		coin_row.alignment = BoxContainer.ALIGNMENT_CENTER
		coin_row.add_theme_constant_override("separation", 6)
		coin_row.add_child(TD35Theme.make_art_rect("res://assets/art08/ui/currency/coin_single.png", Vector2(22, 22)))
		coin_badge = UIKit.wrapping_label("Coins: %d" % (econ.balance if econ != null else 0), 16, TD35Theme.GOLD)
		coin_badge.autowrap_mode = TextServer.AUTOWRAP_OFF
		coin_badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		coin_row.add_child(coin_badge)
		coin_pill.add_child(coin_row)
		top_bar.add_child(coin_pill)

		var spacer_top := Control.new()
		spacer_top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_bar.add_child(spacer_top)

		var settings_top := UIKit.button("", _on_settings)
		TD35Theme.style_warm_button(settings_top, "secondary")
		settings_top.custom_minimum_size = Vector2(48, 48)
		settings_top.size_flags_horizontal = Control.SIZE_SHRINK_END
		settings_top.tooltip_text = "Settings"
		var set_tex: Texture2D = load("res://assets/art08/ui/icons/settings.png") if ResourceLoader.exists("res://assets/art08/ui/icons/settings.png") else null
		if set_tex != null:
			settings_top.icon = set_tex
			settings_top.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			settings_top.expand_icon = true
		else:
			settings_top.text = "Settings"
			settings_top.custom_minimum_size = Vector2(88, 48)
		top_bar.add_child(settings_top)
		root_col.add_child(top_bar)

		# Center hero: Logo + BLOKI + current level pill
		var center := CenterContainer.new()
		center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center.size_flags_vertical = Control.SIZE_EXPAND_FILL
		root_col.add_child(center)

		var hero_col := VBoxContainer.new()
		hero_col.alignment = BoxContainer.ALIGNMENT_CENTER
		hero_col.add_theme_constant_override("separation", 12)
		hero_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center.add_child(hero_col)
		center.resized.connect(func() -> void:
			hero_col.custom_minimum_size.x = minf(340.0, maxf(0.0, center.size.x)))

		var logo := TD35Theme.make_art_rect("res://assets/art08/brand/blockscapes_logo.png", Vector2(0, 108))
		logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hero_col.add_child(logo)

		var hero_wrap := Control.new()
		hero_wrap.custom_minimum_size = Vector2(0, 164)
		hero_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bloki := TD35Theme.make_art_rect("res://assets/art08/brand/bloki_hero.png", Vector2(148, 160))
		bloki.set_anchors_preset(Control.PRESET_CENTER)
		bloki.offset_left = -74
		bloki.offset_right = 74
		bloki.offset_top = -80
		bloki.offset_bottom = 80
		hero_wrap.add_child(bloki)
		hero_col.add_child(hero_wrap)
		var tw := create_tween().set_loops()
		tw.tween_property(bloki, "position:y", bloki.position.y - 5.0, 1.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(bloki, "position:y", bloki.position.y + 5.0, 1.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

		var resume_info := _commercial_resume_info()
		var play_label := "Play Level 1" if str(resume_info.get("id", "a01")) == "a01" and int(resume_info.get("completed", 0)) == 0 else ("Continue — Level %d" % int(resume_info.get("num", 1)))
		var sub_pill := PanelContainer.new()
		sub_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sub_pill.add_theme_stylebox_override("panel", TD35Theme.round_box(Color(0.18, 0.10, 0.05, 0.85), 14))
		var sub_lbl := UIKit.wrapping_label(str(resume_info.get("subtitle", "World 1 — Sunlit Workshop")), 14, TD35Theme.PARCHMENT)
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		sub_pill.add_child(sub_lbl)
		hero_col.add_child(sub_pill)

		var play_btn := UIKit.button(play_label, _on_play_commercial)
		TD35Theme.style_warm_button(play_btn, "primary")
		play_btn.custom_minimum_size = Vector2(0, UIKit.touch_size(64))
		play_btn.add_theme_font_size_override("font_size", 22)
		hero_col.add_child(play_btn)

		# Bottom navigation: Campaign + Shop
		var nav_row := HBoxContainer.new()
		nav_row.add_theme_constant_override("separation", 12)
		var campaign_btn := UIKit.button("Campaign", _on_campaign)
		TD35Theme.style_warm_button(campaign_btn, "secondary")
		campaign_btn.custom_minimum_size = Vector2(0, UIKit.touch_size(54))
		var star_tex: Texture2D = load("res://assets/art08/ui/stars/star_earned.png") if ResourceLoader.exists("res://assets/art08/ui/stars/star_earned.png") else null
		if star_tex != null:
			campaign_btn.icon = star_tex
			campaign_btn.expand_icon = true
		nav_row.add_child(campaign_btn)

		var shop_btn := UIKit.button("Shop", func() -> void:
			LocalShopModal.open(self, func() -> void:
				var e := Progress.economy() if Progress != null else null
				if coin_badge != null and e != null:
					coin_badge.text = "Coins: %d" % e.balance))
		TD35Theme.style_warm_button(shop_btn, "gold")
		shop_btn.custom_minimum_size = Vector2(0, UIKit.touch_size(54))
		var coin_tex: Texture2D = load("res://assets/art08/ui/currency/coin_stack.png") if ResourceLoader.exists("res://assets/art08/ui/currency/coin_stack.png") else null
		if coin_tex != null:
			shop_btn.icon = coin_tex
			shop_btn.expand_icon = true
		nav_row.add_child(shop_btn)
		root_col.add_child(nav_row)
		return

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	safe.add_child(center)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 8 if dev_on else 10)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.add_child(column)
	center.resized.connect(func() -> void:
		column.custom_minimum_size.x = minf(420.0, maxf(0.0, center.size.x)))

	var logo := TD35Theme.make_art_rect("res://assets/art08/brand/blockscapes_logo.png", Vector2(0, 88 if dev_on else 100))
	logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(logo)

	if not dev_on:
		var hero_wrap := Control.new()
		hero_wrap.custom_minimum_size = Vector2(0, 128)
		hero_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bloki := TD35Theme.make_art_rect("res://assets/art08/brand/bloki_hero.png", Vector2(110, 124))
		bloki.set_anchors_preset(Control.PRESET_CENTER)
		bloki.offset_left = -55
		bloki.offset_right = 55
		bloki.offset_top = -62
		bloki.offset_bottom = 62
		hero_wrap.add_child(bloki)
		column.add_child(hero_wrap)
		var tw := create_tween().set_loops()
		tw.tween_property(bloki, "position:y", bloki.position.y - 4.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(bloki, "position:y", bloki.position.y + 4.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	var lvl: int = clampi(_unlocked() + 1, 1, 100)
	if commercial_on:
		var econ := Progress.economy() if Progress != null else null
		var coin_pill := PanelContainer.new()
		coin_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		coin_pill.add_theme_stylebox_override("panel", TD35Theme.round_box(Color(0.24, 0.14, 0.08, 0.88), 16))
		var coin_row := HBoxContainer.new()
		coin_row.alignment = BoxContainer.ALIGNMENT_CENTER
		coin_row.add_theme_constant_override("separation", 6)
		coin_row.add_child(TD35Theme.make_art_rect("res://assets/art08/ui/currency/coin_single.png", Vector2(22, 22)))
		coin_badge = UIKit.wrapping_label("Coins: %d" % (econ.balance if econ != null else 0), 16, TD35Theme.GOLD)
		coin_badge.autowrap_mode = TextServer.AUTOWRAP_OFF
		coin_badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		coin_row.add_child(coin_badge)
		coin_pill.add_child(coin_row)
		column.add_child(coin_pill)

		var campaign_btn := UIKit.button("Campaign", _on_campaign)
		TD35Theme.style_warm_button(campaign_btn, "primary")
		column.add_child(campaign_btn)
		var shop_btn := UIKit.button("Shop", func() -> void:
			LocalShopModal.open(self, func() -> void:
				var e := Progress.economy() if Progress != null else null
				if coin_badge != null and e != null:
					coin_badge.text = "Coins: %d" % e.balance))
		TD35Theme.style_warm_button(shop_btn, "gold")
		column.add_child(shop_btn)
	else:
		column.add_child(UIKit.wrapping_label("Classic Level %d" % lvl, 18, TD35Theme.PARCHMENT))
	var play := UIKit.button("Play", _on_play_commercial if commercial_on else _on_play)
	TD35Theme.style_warm_button(play, "primary" if not commercial_on else "secondary")
	column.add_child(play)
	if not commercial_on:
		var levels := UIKit.button("Levels", _on_levels)
		TD35Theme.style_warm_button(levels, "secondary")
		column.add_child(levels)
	if dev_on:
		# Dev tools two to a row so the stack stays inside the safe area on 360x800.
		column.add_child(_dev_row([["Editor", _on_editor], ["v2 Pilot", _on_pilot]]))
		column.add_child(_dev_row([["TD-3.6 QA", _on_td36], ["Advanced QA", _on_advanced]]))
		column.add_child(_dev_row([["Gate Prototype", _on_gate_proto], ["Chapter 1", _on_chapter1]]))
		column.add_child(_dev_row([["Alpha30 a03", func() -> void: _launch_alpha30(2)], ["Depth C", func() -> void: _launch_depth(2)]]))
	var settings := UIKit.button("Settings", _on_settings)
	TD35Theme.style_warm_button(settings, "secondary")
	column.add_child(settings)

func _dev_row(entries: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	for entry in entries:
		var b := UIKit.button(str(entry[0]), entry[1])
		TD35Theme.style_button(b, false)
		b.add_theme_font_size_override("font_size", 15)
		b.clip_text = true
		row.add_child(b)
	return row

## Classic progress from the route the engine flag selects (legacy: progress.save via Catalog,
## already resynchronised by the Progress autoload at startup; v2: ProgressStore).
static func _unlocked() -> int:
	if GameRoute.uses_v2():
		return Progress.get_store().unlocked(CampaignCatalog.CLASSIC)
	return Catalog.load_unlocked()

func _on_campaign() -> void:
	if not GameRoute.is_commercial_enabled():
		return
	GameLaunch.clear()
	if Settings:
		Settings.custom_level = null
	GameRoute.go(get_tree(), GameRoute.CAMPAIGN_MAP_SCENE)

func _launch_alpha30(idx: int) -> void:
	if Settings:
		Settings.custom_level = null
	if GameLaunch.alpha30_preview(idx):
		GameRoute.go(get_tree(), GameRoute.V2_SCENE)

func _launch_depth(idx: int) -> void:
	if Settings:
		Settings.custom_level = null
	if GameLaunch.depth_pilot(idx):
		GameRoute.go(get_tree(), GameRoute.V2_SCENE)

func _commercial_resume_info() -> Dictionary:
	var comm := CampaignCatalog.build_commercial()
	if not bool(comm.get("ok", false)) or Progress == null:
		return {"id": "a01", "num": 1, "completed": 0, "subtitle": "World 1 — Sunlit Workshop"}
	var store := Progress.store_for(CampaignCatalog.COMMERCIAL)
	var chapters: Array = comm.get("chapters", [])
	var rid := CampaignProgress.resume_level_id(store, CampaignCatalog.COMMERCIAL, chapters) if store != null else "a01"
	if rid == "":
		rid = "a01"
	var num := 1
	var subtitle := "World 1 — Sunlit Workshop"
	var completed := 0
	var levels: Array = comm.get("levels", [])
	for i in levels.size():
		var lv: Dictionary = levels[i]
		if store != null and CampaignProgress.is_level_completed(store, CampaignCatalog.COMMERCIAL, str(lv.get("id", ""))):
			completed += 1
		if str(lv.get("id", "")) == rid:
			num = i + 1
			subtitle = str(lv.get("title", subtitle))
	return {"id": rid, "num": num, "completed": completed, "subtitle": subtitle}

func _on_play_commercial() -> void:
	if not GameRoute.is_commercial_enabled():
		return
	if Settings:
		Settings.custom_level = null
	var info := _commercial_resume_info()
	if GameLaunch.commercial(str(info.get("id", "a01"))):
		GameRoute.go(get_tree(), GameRoute.V2_SCENE)

func _on_play() -> void:
	Settings.selected_level = -1   # resume at saved progress
	Settings.custom_level = null
	GameLaunch.take()   # Play is always Classic, whatever an earlier route left behind
	GameRoute.go(get_tree(), GameRoute.game_scene())

func _on_levels() -> void:
	GameLaunch.take()
	GameRoute.go(get_tree(), GameRoute.LEVELS_SCENE)

func _on_editor() -> void:
	get_tree().change_scene_to_file("res://scenes/Editor.tscn")

func _on_pilot() -> void:
	get_tree().change_scene_to_file("res://scenes/Pilot.tscn")

func _on_td36() -> void:
	get_tree().change_scene_to_file("res://scenes/Td36Qa.tscn")

func _on_advanced() -> void:
	if Settings:
		Settings.custom_level = null
	if GameLaunch.advanced_qa(0):
		GameRoute.go(get_tree(), GameRoute.V2_SCENE)

## GP-1 prototype levels A, B and C on the shared GameScreen, with their own progress store.
## Independent of the engine flag; Classic keeps opening the way the flag says.
func _on_gate_proto() -> void:
	Settings.custom_level = null
	GameLaunch.gate_proto()
	GameRoute.go(get_tree(), GameRoute.V2_SCENE)

## Chapter 1 levels 01-05 (dev only): the Chapter 1 list, isolated store, Carved Pearl board.
func _on_chapter1() -> void:
	Settings.custom_level = null
	GameLaunch.take()
	GameRoute.go(get_tree(), GameRoute.CHAPTER1_SCENE)

func _on_settings() -> void:
	get_tree().change_scene_to_file("res://scenes/SettingsScreen.tscn")
