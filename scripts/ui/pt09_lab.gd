extends Control
## PT-09 Prototype Lab: Isolated Founder playtest launcher for P09-01..P09-06.
## Does not write commercial campaign progress or award coins/stars.

const PROTOTYPES := [
	{
		"id": "p09_01",
		"code": "P09-01",
		"title": "Bottleneck Conflict",
		"subtitle": "9x5 Hourglass • Amber Forge • 3 Fixed Gates",
		"desc": "Red and blue pieces must cross a 2-cell central waist without trapping yellow.",
		"accent": "#C8843E",
	},
	{
		"id": "p09_02",
		"code": "P09-02",
		"title": "Connected Chambers",
		"subtitle": "9x6 Twin Chambers • Coastal Slate • 3 Fixed Gates",
		"desc": "Transfer pieces across a narrow 2-cell bridge to reach chamber-specific exits.",
		"accent": "#6D889E",
	},
	{
		"id": "p09_03",
		"code": "P09-03",
		"title": "Path Liberation",
		"subtitle": "6x9 Vertical Shaft • Emerald Conservatory • Unlock Gate",
		"desc": "Free the 2x2 red block from the shaft to unlock the side emerald exit.",
		"accent": "#3C966E",
	},
	{
		"id": "p09_04",
		"code": "P09-04",
		"title": "Shared Staging Space",
		"subtitle": "8x6 Pocket Hall • Cobalt Observatory • 3 Fixed Gates",
		"desc": "Manage two tight staging alcoves; decide what to park and when to vacate.",
		"accent": "#6678B8",
	},
	{
		"id": "p09_05",
		"code": "P09-05",
		"title": "Asymmetric Route Planning",
		"subtitle": "9x7 L-Peninsula • Terracotta Canyon • 3 Fixed Gates",
		"desc": "Navigate an asymmetric L-bend where corner geometry dictates exit order.",
		"accent": "#C4704E",
	},
	{
		"id": "p09_06",
		"code": "P09-06",
		"title": "Multi-Stage Master Puzzle",
		"subtitle": "7x7 Split Bastion • Obsidian Citadel • Crate + Lock",
		"desc": "Clear the crate via top exit, then liberate red to unlock the bottom gate.",
		"accent": "#B58D3D",
	},
]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	TD35Theme.make_workshop_bg(self)
	var safe := SafeArea.new()
	add_child(safe)
	var s := BSDesign.ui_scale(self)
	var root_col := UIKit.column(safe)
	root_col.add_theme_constant_override("separation", BSDesign.px(8.0, s))

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", BSDesign.px(8.0, s))
	var back_btn := BSDesign.make_circular_icon_btn("res://assets/art08/ui/icons/back.png", "Back", func() -> void:
		if Settings:
			Settings.set_meta("pt09_lab_return", false)
		GameRoute.go(get_tree(), GameRoute.MENU_SCENE), "Back", s)
	top.add_child(back_btn)

	var header := VBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h_lbl := Label.new()
	h_lbl.text = "PT-09 Puzzle Experience Lab"
	BSDesign.apply_label(h_lbl, BSDesign.px(20.0, s), 900, BSDesign.TEXT_ON_DARK, true)
	header.add_child(h_lbl)
	var sub_lbl := Label.new()
	sub_lbl.text = "Isolated prototypes • No campaign or economy writes"
	BSDesign.apply_label(sub_lbl, BSDesign.px(12.0, s), 600, Color(0.85, 0.90, 0.98, 0.88), false)
	header.add_child(sub_lbl)
	top.add_child(header)
	root_col.add_child(top)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_col.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", BSDesign.px(8.0, s))
	scroll.add_child(list)

	for item in PROTOTYPES:
		var card := PanelContainer.new()
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#1F263B")
		sb.border_color = Color(str(item["accent"]))
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(12)
		sb.set_content_margin_all(BSDesign.px(10.0, s))
		card.add_theme_stylebox_override("panel", sb)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", BSDesign.px(10.0, s))
		card.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.clip_contents = true
		info.add_theme_constant_override("separation", BSDesign.px(2.0, s))
		var t_lbl := Label.new()
		t_lbl.text = "%s — %s" % [str(item["code"]), str(item["title"])]
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		BSDesign.apply_label(t_lbl, BSDesign.px(16.0, s), 800, BSDesign.TEXT_ON_DARK, false)
		info.add_child(t_lbl)
		var m_lbl := Label.new()
		m_lbl.text = str(item["subtitle"])
		m_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		BSDesign.apply_label(m_lbl, BSDesign.px(12.0, s), 700, Color(str(item["accent"])).lightened(0.35), false)
		info.add_child(m_lbl)
		var d_lbl := Label.new()
		d_lbl.text = str(item["desc"])
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		BSDesign.apply_label(d_lbl, BSDesign.px(12.0, s), 500, Color(0.84, 0.88, 0.95, 0.9), false)
		info.add_child(d_lbl)
		row.add_child(info)

		var play_btn := UIKit.button("Play", _launch_prototype.bind(str(item["id"])))
		BSDesign.style_primary_btn(play_btn, 15, s)
		play_btn.custom_minimum_size = Vector2(78.0 * s, 44.0 * s)
		play_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(play_btn)

		list.add_child(card)

func _launch_prototype(pid: String) -> void:
	var path := "res://levels_v2/pt09/%s.json" % pid
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (raw is Dictionary):
		return
	if Settings:
		Settings.custom_level = raw
		Settings.set_meta("pt09_lab_return", true)
	GameRoute.go(get_tree(), GameRoute.V2_SCENE)
