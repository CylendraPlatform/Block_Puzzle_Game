extends SceneTree
## R1 save foundation (docs/architecture/SAVE_FOUNDATION_R1.md): AtomicFile interrupted at
## every step, recovery and repeated recovery, historical byte-level fixtures, the hardened
## Catalog / Settings / IAP writers, the Progress interface and campaign isolation.
## Every file lives under user://r1_test/; the real save files are hashed before and after the
## run and must be unchanged. Settings and IAP are fresh instances, never the live autoloads.
##   godot --headless --path . --script res://test/test_save_foundation.gd

const ROOT := "user://r1_test/"
const FIX := "res://test/fixtures/saves/"
const REAL := ["user://progress.save", "user://progress_v2.save", "user://settings.save", "user://entitlements.save",
	"user://chapter1/progress_v2.save", "user://gate_proto/progress_v2.save"]
const OLD := "{\"v\":1,\"name\":\"previous\"}"
const NEW := "{\"v\":2,\"name\":\"next save\",\"pad\":\"xxxxxxxxxxxx\"}"

## Each section ends with _end(name); _run checks that it did. A SCRIPT ERROR or an early return
## aborts a section without a FAIL line, so a missing sentinel fails the run.
const SECTIONS := ["_atomic_fault_matrix", "_atomic_first_write", "_atomic_torn_copies_rejected", "_atomic_backup_failure_detected", "_after_rename_semantics", "_progress_store_every_step", "_progress_recovery_interrupted_and_repeated", "_progress_fixtures", "_catalog", "_catalog_recovery", "_keep_invalid_preservation", "_settings", "_iap", "_iap_purchase_result", "_settings_ui_live", "_interface_and_isolation", "_recovery_never_crosses_campaigns"]
## Every check made before the final count check: section checks, one end check per section and
## the real-data hash check. A lower count (a skipped loop, a section that did less) fails the run.
const EXPECTED_CHECKS := 222
var _ended := ""
var _fails := 0
var _checks := 0

func _initialize() -> void:
	_run()

func _run() -> void:
	await process_frame
	print("== test_save_foundation ==")
	var real := _real_hashes()
	_remove_tree(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT)
	for name in SECTIONS:
		_ended = ""
		call(name)
		_ok(_ended == name, "section %s ran to its end" % name)
	_remove_tree(ROOT)
	var after := _real_hashes()
	for i in REAL.size():
		print("  SHA256  %s  before=%s  after=%s" % [REAL[i], real[i], after[i]])
	_ok(after == real, "the real save files (progress, settings, entitlements, chapter1/, gate_proto/) are unchanged (SHA-256)")
	var ran := _checks
	_ok(ran == EXPECTED_CHECKS, "every expected check ran (%d of %d, plus this one)" % [ran, EXPECTED_CHECKS])
	print("== done: %d check(s), %d failure(s) ==" % [_checks, _fails])
	quit(mini(_fails, 255))

# --- AtomicFile ----------------------------------------------------------------------

func _atomic_fault_matrix() -> void:
	for step in AtomicFile.STEPS:
		var path := _case("atomic_" + step) + "f.save"
		_put(path, OLD)
		var err := AtomicFile.write(path, NEW, AtomicFile.is_json_object, step)
		_ok(err != OK, "%s: the interrupted write reports failure (%s)" % [step, error_string(err)])
		var got := AtomicFile.read_valid(path, AtomicFile.is_json_object)
		var want := NEW if step == "after_rename" else OLD
		_ok(str(got["text"]) == want and str(got["source"]) == "primary",
			"%s: the committed file is %s, never a torn copy" % [step, "the new save (the rename had happened)" if step == "after_rename" else "the previous save"])
		var again := AtomicFile.write(path, NEW, AtomicFile.is_json_object)
		_ok(again == OK and _read(path) == NEW and AtomicFile.is_json_object(_read(path + ".bak")),
			"%s: the next save succeeds and leaves a valid .bak" % step)
	_end("_atomic_fault_matrix")

func _atomic_first_write() -> void:
	for step in AtomicFile.STEPS:
		var path := _case("first_" + step) + "f.save"
		var err := AtomicFile.write(path, NEW, AtomicFile.is_json_object, step)
		var got := AtomicFile.read_valid(path, AtomicFile.is_json_object)
		if step == "mid_backup":
			# A first save has nothing to back up, so this step never runs and the save completes.
			_ok(err == OK and str(got["text"]) == NEW and not FileAccess.file_exists(path + ".bak"), "mid_backup on a first save: no backup step; the save completes and is confirmed")
			continue
		var ok := err != OK and (str(got["text"]) == NEW if step == "after_rename" else str(got["source"]) == "none")
		_ok(ok, "%s on a first save: nothing half-written is ever read (source %s)" % [step, got["source"]])
	_end("_atomic_first_write")

func _atomic_torn_copies_rejected() -> void:
	var dir := _case("torn")
	var path := dir + "f.save"
	_put(path, OLD)
	_ok(AtomicFile.write(path, NEW, AtomicFile.is_json_object) == OK and _read(path + ".bak") == OLD, "a normal save backs up the previous file")
	_put(path, NEW.substr(0, 9))
	var got := AtomicFile.read_valid(path, AtomicFile.is_json_object)
	_ok(str(got["source"]) == "backup" and str(got["text"]) == OLD, "torn primary: the last committed backup is read")
	_ok(AtomicFile.write(path, NEW, AtomicFile.is_json_object) == OK and _read(path + ".bak") == OLD, "a torn primary is never copied over the good .bak")
	_put(path, "{")
	_put(path + ".bak", "{\"v\"")
	_put(path + ".tmp", NEW)
	_ok(str(AtomicFile.read_valid(path, AtomicFile.is_json_object)["source"]) == "none", "torn primary and torn .bak: nothing is accepted, and an unconfirmed .tmp is never applied")
	_end("_atomic_torn_copies_rejected")

