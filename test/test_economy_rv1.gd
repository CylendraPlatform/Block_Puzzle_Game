extends SceneTree
## PT-03-RV1 Behavioral Regression Suite (PT03-F01..F06).
## Covers stale store writes, conflicting same-seq payloads, interrupted hint debits,
## failed booster settlement/release, cold-restart pending reservations, pending reward
## settlement, strict journal validation, ledger compaction idempotency, and hint integrity.

var _fails := 0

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
	var dir := "user://test_rv1_%s/" % tag
	_rm_tree(ProjectSettings.globalize_path(dir))
	return dir

func _initialize() -> void:
	print("== test_economy_rv1 ==")

	# PT03-F01: Stale writer protection & same-seq conflicting payload
	var d1 := _fresh_dir("stale")
	var a := EconomyStore.open(d1)
	var b := EconomyStore.open(d1)
	var r_a := a.credit_level_reward("ch1-01", 3) # seq 1->2, bal 125
	_ok(r_a["status"] == "ok" and a.balance == 125, "PT03-F01: primary writer a commits +25 (bal=125)")
	var r_b := b.credit_level_reward("ch1-02", 1) # b is stale (seq=1 on open, disk is seq=2)
	_ok(r_b["status"] == "stale_conflict" and b.read_only, "PT03-F01: obsolete writer b rejected with stale_conflict and marked read_only")
	var reopened := EconomyStore.open(d1)
	_ok(reopened.balance == 125 and reopened.seq == 2, "PT03-F01: cold reopen preserves authoritative bal=125 (seq=2)")

	# PT03-F01b: Same sequence on disk but conflicting checksum/tx_id
	var d1b := _fresh_dir("conflict_same_seq")
	var c1 := EconomyStore.open(d1b)
	var c2 := EconomyStore.open(d1b)
	c1.credit_level_reward("ch1-01", 1) # seq=2, bal=110
	# Simulate c2 having seq=2 via another write? Instead test c2 trying to write at seq=1 when disk already moved to seq=2,
	# AND test disk tampered to same seq=1 with different checksum before c2 writes:
	var c3 := EconomyStore.open(d1b) # seq=2, bal=110
	var raw_d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(c3.journal_path))
	raw_d["balance"] = 999
	raw_d["checksum"] = EconomyStore._checksum(raw_d)
	var fw := FileAccess.open(c3.journal_path, FileAccess.WRITE)
	fw.store_string(JSON.stringify(raw_d))
	fw.close()
	var r_c3 := c3.credit_level_reward("ch1-02", 1)
	_ok(r_c3["status"] == "stale_conflict" and c3.read_only, "PT03-F01: same-seq conflicting checksum detected as stale_conflict")

	# PT03-F02: Hint delivery transaction (idempotent retry, no duplicate charge)
	var d2 := _fresh_dir("hint_tx")
	var eh := EconomyStore.open(d2)
	var h_req := "hint_ch1-01_stateA"
	var hr1: Dictionary = eh.spend_hint_for_request(h_req, "ch1-01", "stateA", {"kind": "move"}, 2)
	_ok(hr1["status"] == "ok" and eh.balance == 70, "PT03-F02: first hint request debits 30 (bal=70)")
	var hr2: Dictionary = eh.spend_hint_for_request(h_req, "ch1-01", "stateA", {"kind": "move"}, 2)
	_ok(hr2["status"] == "already_paid" and eh.balance == 70, "PT03-F02: interrupted/retried hint request does NOT double-charge")
	eh.mark_hint_delivered(h_req)
	var eh_reopen := EconomyStore.open(d2)
	var hr3: Dictionary = eh_reopen.spend_hint_for_request(h_req, "ch1-01", "stateA", {"kind": "move"}, 2)
	_ok(hr3["status"] == "already_paid" and eh_reopen.balance == 70, "PT03-F02: cold reopen preserves hint request idempotency")

	# PT03-F03: Booster settlement integrity & cold-restart policy
	var d3 := _fresh_dir("booster_tx")
	var eb := EconomyStore.open(d3)
	eb.purchase_booster(EconomyConfig.BOOSTER_EXTRA_TIME, 2) # bal=0, inv=2
	eb.reserve_booster(EconomyConfig.BOOSTER_EXTRA_TIME, "ch1-01", "tx_undeliv")
	eb.reserve_booster(EconomyConfig.BOOSTER_EXTRA_TIME, "ch1-01", "tx_deliv")
	eb.mark_booster_delivered("tx_deliv")
	# Failed settlement preserves reservation
	var fs := eb.settle_booster("tx_deliv", "open")
	_ok(fs["status"] == "failed" and eb.pending_reservations.has("tx_deliv"), "PT03-F03: failed settlement preserves pending reservation")
	# Failed release preserves reservation
	var fr := eb.release_booster("tx_undeliv", "open")
	_ok(fr["status"] == "failed" and eb.pending_reservations.has("tx_undeliv"), "PT03-F03: failed release preserves pending reservation")
	# Cold restart reconciliation: undelivered -> refunded (+1), delivered -> settled (0)
	var eb_re := EconomyStore.open(d3)
	eb_re.reconcile_pending_reservations()
	_ok(eb_re.booster_count(EconomyConfig.BOOSTER_EXTRA_TIME) == 1 and eb_re.pending_reservations.is_empty(), "PT03-F03: cold restart refunds undelivered (inv=1) and settles delivered")

	# PT03-F04: Pending reward settlement statuses
	var d4 := _fresh_dir("reward_status")
	var er := EconomyStore.open(d4)
	var cr_fail := er.credit_level_reward("ch1-01", 2, "open")
	_ok(cr_fail["status"] == "failed" and er.reward_status_for("ch1-01", 2) == EconomyConfig.REWARD_PENDING_SETTLEMENT, "PT03-F04: failed economy write reports pending_settlement")
	var cr_ok := er.credit_level_reward("ch1-01", 2)
	_ok(cr_ok["status"] == "ok" and er.reward_status_for("ch1-01", 2) == EconomyConfig.REWARD_ALREADY_COLLECTED, "PT03-F04: after credit, status transitions to already_collected")

	# PT03-F05: Strict journal validation & ledger compaction idempotency
	_ok(not EconomyStore.is_valid_json(JSON.stringify({"save_version": 1, "economy_version": "9.9.9", "seq": 1, "balance": 100, "rewarded_stars": {}, "chapter_rewarded": {}, "inventory": {}, "pending_reservations": {}, "ledger": []})), "PT03-F05: rejects unsupported economy_version")
	_ok(not EconomyStore.is_valid_json(JSON.stringify({"save_version": 1, "economy_version": "1.0.0", "seq": 1, "balance": 12.5, "rewarded_stars": {}, "chapter_rewarded": {}, "inventory": {}, "pending_reservations": {}, "ledger": []})), "PT03-F05: rejects non-integer balance")
	var d5 := _fresh_dir("ledger_cap")
	var el := EconomyStore.open(d5)
	el.credit_level_reward("ch1-01", 3)
	for i in range(2005):
		el._append_ledger("pad_%d" % i, "pad", 0)
	_ok(el.ledger.size() <= EconomyStore.MAX_LEDGER_ENTRIES, "PT03-F05: ledger bounded to MAX_LEDGER_ENTRIES")
	_ok(el.credit_level_reward("ch1-01", 3)["status"] == "noop", "PT03-F05: level reward remains idempotent after ledger compaction")

	# PT03-F06: Hint integrity verification against PuzzleEngine
	var tbl := HintService.load_table()
	var comm := CampaignCatalog.build_commercial()
	var all_win := true
	for entry in comm["levels"]:
		var lid := str(entry["id"])
		var defn: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(entry["path"])))
		var s := PuzzleState.from_definition(defn)
		var steps := 0
		while not PuzzleEngine.is_won(defn, s) and steps < 30:
			var h := HintService.lookup_precomputed(tbl, lid, defn, s)
			if h["status"] != "READY":
				all_win = false
				break
			var tr := PuzzleEngine.transition(s, h["action"], defn)
			if not bool(tr.get("ok", false)):
				all_win = false
				break
			s = tr["next_state"]
			steps += 1
		if not PuzzleEngine.is_won(defn, s):
			all_win = false
	_ok(all_win, "PT03-F06: all commercial ch1-01..05 hints reach PuzzleEngine.is_won() cleanly")

	print("== done: %d failure(s) ==" % _fails)
	quit(_fails)
