class_name EconomyStore
extends RefCounted
## Single-journal recoverable offline economy store (PT-03 / PT-03-RV1, CGES CL-1 Light).
## Persists balance, rewarded star tiers, chapter bonuses, booster inventory,
## in-flight reservations, delivered hint requests, and a bounded rolling ledger
## (latest MAX_LEDGER_ENTRIES=2000 entries) in one atomic file.
## Strictly isolated under user://campaign/ and separate from user://entitlements.save.

const SAVE_VERSION := 1
const JOURNAL_FILE := "economy_journal.json"
const DEFAULT_DIR := "user://campaign/"
const MAX_LEDGER_ENTRIES := 2000

var dir := DEFAULT_DIR
var journal_path := DEFAULT_DIR + JOURNAL_FILE
var read_only := false
var superseded := false
var last_error := ""

var seq := 0
var last_tx_id := ""
var _loaded_checksum := ""
var balance := EconomyConfig.STARTING_BALANCE
var rewarded_stars := {}       # level_id -> int (1..3)
var chapter_rewarded := {}     # chapter_id -> bool
var inventory := {
	EconomyConfig.BOOSTER_EXTRA_TIME: 0,
	EconomyConfig.BOOSTER_FREEZE_TIMER: 0,
}
var pending_reservations := {} # tx_id -> {item, amount, level_id, effect_delivered}
var delivered_hints := {}      # request_id -> {level_id, state_key, action, steps_to_win, delivered}
var ledger := []               # bounded rolling log (<= MAX_LEDGER_ENTRIES)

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

func invalidate() -> void:
	superseded = true
	read_only = true
	last_error = "superseded"

static func _is_whole_int(v: Variant) -> bool:
	if typeof(v) == TYPE_INT:
		return true
	if typeof(v) == TYPE_FLOAT:
		var fv := float(v)
		return is_finite(fv) and is_equal_approx(fv, round(fv))
	return false

static func _norm_json(v: Variant) -> Variant:
	if typeof(v) == TYPE_FLOAT:
		var fv := float(v)
		if is_finite(fv) and is_equal_approx(fv, round(fv)):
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
		"last_tx_id": str(data.get("last_tx_id", "")),
		"balance": int(data.get("balance", 0)),
		"rewarded_stars": _norm_json(data.get("rewarded_stars", {})),
		"chapter_rewarded": _norm_json(data.get("chapter_rewarded", {})),
		"inventory": _norm_json(data.get("inventory", {})),
		"pending_reservations": _norm_json(data.get("pending_reservations", {})),
		"delivered_hints": _norm_json(data.get("delivered_hints", {})),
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
	if not _is_whole_int(d.get("save_version", null)) or int(d["save_version"]) != SAVE_VERSION:
		return false
	if typeof(d.get("economy_version", null)) != TYPE_STRING or str(d["economy_version"]) != EconomyConfig.ECONOMY_VERSION:
		return false
	if not _is_whole_int(d.get("seq", null)) or int(d["seq"]) < 1:
		return false
	if typeof(d.get("last_tx_id", null)) != TYPE_STRING or str(d["last_tx_id"]).is_empty():
		return false
	if not _is_whole_int(d.get("balance", null)) or int(d["balance"]) < 0:
		return false
	var rstars: Variant = d.get("rewarded_stars", null)
	if typeof(rstars) != TYPE_DICTIONARY:
		return false
	for k in (rstars as Dictionary).keys():
		var sv: Variant = (rstars as Dictionary)[k]
		if not _is_whole_int(sv) or int(sv) < 1 or int(sv) > 3:
			return false
	var chrew: Variant = d.get("chapter_rewarded", null)
	if typeof(chrew) != TYPE_DICTIONARY:
		return false
	for k in (chrew as Dictionary).keys():
		if typeof((chrew as Dictionary)[k]) != TYPE_BOOL:
			return false
	var inv: Variant = d.get("inventory", null)
	if typeof(inv) != TYPE_DICTIONARY:
		return false
	for k in (inv as Dictionary).keys():
		if not (str(k) in EconomyConfig.VALID_BOOSTERS):
			return false
		var cv: Variant = (inv as Dictionary)[k]
		if not _is_whole_int(cv) or int(cv) < 0:
			return false
	var pres: Variant = d.get("pending_reservations", null)
	if typeof(pres) != TYPE_DICTIONARY:
		return false
	for tx_k in (pres as Dictionary).keys():
		var rv: Variant = (pres as Dictionary)[tx_k]
		if typeof(rv) != TYPE_DICTIONARY:
			return false
		var rd: Dictionary = rv
		if not (str(rd.get("item", "")) in EconomyConfig.VALID_BOOSTERS):
			return false
		if not _is_whole_int(rd.get("amount", null)) or int(rd["amount"]) < 1:
			return false
		if typeof(rd.get("level_id", null)) != TYPE_STRING:
			return false
	var dhints: Variant = d.get("delivered_hints", null)
	if typeof(dhints) != TYPE_DICTIONARY:
		return false
	for hk in (dhints as Dictionary).keys():
		var hv: Variant = (dhints as Dictionary)[hk]
		if typeof(hv) != TYPE_DICTIONARY:
			return false
		var hd: Dictionary = hv
		if typeof(hd.get("level_id", null)) != TYPE_STRING or typeof(hd.get("state_key", null)) != TYPE_STRING:
			return false
		if typeof(hd.get("action", null)) != TYPE_DICTIONARY or typeof(hd.get("delivered", null)) != TYPE_BOOL:
			return false
		if not _is_whole_int(hd.get("steps_to_win", null)) or int(hd["steps_to_win"]) < 0:
			return false
	var ldg: Variant = d.get("ledger", null)
	if typeof(ldg) != TYPE_ARRAY or (ldg as Array).size() > MAX_LEDGER_ENTRIES:
		return false
	for entry in (ldg as Array):
		if typeof(entry) != TYPE_DICTIONARY:
			return false
		var ed: Dictionary = entry
		if not _is_whole_int(ed.get("seq", null)) or int(ed["seq"]) < 1:
			return false
		if typeof(ed.get("tx_id", null)) != TYPE_STRING or str(ed["tx_id"]).is_empty():
			return false
		if typeof(ed.get("kind", null)) != TYPE_STRING or str(ed["kind"]).is_empty():
			return false
		if not _is_whole_int(ed.get("delta", null)):
			return false
		if not _is_whole_int(ed.get("balance_after", null)) or int(ed["balance_after"]) < 0:
			return false
	return str(d.get("checksum", "")) == _checksum(d)

