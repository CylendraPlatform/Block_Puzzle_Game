extends SceneTree
## Chapter 1 dev route (levels 01-05; design/chapter1/CHAPTER1_DESIGN.md section 6.3):
##   1. the menu shows "Chapter 1" only in dev mode and it opens the Chapter 1 list;
##   2. CHAPTER1 lists ch1-01..ch1-05 from levels_v2/chapter1/ (no diagnostics, not in Classic);
##   3. on a fresh store only 01 is open; a request for a locked level opens the first open one;
##   4. 01-05 are won in order through GameScreen on the Carved Pearl board, each with its authored
##      solution, using Undo (02), Restart (03) and Next; each win unlocks the next level in the
##      Chapter 1 store only;
##   5. replay: after the chapter the list opens every level with its stars, and a replayed win
##      keeps the unlocked count; Levels on a Chapter 1 screen returns to the Chapter 1 list;
##   6. isolation: no analytics, the stand-in Classic store receives nothing, only save files are
##      written to the Chapter 1 store, and every real user:// file is byte-identical afterwards.
## Never touches real progress or settings: every store is redirected to test-only folders.
##   godot --headless --path . --script res://test/test_ch1_route.gd

const DT := 0.05
const MAX_FRAMES := 400
const CH1 := "user://ch1_test_store/"
const SETTINGS := "user://ch1_test_settings.save"
const SENTINEL := "user://ch1_test_sentinel/"
const IDS := ["ch1-01", "ch1-02", "ch1-03", "ch1-04", "ch1-05"]

var _checks := 0
var _fails := 0
var _settings: Node
var _progress: Node
var _routes: Array = []

func _ok(c: bool, m: String) -> void:
	_checks += 1
	if not c:
		_fails += 1
		print("  FAIL  ", m)

func _initialize() -> void:
	print("== test_ch1_route ==")
	_settings = root.get_node("Settings")
	_progress = root.get_node("Progress")
	var saved := {"custom": _settings.custom_level, "selected": _settings.selected_level, "store": _progress.store,
		"force": DevAccess.force, "ch1_dir": GameLaunch.chapter1_store_dir, "settings_path": _settings.save_path}
	for dir in [CH1, SENTINEL]:
		_remove_dir(dir)
	for suffix in ["", ".bak", ".tmp"]:  # AtomicFile leaves .bak/.tmp beside the file
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS + suffix))
	var before := _user_digest()
	GameLaunch.chapter1_store_dir = CH1
	_settings.save_path = SETTINGS
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SENTINEL))
	var sentinel := ProgressStore.open(SENTINEL)
	var sentinel_files := DirAccess.get_files_at(SENTINEL)
	_progress.store = sentinel
	GameRoute.navigate_hook = func(path: String) -> void: _routes.append(path)
	var analytics := root.get_node("Analytics")
	var sink: Callable = analytics.remote_sink
	var opt_out: bool = _settings.analytics_opt_out
	var events: Array = []
	_settings.analytics_opt_out = false
	analytics.remote_sink = func(ev: Dictionary) -> void: events.append(ev)

	await _menu()
	_catalog()
	await _fresh_store()
	await _play_chapter()
	await _replay()

	analytics.remote_sink = sink
	_settings.analytics_opt_out = opt_out
	_ok(events.is_empty(), "the Chapter 1 route logs no analytics events (%d)" % events.size())
	GameRoute.navigate_hook = Callable()
	_ok(DirAccess.get_files_at(SENTINEL) == sentinel_files and sentinel.unlocked(CampaignCatalog.CHAPTER1) == 0 and sentinel.unlocked(CampaignCatalog.CLASSIC) == 0, "the Classic store receives nothing from Chapter 1")
	var written := DirAccess.get_files_at(CH1)
	var only_saves := not written.is_empty()
	for f in written:
		only_saves = only_saves and (f.ends_with(".save") or f.ends_with(".save.bak") or f.ends_with(".save.tmp"))
	_ok(only_saves, "the Chapter 1 store holds only save files (%s)" % ", ".join(written))
	DevAccess.force = saved["force"]
	_settings.custom_level = saved["custom"]
	_settings.selected_level = saved["selected"]
	_progress.store = saved["store"]
	GameLaunch.chapter1_store_dir = saved["ch1_dir"]
	_settings.save_path = saved["settings_path"]
	for dir in [CH1, SENTINEL]:
		_remove_dir(dir)
	for suffix in ["", ".bak", ".tmp"]:  # AtomicFile leaves .bak/.tmp beside the file
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS + suffix))
	var after := _user_digest()
	_ok(after == before, "every real user:// file (Classic progress, settings, chapter1/) is unchanged")
	if after != before:
		print("    before: ", before, "\n    after:  ", after)
	print("== done: %d check(s), %d failure(s) ==" % [_checks, _fails])
	quit(_fails)

