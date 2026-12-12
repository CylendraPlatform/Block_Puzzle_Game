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

static var campaign := CampaignCatalog.CLASSIC
## The level index the next GameScreen should open (-1: resume at the player's progress). Only
## the isolated campaigns use it; GameScreen still never opens a level past the unlocked one.
static var level := -1
## Where the isolated stores live. Tests point them at test-only folders so they never touch
## the real user://gate_proto/ or user://chapter1/.
static var proto_store_dir := PROTO_STORE_DIR
static var chapter1_store_dir := CHAPTER1_STORE_DIR

static func gate_proto() -> void:
	campaign = CampaignCatalog.GATE_PROTO
	level = -1

static func chapter1(index := -1) -> void:
	campaign = CampaignCatalog.CHAPTER1
	level = index

## Returns the requested campaign and resets the context to Classic.
static func take() -> String:
	return take_request()["campaign"]

## {campaign, level}, then resets the context to Classic.
static func take_request() -> Dictionary:
	var request := {"campaign": campaign, "level": level}
	campaign = CampaignCatalog.CLASSIC
	level = -1
	return request

static func is_isolated(name: String) -> bool:
	return name == CampaignCatalog.GATE_PROTO or name == CampaignCatalog.CHAPTER1

## The isolated store for the prototype campaign. Only files under proto_store_dir are written.
static func open_proto_store() -> ProgressStore:
	return open_store(CampaignCatalog.GATE_PROTO)

## The isolated store of `name` (GATE_PROTO or CHAPTER1). Only files under its folder are written.
static func open_store(name: String) -> ProgressStore:
	var dir := chapter1_store_dir if name == CampaignCatalog.CHAPTER1 else proto_store_dir
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	return ProgressStore.open(dir, 0)