func _load() -> void:
	if FileAccess.file_exists(journal_path):
		var raw_p := FileAccess.get_file_as_string(journal_path)
		var j := JSON.new()
		if j.parse(raw_p) == OK and typeof(j.data) == TYPE_DICTIONARY:
			if int((j.data as Dictionary).get("save_version", 0)) > SAVE_VERSION:
				read_only = true
				last_error = "newer_save_version"
				return
		var compat := inspect_compatibility(raw_p)
		if str(compat.get("format", "")) == "pre_rv1_v1":
			read_only = true
			last_error = "incompatible_pre_rv1_format"
			return
	var valid := AtomicFile.read_valid(journal_path, is_valid_json)
	var valid_text := str(valid.get("text", ""))
	if valid_text != "":
		var d: Dictionary = JSON.parse_string(valid_text)
		_apply_dict(d)
		_loaded_checksum = str(d.get("checksum", ""))
		return
	if FileAccess.file_exists(journal_path) or FileAccess.file_exists(journal_path + ".bak"):
		read_only = true
		last_error = "corrupt_journal"
		return
	seq = 1
	last_tx_id = "init_balance"
	balance = EconomyConfig.STARTING_BALANCE
	rewarded_stars = {}
	chapter_rewarded = {}
	inventory = {
		EconomyConfig.BOOSTER_EXTRA_TIME: 0,
		EconomyConfig.BOOSTER_FREEZE_TIMER: 0,
	}
	pending_reservations = {}
	delivered_hints = {}
	ledger = [{
		"seq": 1,
		"tx_id": "init_balance",
		"kind": "starting_balance",
		"delta": EconomyConfig.STARTING_BALANCE,
		"balance_after": EconomyConfig.STARTING_BALANCE,
		"meta": {"economy_version": EconomyConfig.ECONOMY_VERSION},
	}]
	var init_text := _serialize()
	var err := AtomicFile.write(journal_path, init_text, is_valid_json, "")
	if err == OK:
		var parsed: Dictionary = JSON.parse_string(init_text)
		_loaded_checksum = str(parsed.get("checksum", ""))
	else:
		read_only = true
		last_error = "init_write_failed"

