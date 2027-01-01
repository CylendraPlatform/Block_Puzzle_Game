extends Control
## Player-facing commercial campaign map (PT-05D-B: 02 Sunlit Workshop, 03 Coastal Harbor,
## 04 Twilight Observatory). Uses proportional HexLevelNodes, dotted progression trail,
## world switcher, and authoritative ProgressStore + CampaignProgress.

const WORLD_ARTS := [
	"res://assets/art08/worlds/world1_workshop.png",
	"res://assets/art08/worlds/world2_harbor.png",
	"res://assets/art08/worlds/world3_observatory.png",
]
const WORLD_NAMES := [
	"Sunlit Workshop",
	"Coastal Harbor",
	"Twilight Observatory",
	"Bottleneck Mastery",
	"Interdependent Paths",
	"Multi-Step Mastery",
	"Advanced Pilot",
]

static var _sticky_world_idx: int = -1
## Exact normalized node positions from PT-05D-A SCREEN_LAYOUTS.json (360x800 reference).
const NODE_POS_REF := [
	Vector2(70, 642), Vector2(158, 674), Vector2(246, 634), Vector2(230, 554),
	Vector2(134, 530), Vector2(60, 466), Vector2(138, 406), Vector2(240, 386),
	Vector2(212, 308), Vector2(110, 270),
]

var _catalog_override: Variant = null
var _store: ProgressStore = null
var _chapters: Array = []
var _resume_id := ""
var _level_buttons: Dictionary = {}   # level_id -> HexLevelNode (Button)
var _resume_btn: Button
var _coin_lbl: Label
var _status_card: PanelContainer
var _status_label: Label
var _reload_btn: Button

var _world_idx := 0
var _world_bg: TextureRect
var _world_title_lbl: Label
var _world_sub_lbl: Label
var _locked_banner: PanelContainer
var _locked_banner_lbl: Label
var _world_label_btn: Button
var _prev_world_btn: Button
var _next_world_btn: Button
var _trail_layer: Control
var _nodes_layer: Control
var _world_pages: Array[Control] = []

class TrailCanvas extends Control:
	var points: PackedVector2Array = PackedVector2Array()
	var completed_edges := 0
	var dot_scale := 1.0
	func _draw() -> void:
		if points.size() < 2:
			return
		for i in points.size() - 1:
			var a := points[i]
			var b := points[i + 1]
			var dist := a.distance_to(b)
			var steps := maxi(2, int(dist / (12.0 * dot_scale)))
			var col := BSDesign.GOLD_300 if i < completed_edges else Color(0.82, 0.85, 0.94, 0.72)
			for s in range(1, steps):
				var p := a.lerp(b, float(s) / float(steps))
				draw_circle(p, 4.5 * dot_scale, Color(0.04, 0.06, 0.14, 0.65))
				draw_circle(p, 2.8 * dot_scale, col)

var _trail_draw: TrailCanvas
var _ui_scale := 1.0

func _ready() -> void:
	_build_shell()
	refresh()

