extends SceneTree
## SEC-IAP-001 regression: the IAP stub fails closed in release builds, simulated and
## legacy grants are never trusted as purchases, and player Settings shows no purchase.
##   godot --headless --path . --script res://test/test_iap_security.gd
## Release behaviour is exercised with IAP.force_release_for_tests (it can only remove
## authority). All entitlement files live in a sandbox; the developer's real
## user://entitlements.save, Classic and Chapter 1 saves are hashed before and after.

const SANDBOX := "user://test_iap_security/"
const WATCHED := [
	"user://entitlements.save",
	"user://progress_v2.save",
	"user://progress.save",
	"user://chapter1/progress_v2.save",
	"user://chapter1/progress.save",
]

var _fails := 0
var I: Node

func _ok(c: bool, m: String) -> void:
	if c:
		print("  PASS  ", m)
	else:
		print("  FAIL  ", m)
		_fails += 1

func _initialize() -> void:
	print("== test_iap_security ==")
	await process_frame
	I = root.get_node_or_null("IAP")
	_ok(I != null, "IAP autoload present")
	if I == null:
		quit(1)
		return
	var before := _hashes()
	var real_path: String = I.save_path
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SANDBOX))

	_release_purchase_blocked()
	_unknown_fails_closed()
	_simulation_is_test_only()
	_legacy_v1_untrusted()
	_disk_cannot_claim_verified()
	_migration_idempotent()
	await _settings_release_hides_shop()
	await _settings_debug_simulation_labelled()
	await _failure_keeps_owned_state()

	I.force_release_for_tests = false
	I.provider = I.STUB
	I.load_from(real_path)
	_ok(_hashes() == before, "real entitlements, Classic and Chapter 1 saves unchanged")
	print("== done: %d failure(s) ==" % _fails)
	quit(mini(_fails, 255))

func _fresh(name: String, content: String = "") -> String:
	var path := SANDBOX + name
	for suffix in ["", ".bak", ".tmp"]:  # a stale .bak from a previous case would be loaded
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	if content != "":
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(content)
		f.close()
	I.load_from(path)
	return path

func _results() -> Array:
	var got: Array = []
	var cb := func(id: String, ok: bool) -> void: got.append([id, ok])
	I.purchase_result.connect(cb)
	return [got, cb]

func _release_purchase_blocked() -> void:
	var path := _fresh("release.save")
	I.force_release_for_tests = true
	var r := _results()
	I.purchase("remove_ads")
	I.purchase("coins_small")
	I.purchase("coins_large")
	I.purchase_result.disconnect(r[1])
	_ok(r[0] == [["remove_ads", false], ["coins_small", false], ["coins_large", false]], "release: every purchase reports failure")
	_ok(not I.has_entitlement("remove_ads"), "release: purchase() cannot grant remove_ads")
	_ok(I.entitlement_provenance("remove_ads") == "", "release: no entitlement record created")
	_ok(I.coins == 0, "release: coin packs grant no coins")
	_ok(not FileAccess.file_exists(path), "release: nothing persisted")
	I.force_release_for_tests = false

func _unknown_fails_closed() -> void:
	_fresh("unknown.save")
	var r := _results()
	I.purchase("free_everything")
	I.provider = "play_billing"
	I.purchase("remove_ads")
	I.provider = "mystery"
	I.purchase("coins_small")
	I.provider = I.STUB
	I.purchase_result.disconnect(r[1])
	_ok(r[0] == [["free_everything", false], ["remove_ads", false], ["coins_small", false]], "unknown product and providers fail")
	_ok(not I.has_entitlement("remove_ads") and I.coins == 0, "unknown product/provider grant nothing")

func _simulation_is_test_only() -> void:
	var path := _fresh("sim.save")
	I.purchase("remove_ads")
	I.purchase("coins_small")
	_ok(I.entitlement_provenance("remove_ads") == I.TEST_ONLY, "debug simulation records TEST_ONLY")
	_ok(I.has_entitlement("remove_ads") and I.coins == 100, "debug simulation usable in debug build")
	I.force_release_for_tests = true
	I.load_from(path)
	_ok(not I.has_entitlement("remove_ads"), "simulated grant not honoured in release")
	_ok(I.coins == 0, "simulated coins not spendable in release")
	_ok(I.entitlement_provenance("remove_ads") != I.VERIFIED_PURCHASE, "simulated grant never becomes VERIFIED_PURCHASE")
	I.force_release_for_tests = false

