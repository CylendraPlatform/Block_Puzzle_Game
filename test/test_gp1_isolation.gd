extends SceneTree
## GP-1 step 2d: the Gate Prototype route is isolated from Classic and from player progress.
##   1. the menu shows "Gate Prototype" only in dev mode; it opens GameScreen in GATE_PROTO and the
##      next GameScreen opens Classic again (launch context is taken once);
##   2. GATE_PROTO lists A, B and C (not Classic); the screen uses the Carved Pearl skin, the
##      isolated store and the prototype titles; a Classic screen stays unskinned;
##   3. A, B and C are played to a win through GameScreen (switching appearance mid-level and
##      restarting once on the way); each win is stored in the prototype store only;
##   4. the stand-in Classic store receives nothing, every other file in user:// (the real
##      settings.save, gate_proto/ and progress files included) is byte-identical before and after,
##      and only *.save files are written to the prototype store;
##   5. navigation: Play and Levels after Gate Prototype reset the context, Levels on a prototype
##      screen goes to the menu, and every later GameScreen opens Classic on the Classic store.
## Never touches real progress or settings: the prototype store, settings.save and the Classic
## store are redirected to test-only paths for the whole run, and those are deleted at the end.
##   godot --headless --path . --script res://test/test_gp1_isolation.gd

const DT := 0.05
const MAX_FRAMES := 400
const PROTO := "user://gp1_test_proto/"
const SETTINGS := "user://gp1_test_settings.save"
const SENTINEL := "user://gp1_iso_sentinel/"
const CLASSIC_TMP := "user://gp1_iso_classic/"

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
	print("== test_gp1_isolation ==")
	_settings = root.get_node("Settings")
	_progress = root.get_node("Progress")
	var appearance_before: String = _settings.appearance
	var custom_before: Variant = _settings.custom_level
	var selected_before: int = _settings.selected_level
	var store_before: Variant = _progress.store
	var force_before := DevAccess.force
	var proto_dir_before := GameLaunch.proto_store_dir
	var settings_path_before: String = _settings.save_path
	for dir in [PROTO, SENTINEL, CLASSIC_TMP]:
		_remove_dir(dir)
	for suffix in ["", ".bak", ".tmp"]:  # AtomicFile leaves .bak/.tmp beside the file
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS + suffix))
	var before := _user_digest()
	# Redirect every store the route could write to; a leak then lands in a test folder.
	GameLaunch.proto_store_dir = PROTO
	_settings.save_path = SETTINGS
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SENTINEL))
	var sentinel := ProgressStore.open(SENTINEL)
	var sentinel_files := DirAccess.get_files_at(SENTINEL)
	_progress.store = sentinel
	GameRoute.navigate_hook = func(path: String) -> void: _routes.append(path)
	await _menu()
	await _screens()
	_progress.store = sentinel
	# No analytics on the prototype route: capture every event while it is played.
	var analytics := root.get_node("Analytics")
	var sink: Callable = analytics.remote_sink
	var opt_out: bool = _settings.analytics_opt_out
	var events: Array = []
	_settings.analytics_opt_out = false
	analytics.remote_sink = func(ev: Dictionary) -> void: events.append(ev)
	await _play_all()
	analytics.remote_sink = sink
	_settings.analytics_opt_out = opt_out
	_ok(events.is_empty(), "the prototype route logs no analytics events (%d)" % events.size())
	await _navigation(sentinel)
	GameRoute.navigate_hook = Callable()
	DevAccess.force = force_before
	_settings.custom_level = custom_before
	_settings.selected_level = selected_before
	_progress.store = store_before
	var leaked := DirAccess.get_files_at(SENTINEL)
	_ok(leaked == sentinel_files and sentinel.unlocked(CampaignCatalog.GATE_PROTO) == 0, "the Classic store receives nothing from the prototype route (%s)" % ", ".join(leaked))
	var written := DirAccess.get_files_at(PROTO) if DirAccess.dir_exists_absolute(PROTO) else PackedStringArray()
	var only_saves := not written.is_empty()
	for f in written:
		if not (f.ends_with(".save") or f.ends_with(".save.bak") or f.ends_with(".save.tmp")):
			only_saves = false
	_ok(only_saves, "the prototype store holds only save files (%s)" % ", ".join(written))
	# Undo the redirection and delete the test-only paths.
	GameLaunch.proto_store_dir = proto_dir_before
	_settings.save_path = settings_path_before
	_settings.appearance = appearance_before
	for dir in [PROTO, SENTINEL, CLASSIC_TMP]:
		_remove_dir(dir)
	for suffix in ["", ".bak", ".tmp"]:  # AtomicFile leaves .bak/.tmp beside the file
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS + suffix))
	var after := _user_digest()
	_ok(after == before, "every real user:// file (settings.save, gate_proto/, progress) is unchanged")
	if after != before:
		print("    before: ", before, "\n    after:  ", after)
	print("== done: %d check(s), %d failure(s) ==" % [_checks, _fails])
	quit(_fails)

