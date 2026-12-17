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
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	safe.add_child(center)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	var dev_on := DevAccess.enabled()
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
	var coin_badge: Label = null
	if GameRoute.is_commercial_enabled():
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
	var play := UIKit.button("Play", _on_play)
	TD35Theme.style_warm_button(play, "primary" if not GameRoute.is_commercial_enabled() else "secondary")
	column.add_child(play)
	var levels := UIKit.button("Levels", _on_levels)
	TD35Theme.style_warm_button(levels, "secondary")
	column.add_child(levels)
	if bool(ProjectSettings.get_setting("gameplay/alpha30_preview_enabled", false)):
		column.add_child(_dev_row([
			["A: Teach (a03)", func() -> void: _launch_alpha30(2)],
			["B: Interm (a14)", func() -> void: _launch_alpha30(13)],
		]))
		column.add_child(_dev_row([
			["C: Adv (a22)", func() -> void: _launch_alpha30(21)],
			["Finale (a30)", func() -> void: _launch_alpha30(29)],
		]))
	if bool(ProjectSettings.get_setting("gameplay/depth_pilot_enabled", false)):
		column.add_child(_dev_row([
			["Depth A (6x6)", func() -> void: _launch_depth(0)],
			["Depth B (7x7)", func() -> void: _launch_depth(1)],
			["Depth C (7x7)", func() -> void: _launch_depth(2)],
		]))
	if DevAccess.enabled():
		# Dev tools two to a row so the stack stays inside the safe area on 360x800.
		column.add_child(_dev_row([["Editor", _on_editor], ["v2 Pilot", _on_pilot]]))
		column.add_child(_dev_row([["TD-3.6 QA", _on_td36], ["Advanced QA", _on_advanced]]))
		column.add_child(_dev_row([["Gate Prototype", _on_gate_proto], ["Chapter 1", _on_chapter1]]))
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
