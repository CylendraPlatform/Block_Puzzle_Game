class_name EconomyStore
extends RefCounted
## Single-journal recoverable offline economy store (PT-03, CGES CL-1 Light).
## Persists balance, rewarded star tiers, chapter bonuses, booster inventory,
## in-flight reservations, and append-only ledger in one atomic file.
## Strictly isolated under user://campaign/ and separate from user://entitlements.save.

const SAVE_VERSION := 1
const JOURNAL_FILE := "economy_journal.json"
const DEFAULT_DIR := "user://campaign/"
const MAX_LEDGER_ENTRIES := 2000

var dir := DEFAULT_DIR
var journal_path := DEFAULT_DIR + JOURNAL_FILE
var read_only := false
var last_error := ""

var seq := 0
var balance := EconomyConfig.STARTING_BALANCE
var rewarded_stars := {}       # level_id -> int (1..3)
var chapter_rewarded := {}     # chapter_id -> bool
var inventory := {
	EconomyConfig.BOOSTER_EXTRA_TIME: 0,
	EconomyConfig.BOOSTER_FREEZE_TIMER: 0,
}
var pending_reservations := {} # tx_id -> {item, amount, level_id}
var ledger := []               # [{seq, tx_id, kind, delta, balance_after, meta}]

static func open(target_dir := DEFAULT_DIR) -> EconomyStore:
	var store := EconomyStore.new()
	store.dir = target_dir if target_dir.ends_with("/") else target_dir + "/"
	store.journal_path = store.dir + JOURNAL_FILE
	var abs_dir := ProjectSettings.globalize_path(store.dir)
	var mk_err := DirAccess.make_dir_recursive_absolute(abs_dir)
	if mk_err != OK and not DirAccess.dir_exists_absolute(abs_dir):
		store.read_only = true
		store.last_error = "cannot create dir: %s" % error_string(mk_err)
		return store
	store._load()
	return store

static func _norm_json(v: Variant) -> Variant:
	if typeof(v) == TYPE_FLOAT:
		var fv := float(v)
		if is_equal_approx(fv, round(fv)):
			return int(round(fv))
		return fv
	if typeof(v) == TYPE_DICTIONARY:
		var out := {}
		var keys := (v as Dictionary).keys()
		keys.sort()
		for k in keys:
			out[str(k)] = _norm_json((v as Dictionary)[k])
		return out
	if typeof(v) == TYPE_ARRAY:
		var arr := []
		for item in (v as Array):
			arr.append(_norm_json(item))
		return arr
	return v

static func _canonical_payload(data: Dictionary) -> String:
	var core := {
		"save_version": int(data.get("save_version", SAVE_VERSION)),
		"economy_version": str(data.get("economy_version", EconomyConfig.ECONOMY_VERSION)),
		"seq": int(data.get("seq", 0)),
		"balance": int(data.get("balance", 0)),
		"rewarded_stars": _norm_json(data.get("rewarded_stars", {})),
		"chapter_rewarded": _norm_json(data.get("chapter_rewarded", {})),
		"inventory": _norm_json(data.get("inventory", {})),
		"pending_reservations": _norm_json(data.get("pending_reservations", {})),
		"ledger": _norm_json(data.get("ledger", [])),
	}
	return JSON.stringify(core, "", true)

static func _checksum(data: Dictionary) -> String:
	return _canonical_payload(data).sha256_text()

