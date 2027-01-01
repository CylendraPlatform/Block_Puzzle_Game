class_name GameRoute
extends RefCounted
## Engine flag and scene routing (M1.3-C). Project setting `gameplay/engine` = legacy | v2,
## default legacy. legacy keeps the original Game.tscn / Rules / BoardView / Catalog route;
## v2 opens the unified GameScreen. Any other value falls back to legacy.

const ENGINE_SETTING := "gameplay/engine"
const COMMERCIAL_SETTING := "gameplay/commercial_campaign"
const LEGACY := "legacy"
const V2 := "v2"
const LEGACY_SCENE := "res://scenes/Game.tscn"
const V2_SCENE := "res://scenes/GameScreen.tscn"
const MENU_SCENE := "res://scenes/MainMenu.tscn"
const LEVELS_SCENE := "res://scenes/LevelSelect.tscn"
const EDITOR_SCENE := "res://scenes/Editor.tscn"
## Dev-only Chapter 1 level list (isolated store; never the Classic level select).
const CHAPTER1_SCENE := "res://scenes/Chapter1Select.tscn"
## Player-facing commercial campaign map (gated by gameplay/commercial_campaign).
const CAMPAIGN_MAP_SCENE := "res://scenes/CampaignMap.tscn"
## Isolated PT-09 Prototype Lab (gated by gameplay/pt09_lab_enabled or pt09_lab feature).
const PT09_LAB_SCENE := "res://scenes/PT09Lab.tscn"
## Isolated PT-10 Difficulty Lab (gated by gameplay/pt10_lab_enabled or pt10_lab feature).
const PT10_LAB_SCENE := "res://scenes/PT10Lab.tscn"
## Isolated PT-11 Opening Lab (gated by gameplay/pt11_lab_enabled or pt11_lab feature).
const PT11_LAB_SCENE := "res://scenes/PT11Lab.tscn"

static func is_commercial_enabled() -> bool:
	return bool(ProjectSettings.get_setting(COMMERCIAL_SETTING, false)) or OS.has_feature("pt14a_review") or OS.has_feature("pt15a_pilot") or OS.has_feature("pt15b_lab") or OS.has_feature("pt15c_review") or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review")

## Test seam, never set in production: when valid, go() calls it with the scene path
## instead of changing scene.
static var navigate_hook := Callable()

static func engine() -> String:
	if OS.has_feature("pt14a_review") or OS.has_feature("pt15a_pilot") or OS.has_feature("pt15b_lab") or OS.has_feature("pt15c_review") or OS.has_feature("pt15d_review") or OS.has_feature("pt15e_review") or OS.has_feature("pt15f_review") or OS.has_feature("pt15g_review") or OS.has_feature("pt15h_review") or OS.has_feature("pt15i_review") or OS.has_feature("pt15j_review") or OS.has_feature("pt15k_review"):
		return V2
	var value := str(ProjectSettings.get_setting(ENGINE_SETTING, LEGACY))
	return V2 if value == V2 else LEGACY

static func uses_v2() -> bool:
	return engine() == V2

static func game_scene() -> String:
	return V2_SCENE if uses_v2() else LEGACY_SCENE

static func go(tree: SceneTree, path: String) -> Error:
	if navigate_hook.is_valid():
		navigate_hook.call(path)
		return OK
	if tree == null or path == "" or not ResourceLoader.exists(path):
		GameLaunch.clear()
		return ERR_CANT_OPEN
	var err := tree.change_scene_to_file(path)
	if err != OK:
		GameLaunch.clear()
	return err
