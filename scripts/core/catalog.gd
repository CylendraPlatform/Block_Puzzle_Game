class_name Catalog
extends RefCounted
## Shared level discovery + progress persistence (used by Game and LevelSelect).

const LEVELS_DIR := "res://levels"
const SAVE_PATH := "user://progress.save"
## Test seam, never set in production: an AtomicFile step at which the next progress write stops.
static var fault := ""

static func list_paths() -> Array[String]:
	var out: Array[String] = []
	var d := DirAccess.open(LEVELS_DIR)
	if d:
		d.list_dir_begin()
		var f := d.get_next()
		while f != "":
			if f.ends_with(".json"):
				out.append(LEVELS_DIR + "/" + f)
			f = d.get_next()
		d.list_dir_end()
	out.sort()
	if out.is_empty():
		for i in range(1, 201):
			var p := "%s/level_%03d.json" % [LEVELS_DIR, i]
			if FileAccess.file_exists(p):
				out.append(p)
	return out

static func load_level(path: String) -> Level:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var data: Variant = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return null
	return Level.from_dict(data)

## Where the last progress read came from: "primary", "backup" (progress.save missing or
## invalid, its .bak valid), "none" (no save yet) or "unreadable" (files exist, none valid).
static var load_source := "none"
## Upper bound for any stored count: far above real progress, below int overflow.
const MAX_COUNT := 1000000000

static func load_unlocked() -> int:
	return int(load_progress()["unlocked"])

## Full progress dict: {"unlocked": int, "stars": {idxStr: int}}. R1: progress.save, else its
## .bak (never .tmp). Reading never writes. When neither copy is valid the defaults are only
## in memory: the files stay as they are, and save_progress keeps their bytes before replacing them.
static func load_progress() -> Dictionary:
	var out := {"unlocked": 0, "stars": {}}
	var found := AtomicFile.read_valid(SAVE_PATH, is_valid_progress)
	var source := str(found["source"])
	if source == "none" and (FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(SAVE_PATH + ".bak")):
		source = "unreadable"
	if source != load_source and source in ["backup", "unreadable"]:
		push_warning("progress.save: %s" % ("invalid or missing; loaded its backup" if source == "backup" else "no valid copy; progress not loaded, files kept"))
	load_source = source
	if source != "primary" and source != "backup":
		return out
	var data: Dictionary = JSON.parse_string(str(found["text"]))
	out["unlocked"] = int(data["unlocked"])
	out["stars"] = data.get("stars", {})
	return out

## A Classic progress file as any version of the game wrote it: a JSON object with a whole
## "unlocked" >= 0 and, when present (added in Phase D), "stars" mapping keys to whole
## numbers >= 0. Anything else is not progress: never loaded, never backed up.
static func is_valid_progress(text: String) -> bool:
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary or not _is_count(json.data.get("unlocked")):
		return false
	var stars: Variant = json.data.get("stars", {})
	return stars is Dictionary and stars.values().all(_is_count)

static func _is_count(v: Variant) -> bool:
	return (typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT) and v >= 0 and v <= MAX_COUNT and float(v) == floorf(float(v))

## Writes progress.save with AtomicFile (R1): tmp, flush, read-back, .bak of the valid current
## file, rename, confirm. The file format is unchanged. Returns OK only when confirmed on disk;
## on failure the previous progress.save stays in place.
static func save_progress(p: Dictionary) -> Error:
	var kept := AtomicFile.keep_invalid(SAVE_PATH, is_valid_progress)
	if kept != OK:
		push_warning("progress.save: could not keep an unreadable copy (%s); not saved" % error_string(kept))
		return kept
	return AtomicFile.write(SAVE_PATH, JSON.stringify(p), is_valid_progress, fault)

## Never lowers the unlocked count: a stale caller cannot roll progress back.
static func save_unlocked(n: int) -> Error:
	var p := load_progress()
	if n <= int(p["unlocked"]):
		return OK
	p["unlocked"] = n
	return save_progress(p)

static func get_stars(index: int) -> int:
	return int(load_progress()["stars"].get(str(index), 0))

## Record stars for a level (only upgrades an existing rating).
static func set_stars(index: int, stars: int) -> Error:
	var p := load_progress()
	var key := str(index)
	if stars > int(p["stars"].get(key, 0)):
		p["stars"][key] = stars
		return save_progress(p)
	return OK

## One win on the legacy route as a single write: unlocked becomes at least index + 1 and the
## stars only ever improve. Repeating it changes nothing (no second write). OK when nothing
## needed saving or the write was confirmed.
static func record_win(index: int, stars: int) -> Error:
	var p := load_progress()
	var key := str(index)
	var changed := false
	if index + 1 > int(p["unlocked"]):
		p["unlocked"] = index + 1
		changed = true
	if stars > int(p["stars"].get(key, 0)):
		p["stars"][key] = stars
		changed = true
	return save_progress(p) if changed else OK

## Star rating from moves taken vs the level's par (shortest solution).
static func star_rating(moves: int, par: int) -> int:
	if par <= 0:
		return 3
	if moves <= par:
		return 3
	if moves <= par + maxi(2, int(ceil(par * 0.5))):
		return 2
	return 1
