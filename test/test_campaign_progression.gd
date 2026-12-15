extends SceneTree
## R3-01 Commercial Campaign Progression Policy tests (R3-IR-001).
##   godot --headless --path . --script res://test/test_campaign_progression.gd

const TEST_DIR := "user://r301_prog_test/"
var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
		_fails += 1

func _rm_dir(path: String) -> void:
	var abs_p := ProjectSettings.globalize_path(path)
	if DirAccess.dir_exists_absolute(abs_p):
		for f in DirAccess.get_files_at(abs_p):
			DirAccess.remove_absolute(abs_p.path_join(f))
		DirAccess.remove_absolute(abs_p)

func _chapters_fixture() -> Array:
	return [
		{
			"id": "ch-01", "order": 0, "title": "Chapter 1",
			"levels": [
				{"id": "c1-m1", "mandatory": true},
				{"id": "c1-opt", "mandatory": false},
				{"id": "c1-m2", "mandatory": true},
			]
		},
		{
			"id": "ch-02", "order": 1, "title": "Chapter 2",
			"levels": [
				{"id": "c2-m1", "mandatory": true},
				{"id": "c2-m2", "mandatory": true},
			]
		},
	]

func _open_store() -> ProgressStore:
	_rm_dir(TEST_DIR)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	return ProgressStore.open_configured(TEST_DIR, {
		"classic_count": 0,
		"dual_write_v1": false,
		"migrate_v1": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})

func _initialize() -> void:
	print("== test_campaign_progression ==")
	_progression_cases()
	_rm_dir(TEST_DIR)
	print("== done: %d failure(s) ==" % _fails)
	quit(1 if _fails > 0 else 0)

