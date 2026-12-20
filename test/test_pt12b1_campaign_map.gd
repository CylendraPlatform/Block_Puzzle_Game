extends SceneTree
## PT-12B1: Verify CampaignMap sticky world index and World 4-6 title pill sizing.

var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  %s" % msg)
	else:
		_fails += 1
		print("  FAIL  %s" % msg)

func _initialize() -> void:
	print("== test_pt12b1_campaign_map ==")
	_run()

func _run() -> void:
	var prev_comm: bool = bool(ProjectSettings.get_setting(GameRoute.COMMERCIAL_SETTING, false))
	var prev_pt08: Variant = ProjectSettings.get_setting("gameplay/pt08_campaign_enabled", false)
	var prev_diag: Variant = ProjectSettings.get_setting("gameplay/pt08_diag_open", false)
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, true)
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", true)
	ProjectSettings.set_setting("gameplay/pt08_diag_open", true)

	await process_frame
	var cmap_scene: PackedScene = load("res://scenes/CampaignMap.tscn")
	var cmap := cmap_scene.instantiate()
	get_root().add_child(cmap)
	await process_frame

	# Switch to World 4 (index 3) and simulate launching a31
	cmap._switch_world(3)
	_ok(cmap._world_idx == 3, "Switched to World 4 (idx 3)")
	var title4: String = cmap._world_title_lbl.text
	_ok(title4.length() <= 24 and title4 == "Bottleneck Mastery", "World 4 concise title fits pill (%s)" % title4)
	_ok(cmap._world_title_lbl.autowrap_mode != TextServer.AUTOWRAP_OFF, "World title label has autowrap enabled")

	# Simulate _on_level_pressed updating sticky world index, then instantiating a fresh CampaignMap
	cmap._sticky_world_idx = 3
	cmap.queue_free()
	await process_frame

	var cmap2 := cmap_scene.instantiate()
	get_root().add_child(cmap2)
	await process_frame
	_ok(cmap2._world_idx == 3, "Fresh CampaignMap restores World 4 (idx 3) after level return")

	# Simulate Back to Main Menu clearing sticky index
	cmap2._sticky_world_idx = -1
	cmap2.queue_free()
	await process_frame

	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, prev_comm)
	ProjectSettings.set_setting("gameplay/pt08_campaign_enabled", prev_pt08)
	ProjectSettings.set_setting("gameplay/pt08_diag_open", prev_diag)
	print("== done: %d failure(s) ==" % _fails)
	quit(1 if _fails > 0 else 0)
