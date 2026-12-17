class_name BSDesign
extends RefCounted
## Production Design System (PT-05D-A / DESIGN_TOKENS.json).
## Implements Nunito typography, exact brand gradients, gold borders, brass-riveted
## title panels, HUD pills, circular icon buttons, and modal shells.

const GREEN_500 := Color("#3DBE29")
const GREEN_700 := Color("#1F8A17")
const GREEN_300 := Color("#8BE35A")
const NAVY_900 := Color("#0E1E4A")
const NAVY_700 := Color("#1B3478")
const NAVY_500 := Color("#2E52B0")
const GOLD_500 := Color("#F5B82E")
const GOLD_300 := Color("#FFE08A")
const BRASS_700 := Color("#A8691C")
const WOOD_700 := Color("#6B3A1E")
const WOOD_500 := Color("#9A5A2C")
const WOOD_300 := Color("#D49A5E")
const PARCHMENT := Color("#FBEFD5")
const PARCHMENT_BOT := Color("#F1D9A8")
const BOARD_CELL := Color("#1A1530")
const SCRIM := Color(0.039, 0.059, 0.141, 0.72)
const TEXT_ON_DARK := Color("#FFFFFF")
const TEXT_ON_LIGHT := Color("#3A1F0E")
const TEXT_MUTED := Color("#B9C3E6")
const STATE_DISABLED := Color("#7D7F8C")
const STATE_DANGER := Color("#E0453A")
const STATE_INFO_CYAN := Color("#3FD6F2")

const FONT_PATH := "res://assets/fonts/Nunito.ttf"
static var _base_font: Font = null
static var _fonts: Dictionary = {}
static var _boxes: Dictionary = {}

static func ui_scale(node: Node) -> float:
	var w := 360.0
	if node != null and is_instance_valid(node):
		var vp := node.get_viewport()
		if vp != null:
			var vr := vp.get_visible_rect().size.x
			if vr > 0.0:
				w = vr
		elif node is Control and (node as Control).size.x > 0.0:
			w = (node as Control).size.x
	return clampf(w / 360.0, 0.88, 2.2)

static func px(val: float, scale: float) -> int:
	return maxi(1, int(round(val * scale)))

static func font(weight: int = 700) -> Font:
	var w := clampi(weight, 200, 1000)
	if _fonts.has(w):
		return _fonts[w]
	if _base_font == null and ResourceLoader.exists(FONT_PATH):
		_base_font = load(FONT_PATH)
	if _base_font != null:
		var fv := FontVariation.new()
		fv.base_font = _base_font
		# OpenType 'wght' tag as 32-bit int (2003265652); string key is ignored by Godot 4.
		fv.variation_opentype = {2003265652: float(w)}
		_fonts[w] = fv
		return fv
	return ThemeDB.fallback_font

static func apply_label(lbl: Label, size: int, weight: int = 700, color: Color = TEXT_ON_DARK, shadow: bool = false) -> void:
	lbl.add_theme_font_override("font", font(weight))
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	if shadow:
		lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.58))
		lbl.add_theme_constant_override("shadow_offset_x", 0)
		lbl.add_theme_constant_override("shadow_offset_y", 2)
		lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.36))
		lbl.add_theme_constant_override("outline_size", 2)

static func box(bg: Color, radius: int, border_col: Color, border_w: int = 2, bottom_lip: int = 4, pad_h: int = 14, pad_v: int = 8) -> StyleBoxFlat:
	var key := "%s|%d|%s|%d|%d|%d|%d" % [bg.to_html(true), radius, border_col.to_html(true), border_w, bottom_lip, pad_h, pad_v]
	if _boxes.has(key):
		return _boxes[key]
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.border_width_left = border_w
	sb.border_width_top = border_w
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w + bottom_lip
	sb.border_color = border_col
	sb.shadow_color = Color(0.04, 0.06, 0.14, 0.36)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v + bottom_lip
	_boxes[key] = sb
	return sb