func refresh() -> void:
	_level_buttons.clear()
	for p in _world_pages:
		if is_instance_valid(p):
			p.queue_free()
	_world_pages.clear()

	if not GameRoute.is_commercial_enabled():
		_show_blocked("Campaign is currently unavailable.")
		return
	var comm := CampaignCatalog.build_commercial(_catalog_override)
	if not bool(comm.get("ok", false)):
		_show_blocked("Campaign catalog unavailable.")
		return
	_chapters = comm["chapters"]
	var prog := get_tree().get_root().get_node_or_null("Progress")
	if prog == null:
		_show_blocked("Campaign storage unavailable.")
		return
	_store = prog.store_for(CampaignCatalog.COMMERCIAL)
	if _store == null:
		_show_blocked("Campaign storage unavailable.")
		return
	_update_storage_banner()
	var econ: EconomyStore = prog.economy()
	if _coin_lbl != null:
		_coin_lbl.text = "%d" % econ.balance if econ != null else "--"
	_resume_id = CampaignProgress.resume_level_id(_store, CampaignCatalog.COMMERCIAL, _chapters)
	var all_levels_done := CampaignProgress.all_levels_completed(_store, CampaignCatalog.COMMERCIAL, _chapters)
	if _resume_btn != null:
		_resume_btn.disabled = _resume_id == ""
		_resume_btn.text = "Replay" if all_levels_done else ("World %d / %d" % [_world_idx + 1, maxi(1, _chapters.size())])
	if all_levels_done and _status_card != null and not _status_card.visible:
		_status_label.text = "All Available Levels Complete!"
		_reload_btn.visible = false
		_status_card.visible = true
	elif CampaignProgress.all_mandatory_completed(_store, CampaignCatalog.COMMERCIAL, _chapters) and _status_card != null and not _status_card.visible:
		_status_label.text = "Mandatory Campaign Complete!"
		_reload_btn.visible = false
		_status_card.visible = true

	var target_world := 0
	var global_offset := 0
	for ch_idx in _chapters.size():
		var ch: Dictionary = _chapters[ch_idx]
		var levels: Array = ch.get("levels", [])
		var page := Control.new()
		UIKit.fill(page)
		page.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nodes_layer.add_child(page)
		_world_pages.append(page)
		for i in levels.size():
			var lv: Dictionary = levels[i]
			var lid := str(lv.get("id", ""))
			if lid == _resume_id:
				target_world = ch_idx
			var pt07_open := _is_diag_level_open(lid)
			var playable := pt07_open or CampaignProgress.is_level_playable(_store, CampaignCatalog.COMMERCIAL, _chapters, lid)
			var completed := CampaignProgress.is_level_completed(_store, CampaignCatalog.COMMERCIAL, lid)
			var stars := _store.stars(CampaignCatalog.COMMERCIAL, lid)
			var is_resume := (lid == _resume_id and not completed)
			var state := "completed" if completed else ("current" if is_resume else ("available" if playable else "locked"))
			var node := HexLevelNode.new()
			node.configure(global_offset + i + 1, state, stars, _ui_scale)
			node.pressed.connect(_on_level_pressed.bind(lid))
			_level_buttons[lid] = node
			page.add_child(node)
		global_offset += levels.size()

	if _sticky_world_idx >= 0:
		target_world = _sticky_world_idx
	_world_idx = clampi(target_world, 0, maxi(0, _chapters.size() - 1))
	_apply_world_view()