# ---------------------------------------------------------------- 1: menu

func _menu() -> void:
	for dev in [0, 1]:
		DevAccess.force = dev
		var menu: Control = load("res://scenes/MainMenu.tscn").instantiate()
		root.add_child(menu)
		await process_frame
		var button := _find_button(menu, "Gate Prototype")
		_ok((button != null) == (dev == 1), "Gate Prototype button %s in %s mode" % ["shown" if dev == 1 else "hidden", "dev" if dev == 1 else "player"])
		if button != null:
			_routes.clear()
			button.pressed.emit()
			_ok(_routes == [GameRoute.V2_SCENE], "Gate Prototype opens GameScreen (%s)" % [_routes])
			_ok(GameLaunch.campaign == CampaignCatalog.GATE_PROTO, "Gate Prototype sets the GATE_PROTO launch context")
		menu.queue_free()
		await process_frame
	GameLaunch.take()

# ---------------------------------------------------------------- 2: screens

func _screens() -> void:
	var proto: Array = CampaignCatalog.levels(CampaignCatalog.GATE_PROTO)
	var ids := proto.map(func(e): return str(e["id"]))
	_ok(ids == ["proto-a", "proto-b", "proto-c"], "GATE_PROTO lists A, B and C (%s)" % [ids])
	_ok(CampaignCatalog.build(CampaignCatalog.GATE_PROTO)["diagnostics"].is_empty(), "GATE_PROTO builds without diagnostics")
	for entry in CampaignCatalog.levels(CampaignCatalog.CLASSIC):
		if str(entry["id"]).begins_with("proto-"):
			_ok(false, "Classic does not list %s" % entry["id"])
	# Classic screen (isolated temp store): unskinned, Classic list.
	_progress.store = ProgressStore.open(CLASSIC_TMP)
	_settings.custom_level = null
	_settings.selected_level = 0
	var classic := await _open()
	_ok(classic._campaign == CampaignCatalog.CLASSIC and classic._board.skin == null and classic._proto_store == null, "a plain GameScreen opens Classic, unskinned, with the Classic store")
	_close(classic)
	_remove_dir(CLASSIC_TMP)

# ---------------------------------------------------------------- 3: play A, B, C

func _play_all() -> void:
	GameLaunch.gate_proto()
	var screen := await _open()
	_ok(GameLaunch.campaign == CampaignCatalog.CLASSIC, "the launch context resets after GameScreen takes it")
	_ok(screen._campaign == CampaignCatalog.GATE_PROTO and screen._proto_store != null, "the prototype screen uses the isolated store")
	_ok(screen._board.skin != null and screen._board.skin.tokens.id == "carved_pearl", "the prototype board uses the Carved Pearl skin")
	_ok(screen._title.text == "Prototype A — First Door", "title shows the prototype (%s)" % screen._title.text)
	_ok(screen._win_layer.is_greater_than(screen._board.flash_layer()), "the win card is drawn over the board's flash layer")
	for i in 3:
		_ok(screen._index == i, "level %d is open (%d)" % [i, screen._index])
		var entry: Dictionary = screen._entry
		var solution: Array = _solution(screen._definition)
		var step := 0
		for move in solution:
			if i == 1 and step == 1:
				# Mid-level appearance switch: Midnight Glass is not available, so Pearl stays, and
				# the session, moves and undo depth are untouched.
				var moves: int = screen._score.moves
				var depth: int = screen._session.history.size()
				_settings.set_appearance("midnight_glass")
				_ok(screen._board.skin.tokens.id == "carved_pearl" and screen._score.moves == moves and screen._session.history.size() == depth and screen._index == i, "switching appearance mid-level keeps the board on Pearl and the attempt unchanged")
				_settings.set_appearance("carved_pearl")
			if i == 2 and step == 1:
				screen._on_restart()
				_ok(screen._score.moves == 0 and screen._index == i, "Restart reopens C at move 0")
				await _replay(screen, solution, 0)
				break
			await _commit(screen, move)
			step += 1
		_ok(screen._session.is_won(), "%s is won through GameScreen" % entry["id"])
		_ok(screen._win_layer.visible, "%s shows the win card after the win presentation" % entry["id"])
		_ok(screen._save_status == "saved", "%s win is saved (%s)" % [entry["id"], screen._save_status])
		var fresh := ProgressStore.open(PROTO, 0)
		_ok(fresh.stars(CampaignCatalog.GATE_PROTO, str(entry["id"])) >= 1 and fresh.unlocked(CampaignCatalog.GATE_PROTO) >= i + 1, "%s is stored in the prototype store" % entry["id"])
		if i < 2:
			screen._on_next()
	_close(screen)