static func style_primary_btn(btn: Button, font_size: int = 22, scale: float = 1.0) -> void:
	var ph := px(16.0, scale)
	var pv := px(10.0, scale)
	var rad := px(18.0, scale)
	var bw := px(2.0, scale)
	var lip := px(4.0, scale)
	btn.add_theme_font_override("font", font(900))
	btn.add_theme_font_size_override("font_size", px(font_size, scale))
	btn.add_theme_color_override("font_color", TEXT_ON_DARK)
	btn.add_theme_color_override("font_hover_color", TEXT_ON_DARK)
	btn.add_theme_color_override("font_pressed_color", TEXT_ON_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.84, 0.87, 0.94, 0.88))
	btn.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.42))
	btn.add_theme_constant_override("outline_size", px(2.0, scale))
	btn.add_theme_stylebox_override("normal", box(Color("#3DBE29"), rad, GOLD_500, bw, lip, ph, pv))
	btn.add_theme_stylebox_override("hover", box(Color("#4AD134"), rad, GOLD_300, bw, lip, ph, pv))
	btn.add_theme_stylebox_override("pressed", box(Color("#1F8A17"), rad, GOLD_500, bw, maxi(1, px(1.0, scale)), ph, pv + px(2.0, scale)))
	btn.add_theme_stylebox_override("disabled", box(Color("#7D7F8C"), rad, Color("#55566A"), bw, maxi(1, px(2.0, scale)), ph, pv))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_hook_press_feedback(btn)

static func style_secondary_btn(btn: Button, font_size: int = 16, scale: float = 1.0) -> void:
	var ph := px(14.0, scale)
	var pv := px(8.0, scale)
	var rad := px(14.0, scale)
	var bw := px(2.0, scale)
	var lip := px(3.0, scale)
	btn.add_theme_font_override("font", font(800))
	btn.add_theme_font_size_override("font_size", px(font_size, scale))
	btn.add_theme_color_override("font_color", TEXT_ON_DARK)
	btn.add_theme_color_override("font_hover_color", TEXT_ON_DARK)
	btn.add_theme_color_override("font_pressed_color", TEXT_ON_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.84, 0.87, 0.94, 0.88))
	btn.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.36))
	btn.add_theme_constant_override("outline_size", px(1.5, scale))
	btn.add_theme_stylebox_override("normal", box(Color("#24418F"), rad, GOLD_500, bw, lip, ph, pv))
	btn.add_theme_stylebox_override("hover", box(Color("#2E52B0"), rad, GOLD_300, bw, lip, ph, pv))
	btn.add_theme_stylebox_override("pressed", box(NAVY_900, rad, GOLD_500, bw, maxi(1, px(1.0, scale)), ph, pv + px(2.0, scale)))
	btn.add_theme_stylebox_override("disabled", box(Color("#55566A"), rad, Color("#3E3F4C"), bw, maxi(1, px(1.0, scale)), ph, pv))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_hook_press_feedback(btn)

static func style_circular_btn(btn: Button, scale: float = 1.0) -> void:
	var side := px(48.0, scale)
	var rad := px(24.0, scale)
	var pad := px(10.0, scale)
	var bw := px(2.0, scale)
	btn.custom_minimum_size = Vector2(side, side)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.add_theme_stylebox_override("normal", box(Color("#24418F"), rad, GOLD_500, bw, px(2.0, scale), pad, pad))
	btn.add_theme_stylebox_override("hover", box(Color("#2E52B0"), rad, GOLD_300, bw, px(2.0, scale), pad, pad))
	btn.add_theme_stylebox_override("pressed", box(NAVY_900, rad, GOLD_500, bw, 0, pad, pad + 1))
	btn.add_theme_stylebox_override("disabled", box(Color("#55566A"), rad, Color("#3E3F4C"), bw, 1, pad, pad))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_hook_press_feedback(btn)

static func make_circular_icon_btn(icon_path: String, tooltip: String, cb: Callable, fallback_text: String = "", scale: float = 1.0) -> Button:
	var btn := UIKit.button("", cb)
	style_circular_btn(btn, scale)
	btn.tooltip_text = tooltip
	if ResourceLoader.exists(icon_path):
		var tex: Texture2D = load(icon_path)
		if tex != null:
			btn.icon = tex
			btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			btn.expand_icon = true
			return btn
	btn.text = fallback_text if fallback_text != "" else tooltip
	btn.add_theme_font_override("font", font(800))
	btn.add_theme_font_size_override("font_size", px(13.0, scale))
	btn.add_theme_color_override("font_color", TEXT_ON_DARK)
	return btn

static func make_wallet_pill(on_tap := Callable(), scale: float = 1.0) -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.add_theme_stylebox_override("panel", box(Color("#1A3170"), px(20.0, scale), GOLD_500, px(2.0, scale), px(2.0, scale), px(12.0, scale), px(6.0, scale)))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", px(6.0, scale))
	var icon_sz := px(22.0, scale)
	row.add_child(TD35Theme.make_art_rect("res://assets/art08/ui/currency/coin_single.png", Vector2(icon_sz, icon_sz)))
	var lbl := Label.new()
	lbl.text = "0"
	apply_label(lbl, px(16.0, scale), 900, TEXT_ON_DARK, true)
	row.add_child(lbl)
	panel.add_child(row)
	if on_tap.is_valid():
		panel.mouse_filter = Control.MOUSE_FILTER_STOP
		panel.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				on_tap.call())
	return {"panel": panel, "label": lbl}

