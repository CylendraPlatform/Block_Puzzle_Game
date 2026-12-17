class_name TD35Theme
extends RefCounted
## Presentation tokens for the premium playful pilot and menu.
## Logical puzzle colors stay red, blue, green, yellow, orange, purple.

const CANVAS := Color("#FFF3E5")
const CANVAS_HIGH := Color("#FFF9F1")
const NAVY := Color("#19345B")
const FRAME := Color("#324B78")
const BASE := Color("#263B62")
const CELL := Color("#38517B")
const WALL := Color("#152848")
const CONFIRM := Color("#31C548")
const SHADOW := Color("#1C2540")
const WOOD_DARK := Color("#4A2C18")
const WOOD_MID := Color("#7C4B28")
const WOOD_LIGHT := Color("#B87A44")
const GOLD := Color("#F5B82E")
const PARCHMENT := Color("#FDF4E3")
const INK_DARK := Color("#2B1A10")
const INK_MUTED := Color("#6B4E38")
const TEAL_ACCENT := Color("#2A9D8F")
const CORAL_DANGER := Color("#E05252")
const PIECE := {
	"red": Color("#FF6178"),
	"blue": Color("#24BBF2"),
	"green": Color("#88D83A"),
	"yellow": Color("#FFD143"),
	"orange": Color("#FFA83A"),
	"purple": Color("#A95CF5"),
}

const ART08_UI := "res://assets/art08/ui/"
const ART08_BG := "res://assets/art08/backgrounds/"

static var _boxes := {}

static func piece_color(name: String) -> Color:
	return PIECE.get(name, Color.WHITE)

static func make_bg() -> TextureRect:
	var gradient := Gradient.new()
	gradient.set_color(0, CANVAS_HIGH)
	gradient.set_color(1, CANVAS)
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	tex.width = 8
	tex.height = 256
	var rect := TextureRect.new()
	rect.texture = tex
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

static func style_button(button: Button, primary: bool) -> void:
	var fill := CONFIRM if primary else FRAME
	var down := fill.darkened(0.12)
	button.add_theme_color_override("font_color", Color.WHITE if primary else CANVAS_HIGH)
	button.add_theme_color_override("font_hover_color", Color.WHITE if primary else CANVAS_HIGH)
	button.add_theme_font_size_override("font_size", 22)
	button.custom_minimum_size = Vector2(0, UIKit.touch_size(56))
	button.add_theme_stylebox_override("normal", _toy_box(fill, 18, 4))
	button.add_theme_stylebox_override("hover", _toy_box(fill.lightened(0.06), 18, 4))
	button.add_theme_stylebox_override("pressed", _toy_box(down, 18, 1))
	button.add_theme_stylebox_override("disabled", _toy_box(fill.darkened(0.3), 18, 2))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

static func style_compact(button: Button) -> void:
	button.add_theme_color_override("font_color", CANVAS_HIGH)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_font_size_override("font_size", 15)
	var s := UIKit.touch_size(48)
	button.custom_minimum_size = Vector2(s, s)
	button.add_theme_stylebox_override("normal", _toy_box(FRAME, 14, 3))
	button.add_theme_stylebox_override("hover", _toy_box(FRAME.lightened(0.08), 14, 3))
	button.add_theme_stylebox_override("pressed", _toy_box(NAVY, 14, 1))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

static func _toy_box(color: Color, radius: int, lip_px: int = 4) -> StyleBoxFlat:
	var key := "toy|%s|%d|%d" % [color.to_html(true), radius, lip_px]
	if _boxes.has(key):
		return _boxes[key]
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.border_width_bottom = lip_px
	box.border_color = color.darkened(0.24)
	box.shadow_color = Color(0.11, 0.145, 0.25, 0.18)
	box.shadow_size = 4
	box.shadow_offset = Vector2(0, 2)
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 8
	box.content_margin_bottom = 8 + lip_px
	_boxes[key] = box
	return box

static func make_svg(path: String, min_size: Vector2) -> TextureRect:
	var tex := TextureRect.new()
	tex.texture = load(path)
	tex.custom_minimum_size = min_size
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tex

static func card_box() -> StyleBoxFlat:
	return _box(PARCHMENT, 22)

static func parchment_card(radius: int = 22) -> StyleBoxFlat:
	var key := "parch|%d" % radius
	if _boxes.has(key):
		return _boxes[key]
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.992, 0.957, 0.890, 0.97)
	box.set_corner_radius_all(radius)
	box.border_width_left = 3
	box.border_width_top = 3
	box.border_width_right = 3
	box.border_width_bottom = 6
	box.border_color = WOOD_MID
	box.shadow_color = Color(0.12, 0.07, 0.03, 0.28)
	box.shadow_size = 10
	box.shadow_offset = Vector2(0, 4)
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 16
	box.content_margin_bottom = 18
	_boxes[key] = box
	return box

static func style_warm_button(button: Button, variant: String = "primary") -> void:
	var fill := CONFIRM
	var text_col := Color.WHITE
	if variant == "secondary":
		fill = WOOD_MID
		text_col = PARCHMENT
	elif variant == "gold":
		fill = GOLD
		text_col = INK_DARK
	elif variant == "danger":
		fill = CORAL_DANGER
		text_col = Color.WHITE
	elif variant == "navy":
		fill = FRAME
		text_col = CANVAS_HIGH
	button.add_theme_color_override("font_color", text_col)
	button.add_theme_color_override("font_hover_color", text_col)
	button.add_theme_color_override("font_pressed_color", text_col)
	button.add_theme_color_override("font_disabled_color", Color(0.85, 0.82, 0.78, 0.65))
	button.add_theme_font_size_override("font_size", 20)
	button.custom_minimum_size = Vector2(0, UIKit.touch_size(56))
	button.add_theme_stylebox_override("normal", _toy_box(fill, 16, 4))
	button.add_theme_stylebox_override("hover", _toy_box(fill.lightened(0.08), 16, 4))
	button.add_theme_stylebox_override("pressed", _toy_box(fill.darkened(0.14), 16, 1))
	button.add_theme_stylebox_override("disabled", _toy_box(fill.darkened(0.35), 16, 2))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

static func make_icon(icon_name: String, min_size: Vector2 = Vector2(24, 24)) -> TextureRect:
	var tex := TextureRect.new()
	var path := ART08_UI + "icons/%s.png" % icon_name
	if ResourceLoader.exists(path):
		tex.texture = load(path)
	tex.custom_minimum_size = min_size
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tex

static func make_art_rect(res_path: String, min_size: Vector2 = Vector2.ZERO) -> TextureRect:
	var tex := TextureRect.new()
	if ResourceLoader.exists(res_path):
		tex.texture = load(res_path)
	if min_size != Vector2.ZERO:
		tex.custom_minimum_size = min_size
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tex

static func make_workshop_bg(parent: Control) -> void:
	var bg := make_bg()
	parent.add_child(bg)
	var backdrop_path := ART08_BG + "workshop_backdrop.png"
	if ResourceLoader.exists(backdrop_path):
		var back := TextureRect.new()
		back.texture = load(backdrop_path)
		back.set_anchors_preset(Control.PRESET_FULL_RECT)
		back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(back)
	var veil := ColorRect.new()
	veil.color = Color(0.10, 0.06, 0.03, 0.30)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(veil)

static func round_box(color: Color, radius: int) -> StyleBoxFlat:
	return _box(color, radius)

static func _box(color: Color, radius: int) -> StyleBoxFlat:
	var key := "%s|%d" % [color.to_html(true), radius]
	if _boxes.has(key):
		return _boxes[key]
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	_boxes[key] = box
	return box
