extends Node
## Autoload "Settings" — user preferences, persisted to user://settings.save.

signal changed

const SAVE_PATH := "user://settings.save"
## Tests point this at a test-only file so they never rewrite the real settings.save.
var save_path := SAVE_PATH
## primary | backup | none (R1 recovery source of the last load).
var load_source := ""
## Result of the last save(): OK, or why the file was not replaced.
var last_save_error := OK
## Test seam, never set in production: an AtomicFile step at which the next save stops.
var fault := ""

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

## Reads settings.save, or its .bak when the primary is missing or not a JSON object (R1).
## Unknown or missing keys keep their defaults, so every earlier format still loads.
func _load() -> void:
	var found := AtomicFile.read_valid(save_path, AtomicFile.is_json_object)
	load_source = str(found["source"])
	if load_source == "none":
		return
	if load_source == "backup":
		push_warning("Settings: %s was unreadable; loaded its backup" % save_path.get_file())
	var data: Variant = JSON.parse_string(str(found["text"]))
	if typeof(data) == TYPE_DICTIONARY:
		sfx = bool(data.get("sfx", true))
		music = bool(data.get("music", true))
		haptics = bool(data.get("haptics", true))
		analytics_opt_out = bool(data.get("analytics_opt_out", false))
		var look: Variant = data.get("appearance", ThemeRegistry.DEFAULT)
		appearance = str(look) if look is String and ThemeRegistry.IDS.has(look) else ThemeRegistry.DEFAULT

## Atomic write (AtomicFile). The in-memory preference always applies for this session; the
## result says whether it will survive a restart. A failure keeps the previous file and is
## reported (warning + last_save_error), never shown as saved.
func save() -> Error:
	var text := JSON.stringify({"sfx": sfx, "music": music, "haptics": haptics, "analytics_opt_out": analytics_opt_out, "appearance": appearance})
	last_save_error = AtomicFile.write(save_path, text, AtomicFile.is_json_object, fault)
	if last_save_error != OK:
		push_warning("Settings save not confirmed (%s)" % error_string(last_save_error))
	changed.emit()
	return last_save_error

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