## Review item 2: with a valid save present, a backup failure is really injected (a torn .bak
## is on disk) and detected (error returned); a real copy failure is detected the same way.
func _atomic_backup_failure_detected() -> void:
	var dir := _case("backup_fail")
	var path := dir + "f.save"
	_put(path, OLD)
	var err := AtomicFile.write(path, NEW, AtomicFile.is_json_object, "mid_backup")
	var bak := _read(path + ".bak")
	_ok(err != OK and FileAccess.file_exists(path + ".bak") and not AtomicFile.is_json_object(bak) and bak.length() > 0,
		"mid_backup with a valid save: the fault is injected (torn .bak on disk) and reported (%s)" % error_string(err))
	_ok(_read(path) == OLD and str(AtomicFile.read_valid(path, AtomicFile.is_json_object)["text"]) == OLD, "mid_backup: the previous save stays the committed copy")
	_ok(AtomicFile.write(path, NEW, AtomicFile.is_json_object) == OK and _read(path + ".bak") == OLD, "the next save replaces the torn .bak with the previous save")
	var real_dir := _case("backup_fail_real")
	var real_path := real_dir + "f.save"
	_put(real_path, OLD)
	DirAccess.make_dir_absolute(real_path + ".bak")  # a directory where the backup must go: copy fails for real
	var real_err := AtomicFile.write(real_path, NEW, AtomicFile.is_json_object)
	_ok(real_err != OK and _read(real_path) == OLD, "a real (non-injected) backup failure is reported and the previous save is untouched (%s)" % error_string(real_err))
	DirAccess.remove_absolute(real_path + ".bak")
	_end("_atomic_backup_failure_detected")

## Review item 3: crash after the rename, before the confirmation.
func _after_rename_semantics() -> void:
	# AtomicFile: new state committed and recoverable, older .bak never wins, retry idempotent.
	var dir := _case("after_rename")
	var path := dir + "f.save"
	_put(path, OLD)
	var err := AtomicFile.write(path, NEW, AtomicFile.is_json_object, "after_rename")
	_ok(err != OK, "after_rename: the caller gets a failure, never a false success (%s)" % error_string(err))
	_ok(_read(path) == NEW and _read(path + ".bak") == OLD and str(AtomicFile.read_valid(path, AtomicFile.is_json_object)["text"]) == NEW,
		"after_rename: the new state is committed and is what recovery returns; the older .bak does not win")
	_ok(AtomicFile.write(path, NEW, AtomicFile.is_json_object) == OK, "after_rename: the retry succeeds")
	var h := FileAccess.get_sha256(path)
	_ok(AtomicFile.write(path, NEW, AtomicFile.is_json_object) == OK and FileAccess.get_sha256(path) == h and _read(path) == NEW,
		"after_rename: retrying again is idempotent (same bytes)")
	# ProgressStore: the older v2 backup (lower seq) never overwrites the newer committed state.
	var ps := _case("after_rename_ps")
	var s := ProgressStore.open(ps)
	s.record_completion("classic", "legacy-1", 0, 1)
	s._crash_at = "progress_v2.save:after_rename"
	var r := s.record_completion("classic", "legacy-2", 1, 3)
	_ok(int(r["v2"]) != OK, "ProgressStore after_rename: the failure is reported to the caller")
	var t := ProgressStore.open(ps)
	_ok(t.load_source == "primary" and t.unlocked("classic") == 2 and t.stars("classic", "legacy-2") == 3, "ProgressStore after_rename: relaunch has the newer state, not the older .bak")
	var seq_before := t.seq
	var r2 := t.record_completion("classic", "legacy-2", 1, 3)
	var u := ProgressStore.open(ps)
	_ok(int(r2["v2"]) == OK and u.unlocked("classic") == 2 and u.stars("classic", "legacy-2") == 3 and u.stars("classic", "legacy-1") == 1 and u.seq >= seq_before,
		"ProgressStore after_rename: retrying the same completion changes no progress (no duplicate effect)")
	# Settings: the change is on disk although the caller was told it was not confirmed.
	var sp := _case("after_rename_settings") + "settings.save"
	DirAccess.copy_absolute(FIX + "settings_gp1.save", sp)
	var st: Node = _settings_at(sp)
	st.fault = "after_rename"
	st.music = true
	var serr: int = st.save()
	st.free()
	var st2: Node = _settings_at(sp)
	_ok(serr != OK and st2.music and st2.load_source == "primary", "Settings after_rename: failure reported; the newer setting is what loads")
	st2.free()
	# IAP: a test grant interrupted after the rename is present exactly once on every reload.
	var ip := _case("after_rename_iap") + "entitlements.save"
	DirAccess.copy_absolute(FIX + "entitlements_format2.save", ip)
	var i1: Node = _iap_at(ip)
	i1.fault = "after_rename"
	var ierr: int = i1._grant_test_only("coins_small")
	i1.free()
	var i2: Node = _iap_at(ip)
	var i3: Node = _iap_at(ip)
	_ok(ierr != OK and i2.coins == 200 and i3.coins == 200 and i2.entitlement_provenance("coins_large") == i2.LEGACY_UNVERIFIED,
		"IAP after_rename: failure reported; the grant is present exactly once on every reload; classification unchanged")
	i2.free()
	i3.free()
	_end("_after_rename_semantics")