func _apply_dict(d: Dictionary) -> void:
	seq = int(d.get("seq", 0))
	last_tx_id = str(d.get("last_tx_id", ""))
	balance = int(d.get("balance", 0))
	rewarded_stars = {}
	for k in (d.get("rewarded_stars", {}) as Dictionary).keys():
		rewarded_stars[str(k)] = int((d["rewarded_stars"] as Dictionary)[k])
	chapter_rewarded = {}
	for k in (d.get("chapter_rewarded", {}) as Dictionary).keys():
		chapter_rewarded[str(k)] = bool((d["chapter_rewarded"] as Dictionary)[k])
	var inv: Dictionary = d.get("inventory", {})
	inventory = {
		EconomyConfig.BOOSTER_EXTRA_TIME: maxi(0, int(inv.get(EconomyConfig.BOOSTER_EXTRA_TIME, 0))),
		EconomyConfig.BOOSTER_FREEZE_TIMER: maxi(0, int(inv.get(EconomyConfig.BOOSTER_FREEZE_TIMER, 0))),
	}
	pending_reservations = (d.get("pending_reservations", {}) as Dictionary).duplicate(true)
	delivered_hints = (d.get("delivered_hints", {}) as Dictionary).duplicate(true)
	ledger = (d.get("ledger", []) as Array).duplicate(true)

func _snapshot() -> Dictionary:
	return {
		"seq": seq,
		"last_tx_id": last_tx_id,
		"checksum": _loaded_checksum,
		"balance": balance,
		"rewarded_stars": rewarded_stars.duplicate(true),
		"chapter_rewarded": chapter_rewarded.duplicate(true),
		"inventory": inventory.duplicate(true),
		"pending_reservations": pending_reservations.duplicate(true),
		"delivered_hints": delivered_hints.duplicate(true),
		"ledger": ledger.duplicate(true),
	}

func _build_dict() -> Dictionary:
	var data := {
		"save_version": SAVE_VERSION,
		"economy_version": EconomyConfig.ECONOMY_VERSION,
		"seq": seq,
		"last_tx_id": last_tx_id,
		"balance": balance,
		"rewarded_stars": rewarded_stars,
		"chapter_rewarded": chapter_rewarded,
		"inventory": inventory,
		"pending_reservations": pending_reservations,
		"delivered_hints": delivered_hints,
		"ledger": ledger,
	}
	data["checksum"] = _checksum(data)
	return data

func _serialize() -> String:
	return JSON.stringify(_build_dict())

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

func _commit_or_rollback(prev: Dictionary, expected_seq: int, expected_tx_id: String, fault: String) -> Dictionary:
	if superseded or read_only:
		_apply_dict(prev)
		return {"status": "read_only", "balance": balance}
	# PT03-F01: Authoritative stale-writer & same-seq conflict check before write.
	if FileAccess.file_exists(journal_path):
		var cur_text := FileAccess.get_file_as_string(journal_path)
		if not is_valid_json(cur_text):
			_apply_dict(prev)
			read_only = true
			last_error = "stale_or_corrupt"
			return {"status": "stale_conflict", "balance": balance}
		var cur_disk: Dictionary = JSON.parse_string(cur_text)
		if int(cur_disk.get("seq", -1)) != int(prev["seq"]) or str(cur_disk.get("checksum", "")) != str(prev["checksum"]):
			_apply_dict(prev)
			read_only = true
			last_error = "stale_conflict"
			return {"status": "stale_conflict", "balance": balance}

	last_tx_id = expected_tx_id
	var payload_dict := _build_dict()
	var expected_checksum := str(payload_dict["checksum"])
	var err := AtomicFile.write(journal_path, JSON.stringify(payload_dict), is_valid_json, fault)
	if err == OK:
		_loaded_checksum = expected_checksum
		return {"status": "ok", "seq": seq, "tx_id": expected_tx_id, "balance": balance}

	# Check primary disk state to distinguish clean rollback vs committed after_rename vs conflict.
	if FileAccess.file_exists(journal_path):
		var disk_text := FileAccess.get_file_as_string(journal_path)
		if is_valid_json(disk_text):
			var disk: Dictionary = JSON.parse_string(disk_text)
			var d_seq := int(disk.get("seq", -1))
			var d_tx := str(disk.get("last_tx_id", ""))
			var d_sum := str(disk.get("checksum", ""))
			if d_seq == expected_seq and d_tx == expected_tx_id and d_sum == expected_checksum:
				_apply_dict(disk)
				_loaded_checksum = d_sum
				return {"status": "ok", "seq": seq, "tx_id": expected_tx_id, "balance": balance}
			if d_seq == int(prev["seq"]) and d_sum == str(prev["checksum"]):
				_apply_dict(prev)
				return {"status": "failed", "error": error_string(err), "balance": balance}
			# Same sequence with different tx_id/checksum or newer sequence -> conflict!
			_apply_dict(prev)
			read_only = true
			last_error = "stale_conflict"
			return {"status": "stale_conflict", "balance": balance}
	_apply_dict(prev)
	read_only = true
	last_error = "unresolved"
	return {"status": "unresolved", "error": error_string(err), "balance": balance}

