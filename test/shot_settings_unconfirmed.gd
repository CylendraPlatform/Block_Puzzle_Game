extends SceneTree
## R1-F02 windowed QA (not in CI: needs a window). Opens the real Settings screen in a debug
## build, presses its purchase-simulation button with the entitlement save interrupted after the
## rename, then retries. Saves what the player sees to build/qa/r1_f02/ and checks the button.
## The IAP autoload is pointed at a test-only file; user://entitlements.save is never written.
## Run: Godot_v4.7.2-stable_win64_console.exe --path . --script res://test/shot_settings_unconfirmed.gd

const SANDBOX := "user://r1_shot/entitlements.save"
const SIZE := Vector2i(720, 1280)
var _fails := 0
var _out := ""

func _initialize() -> void:
	_run()

func _run() -> void:
	# Same window setup as shot_gp1_route: no content scaling, a fixed phone-sized window.
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	# On desktop SafeArea would read the monitor's safe area; simulate a phone with no insets.
	SafeArea.use_simulation = true
	SafeArea.simulate_insets = Vector4.ZERO
	root.size = SIZE
	DisplayServer.window_set_size(SIZE)
	for _i in 10:
		await process_frame
		if root.get_visible_rect().size == Vector2(SIZE):
			break
	_out = ProjectSettings.globalize_path("res://build/qa/r1_f02")
	DirAccess.make_dir_recursive_absolute(_out)
	DirAccess.make_dir_recursive_absolute("user://r1_shot")
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SANDBOX + suffix))
	var iap := root.get_node("IAP")
	var real_path: String = iap.save_path
	iap.load_from(SANDBOX)
	change_scene_to_file("res://scenes/SettingsScreen.tscn")
	var ui: Control = null
	for _w in 120:
		await process_frame
		if current_scene != null and current_scene.is_node_ready():
			ui = current_scene as Control
			break
	var button: Button = ui._shop_button if ui != null else null
	if button == null:
		print("  FAIL  the Settings screen did not open with a purchase-simulation button")
		quit(1)
		return
	await _shot("1_before.png", button, "Simulate", false)
	iap.fault = "after_rename"
	button.pressed.emit()
	await _shot("2_unconfirmed_after_rename.png", button, "Not saved: retry", false)
	iap.fault = ""
	button.pressed.emit()
	await _shot("3_confirmed_retry.png", button, "Test-owned", true)
	unload_current_scene()
	iap.load_from(real_path)
	for suffix in ["", ".bak", ".tmp"]:  # test-only sandbox; never user://entitlements.save
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SANDBOX + suffix))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://r1_shot"))
	print("== done: %d failure(s); screenshots in %s ==" % [_fails, _out])
	quit(mini(_fails, 255))

func _shot(file: String, button: Button, text: String, disabled: bool) -> void:
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var saved := img != null and img.save_png(_out.path_join(file)) == OK
	# The picture must really show the button: its area is not one flat colour (a blank frame is).
	var rect := Rect2i(button.get_global_rect()).intersection(Rect2i(Vector2i.ZERO, img.get_size())) if img != null else Rect2i()
	var drawn := rect.has_area() and not img.get_region(rect).is_invisible() and _colours(img.get_region(rect)) > 1
	var ok := saved and drawn and button.is_visible_in_tree() and button.text == text and button.disabled == disabled
	print("  %s  %s: button '%s' disabled=%s visible=%s drawn=%s saved=%s" % ["PASS" if ok else "FAIL", file, button.text, button.disabled, button.is_visible_in_tree(), drawn, saved])
	if not ok:
		_fails += 1

## Distinct colours in a region, sampled on a grid (enough to tell a drawn button from a blank frame).
func _colours(img: Image) -> int:
	var seen := {}
	for y in range(0, img.get_height(), 4):
		for x in range(0, img.get_width(), 4):
			seen[img.get_pixel(x, y).to_html()] = true
	return seen.size()
