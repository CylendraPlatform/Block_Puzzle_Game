extends SceneTree
## GP-1 step 2d: the appearance setting and the theme registry.
##   1. registry: Carved Pearl is available; Midnight Glass (palette only) and unknown ids resolve
##      to Pearl; every listed id has tokens;
##   2. Settings.appearance: default Pearl; persisted in settings.save next to the other keys;
##      reloads; an unknown or non-string value in the file falls back to Pearl; an unknown id is
##      refused by the setter; the other settings survive;
##   3. on the prototype GameScreen, a theme change mid-level rebuilds the board but keeps the
##      state, move count, undo depth and level index;
##   4. the dev-only Appearance row: shown in dev mode only, Midnight Glass greyed out.
## Never touches the real settings.save or gate_proto/: both are redirected to test-only paths,
## which are deleted at the end.
##   godot --headless --path . --script res://test/test_appearance.gd

const SETTINGS := "user://gp1_test_settings.save"
const PROTO := "user://gp1_test_proto/"
const REAL_SETTINGS := "user://settings.save"   # Settings.SAVE_PATH (autoloads are not in scope here)
const DT := 0.05

var _checks := 0
var _fails := 0
var _settings: Node

func _ok(c: bool, m: String) -> void:
	_checks += 1
	if not c:
		_fails += 1
		print("  FAIL  ", m)

func _initialize() -> void:
	print("== test_appearance ==")
	_settings = root.get_node("Settings")
	var real := _real_files()
	var snapshot := {"sfx": _settings.sfx, "music": _settings.music, "haptics": _settings.haptics, "analytics_opt_out": _settings.analytics_opt_out, "appearance": _settings.appearance}
	var path_before: String = _settings.save_path
	var proto_dir_before := GameLaunch.proto_store_dir
	_cleanup()
	_settings.save_path = SETTINGS
	GameLaunch.proto_store_dir = PROTO
	_registry()
	_setting()
	await _mid_level()
	await _settings_row()
	# Undo the redirection; the in-memory settings go back to what was loaded.
	_settings.save_path = path_before
	GameLaunch.proto_store_dir = proto_dir_before
	for key in snapshot.keys():
		_settings.set(key, snapshot[key])
	_cleanup()
	_ok(_real_files() == real, "the real settings.save and gate_proto/ are untouched")
	print("== done: %d check(s), %d failure(s) ==" % [_checks, _fails])
	quit(_fails)

## Bytes of the real files this test must never write.
func _real_files() -> Dictionary:
	var out := {}
	if FileAccess.file_exists(REAL_SETTINGS):
		out[REAL_SETTINGS] = FileAccess.get_file_as_bytes(REAL_SETTINGS)
	var dir := GameLaunch.PROTO_STORE_DIR
	if DirAccess.dir_exists_absolute(dir):
		for f in DirAccess.get_files_at(dir):
			out[dir + f] = FileAccess.get_file_as_bytes(dir + f)
	return out

## Deletes the test-only settings file and prototype folder.
func _cleanup() -> void:
	for suffix in ["", ".bak", ".tmp"]:  # AtomicFile leaves .bak/.tmp beside the file
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS + suffix))
	if DirAccess.dir_exists_absolute(PROTO):
		for f in DirAccess.get_files_at(PROTO):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(PROTO + f))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PROTO.trim_suffix("/")))

func _registry() -> void:
	_ok(ThemeRegistry.is_available("carved_pearl") and ThemeRegistry.resolve("carved_pearl").id == "carved_pearl", "Carved Pearl is available")
	_ok(not ThemeRegistry.is_available("midnight_glass") and ThemeRegistry.resolve_id("midnight_glass") == "carved_pearl", "Midnight Glass is listed but resolves to Pearl until it ships")
	_ok(ThemeRegistry.resolve_id("no_such_theme") == "carved_pearl" and ThemeRegistry.resolve("").id == "carved_pearl", "unknown ids resolve to Pearl")
	for id in ThemeRegistry.IDS:
		var t := ThemeRegistry.tokens(id)
		_ok(t != null and t.id == id and t.display_name != "", "%s has tokens" % id)