## Review item 6: recovery of one campaign's store never reads or writes another campaign's folder.
func _recovery_never_crosses_campaigns() -> void:
	var classic_dir := _case("cross_classic")
	var ch1_dir := _case("cross_chapter1")
	var proto_dir := _case("cross_gate_proto")
	var classic := ProgressStore.open(classic_dir)
	classic.record_completion("classic", "legacy-10", 9, 3)
	var ch1 := ProgressStore.open(ch1_dir, 0)
	ch1.record_completion("chapter1", "ch1-01", 0, 2)
	ch1.record_completion("chapter1", "ch1-02", 1, 1)
	var proto := ProgressStore.open(proto_dir, 0)
	proto.record_completion("gate_proto", "proto-a", 0, 3)
	var snap_classic := _dir_hashes(classic_dir)
	var snap_proto := _dir_hashes(proto_dir)
	_put(ch1_dir + "progress_v2.save", "{\"save_version\": 2, \"se")
	var r1 := ProgressStore.open(ch1_dir, 0)
	var after_first := _dir_hashes(ch1_dir)
	var r2 := ProgressStore.open(ch1_dir, 0)
	_ok(r1.load_source == "backup" and r1.stars("chapter1", "ch1-01") == 2 and r1.unlocked("chapter1") == 1,
		"Chapter 1 recovery restores its own last committed state (the save before the latest)")
	_ok(r1.unlocked("classic") == 0 and r1.stars("classic", "legacy-10") == 0 and not r1.campaigns.has("gate_proto"),
		"Chapter 1 recovery imports nothing from Classic or Gate Prototype")
	_ok(r2.load_source == "primary" and r2.stars("chapter1", "ch1-01") == 2 and _dir_hashes(ch1_dir) == after_first,
		"repeated Chapter 1 recovery is idempotent (no further write)")
	_ok(_dir_hashes(classic_dir) == snap_classic and _dir_hashes(proto_dir) == snap_proto, "Chapter 1 recovery writes nothing in the Classic or Gate Prototype folders")
	var snap_ch1 := _dir_hashes(ch1_dir)
	_put(classic_dir + "progress_v2.save", "{\"save_version\": 2, \"se")
	var c1 := ProgressStore.open(classic_dir)
	var c2 := ProgressStore.open(classic_dir)
	_ok(c1.unlocked("classic") == 10 and c1.stars("classic", "legacy-10") == 3 and c1.stars("chapter1", "ch1-01") == 0 and c1.stars("chapter1", "ch1-02") == 0,
		"Classic recovery restores Classic only and imports no Chapter 1 progress")
	_ok(c2.load_source == "primary" and c2.unlocked("classic") == 10 and _dir_hashes(ch1_dir) == snap_ch1 and _dir_hashes(proto_dir) == snap_proto,
		"repeated Classic recovery is idempotent and leaves the Chapter 1 and Gate Prototype folders untouched")
	_end("_recovery_never_crosses_campaigns")

# --- ProgressStore -------------------------------------------------------------------

func _progress_store_every_step() -> void:
	for file in ["progress_v2.save", "progress.save"]:
		for step in AtomicFile.STEPS:
			var dir := _case("ps_%s_%s" % [file.replace(".", "_"), step])
			_put(dir + "progress.save", JSON.stringify({"unlocked": 36, "stars": {"35": 1}}))
			var s := ProgressStore.open(dir)
			s._crash_at = "%s:%s" % [file, step]
			var r := s.record_completion("classic", "legacy-37", 36, 2)
			var key := "v2" if file == "progress_v2.save" else "v1"
			_ok(int(r[key]) != OK, "%s %s: the failed write is reported (%s)" % [file, step, error_string(int(r[key]))])
			var first := ProgressStore.open(dir)
			var second := ProgressStore.open(dir)
			_ok(first.unlocked("classic") == 37 and first.stars("classic", "legacy-37") == 2 and first.stars("classic", "legacy-36") == 1,
				"%s %s: relaunch keeps every completion (no rollback)" % [file, step])
			_ok(second.unlocked("classic") == 37 and second.load_source == "primary", "%s %s: a second relaunch is stable" % [file, step])
	_end("_progress_store_every_step")

func _progress_recovery_interrupted_and_repeated() -> void:
	var dir := _case("ps_recovery")
	var s := ProgressStore.open(dir)
	s.record_completion("classic", "legacy-5", 4, 3)
	s.record_completion("classic", "legacy-6", 5, 2)
	var bak_before := FileAccess.get_md5(dir + "progress_v2.save.bak")
	_put(dir + "progress_v2.save", "{\"save_version\": 2, \"se")
	# Interrupt the recovery itself: its self-heal write cannot create the temporary file.
	DirAccess.make_dir_absolute(dir + "progress_v2.save.tmp")
	var during := ProgressStore.open(dir)
	_ok(during.unlocked("classic") == 6 and during.stars("classic", "legacy-5") == 3 and during.load_source == "backup",
		"recovery whose self-heal fails still returns the full progress (backup + legacy merge)")
	_ok(FileAccess.get_md5(dir + "progress_v2.save.bak") == bak_before, "a failed recovery never damages the backup")
	DirAccess.remove_absolute(dir + "progress_v2.save.tmp")
	var healed := ProgressStore.open(dir)
	var again := ProgressStore.open(dir)
	var hash_a := FileAccess.get_md5(dir + "progress_v2.save")
	var third := ProgressStore.open(dir)
	_ok(healed.unlocked("classic") == 6 and again.load_source == "primary" and again.unlocked("classic") == 6,
		"the next recovery heals the primary; the one after loads it directly")
	_ok(third.unlocked("classic") == 6 and FileAccess.get_md5(dir + "progress_v2.save") == hash_a, "repeated recovery is idempotent: no further write, no change")
	_end("_progress_recovery_interrupted_and_repeated")

func _progress_fixtures() -> void:
	var legacy := _case("fx_legacy")
	DirAccess.copy_absolute(FIX + "legacy_progress.save", legacy + "progress.save")
	var v1_hash := FileAccess.get_md5(legacy + "progress.save")
	var s := ProgressStore.open(legacy)
	_ok(s.load_source == "migrated" and s.unlocked("classic") == 36 and s.stars("classic", "legacy-1") == 3
		and s.stars("classic", "legacy-2") == 2 and s.stars("classic", "legacy-36") == 1, "legacy progress.save fixture migrates exactly")
	_ok(FileAccess.get_md5(legacy + "progress.save") == v1_hash, "the legacy fixture's bytes are unchanged by the migration")
	var both := _case("fx_v2")
	DirAccess.copy_absolute(FIX + "legacy_progress.save", both + "progress.save")
	DirAccess.copy_absolute(FIX + "progress_v2.save", both + "progress_v2.save")
	var hashes := [FileAccess.get_md5(both + "progress.save"), FileAccess.get_md5(both + "progress_v2.save")]
	var t := ProgressStore.open(both)
	_ok(t.load_source == "primary" and t.unlocked("classic") == 36 and t.stars("chapter1", "ch1-01") == 2 and t.stars("classic", "legacy-36") == 1,
		"progress_v2.save fixture loads as primary with Classic and Chapter 1 intact")
	_ok([FileAccess.get_md5(both + "progress.save"), FileAccess.get_md5(both + "progress_v2.save")] == hashes, "loading the v2 fixtures writes nothing")
	_end("_progress_fixtures")

