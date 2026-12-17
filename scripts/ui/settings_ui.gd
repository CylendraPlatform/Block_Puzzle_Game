extends Control
## Settings screen: toggle SFX, Music, Haptics (persisted via Settings autoload).

var _shop_button: Button

func _ready() -> void:
	_build()

func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	TD35Theme.make_workshop_bg(self)
	if ResourceLoader.exists("res://assets/art08/backgrounds/workshop_frame_rgba.png"):
		var fr := TextureRect.new()
		fr.texture = load("res://assets/art08/backgrounds/workshop_frame_rgba.png")
		UIKit.fill(fr)
		fr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(fr)
	var s := BSDesign.ui_scale(self)
	var safe := SafeArea.new()
	add_child(safe)
	var root := UIKit.column(safe)
	root.add_theme_constant_override("separation", BSDesign.px(12.0, s))

	var logo := TD35Theme.make_art_rect("res://assets/art08/brand/blockscapes_logo.png", Vector2(240.0 * s, 70.0 * s))
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root.add_child(logo)

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(center)

	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", -BSDesign.px(14.0, s))
	center.add_child(stack)

	var hdr := BSDesign.make_title_panel("Settings", "Saved on this device", false, s)
	var hdr_p: PanelContainer = hdr["panel"]
	hdr_p.z_index = 2
	hdr_p.custom_minimum_size = Vector2(210.0 * s, 56.0 * s)
	stack.add_child(hdr_p)

	var outer := PanelContainer.new()
	outer.add_theme_stylebox_override("panel", BSDesign.box(BSDesign.WOOD_700, BSDesign.px(24.0, s), BSDesign.GOLD_500, BSDesign.px(4.0, s), BSDesign.px(4.0, s), BSDesign.px(12.0, s), BSDesign.px(20.0, s)))
	var inner := PanelContainer.new()
	inner.add_theme_stylebox_override("panel", BSDesign.box(BSDesign.PARCHMENT, BSDesign.px(16.0, s), BSDesign.BRASS_700, BSDesign.px(2.0, s), 0, BSDesign.px(16.0, s), BSDesign.px(18.0, s)))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", BSDesign.px(12.0, s))
	inner.add_child(box)
	outer.add_child(inner)
	stack.add_child(outer)
	center.resized.connect(func() -> void:
		outer.custom_minimum_size.x = minf(328.0 * s, maxf(200.0, center.size.x - 16.0 * s)))

	box.add_child(_toggle("Sound Effects", Settings.sfx, func(v): Settings.set_sfx(v), "sound_on", s))
	if DevAccess.enabled():
		box.add_child(_toggle("Music", Settings.music, func(v): Settings.set_music(v), "music", s))
	box.add_child(_toggle("Haptics", Settings.haptics, func(v): Settings.set_haptics(v), "haptics_on", s))
	if DevAccess.enabled():
		box.add_child(_toggle("Share Analytics", not Settings.analytics_opt_out, func(v): Settings.set_analytics_opt_out(not v), "", s))
	# SEC-IAP-001: no purchase UI in player builds. Debug builds get a labelled simulation.
	if DevAccess.enabled() and IAP and IAP.simulation_allowed():
		box.add_child(_shop_row())
	# GP-1: the board theme only affects the dev prototype route so far, so the row is dev-only.
	if DevAccess.enabled():
		box.add_child(_appearance_row())

	var back := UIKit.button("Back", _on_back)
	BSDesign.style_secondary_btn(back, 16, s)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.custom_minimum_size = Vector2(160.0 * s, 50.0 * s)
	if ResourceLoader.exists("res://assets/art08/ui/icons/back.png"):
		back.icon = load("res://assets/art08/ui/icons/back.png")
		back.expand_icon = true
	root.add_child(back)

