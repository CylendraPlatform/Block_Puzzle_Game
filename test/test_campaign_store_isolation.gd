extends SceneTree
## R3-01 Commercial Store Isolation & Durable Progress Semantics tests (R3-IR-002, R3-IR-003, SRC-001).
##   godot --headless --path . --script res://test/test_campaign_store_isolation.gd

const ROOT := "user://r301_store_test/"
var _fails := 0

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
		_fails += 1

func _rm_tree(path: String) -> void:
	var abs_p := ProjectSettings.globalize_path(path)
	if not DirAccess.dir_exists_absolute(abs_p):
		return
	for d in DirAccess.get_directories_at(abs_p):
		_rm_tree(path.path_join(d) + "/")
	for f in DirAccess.get_files_at(abs_p):
		DirAccess.remove_absolute(abs_p.path_join(f))
	DirAccess.remove_absolute(abs_p)

func _initialize() -> void:
	print("== test_campaign_store_isolation ==")
	_run()

func _run() -> void:
	_rm_tree(ROOT)
	_feature_flag_default()
	_pre_load_isolation_and_no_classic_migration()
	_store_dir_failure_fails_closed()
	_failed_write_does_not_mutate_unlocks()
	_cold_reopen_after_every_fault_step()
	_unresolved_tmp_cleanup_failure_and_corrupt_recovery()
	_stale_store_conflict_fails_closed()
	_same_seq_inconsistent_and_store_ownership()
	_ambiguous_after_rename_resolved_from_disk()
	_backup_recovery_and_read_only()
	await _gamescreen_never_falls_back_to_classic()
	_rm_tree(ROOT)
	print("== done: %d failure(s) ==" % _fails)
	quit(1 if _fails > 0 else 0)

func _feature_flag_default() -> void:
	_ok(not bool(ProjectSettings.get_setting("gameplay/commercial_campaign", true)), "gameplay/commercial_campaign defaults to false")
	_ok(str(ProjectSettings.get_setting("gameplay/engine", "")) == "legacy", "gameplay/engine remains 'legacy'")

func _pre_load_isolation_and_no_classic_migration() -> void:
	var classic_dir := ROOT + "classic_root/"
	var camp_dir := ROOT + "campaign/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(classic_dir))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(camp_dir))

	# Seed a legacy progress.save inside camp_dir to prove migrate_v1=false ignores it
	var legacy_seed := FileAccess.open(camp_dir + "progress.save", FileAccess.WRITE)
	legacy_seed.store_string('{"unlocked": 42, "stars": {"1": 3}}')
	legacy_seed.close()

	var s := ProgressStore.open_configured(camp_dir, {
		"classic_count": 0,
		"dual_write_v1": false,
		"migrate_v1": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	_ok(not s.dual_write_v1, "dual_write_v1 is false before/after load")
	_ok(s.unlocked(CampaignCatalog.COMMERCIAL) == 0, "commercial unlocked starts at 0")
	_ok(not s.campaigns.has(CampaignCatalog.CLASSIC), "commercial store does not populate Classic campaign")
	_ok(not s.campaigns.has(CampaignCatalog.CHAPTER1), "commercial store does not populate dev Chapter 1 campaign")

	var res := s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-01", 0, 2)
	_ok(bool(res.get("ok", false)), "confirmed completion succeeds")
	_ok(int(res.get("v1", 0)) == -1, "no v1 dual-write performed (v1 == -1)")
	_ok(FileAccess.file_exists(camp_dir + "progress_v2.save"), "progress_v2.save written in campaign dir")
	_ok(not FileAccess.file_exists(classic_dir + "progress_v2.save"), "Classic root progress_v2.save untouched")

func _store_dir_failure_fails_closed() -> void:
	var old_dir := GameLaunch.campaign_store_dir
	# Point campaign_store_dir at an existing regular file so make_dir_recursive fails
	var blocker := ROOT + "file_blocker"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var f := FileAccess.open(blocker, FileAccess.WRITE)
	f.store_string("not a dir")
	f.close()
	GameLaunch.campaign_store_dir = blocker + "/sub/"
	var prog := get_root().get_node("Progress")
	var st = prog.store_for(CampaignCatalog.COMMERCIAL)
	_ok(st == null, "Progress.store_for(COMMERCIAL) returns null when dir creation fails")
	_ok(prog.store_for("unknown_campaign_xyz") == null, "Progress.store_for(unknown) returns null")
	GameLaunch.campaign_store_dir = old_dir

func _failed_write_does_not_mutate_unlocks() -> void:
	var d := ROOT + "fail_write/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	var s := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	_ok(bool(s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-01", 0, 2)["ok"]), "initial ch1-01 save ok")
	for step in ["open", "mid_tmp", "after_tmp", "mid_backup", "after_backup"]:
		s._crash_at = "progress_v2.save:" + step
		var r := s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-02", 1, 3)
		s._crash_at = ""
		_ok(not bool(r.get("ok", true)), "fault at %s fails confirmed completion" % step)
		_ok(s.stars(CampaignCatalog.COMMERCIAL, "ch1-02") == 0, "fault at %s rolls back in-memory ch1-02 stars" % step)
		_ok(s.unlocked(CampaignCatalog.COMMERCIAL) == 1, "fault at %s preserves unlocked == 1" % step)
	# Retry succeeds after clearing fault
	var retry := s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-02", 1, 3)
	_ok(bool(retry.get("ok", false)) and s.stars(CampaignCatalog.COMMERCIAL, "ch1-02") == 3, "retry succeeds cleanly")

