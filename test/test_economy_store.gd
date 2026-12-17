extends SceneTree
## PT-03 EconomyStore, RewardEngine, Fault-Injection, and Booster TDD suite.

var _fails := 0
var _fake_ms := 10000

func _ok(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS  ", msg)
	else:
		print("  FAIL  ", msg)
		_fails += 1

func _rm_tree(abs_dir: String) -> void:
	if not DirAccess.dir_exists_absolute(abs_dir):
		return
	var d := DirAccess.open(abs_dir)
	if d == null:
		return
	d.list_dir_begin()
	var n := d.get_next()
	while n != "":
		if n != "." and n != "..":
			var p := abs_dir.path_join(n)
			if d.current_is_dir():
				_rm_tree(p)
			else:
				DirAccess.remove_absolute(p)
		n = d.get_next()
	DirAccess.remove_absolute(abs_dir)

func _fresh_dir(tag: String) -> String:
	var dir := "user://test_econ_%s/" % tag
	_rm_tree(ProjectSettings.globalize_path(dir))
	return dir

func _initialize() -> void:
	print("== test_economy_store ==")

	# 1. Fresh store initializes at 100 coins with ledger entry, separate from entitlements
	var d1 := _fresh_dir("basic")
	var e1 := EconomyStore.open(d1)
	_ok(not e1.read_only and e1.balance == 100 and e1.seq == 1, "fresh EconomyStore starts with 100 coins (seq=1)")
	_ok(e1.ledger.size() == 1 and e1.ledger[0]["kind"] == "starting_balance", "fresh EconomyStore writes starting_balance ledger")
	_ok(not FileAccess.file_exists("user://entitlements.save") or not FileAccess.file_exists(d1 + "entitlements.save"), "economy journal is separate from entitlements.save")

	# 2. Level rewards: 1*=10, improvement 1*->2*=+5, 2*->3*=+10, equal/worse=0
	var r1 := e1.credit_level_reward("ch1-01", 1)
	_ok(r1["status"] == "ok" and int(r1["delta"]) == 10 and e1.balance == 110, "first clear 1* awards +10 coins (balance=110)")
	var r_dup := e1.credit_level_reward("ch1-01", 1)
	_ok(r_dup["status"] == "noop" and int(r_dup["delta"]) == 0 and e1.balance == 110, "equal replay awards 0 coins")
	var r2 := e1.credit_level_reward("ch1-01", 2)
	_ok(r2["status"] == "ok" and int(r2["delta"]) == 5 and e1.balance == 115, "improving 1*->2* awards +5 delta (balance=115)")
	var r3 := e1.credit_level_reward("ch1-01", 3)
	_ok(r3["status"] == "ok" and int(r3["delta"]) == 10 and e1.balance == 125, "improving 2*->3* awards +10 delta (balance=125)")
	var r_worse := e1.credit_level_reward("ch1-01", 2)
	_ok(r_worse["status"] == "noop" and int(r_worse["delta"]) == 0 and e1.balance == 125, "worse replay awards 0 coins")

	# 3. Chapter reward (+50 once)
	var rc1 := e1.credit_chapter_reward("chapter_1")
	var rc2 := e1.credit_chapter_reward("chapter_1")
	_ok(rc1["status"] == "ok" and int(rc1["delta"]) == 50 and e1.balance == 175, "chapter completion awards +50 (balance=175)")
	_ok(rc2["status"] == "noop" and int(rc2["delta"]) == 0 and e1.balance == 175, "duplicate chapter completion awards 0")

	# 4. Hint & Booster purchase, reserve, settle, release, insufficient funds
	var sh := e1.spend_hint("ch1-02")
	_ok(sh["status"] == "ok" and e1.balance == 145, "hint spend debits 30 (balance=145)")
	var pb1 := e1.purchase_booster(EconomyConfig.BOOSTER_EXTRA_TIME, 1)
	var pb2 := e1.purchase_booster(EconomyConfig.BOOSTER_FREEZE_TIMER, 1)
	_ok(pb1["status"] == "ok" and pb2["status"] == "ok" and e1.balance == 45, "buying 2 boosters debits 100 (balance=45)")
	_ok(e1.booster_count(EconomyConfig.BOOSTER_EXTRA_TIME) == 1 and e1.booster_count(EconomyConfig.BOOSTER_FREEZE_TIMER) == 1, "booster inventory incremented")
	var ins_b := e1.purchase_booster(EconomyConfig.BOOSTER_EXTRA_TIME, 1)
	_ok(ins_b["status"] == "insufficient_funds" and e1.balance == 45 and e1.booster_count(EconomyConfig.BOOSTER_EXTRA_TIME) == 1, "insufficient funds rejects booster purchase")
	var res_ok := e1.reserve_booster(EconomyConfig.BOOSTER_EXTRA_TIME, "ch1-02", "tx_1")
	_ok(res_ok["status"] == "ok" and e1.booster_count(EconomyConfig.BOOSTER_EXTRA_TIME) == 0, "reserve_booster decrements available stock")
	var rel_ok := e1.release_booster("tx_1")
	_ok(rel_ok["status"] == "ok" and e1.booster_count(EconomyConfig.BOOSTER_EXTRA_TIME) == 1, "release_booster restores stock")
	e1.reserve_booster(EconomyConfig.BOOSTER_FREEZE_TIMER, "ch1-02", "tx_2")
	e1.settle_booster("tx_2")
	_ok(e1.booster_count(EconomyConfig.BOOSTER_FREEZE_TIMER) == 0 and e1.pending_reservations.is_empty(), "settle_booster finalizes consumption")

	# 5. Fault injection across all 6 AtomicFile steps + cold-restart reopen (.tmp never promoted)
	for step in AtomicFile.STEPS:
		var df := _fresh_dir("fault_" + step)
		var ef := EconomyStore.open(df)
		var seq_before := ef.seq
		var bal_before := ef.balance
		var fout := ef.credit_level_reward("ch1-01", 3, step)
		var reopened := EconomyStore.open(df)
		if step == "after_rename":
			_ok(fout["status"] == "ok" and reopened.balance == 125 and reopened.seq == seq_before + 1, "fault %s reconciles committed primary (bal=125)" % step)
		else:
			_ok(fout["status"] == "failed" and ef.balance == bal_before, "fault %s rolls back in-memory balance (%d)" % [step, bal_before])
			_ok(reopened.balance == bal_before and reopened.seq == seq_before, "fault %s cold restart does NOT promote .tmp (bal=%d)" % [step, reopened.balance])

	# 6. Corrupt primary + valid .bak recovery; newer save_version fail-closed
	var dc := _fresh_dir("corrupt")
	var ec := EconomyStore.open(dc)
	ec.credit_level_reward("ch1-01", 2)  # 115, creates .bak at 100
	ec.credit_level_reward("ch1-02", 1)  # 125, .bak is 115
	var f_corrupt := FileAccess.open(ec.journal_path, FileAccess.WRITE)
	f_corrupt.store_string("{corrupt")
	f_corrupt.close()
	var ec_rec := EconomyStore.open(dc)
	_ok(not ec_rec.read_only and ec_rec.balance == 115, "corrupt primary recovers valid .bak (bal=115)")

	var dv := _fresh_dir("newer_ver")
	var ev := EconomyStore.open(dv)
	var f_new := FileAccess.open(ev.journal_path, FileAccess.WRITE)
	f_new.store_string(JSON.stringify({"save_version": 99, "seq": 5, "balance": 999}))
	f_new.close()
	var ev_ro := EconomyStore.open(dv)
	_ok(ev_ro.read_only and ev_ro.credit_level_reward("ch1-01", 1)["status"] == "read_only", "newer save_version fails closed read_only")

	# 7. Idempotent reconcile_from_progress (simulates crash between ProgressStore and EconomyStore)
	var dp := _fresh_dir("reconcile_prog")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dp))
	var ps := ProgressStore.open_configured(dp, {
		"classic_count": 0, "dual_write_v1": false, "migrate_v1": false, "recover_tmp": false, "ensure_campaigns": [CampaignCatalog.COMMERCIAL]
	})
	var comm := CampaignCatalog.build_commercial()
	for lv in comm["levels"]:
		ps.record_confirmed_completion(CampaignCatalog.COMMERCIAL, str(lv["id"]), int(lv.get("order", 0)), 2)
	var er := EconomyStore.open(dp)
	var rec1 := er.reconcile_from_progress(ps, comm["chapters"])
	var expected_delta: int = comm["levels"].size() * 15 + comm["chapters"].size() * 50
	_ok(rec1["status"] == "ok" and int(rec1["delta"]) == expected_delta and er.balance == 100 + expected_delta, "reconcile_from_progress credits unclaimed levels + chapter (+%d)" % expected_delta)
	var rec2 := er.reconcile_from_progress(ps, comm["chapters"])
	_ok(rec2["status"] == "noop" and int(rec2["delta"]) == 0, "reconcile_from_progress is idempotent")

	# 8. ChallengeSession Extra Time & Freeze Timer boosters
	ChallengeSession._clock = func() -> int: return _fake_ms
	var cs_untimed := ChallengeSession.new()
	cs_untimed.start({})
	_ok(not cs_untimed.add_extra_time(15) and not cs_untimed.freeze_timer(10), "boosters are no-op on untimed levels")

	var cs := ChallengeSession.new()
	cs.start({"time_limit_sec": 20, "hard_fail": true, "mandatory": false})
	cs.on_first_input()
	_fake_ms += 5000  # 15s left
	_ok(cs.freeze_timer(10) and cs.is_frozen(), "freeze_timer activates on timed level")
	_fake_ms += 6000  # 6s of freeze consumed, elapsed stays 5000ms
	_ok(cs.elapsed_ms() == 5000 and cs.freeze_remaining_ms() == 4000, "freeze stops countdown without losing remaining time")
	cs.pause()
	_fake_ms += 10000 # paused: freeze and elapsed both preserved
	_ok(cs.elapsed_ms() == 5000 and cs.freeze_remaining_ms() == 4000, "pause preserves freeze_remaining_ms and elapsed_ms")
	cs.resume()
	_fake_ms += 6000  # 4s freeze finishes + 2s normal elapsed -> 7000ms elapsed
	_ok(cs.elapsed_ms() == 7000 and not cs.is_frozen(), "countdown resumes accurately after freeze expires")
	_ok(cs.add_extra_time(15) and cs.time_limit_ms == 35000, "add_extra_time adds 15s to time_limit_ms")
	ChallengeSession._clock = Callable()

	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
