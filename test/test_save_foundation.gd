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
	_atomic_fault_matrix()
	_atomic_first_write()
	_atomic_torn_copies_rejected()
	_atomic_backup_failure_detected()
	_after_rename_semantics()
	_progress_store_every_step()
	_progress_recovery_interrupted_and_repeated()
	_progress_fixtures()
	_catalog()
	_settings()
	_iap()
	_interface_and_isolation()
	_recovery_never_crosses_campaigns()
	_remove_tree(ROOT)
	var after := _real_hashes()
	for i in REAL.size():
		print("  SHA256  %s  before=%s  after=%s" % [REAL[i], real[i], after[i]])
	_ok(after == real, "the real save files (progress, settings, entitlements, chapter1/, gate_proto/) are unchanged (SHA-256)")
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

## The real Catalog source with only SAVE_PATH pointed into `dir`.
func _catalog_at(dir: String) -> GDScript:
	var src := FileAccess.get_file_as_string("res://scripts/core/catalog.gd")
	src = src.replace("class_name Catalog\n", "").replace("const SAVE_PATH := \"user://progress.save\"", "const SAVE_PATH := \"%sprogress.save\"" % dir)
	var script := GDScript.new()
	script.source_code = src
	script.reload()
	return script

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
	_put(v2 + ".bak", "{")
	var f: Node = _iap_at(v2)
	_ok(f.coins == 0 and f.entitlement_provenance("remove_ads") == "", "torn file and torn backup: nothing is granted")
	f.free()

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

# --- helpers -------------------------------------------------------------------------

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
