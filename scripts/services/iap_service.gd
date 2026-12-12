extends Node
## Autoload "IAP" — in-app purchase ARCHITECTURE with NO real billing.
##
## SEC-IAP-001: the service fails closed.
## - The only provider is "stub". It simulates purchases in debug builds (editor, debug
##   exports, headless tests) and records them as TEST_ONLY. In a release build it grants
##   nothing. Any other provider name is unimplemented and fails closed.
## - Authority to simulate comes from the build type only (OS.is_debug_build()), never
##   from a preference or a command-line flag such as `--dev`.
## - Every grant carries a provenance. VERIFIED_PURCHASE may only be set at runtime by a
##   future store provider after store-side verification; it is never accepted from disk.
## - Grants saved by the pre-SEC-IAP-001 stub (format 1: {"entitlements": {id: true},
##   "coins": n}) cannot be told apart from real purchases, so they load as
##   LEGACY_UNVERIFIED: kept on disk, never trusted. A real provider must re-query the
##   store (restore) to establish ownership.
## Real billing stays OFF until a provider is integrated and explicitly approved.

signal purchase_result(product_id: String, success: bool)
signal products_changed

const DEFAULT_SAVE_PATH := "user://entitlements.save"
const FORMAT := 2

const VERIFIED_PURCHASE := "verified_purchase"
const TEST_ONLY := "test_only"
const LEGACY_UNVERIFIED := "legacy_unverified"

const STUB := "stub"

## Catalog. `type` = "nonconsumable" (entitlement) or "consumable" (coins etc.).
## Prices are placeholders for a future store listing; no UI shows them as real offers.
const CATALOG := {
	"remove_ads": {"type": "nonconsumable", "title": "Remove Ads", "price": "$2.99"},
	"coins_small": {"type": "consumable", "title": "100 Coins", "price": "$0.99", "coins": 100},
	"coins_large": {"type": "consumable", "title": "600 Coins", "price": "$3.99", "coins": 600},
}

@export var provider := STUB         ## "stub" only; anything else fails closed

## Test seam: true makes this debug process behave like a release build. It can only
## remove authority, never add it.
var force_release_for_tests := false
var save_path := DEFAULT_SAVE_PATH
## Test seam, never set in production: an AtomicFile step at which the next save stops. It can
## only make a save fail; it never grants anything.
var fault := ""

var _entitlements := {}                 ## product_id -> provenance
var _coins := {TEST_ONLY: 0, LEGACY_UNVERIFIED: 0}

## Spendable coins. Only TEST_ONLY coins exist today, and only a debug build may use them.
var coins: int:
	get:
		return int(_coins[TEST_ONLY]) if simulation_allowed() else 0

func _ready() -> void:
	_load()

## True only in a debug build (editor, debug export, headless test runner).
func simulation_allowed() -> bool:
	return OS.is_debug_build() and not force_release_for_tests

func entitlement_provenance(product_id: String) -> String:
	return str(_entitlements.get(product_id, ""))

func has_entitlement(product_id: String) -> bool:
	var p := entitlement_provenance(product_id)
	return p == VERIFIED_PURCHASE or (p == TEST_ONLY and simulation_allowed())

func legacy_unverified_coins() -> int:
	return int(_coins[LEGACY_UNVERIFIED])

## Begin a purchase. Only a debug-build simulation can succeed, and it is TEST_ONLY.
func purchase(product_id: String) -> void:
	var result := _purchase_block_reason(product_id)
	var ok := result == ""
	if ok:
		# The simulated grant applies for this session either way. "simulated_unconfirmed" means the
		# save was not confirmed: it may or may not survive a restart (AtomicFile can fail after the
		# rename), so it never claims either outcome.
		result = "simulated_ok" if _grant_test_only(product_id) == OK else "simulated_unconfirmed"
	if Analytics:
		Analytics.log_event("iap_purchase", {"product": product_id, "result": result})
	purchase_result.emit(product_id, ok)

## No store is integrated, so there is nothing to restore. Legacy grants stay unverified.
func restore() -> void:
	products_changed.emit()

## Replace in-memory state with the file at `path` (tests and future profile switching).
func load_from(path: String) -> void:
	save_path = path
	_load()

func _purchase_block_reason(product_id: String) -> String:
	if not CATALOG.has(product_id):
		return "unknown_product"
	if provider != STUB:
		return "provider_unavailable"
	if not simulation_allowed():
		return "release_blocked"
	return ""

func _grant_test_only(product_id: String) -> Error:
	var info: Dictionary = CATALOG[product_id]
	if info["type"] == "consumable":
		_coins[TEST_ONLY] = int(_coins[TEST_ONLY]) + int(info.get("coins", 0))
	elif _entitlements.get(product_id, "") != VERIFIED_PURCHASE:
		_entitlements[product_id] = TEST_ONLY
	var err := _save()
	products_changed.emit()
	return err

## Migrates format 1 in memory on every load (idempotent). The file is rewritten only by a
## later grant, which keeps the legacy records.
func _load() -> void:
	_entitlements = {}
	_coins = {TEST_ONLY: 0, LEGACY_UNVERIFIED: 0}
	if not FileAccess.file_exists(save_path) and not FileAccess.file_exists(save_path + ".bak"):
		return
	# R1: a torn or missing primary falls back to its .bak. The backup goes through exactly the
	# same classification below, so it can never yield VERIFIED_PURCHASE.
	var found := AtomicFile.read_valid(save_path, AtomicFile.is_json_object)
	if str(found["source"]) == "none":
		push_warning("IAP: %s is not a JSON object; ignored" % save_path)
		return
	if str(found["source"]) == "backup":
		push_warning("IAP: %s was unreadable; loaded its backup" % save_path.get_file())
	var data: Variant = JSON.parse_string(str(found["text"]))
	if typeof(data) != TYPE_DICTIONARY:
		return
	var v1: bool = not data.has("format")
	var ents: Variant = data.get("entitlements", {})
	if ents is Dictionary:
		for id in ents.keys():
			var p := _loaded_provenance(ents[id], v1)
			if p != "":
				_entitlements[str(id)] = p
	var c: Variant = data.get("coins", 0)
	if v1:
		_coins[LEGACY_UNVERIFIED] = _whole(c)
	elif c is Dictionary:
		_coins[TEST_ONLY] = _whole(c.get(TEST_ONLY, 0))
		_coins[LEGACY_UNVERIFIED] = _whole(c.get(LEGACY_UNVERIFIED, 0))

## Disk is never proof of purchase: anything other than TEST_ONLY loads as legacy.
func _loaded_provenance(value: Variant, v1: bool) -> String:
	if v1:
		return LEGACY_UNVERIFIED if value == true else ""
	if value is Dictionary:
		value = value.get("provenance", "")
	return TEST_ONLY if str(value) == TEST_ONLY else LEGACY_UNVERIFIED

func _whole(value: Variant) -> int:
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
		return maxi(int(value), 0)
	return 0

## Atomic write (AtomicFile, R1). The format and the provenance rules are unchanged. On
## failure the previous file stays in place and the error is returned.
func _save() -> Error:
	var ents := {}
	for id in _entitlements.keys():
		ents[id] = {"provenance": _entitlements[id]}
	var text := JSON.stringify({"format": FORMAT, "entitlements": ents, "coins": _coins})
	var err := AtomicFile.write(save_path, text, AtomicFile.is_json_object, fault)
	if err != OK:
		push_warning("IAP: %s save not confirmed (%s)" % [save_path.get_file(), error_string(err)])
	return err
