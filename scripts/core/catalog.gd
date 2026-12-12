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

static func load_unlocked() -> int:
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return 0
	var data: Variant = JSON.parse_string(f.get_as_text())
	if typeof(data) == TYPE_DICTIONARY and data.has("unlocked"):
		return int(data["unlocked"])
	return 0

## Full progress dict: {"unlocked": int, "stars": {idxStr: int}}.
static func load_progress() -> Dictionary:
	var out := {"unlocked": 0, "stars": {}}
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return out
	var data: Variant = JSON.parse_string(f.get_as_text())
	if typeof(data) == TYPE_DICTIONARY:
		out["unlocked"] = int(data.get("unlocked", 0))
		if data.get("stars", null) is Dictionary:
			out["stars"] = data["stars"]
	return out

## Writes progress.save with AtomicFile (R1): tmp, flush, read-back, .bak of the valid current
## file, rename, confirm. The file format is unchanged. Returns OK only when confirmed on disk;
## on failure the previous progress.save stays in place.
static func save_progress(p: Dictionary) -> Error:
	return AtomicFile.write(SAVE_PATH, JSON.stringify(p), AtomicFile.is_json_object, fault)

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
