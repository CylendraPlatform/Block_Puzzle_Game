extends Node
## Autoload "Settings" — user preferences, persisted to user://settings.save.

signal changed

const SAVE_PATH := "user://settings.save"
## Tests point this at a test-only file so they never rewrite the real settings.save.
var save_path := SAVE_PATH

var sfx := true
var music := true
var haptics := true
var analytics_opt_out := false   ## privacy: when true, no analytics events are recorded
## Board theme id (GP-1). Only the dev prototype route uses it so far; ThemeRegistry resolves an
## unknown or unavailable id to Carved Pearl. Older builds ignore the key.
var appearance := ThemeRegistry.DEFAULT

var selected_level := 0   ## transient: level index chosen in level-select (not persisted)
var custom_level = null   ## transient: editor level dict to test-play (null = none)

func _ready() -> void:
	_load()

func _load() -> void:
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	if typeof(data) == TYPE_DICTIONARY:
		sfx = bool(data.get("sfx", true))
		music = bool(data.get("music", true))
		haptics = bool(data.get("haptics", true))
		analytics_opt_out = bool(data.get("analytics_opt_out", false))
		var look: Variant = data.get("appearance", ThemeRegistry.DEFAULT)
		appearance = str(look) if look is String and ThemeRegistry.IDS.has(look) else ThemeRegistry.DEFAULT

func save() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"sfx": sfx, "music": music, "haptics": haptics, "analytics_opt_out": analytics_opt_out, "appearance": appearance}))
	changed.emit()

## Stores any known id (an unavailable one is kept, and resolved to Pearl when used).
func set_appearance(id: String) -> void:
	if not ThemeRegistry.IDS.has(id) or id == appearance:
		return
	appearance = id
	save()

func set_analytics_opt_out(v: bool) -> void:
	analytics_opt_out = v
	save()

func set_sfx(v: bool) -> void:
	sfx = v
	save()

func set_music(v: bool) -> void:
	music = v
	save()

func set_haptics(v: bool) -> void:
	haptics = v
	save()
