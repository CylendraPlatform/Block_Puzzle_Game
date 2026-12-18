class_name ProgressStore
extends RefCounted
## Versioned, crash-safe player progress (M1.3-A, docs/architecture/M1_3_UNIFIED_GAMEPLAY_PLAN.md §5).
## Not wired to gameplay yet: the live route still uses Catalog and progress.save.
##
## Files in `dir`: progress_v2.save is authoritative (+ .tmp / .bak from the write protocol).
## progress.save is the legacy v1 file: never deleted, max-merged into Classic on every load,
## and dual-written for Classic while the rollback window is open.

const SAVE_VERSION := 2
const V2_FILE := "progress_v2.save"
const V1_FILE := "progress.save"
const CLASSIC := "classic"
const CHAPTER1 := "chapter1"
const MAX_STARS := 3

var dir := "user://"
var classic_count := 100
## Classic completions are also written to progress.save in the legacy format.
var dual_write_v1 := true
## Controls whether _load() reads/migrates legacy progress.save. Disabled for isolated commercial stores.
var migrate_v1 := true
## Controls whether _load() considers .tmp files. Disabled for commercial stores (R301-RV1-F01).
var recover_tmp := true
## Campaign keys ensured on load. Empty = legacy defaults (CLASSIC + CHAPTER1).
var _ensure_campaigns_list: Array = []
## Test seam, never set in production: simulates failure to remove aborted .tmp file.
var _fail_tmp_cleanup := false
## {campaign: {"unlocked": int, "stars": {level_id: int}}}
var campaigns := {}
var seq := 0
var migration := {}
## A newer save_version was found: nothing is written.
var read_only := false
## primary | tmp | backup | migrated | fresh | newer_version
var load_source := ""
## The last v1 dual-write failed; the next save retries it.
var pending_v1 := false
## open() rewrote progress.save because it was missing, corrupt or behind Classic.
var v1_resynced := false
var warnings: PackedStringArray = []
## Test seam, never set in production: comma-separated "<file>:<step>" entries stop
## _atomic_write at that step (AtomicFile.STEPS: open = the write fails before touching disk;
## mid_tmp, after_tmp, mid_backup, after_backup, after_rename = the process died there),
## e.g. "progress_v2.save:open,progress.save:open".
var _crash_at := ""

## Loads (with recovery, migration and the v1 merge) from `base_dir`.
static func open(base_dir := "user://", classic_levels := 100) -> ProgressStore:
	return open_configured(base_dir, {"classic_count": classic_levels})

## Opens a ProgressStore with isolation/migration options applied BEFORE _load().
static func open_configured(base_dir := "user://", options: Dictionary = {}) -> ProgressStore:
	var store := ProgressStore.new()
	store.dir = base_dir if base_dir.ends_with("/") else base_dir + "/"
	store.classic_count = int(options.get("classic_count", 100))
	store.dual_write_v1 = bool(options.get("dual_write_v1", true))
	store.migrate_v1 = bool(options.get("migrate_v1", true))
	store.recover_tmp = bool(options.get("recover_tmp", true))
	var ensure: Variant = options.get("ensure_campaigns", [])
	if ensure is Array:
		store._ensure_campaigns_list = ensure.duplicate()
	store._load()
	return store

static func classic_id(index: int) -> String:
	return "legacy-%d" % (index + 1)

func unlocked(campaign: String) -> int:
	if not campaigns.has(campaign) or not (campaigns[campaign] is Dictionary):
		return 0
	return int((campaigns[campaign] as Dictionary).get("unlocked", 0))

func stars(campaign: String, level_id: String) -> int:
	if not campaigns.has(campaign) or not (campaigns[campaign] is Dictionary):
		return 0
	var st: Variant = (campaigns[campaign] as Dictionary).get("stars", {})
	return int((st as Dictionary).get(level_id, 0)) if st is Dictionary else 0