func _cold_reopen_after_every_fault_step() -> void:
	var chs := [
		{
			"id": "ch-01", "order": 0, "title": "Chapter 1",
			"levels": [
				{"id": "ch1-01", "mandatory": true},
				{"id": "ch1-02", "mandatory": true},
				{"id": "ch1-03", "mandatory": true},
			]
		}
	]
	for step in ["open", "mid_tmp", "after_tmp", "mid_backup", "after_backup", "after_rename"]:
		var d: String = ROOT + "cold_" + str(step) + "/"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
		var s := ProgressStore.open_configured(d, {
			"classic_count": 0, "dual_write_v1": false, "migrate_v1": false,
			"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
		})
		_ok(bool(s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-01", 0, 2)["ok"]), "cold[%s]: initial ch1-01 committed" % step)
		var init_seq := s.seq
		s._crash_at = "progress_v2.save:" + step
		var r := s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-02", 1, 3)
		s._crash_at = ""

		var reopened := ProgressStore.open_configured(d, {
			"classic_count": 0, "dual_write_v1": false, "migrate_v1": false,
			"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
		})
		if step == "after_rename":
			_ok(bool(r.get("ok", false)) and str(r.get("status", "")) == "saved", "cold[after_rename]: confirmed saved")
			_ok(reopened.stars(CampaignCatalog.COMMERCIAL, "ch1-02") == 3, "cold[after_rename]: reopened has ch1-02")
			_ok(reopened.seq == init_seq + 1, "cold[after_rename]: reopened seq incremented")
			_ok(CampaignProgress.is_level_playable(reopened, CampaignCatalog.COMMERCIAL, chs, "ch1-03"), "cold[after_rename]: ch1-03 playable")
		else:
			_ok(not bool(r.get("ok", true)) and str(r.get("status", "")) == "failed", "cold[%s]: transaction reported failed" % step)
			_ok(s.stars(CampaignCatalog.COMMERCIAL, "ch1-02") == 0 and s.seq == init_seq, "cold[%s]: in-memory rolled back" % step)
			_ok(not FileAccess.file_exists(d + "progress_v2.save.tmp") or step == "mid_tmp", "cold[%s]: no valid aborted .tmp left to hijack reopen" % step)
			_ok(reopened.stars(CampaignCatalog.COMMERCIAL, "ch1-02") == 0, "cold[%s]: reopened store does NOT unlock ch1-02" % step)
			_ok(reopened.seq == init_seq, "cold[%s]: reopened seq == init_seq (%d)" % [step, init_seq])
			_ok(not CampaignProgress.is_level_playable(reopened, CampaignCatalog.COMMERCIAL, chs, "ch1-03"), "cold[%s]: ch1-03 remains locked on reopen" % step)

func _stale_store_conflict_fails_closed() -> void:
	var d := ROOT + "stale_conflict/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	var s1 := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	_ok(bool(s1.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-01", 0, 2)["ok"]), "stale: s1 commits ch1-01")
	var s2 := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	_ok(bool(s2.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-02", 1, 3)["ok"]), "stale: s2 commits ch1-02")
	# s1 is now stale (seq=1 vs disk seq=2)
	var stale_res := s1.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-03", 2, 3)
	_ok(not bool(stale_res.get("ok", true)), "stale: s1 write rejected")
	_ok(str(stale_res.get("status", "")) == "stale_conflict", "stale: status == stale_conflict")
	_ok(s1.read_only, "stale: s1 fails closed (read_only)")
	var check := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false, "recover_tmp": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	_ok(check.stars(CampaignCatalog.COMMERCIAL, "ch1-02") == 3 and check.stars(CampaignCatalog.COMMERCIAL, "ch1-03") == 0, "stale: s2 progress preserved, s1 write did not clobber")

func _unresolved_tmp_cleanup_failure_and_corrupt_recovery() -> void:
	var d := ROOT + "unresolved_tmp/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	var s := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false, "recover_tmp": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	_ok(bool(s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-01", 0, 2)["ok"]), "unresolved: ch1-01 committed")
	s._crash_at = "progress_v2.save:after_tmp"
	s._fail_tmp_cleanup = true
	var r := s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-02", 1, 3)
	s._crash_at = ""
	s._fail_tmp_cleanup = false
	_ok(not bool(r.get("ok", true)) and str(r.get("status", "")) == "unresolved", "unresolved: cleanup failure returns status='unresolved'")
	_ok(s.read_only, "unresolved: store fails closed (read_only=true)")
	_ok(FileAccess.file_exists(d + "progress_v2.save.tmp"), "unresolved: .tmp still exists on disk")

	# Reopen with commercial policy (recover_tmp=false): .tmp must NOT be promoted!
	var reopened := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false, "recover_tmp": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	_ok(reopened.stars(CampaignCatalog.COMMERCIAL, "ch1-01") == 2, "unresolved reopen: committed ch1-01 preserved")
	_ok(reopened.stars(CampaignCatalog.COMMERCIAL, "ch1-02") == 0, "unresolved reopen: unconfirmed .tmp ch1-02 NOT authorized")

	# Corrupt primary + valid .bak -> recovers .bak, ignores .tmp
	reopened.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-02", 1, 2)
	reopened.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-03", 2, 3)
	var pf := FileAccess.open(d + "progress_v2.save", FileAccess.WRITE)
	pf.store_string("{corrupt_primary")
	pf.close()
	var rec := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false, "recover_tmp": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	_ok(rec.load_source == "backup" and rec.stars(CampaignCatalog.COMMERCIAL, "ch1-02") == 2, "commercial corrupt primary recovers committed .bak")