func booster_count(item: String) -> int:
	return maxi(0, int(inventory.get(item, 0)))

func reward_status_for(level_id: String, earned_stars: int) -> String:
	if read_only:
		return EconomyConfig.REWARD_UNAVAILABLE
	var prev_stars := int(rewarded_stars.get(level_id, 0))
	if clampi(earned_stars, 0, 3) > prev_stars:
		return EconomyConfig.REWARD_PENDING_SETTLEMENT
	return EconomyConfig.REWARD_ALREADY_COLLECTED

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
	var tx_id := "lvl_%s_%d" % [level_id, clamped_stars]
	seq += 1
	rewarded_stars[level_id] = clamped_stars
	balance += delta
	_append_ledger(tx_id, "level_reward", delta, {
		"level_id": level_id,
		"prev_stars": prev_stars,
		"new_stars": clamped_stars,
	})
	var res := _commit_or_rollback(prev, seq, tx_id, fault)
	res["delta"] = delta if res["status"] == "ok" else 0
	return res

func credit_chapter_reward(chapter_id: String, fault := "") -> Dictionary:
	if read_only:
		return {"status": "read_only", "delta": 0, "balance": balance}
	if bool(chapter_rewarded.get(chapter_id, false)):
		return {"status": "noop", "delta": 0, "balance": balance}
	var prev := _snapshot()
	var delta := EconomyConfig.CHAPTER_COMPLETION_REWARD
	var tx_id := "ch_%s" % chapter_id
	seq += 1
	chapter_rewarded[chapter_id] = true
	balance += delta
	_append_ledger(tx_id, "chapter_reward", delta, {"chapter_id": chapter_id})
	var res := _commit_or_rollback(prev, seq, tx_id, fault)
	res["delta"] = delta if res["status"] == "ok" else 0
	return res

func reconcile_from_progress(pstore: ProgressStore, chapters: Array, fault := "") -> Dictionary:
	if read_only or pstore == null or pstore.read_only:
		return {"status": "read_only" if read_only else "noop", "delta": 0, "balance": balance}
	var prev := _snapshot()
	var total_delta := 0
	var last_id := ""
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
					last_id = "reconcile_lvl_%s_%d" % [lid, mini(st, 3)]
					_append_ledger(last_id, "level_reward", d, {"level_id": lid, "stars": mini(st, 3)})
		if ch_id != "" and mandatory_count > 0 and all_mandatory_done and not bool(chapter_rewarded.get(ch_id, false)):
			seq += 1
			chapter_rewarded[ch_id] = true
			balance += EconomyConfig.CHAPTER_COMPLETION_REWARD
			total_delta += EconomyConfig.CHAPTER_COMPLETION_REWARD
			last_id = "reconcile_ch_%s" % ch_id
			_append_ledger(last_id, "chapter_reward", EconomyConfig.CHAPTER_COMPLETION_REWARD, {"chapter_id": ch_id})
	if total_delta == 0:
		return {"status": "noop", "delta": 0, "balance": balance}
	var res := _commit_or_rollback(prev, seq, last_id, fault)
	res["delta"] = total_delta if res["status"] == "ok" else 0
	return res

static func hint_request_id(level_id: String, state_key: String) -> String:
	return "hint_%s_%s" % [level_id, state_key.substr(0, 16)]