## Records a completed level with durable confirmation (R3-IR-003, R301-F01, R301-F02).
## Rejects stale stores, reconciles persisted seq + checksum + exact state, and cleans up
## aborted .tmp files on known failed writes so cold reopen never unlocks failed progress.
func record_confirmed_completion(campaign: String, level_id: String, order_index: int, earned: int) -> Dictionary:
	if read_only:
		return {"ok": false, "status": "read_only", "v2": ERR_UNAUTHORIZED, "v1": ERR_UNAUTHORIZED}
	var disk_seq := _persisted_seq()
	if disk_seq > seq:
		read_only = true
		warnings.append("stale store conflict: disk seq %d > memory seq %d" % [disk_seq, seq])
		return {"ok": false, "status": "stale_conflict", "v2": ERR_ALREADY_EXISTS, "v1": -1}
	if disk_seq == seq and FileAccess.file_exists(_path(V2_FILE)) and not _persisted_matches_current_campaigns():
		read_only = true
		warnings.append("stale store conflict: disk seq %d has inconsistent state" % disk_seq)
		return {"ok": false, "status": "stale_conflict", "v2": ERR_ALREADY_EXISTS, "v1": -1}
	var prev_all: Dictionary = campaigns.duplicate(true)
	var c := _campaign(campaign)
	var prev_unlocked := int(c["unlocked"])
	var prev_stars: Dictionary = (c["stars"] as Dictionary).duplicate(true)
	var prev_seq := seq
	var s := clampi(earned, 1, MAX_STARS)
	var target_stars := maxi(s, int(c["stars"].get(level_id, 0)))
	var target_unlocked := maxi(prev_unlocked, order_index + 1)
	var expected_seq := prev_seq + 1
	c["stars"][level_id] = target_stars
	c["unlocked"] = target_unlocked
	var expected_campaign: Dictionary = c.duplicate(true)
	var res := save()
	if _reconcile_persisted_commit(campaign, expected_seq, expected_campaign, prev_all):
		return {"ok": true, "status": "saved", "v2": OK, "v1": int(res.get("v1", -1))}
	# Roll back in-memory mutations when persisted state does not confirm this transaction.
	c["unlocked"] = prev_unlocked
	c["stars"] = prev_stars
	seq = prev_seq
	var tmp_path := _path(V2_FILE + ".tmp")
	if FileAccess.file_exists(tmp_path):
		var rm_err: Error = FAILED if _fail_tmp_cleanup else DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
		if rm_err != OK and FileAccess.file_exists(tmp_path):
			read_only = true
			return {"ok": false, "status": "unresolved", "v2": int(res.get("v2", FAILED)), "v1": int(res.get("v1", -1))}
	return {"ok": false, "status": "failed", "v2": int(res.get("v2", FAILED)), "v1": int(res.get("v1", -1))}

func _persisted_matches_current_campaigns() -> bool:
	var p := _path(V2_FILE)
	if not FileAccess.file_exists(p):
		return true
	var parsed := _parse_v2(FileAccess.get_file_as_string(p))
	if parsed.is_empty() or parsed.has("newer"):
		return false
	var camps: Variant = parsed.get("campaigns", {})
	if not (camps is Dictionary):
		return false
	var dc: Dictionary = camps
	for k in campaigns.keys():
		if not dc.has(k) or not _campaign_state_equals(dc[k], campaigns[k]):
			return false
	return true

func _persisted_seq() -> int:
	var p := _path(V2_FILE)
	if not FileAccess.file_exists(p):
		return -1
	var parsed := _parse_v2(FileAccess.get_file_as_string(p))
	if parsed.is_empty():
		return -1
	if parsed.has("newer"):
		return 2147483647
	return int(parsed.get("seq", -1))

