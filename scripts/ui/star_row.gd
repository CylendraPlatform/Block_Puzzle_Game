class_name StarRow
extends Control
## Three drawn stars (earned ones filled), so star counts never depend on a font glyph.

const COUNT := 3
const FILLED := Color("#FFD143")
const EMPTY := Color(1, 1, 1, 0.28)

var earned := 0:
	set(value):
		earned = clampi(value, 0, COUNT)
		queue_redraw()
var elevate_center := false:
	set(value):
		elevate_center = value
		queue_redraw()

var _tex_earned: Texture2D = null
var _tex_unearned: Texture2D = null

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://assets/art08/ui/stars/star_earned.png"):
		_tex_earned = load("res://assets/art08/ui/stars/star_earned.png")
	if ResourceLoader.exists("res://assets/art08/ui/stars/star_unearned.png"):
		_tex_unearned = load("res://assets/art08/ui/stars/star_unearned.png")

func _draw() -> void:
	var r := minf(size.y * 0.5, size.x / (COUNT * 2.4))
	if r <= 0.5:
		return
	var step := r * 2.4
	var left := (size.x - step * (COUNT - 1)) * 0.5
	for i in COUNT:
		var is_mid := elevate_center and i == 1
		var center := Vector2(left + step * i, size.y * 0.5 - (4.0 if is_mid else 0.0))
		var star_r := r * (1.16 if is_mid else 1.0)
		var tex := _tex_earned if i < earned else _tex_unearned
		if tex != null:
			var side := star_r * 2.05
			draw_texture_rect(tex, Rect2(center - Vector2(side * 0.5, side * 0.5), Vector2(side, side)), false)
		else:
			draw_colored_polygon(_star(center, star_r), FILLED if i < earned else EMPTY)

static func _star(center: Vector2, r: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for k in 10:
		var radius := r if k % 2 == 0 else r * 0.45
		var angle := -PI / 2.0 + k * PI / 5.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points