func _build_shell() -> void:
	_ui_scale = BSDesign.ui_scale(self)
	var s := _ui_scale
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg_fill := ColorRect.new()
	bg_fill.color = BSDesign.NAVY_900
	UIKit.fill(bg_fill)
	add_child(bg_fill)

	_world_bg = TextureRect.new()
	_world_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_world_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	UIKit.fill(_world_bg)
	_world_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world_bg)

	# Tone-down overlay so baked gold platforms don't compete with real HexLevelNodes
	var tone := ColorRect.new()
	tone.color = Color(0.05, 0.08, 0.18, 0.28)
	UIKit.fill(tone)
	tone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tone)

	# Top & bottom scrims (matching SCREEN_LAYOUTS.json 170px top / 100px bottom)
	var top_scrim := TextureRect.new()
	top_scrim.texture = _grad_tex(Color(0.04, 0.07, 0.18, 0.85), Color(0.04, 0.07, 0.18, 0.0))
	top_scrim.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_scrim.custom_minimum_size = Vector2(0, 170)
	top_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_scrim)

	var bot_scrim := TextureRect.new()
	bot_scrim.texture = _grad_tex(Color(0.04, 0.07, 0.18, 0.0), Color(0.04, 0.07, 0.18, 0.88))
	bot_scrim.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot_scrim.offset_top = -100
	bot_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bot_scrim)

	_trail_layer = Control.new()
	UIKit.fill(_trail_layer)
	_trail_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_trail_layer)
	_trail_draw = TrailCanvas.new()
	_trail_draw.dot_scale = _ui_scale
	UIKit.fill(_trail_draw)
	_trail_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trail_layer.add_child(_trail_draw)

	_nodes_layer = Control.new()
	UIKit.fill(_nodes_layer)
	_nodes_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_nodes_layer)

	var safe := SafeArea.new()
	safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(safe)
	var root_col := UIKit.column(safe)
	root_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_col.add_theme_constant_override("separation", BSDesign.px(8.0, s))

	# Top HUD: circular Back + Wallet
	var top_bar := HBoxContainer.new()
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back_btn := BSDesign.make_circular_icon_btn("res://assets/art08/ui/icons/back.png", "Back", _on_back, "Back", s)
	top_bar.add_child(back_btn)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(sp)
	var wallet := BSDesign.make_wallet_pill(func() -> void:
		LocalShopModal.open(self, func() -> void:
			var prog := get_tree().get_root().get_node_or_null("Progress")
			var econ: EconomyStore = prog.economy() if prog != null else null
			if _coin_lbl != null and econ != null:
				_coin_lbl.text = "%d" % econ.balance), s)
	_coin_lbl = wallet["label"]
	top_bar.add_child(wallet["panel"])
	root_col.add_child(top_bar)

	# World title panel
	var title_info := BSDesign.make_title_panel("Sunlit Workshop", "★ 0/30 · 0/10 levels", true, s)
	var title_panel: PanelContainer = title_info["panel"]
	title_panel.custom_minimum_size = Vector2(260.0 * s, 60.0 * s)
	_world_title_lbl = title_info["title"]
	_world_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_world_title_lbl.custom_minimum_size = Vector2(220.0 * s, 0.0)
	_world_sub_lbl = title_info["subtitle"]
	root_col.add_child(title_panel)

	# Locked world banner
	_locked_banner = PanelContainer.new()
	_locked_banner.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_locked_banner.visible = false
	_locked_banner.add_theme_stylebox_override("panel", BSDesign.box(Color("#1A2342"), BSDesign.px(12.0, s), BSDesign.GOLD_500, BSDesign.px(1.0, s), BSDesign.px(1.0, s), BSDesign.px(12.0, s), BSDesign.px(6.0, s)))
	var lb_row := HBoxContainer.new()
	lb_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lb_row.add_theme_constant_override("separation", BSDesign.px(6.0, s))
	lb_row.add_child(TD35Theme.make_art_rect("res://assets/art08/ui/icons/lock.png", Vector2(18.0 * s, 18.0 * s)))
	_locked_banner_lbl = Label.new()
	BSDesign.apply_label(_locked_banner_lbl, BSDesign.px(13.0, s), 700, BSDesign.TEXT_ON_DARK, false)
	lb_row.add_child(_locked_banner_lbl)
	_locked_banner.add_child(lb_row)
	root_col.add_child(_locked_banner)

	# Storage / completion status banner
	_status_card = PanelContainer.new()
	_status_card.add_theme_stylebox_override("panel", BSDesign.box(BSDesign.PARCHMENT, 14, BSDesign.GOLD_500, 2, 2, 12, 8))
	_status_card.visible = false
	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 8)
	_status_label = UIKit.wrapping_label("", 13, BSDesign.TEXT_ON_LIGHT)
	_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(_status_label)
	_reload_btn = UIKit.button("Reload", _on_reload_storage)
	BSDesign.style_secondary_btn(_reload_btn, 13)
	_reload_btn.custom_minimum_size = Vector2(76, 40)
	status_row.add_child(_reload_btn)
	_status_card.add_child(status_row)
	root_col.add_child(_status_card)

	var mid_spacer := Control.new()
	mid_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_col.add_child(mid_spacer)

	# Bottom world switcher: [<]  [World X / 3]  [>]
	var nav := HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", BSDesign.px(14.0, s))
	_prev_world_btn = BSDesign.make_circular_icon_btn("res://assets/art08/ui/icons/back.png", "Previous World", func() -> void: _switch_world(-1), "<", s)
	nav.add_child(_prev_world_btn)

	_resume_btn = UIKit.button("World 1 / 3", _on_resume)
	BSDesign.style_primary_btn(_resume_btn, 16, s)
	_resume_btn.custom_minimum_size = Vector2(148.0 * s, 48.0 * s)
	_resume_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	nav.add_child(_resume_btn)

	_next_world_btn = BSDesign.make_circular_icon_btn("res://assets/art08/ui/icons/forward.png", "Next World", func() -> void: _switch_world(1), ">", s)
	nav.add_child(_next_world_btn)
	root_col.add_child(nav)

	resized.connect(_layout_nodes)