func _reconcile_persisted_commit(campaign: String, expected_seq: int, expected_campaign: Dictionary, prev_all: Dictionary) -> bool:
	var p := _path(V2_FILE)
	if not FileAccess.file_exists(p):
		return false
	var parsed := _parse_v2(FileAccess.get_file_as_string(p))
	if parsed.is_empty() or parsed.has("newer"):
		return false
	if int(parsed.get("seq", -1)) != expected_seq:
		return false
	var camps: Dictionary = parsed.get("campaigns", {})
	if not camps.has(campaign) or not (camps[campaign] is Dictionary):
		return false
	if not _campaign_state_equals(camps[campaign], expected_campaign):
		return false
	for k in prev_all.keys():
		if str(k) == campaign:
			continue
		if not camps.has(k) or not _campaign_state_equals(camps[k], prev_all[k]):
			return false
	return true

static func _campaign_state_equals(a: Variant, b: Variant) -> bool:
	if not (a is Dictionary) or not (b is Dictionary):
		return false
	var da: Dictionary = a
	var db: Dictionary = b
	if int(da.get("unlocked", -1)) != int(db.get("unlocked", -1)):
		return false
	var sa: Variant = da.get("stars", {})
	var sb: Variant = db.get("stars", {})
	if not (sa is Dictionary) or not (sb is Dictionary):
		return false
	var dsa: Dictionary = sa
	var dsb: Dictionary = sb
	if dsa.size() != dsb.size():
		return false
	for k in dsa.keys():
		if not dsb.has(k) or int(dsa[k]) != int(dsb[k]):
			return false
	return true

## Records a completed level: stars only ever improve; `unlocked` becomes at least
## order_index + 1 (order_index is the level's 0-based position in its campaign).
## Returns save() results.
func record_completion(campaign: String, level_id: String, order_index: int, earned: int) -> Dictionary:
	if read_only:
		return {"v2": ERR_UNAUTHORIZED, "v1": ERR_UNAUTHORIZED}
	var c := _campaign(campaign)
	var s := clampi(earned, 1, MAX_STARS)
	if s > int(c["stars"].get(level_id, 0)):
		c["stars"][level_id] = s
	c["unlocked"] = maxi(int(c["unlocked"]), order_index + 1)
	return save()

## Writes v2, then (Classic dual-write) v1. The two writes are independent: a failure of one
## never prevents the other, and a failed v1 write is retried on the next save.
## Returns {"v2": Error, "v1": Error or -1 when dual-write is off}.
func save() -> Dictionary:
	if read_only:
		return {"v2": ERR_UNAUTHORIZED, "v1": ERR_UNAUTHORIZED}
	var v2 := _write_v2()
	if v2 != OK:
		warnings.append("progress_v2.save write failed (%s); state kept in memory" % error_string(v2))
	var v1 := -1
	if dual_write_v1:
		v1 = _write_v1()
		pending_v1 = v1 != OK
		if pending_v1:
			warnings.append("progress.save dual-write failed (%s); will retry" % error_string(v1))
	return {"v2": v2, "v1": v1}

## Verified preflight before installing an older, legacy-only build: makes progress.save hold
## exactly the Classic progress and confirms it reads back the way the legacy Catalog reads it.
## {"ok": false, "reason"} means the downgrade is not safe yet; nothing is ever claimed on failure.
func prepare_for_downgrade() -> Dictionary:
	if read_only:
		return {"ok": false, "reason": "a newer save_version is present; this build cannot vouch for it"}
	if not _v1_matches():
		var err := _write_v1()
		if err != OK:
			pending_v1 = true
			return {"ok": false, "reason": "progress.save write failed (%s)" % error_string(err)}
	if not _v1_matches():
		return {"ok": false, "reason": "progress.save does not read back as the Classic progress"}
	pending_v1 = false
	return {"ok": true, "reason": "", "unlocked": unlocked(CLASSIC), "stars": int(_campaign(CLASSIC)["stars"].size())}

# --- loading -------------------------------------------------------------------------