# --- Catalog (legacy route) ----------------------------------------------------------

func _catalog() -> void:
	var dir := _case("catalog")
	var path := dir + "progress.save"
	var C := _catalog_at(dir)
	DirAccess.copy_absolute(FIX + "legacy_progress.save", path)
	var fixture := _read(path)
	var p: Dictionary = C.load_progress()
	_ok(int(p["unlocked"]) == 36 and int(p["stars"]["0"]) == 3 and int(p["stars"]["35"]) == 1, "the legacy fixture loads unchanged through Catalog")
	_ok(C.record_win(36, 2) == OK, "a win is saved with one confirmed write")
	p = C.load_progress()
	_ok(int(p["unlocked"]) == 37 and int(p["stars"]["36"]) == 2 and int(p["stars"]["0"]) == 3 and _read(path + ".bak") == fixture,
		"unlock and stars land together; the previous file is the .bak")
	var h := FileAccess.get_md5(path)
	_ok(C.record_win(36, 2) == OK and FileAccess.get_md5(path) == h, "repeating the same win writes nothing (no duplicate update)")
	_ok(C.record_win(0, 1) == OK and int(C.load_progress()["stars"]["0"]) == 3 and int(C.load_progress()["unlocked"]) == 37, "a worse or older win never lowers stars or unlocked")
	_ok(C.save_unlocked(3) == OK and int(C.load_progress()["unlocked"]) == 37, "save_unlocked never rolls progress back")
	C.set("fault", "open")
	_ok(str(C.get("fault")) == "open", "the Catalog fault seam is reachable in the test copy")
	C.set("fault", "")
	var index := 40
	for step in AtomicFile.STEPS:
		var before := _read(path)
		C.set("fault", step)
		var err: int = C.record_win(index, 3)
		C.set("fault", "")
		var after: Dictionary = C.load_progress()
		var committed: bool = step == "after_rename"
		_ok(err != OK and (int(after["unlocked"]) == index + 1 if committed else _read(path) == before),
			"Catalog %s: failure reported; %s" % [step, "the confirmed-on-disk win is kept" if committed else "the previous progress.save is untouched"])
		_ok(C.record_win(index, 3) == OK and int(C.load_progress()["unlocked"]) == index + 1 and int(C.load_progress()["stars"][str(index)]) == 3,
			"Catalog %s: retrying the win saves it exactly once" % step)
		index += 1
	_end("_catalog")

