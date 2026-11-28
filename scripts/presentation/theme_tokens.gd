class_name ThemeTokens
extends Resource
## Colour and material tokens for one board skin (GP-1, GP1_IMPLEMENTATION_PLAN.md section 1).
## Data only: no drawing, no rules. The values mirror `TOKENS` and the geometry tokens in
## design/gate_proto/art_selection/render_art_selection.py, so the in-game board follows the
## approved concept. Sizes are in cells.

@export var id := ""
@export var display_name := ""
## False until a theme is complete enough to be offered (Midnight Glass, later).
@export var available := true

@export var page := Color("#FFF8EF")
@export var tray_top := Color("#FDF8F1")
@export var tray_bot := Color("#E6DACB")
@export var tray_side := Color("#BCAA96")
@export var tray_hi := Color("#FFFFFF")
@export var floor_top := Color("#425072")
@export var floor_bot := Color("#323E5C")
@export var cell_hi := Color("#627298")
@export var cell := Color("#505F84")
@export var wall := Color("#262E46")
@export var hole := Color("#141826")
@export var shadow := Color("#38261A")
@export var pieces := {
	"red": Color("#EE525C"), "blue": Color("#3A9CF0"), "green": Color("#60C45C"),
	"yellow": Color("#FFC434"), "orange": Color("#FF8E3C"), "purple": Color("#9C68E6"),
}

@export var frame_ratio := 0.46
@export var frame_radius := 0.95       # of the frame band
@export var tray_thickness := 0.07
@export var well_radius := 0.20
@export var cell_inset := 0.05
@export var cell_radius := 0.16
@export var strip_width := 0.075
@export var piece_inset := 0.075       # free sides only
@export var piece_radius := 0.22
@export var piece_thickness := 0.11
@export var lift_shadow := 1.5         # shadow offset and blur while dragged
# Feedback looks (ART_SPEC motion table); the timings are shared and live in BoardViewV2.
@export var align_boost := 0.20        # threshold strip brightens this much while aligned
@export var pulse_blur := 0.30         # door pulse halo spread, cells
@export var glow := Color("#FFC95C")   # win rim glow (warm gold, reads on ivory and on the well)
@export var pulse_alpha := 0.22       # door pulse, per halo layer at its start

## Glyph per colour (GAME_DESIGN_SPEC section 6), so colour is never the only cue.
const GLYPHS := {"red": "circle", "blue": "square", "green": "triangle", "yellow": "diamond",
	"orange": "star", "purple": "hexagon"}

func piece_color(color_name: String) -> Color:
	return pieces.get(color_name, Color.WHITE)

static func glyph_for(color_name: String) -> String:
	return GLYPHS.get(color_name, "circle")

static func carved_pearl() -> ThemeTokens:
	var t := ThemeTokens.new()
	t.id = "carved_pearl"
	t.display_name = "Carved Pearl"
	return t