func _load() -> void:
	var best := {}
	var best_source := ""
	var scan_items := [["", "primary"], [".tmp", "tmp"], [".bak", "backup"]] if recover_tmp else [["", "primary"], [".bak", "backup"]]
	for item in scan_items:
		var path := _path(V2_FILE + str(item[0]))
		if not FileAccess.file_exists(path):
			continue
		var parsed := _parse_v2(FileAccess.get_file_as_string(path))
		if parsed.has("newer"):
			# Never write over data from a newer build.
			read_only = true
			load_source = "newer_version"
			var raw_campaigns = parsed["raw"].get("campaigns", {})
			campaigns = raw_campaigns if raw_campaigns is Dictionary else {}
			warnings.append("%s has save_version %d > %d; read-only" % [path.get_file(), int(parsed["version"]), SAVE_VERSION])
			_ensure_campaigns()
			return
		if parsed.is_empty():
			warnings.append("%s is invalid; ignored" % path.get_file())
			continue
		if best.is_empty() or int(parsed["seq"]) > int(best["seq"]):
			best = parsed
			best_source = str(item[1])
	if not recover_tmp and FileAccess.file_exists(_path(V2_FILE + ".tmp")):
		warnings.append("unconfirmed temporary save ignored; kept committed primary/backup")
	var changed := false
	if best.is_empty():
		var v1 := _read_v1() if migrate_v1 else {}
		campaigns = {}
		_ensure_campaigns()
		if not v1.is_empty():
			_merge_classic(v1)
			load_source = "migrated"
		else:
			load_source = "fresh"
		migration = {
			"from": V1_FILE,
			"source_version": 1,
			"source_sha256": FileAccess.get_sha256(_path(V1_FILE)) if migrate_v1 and FileAccess.file_exists(_path(V1_FILE)) else "",
			"at_unix": int(Time.get_unix_time_from_system()),
		}
		changed = migrate_v1 or not _ensure_campaigns_list.is_empty()
	else:
		campaigns = best["campaigns"]
		seq = int(best["seq"])
		migration = best["migration"]
		load_source = best_source
		_ensure_campaigns()
		if best_source != "primary":
			warnings.append("recovered progress from %s" % best_source)
			changed = true
		if migrate_v1 and _merge_classic(_read_v1()):
			changed = true
	if changed:
		var err := _write_v2()
		if err != OK:
			warnings.append("could not persist loaded progress (%s)" % error_string(err))
	_resync_v1()

## Heals progress.save at every launch: if it is missing, corrupt, or behind Classic (an
## interrupted or failed dual-write, or a crash mid-write), rewrite it from Classic so the
## legacy engine or an older binary sees the player's real progress.
func _resync_v1() -> void:
	if not dual_write_v1 or _v1_matches():
		return
	var err := _write_v1()
	v1_resynced = err == OK
	pending_v1 = err != OK
	if err == OK:
		warnings.append("progress.save was out of date and has been rewritten from Classic")
	else:
		warnings.append("progress.save is out of date and could not be rewritten (%s)" % error_string(err))

## Max-merge of legacy progress into Classic. Returns true when anything grew.
func _merge_classic(v1: Dictionary) -> bool:
	if v1.is_empty():
		return false
	var c := _campaign(CLASSIC)
	var grew := false
	if int(v1["unlocked"]) > int(c["unlocked"]):
		c["unlocked"] = int(v1["unlocked"])
		grew = true
	for id in v1["stars"].keys():
		if int(v1["stars"][id]) > int(c["stars"].get(id, 0)):
			c["stars"][id] = int(v1["stars"][id])
			grew = true
	return grew

## Legacy progress from every legacy copy — progress.save plus the .tmp / .bak an interrupted
## dual-write can leave — max-merged ({"unlocked", "stars": {legacy-N: 1..3}}; {} if none).
## Each copy is progress the player really reached, so taking the maximum never invents any.
func _read_v1() -> Dictionary:
	var out := {}
	for suffix in ["", ".tmp", ".bak"]:
		var one := _read_v1_file(_path(V1_FILE + suffix))
		if one.is_empty():
			continue
		if out.is_empty():
			out = one
			continue
		out["unlocked"] = maxi(int(out["unlocked"]), int(one["unlocked"]))
		for id in one["stars"].keys():
			out["stars"][id] = maxi(int(out["stars"].get(id, 0)), int(one["stars"][id]))
	return out