## R1-F01: every Catalog read recovers from a valid .bak; nothing unreadable is silently replaced.
func _catalog_recovery() -> void:
	var fixture := FileAccess.get_file_as_string(FIX + "legacy_progress.save")
	# Corrupt primary + valid backup holding the real historical Classic progress.
	var dir := _case("cat_rec_corrupt")
	var path := dir + "progress.save"
	var C := _catalog_at(dir)
	var torn := "{\"unlocked\": 4"
	_put(path, torn)
	_put(path + ".bak", fixture)
	var hashes := [FileAccess.get_sha256(path), FileAccess.get_sha256(path + ".bak")]
	var p: Dictionary = C.load_progress()
	_ok(str(C.get("load_source")) == "backup" and int(p["unlocked"]) == 36 and int(p["stars"]["0"]) == 3 and int(p["stars"]["1"]) == 2
		and int(p["stars"]["35"]) == 1 and int(C.load_unlocked()) == 36 and int(C.get_stars(35)) == 1,
		"corrupt progress.save + valid .bak: unlocked levels and stars come from the backup (never empty progress)")
	C.load_progress()
	C.load_unlocked()
	_ok([FileAccess.get_sha256(path), FileAccess.get_sha256(path + ".bak")] == hashes and str(C.get("load_source")) == "backup",
		"repeated recovery returns the same progress and writes nothing")
	_ok(C.record_win(36, 2) == OK, "a win after recovering from the backup is saved")
	p = C.load_progress()
	_ok(str(C.get("load_source")) == "primary" and int(p["unlocked"]) == 37 and int(p["stars"]["0"]) == 3 and int(p["stars"]["36"]) == 2,
		"the saved progress builds on the recovered backup (no level or star lost)")
	_ok(_read(path + ".bak") == fixture, "the recovery write never overwrites the valid backup")
	var kept := "%s.unreadable-%s" % [path, str(hashes[0])]
	_ok(_read(kept) == torn, "the unreadable primary's exact bytes are kept beside it, not destroyed")
	# Missing primary + valid backup.
	var dir2 := _case("cat_rec_missing")
	var C2 := _catalog_at(dir2)
	_put(dir2 + "progress.save.bak", fixture)
	_ok(int(C2.load_unlocked()) == 36 and str(C2.get("load_source")) == "backup" and int(C2.get_stars(0)) == 3,
		"missing progress.save + valid .bak: progress comes from the backup")
	_ok(not FileAccess.file_exists(dir2 + "progress.save"), "recovery from a missing primary writes nothing")
	# Malformed structures are never accepted as valid progress (primary or backup).
	var malformed := ["[1, 2]", "\"text\"", "{}", "{\"stars\": {}}", "{\"unlocked\": \"lots\", \"stars\": {}}", "{\"unlocked\": -1}",
		"{\"unlocked\": 2.5}", "{\"unlocked\": 3, \"stars\": [3]}", "{\"unlocked\": 3, \"stars\": {\"0\": \"x\"}}", "{\"unlocked\": null}", "{\"unlocked\": 1e30}"]
	for bad in malformed:
		_ok(not C.is_valid_progress(bad), "malformed progress is rejected: %s" % bad)
	var historical := [fixture, "{\"unlocked\": 7}", "{\"unlocked\": 0, \"stars\": {}}", "{\"unlocked\": 36.0, \"stars\": {\"0\": 3.0}}"]
	for good in historical:
		_ok(C.is_valid_progress(good), "historical Classic progress is accepted: %s" % good)
	var dir3 := _case("cat_rec_malformed")
	var C3 := _catalog_at(dir3)
	_put(dir3 + "progress.save", "{\"unlocked\": \"lots\", \"stars\": {}}")
	_put(dir3 + "progress.save.bak", fixture)
	_ok(int(C3.load_unlocked()) == 36 and str(C3.get("load_source")) == "backup", "a parseable but malformed primary falls back to the valid backup")
	# Both copies invalid: defaults in memory, reported, bytes preserved before any overwrite.
	var dir4 := _case("cat_rec_none")
	var path4 := dir4 + "progress.save"
	var C4 := _catalog_at(dir4)
	_put(path4, "{")
	_put(path4 + ".bak", "[\"nope\"]")
	var h4 := [FileAccess.get_sha256(path4), FileAccess.get_sha256(path4 + ".bak")]
	p = C4.load_progress()
	C4.load_progress()
	_ok(str(C4.get("load_source")) == "unreadable" and int(p["unlocked"]) == 0 and p["stars"].is_empty()
		and [FileAccess.get_sha256(path4), FileAccess.get_sha256(path4 + ".bak")] == h4,
		"both copies invalid: reported as unreadable, defaults only in memory, nothing on disk changed")
	var blocker := "%s.unreadable-%s" % [path4, str(h4[0])]
	DirAccess.make_dir_recursive_absolute(blocker)
	_ok(C4.record_win(0, 1) != OK and FileAccess.get_sha256(path4) == h4[0], "if the unreadable bytes cannot be kept, the save is refused and nothing is overwritten")
	DirAccess.remove_absolute(blocker)
	_ok(C4.record_win(0, 1) == OK and C4.record_win(1, 2) == OK and int(C4.load_unlocked()) == 2, "once the bytes are kept, saving works again")
	var kept_files := Array(DirAccess.get_files_at(dir4)).filter(func(f: String) -> bool: return f.contains(".unreadable-"))
	_ok(kept_files.size() == 2 and _read(blocker) == "{" and _read("%s.bak.unreadable-%s" % [path4, str(h4[1])]) == "[\"nope\"]",
		"both unreadable copies are kept byte for byte, exactly once, across repeated saves")
	# ProgressStore legacy migration agrees with Catalog's recovery.
	var dir5 := _case("cat_rec_store")
	_put(dir5 + "progress.save", torn)
	_put(dir5 + "progress.save.bak", fixture)
	var s := ProgressStore.open(dir5)
	var C5 := _catalog_at(dir5)
	_ok(s.unlocked("classic") == 36 and s.stars("classic", "legacy-1") == 3 and s.stars("classic", "legacy-36") == 1
		and int(C5.load_unlocked()) == 36 and int(C5.get_stars(35)) == 1 and _read(dir5 + "progress.save.bak") == fixture,
		"ProgressStore migration and Catalog both recover the backup's progress; the backup is kept")
	# Startup path: the Progress autoload resyncs progress.save before any Catalog read.
	var dir6 := _case("cat_rec_store_none")
	_put(dir6 + "progress.save", "{")
	_put(dir6 + "progress.save.bak", "[\"nope\"]")
	var h6 := [FileAccess.get_sha256(dir6 + "progress.save"), FileAccess.get_sha256(dir6 + "progress.save.bak")]
	ProgressStore.open(dir6)
	_ok([FileAccess.get_sha256(dir6 + "progress.save"), FileAccess.get_sha256(dir6 + "progress.save.bak")] == h6,
		"startup with both copies unreadable and no v2 progress: nothing is rewritten, both files byte-identical")
	var dir6b := _case("cat_rec_store_none_v2")
	ProgressStore.open(dir6b).record_completion("classic", "legacy-1", 0, 2)
	_put(dir6b + "progress.save", "{")
	_put(dir6b + "progress.save.bak", "[\"nope\"]")
	var s6 := ProgressStore.open(dir6b)
	_ok(s6.v1_resynced and _read("%sprogress.save.unreadable-%s" % [dir6b, h6[0]]) == "{" and _read("%sprogress.save.bak.unreadable-%s" % [dir6b, h6[1]]) == "[\"nope\"]"
		and int(_catalog_at(dir6b).load_unlocked()) == 1,
		"startup resync from v2 over two unreadable copies keeps their exact bytes first; Catalog then reads the v2 progress")
	var dir7 := _case("cat_rec_store_malformed")
	var malformed_primary := "{\"unlocked\": \"lots\", \"stars\": {}}"
	_put(dir7 + "progress.save", malformed_primary)
	_put(dir7 + "progress.save.bak", fixture)
	var s7 := ProgressStore.open(dir7)
	_ok(s7.unlocked("classic") == 36 and _read(dir7 + "progress.save.bak") == fixture
		and _read("%sprogress.save.unreadable-%s" % [dir7, malformed_primary.sha256_text()]) == malformed_primary,
		"startup resync never copies a malformed primary over the valid .bak; the malformed bytes are kept")
	_end("_catalog_recovery")

## The real Catalog source with only SAVE_PATH pointed into `dir`.
func _catalog_at(dir: String) -> GDScript:
	var src := FileAccess.get_file_as_string("res://scripts/core/catalog.gd")
	src = src.replace("class_name Catalog\n", "").replace("const SAVE_PATH := \"user://progress.save\"", "const SAVE_PATH := \"%sprogress.save\"" % dir)
	var script := GDScript.new()
	script.source_code = src
	script.reload()
	return script

