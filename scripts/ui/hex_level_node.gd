class_name HexLevelNode
extends Button
## Hexagonal level node matching PT-05D-A (02–04 Worlds).
## Supports Locked, Available, Current, and Completed states with earned stars.

var level_num := 1
var node_state := "locked" # locked | available | current | completed
var earned_stars := 0

const TEX_LOCK := preload("res://assets/art08/ui/icons/lock.png")
const TEX_STAR_ON := preload("res://assets/art08/ui/stars/star_earned.png")
const TEX_STAR_OFF := preload("res://assets/art08/ui/stars/star_unearned.png")

func configure(num: int, state: String, stars: int) -> void:
	level_num = num
	node_state = state
	earned_stars = clampi(stars, 0, 3)
	disabled = (state == "locked")
	custom_minimum_size = Vector2(54, 68)
	size = Vector2(54, 68)
	text = ""
	flat = true
	for sb_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(sb_name, StyleBoxEmpty.new())
	queue_redraw()

func _draw() -> void:
	var cx := size.x * 0.5
	var cy := 26.0
	var r := 24.0
	var pts := PackedVector2Array()
	for i in 6:
		var ang := deg_to_rad(60.0 * i - 30.0)
		pts.append(Vector2(cx + cos(ang) * r, cy + sin(ang) * r))

	var fill_top := Color("#9A9AA6")
	var fill_bot := Color("#55566A")
	var border_col := Color("#7D7F8C")
	var num_col := Color("#E2E4EC")
	if node_state == "available":
		fill_top = Color("#3A63C9")
		fill_bot = Color("#0E1E4A")
		border_col = BSDesign.GOLD_500
		num_col = Color.WHITE
	elif node_state == "current":
		fill_top = Color("#8BE35A")
		fill_bot = Color("#1F8A17")
		border_col = BSDesign.GOLD_300
		num_col = Color.WHITE
	elif node_state == "completed":
		fill_top = Color("#FFE08A")
		fill_bot = Color("#C98A1E")
		border_col = Color("#6B3A1E")
		num_col = BSDesign.TEXT_ON_LIGHT

	# Drop shadow
	var sh := PackedVector2Array()
	for p in pts:
		sh.append(p + Vector2(0, 3))
	draw_colored_polygon(sh, Color(0, 0, 0, 0.38))

	# Outer border hex + inner gradient hex
	draw_colored_polygon(pts, border_col)
	var inner := PackedVector2Array()
	var cols := PackedColorArray()
	for p in pts:
		var ip := Vector2(cx, cy) + (p - Vector2(cx, cy)) * 0.88
		inner.append(ip)
		var t := clampf((ip.y - (cy - r)) / (2.0 * r), 0.0, 1.0)
		cols.append(fill_top.lerp(fill_bot, t))
	draw_polygon(inner, cols)

	# Level number
	var fnt := BSDesign.font(900)
	var fsize := 18
	var s := str(level_num)
	var sz := fnt.get_string_size(s, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
	var baseline := Vector2(cx - sz.x * 0.5, cy + fsize * 0.34)
	if node_state != "completed":
		draw_string(fnt, baseline + Vector2(0, 1.5), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color(0, 0, 0, 0.45))
	draw_string(fnt, baseline, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, num_col)

	# Lower badges: 3 stars for completed, lock badge for locked
	if node_state == "completed":
		var star_w := 14.0
		var gap := 2.0
		var start_x := cx - (star_w * 3.0 + gap * 2.0) * 0.5
		for i in 3:
			var tex := TEX_STAR_ON if i < earned_stars else TEX_STAR_OFF
			var sy := 52.0 if i != 1 else 54.0
			draw_texture_rect(tex, Rect2(start_x + i * (star_w + gap), sy, star_w, star_w), false)
	elif node_state == "locked":
		draw_texture_rect(TEX_LOCK, Rect2(cx + 8.0, 34.0, 18.0, 18.0), false)