static func is_valid_json(text: String) -> bool:
	if text == "":
		return false
	var j := JSON.new()
	if j.parse(text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = j.data
	if int(d.get("save_version", 0)) != SAVE_VERSION:
		return false
	if int(d.get("seq", -1)) < 0 or int(d.get("balance", -1)) < 0:
		return false
	if typeof(d.get("rewarded_stars", null)) != TYPE_DICTIONARY:
		return false
	if typeof(d.get("chapter_rewarded", null)) != TYPE_DICTIONARY:
		return false
	if typeof(d.get("inventory", null)) != TYPE_DICTIONARY:
		return false
	if typeof(d.get("pending_reservations", null)) != TYPE_DICTIONARY:
		return false
	if typeof(d.get("ledger", null)) != TYPE_ARRAY:
		return false
	return str(d.get("checksum", "")) == _checksum(d)

func _load() -> void:
	# Check primary for unsupported newer save version first -> fail closed (read_only).
	if FileAccess.file_exists(journal_path):
		var j := JSON.new()
		if j.parse(FileAccess.get_file_as_string(journal_path)) == OK and typeof(j.data) == TYPE_DICTIONARY:
			if int((j.data as Dictionary).get("save_version", 0)) > SAVE_VERSION:
				read_only = true
				last_error = "newer_save_version"
				return
	var valid := AtomicFile.read_valid(journal_path, is_valid_json)
	var valid_text := str(valid.get("text", ""))
	if valid_text != "":
		var d: Dictionary = JSON.parse_string(valid_text)
		_apply_dict(d)
		return
	# If primary or backup exists and neither was valid (not a fresh install), fail closed.
	if FileAccess.file_exists(journal_path) or FileAccess.file_exists(journal_path + ".bak"):
		read_only = true
		last_error = "corrupt_journal"
		return
	# Fresh commercial campaign install: initialize at STARTING_BALANCE with initial ledger entry.
	seq = 1
	balance = EconomyConfig.STARTING_BALANCE
	rewarded_stars = {}
	chapter_rewarded = {}
	inventory = {
		EconomyConfig.BOOSTER_EXTRA_TIME: 0,
		EconomyConfig.BOOSTER_FREEZE_TIMER: 0,
	}
	pending_reservations = {}
	ledger = [{
		"seq": 1,
		"tx_id": "init_balance",
		"kind": "starting_balance",
		"delta": EconomyConfig.STARTING_BALANCE,
		"balance_after": EconomyConfig.STARTING_BALANCE,
		"meta": {"economy_version": EconomyConfig.ECONOMY_VERSION},
	}]
	_write_raw("")

func _apply_dict(d: Dictionary) -> void:
	seq = int(d.get("seq", 0))
	balance = int(d.get("balance", 0))
	rewarded_stars = (d.get("rewarded_stars", {}) as Dictionary).duplicate(true)
	chapter_rewarded = (d.get("chapter_rewarded", {}) as Dictionary).duplicate(true)
	var inv: Dictionary = d.get("inventory", {})
	inventory = {
		EconomyConfig.BOOSTER_EXTRA_TIME: maxi(0, int(inv.get(EconomyConfig.BOOSTER_EXTRA_TIME, 0))),
		EconomyConfig.BOOSTER_FREEZE_TIMER: maxi(0, int(inv.get(EconomyConfig.BOOSTER_FREEZE_TIMER, 0))),
	}
	pending_reservations = (d.get("pending_reservations", {}) as Dictionary).duplicate(true)
	ledger = (d.get("ledger", []) as Array).duplicate(true)

func _snapshot() -> Dictionary:
	return {
		"seq": seq,
		"balance": balance,
		"rewarded_stars": rewarded_stars.duplicate(true),
		"chapter_rewarded": chapter_rewarded.duplicate(true),
		"inventory": inventory.duplicate(true),
		"pending_reservations": pending_reservations.duplicate(true),
		"ledger": ledger.duplicate(true),
	}

func _serialize() -> String:
	var data := {
		"save_version": SAVE_VERSION,
		"economy_version": EconomyConfig.ECONOMY_VERSION,
		"seq": seq,
		"balance": balance,
		"rewarded_stars": rewarded_stars,
		"chapter_rewarded": chapter_rewarded,
		"inventory": inventory,
		"pending_reservations": pending_reservations,
		"ledger": ledger,
	}
	data["checksum"] = _checksum(data)
	return JSON.stringify(data)

func _write_raw(fault: String) -> Error:
	return AtomicFile.write(journal_path, _serialize(), is_valid_json, fault)

func _append_ledger(tx_id: String, kind: String, delta: int, meta := {}) -> void:
	ledger.append({
		"seq": seq,
		"tx_id": tx_id,
		"kind": kind,
		"delta": delta,
		"balance_after": balance,
		"meta": meta.duplicate(true),
	})
	if ledger.size() > MAX_LEDGER_ENTRIES:
		ledger = ledger.slice(ledger.size() - MAX_LEDGER_ENTRIES)

func _commit_or_rollback(prev: Dictionary, expected_seq: int, fault: String) -> Dictionary:
	var err := _write_raw(fault)
	if err == OK:
		return {"status": "ok", "seq": seq, "balance": balance}
	# Check if rename succeeded on disk despite after_rename error.
	if FileAccess.file_exists(journal_path):
		var primary_text := FileAccess.get_file_as_string(journal_path)
		if is_valid_json(primary_text):
			var disk: Dictionary = JSON.parse_string(primary_text)
			if int(disk.get("seq", -1)) == expected_seq:
				_apply_dict(disk)
				return {"status": "ok", "seq": seq, "balance": balance}
	_apply_dict(prev)
	return {"status": "failed", "error": error_string(err), "balance": balance}

func booster_count(item: String) -> int:
	return maxi(0, int(inventory.get(item, 0)))

func credit_level_reward(level_id: String, earned_stars: int, fault := "") -> Dictionary:
	if read_only:
		return {"status": "read_only", "delta": 0, "balance": balance}
	var clamped_stars := clampi(earned_stars, 0, 3)
	var prev_stars := int(rewarded_stars.get(level_id, 0))
	if clamped_stars <= prev_stars:
		return {"status": "noop", "delta": 0, "balance": balance}
	var delta := EconomyConfig.stars_cumulative_reward(clamped_stars) - EconomyConfig.stars_cumulative_reward(prev_stars)
	if delta <= 0:
		return {"status": "noop", "delta": 0, "balance": balance}
	var prev := _snapshot()
	seq += 1
	rewarded_stars[level_id] = clamped_stars
	balance += delta
	_append_ledger("lvl_%s_%d" % [level_id, clamped_stars], "level_reward", delta, {
		"level_id": level_id,
		"prev_stars": prev_stars,
		"new_stars": clamped_stars,
	})
	var res := _commit_or_rollback(prev, seq, fault)
	res["delta"] = delta if res["status"] == "ok" else 0
	return res

func credit_chapter_reward(chapter_id: String, fault := "") -> Dictionary:
	if read_only:
		return {"status": "read_only", "delta": 0, "balance": balance}
	if bool(chapter_rewarded.get(chapter_id, false)):
		return {"status": "noop", "delta": 0, "balance": balance}
	var prev := _snapshot()
	var delta := EconomyConfig.CHAPTER_COMPLETION_REWARD
	seq += 1
	chapter_rewarded[chapter_id] = true
	balance += delta
	_append_ledger("ch_%s" % chapter_id, "chapter_reward", delta, {"chapter_id": chapter_id})
	var res := _commit_or_rollback(prev, seq, fault)
	res["delta"] = delta if res["status"] == "ok" else 0
	return res

## Reconciles any confirmed level stars or completed chapters from ProgressStore
## that have not yet been credited in this journal (crash-recovery idempotency).
func reconcile_from_progress(pstore: ProgressStore, chapters: Array, fault := "") -> Dictionary:
	if read_only or pstore == null or pstore.read_only:
		return {"status": "read_only" if read_only else "noop", "delta": 0, "balance": balance}
	var prev := _snapshot()
	var total_delta := 0
	for ch in chapters:
		if typeof(ch) != TYPE_DICTIONARY:
			continue
		var ch_id := str(ch.get("id", ""))
		var all_mandatory_done := true
		var mandatory_count := 0
		for lv in ch.get("levels", []):
			if typeof(lv) != TYPE_DICTIONARY:
				continue
			var lid := str(lv.get("id", ""))
			var st := pstore.stars(CampaignCatalog.COMMERCIAL, lid)
			var is_mand := bool(lv.get("mandatory", not bool(lv.get("optional", false))))
			if is_mand:
				mandatory_count += 1
				if st < 1:
					all_mandatory_done = false
			var prev_r := int(rewarded_stars.get(lid, 0))
			if st > prev_r:
				var d := EconomyConfig.stars_cumulative_reward(mini(st, 3)) - EconomyConfig.stars_cumulative_reward(prev_r)
				if d > 0:
					seq += 1
					rewarded_stars[lid] = mini(st, 3)
					balance += d
					total_delta += d
					_append_ledger("reconcile_lvl_%s_%d" % [lid, mini(st, 3)], "level_reward", d, {"level_id": lid, "stars": mini(st, 3)})
		if ch_id != "" and mandatory_count > 0 and all_mandatory_done and not bool(chapter_rewarded.get(ch_id, false)):
			seq += 1
			chapter_rewarded[ch_id] = true
			balance += EconomyConfig.CHAPTER_COMPLETION_REWARD
			total_delta += EconomyConfig.CHAPTER_COMPLETION_REWARD
			_append_ledger("reconcile_ch_%s" % ch_id, "chapter_reward", EconomyConfig.CHAPTER_COMPLETION_REWARD, {"chapter_id": ch_id})
	if total_delta == 0:
		return {"status": "noop", "delta": 0, "balance": balance}
	var res := _commit_or_rollback(prev, seq, fault)
	res["delta"] = total_delta if res["status"] == "ok" else 0
	return res

func spend_hint(level_id: String, meta := {}, fault := "") -> Dictionary:
	if read_only:
		return {"status": "read_only", "balance": balance}
	if balance < EconomyConfig.HINT_COST:
		return {"status": "insufficient_funds", "required": EconomyConfig.HINT_COST, "balance": balance}
	var prev := _snapshot()
	seq += 1
	balance -= EconomyConfig.HINT_COST
	var m := meta.duplicate(true)
	m["level_id"] = level_id
	_append_ledger("hint_%s_%d" % [level_id, seq], "hint_spend", -EconomyConfig.HINT_COST, m)
	return _commit_or_rollback(prev, seq, fault)

func purchase_booster(item: String, qty := 1, fault := "") -> Dictionary:
	if read_only:
		return {"status": "read_only", "balance": balance}
	var unit := EconomyConfig.booster_price(item)
	if unit <= 0 or qty <= 0:
		return {"status": "invalid_item", "balance": balance}
	var total_cost := unit * qty
	if balance < total_cost:
		return {"status": "insufficient_funds", "required": total_cost, "balance": balance}
	var prev := _snapshot()
	seq += 1
	balance -= total_cost
	inventory[item] = booster_count(item) + qty
	_append_ledger("buy_%s_%d" % [item, seq], "booster_purchase", -total_cost, {"item": item, "qty": qty})
	return _commit_or_rollback(prev, seq, fault)

func reserve_booster(item: String, level_id: String, tx_id: String, fault := "") -> Dictionary:
	if read_only:
		return {"status": "read_only", "balance": balance}
	if not (item in EconomyConfig.VALID_BOOSTERS) or tx_id == "":
		return {"status": "invalid_item", "balance": balance}
	if pending_reservations.has(tx_id):
		return {"status": "already_reserved", "balance": balance}
	if booster_count(item) <= 0:
		return {"status": "no_stock", "balance": balance}
	var prev := _snapshot()
	seq += 1
	inventory[item] = booster_count(item) - 1
	pending_reservations[tx_id] = {"item": item, "amount": 1, "level_id": level_id}
	_append_ledger("res_%s" % tx_id, "booster_reserve", 0, {"item": item, "level_id": level_id, "tx_id": tx_id})
	return _commit_or_rollback(prev, seq, fault)

func settle_booster(tx_id: String, fault := "") -> Dictionary:
	if read_only:
		return {"status": "read_only", "balance": balance}
	if not pending_reservations.has(tx_id):
		return {"status": "noop", "balance": balance}
	var prev := _snapshot()
	var res_info: Dictionary = pending_reservations[tx_id]
	seq += 1
	pending_reservations.erase(tx_id)
	_append_ledger("settle_%s" % tx_id, "booster_settle", 0, res_info)
	return _commit_or_rollback(prev, seq, fault)

func release_booster(tx_id: String, fault := "") -> Dictionary:
	if read_only:
		return {"status": "read_only", "balance": balance}
	if not pending_reservations.has(tx_id):
		return {"status": "noop", "balance": balance}
	var prev := _snapshot()
	var res_info: Dictionary = pending_reservations[tx_id]
	var item := str(res_info.get("item", ""))
	var amt := maxi(0, int(res_info.get("amount", 1)))
	seq += 1
	if item != "":
		inventory[item] = booster_count(item) + amt
	pending_reservations.erase(tx_id)
	_append_ledger("rel_%s" % tx_id, "booster_release", 0, res_info)
	return _commit_or_rollback(prev, seq, fault)

func release_all_pending(fault := "") -> Dictionary:
	if read_only or pending_reservations.is_empty():
		return {"status": "noop", "balance": balance}
	var prev := _snapshot()
	seq += 1
	for tx_id in pending_reservations.keys():
		var res_info: Dictionary = pending_reservations[tx_id]
		var item := str(res_info.get("item", ""))
		var amt := maxi(0, int(res_info.get("amount", 1)))
		if item != "":
			inventory[item] = booster_count(item) + amt
		_append_ledger("rel_%s" % str(tx_id), "booster_release", 0, res_info)
	pending_reservations.clear()
	return _commit_or_rollback(prev, seq, fault)