func _same_seq_inconsistent_and_store_ownership() -> void:
	var d := ROOT + "same_seq_ownership/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	var s1 := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false, "recover_tmp": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	s1.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-01", 0, 2)
	var s2 := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false, "recover_tmp": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	# Mutate s1 in memory (not via s2) or overwrite s1's ch1-01 with different stars at same seq via fresh store?
	# Simulate same seq on disk with different state by having s2 record ch1-02 at seq=2, while s1 manually has seq=2 with ch1-03
	s2.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-02", 1, 3)
	s1.seq = s2.seq
	var res := s1.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-03", 2, 3)
	_ok(not bool(res.get("ok", true)) and str(res.get("status", "")) == "stale_conflict", "same-seq inconsistent disk state triggers stale_conflict")
	_ok(s1.read_only, "same-seq conflict sets read_only=true")

	# Store ownership via Progress autoload
	var old_dir := GameLaunch.campaign_store_dir
	GameLaunch.campaign_store_dir = ROOT + "owned_camp/"
	var prog := get_root().get_node("Progress")
	prog.reset_commercial_store()
	var inst1 = prog.store_for(CampaignCatalog.COMMERCIAL)
	var inst2 = prog.store_for(CampaignCatalog.COMMERCIAL)
	_ok(inst1 != null and inst1 == inst2, "Progress.store_for(COMMERCIAL) returns single authoritative instance")
	GameLaunch.campaign_store_dir = old_dir
	prog.reset_commercial_store()