## Appearance picker: Carved Pearl, and Midnight Glass greyed out until its skin ships.
func _appearance_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var l := Label.new()
	l.text = "Appearance"
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(0, UIKit.touch_size(UIKit.TOUCH_H))
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", TD35Theme.INK_DARK)
	row.add_child(l)
	var pick := OptionButton.new()
	pick.custom_minimum_size = Vector2(200, UIKit.touch_size(UIKit.TOUCH_H))
	for i in ThemeRegistry.IDS.size():
		var id: String = ThemeRegistry.IDS[i]
		var t := ThemeRegistry.tokens(id)
		pick.add_item(t.display_name if t.available else "%s (coming later)" % t.display_name, i)
		pick.set_item_disabled(i, not t.available)
	pick.select(maxi(0, ThemeRegistry.IDS.find(ThemeRegistry.resolve_id(Settings.appearance))))
	pick.item_selected.connect(func(index: int) -> void:
		if Audio: Audio.sfx("tap")
		Settings.set_appearance(str(ThemeRegistry.IDS[index])))
	row.add_child(pick)
	return row

func _shop_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var l := Label.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", TD35Theme.INK_DARK)
	l.custom_minimum_size = Vector2(0, UIKit.touch_size(UIKit.TOUCH_H))
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.text = "Remove Ads (dev simulation, no charge)"
	row.add_child(l)
	_shop_button = UIKit.button("", func() -> void: IAP.purchase("remove_ads"))
	_shop_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_shop_button.custom_minimum_size = Vector2(160, UIKit.touch_size(UIKit.TOUCH_H))
	# Owned is shown only from the service's state after a reported result, never on press.
	IAP.purchase_result.connect(_on_purchase_result)
	_refresh_shop_button()
	row.add_child(_shop_button)
	return row

func _on_purchase_result(_product_id: String, _success: bool) -> void:
	_refresh_shop_button()

func _refresh_shop_button() -> void:
	if _shop_button == null:
		return
	var owned: bool = IAP.has_entitlement("remove_ads")
	# R1-F02: a grant whose save was not confirmed is never shown as owned; pressing retries it.
	var unsaved: bool = owned and IAP.unconfirmed_grant("remove_ads")
	_shop_button.text = "Not saved: retry" if unsaved else ("Test-owned" if owned else "Simulate")
	_shop_button.disabled = owned and not unsaved

func _toggle(label: String, value: bool, cb: Callable, icon_name := "", s: float = 1.0) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", BSDesign.box(Color(0.99, 0.96, 0.89, 1.0), BSDesign.px(14.0, s), Color("#D8C39A"), BSDesign.px(1.5, s), 0, BSDesign.px(12.0, s), BSDesign.px(10.0, s)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", BSDesign.px(10.0, s))
	if icon_name != "":
		row.add_child(TD35Theme.make_icon(icon_name, Vector2(30.0 * s, 30.0 * s)))
	var l := Label.new()
	l.text = label
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(40.0 * s, UIKit.touch_size(BSDesign.px(48.0, s)))
	BSDesign.apply_label(l, BSDesign.px(16.0, s), 700, BSDesign.TEXT_ON_LIGHT, false)
	row.add_child(l)
	var cb_btn := Button.new()
	cb_btn.toggle_mode = true
	cb_btn.button_pressed = value
	cb_btn.flat = true
	cb_btn.expand_icon = true
	cb_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cb_btn.custom_minimum_size = Vector2(58.0 * s, UIKit.touch_size(BSDesign.px(48.0, s)))
	cb_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cb_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	for sb_name in ["normal", "hover", "pressed", "focus"]:
		cb_btn.add_theme_stylebox_override(sb_name, StyleBoxEmpty.new())
	var sync_tex := func(on: bool) -> void:
		var p := "res://assets/art08/ui/controls/toggle_on.png" if on else "res://assets/art08/ui/controls/toggle_off.png"
		if ResourceLoader.exists(p):
			cb_btn.icon = load(p)
	sync_tex.call(value)
	cb_btn.toggled.connect(func(on: bool) -> void:
		sync_tex.call(on)
		if Audio:
			Audio.sfx("tap")
		cb.call(on))
	row.add_child(cb_btn)
	card.add_child(row)
	return card

func _on_back() -> void:
	if Audio: Audio.sfx("tap")
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