## One legacy file. Malformed values are skipped or clamped with a warning, never fatal.
func _read_v1_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var label := path.get_file()
	var raw: Variant = _parse_json(FileAccess.get_file_as_string(path))
	if not raw is Dictionary:
		warnings.append("%s is not valid JSON; ignored" % label)
		return {}
	var out := {"unlocked": 0, "stars": {}}
	var u: Variant = _whole(raw.get("unlocked", 0))
	if u == null or int(u) < 0:
		warnings.append("%s unlocked is invalid; using 0" % label)
	else:
		out["unlocked"] = mini(int(u), classic_count)
	var raw_stars: Variant = raw.get("stars", {})
	if raw_stars is Dictionary:
		for key in raw_stars.keys():
			var index := str(key)
			var value: Variant = _whole(raw_stars[key])
			if not index.is_valid_int() or int(index) < 0 or int(index) >= classic_count:
				warnings.append("%s star key %s skipped" % [label, index])
				continue
			if value == null or int(value) <= 0:
				warnings.append("%s star value for %s skipped" % [label, index])
				continue
			out["stars"][classic_id(int(index))] = mini(int(value), MAX_STARS)
	elif raw_stars != null:
		warnings.append("%s stars is not a map; ignored" % label)
	return out

## Validates one v2 file. Returns {} when invalid, {"newer": true, ...} for a newer version,
## otherwise {"seq", "campaigns", "migration"}.
func _parse_v2(text: String) -> Dictionary:
	var raw: Variant = _parse_json(text)
	if not raw is Dictionary:
		return {}
	var version: Variant = _whole(raw.get("save_version"))
	if version == null:
		return {}
	if int(version) > SAVE_VERSION:
		return {"newer": true, "version": int(version), "raw": raw}
	if int(version) != SAVE_VERSION:
		return {}
	var s: Variant = _whole(raw.get("seq"))
	if s == null or int(s) < 0:
		return {}
	var camps: Variant = _normalize_campaigns(raw.get("campaigns"))
	if camps == null:
		return {}
	if str(raw.get("checksum", "")) != _checksum(int(s), camps):
		return {}
	var mig: Variant = raw.get("migration", {})
	return {"seq": int(s), "campaigns": camps, "migration": mig if mig is Dictionary else {}}

## Integer-normalised copy of a campaigns map, or null when its shape is wrong.
static func _normalize_campaigns(value: Variant) -> Variant:
	if not value is Dictionary:
		return null
	var out := {}
	for name in value.keys():
		var c: Variant = value[name]
		if not c is Dictionary:
			return null
		var u: Variant = _whole(c.get("unlocked"))
		if u == null or int(u) < 0 or not c.get("stars") is Dictionary:
			return null
		var st := {}
		for id in c["stars"].keys():
			var v: Variant = _whole(c["stars"][id])
			if v == null or int(v) < 1 or int(v) > MAX_STARS:
				return null
			st[str(id)] = int(v)
		out[str(name)] = {"unlocked": int(u), "stars": st}
	return out

static func _checksum(save_seq: int, camps: Dictionary) -> String:
	var canonical := {"save_version": SAVE_VERSION, "seq": save_seq, "campaigns": camps}
	return JSON.stringify(canonical, "", true).sha256_text()

## Parses JSON without logging engine errors (a damaged save is an expected, handled case).
static func _parse_json(text: String) -> Variant:
	var json := JSON.new()
	if json.parse(text) != OK:
		return null
	return json.data

## int, or a float with no fractional part, as int; anything else null.
static func _whole(value: Variant) -> Variant:
	if typeof(value) == TYPE_INT:
		return value
	if typeof(value) == TYPE_FLOAT and is_finite(value) and value == floorf(value):
		return int(value)
	return null

# --- writing -------------------------------------------------------------------------

