class_name GameLaunch
extends RefCounted
## Launch context for GameScreen (GP-1 plan section 5). Default: Classic with the real progress
## store. Two dev-only routes set an isolated campaign instead:
##   - "Gate Prototype" (GATE_PROTO): levels A, B and C, store under user://gate_proto/;
##   - "Chapter 1" (CHAPTER1): Chapter 1 levels 01-05, store under user://chapter1/.
## Both use the Carved Pearl board. GameScreen reads the context once in _ready and resets it, so
## the next Play is Classic again. Neither store is the Classic one; nothing is migrated.

const PROTO_STORE_DIR := "user://gate_proto/"
const CHAPTER1_STORE_DIR := "user://chapter1/"
const CAMPAIGN_STORE_DIR := "user://campaign/"
const ADVANCED_QA_STORE_DIR := "user://advanced_qa/"
const CHALLENGE_QA_STORE_DIR := "user://challenge_qa/"
const DEPTH_PILOT_STORE_DIR := "user://depth_pilot/"
const ALPHA30_STORE_DIR := "user://alpha30_preview/"

static var campaign := CampaignCatalog.CLASSIC
## The level index the next GameScreen should open (-1: resume at the player's progress). Only
## the isolated campaigns use it; GameScreen still never opens a level past the unlocked one.
static var level := -1
static var level_id := ""
static var challenge_override: Dictionary = {}
## Where the isolated stores live. Tests point them at test-only folders so they never touch
## the real user://gate_proto/, user://chapter1/, or user://campaign/.
static var proto_store_dir := PROTO_STORE_DIR
static var chapter1_store_dir := CHAPTER1_STORE_DIR
static var campaign_store_dir := CAMPAIGN_STORE_DIR

static func gate_proto() -> bool:
	if not DevAccess.enabled():
		push_error("GameLaunch: gate_proto requires DevAccess")
		clear()
		return false
	campaign = CampaignCatalog.GATE_PROTO
	level = -1
	level_id = ""
	return true

static func chapter1(index := -1) -> bool:
	if not DevAccess.enabled():
		push_error("GameLaunch: chapter1 requires DevAccess")
		clear()
		return false
	campaign = CampaignCatalog.CHAPTER1
	level = index
	level_id = ""
	return true

static func advanced_qa(index := 0) -> bool:
	if not DevAccess.enabled():
		push_error("GameLaunch: advanced_qa requires DevAccess")
		clear()
		return false
	campaign = CampaignCatalog.ADVANCED_QA
	level = index
	level_id = ""
	return true

static func clear() -> void:
	campaign = CampaignCatalog.CLASSIC
	level = -1
	level_id = ""
	challenge_override = {}

static func alpha30_preview(idx := 0) -> bool:
	var flag_ok := not bool(ProjectSettings.get_setting("gameplay/hide_dev_routes", false)) and bool(ProjectSettings.get_setting("gameplay/alpha30_preview_enabled", false))
	if not (DevAccess.enabled() or flag_ok):
		push_error("GameLaunch: alpha30_preview requires DevAccess or alpha30_preview_enabled")
		clear()
		return false
	campaign = CampaignCatalog.ALPHA30_PREVIEW
	level = maxi(0, idx)
	level_id = ""
	return true

static func depth_pilot(idx := 0) -> bool:
	var flag_ok := not bool(ProjectSettings.get_setting("gameplay/hide_dev_routes", false)) and bool(ProjectSettings.get_setting("gameplay/depth_pilot_enabled", false))
	if not (DevAccess.enabled() or flag_ok):
		push_error("GameLaunch: depth_pilot requires DevAccess or depth_pilot_enabled")
		clear()
		return false
	campaign = CampaignCatalog.DEPTH_PILOT
	level = maxi(0, idx)
	level_id = ""
	return true

static func challenge_qa(id := "ch1-01", cfg := {}) -> bool:
	if not DevAccess.enabled():
		push_error("GameLaunch: challenge_qa requires DevAccess")
		clear()
		return false
	var val := CampaignCatalog.validate_challenge_cfg(cfg)
	if not bool(val.get("ok", false)):
		push_error("GameLaunch: invalid challenge_qa config: %s" % str(val.get("diagnostics", [])))
		clear()
		return false
	campaign = CampaignCatalog.CHALLENGE_QA
	level = 0
	level_id = id
	challenge_override = val["config"]
	return true

static func commercial(id := "") -> bool:
	if not GameRoute.is_commercial_enabled():
		push_error("GameLaunch: commercial campaign is disabled")
		clear()
		return false
	if id == "":
		push_error("GameLaunch: commercial launch requires a non-empty level_id")
		clear()
		return false
	campaign = CampaignCatalog.COMMERCIAL
	level = -1
	level_id = id
	return true

## Returns the requested campaign and resets the context to Classic.
static func take() -> String:
	return take_request()["campaign"]

## {campaign, level, level_id}, then resets the context to Classic.
static func take_request() -> Dictionary:
	var request := {"campaign": campaign, "level": level, "level_id": level_id, "challenge_override": challenge_override.duplicate()}
	clear()
	return request

static func is_isolated(name: String) -> bool:
	return name == CampaignCatalog.GATE_PROTO or name == CampaignCatalog.CHAPTER1 or name == CampaignCatalog.COMMERCIAL or name == CampaignCatalog.ADVANCED_QA or name == CampaignCatalog.CHALLENGE_QA or name == CampaignCatalog.DEPTH_PILOT or name == CampaignCatalog.ALPHA30_PREVIEW

## The isolated store for the prototype campaign. Only files under proto_store_dir are written.
static func open_proto_store() -> ProgressStore:
	return open_store(CampaignCatalog.GATE_PROTO)

## The isolated store of `name` (GATE_PROTO, CHAPTER1, COMMERCIAL, or ADVANCED_QA). Returns null on directory error.
static func open_store(name: String) -> ProgressStore:
	var dir := proto_store_dir
	if name == CampaignCatalog.CHAPTER1:
		dir = chapter1_store_dir
	elif name == CampaignCatalog.COMMERCIAL:
		dir = campaign_store_dir
	elif name == CampaignCatalog.ADVANCED_QA:
		dir = ADVANCED_QA_STORE_DIR
	elif name == CampaignCatalog.CHALLENGE_QA:
		dir = CHALLENGE_QA_STORE_DIR
	elif name == CampaignCatalog.DEPTH_PILOT:
		dir = DEPTH_PILOT_STORE_DIR
	elif name == CampaignCatalog.ALPHA30_PREVIEW:
		dir = ALPHA30_STORE_DIR
	var abs_dir := ProjectSettings.globalize_path(dir)
	var err := DirAccess.make_dir_recursive_absolute(abs_dir)
	if err != OK and not DirAccess.dir_exists_absolute(abs_dir):
		push_error("GameLaunch: cannot create isolated store dir '%s' (%s)" % [dir, error_string(err)])
		return null
	if name == CampaignCatalog.COMMERCIAL:
		return ProgressStore.open_configured(dir, {
			"classic_count": 0,
			"dual_write_v1": false,
			"migrate_v1": false,
			"recover_tmp": false,
			"ensure_campaigns": [CampaignCatalog.COMMERCIAL],
		})
	return ProgressStore.open_configured(dir, {
		"classic_count": 0,
		"dual_write_v1": false,
		"migrate_v1": true,
	})