# ---------------------------------------------------------------- 1, 2: menu and catalog

func _menu() -> void:
	for dev in [0, 1]:
		DevAccess.force = dev
		var menu: Control = load(GameRoute.MENU_SCENE).instantiate()
		root.add_child(menu)
		await process_frame
		var button := _find_button(menu, "Chapter 1")
		_ok((button != null) == (dev == 1), "Chapter 1 button %s in %s mode" % ["shown" if dev == 1 else "hidden", "dev" if dev == 1 else "player"])
		if button != null:
			_routes.clear()
			button.pressed.emit()
			_ok(_routes == [GameRoute.CHAPTER1_SCENE], "Chapter 1 opens the Chapter 1 list (%s)" % [_routes])
			_ok(GameLaunch.campaign == CampaignCatalog.CLASSIC, "opening the list leaves no launch context behind")
		_close(menu)
	DevAccess.force = 1

func _catalog() -> void:
	var built := CampaignCatalog.build(CampaignCatalog.CHAPTER1)
	var ids: Array = (built["levels"] as Array).map(func(e): return str(e["id"]))
	_ok(ids == IDS, "CHAPTER1 lists ch1-01..ch1-05 (%s)" % [ids])
	_ok((built["diagnostics"] as PackedStringArray).is_empty(), "CHAPTER1 builds without diagnostics")
	var pars: Array = (built["levels"] as Array).map(func(e): return int(e["par"]))
	_ok(pars == [2, 3, 4, 5, 6], "pars are the solver-proven 2, 3, 4, 5, 6 (%s)" % [pars])
	for entry in CampaignCatalog.levels(CampaignCatalog.CLASSIC):
		if str(entry["id"]).begins_with("ch1-"):
			_ok(false, "Classic does not list %s" % entry["id"])

# ---------------------------------------------------------------- 3: fresh store, gating

func _fresh_store() -> void:
	var list := await _list()
	_ok(list._buttons.size() == 5, "the list shows five levels")
	for i in list._buttons.size():
		_ok(list._buttons[i].disabled == (i > 0), "fresh store: level %d is %s" % [i + 1, "open" if i == 0 else "locked"])
	_close(list)
	GameLaunch.chapter1(3)
	var screen := await _open()
	_ok(screen._index == 0, "a request for locked level 04 opens level 01 (%d)" % screen._index)
	_close(screen)

# ---------------------------------------------------------------- 4: play 01-05

func _play_chapter() -> void:
	var list := await _list()
	_routes.clear()
	list._buttons[0].pressed.emit()
	_ok(_routes == [GameRoute.V2_SCENE] and GameLaunch.campaign == CampaignCatalog.CHAPTER1 and GameLaunch.level == 0, "level 01 in the list opens GameScreen on Chapter 1, level 0")
	_close(list)
	var screen := await _open()
	_ok(GameLaunch.campaign == CampaignCatalog.CLASSIC and GameLaunch.level == -1, "the launch context resets after GameScreen takes it")
	_ok(screen._campaign == CampaignCatalog.CHAPTER1 and screen._proto_store != null, "Chapter 1 uses its isolated store")
	_ok(screen._board.skin != null and screen._board.skin.tokens.id == "carved_pearl", "Chapter 1 uses the Carved Pearl board")
	for i in 5:
		_ok(screen._index == i and str(screen._entry["id"]) == IDS[i], "level %s is open (%s)" % [IDS[i], screen._entry.get("id")])
		_ok(screen._title.text.begins_with("Chapter 1 — %02d" % (i + 1)), "title shows the Chapter 1 level (%s)" % screen._title.text)
		var solution := _solution(screen._definition)
		if i == 1:
			# Undo: one step forward and back leaves move 0 and the initial state.
			await _commit(screen, solution[0])
			screen._on_undo()
			await _settle(screen)
			_ok(screen._session.history.is_empty() and screen._session.state.canonical_hash() == PuzzleState.from_definition(screen._definition).canonical_hash(), "Undo on 02 returns to the start position")
		if i == 2:
			await _commit(screen, solution[0])
			screen._on_restart()
			await _settle(screen)
			_ok(screen._score.moves == 0 and screen._index == 2 and screen._session.history.is_empty(), "Restart on 03 reopens it at move 0")
		for move in solution:
			await _commit(screen, move)
		_ok(screen._session.is_won(), "%s is won with its authored solution" % IDS[i])
		_ok(screen._save_status == "saved", "%s win is saved (%s)" % [IDS[i], screen._save_status])
		var fresh := ProgressStore.open(CH1, 0)
		_ok(fresh.stars(CampaignCatalog.CHAPTER1, IDS[i]) >= 1 and fresh.unlocked(CampaignCatalog.CHAPTER1) == i + 1, "%s is stored and unlocks the next level (unlocked %d)" % [IDS[i], fresh.unlocked(CampaignCatalog.CHAPTER1)])
		screen._on_next()
	_ok(screen._title.text == "All levels complete!", "Next after 05 ends the chapter (%s)" % screen._title.text)
	_close(screen)

