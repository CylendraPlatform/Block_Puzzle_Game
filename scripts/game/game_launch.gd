class_name GameLaunch
extends RefCounted
## Launch context for GameScreen (GP-1 plan section 5). Default: Classic with the real progress
## store. The dev-only "Gate Prototype" button sets GATE_PROTO, which plays levels A, B and C
## with the Carved Pearl board and an isolated store under user://gate_proto/. GameScreen reads
## the context once in _ready and resets it, so the next Play is Classic again.

const PROTO_STORE_DIR := "user://gate_proto/"

static var campaign := CampaignCatalog.CLASSIC
## Where the prototype store lives. Tests point it at a test-only folder so they never touch
## the real user://gate_proto/.
static var proto_store_dir := PROTO_STORE_DIR

static func gate_proto() -> void:
	campaign = CampaignCatalog.GATE_PROTO

## Returns the requested campaign and resets the context to Classic.
static func take() -> String:
	var chosen := campaign
	campaign = CampaignCatalog.CLASSIC
	return chosen

## The isolated store for the prototype campaign. Only files under proto_store_dir are written.
static func open_proto_store() -> ProgressStore:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(proto_store_dir))
	return ProgressStore.open(proto_store_dir, 0)