# ---------------------------------------------------------------- 4: navigation

## After a prototype launch every way back into the game is Classic: Play and Levels on the menu
## clear the prototype context, Levels on a prototype screen goes to the menu (never the Classic
## level select), and each later GameScreen opens Classic on the Classic store.
func _navigation(sentinel: ProgressStore) -> void:
	var force_before := DevAccess.force
	DevAccess.force = 1
	for name in ["Play", "Levels"]:
		var menu: Control = load("res://scenes/MainMenu.tscn").instantiate()
		root.add_child(menu)
		await process_frame
		var proto := _find_button(menu, "Gate Prototype")
		var target := _find_button(menu, name)
		_ok(proto != null and target != null, "the dev menu shows Gate Prototype and %s" % name)
		if proto == null or target == null:
			menu.queue_free()
			continue
		proto.pressed.emit()
		_ok(GameLaunch.campaign == CampaignCatalog.GATE_PROTO, "Gate Prototype sets the prototype context before %s" % name)
		_routes.clear()
		target.pressed.emit()
		var want := GameRoute.game_scene() if name == "Play" else GameRoute.LEVELS_SCENE
		_ok(_routes == [want], "%s after Gate Prototype goes to %s (%s)" % [name, want.get_file(), _routes])
		_ok(GameLaunch.campaign == CampaignCatalog.CLASSIC, "%s after Gate Prototype resets the launch context to Classic" % name)
		menu.queue_free()
		await process_frame
		_settings.custom_level = null
		_settings.selected_level = -1 if name == "Play" else 0   # the level select picks a level
		await _classic_launch("after %s" % name, sentinel)
	# Levels on an active prototype screen.
	GameLaunch.gate_proto()
	var screen := await _open()
	_ok(screen._campaign == CampaignCatalog.GATE_PROTO, "a prototype screen is open")
	_routes.clear()
	screen._on_levels()
	_ok(_routes == [GameRoute.MENU_SCENE], "Levels on a prototype screen goes to the menu, not the Classic level select (%s)" % [_routes])
	_close(screen)
	await _classic_launch("after Levels on a prototype screen", sentinel)
	DevAccess.force = force_before

## The next GameScreen is Classic: Classic context, no skin, the Classic store and level list,
## and opening it records nothing.
func _classic_launch(tag: String, sentinel: ProgressStore) -> void:
	var unlocked := sentinel.unlocked(CampaignCatalog.CLASSIC)
	var screen := await _open()
	_ok(screen._campaign == CampaignCatalog.CLASSIC and screen._proto_store == null and screen._board.skin == null, "%s: the next GameScreen opens Classic, unskinned" % tag)
	_ok(screen._store() == sentinel and screen._entries == CampaignCatalog.levels(CampaignCatalog.CLASSIC) and not str(screen._entry.get("id", "")).begins_with("proto-"), "%s: it uses the Classic store and the Classic levels (%s)" % [tag, screen._entry.get("id", "")])
	_close(screen)
	_ok(sentinel.unlocked(CampaignCatalog.CLASSIC) == unlocked and sentinel.unlocked(CampaignCatalog.GATE_PROTO) == 0, "%s: Classic progress unchanged, no prototype progress in it" % tag)

func _replay(screen: Control, solution: Array, from: int) -> void:
	for k in range(from, solution.size()):
		await _commit(screen, solution[k])

func _commit(screen: Control, action: PuzzleAction) -> void:
	var fresh: PuzzleAction = null
	for item in PuzzleEngine.legal_actions(screen._definition, screen._session.state, action.piece_id):
		var a := item as PuzzleAction
		if a.kind == action.kind and a.direction == action.direction and a.landing == action.landing:
			fresh = a
	_ok(fresh != null, "solution step %s %s is legal" % [action.piece_id, action.direction])
	if fresh == null:
		return
	screen._on_commit(fresh)
	var frames := 0
	while screen._session.input_locked and frames < MAX_FRAMES:
		screen._board._process(DT)
		screen._process(DT)
		frames += 1
	_ok(frames < MAX_FRAMES, "the board unlocks after %s %s" % [action.piece_id, action.direction])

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

# ---------------------------------------------------------------- helpers

func _open() -> Control:
	var node: Control = load(GameRoute.V2_SCENE).instantiate()
	root.add_child(node)
	while not node.is_node_ready():
		await process_frame
	return node

func _close(node: Control) -> void:
	root.remove_child(node)
	node.free()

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
	assert(dir.begins_with("user://gp1_"), "only test-only folders may be deleted")
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + f))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dir.trim_suffix("/")))