func _apply_world_view() -> void:
	if _chapters.is_empty():
		return
	var ch: Dictionary = _chapters[_world_idx]
	var ch_id := str(ch.get("id", ""))
	var ch_unlocked := CampaignProgress.is_chapter_unlocked(_store, CampaignCatalog.COMMERCIAL, _chapters, ch_id)
	var art_path: String = WORLD_ARTS[mini(_world_idx, WORLD_ARTS.size() - 1)]
	if ResourceLoader.exists(art_path):
		_world_bg.texture = load(art_path)
	_world_bg.modulate = Color.WHITE if ch_unlocked else Color(0.65, 0.68, 0.78, 1.0)

	var levels: Array = ch.get("levels", [])
	var mand_total := 0
	var mand_done := 0
	var stars_earned := 0
	for lv in levels:
		var d: Dictionary = lv
		var st := _store.stars(CampaignCatalog.COMMERCIAL, str(d.get("id", "")))
		stars_earned += st
		if bool(d.get("mandatory", true)):
			mand_total += 1
			if st >= 1:
				mand_done += 1
	_world_title_lbl.text = WORLD_NAMES[_world_idx] if _world_idx < WORLD_NAMES.size() else str(ch.get("title", ch_id))
	_world_sub_lbl.text = "★ %d/%d · %d/%d levels" % [stars_earned, levels.size() * 3, mand_done, mand_total]

	_locked_banner.visible = not ch_unlocked
	if not ch_unlocked:
		_locked_banner_lbl.text = "Complete World %d to unlock" % _world_idx

	_prev_world_btn.disabled = (_world_idx <= 0)
	_next_world_btn.disabled = (_world_idx >= _chapters.size() - 1)
	var all_levels_done := CampaignProgress.all_levels_completed(_store, CampaignCatalog.COMMERCIAL, _chapters)
	_resume_btn.text = "Replay" if all_levels_done else ("World %d / %d" % [_world_idx + 1, _chapters.size()])
	_resume_btn.disabled = (_resume_id == "")

	for i in _world_pages.size():
		_world_pages[i].visible = (i == _world_idx)
	_layout_nodes()

func _layout_nodes() -> void:
	if _world_pages.is_empty() or _world_idx >= _world_pages.size():
		return
	var w := size.x if size.x > 0.0 else 360.0
	var h := size.y if size.y > 0.0 else 800.0
	var sx := w / 360.0
	var sy := h / 800.0
	var page := _world_pages[_world_idx]
	var pts := PackedVector2Array()
	var completed_edges := 0
	for idx in page.get_child_count():
		var node := page.get_child(idx) as HexLevelNode
		if node == null:
			continue
		var ref: Vector2 = NODE_POS_REF[mini(idx, NODE_POS_REF.size() - 1)]
		var px := Vector2(ref.x * sx - 5.0 * _ui_scale, ref.y * sy - 5.0 * _ui_scale)
		node.position = px
		pts.append(px + Vector2(31.0, 30.0) * _ui_scale)
		if node.node_state == "completed":
			completed_edges = idx + 1
	_trail_draw.points = pts
	_trail_draw.completed_edges = completed_edges
	_trail_draw.queue_redraw()