func _setting() -> void:
	_settings.sfx = false
	_settings.appearance = "carved_pearl"
	_settings.set_appearance("midnight_glass")
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS))
	_ok(data is Dictionary and data.get("appearance") == "midnight_glass" and data.get("sfx") == false and data.has("music") and data.has("haptics") and data.has("analytics_opt_out"), "appearance is saved next to the other settings (%s)" % [data])
	_settings.appearance = "carved_pearl"
	_settings._load()
	_ok(_settings.appearance == "midnight_glass" and _settings.sfx == false, "appearance reloads from settings.save")
	_settings.set_appearance("bogus")
	_ok(_settings.appearance == "midnight_glass", "the setter refuses an unknown id")
	for bad in ['{"appearance": "bogus", "sfx": true}', '{"appearance": 7}', '{"sfx": true}']:
		var f := FileAccess.open(SETTINGS, FileAccess.WRITE)
		f.store_string(bad)
		f.close()
		_settings.appearance = "midnight_glass"
		_settings._load()
		_ok(_settings.appearance == ThemeRegistry.DEFAULT, "%s loads as Pearl" % bad)
	_settings.set_appearance("carved_pearl")

## A theme change mid-level: the board is rebuilt from new tokens, the attempt is not touched.
func _mid_level() -> void:
	GameLaunch.gate_proto()
	var screen: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(screen)
	while not screen.is_node_ready():
		await process_frame
	var defn: Dictionary = screen._definition
	var moved := 0
	var ids: Array = screen._session.state.pieces.keys()
	for _round in 2:
		for id in ids:
			if moved >= 2:
				break
			var played := false
			for item in PuzzleEngine.legal_actions(defn, screen._session.state, id):
				var a := item as PuzzleAction
				if a.kind == PuzzleAction.MOVE:
					screen._on_commit(a)
					for _i in 40:
						screen._board._process(DT)
						screen._process(DT)
					moved += 1
					played = true
					break
			if played:
				break
	_ok(moved == 2, "two moves played before the switch (%d)" % moved)
	var before := _picture(screen)
	var depth: int = screen._session.history.size()
	# Pretend another theme is active, then let the setting bring Pearl back.
	screen._board.set_skin(BoardSkin.new(ThemeTokens.midnight_glass()))
	screen._board._process(DT)
	screen._apply_appearance()
	screen._board._process(DT)
	_ok(screen._board.skin != null and screen._board.skin.tokens.id == "carved_pearl" and screen._board.skin.rebuilds >= 1, "the board is rebuilt with the resolved theme")
	_ok(_picture(screen) == before, "the switch keeps state, moves, undo depth and level (%s)" % [before])
	_ok(screen._board.piece_sprites().size() == defn.get("pieces", []).size(), "piece sprites are rebuilt for every piece")
	screen._on_undo()
	_ok(screen._session.history.size() == depth - 1, "Undo still works after the switch")
	root.remove_child(screen)
	screen.free()

func _picture(screen: Control) -> Array:
	var cells := []
	var ids: Array = screen._session.state.pieces.keys()
	ids.sort()
	for id in ids:
		var p: Dictionary = screen._session.state.pieces[id]
		cells.append("%s@%s:%s" % [id, p["pos"], p["active"]])
	return [cells, screen._score.moves, screen._session.history.size(), screen._index]

func _settings_row() -> void:
	var force_before := DevAccess.force
	for dev in [0, 1]:
		DevAccess.force = dev
		var ui: Control = load("res://scenes/SettingsScreen.tscn").instantiate()
		root.add_child(ui)
		await process_frame
		var pick := _find_option(ui)
		_ok((pick != null) == (dev == 1), "Appearance row %s in %s mode" % ["shown" if dev == 1 else "hidden", "dev" if dev == 1 else "player"])
		if pick != null:
			_ok(pick.item_count == ThemeRegistry.IDS.size() and not pick.is_item_disabled(0) and pick.is_item_disabled(1) and pick.get_item_text(1).contains("coming later"), "Midnight Glass is greyed out as coming later")
			_ok(pick.selected == 0, "Carved Pearl is selected")
		ui.queue_free()
		await process_frame
	DevAccess.force = force_before

func _find_option(n: Node) -> OptionButton:
	if n is OptionButton:
		return n
	for child in n.get_children():
		var found := _find_option(child)
		if found != null:
			return found
	return null
