extends Control
## Dev-only Chapter 1 level list (design/chapter1/CHAPTER1_DESIGN.md section 6.3). Shows levels
## 01-05 with their stars from the isolated Chapter 1 store (user://chapter1/). A level opens
## only once the one before it is won; won levels can be replayed. Classic progress is never
## read or written here.

var _store: ProgressStore
var _buttons: Array[Button] = []

func _ready() -> void:
	_store = GameLaunch.open_store(CampaignCatalog.CHAPTER1)
	_build()

func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(TD35Theme.make_bg())
	var safe := SafeArea.new()
	add_child(safe)
	var column := UIKit.column(safe)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(UIKit.wrapping_label("Chapter 1", 32, TD35Theme.NAVY))
	column.add_child(UIKit.wrapping_label("Development preview", 16, TD35Theme.FRAME))
	var unlocked := _store.unlocked(CampaignCatalog.CHAPTER1)
	for entry in CampaignCatalog.levels(CampaignCatalog.CHAPTER1):
		var order := int(entry["order"])
		var open := order <= unlocked
		var b := UIKit.button(_label(entry, open), _on_level.bind(order))
		TD35Theme.style_button(b, order == mini(unlocked, 4))
		b.disabled = not open
		_buttons.append(b)
		column.add_child(b)
	var back := UIKit.button("Back", _on_back)
	TD35Theme.style_button(back, false)
	column.add_child(back)

func _label(entry: Dictionary, open: bool) -> String:
	var name := str(entry["title"]).trim_prefix("Chapter 1 — ")
	if not open:
		return "%s  (locked)" % name
	var stars := _store.stars(CampaignCatalog.CHAPTER1, str(entry["id"]))
	return "%s  (%d/3 stars)" % [name, stars] if stars > 0 else name

func _on_level(order: int) -> void:
	if Settings:
		Settings.custom_level = null
	GameLaunch.chapter1(order)
	GameRoute.go(get_tree(), GameRoute.V2_SCENE)

func _on_back() -> void:
	GameLaunch.take()
	GameRoute.go(get_tree(), GameRoute.MENU_SCENE)