func _write_v2() -> Error:
	seq += 1
	var camps: Variant = _normalize_campaigns(campaigns)
	if camps == null:
		return ERR_INVALID_DATA
	var payload := {
		"save_version": SAVE_VERSION,
		"seq": seq,
		"campaigns": camps,
		"migration": migration,
		"checksum": _checksum(seq, camps),
	}
	return _atomic_write(V2_FILE, JSON.stringify(payload, "", true), func(text: String) -> bool:
		var parsed := _parse_v2(text)
		return not parsed.is_empty() and not parsed.has("newer"))

## Writes progress.save in exactly the format the legacy Catalog writes.
## R1-F01: the same validity rule as Catalog, and an unreadable copy's bytes are kept first, so
## the startup resync can never replace the valid .bak with a malformed primary or destroy one.
func _write_v1() -> Error:
	var kept := AtomicFile.keep_invalid(_path(V1_FILE), Catalog.is_valid_progress)
	if kept != OK:
		warnings.append("progress.save: could not keep an unreadable copy (%s); not rewritten" % error_string(kept))
		return kept
	return _atomic_write(V1_FILE, JSON.stringify(_legacy_payload()), Catalog.is_valid_progress)

## Classic as the legacy Catalog stores it: {"unlocked", "stars": {"<0-based index>": n}}.
func _legacy_payload() -> Dictionary:
	var c := _campaign(CLASSIC)
	var legacy_stars := {}
	for id in c["stars"].keys():
		var text := str(id)
		if not text.begins_with("legacy-"):
			continue
		var number := text.trim_prefix("legacy-")
		if not number.is_valid_int() or int(number) < 1 or int(number) > classic_count:
			continue
		legacy_stars[str(int(number) - 1)] = int(c["stars"][id])
	return {"unlocked": mini(int(c["unlocked"]), classic_count), "stars": legacy_stars}

## What the legacy Catalog.load_progress() returns for a progress.save text ("" = missing):
## defaults {0, {}} when missing or unparseable, otherwise its unlocked and stars map.
static func _legacy_view(text: String) -> Dictionary:
	var out := {"unlocked": 0, "stars": {}}
	var data: Variant = _parse_json(text)
	if data is Dictionary:
		var u: Variant = _whole(data.get("unlocked", 0))
		out["unlocked"] = int(u) if u != null else 0
		if data.get("stars", null) is Dictionary:
			out["stars"] = data["stars"]
	return out

## True when progress.save, read the way the legacy Catalog reads it, shows exactly Classic.
func _v1_matches() -> bool:
	var path := _path(V1_FILE)
	var view := _legacy_view(FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else "")
	var want := _legacy_payload()
	if int(view["unlocked"]) != int(want["unlocked"]):
		return false
	var keys := {}
	for k in view["stars"].keys():
		keys[str(k)] = true
	for k in want["stars"].keys():
		keys[str(k)] = true
	for k in keys.keys():
		var have: Variant = _whole(view["stars"].get(k, 0))
		if have == null or int(have) != int(want["stars"].get(k, 0)):
			return false
	return true

## Crash-safe replace (plan §5.3), shared with the other save files: AtomicFile.write (tmp,
## flush, read-back, copy the valid current file to .bak, rename, confirm).
func _atomic_write(name: String, text: String, is_valid: Callable) -> Error:
	return AtomicFile.write(_path(name), text, is_valid, _fault_step(name))

# --- helpers -------------------------------------------------------------------------

## The AtomicFile step _crash_at names for `name` ("" = none).
func _fault_step(name: String) -> String:
	if _crash_at == "":
		return ""
	for entry in _crash_at.split(","):
		if entry.begins_with(name + ":"):
			return entry.trim_prefix(name + ":")
	return ""

func _path(name: String) -> String:
	return dir + name

func _campaign(name: String) -> Dictionary:
	if not campaigns.has(name) or not campaigns[name] is Dictionary:
		campaigns[name] = {"unlocked": 0, "stars": {}}
	return campaigns[name]

func _ensure_campaigns() -> void:
	if not _ensure_campaigns_list.is_empty():
		for c in _ensure_campaigns_list:
			_campaign(str(c))
		return
	_campaign(CLASSIC)
	_campaign(CHAPTER1)