func _ambiguous_after_rename_resolved_from_disk() -> void:
	var d := ROOT + "after_rename/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	var s := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	s._crash_at = "progress_v2.save:after_rename"
	var r := s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-01", 0, 3)
	s._crash_at = ""
	# after_rename renamed tmp onto primary before read-back check failed -> disk HAS ch1-01!
	_ok(bool(r.get("ok", false)), "after_rename resolved as durable because persisted primary contains completion")
	_ok(s.stars(CampaignCatalog.COMMERCIAL, "ch1-01") == 3, "in-memory stars match persisted disk state")

func _backup_recovery_and_read_only() -> void:
	var d := ROOT + "bak_ro/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	var s := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-01", 0, 2)
	s.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-02", 1, 3)
	# Corrupt primary -> recovers .bak (ch1-01)
	var f := FileAccess.open(d + "progress_v2.save", FileAccess.WRITE)
	f.store_string("{corrupt")
	f.close()
	var rec := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	_ok(rec.load_source == "backup" and rec.stars(CampaignCatalog.COMMERCIAL, "ch1-01") == 2, "backup recovery restores valid .bak")

	# Newer save_version -> read_only, record_confirmed_completion refuses
	var nv := FileAccess.open(d + "progress_v2.save", FileAccess.WRITE)
	nv.store_string('{"save_version": 99, "seq": 5, "campaigns": {"campaign": {"unlocked": 1, "stars": {"ch1-01": 3}}}}')
	nv.close()
	var ro := ProgressStore.open_configured(d, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false,
		"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
	})
	_ok(ro.read_only and ro.load_source == "newer_version", "newer save_version opens read_only")
	var ro_res := ro.record_confirmed_completion(CampaignCatalog.COMMERCIAL, "ch1-02", 1, 3)
	_ok(not bool(ro_res.get("ok", true)) and ro.stars(CampaignCatalog.COMMERCIAL, "ch1-02") == 0, "read_only refuses completion and does not mutate stars")

func _gamescreen_never_falls_back_to_classic() -> void:
	var blocker := ROOT + "gs_blocker"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var f := FileAccess.open(blocker, FileAccess.WRITE)
	f.store_string("block")
	f.close()
	var old_dir := GameLaunch.campaign_store_dir
	var old_flag := bool(ProjectSettings.get_setting(GameRoute.COMMERCIAL_SETTING, false))
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, true)
	GameLaunch.campaign_store_dir = blocker + "/sub/"
	get_root().get_node("Progress").reset_commercial_store()
	GameLaunch.commercial("ch1-01")
	var gs: Node = load("res://scenes/GameScreen.tscn").instantiate()
	get_root().add_child(gs)
	while not gs.is_node_ready():
		await process_frame
	_ok(gs._campaign == CampaignCatalog.COMMERCIAL, "GameScreen captured COMMERCIAL campaign")
	_ok(gs._store() == null, "GameScreen._store() is null when commercial store fails (no Classic fallback)")
	_ok(gs._session == null, "GameScreen fails closed with _session == null")
	_ok(gs._title.text == "Campaign storage unavailable", "GameScreen shows storage unavailable title")
	get_root().remove_child(gs)
	gs.free()
	ProjectSettings.set_setting(GameRoute.COMMERCIAL_SETTING, old_flag)
	GameLaunch.campaign_store_dir = old_dir
	get_root().get_node("Progress").reset_commercial_store()