static func make_hud_pill(text: String, icon_path: String = "", warning: bool = false, scale: float = 1.0) -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.add_theme_stylebox_override("panel", box(Color("#A8241B") if warning else Color("#1A3170"), px(16.0, scale), GOLD_500, px(2.0, scale), px(2.0, scale), px(14.0, scale), px(6.0, scale)))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", px(6.0, scale))
	var icon_rect: TextureRect = null
	if icon_path != "" and ResourceLoader.exists(icon_path):
		var icon_sz := px(22.0, scale)
		icon_rect = TD35Theme.make_art_rect(icon_path, Vector2(icon_sz, icon_sz))
		row.add_child(icon_rect)
	var lbl := Label.new()
	lbl.text = text
	apply_label(lbl, px(15.0, scale), 800, TEXT_ON_DARK, true)
	row.add_child(lbl)
	panel.add_child(row)
	return {"panel": panel, "label": lbl, "icon": icon_rect}

static func make_title_panel(title_text: String, subtitle_text: String = "", wood_style: bool = false, scale: float = 1.0) -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var fill := WOOD_500 if wood_style else Color("#182B64")
	panel.add_theme_stylebox_override("panel", box(fill, px(16.0, scale), GOLD_500, px(3.0, scale), px(3.0, scale), px(22.0, scale), px(8.0, scale)))
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 1)
	var t_lbl := Label.new()
	t_lbl.text = title_text
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	apply_label(t_lbl, px(20.0, scale), 900, TEXT_ON_DARK, true)
	vb.add_child(t_lbl)
	var s_lbl := Label.new()
	s_lbl.text = subtitle_text
	s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s_lbl.visible = subtitle_text != ""
	apply_label(s_lbl, px(12.0, scale), 700, GOLD_300 if wood_style else TEXT_MUTED, false)
	vb.add_child(s_lbl)
	panel.add_child(vb)
	return {"panel": panel, "title": t_lbl, "subtitle": s_lbl}

static func make_modal_shell(parent: Node, title_text: String, subtitle_text: String = "") -> Dictionary:
	var s := ui_scale(parent)
	var layer := Control.new()
	UIKit.fill(layer)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.visible = false
	parent.add_child(layer)

	var dim := ColorRect.new()
	dim.color = SCRIM
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	UIKit.fill(dim)
	layer.add_child(dim)

	var center := CenterContainer.new()
	UIKit.fill(center)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(center)

	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", -px(14.0, s))
	center.add_child(stack)

	var header := make_title_panel(title_text, subtitle_text, false, s)
	var hdr_panel: PanelContainer = header["panel"]
	hdr_panel.z_index = 2
	hdr_panel.custom_minimum_size = Vector2(220.0 * s, 52.0 * s)
	stack.add_child(hdr_panel)

	var outer_card := PanelContainer.new()
	outer_card.add_theme_stylebox_override("panel", box(WOOD_700, px(24.0, s), GOLD_500, px(4.0, s), px(4.0, s), px(10.0, s), px(18.0, s)))
	var inner_card := PanelContainer.new()
	inner_card.add_theme_stylebox_override("panel", box(PARCHMENT, px(16.0, s), BRASS_700, px(2.0, s), 0, px(16.0, s), px(18.0, s)))
	var body := VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", px(10.0, s))
	inner_card.add_child(body)
	outer_card.add_child(inner_card)
	stack.add_child(outer_card)

	var fit := func() -> void:
		outer_card.custom_minimum_size.x = minf(320.0 * s, maxf(200.0, layer.size.x - 40.0 * s))
	layer.resized.connect(fit)
	fit.call()
	return {"layer": layer, "card": outer_card, "body": body, "title": header["title"], "subtitle": header["subtitle"]}

static func _hook_press_feedback(btn: Button) -> void:
	if OS.has_feature("headless") or DisplayServer.get_name().to_lower().contains("headless"):
		return
	btn.button_down.connect(func() -> void:
		if not btn.disabled and btn.is_inside_tree():
			btn.pivot_offset = btn.size * 0.5
			var tw := btn.create_tween()
			tw.tween_property(btn, "scale", Vector2(0.95, 0.95), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT))
	btn.button_up.connect(func() -> void:
		if btn.is_inside_tree():
			btn.pivot_offset = btn.size * 0.5
			var tw := btn.create_tween()
			tw.tween_property(btn, "scale", Vector2.ONE, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT))