## Review item 3: AtomicFile.keep_invalid never overwrites a kept copy, never leaves a torn one
## under the final name, and a failed preservation blocks the write and is reported.
func _keep_invalid_preservation() -> void:
	var dir := _case("keep_invalid")
	var path := dir + "progress.save"
	var C := _catalog_at(dir)
	var torn := "{\"unlocked\": 9"
	_put(path, torn)
	var sha := FileAccess.get_sha256(path)
	var copy := "%s.unreadable-%s" % [path, sha]
	# A different file already under the final name: never overwritten, write refused.
	_put(copy, "someone else's bytes")
	var other := FileAccess.get_sha256(copy)
	var err: int = C.record_win(0, 1)
	_ok(err == ERR_ALREADY_EXISTS and FileAccess.get_sha256(copy) == other and FileAccess.get_sha256(path) == sha,
		"an existing kept copy with other bytes is never overwritten; the write is refused (%s) and the original stays" % error_string(err))
	DirAccess.remove_absolute(copy)
	# A torn .part from an earlier crash never counts as kept; it is replaced by a verified copy.
	_put(copy + ".part", torn.left(3))
	_ok(AtomicFile.keep_invalid(path, C.is_valid_progress) == OK and _read(copy) == torn and FileAccess.get_sha256(copy) == sha,
		"a leftover torn .part is not trusted; the kept copy is verified byte for byte")
	# Repeated preservation is idempotent: same single copy, same bytes, original untouched.
	var listing := Array(DirAccess.get_files_at(dir))
	_ok(AtomicFile.keep_invalid(path, C.is_valid_progress) == OK and AtomicFile.keep_invalid(path, C.is_valid_progress) == OK
		and Array(DirAccess.get_files_at(dir)) == listing and FileAccess.get_sha256(copy) == sha and FileAccess.get_sha256(path) == sha,
		"repeated preservation adds nothing and changes nothing")
	# A real copy failure (directory in the way) blocks the write; nothing is destroyed.
	var dir2 := _case("keep_invalid_fail")
	var path2 := dir2 + "progress.save"
	var C2 := _catalog_at(dir2)
	_put(path2, torn)
	_put(path2 + ".bak", "[1]")
	var bak_sha := FileAccess.get_sha256(path2 + ".bak")
	DirAccess.make_dir_recursive_absolute("%s.unreadable-%s.part" % [path2, sha])
	var err2: int = C2.record_win(0, 1)
	_ok(err2 != OK and FileAccess.get_sha256(path2) == sha and FileAccess.get_sha256(path2 + ".bak") == bak_sha
		and not FileAccess.file_exists("%s.unreadable-%s" % [path2, sha]),
		"a failed preservation is reported (%s), the write is refused, and both originals stay" % error_string(err2))
	# The same failure on the startup resync path: reported in the store's warnings, nothing rewritten.
	var dir3 := _case("keep_invalid_store")
	ProgressStore.open(dir3).record_completion("classic", "legacy-1", 0, 2)
	_put(dir3 + "progress.save", torn)
	DirAccess.make_dir_recursive_absolute("%sprogress.save.unreadable-%s.part" % [dir3, sha])
	var s3 := ProgressStore.open(dir3)
	_ok(not s3.v1_resynced and s3.pending_v1 and FileAccess.get_sha256(dir3 + "progress.save") == sha
		and Array(s3.warnings).any(func(w: String) -> bool: return w.contains("could not keep an unreadable copy")) and s3.unlocked("classic") == 1,
		"startup resync: a failed preservation is reported in the warnings and progress.save is not rewritten; v2 progress intact")
	_end("_keep_invalid_preservation")

## Review item 4: the real Settings screen, built by its own _ready, driven by a real button press.
func _settings_ui_live() -> void:
	var iap := root.get_node("IAP")
	var real_path: String = iap.save_path
	iap.load_from(_case("settings_ui_live") + "entitlements.save")
	var ui: Control = load("res://scripts/ui/settings_ui.gd").new()
	root.add_child(ui)
	var button: Button = ui._shop_button
	_ok(button != null and button.text == "Simulate" and not button.disabled, "debug Settings shows the simulation button, not owned")
	iap.fault = "after_rename"
	button.pressed.emit()
	_ok(button.text == "Not saved: retry" and not button.disabled and iap.last_purchase_result == "simulated_unconfirmed",
		"after_rename: the pressed button shows 'Not saved: retry' (never 'Test-owned') via the screen's own signal connection")
	iap.fault = ""
	button.pressed.emit()
	_ok(button.text == "Test-owned" and button.disabled and iap.last_purchase_result == "simulated_ok", "the retry is confirmed: 'Test-owned', disabled")
	root.remove_child(ui)
	ui.free()
	iap.force_release_for_tests = true
	var rel: Control = load("res://scripts/ui/settings_ui.gd").new()
	root.add_child(rel)
	_ok(rel._shop_button == null, "release behaviour: Settings builds no purchase button (SEC-IAP-001)")
	root.remove_child(rel)
	rel.free()
	iap.force_release_for_tests = false
	iap.load_from(real_path)
	_end("_settings_ui_live")

# --- Settings ------------------------------------------------------------------------

func _settings() -> void:
	var dir := _case("settings")
	var path := dir + "settings.save"
	DirAccess.copy_absolute(FIX + "settings_pre_gp1.save", path)
	var h := FileAccess.get_md5(path)
	var a: Node = _settings_at(path)
	_ok(a.load_source == "primary" and not a.sfx and a.music and not a.haptics and a.analytics_opt_out and a.appearance == ThemeRegistry.DEFAULT,
		"pre-GP-1 settings fixture loads (appearance defaults)")
	_ok(FileAccess.get_md5(path) == h, "loading settings never rewrites the file")
	a.free()
	DirAccess.copy_absolute(FIX + "settings_gp1.save", path)
	var b: Node = _settings_at(path)
	_ok(b.sfx and not b.music and b.appearance == "midnight_glass", "GP-1 settings fixture loads")
	b.fault = "after_backup"
	b.music = true
	var err: int = b.save()
	_ok(err != OK and b.last_save_error == err, "a failed settings save is reported (%s)" % error_string(err))
	var c: Node = _settings_at(path)
	_ok(not c.music, "after a failed save the previous settings are what load")
	c.free()
	b.fault = ""
	_ok(b.save() == OK and b.last_save_error == OK, "the next settings save succeeds")
	b.free()
	var d: Node = _settings_at(path)
	_ok(d.music and d.appearance == "midnight_glass", "the saved setting survives a restart")
	d.free()
	_put(path, "{\"sfx\": fa")
	var e: Node = _settings_at(path)
	_ok(e.load_source == "backup" and e.sfx and not e.music and e.appearance == "midnight_glass", "torn settings.save: the backup (previous committed settings) loads")
	e.free()
	var e2: Node = _settings_at(path)
	_ok(e2.load_source == "backup" and FileAccess.get_file_as_string(path) == "{\"sfx\": fa", "repeated recovery reads the same backup and writes nothing")
	e2.free()
	_end("_settings")

func _settings_at(path: String) -> Node:
	var s: Node = load("res://scripts/core/settings.gd").new()
	s.save_path = path
	s._load()
	return s