func _legacy_v1_untrusted() -> void:
	_fresh("legacy.save", JSON.stringify({"entitlements": {"remove_ads": true}, "coins": 600}))
	_ok(I.entitlement_provenance("remove_ads") == I.LEGACY_UNVERIFIED, "v1 stub grant loads as LEGACY_UNVERIFIED")
	_ok(not I.has_entitlement("remove_ads"), "legacy grant not trusted (debug)")
	_ok(I.legacy_unverified_coins() == 600 and I.coins == 0, "legacy coins kept but not spendable")
	I.force_release_for_tests = true
	_ok(not I.has_entitlement("remove_ads") and I.coins == 0, "legacy grant not trusted (release)")
	I.force_release_for_tests = false
	_fresh("legacy_bad.save", JSON.stringify({"entitlements": ["remove_ads"], "coins": "lots"}))
	_ok(not I.has_entitlement("remove_ads") and I.legacy_unverified_coins() == 0, "malformed legacy file grants nothing")

func _disk_cannot_claim_verified() -> void:
	_fresh("forged.save", JSON.stringify({"format": 2,
		"entitlements": {"remove_ads": {"provenance": "verified_purchase"}},
		"coins": {"verified_purchase": 9999, "test_only": 0, "legacy_unverified": 0}}))
	_ok(I.entitlement_provenance("remove_ads") == I.LEGACY_UNVERIFIED, "VERIFIED_PURCHASE on disk is downgraded")
	_ok(not I.has_entitlement("remove_ads") and I.coins == 0, "forged verified grant not trusted")

func _migration_idempotent() -> void:
	var path := _fresh("migrate.save", JSON.stringify({"entitlements": {"remove_ads": true}, "coins": 100}))
	I.purchase("coins_small")   # debug grant rewrites the file in format 2
	var first := FileAccess.get_file_as_string(path)
	I.load_from(path)
	I.load_from(path)
	_ok(I.entitlement_provenance("remove_ads") == I.LEGACY_UNVERIFIED, "legacy record survives rewrite")
	_ok(I.legacy_unverified_coins() == 100 and I.coins == 100, "legacy and test coins kept apart")
	_ok(FileAccess.get_file_as_string(path) == first, "reloading does not rewrite the file")
	var parsed: Variant = JSON.parse_string(first)
	_ok(parsed is Dictionary and int(parsed.get("format", 0)) == I.FORMAT, "rewritten file is format 2")

func _texts(node: Node, out: Array) -> Array:
	if node is Label or node is Button:
		out.append(str(node.text))
	for c in node.get_children():
		_texts(c, out)
	return out

func _open_settings() -> Node:
	var screen: Node = load("res://scenes/SettingsScreen.tscn").instantiate()
	root.add_child(screen)
	await process_frame
	return screen

func _settings_release_hides_shop() -> void:
	_fresh("ui_release.save")
	I.force_release_for_tests = true
	DevAccess.force = 1   # even a --dev player build must not show a purchase
	var screen: Node = await _open_settings()
	var texts := _texts(screen, [])
	_ok(texts.size() > 0, "settings screen built")
	var exposed := texts.filter(func(t): return "$" in t or "Remove Ads" in t or "Owned" in t or "Simulate" in t)
	_ok(exposed.is_empty(), "release settings shows no purchase or price: %s" % [exposed])
	screen.queue_free()
	await process_frame
	DevAccess.force = -1
	I.force_release_for_tests = false

func _settings_debug_simulation_labelled() -> void:
	_fresh("ui_debug.save")
	var screen: Node = await _open_settings()
	var texts := _texts(screen, [])
	_ok(texts.any(func(t): return "dev simulation" in t), "debug settings labels the row as a simulation")
	_ok(not texts.any(func(t): return "$" in t), "debug settings shows no price")
	screen.queue_free()
	await process_frame

func _failure_keeps_owned_state() -> void:
	_fresh("ui_fail.save")
	var screen: Node = await _open_settings()
	var button: Button = _find_button(screen, "Simulate")
	_ok(button != null, "simulation button present in debug")
	if button == null:
		screen.queue_free()
		return
	I.provider = "play_billing"   # unimplemented provider: the purchase fails
	button.pressed.emit()
	await process_frame
	_ok(button.text == "Simulate" and not button.disabled, "failed purchase leaves button not owned")
	_ok(not I.has_entitlement("remove_ads"), "failed purchase grants nothing")
	I.provider = I.STUB
	button.pressed.emit()
	await process_frame
	_ok(button.text == "Test-owned" and button.disabled, "successful simulation shows Test-owned")
	screen.queue_free()
	await process_frame

func _find_button(node: Node, text: String) -> Button:
	if node is Button and node.text == text:
		return node
	for c in node.get_children():
		var b := _find_button(c, text)
		if b != null:
			return b
	return null

func _hashes() -> Dictionary:
	var out := {}
	for p in WATCHED:
		out[p] = FileAccess.get_sha256(p) if FileAccess.file_exists(p) else "absent"
	return out
