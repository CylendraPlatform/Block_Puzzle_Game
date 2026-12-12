class_name AtomicFile
extends RefCounted
## Crash-safe replacement of one save file (R1; docs/architecture/SAVE_FOUNDATION_R1.md).
## Shared by ProgressStore, Catalog (progress.save), Settings and IAP entitlements.
##
## write(): 1. write X.tmp, flush, read it back (must equal the text byte for byte);
##          2. if the current X is valid, COPY it to X.bak (X itself stays in place);
##          3. rename X.tmp over X; 4. read X back and confirm it holds the text.
## The live file is never deleted or moved first, so a reader that only knows X (an older
## binary) never finds it missing because of these steps. A corrupt X is never copied over a
## good X.bak. Rename is the platform rename: atomic on POSIX (Android); on Windows Godot's
## rename replaces an existing file but is not documented as atomic.
##
## read_valid(): the first copy that passes `is_valid`: X, then X.bak. X.tmp is never read
## here: it is a write that was not confirmed (the caller got an error), so accepting it would
## apply an unconfirmed save. ProgressStore keeps its own seq-based recovery, which may use .tmp.

## Fault-injection steps (tests only; production passes ""). Each simulates the process dying
## at that point: nothing after it runs.
##   open         - before the temporary file is created
##   mid_tmp      - while writing the temporary file (a torn X.tmp is left behind)
##   after_tmp    - after the temporary file is flushed and verified, before any replacement
##   mid_backup   - while copying X to X.bak (a torn X.bak is left behind)
##   after_backup - after the backup, before the rename
##   after_rename - after the rename, before the read-back confirmation
const STEPS := ["open", "mid_tmp", "after_tmp", "mid_backup", "after_backup", "after_rename"]

## Replaces `path` with `text`. OK only when the new content is confirmed on disk.
## `is_valid(text) -> bool` decides whether the current file is worth backing up.
static func write(path: String, text: String, is_valid: Callable, fault := "") -> Error:
	var tmp := path + ".tmp"
	var bak := path + ".bak"
	if fault == "open":
		return ERR_CANT_OPEN
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		var open_err := FileAccess.get_open_error()
		return open_err if open_err != OK else ERR_CANT_OPEN
	if fault == "mid_tmp":
		file.store_string(text.substr(0, text.length() / 2))
		file.close()
		return ERR_UNAVAILABLE
	file.store_string(text)
	file.flush()
	var write_err := file.get_error()
	file.close()
	if write_err != OK:
		return write_err
	if FileAccess.get_file_as_string(tmp) != text:
		return ERR_FILE_CORRUPT
	if fault == "after_tmp":
		return ERR_UNAVAILABLE
	if FileAccess.file_exists(path):
		var current := FileAccess.get_file_as_string(path)
		if bool(is_valid.call(current)):
			if fault == "mid_backup":
				_write_raw(bak, current.substr(0, current.length() / 2))
				return ERR_UNAVAILABLE
			var copy_err := DirAccess.copy_absolute(path, bak)
			if copy_err != OK:
				return copy_err
	if fault == "after_backup":
		return ERR_UNAVAILABLE
	var rename_err := DirAccess.rename_absolute(tmp, path)
	if rename_err != OK:
		return rename_err
	if fault == "after_rename":
		return ERR_UNAVAILABLE
	if FileAccess.get_file_as_string(path) != text:
		return ERR_FILE_CORRUPT
	return OK

## {"text": String, "source": "primary" | "backup" | "none"}: the first valid committed copy.
static func read_valid(path: String, is_valid: Callable) -> Dictionary:
	for item in [["", "primary"], [".bak", "backup"]]:
		var candidate := path + str(item[0])
		if not FileAccess.file_exists(candidate):
			continue
		var text := FileAccess.get_file_as_string(candidate)
		if bool(is_valid.call(text)):
			return {"text": text, "source": str(item[1])}
	return {"text": "", "source": "none"}

## True when `text` parses as a JSON object (the shape of every R1 save file).
static func is_json_object(text: String) -> bool:
	var json := JSON.new()
	return json.parse(text) == OK and json.data is Dictionary

static func _write_raw(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()