# --- IAP entitlements (SEC-IAP-001) --------------------------------------------------

func _iap() -> void:
	var dir := _case("iap")
	var v1 := dir + "format1.save"
	DirAccess.copy_absolute(FIX + "entitlements_format1.save", v1)
	var h1 := FileAccess.get_md5(v1)
	var a: Node = _iap_at(v1)
	_ok(a.entitlement_provenance("remove_ads") == a.LEGACY_UNVERIFIED and not a.has_entitlement("remove_ads") and a.legacy_unverified_coins() == 600 and a.coins == 0,
		"format-1 fixture: legacy grants stay LEGACY_UNVERIFIED and untrusted")
	_ok(FileAccess.get_md5(v1) == h1, "loading entitlements never rewrites the file")
	_ok(a._grant_test_only("coins_small") == OK and a.entitlement_provenance("remove_ads") == a.LEGACY_UNVERIFIED
		and a.legacy_unverified_coins() == 600 and a.coins == 100, "a later test grant keeps format-1 records LEGACY_UNVERIFIED (no implicit upgrade)")
	a.free()
	var a2: Node = _iap_at(v1)
	_ok(a2.entitlement_provenance("remove_ads") == a2.LEGACY_UNVERIFIED and not a2.has_entitlement("remove_ads") and a2.legacy_unverified_coins() == 600 and a2.coins == 100,
		"after the rewrite in format 2 the legacy records reload still LEGACY_UNVERIFIED, untrusted")
	a2.free()
	var v2 := dir + "format2.save"
	DirAccess.copy_absolute(FIX + "entitlements_format2.save", v2)
	var h2 := FileAccess.get_sha256(v2)
	var b: Node = _iap_at(v2)
	_ok(FileAccess.get_sha256(v2) == h2, "loading the format-2 fixture never rewrites it")
	_ok(b.entitlement_provenance("remove_ads") == b.TEST_ONLY and b.entitlement_provenance("coins_large") == b.LEGACY_UNVERIFIED and b.coins == 100,
		"format-2 fixture: test_only kept; a verified_purchase claim on disk loads as LEGACY_UNVERIFIED")
	b.force_release_for_tests = true
	_ok(not b.has_entitlement("remove_ads") and not b.has_entitlement("coins_large") and b.coins == 0 and b._purchase_block_reason("remove_ads") == "release_blocked",
		"release behaviour: nothing is honoured and nothing can be granted")
	b.fault = "after_tmp"
	_ok(b._purchase_block_reason("remove_ads") == "release_blocked", "the save fault seam cannot unlock a release purchase")
	b.force_release_for_tests = false
	b.fault = "mid_backup"
	var err: int = b._grant_test_only("coins_small")
	_ok(err != OK, "a failed entitlement save is reported (%s)" % error_string(err))
	b.free()
	var c: Node = _iap_at(v2)
	_ok(c.coins == 100 and c.entitlement_provenance("coins_large") == c.LEGACY_UNVERIFIED, "after a failed save the previous entitlements load")
	_ok(c._grant_test_only("coins_small") == OK, "the next entitlement save succeeds")
	c.free()
	var d: Node = _iap_at(v2)
	_ok(d.coins == 200 and d.entitlement_provenance("remove_ads") == d.TEST_ONLY, "the saved grant survives a restart, still TEST_ONLY")
	d.free()
	_put(v2, "{\"format\": 2, \"entitle")
	var e: Node = _iap_at(v2)
	_ok(e.coins == 100 and e.entitlement_provenance("coins_large") == e.LEGACY_UNVERIFIED and e.entitlement_provenance("remove_ads") == e.TEST_ONLY,
		"torn entitlements.save: the backup loads through the same fail-closed classification")
	e.free()
	var fx2 := FileAccess.get_file_as_string(FIX + "entitlements_format2.save")
	for bad in ["[]", "{}", "{\"format\": 2, \"entitlements\": \"x\"}", "{\"entitlements\": {}, \"coins\": \"lots\"}", "{\"format\": \"two\"}"]:
		_put(v2, bad)
		_put(v2 + ".bak", fx2)
		var m: Node = _iap_at(v2)
		_ok(not m.is_valid_entitlements(bad) and m.coins == 100 and m.entitlement_provenance("remove_ads") == m.TEST_ONLY and m.entitlement_provenance("coins_large") == m.LEGACY_UNVERIFIED,
			"malformed entitlements are never valid; the backup loads, fail-closed: %s" % bad)
		m.free()
	for good in [fx2, FileAccess.get_file_as_string(FIX + "entitlements_format1.save")]:
		_ok(load("res://scripts/services/iap_service.gd").is_valid_entitlements(good), "historical entitlements format is accepted: %s" % good.left(40))
	_put(v2 + ".bak", "{")
	var f: Node = _iap_at(v2)
	_ok(f.coins == 0 and f.entitlement_provenance("remove_ads") == "", "torn file and torn backup: nothing is granted")
	f.free()
	_end("_iap")