# ---------------------------------------------------------------- 5: replay

func _replay() -> void:
	var list := await _list()
	for i in list._buttons.size():
		_ok(not list._buttons[i].disabled and list._buttons[i].text.contains("/3 stars"), "after the chapter level %d is open with its stars (%s)" % [i + 1, list._buttons[i].text])
	list._buttons[1].pressed.emit()
	_close(list)
	var screen := await _open()
	_ok(screen._index == 1, "replay opens the chosen level 02 (%d)" % screen._index)
	for move in _solution(screen._definition):
		await _commit(screen, move)
	_ok(screen._session.is_won() and ProgressStore.open(CH1, 0).unlocked(CampaignCatalog.CHAPTER1) == 5, "a replayed win keeps the chapter fully unlocked")
	_routes.clear()
	screen._on_levels()
	_ok(_routes == [GameRoute.CHAPTER1_SCENE], "Levels on a Chapter 1 screen returns to the Chapter 1 list (%s)" % [_routes])
	_close(screen)

# ---------------------------------------------------------------- helpers

func _list() -> Control:
	var node: Control = load(GameRoute.CHAPTER1_SCENE).instantiate()
	root.add_child(node)
	while not node.is_node_ready():
		await process_frame
	return node

func _open() -> Control:
	var node: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(node)
	while not node.is_node_ready():
		await process_frame
	return node

func _close(node: Control) -> void:
	root.remove_child(node)
	node.free()

func _settle(screen: Control) -> void:
	var frames := 0
	while screen._session.input_locked and frames < MAX_FRAMES:
		screen._board._process(DT)
		screen._process(DT)
		frames += 1
	await process_frame

func _commit(screen: Control, action: PuzzleAction) -> void:
	var fresh: PuzzleAction = null
	for item in PuzzleEngine.legal_actions(screen._definition, screen._session.state, action.piece_id):
		var a := item as PuzzleAction
		if a.kind == action.kind and a.direction == action.direction and a.landing == action.landing:
			fresh = a
	_ok(fresh != null, "step %s %s is legal" % [action.piece_id, action.direction])
	if fresh == null:
		return
	screen._on_commit(fresh)
	await _settle(screen)

## The authored solution as engine actions from the initial state.
func _solution(defn: Dictionary) -> Array:
	var out: Array = []
	var state := PuzzleState.from_definition(defn)
	for step in defn.get("authored_metrics", {}).get("solution", []):
		var found: PuzzleAction = null
		for item in PuzzleEngine.legal_actions(defn, state, str(step[0])):
			var a := item as PuzzleAction
			if str(step[1]) == "exit":
				if a.kind == PuzzleAction.EXIT:
					found = a
			elif a.kind == PuzzleAction.MOVE and a.direction == str(step[1]) and a.landing == Vector2i(int(step[2][0]), int(step[2][1])):
				found = a
		if found == null:
			_ok(false, "authored step %s is legal" % [step])
			return out
		out.append(found)
		state = PuzzleEngine.transition(state, found, defn)["next_state"]
	return out

func _find_button(n: Node, text: String) -> Button:
	if n is Button and (n as Button).text == text:
		return n
	for child in n.get_children():
		var found := _find_button(child, text)
		if found != null:
			return found
	return null

## name -> md5 for every file in user:// (recursively), except Godot's own logs/.
func _user_digest() -> Array:
	var out: Array = []
	_walk("user://", out)
	out.sort()
	return out

func _walk(dir: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		var path := dir.path_join(f)
		out.append("%s=%s" % [path, FileAccess.get_md5(path)])
	for d in DirAccess.get_directories_at(dir):
		var sub := dir.path_join(d)
		if sub == "user://logs":
			continue
		_walk(sub, out)

## Deletes one of this test's own folders (flat: no subfolders are ever created there).
func _remove_dir(dir: String) -> void:
	assert(dir.begins_with("user://ch1_test_"), "only test-only folders may be deleted")
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + f))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dir.trim_suffix("/")))
