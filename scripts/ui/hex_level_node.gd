class_name HexLevelNode
extends Button
## Hexagonal level node matching PT-05D-A (02–04 Worlds).
## Supports Locked, Available, Current, and Completed states with earned stars.

var level_num := 1
var node_state := "locked" # locked | available | current | completed
var earned_stars := 0
var _ui_scale := 1.0

const TEX_LOCK := preload("res://assets/art08/ui/icons/lock.png")
const TEX_STAR_ON := preload("res://assets/art08/ui/stars/star_earned.png")
const TEX_STAR_OFF := preload("res://assets/art08/ui/stars/star_unearned.png")

func configure(num: int, state: String, stars: int, scale: float = 1.0) -> void:
	level_num = num
	node_state = state
	earned_stars = clampi(stars, 0, 3)
	_ui_scale = maxf(0.5, scale)
	disabled = (state == "locked")
	var w := roundf(62.0 * _ui_scale)
	var h := roundf(76.0 * _ui_scale)
	custom_minimum_size = Vector2(w, h)
	size = Vector2(w, h)
	text = ""
	flat = true
	for sb_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(sb_name, StyleBoxEmpty.new())
	queue_redraw()

func _draw() -> void:
	var s := _ui_scale
	var cx := size.x * 0.5
	var cy := 30.0 * s
	var r := 28.0 * s
	var pts := PackedVector2Array()
	for i in 6:
		var ang := deg_to_rad(60.0 * i - 30.0)
		pts.append(Vector2(cx + cos(ang) * r, cy + sin(ang) * r))

	var fill_top := Color("#A8AAB8")
	var fill_bot := Color("#5D5F74")
	var border_col := Color("#3E4052")
	var num_col := Color("#F0F2F8")
	if node_state == "available":
		fill_top = Color("#4672DC")
		fill_bot = Color("#12265E")
		border_col = BSDesign.GOLD_500
		num_col = Color.WHITE
	elif node_state == "current":
		fill_top = Color("#94EB62")
		fill_bot = Color("#1E9116")
		border_col = BSDesign.GOLD_300
		num_col = Color.WHITE
	elif node_state == "completed":
		fill_top = Color("#FFE694")
		fill_bot = Color("#D48F18")
		border_col = Color("#5A2E14")
		num_col = BSDesign.TEXT_ON_LIGHT

	# High-contrast backdrop halo + drop shadow for separation from world art
	var halo := PackedVector2Array()
	for p in pts:
		halo.append(Vector2(cx, cy) + (p - Vector2(cx, cy)) * 1.09 + Vector2(0, 2.5))
	draw_colored_polygon(halo, Color(0.03, 0.05, 0.12, 0.55))

	# Outer border hex + inner gradient hex
	draw_colored_polygon(pts, border_col)
	var inner := PackedVector2Array()
	var cols := PackedColorArray()
	for p in pts:
		var ip := Vector2(cx, cy) + (p - Vector2(cx, cy)) * 0.84
		inner.append(ip)
		var t := clampf((ip.y - (cy - r)) / (2.0 * r), 0.0, 1.0)
		cols.append(fill_top.lerp(fill_bot, t))
	draw_polygon(inner, cols)

	# Level number
	var fnt := BSDesign.font(900)
	var fsize := maxi(14, int(round(21.0 * s)))
	var st_txt := str(level_num)
	var sz := fnt.get_string_size(st_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
	var baseline := Vector2(cx - sz.x * 0.5, cy + fsize * 0.34)
	if node_state != "completed":
		draw_string(fnt, baseline + Vector2(0, 1.8 * s), st_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color(0, 0, 0, 0.55))
	draw_string(fnt, baseline, st_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, num_col)

	# Lower badges: 3 stars for completed, lock badge for locked
	if node_state == "completed":
		var star_w := 16.0 * s
		var gap := 2.0 * s
		var start_x := cx - (star_w * 3.0 + gap * 2.0) * 0.5
		for i in 3:
			var tex := TEX_STAR_ON if i < earned_stars else TEX_STAR_OFF
			var sy := (59.0 if i != 1 else 61.0) * s
			draw_texture_rect(tex, Rect2(start_x + i * (star_w + gap), sy, star_w, star_w), false)
	elif node_state == "locked":
		draw_texture_rect(TEX_LOCK, Rect2(cx + 9.0 * s, 40.0 * s, 20.0 * s, 20.0 * s), false)