## R1-F02: purchase_result(success) is true only for a grant confirmed on disk.
func _iap_purchase_result() -> void:
	for step in ["after_tmp", "after_rename"]:
		for id in ["remove_ads", "coins_small"]:
			var path := _case("iap_result_%s_%s" % [step, id]) + "entitlements.save"
			DirAccess.copy_absolute(FIX + "entitlements_format1.save", path)
			var i: Node = _iap_at(path)
			var coins_before: int = i.coins
			var events: Array = []
			i.products_changed.connect(func() -> void: events.append(["products_changed", i.unconfirmed_grant(id)]))
			i.purchase_result.connect(func(pid: String, ok: bool) -> void: events.append([pid, ok, i.unconfirmed_grant(id)]))
			i.fault = step
			i.purchase(id)
			_ok(events == [["products_changed", true], [id, false, true]] and i.last_purchase_result == "simulated_unconfirmed",
				"%s %s: purchase_result reports false (not confirmed); state is final before products_changed and purchase_result" % [step, id])
			_ok(i.unconfirmed_grant(id) and (i.has_entitlement(id) if id == "remove_ads" else i.coins == coins_before + 100),
				"%s %s: the simulated grant applies in memory for this session and is marked unconfirmed" % [step, id])
			var r: Node = _iap_at(path)
			var on_disk: bool = r.entitlement_provenance(id) == r.TEST_ONLY if id == "remove_ads" else r.coins == coins_before + 100
			_ok(on_disk == (step == "after_rename") and not r.unconfirmed_grant(id) and r.entitlement_provenance("remove_ads") != r.VERIFIED_PURCHASE,
				"%s %s: on reload the grant is %s; legacy records stay unverified" % [step, id, "present (the rename happened)" if step == "after_rename" else "absent"])
			r.free()
			i.fault = ""
			events.clear()
			i.purchase(id)
			_ok(events.back() == [id, true, false] and i.last_purchase_result == "simulated_ok" and not i.unconfirmed_grant(id),
				"%s %s: the retry is confirmed and reported true" % [step, id])
			i.free()
	var rel: Node = _iap_at(_case("iap_result_release") + "entitlements.save")
	rel.force_release_for_tests = true
	var got: Array = []
	rel.purchase_result.connect(func(pid: String, ok: bool) -> void: got.append([pid, ok]))
	rel.purchase("remove_ads")
	_ok(got == [["remove_ads", false]] and rel.last_purchase_result == "release_blocked" and not rel.unconfirmed_grant("remove_ads") and not rel.has_entitlement("remove_ads"),
		"release build: still blocked, false, nothing granted (SEC-IAP-001 unchanged)")
	rel.free()
	# Settings UI: an unconfirmed grant is never shown as owned; it offers a retry.
	var iap := root.get_node("IAP")
	var real_path: String = iap.save_path
	iap.load_from(_case("iap_result_ui") + "entitlements.save")
	var ui: Control = load("res://scripts/ui/settings_ui.gd").new()
	ui._shop_button = Button.new()
	iap.purchase_result.connect(ui._on_purchase_result)
	iap.fault = "after_tmp"
	iap.purchase("remove_ads")
	var unsaved := [ui._shop_button.text, ui._shop_button.disabled]
	iap.fault = ""
	iap.purchase("remove_ads")
	_ok(unsaved == ["Not saved: retry", false] and ui._shop_button.text == "Test-owned" and ui._shop_button.disabled,
		"Settings: an unconfirmed grant shows 'Not saved: retry'; only a confirmed one shows 'Test-owned'")
	iap.purchase_result.disconnect(ui._on_purchase_result)
	ui._shop_button.free()
	ui.free()
	iap.load_from(real_path)
	_end("_iap_purchase_result")

func _iap_at(path: String) -> Node:
	var i: Node = load("res://scripts/services/iap_service.gd").new()
	i.load_from(path)
	return i

# --- Progress interface and isolation ------------------------------------------------

func _interface_and_isolation() -> void:
	var progress := root.get_node("Progress")
	var store_before: Variant = progress.store
	var ch1_before := GameLaunch.chapter1_store_dir
	var proto_before := GameLaunch.proto_store_dir
	var classic_dir := _case("iso_classic")
	var ch1_dir := _case("iso_chapter1")
	var proto_dir := _case("iso_gate_proto")
	progress.store = ProgressStore.open(classic_dir)
	GameLaunch.chapter1_store_dir = ch1_dir
	GameLaunch.proto_store_dir = proto_dir
	var classic: ProgressStore = progress.store_for(CampaignCatalog.CLASSIC)
	var ch1: ProgressStore = progress.store_for(CampaignCatalog.CHAPTER1)
	var proto: ProgressStore = progress.store_for(CampaignCatalog.GATE_PROTO)
	_ok(classic == progress.store and ch1.dir == ch1_dir and proto.dir == proto_dir, "store_for maps Classic, Chapter 1 and Gate Prototype to their own folders")
	_ok(progress.store_for("no_such_campaign") == null, "an unknown campaign gets no store (never another campaign's)")
	var snap_classic := _dir_hashes(classic_dir)
	var snap_proto := _dir_hashes(proto_dir)
	ch1.record_completion(CampaignCatalog.CHAPTER1, "ch1-01", 0, 3)
	_ok(_dir_hashes(classic_dir) == snap_classic and _dir_hashes(proto_dir) == snap_proto, "a Chapter 1 save writes nothing in the Classic or Gate Prototype folders")
	_ok(progress.store_for(CampaignCatalog.CHAPTER1).stars(CampaignCatalog.CHAPTER1, "ch1-01") == 3 and classic.stars(CampaignCatalog.CHAPTER1, "ch1-01") == 0,
		"Chapter 1 progress reads back from its own store only")
	var snap_ch1 := _dir_hashes(ch1_dir)
	proto.record_completion(CampaignCatalog.GATE_PROTO, "proto-a", 0, 2)
	_ok(_dir_hashes(classic_dir) == snap_classic and _dir_hashes(ch1_dir) == snap_ch1, "a Gate Prototype save writes nothing in the Classic or Chapter 1 folders")
	progress.store = store_before
	GameLaunch.chapter1_store_dir = ch1_before
	GameLaunch.proto_store_dir = proto_before
	_end("_interface_and_isolation")

# --- helpers -------------------------------------------------------------------------

func _end(name: String) -> void:
	_ended = name

func _ok(condition: bool, message: String) -> void:
	_checks += 1
	if condition:
		print("  PASS  ", message)
	else:
		print("  FAIL  ", message)
		_fails += 1

func _case(name: String) -> String:
	var path := ROOT + name + "/"
	DirAccess.make_dir_recursive_absolute(path)
	return path

func _put(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()

func _read(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""

func _real_hashes() -> Array:
	var out := []
	for p in REAL:
		out.append(FileAccess.get_sha256(p) if FileAccess.file_exists(p) else "absent")
	return out

func _dir_hashes(dir: String) -> Dictionary:
	var out := {}
	for f in DirAccess.get_files_at(dir):
		out[f] = FileAccess.get_md5(dir + f)
	return out

func _remove_tree(path: String) -> void:
	assert(path.begins_with(ROOT), "only the test-only folder may be deleted")
	var d := DirAccess.open(path)
	if d == null:
		return
	d.include_hidden = true
	for sub in d.get_directories():
		_remove_tree(path.path_join(sub) + "/")
	for f in d.get_files():
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path.trim_suffix("/"))