func _progression_cases() -> void:
	var chs := _chapters_fixture()
	var s := _open_store()
	var cid := CampaignCatalog.COMMERCIAL

	# 1. Fresh campaign
	_ok(CampaignProgress.is_chapter_unlocked(s, cid, chs, "ch-01"), "fresh: ch-01 unlocked")
	_ok(not CampaignProgress.is_chapter_unlocked(s, cid, chs, "ch-02"), "fresh: ch-02 locked")
	_ok(CampaignProgress.is_level_playable(s, cid, chs, "c1-m1"), "fresh: c1-m1 playable")
	_ok(not CampaignProgress.is_level_playable(s, cid, chs, "c1-opt"), "fresh: c1-opt locked until c1-m1")
	_ok(not CampaignProgress.is_level_playable(s, cid, chs, "c1-m2"), "fresh: c1-m2 locked")
	_ok(CampaignProgress.resume_level_id(s, cid, chs) == "c1-m1", "fresh: resume points to c1-m1")

	# 2. First mandatory completion -> unlocks optional AND next mandatory!
	s.record_confirmed_completion(cid, "c1-m1", 0, 1)
	_ok(CampaignProgress.is_level_playable(s, cid, chs, "c1-opt"), "after c1-m1: optional c1-opt playable")
	_ok(CampaignProgress.is_level_playable(s, cid, chs, "c1-m2"), "after c1-m1: mandatory c1-m2 playable (not blocked by optional)")
	# 3. Resume prioritizes next required playable level, not optional unfinished content
	_ok(CampaignProgress.resume_level_id(s, cid, chs) == "c1-m2", "resume prioritizes c1-m2 over unfinished optional c1-opt")

	# 4. Complete c1-m2 skipping optional -> Chapter 2 unlocks with 1 star (no star threshold, OI-4)
	s.record_confirmed_completion(cid, "c1-m2", 2, 1)
	_ok(CampaignProgress.is_chapter_unlocked(s, cid, chs, "ch-02"), "ch-02 unlocks without optional completion and with 1-star clears")
	_ok(CampaignProgress.is_level_playable(s, cid, chs, "c2-m1"), "c2-m1 playable after ch-01 mandatory complete")
	_ok(CampaignProgress.resume_level_id(s, cid, chs) == "c2-m1", "resume advances to c2-m1")

	# 5. Optional level replay & completed-level replay preserve best-ever stars
	s.record_confirmed_completion(cid, "c1-opt", 1, 3)
	_ok(s.stars(cid, "c1-opt") == 3, "optional c1-opt earned 3 stars")
	s.record_confirmed_completion(cid, "c1-opt", 1, 1)
	_ok(s.stars(cid, "c1-opt") == 3, "replaying c1-opt with 1 star preserves best-ever 3 stars")
	_ok(CampaignProgress.is_level_playable(s, cid, chs, "c1-m1"), "completed c1-m1 remains replayable")

	# 6. Stable IDs after optional insertion / reordering
	var reordered := [
		{
			"id": "ch-01", "order": 0, "title": "Chapter 1",
			"levels": [
				{"id": "c1-m1", "mandatory": true},
				{"id": "c1-new-opt", "mandatory": false},
				{"id": "c1-opt", "mandatory": false},
				{"id": "c1-m2", "mandatory": true},
			]
		},
		chs[1],
	]
	_ok(s.stars(cid, "c1-m2") == 1, "c1-m2 stars preserved after optional insertion")
	_ok(CampaignProgress.is_chapter_unlocked(s, cid, reordered, "ch-02"), "ch-02 remains unlocked after optional insertion")
	_ok(CampaignProgress.is_level_playable(s, cid, reordered, "c1-opt"), "completed c1-opt remains replayable after insertion")

	# 7. Invalid chapter or level identifiers (no index clamping)
	_ok(not CampaignProgress.is_chapter_unlocked(s, cid, chs, "ch-999"), "unknown chapter returns false")
	_ok(not CampaignProgress.is_level_playable(s, cid, chs, "unknown-level"), "unknown level returns false")
	_ok(not CampaignProgress.is_level_playable(s, cid, chs, ""), "empty level id returns false")
	_ok(not CampaignProgress.is_level_playable(s, cid, chs, "c2-m2"), "locked c2-m2 returns false")

	# 8. All mandatory levels completed
	s.record_confirmed_completion(cid, "c2-m1", 3, 2)
	s.record_confirmed_completion(cid, "c2-m2", 4, 3)
	_ok(CampaignProgress.all_mandatory_completed(s, cid, chs), "all mandatory levels completed")
	_ok(CampaignProgress.resume_level_id(s, cid, chs) == "c2-m2", "resume when all complete points to last mandatory level")

	# 9. R301-F04: Stable-ID replay when new mandatory level locks chapter 2
	var s2 := _open_store()
	s2.record_confirmed_completion(cid, "c1-m1", 0, 2)
	s2.record_confirmed_completion(cid, "c1-m2", 2, 2)
	s2.record_confirmed_completion(cid, "c2-m1", 3, 2)
	var inserted_mandatory := [
		{
			"id": "ch-01", "order": 0, "title": "Chapter 1",
			"levels": [
				{"id": "c1-m1", "mandatory": true},
				{"id": "c1-new-req", "mandatory": true},
				{"id": "c1-m2", "mandatory": true},
			]
		},
		chs[1],
	]
	_ok(not CampaignProgress.is_chapter_unlocked(s2, cid, inserted_mandatory, "ch-02"), "F04: ch-02 locked after new mandatory level inserted in ch-01")
	_ok(CampaignProgress.is_level_playable(s2, cid, inserted_mandatory, "c2-m1"), "F04: previously completed c2-m1 remains replayable even when ch-02 is locked")
	_ok(not CampaignProgress.is_level_playable(s2, cid, inserted_mandatory, "c2-m2"), "F04: uncompleted c2-m2 remains locked")
	_ok(CampaignProgress.resume_level_id(s2, cid, inserted_mandatory) == "c1-new-req", "F04: resume points to newly inserted mandatory c1-new-req")

	# 10. R301-F04: Chapter reordering preserves completed replay, removed ID returns false
	var reordered_ch := [chs[1], chs[0]]
	_ok(CampaignProgress.is_level_playable(s2, cid, reordered_ch, "c1-m1"), "F04: completed c1-m1 replayable after chapter reorder")
	_ok(not CampaignProgress.is_level_playable(s2, cid, reordered_ch, "removed-id"), "F04: removed/unknown level ID returns false")