func _switch_world(delta: int) -> void:
	var next := clampi(_world_idx + delta, 0, maxi(0, _chapters.size() - 1))
	if next != _world_idx:
		_world_idx = next
		_sticky_world_idx = _world_idx
		_apply_world_view()

func _grad_tex(top: Color, bot: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, top)
	g.set_color(1, bot)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	t.width = 4
	t.height = 64
	return t

func _show_blocked(msg: String) -> void:
	_chapters = []
	_resume_id = ""
	if _resume_btn != null:
		_resume_btn.disabled = true
	_status_label.text = msg
	_reload_btn.visible = true
	_status_card.visible = true

func _update_storage_banner() -> void:
	if _store == null:
		return
	if _store.read_only:
		_status_label.text = "Progress is read-only (newer save version or storage lock). Reload to check storage."
		_reload_btn.visible = true
		_status_card.visible = true
	elif not _store.warnings.is_empty():
		_status_label.text = str(_store.warnings[_store.warnings.size() - 1])
		_reload_btn.visible = true
		_status_card.visible = true
	else:
		_status_card.visible = false

func _on_reload_storage() -> void:
	var prog := get_tree().get_root().get_node_or_null("Progress")
	if prog != null:
		prog.reload_commercial_store()
	refresh()

func _is_diag_level_open(lid: String) -> bool:
	if OS.has_feature("pt15k_review") and lid in ["a106", "a107", "a108", "a109", "a110"]:
		return true
	if OS.has_feature("pt15j_review") and lid in ["a101", "a102", "a103", "a104", "a105"]:
		return true
	if OS.has_feature("pt15i_review") and lid in ["a96", "a97", "a98", "a99", "a100"]:
		return true
	if OS.has_feature("pt15h_review") and lid in ["a91", "a92", "a93", "a94", "a95"]:
		return true
	if OS.has_feature("pt15g_review") and lid in ["a86", "a87", "a88", "a89", "a90"]:
		return true
	if OS.has_feature("pt15f_review") and lid in ["a81", "a82", "a83", "a84", "a85"]:
		return true
	if OS.has_feature("pt15e_review") and lid in ["a76", "a77", "a78", "a79", "a80"]:
		return true
	if OS.has_feature("pt15d_review") and lid in ["a71", "a72", "a73", "a74", "a75"]:
		return true
	if bool(ProjectSettings.get_setting("gameplay/pt07_proto_enabled", false)) and lid in ["a31", "a32", "a33"]:
		return true
	if bool(ProjectSettings.get_setting("gameplay/pt08_campaign_enabled", false)) and (OS.has_feature("player_diag") or bool(ProjectSettings.get_setting("gameplay/pt08_diag_open", false))):
		if lid.begins_with("a") and lid.length() == 3:
			var num := lid.substr(1).to_int()
			return num >= 31 and num <= 60
	return false

func _on_level_pressed(lid: String) -> void:
	var pt07_open := _is_diag_level_open(lid)
	if _store == null or (not pt07_open and not CampaignProgress.is_level_playable(_store, CampaignCatalog.COMMERCIAL, _chapters, lid)):
		return
	_sticky_world_idx = _world_idx
	for ch_idx in _chapters.size():
		for lv in (_chapters[ch_idx].get("levels", []) as Array):
			if str((lv as Dictionary).get("id", "")) == lid:
				_sticky_world_idx = ch_idx
				break
	if Settings:
		Settings.custom_level = null
	if GameLaunch.commercial(lid):
		GameRoute.go(get_tree(), GameRoute.V2_SCENE)

func _on_resume() -> void:
	if _resume_id == "" or _store == null:
		return
	_on_level_pressed(_resume_id)

func _on_back() -> void:
	_sticky_world_idx = -1
	GameLaunch.clear()
	GameRoute.go(get_tree(), GameRoute.MENU_SCENE)