static func inspect_compatibility(text: String) -> Dictionary:
	if is_valid_json(text):
		return {"format": "rv1_v1", "compatible": true}
	var j := JSON.new()
	if j.parse(text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return {"format": "corrupt", "compatible": false}
	var d: Dictionary = j.data
	if int(d.get("save_version", 0)) != 1 or d.has("last_tx_id") or d.has("delivered_hints"):
		return {"format": "unsupported_or_corrupt", "compatible": false}
	var pre_core := {
		"save_version": 1,
		"economy_version": str(d.get("economy_version", EconomyConfig.ECONOMY_VERSION)),
		"seq": int(d.get("seq", 0)),
		"balance": int(d.get("balance", 0)),
		"rewarded_stars": _norm_json(d.get("rewarded_stars", {})),
		"chapter_rewarded": _norm_json(d.get("chapter_rewarded", {})),
		"inventory": _norm_json(d.get("inventory", {})),
		"pending_reservations": _norm_json(d.get("pending_reservations", {})),
		"ledger": _norm_json(d.get("ledger", [])),
	}
	var pre_sum := JSON.stringify(pre_core, "", true).sha256_text()
	if str(d.get("checksum", "")) == pre_sum:
		return {"format": "pre_rv1_v1", "compatible": false}
	return {"format": "corrupt", "compatible": false}

static func dry_run_migrate_pre_rv1(text: String) -> Dictionary:
	var compat := inspect_compatibility(text)
	if str(compat.get("format", "")) != "pre_rv1_v1":
		return {"ok": false, "reason": str(compat.get("format", "invalid"))}
	var d: Dictionary = JSON.parse_string(text)
	var ldg: Array = d.get("ledger", [])
	var last_id := "migrated_pre_rv1"
	if not ldg.is_empty() and ldg[-1] is Dictionary:
		last_id = str((ldg[-1] as Dictionary).get("tx_id", last_id))
	var out := {
		"save_version": SAVE_VERSION,
		"economy_version": EconomyConfig.ECONOMY_VERSION,
		"seq": int(d["seq"]),
		"last_tx_id": last_id,
		"balance": int(d["balance"]),
		"rewarded_stars": d.get("rewarded_stars", {}),
		"chapter_rewarded": d.get("chapter_rewarded", {}),
		"inventory": d.get("inventory", {}),
		"pending_reservations": d.get("pending_reservations", {}),
		"delivered_hints": {},
		"ledger": ldg,
	}
	out["checksum"] = _checksum(out)
	var out_str := JSON.stringify(out)
	return {"ok": is_valid_json(out_str), "balance": int(out["balance"]), "json": out_str}

func find_undelivered_hint(level_id: String, state_key: String) -> Dictionary:
	var req_id := hint_request_id(level_id, state_key)
	if not delivered_hints.has(req_id):
		return {}
	var entry: Dictionary = delivered_hints[req_id]
	if bool(entry.get("delivered", false)):
		return {}
	if str(entry.get("level_id", "")) != level_id or str(entry.get("state_key", "")) != state_key:
		return {}
	var out := entry.duplicate(true)
	out["request_id"] = req_id
	return out

func spend_hint_for_request(request_id: String, level_id: String, state_key: String, action_dict: Dictionary, steps_to_win: int, fault := "") -> Dictionary:
	if request_id == "" or state_key == "":
		return {"status": "invalid_request", "balance": balance}
	if delivered_hints.has(request_id):
		var existing: Dictionary = delivered_hints[request_id]
		if str(existing.get("level_id", "")) != level_id or str(existing.get("state_key", "")) != state_key:
			return {"status": "conflicting_request", "balance": balance}
		return {"status": "already_paid", "balance": balance, "hint": existing}
	if read_only:
		return {"status": "read_only", "balance": balance}
	if balance < EconomyConfig.HINT_COST:
		return {"status": "insufficient_funds", "required": EconomyConfig.HINT_COST, "balance": balance}
	var prev := _snapshot()
	seq += 1
	balance -= EconomyConfig.HINT_COST
	delivered_hints[request_id] = {
		"level_id": level_id,
		"state_key": state_key,
		"action": action_dict.duplicate(true),
		"steps_to_win": steps_to_win,
		"delivered": false,
	}
	_append_ledger(request_id, "hint_spend", -EconomyConfig.HINT_COST, {"level_id": level_id, "steps_to_win": steps_to_win})
	return _commit_or_rollback(prev, seq, request_id, fault)

func mark_hint_delivered(request_id: String, fault := "") -> Dictionary:
	if read_only or not delivered_hints.has(request_id):
		return {"status": "noop", "balance": balance}
	var entry: Dictionary = delivered_hints[request_id]
	if bool(entry.get("delivered", false)):
		return {"status": "noop", "balance": balance}
	var prev := _snapshot()
	var tx_id := "hdel_%s" % request_id
	seq += 1
	entry["delivered"] = true
	delivered_hints[request_id] = entry
	_append_ledger(tx_id, "hint_delivered", 0, {"request_id": request_id})
	return _commit_or_rollback(prev, seq, tx_id, fault)

func spend_hint(level_id: String, meta := {}, fault := "") -> Dictionary:
	var req_id := "hint_%s_%d" % [level_id, seq + 1]
	return spend_hint_for_request(req_id, level_id, str(meta.get("state_key", "legacy")), meta, int(meta.get("steps_to_win", 0)), fault)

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
	var tx_id := "buy_%s_%d" % [item, seq + 1]
	seq += 1
	balance -= total_cost
	inventory[item] = booster_count(item) + qty
	_append_ledger(tx_id, "booster_purchase", -total_cost, {"item": item, "qty": qty})
	return _commit_or_rollback(prev, seq, tx_id, fault)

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
	var res_tx := "res_%s" % tx_id
	seq += 1
	inventory[item] = booster_count(item) - 1
	pending_reservations[tx_id] = {"item": item, "amount": 1, "level_id": level_id, "effect_delivered": false}
	_append_ledger(res_tx, "booster_reserve", 0, {"item": item, "level_id": level_id, "tx_id": tx_id})
	return _commit_or_rollback(prev, seq, res_tx, fault)

func mark_booster_delivered(tx_id: String, fault := "") -> Dictionary:
	if read_only or not pending_reservations.has(tx_id):
		return {"status": "noop", "balance": balance}
	var res_info: Dictionary = pending_reservations[tx_id]
	if bool(res_info.get("effect_delivered", false)):
		return {"status": "noop", "balance": balance}
	var prev := _snapshot()
	var del_tx := "bdel_%s" % tx_id
	seq += 1
	res_info["effect_delivered"] = true
	pending_reservations[tx_id] = res_info
	_append_ledger(del_tx, "booster_delivered", 0, {"tx_id": tx_id})
	return _commit_or_rollback(prev, seq, del_tx, fault)

func settle_booster(tx_id: String, fault := "") -> Dictionary:
	if read_only:
		return {"status": "read_only", "balance": balance}
	if not pending_reservations.has(tx_id):
		return {"status": "noop", "balance": balance}
	var prev := _snapshot()
	var res_info: Dictionary = pending_reservations[tx_id]
	var set_tx := "settle_%s" % tx_id
	seq += 1
	pending_reservations.erase(tx_id)
	_append_ledger(set_tx, "booster_settle", 0, res_info)
	return _commit_or_rollback(prev, seq, set_tx, fault)

func release_booster(tx_id: String, fault := "") -> Dictionary:
	if read_only:
		return {"status": "read_only", "balance": balance}
	if not pending_reservations.has(tx_id):
		return {"status": "noop", "balance": balance}
	var prev := _snapshot()
	var res_info: Dictionary = pending_reservations[tx_id]
	var item := str(res_info.get("item", ""))
	var amt := maxi(0, int(res_info.get("amount", 1)))
	var rel_tx := "rel_%s" % tx_id
	seq += 1
	if item != "":
		inventory[item] = booster_count(item) + amt
	pending_reservations.erase(tx_id)
	_append_ledger(rel_tx, "booster_release", 0, res_info)
	return _commit_or_rollback(prev, seq, rel_tx, fault)

## Cold-restart recovery policy for non-persisted gameplay attempts (PT03-F03):
## - Reservations with effect_delivered=false are refunded to inventory.
## - Reservations with effect_delivered=true are settled as consumed.
func reconcile_pending_reservations(fault := "") -> Dictionary:
	if read_only or pending_reservations.is_empty():
		return {"status": "noop", "balance": balance}
	var prev := _snapshot()
	var last_id := ""
	for tx_id in pending_reservations.keys():
		var res_info: Dictionary = pending_reservations[tx_id]
		seq += 1
		if bool(res_info.get("effect_delivered", false)):
			last_id = "rec_settle_%s" % str(tx_id)
			_append_ledger(last_id, "booster_settle", 0, res_info)
		else:
			var item := str(res_info.get("item", ""))
			var amt := maxi(0, int(res_info.get("amount", 1)))
			if item != "":
				inventory[item] = booster_count(item) + amt
			last_id = "rec_rel_%s" % str(tx_id)
			_append_ledger(last_id, "booster_release", 0, res_info)
	pending_reservations.clear()
	return _commit_or_rollback(prev, seq, last_id, fault)

func release_all_pending(fault := "") -> Dictionary:
	return reconcile_pending_reservations(fault)
