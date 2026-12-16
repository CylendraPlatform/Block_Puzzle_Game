extends Node
## Autoload "Progress" (M1.3-C). Opens ProgressStore once at startup — recovery, the v1 merge
## and the progress.save resync all run here, before the main scene and therefore before either
## gameplay route (legacy Catalog or v2 GameScreen) reads player progress.

var store: ProgressStore = null
var _commercial_store: ProgressStore = null
var _commercial_dir := ""
var _economy_store: EconomyStore = null
var _economy_dir := ""

func _ready() -> void:
	# Headless test scripts open their own isolated folder; they must never touch user://.
	if "--script" in OS.get_cmdline_args():
		return
	open_store("user://")

## Opens (or reopens) the store in `dir`. Tests pass an isolated folder.
func open_store(dir: String) -> ProgressStore:
	store = ProgressStore.open(dir, CampaignCatalog.levels(CampaignCatalog.CLASSIC).size())
	for warning in store.warnings:
		push_warning("ProgressStore: " + warning)
	return store

## The open store; opens user:// on first use if startup has not done it.
func get_store() -> ProgressStore:
	if store == null:
		open_store("user://")
	return store

## The progress interface (R1, D4, R3-IR-002): one ProgressStore per campaign, each in its own folder.
##   classic    -> the shared Classic store in user:// (progress_v2.save + legacy progress.save)
##   chapter1   -> user://chapter1/   (GameLaunch.chapter1_store_dir)
##   gate_proto -> user://gate_proto/ (GameLaunch.proto_store_dir)
##   campaign   -> user://campaign/   (GameLaunch.campaign_store_dir, isolated before load)
## Isolated stores are opened fresh on each call and read or write only files in their own
## folder. Unknown campaign or dir failure: null (fail closed), never a fallback to Classic.
func reset_commercial_store() -> void:
	if _commercial_store != null:
		_commercial_store.read_only = true
		_commercial_store.warnings.append("Superseded by commercial store reload")
	_commercial_store = null
	_commercial_dir = ""

func reset_economy_store() -> void:
	if _economy_store != null:
		_economy_store.invalidate()
	_economy_store = null
	_economy_dir = ""

## Safely reloads the authoritative commercial store from disk (R302-F01).
## Preserves committed primary/backup progress and never promotes unconfirmed .tmp.
func reload_commercial_store() -> ProgressStore:
	reset_commercial_store()
	return store_for(CampaignCatalog.COMMERCIAL)

func economy() -> EconomyStore:
	if _economy_store == null or _economy_dir != GameLaunch.campaign_store_dir:
		reset_economy_store()
		_economy_store = EconomyStore.open(GameLaunch.campaign_store_dir)
		_economy_dir = GameLaunch.campaign_store_dir
		if _economy_store != null and not _economy_store.read_only:
			_economy_store.reconcile_pending_reservations()
			var pstore := store_for(CampaignCatalog.COMMERCIAL)
			var comm := CampaignCatalog.build_commercial()
			if pstore != null and bool(comm.get("ok", false)):
				_economy_store.reconcile_from_progress(pstore, comm.get("chapters", []))
	return _economy_store

func reload_economy_store() -> EconomyStore:
	reset_economy_store()
	return economy()

func store_for(campaign: String) -> ProgressStore:
	if campaign == CampaignCatalog.CLASSIC:
		return get_store()
	if campaign == CampaignCatalog.COMMERCIAL:
		if _commercial_store == null or _commercial_dir != GameLaunch.campaign_store_dir:
			reset_commercial_store()
			_commercial_store = GameLaunch.open_store(CampaignCatalog.COMMERCIAL)
			_commercial_dir = GameLaunch.campaign_store_dir if _commercial_store != null else ""
		return _commercial_store
	if GameLaunch.is_isolated(campaign):
		return GameLaunch.open_store(campaign)
	push_error("Progress: unknown campaign '%s'" % campaign)
	return null
